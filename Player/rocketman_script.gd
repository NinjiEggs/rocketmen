extends CharacterBody3D
class_name Player

# self
@onready var Self = $"."

# camera
@onready var Camera := $CameraPivot/Camera3D
@onready var Bomb := preload("res://Projectiles/Bomb.tscn")
var cameraMovement : bool = true

# cannon movement
@onready var bombProjectileSpawn := $Weapons/CannonPivot/Cannon/CannonProjectileSpawn

# knockback
var applyingKnockback : bool = false
@onready var knockupTimer := $KnockupTimer
var knockIntensity : float
var knockingUp : bool = false
var lastKnockSource

# other
var currentWeaponIndex : int = 1
@export var Points : int = 0
@onready var fuelRef : PackedScene = preload("res://Player/fuel.tscn")

# movement
const SPEED = 10.0
const JUMP_VELOCITY = 7
@export var maxAirJumps : int = 2
var currentAirJumps : int = maxAirJumps
var moveDisabled : bool = false
var isDashing : bool = false
# statistics
var maxHealth : float = 100
@export var currentHealth : float = maxHealth
@export var maxFuel : float = 500
var currentFuel : float = maxFuel
var dashSpeed : float = 50
# weapon
var cannon


func _ready() -> void:
	if is_multiplayer_authority():
		$CameraPivot/Camera3D.make_current()
	else:
		$CanvasLayer.queue_free()


func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())
	$ServerSynchronizer.set_multiplayer_authority(1)
	
func _physics_process(delta: float) -> void:
	if not is_multiplayer_authority():
		return
	
	if Input.is_action_just_pressed("Dash"):
		if isDashing == false:
			isDashing = true
		else:
			isDashing = false
	
	if currentFuel <= 0:
		isDashing = false
		$RocketParticle.visible = false
	if isDashing == true:
		$RocketParticle.visible = true
		var dashDirection = -$CameraPivot/Camera3D.global_transform.basis.z
		velocity = dashDirection * dashSpeed
		currentFuel -= 1
		if currentFuel <= 0:
			currentFuel = 0
		print (currentFuel)
	else:
		$RocketParticle.visible = false
	
	if Input.is_action_pressed("Aim"):
		match currentWeaponIndex:
			1:
				$CameraPivot/Camera3D.make_current()
			2:
				$Weapons/SniperPivot/Sniper/Camera3D.make_current()
	else:
		$CameraPivot/Camera3D.make_current()
	
		
	if Input.is_action_just_pressed("Swap"):
		if currentWeaponIndex == 1:
			currentWeaponIndex = 2
			$Weapons/CannonPivot.visible = false
			$Weapons/SniperPivot.visible = true
			print ("Weapon Index: ",currentWeaponIndex)
		elif currentWeaponIndex == 2:
			currentWeaponIndex = 1
			$Weapons/CannonPivot.visible = true
			$Weapons/SniperPivot.visible = false
			print ("Weapon Index: ",currentWeaponIndex)
	
	if Input.is_action_just_pressed("Shoot"):
		match currentWeaponIndex:
			1:
				shootBomb.rpc_id(1, bombProjectileSpawn.global_position, bombProjectileSpawn.global_rotation)
			2:
				if $Weapons/SniperPivot/Sniper/RayCast3D.is_colliding():
					Snipe.rpc_id(1, $Weapons/SniperPivot/Sniper/RayCast3D.get_collider().get_path())
		
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("Jump") and currentAirJumps > 0:
		velocity.y = JUMP_VELOCITY
		if is_on_floor() == false:
			currentAirJumps -= 1
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("Left", "Right", "Forward", "Backward")
	var Direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if Direction:
		Direction = Direction.rotated(Vector3.UP, Camera.global_rotation.y)
		velocity.x = Direction.x * SPEED
		velocity.z = Direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		
	if knockingUp == true:
		velocity.y = knockIntensity
	
	if is_on_floor():
		currentAirJumps = maxAirJumps
	
	move_and_slide()

func applyKnockup(newTime : float, knockSource, Amount : float) -> void:
	knockingUp = true
	knockIntensity = Amount
	lastKnockSource = knockSource
	knockupTimer.wait_time = newTime
	knockupTimer.start()


func _on_knockup_timer_timeout() -> void:
	knockingUp = false

@rpc("any_peer", "call_local", "reliable") 
func shootBomb(spawn_position: Vector3, spawn_rotation: Vector3) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_remote_sender_id() != get_multiplayer_authority():
		return
	var bomb := Bomb.instantiate()
	bomb.position = spawn_position
	bomb.rotation = spawn_rotation
	bomb.originalParent = self
	
	get_tree().current_scene.get_node("Projectiles").add_child(bomb, true)
	

func takeDamage(Damage : int, Attacker) -> void:
	if Attacker != self:
		currentHealth -= Damage
	if currentHealth <= 0.0:
		if Attacker.is_in_group("Player"):
			Attacker.Points += 100
		currentHealth = maxHealth
		var spawnPos = get_tree().get_first_node_in_group("PlayerSpawnLocation").global_position
		Respawn.rpc_id(get_multiplayer_authority(), spawnPos)
	print ("Health: ", currentHealth)

@rpc("any_peer", "call_local", "reliable")
func Snipe(targetPath : NodePath) -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_remote_sender_id() != get_multiplayer_authority():
		return
	var Target = get_node_or_null(targetPath)
	if Target == null or not Target.has_method("takeDamage"):
		return
	if Target.is_in_group("Enemy"):
		Target.takeDamage(100, self)
	elif Target.is_in_group("Player"):
		Target.takeDamage(70, self)

@rpc("any_peer", "call_local", "reliable")
func Respawn(spawnPosition: Vector3) -> void:
	currentFuel = maxFuel
	isDashing = false
	if multiplayer.get_remote_sender_id() != 1:
		return
	if multiplayer.is_server():
			var Fuel = fuelRef.instantiate()
			Fuel.position = $".".global_position
			get_tree().current_scene.get_node("FuelBoxes").add_child(Fuel, true)
	global_position = spawnPosition
	velocity = Vector3.ZERO

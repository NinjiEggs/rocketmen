extends CharacterBody3D

var playerRef = null
var Speed = 5.0
var jumpVelocity = 4.5

var Health : float = 100.0

@onready var navAgent = $NavigationAgent3D

func _physics_process(delta: float) -> void:
	if not multiplayer.is_server():
		return
	
	# gets a reference to the player if one doesnt exist
	if playerRef == null:
		var sceneRoot = get_tree().current_scene
		var playerArray = get_tree().get_nodes_in_group("Player")
		if playerArray.is_empty() == false:
			playerRef = playerArray.pick_random()
	
	if is_instance_valid(playerRef):
		navAgent.target_position = playerRef.global_position
	
	if is_instance_valid(playerRef) and not navAgent.is_navigation_finished():
		var Direction : Vector3 = navAgent.get_next_path_position() - global_position
		Direction.y = 0
		Direction = Direction.normalized()
		velocity.x = Direction.x * Speed
		velocity.z = Direction.z * Speed
	else:
		velocity.x = 0
		velocity.z = 0
		
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	
	move_and_slide()

func takeDamage(Damage : int, Attacker) -> void:
	Health -= Damage
	if Health <= 0.0:
		if Attacker.is_in_group("Player"):
			Attacker.Points += 50
		queue_free()

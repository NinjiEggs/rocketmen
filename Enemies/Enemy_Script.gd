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
		navAgent.set_target_position(playerRef.global_position)
		var nextPoint = navAgent.get_next_path_position()
		velocity.x = (nextPoint - global_position).normalized() * Speed
		velocity.z = (nextPoint - global_position).normalized() * Speed
		
	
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

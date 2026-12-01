extends CharacterBody3D

var playerRef = null
var Speed = 5.0
var jumpVelocity = 4.5

@onready var navAgent = $NavigationAgent3D

func _physics_process(delta: float) -> void:
	
	
	# gets a reference to the player if one doesnt exist
	if playerRef == null:
		var sceneRoot = get_tree().current_scene
		var playerArray = get_tree().get_nodes_in_group("Player")
		if playerArray.is_empty() == false:
			playerRef = playerArray.pick_random()
	
	
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if is_instance_valid(playerRef):
		navAgent.set_target_position(playerRef.global_position)
		var nextPoint = navAgent.get_next_path_position()
		velocity = (nextPoint - global_position).normalized() * Speed
		
		
	
	move_and_slide()

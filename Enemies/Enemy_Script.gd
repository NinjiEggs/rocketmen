extends CharacterBody3D

var playerRef = null
var Speed = 5.0
var jumpVelocity = 4.5

@onready var navAgent = $NavigationAgent3D

func _physics_process(delta: float) -> void:
	
	velocity = Vector3.ZERO
	
	# gets a reference to the player if one doesnt exist
	if playerRef == null:
		var sceneRoot = get_tree().current_scene
		var playerArray = sceneRoot.find_children("*", "Player", false)
		if playerArray.is_empty() == false:
			playerRef = playerArray.pick_random()
	
	
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if playerRef != null:
		navAgent.set_target_position(playerRef.global_position)
		var nextPoint = navAgent.get_next_path_position()
		velocity = (nextPoint - global_position).normalized() * Speed
		
		
	
	move_and_slide()

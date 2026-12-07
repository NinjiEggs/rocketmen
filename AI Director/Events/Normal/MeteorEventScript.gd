extends Node



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var sceneRoot : = get_tree().current_scene
	var meteorSpawners : = sceneRoot.get_tree().get_nodes_in_group("MeteorSpawnLocation")
	print ("Function Entered")
	var nextSpawner = meteorSpawners.pick_random()
	if nextSpawner.has_method("spawnMeteor"):
		nextSpawner.spawnMeteor()
	

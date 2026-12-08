extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var sceneRoot : = get_tree().current_scene
	var enemySpawners : = sceneRoot.get_tree().get_nodes_in_group("EnemySpawnLocation")
	var eventScale = get_parent().globalPoints * get_parent().eventScaleMultiplier
	print ("Function Entered")
	if eventScale >= 1.0:
		var roundedScale = int(roundf(eventScale))
		roundedScale = clampi(roundedScale, 1, 25)
		for i in range(roundedScale):
			var nextSpawner = enemySpawners.pick_random()
			if nextSpawner.has_method("spawnEnemy"):
				nextSpawner.spawnEnemy()
				print ("Function Ran")
	else:
		var nextSpawner = enemySpawners.pick_random()
		if nextSpawner.has_method("spawnEnemy"):
			nextSpawner.spawnEnemy()
			print ("Function Ran: Else")

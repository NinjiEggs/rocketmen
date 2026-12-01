extends Node3D
class_name EnemySpawnLocation

@export var enemyToSpawn : PackedScene = preload("res://Enemies/Enemy.tscn")

func spawnEnemy() -> void:
	if not multiplayer.is_server():
		return
	var Enemy := enemyToSpawn.instantiate()
	Enemy.position = $".".global_position
	get_tree().current_scene.get_node("Enemies").add_child(Enemy, true)
	print ("Enemy Spawned")

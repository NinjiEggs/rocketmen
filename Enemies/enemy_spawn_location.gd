extends Node3D
class_name EnemySpawnLocation

@export var enemyToSpawn : PackedScene = preload("res://Enemies/Enemy.tscn")

@rpc("any_peer", "call_local", "reliable") 
func spawnEnemy() -> void:
	if not multiplayer.is_server():
		return
	if multiplayer.get_remote_sender_id() != get_multiplayer_authority():
		return
	var Enemy := enemyToSpawn.instantiate()
	Enemy.position = $".".position
	get_tree().current_scene.get_node("Enemies").add_child(Enemy, true)
	print ("Enemy Spawned")

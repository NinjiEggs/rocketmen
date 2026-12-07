extends Node3D

@export var meteorToSpawn : PackedScene = preload("res://AI Director/Events/Normal/Meteor.tscn")

func spawnMeteor() -> void:
	if not multiplayer.is_server():
		return
	var Meteor := meteorToSpawn.instantiate()
	Meteor.position = $".".global_position
	get_tree().current_scene.get_node("Projectiles").add_child(Meteor, true)
	print ("Meteor Spawned")

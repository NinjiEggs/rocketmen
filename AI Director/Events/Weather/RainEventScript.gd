extends Node

var rainParticle : PackedScene = preload("res://AI Director/Events/Weather/rain_particle.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not multiplayer.is_server():
		return
	var sceneRoot : = get_tree().current_scene
	var particleSpawners = sceneRoot.get_tree().get_nodes_in_group("ParticleSpawnLocation")
	var rainToSpawn := rainParticle.instantiate()
	particleSpawners[0].add_child(rainToSpawn)

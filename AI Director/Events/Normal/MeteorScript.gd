extends RigidBody3D

var Target : Vector3 = Vector3(0, 0, 0)

func _process(delta: float) -> void:
	if not multiplayer.is_server():
		queue_free()
	
	var Direction = (Target - self.global_position).normalized()
	add_constant_central_force(Direction * 50)
	
	if $Area3D.body_entered:
		var collidingBoddies = $Area3D.get_overlapping_bodies()
		for i in collidingBoddies:
			if i.has_method("takeDamage"):
				i.takeDamage(100, self)


func _on_lifespan_timeout() -> void:
	queue_free()

extends RigidBody3D

var Target : Vector3 = Vector3(0, 0, 0)

func _process(delta: float) -> void:
	if not multiplayer.is_server():
		return
	
	var Direction = (Target - self.global_position).normalized()
	add_constant_central_force(Direction * 50)
	


func _on_lifespan_timeout() -> void:
	queue_free()


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.has_method("takeDamage"):
		body.takeDamage(100, self)

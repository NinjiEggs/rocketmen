extends RigidBody3D

var Target : Vector3 = Vector3(0, 0, 0)

func _process(delta: float) -> void:
	var Direction = (Target - self.global_position).normalized()
	add_constant_central_force(Direction * 50)
	
	

extends MeshInstance3D

var canCollect : bool = false


func _on_collection_delay_timeout() -> void:
	canCollect = true


func _on_area_3d_body_entered(body: Node3D) -> void:
	if canCollect == false:
		if body.is_in_group("Player"):
			body.currentFuel += 50
			if body.currentFuel > body.maxFuel:
				body.currentFuel = body.maxFuel
		queue_free()

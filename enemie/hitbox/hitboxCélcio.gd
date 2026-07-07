extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.name == "player1":
		set_deferred("monitoring", false)  # desativa imediatamente
		set_deferred("monitorable", false)
		print("player")
		body.velocity.y = body.JUMP_VELOCITY
		get_parent().anim.play("hurt")

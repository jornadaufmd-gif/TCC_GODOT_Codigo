extends Button

func _on_pressed() -> void:
	Globals.coins = 0
	Globals.score = 0
	
	get_tree().change_scene_to_file("res://scene/orquestrador.tscn")

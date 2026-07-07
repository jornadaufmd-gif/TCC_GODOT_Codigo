extends Control


@onready var start_button: Button = $MarginContainer/HBoxContainer/start_button
@onready var credits_button: Button = $MarginContainer/HBoxContainer/credits_button



func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/orquestrador.tscn")



func _on_credits_button_pressed() -> void:
	get_tree().quit()

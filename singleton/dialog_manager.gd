extends Node

signal dialog_finished  # ← ADICIONADO

@onready var dialog_text_scene = preload("res://dialog_bubble/dialog_text.tscn")
var message_lines: Array[String] = []
var current_line = 0
var dialog_box
var dialog_box_positoin := Vector2.ZERO
var is_message_active := false
var can_advance_message := false

func start_message(postion: Vector2, lines: Array[String]):
	if is_message_active:
		return
	message_lines = lines
	current_line = 0
	dialog_box_positoin = postion
	show_text()
	is_message_active = true
	
func show_text():
	dialog_box = dialog_text_scene.instantiate()
	dialog_box.text_display_finished.connect(_on_all_text_displayed)
	get_tree().root.add_child(dialog_box)
	dialog_box.global_position = dialog_box_positoin
	dialog_box.display_text(message_lines[current_line])
	can_advance_message = false
	
func _on_all_text_displayed():
	can_advance_message = true
	
func _unhandled_input(event):
	if event.is_action_pressed("advance_message") and is_message_active and can_advance_message:
		dialog_box.queue_free()
		current_line += 1
		if current_line >= message_lines.size():
			is_message_active = false
			current_line = 0
			dialog_finished.emit()  # ← ADICIONADO
			return
		show_text()

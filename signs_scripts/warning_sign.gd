extends Node2D

@onready var texture: Sprite2D = $texture
@onready var area_sign: Area2D = $area_sign

var is_my_dialog_active: bool = false  # <-- flag local da placa

const lines: Array[String] = [
	"Olá, Estudante",
	"É muito bom",
	"vê-lo por aqui",
	"Espero que esteja preparado...",
	"Sua jornada está apenas...",
    "COMEÇANDO!"
]

func _unhandled_input(event):
	if area_sign.get_overlapping_bodies().size() > 0:
		texture.show()
		if event.is_action_pressed("interact") && !DialogManager.is_message_active:
			texture.hide()
			is_my_dialog_active = true  # <-- marca que FUI EU que abri
			DialogManager.start_message(global_position, lines)
	else:
		texture.hide()
		if is_my_dialog_active && DialogManager.dialog_box != null:  # <-- só fecha SE FUI EU
			DialogManager.dialog_box.queue_free()
			DialogManager.is_message_active = false
			is_my_dialog_active = false  # <-- reseta a flag

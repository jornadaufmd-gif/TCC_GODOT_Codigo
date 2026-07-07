
extends CanvasLayer

@onready var resume_btn: Button = $menu_holder/resume_btn
@onready var save_btn: Button   = $menu_holder/save
@onready var quit_btn: Button   = $menu_holder/quit_btn

var _slot_ui: CanvasLayer

func _ready() -> void:
	visible = false
	_slot_ui = load("res://SaveManager/SaveSlotUI.gd").new()
	add_child(_slot_ui)
	_slot_ui.slot_confirmed.connect(_on_slot_confirmed)
	_slot_ui.cancelled.connect(_on_slot_cancelled)
	if not save_btn.pressed.is_connected(_on_save_pressed):
		save_btn.pressed.connect(_on_save_pressed)

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		visible = true
		get_tree().paused = true
		resume_btn.grab_focus()

func _on_resume_btn_pressed() -> void:
	get_tree().paused = false
	visible = false

func _on_quit_btn_pressed() -> void:
	get_tree().quit()

func _on_save_pressed() -> void:
	_slot_ui.open(0)  # 0 = SAVE

func _on_slot_confirmed(slot_name: String, mode: int) -> void:
	if mode == 0:  # SAVE
		var player := get_tree().get_first_node_in_group("player")
		print("Player encontrado: ", player)           # ← deve mostrar o nó
		print("Coins no momento: ", Globals.coins)     # ← deve ser > 0
		print("Score no momento: ", Globals.score)
		if player:
			SaveManager.capture_player_data(player)
		if SaveManager.current_save:
			SaveManager.current_save.current_scene = \
				get_tree().current_scene.scene_file_path
		SaveManager.save_game(slot_name)
		print("Salvo no slot: ", slot_name)
		resume_btn.grab_focus()  # ← ADICIONADO: devolve o foco
	

func _on_slot_cancelled() -> void:
	resume_btn.grab_focus()  # ← ADICIONADO

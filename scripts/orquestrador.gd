extends Node

@onready var title_screen: Control = $TitleScreen
@onready var comands: Control = $Comands
@onready var selecionar_personagem: Control = $selecionarPersonagem
# ← ADICIONADO
@onready var continuar: Button = $TitleScreen/MarginContainer/HBoxContainer/VBoxContainer/Continuar
var _slot_ui: CanvasLayer
var coins := 0
var score := 0
var timer_minutes := -1  # -1 significa "não iniciado ainda"
var timer_seconds := -1

# ← ADICIONADO
func _ready() -> void:
	continuar.disabled = not SaveManager.has_any_save()
	_slot_ui = load("res://SaveManager/SaveSlotUI.gd").new()
	add_child(_slot_ui)
	_slot_ui.slot_confirmed.connect(_on_slot_confirmed)

func _on_start_button_pressed() -> void:
	SaveManager.new_game()  # ← ADICIONADO: inicia save limpo
	title_screen.visible = false
	comands.visible = false
	selecionar_personagem.visible = true

# ← ADICIONADO

func _on_continuar_pressed() -> void:
	_slot_ui.open(1)  # 1 = LOAD

func _on_credits_button_pressed() -> void:
	title_screen.visible = false
	selecionar_personagem.visible = false
	comands.visible = true

func _on_voltar_ao_menu_pressed() -> void:
	title_screen.visible = true
	comands.visible = false

func _on_quit_button_pressed() -> void:
	get_tree().quit()
	
 
func _on_slot_confirmed(slot_name: String, mode: int) -> void:
	if mode == 1:  # LOAD
		if SaveManager.load_game(slot_name):
			SaveManager.apply_to_scene(get_tree())
			get_tree().change_scene_to_file(SaveManager.current_save.current_scene)

func _on_flavio_2_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/cutscene/flavio/cutscene_fase1Flavio.tscn")
	LifeManager.resetCheckpint()
	Globals.timer_minutes = -1
	Globals.timer_seconds = -1
	LifeManager.player_heart = 3

func _on_pedro_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/forest.tscn")
	LifeManager.resetCheckpint()
	Globals.timer_minutes = -1
	Globals.timer_seconds = -1
	LifeManager.player_heart = 3
func _on_heitor_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/forestH.tscn")
	LifeManager.resetCheckpint()
	Globals.timer_minutes = -1
	Globals.timer_seconds = -1
	LifeManager.player_heart = 3
func _on_samuel_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/cutscene/samuel/cutscene_fase1Samuel.tscn")
	LifeManager.resetCheckpint()
	Globals.timer_minutes = -1
	Globals.timer_seconds = -1
	LifeManager.player_heart = 3

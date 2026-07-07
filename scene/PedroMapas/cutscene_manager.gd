extends Node

@onready var camera: Camera2D = $"../Camera"
@onready var fade: ColorRect = $"../fade"
var player

@export var npc_position_x: float = 1128.0
@export var camera_go_duration: float = 3.0   # duração indo ao NPC
@export var camera_back_duration: float = 2.0  # duração voltando

var _running := false

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	fade.color = Color(0, 0, 0, 1)
	fade.modulate.a = 0.0
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE  # ← ADICIONADO
	fade.focus_mode = Control.FOCUS_NONE   
func start_cutscene() -> void:
	if _running:
		return
	_running = true

	player.set_process(false)
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO
	camera.set_process(false)
	camera.set_physics_process(false)

	# Câmera vai até o NPC
	var t1 = create_tween()
	t1.tween_property(camera, "global_position:x", npc_position_x, camera_go_duration)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t1.finished

	await get_tree().create_timer(0.5).timeout

	# Pega a posição do NPC para o balão aparecer em cima dele
	var npc = get_tree().get_first_node_in_group("npc")
	var npc_pos = npc.global_position + Vector2(-23, 20)

	# Inicia o diálogo
	DialogManager.start_message(npc_pos, [
		" Samuel! ",
		" Se você chegar depois das 7:10... ",
		" Vai levar uma OCORÊNCIA!! "
	])

	# Espera todas as falas terminarem
	await DialogManager.dialog_finished

	_end_cutscene()
func _end_cutscene() -> void:
	# Fade out
	var t_out = create_tween()
	t_out.tween_property(fade, "modulate:a", 1.0, 1.5)
	await t_out.finished
	await get_tree().create_timer(0.8).timeout

	# Volta câmera para o player enquanto está preto
	camera.global_position = player.global_position

	# Reativa câmera e player
	camera.set_process(true)
	camera.set_physics_process(true)
	player.set_process(true)
	player.set_physics_process(true)

	# Reseta animação do player para idle
	if player.has_method("go_to_idle_state"):
		player.go_to_idle_state()

	# Fade in
	var t_in = create_tween()
	t_in.tween_property(fade, "modulate:a", 0.0, 1.0)
	await t_in.finished

	_running = false

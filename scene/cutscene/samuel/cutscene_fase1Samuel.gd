extends Node2D

@onready var anim: AnimationPlayer = $intro
@onready var fade: ColorRect = $fade
func _ready() -> void:
	fade.modulate.a = 0.0  # começa invisível via modulate
	fade.color = Color(0, 0, 0, 1)  # ← cor preta opaca
	anim.animation_finished.connect(_on_anim_finished)
	anim.play("intro")

func _start_fade() -> void:
	var tween = create_tween()
	tween.tween_property(fade, "modulate:a", 1.0, 1.5)  # 1.5s escurecendo
	await tween.finished
	await get_tree().create_timer(1.0).timeout  # ← 1 segundo de tela preta
	get_tree().change_scene_to_file("res://scene/PedroMapas/samuelNivel1.tscn")
func _on_anim_finished(_name: String) -> void:
	_start_fade()

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_pressed():
		return
	if event.is_action("ui_accept") or event.is_action("jump"):
		get_tree().change_scene_to_file("res://scene/PedroMapas/samuelNivel1.tscn")

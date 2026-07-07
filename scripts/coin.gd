extends Area2D

@onready var sound_collect: AudioStreamPlayer = $sound_collect as AudioStreamPlayer
@onready var anim: AnimatedSprite2D = $anim
@onready var collision: CollisionShape2D = $collision

var collected := false
var coins := 1
var is_dynamic := false  # ← ADICIONADO

func _ready() -> void:
	# Moedas dinâmicas (dropadas por inimigos) nunca somem pelo LifeManager
	if not is_dynamic and str(get_path()) in LifeManager.collected_coins:
		queue_free()

func _collect() -> void:
	if collected:
		return
	anim.play("collect")
	sound_collect.play()
	Globals.coins += coins
	collected = true
	collision.call_deferred("queue_free")
	# Só rastreia moedas estáticas da fase
	if not is_dynamic:
		LifeManager.collected_coins.append(str(get_path()))

func _on_body_entered(_body: Node2D) -> void:
	_collect()

func _on_area_entered(_area: Area2D) -> void:
	_collect()

func _on_anim_animation_finished() -> void:
	if anim.animation == "collect":
		queue_free()

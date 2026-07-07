extends Area2D

@onready var anim: AnimatedSprite2D = $anim

# ← ADICIONADO: variáveis do SaveManager
@export var checkpoint_id: String = "checkpoint_01"
@export var scene_path: String = ""
@export var auto_save: bool = true

enum CheckPointState {
	no_checkpoint,
	get_checkpoint,
	checkpoint
}
var status: CheckPointState

func _ready() -> void:
	if LifeManager.has_checkpoint and LifeManager.checkpoint_position == global_position:
		go_to_Checkpoint_state()
	else:
		go_to_no_Chekpoint_state()
	anim.animation_finished.connect(_on_anim_finished)

func _on_anim_finished() -> void:
	if status == CheckPointState.get_checkpoint:
		go_to_Checkpoint_state()

func go_to_no_Chekpoint_state():
	status = CheckPointState.no_checkpoint
	anim.play("no_checkpoint")

func go_to_get_Checkpoint_state():
	if status == CheckPointState.get_checkpoint:
		return
	status = CheckPointState.get_checkpoint
	anim.play("getcheckpoint")

func go_to_Checkpoint_state():
	status = CheckPointState.checkpoint
	anim.play("checkpoint")

func _on_body_entered(_body: Node2D) -> void:
	if status == CheckPointState.no_checkpoint:
		LifeManager.checkpoint_position = global_position
		LifeManager.has_checkpoint = true
		go_to_get_Checkpoint_state()

		if SaveManager.current_save == null:
			SaveManager.current_save = SaveData.new()
		SaveManager.capture_player_data(_body)
		SaveManager.current_save.checkpoint_id  = checkpoint_id
		# ← ADICIONADO: salva posição do checkpoint separado
		SaveManager.current_save.checkpoint_pos_x = global_position.x
		SaveManager.current_save.checkpoint_pos_y = global_position.y
		SaveManager.current_save.current_scene = scene_path if not scene_path.is_empty() \
			else get_tree().current_scene.scene_file_path
		if auto_save:
			SaveManager.save_game()

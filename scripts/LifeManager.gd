extends Node
var player_heart := 3
var checkpoint_position : Vector2
var has_checkpoint = false
var killed_enemies: Array[String] = []
var collected_coins: Array = []
var watched_cutscenes: Array = []
func _ready() -> void:
	print(player_heart)
	
func resetCheckpint():
	has_checkpoint = false
	checkpoint_position = Vector2.ZERO		
	
#GameManager.checkpoint_position = global_position
#GameManager.has_checkpoint = true

#codigo para adicionar um checkpoint

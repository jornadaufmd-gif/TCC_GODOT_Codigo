# SaveData.gd
class_name SaveData
extends RefCounted

# --- Identificação ---
var slot_name: String = ""
var save_label: String = ""
var timestamp: String = ""
var playtime: float = 0.0
var checkpoint_pos_x: float = 0.0
var checkpoint_pos_y: float = 0.0
var coins: int = 0
var score: int = 0
# --- Cena / Mundo ---
var current_scene: String = ""
var checkpoint_id: String = ""

# --- Posição do player ---
var player_position_x: float = 0.0
var player_position_y: float = 0.0

# --- Stats do seu jogo (mapeados do LifeManager/Globals) ---
var player_heart: int = 3          # LifeManager.player_heart
var player_life: int = 3           # player_life da fase atual
var timer_minutes: int = 0         # Globals.timer_minutes
var timer_seconds: int = 0         # Globals.timer_seconds
var killed_enemies: Array = []     # LifeManager.killed_enemies
var collected_coins: Array = []
func to_dict() -> Dictionary: #transforma o objeto em um dicionário para salvar no arquivo
	return {
		"slot_name":          slot_name,
		"save_label":         save_label,
		"timestamp":          timestamp,
		"playtime":           playtime,
		"current_scene":      current_scene,
		"checkpoint_id":      checkpoint_id,
		"player_position_x":  player_position_x,
		"player_position_y":  player_position_y,
		"player_heart":       player_heart,
		"player_life":        player_life,
		"timer_minutes":      timer_minutes,
		"timer_seconds":      timer_seconds,
		"killed_enemies":     killed_enemies,
		"checkpoint_pos_x": checkpoint_pos_x,
		"checkpoint_pos_y": checkpoint_pos_y,
		"coins": coins,
		"score": score,
		"collected_coins": collected_coins,

	}

static func from_dict(d: Dictionary) -> SaveData: #faz o caminho inverso, recria o objeto a partir do arquivo
	var s := SaveData.new()
	s.slot_name         = d.get("slot_name",         "")
	s.save_label        = d.get("save_label",        "")
	s.timestamp         = d.get("timestamp",         "")
	s.playtime          = d.get("playtime",          0.0)
	s.current_scene     = d.get("current_scene",     "")
	s.checkpoint_id     = d.get("checkpoint_id",     "")
	s.player_position_x = d.get("player_position_x", 0.0)
	s.player_position_y = d.get("player_position_y", 0.0)
	s.player_heart      = d.get("player_heart",      3)
	s.player_life       = d.get("player_life",       3)
	s.timer_minutes     = d.get("timer_minutes",     0)
	s.timer_seconds     = d.get("timer_seconds",     0)
	s.killed_enemies    = d.get("killed_enemies",    [])
	s.checkpoint_pos_x = d.get("checkpoint_pos_x", 0.0)
	s.checkpoint_pos_y = d.get("checkpoint_pos_y", 0.0)
	s.coins = d.get("coins", 0)
	s.score = d.get("score", 0)
	s.collected_coins = d.get("collected_coins", [])
	return s

func get_player_position() -> Vector2:
	return Vector2(player_position_x, player_position_y)

func set_player_position(pos: Vector2) -> void:
	player_position_x = pos.x
	player_position_y = pos.y

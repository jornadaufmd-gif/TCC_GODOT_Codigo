# SaveManager.gd
# ============================================================
#  AUTOLOAD / SINGLETON  —  adicione em:
#  Project > Project Settings > Autoload
#  Nome: SaveManager  |  Caminho: res://SaveManager.gd
# ============================================================
extends Node
 
# ---- Configuração ----
const SAVE_DIR       := "user://saves/"
const SAVE_EXT       := ".json"
const METADATA_FILE  := "user://saves/_index.json"  # índice rápido de saves
 
# ---- Sinais ----
signal game_saved(slot_name: String)
signal game_loaded(slot_name: String)
signal save_deleted(slot_name: String)
 
# ---- Estado interno ----
var current_save: SaveData = null        # save ativo no momento
var _playtime_timer: float = 0.0         # acumulador de tempo
 
 
# ================================================================
#  _ready  —  garante que a pasta de saves existe
# ================================================================
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	_playtime_timer = Time.get_ticks_msec() / 1000.0
 
 
# ================================================================
#  _process  —  não é chamado diretamente; use start_playtime_tracking()
# ================================================================
func _process(delta: float) -> void:
	if current_save != null:
		current_save.playtime += delta
 
 
# ================================================================
#  SALVAR
#  Chame sem argumento para gerar um slot com timestamp automático.
#  Ex: SaveManager.save_game()
#      SaveManager.save_game("quicksave")
# ================================================================
func save_game(slot_name: String = "slot_1") -> bool:
	if current_save == null:
		push_error("SaveManager: current_save está vazio. Preencha os dados antes de salvar.")
		return false
 
	# Gera nome do slot se não fornecido
	if slot_name.is_empty():
		slot_name = _generate_slot_name()
 
	current_save.slot_name = slot_name
	current_save.timestamp = Time.get_datetime_string_from_system()
 
	# Gera label legível se ainda não tiver
	if current_save.save_label.is_empty():
		current_save.save_label = _format_label(current_save.timestamp)
 
	var path := SAVE_DIR + slot_name + SAVE_EXT
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: não foi possível abrir para escrita: %s — erro %d" % [path, FileAccess.get_open_error()])
		return false
 
	file.store_string(JSON.stringify(current_save.to_dict(), "\t"))
	file.close()
 
	_update_index(slot_name, current_save)
	game_saved.emit(slot_name)
	print("SaveManager ✔ Salvo em: ", path)
	return true
 
 
# ================================================================
#  CARREGAR
#  Preenche current_save e retorna true em caso de sucesso.
#  Ex: SaveManager.load_game("save_20240101_120000")
# ================================================================
func load_game(slot_name: String) -> bool:
	var path := SAVE_DIR + slot_name + SAVE_EXT
	if not FileAccess.file_exists(path):
		push_error("SaveManager: arquivo não encontrado: " + path)
		return false
 
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("SaveManager: erro ao abrir: %s — erro %d" % [path, FileAccess.get_open_error()])
		return false
 
	var raw := file.get_as_text()
	file.close()
 
	var json := JSON.new()
	if json.parse(raw) != OK:
		push_error("SaveManager: JSON inválido em: " + path)
		return false
 
	current_save = SaveData.from_dict(json.get_data())
	game_loaded.emit(slot_name)
	print("SaveManager ✔ Carregado: ", slot_name)
	return true
 
 
# ================================================================
#  DELETAR
# ================================================================
func delete_save(slot_name: String) -> bool:
	var path := SAVE_DIR + slot_name + SAVE_EXT

	if not FileAccess.file_exists(path):
		return false

	DirAccess.remove_absolute(path)
	_remove_from_index(slot_name)
	save_deleted.emit(slot_name)
	print("SaveManager ✔ Deletado: ", slot_name)
	return true
 
 
# ================================================================
#  LISTAR TODOS OS SAVES
#  Retorna Array de Dictionarys ordenados do mais recente ao mais antigo.
#  Cada dict tem: slot_name, save_label, timestamp, playtime,
#                 current_scene, level
# ================================================================
func get_all_saves() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	var dir := DirAccess.open(SAVE_DIR)
	if dir == null:
		return list
 
	dir.list_dir_begin()
	var fname := dir.get_next()
	while fname != "":
		if not dir.current_is_dir() and fname.ends_with(SAVE_EXT):
			var slot := fname.get_basename()
			var meta := _read_metadata(SAVE_DIR + fname)
			meta["slot_name"] = slot
			list.append(meta)
		fname = dir.get_next()
	dir.list_dir_end()
 
	# Mais recente primeiro
	list.sort_custom(func(a, b): return a.get("timestamp","") > b.get("timestamp",""))
	return list
 
 
# ================================================================
#  NOVO JOGO  —  cria um SaveData limpo
# ================================================================
func new_game(start_scene: String = "") -> void:
	current_save = SaveData.new()
	current_save.current_scene = start_scene
	set_process(true)
 
 
# ================================================================
#  HAS SAVE  —  verifica se existe ao menos um save
# ================================================================
func has_any_save() -> bool:
	return get_all_saves().size() > 0
 
 
# ================================================================
#  APLICAR SAVE NA CENA  —  chame após load_game() e mudar de cena
#  Exemplo:
#    if SaveManager.load_game(slot):
#        get_tree().change_scene_to_file(SaveManager.current_save.current_scene)
#        await get_tree().process_frame
#        SaveManager.apply_to_scene(get_tree())
# ================================================================
func apply_to_scene(tree: SceneTree) -> void:
	if current_save == null:
		return

	LifeManager.player_heart        = current_save.player_heart
	LifeManager.has_checkpoint      = current_save.checkpoint_id != ""
	# ← USA checkpoint_pos, não player_pos
	LifeManager.checkpoint_position = Vector2(
		current_save.checkpoint_pos_x,
		current_save.checkpoint_pos_y
	)

	LifeManager.killed_enemies.clear()
	for enemy in current_save.killed_enemies:
		LifeManager.killed_enemies.append(enemy)
		
	LifeManager.collected_coins.clear()
	for coin in current_save.collected_coins:
		LifeManager.collected_coins.append(coin)	

	Globals.timer_minutes = current_save.timer_minutes
	Globals.timer_seconds = current_save.timer_seconds
	Globals.coins = current_save.coins
	Globals.score = current_save.score

	var player := tree.get_first_node_in_group("player")
	if player and "player_life" in player:
		player.player_life = current_save.player_life

	set_process(true)
 
# ================================================================
#  CAPTURAR DADOS DO PLAYER  —  chame antes de save_game()
# ================================================================
func capture_player_data(player: Node) -> void:
	if current_save == null:
		current_save = SaveData.new()

	current_save.set_player_position(player.global_position)

	if "player_life" in player:
		current_save.player_life = player.player_life

	current_save.player_heart  = LifeManager.player_heart
	current_save.timer_minutes = Globals.timer_minutes
	current_save.timer_seconds = Globals.timer_seconds
	current_save.coins         = Globals.coins
	current_save.score         = Globals.score

	# ← CORRIGIDO: limpa o save, não o LifeManager
	current_save.killed_enemies.clear()
	for enemy in LifeManager.killed_enemies:
		current_save.killed_enemies.append(enemy)
		
	current_save.collected_coins.clear()
	for coin in LifeManager.collected_coins:
		current_save.collected_coins.append(coin)	
# ================================================================
#  UTILITÁRIOS PRIVADOS
# ================================================================
func _generate_slot_name() -> String:
	var dt := Time.get_datetime_dict_from_system()
	return "save_%04d%02d%02d_%02d%02d%02d" % [
		dt.year, dt.month, dt.day, dt.hour, dt.minute, dt.second
	]
 
func _format_label(ts: String) -> String:
	# "2024-07-15 14:32:01"  →  "15/07/2024 14:32"
	if ts.length() < 16:
		return ts
	var date := ts.substr(0, 10).split("-")
	var time := ts.substr(11, 5)
	if date.size() == 3:
		return "%s/%s/%s %s" % [date[2], date[1], date[0], time]
	return ts
 
func _read_metadata(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK:
		return {}
	file.close()
	var d: Dictionary = json.get_data()
	return {
		"save_label":    d.get("save_label",    ""),
		"timestamp":     d.get("timestamp",     ""),
		"playtime":      d.get("playtime",      0.0),
		"current_scene": d.get("current_scene", ""),
		"level":         d.get("level",         1),
	}
 
func _update_index(_slot: String, _save: SaveData) -> void:
	pass   # Reservado para índice futuro
 
func _remove_from_index(_slot: String) -> void:
	pass   # Reservado para índice futuro
	
func get_save_by_slot(slot_name: String) -> Dictionary:
	var path = SAVE_DIR + slot_name + SAVE_EXT
	if not FileAccess.file_exists(path):
		return {}
	
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	
	var json = JSON.new()
	var text = file.get_as_text()
	file.close()
	
	if json.parse(text) == OK:
		return json.get_data()
	
	return {}

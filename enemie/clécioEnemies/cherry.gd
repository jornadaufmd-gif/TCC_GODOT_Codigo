extends EnemyBase

func _ready() -> void:
	coin_offset = Vector2(0, -6)  # ajusta o valor aqui
	anim.animation_finished.connect(_on_death)
	wall_detector = $wall_detector
	texture = $anim
	
func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	movement(delta)
	flip_direcitionE()
	
func _on_death():
	drop_coin()
	kill_air_enemy()

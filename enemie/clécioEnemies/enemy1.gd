extends EnemyBase

func _ready() -> void:	
	wall_detector = $wall_detector
	texture = $texture
	anim.animation_finished.connect(_on_death)	
func _physics_process(delta):
	_apply_gravity(delta)
	movement(delta)
	flip_direction()
func _on_death(anim_name: StringName):
	drop_coin()
	kill_ground_enemy(anim_name)

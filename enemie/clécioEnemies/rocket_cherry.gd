extends EnemyBase

@onready var spawn_enemy: Marker2D = $"../spawn_enemy"

func _ready() -> void:
	spawn_instance = preload("res://enemie/clécioEnemies/cherry.tscn")
	spawn_instance_position = spawn_enemy
	can_spawn = true                          # ← antes do super
	anim.animation_finished.connect(_on_death)
	super._ready()   
	
func _on_death():
	# desativa a hitbox do BasePatrol pai
	var hitbox = get_parent().get_node_or_null("hitbox")
	if hitbox:
		hitbox.set_deferred("monitoring", false)
		hitbox.set_deferred("monitorable", false)
	kill_air_enemy()

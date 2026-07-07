extends CharacterBody2D

const FIREBALL = preload("uid://sw1gkku8hp7y")
@onready var anim: AnimationPlayer = $anim
@onready var fireball_spawn_point: Marker2D = $fireball_spawn_point
@onready var ground_detector: RayCast2D = $ground_detector
@onready var player_detector: RayCast2D = $player_detector
@onready var sprite: Sprite2D = $sprite
@onready var hurt_sprite: Sprite2D = $sprite/hurt_sprite


var move_speed := 30.0
var direction := 1
var health_points := 3

enum EnemyState {
	PATROL,
	ATTACK,
	HURT
}	
var current_state = EnemyState.PATROL
@export var target : CharacterBody2D

func _physics_process(_delta):
	match(current_state):
		EnemyState.PATROL:
			patrol_state()
		EnemyState.ATTACK:
			attack_state()

func patrol_state():
	anim.play("running")
	if is_on_wall():
		flip_enemy()
	if  not ground_detector.is_colliding():
		flip_enemy()
	
	if player_detector.is_colliding():
		change_state(EnemyState.ATTACK)
	
	velocity.x = move_speed * direction
	
	move_and_slide()
func attack_state():
	anim.play("shooting") 
	if not player_detector.is_colliding():
		change_state(EnemyState.PATROL)
func hurt_state():
	anim.play("hurt")
	hurt_sprite.visible = true
	await get_tree().create_timer(0.3).timeout
	$hitbox.monitoring = true  # reabilita aqui
	health_points -= 1         # bug fix também aplicado
	hurt_sprite.visible = false
	if health_points <= 0:
		queue_free()
		return
	change_state(EnemyState.PATROL)
		
func change_state(state):
	current_state = state
func flip_enemy():
	direction *= -1
	sprite.scale.x *= -1
	player_detector.scale.x *= -1
	fireball_spawn_point.position.x *= -1

func spawn_fireball():
	var new_fireball = FIREBALL.instantiate()
	if sign(fireball_spawn_point.position.x) == 1:
		new_fireball.set_direction(1)
	else:
		new_fireball.set_direction(-1)
		
	add_sibling(new_fireball)
	new_fireball.global_position = fireball_spawn_point.global_position


func _on_hitbox_body_entered(_body: Node2D) -> void:
	if current_state == EnemyState.HURT:
		return
	
	change_state(EnemyState.HURT)
	hurt_state()

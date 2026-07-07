extends CharacterBody2D
enum CarroState {
	walk,
	hurt
}
const coin = preload("res://scene/coin.tscn")
const PATROL_RANGE = 100.0
const WALK_STAGES = 3  # quantidade de animações walk_1, walk_2, walk_3
@export var enemy_score := 100
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $hitbox
@onready var wall_detector: RayCast2D = $WallDetector
@export var SPEED = 55.0
const JUMP_VELOCITY = -400.0
var status: CarroState
var direction = -1
var start_position: Vector2
var spawn_coin
var damage_stage = 0  # 0 = walk_1 (intacto), sobe a cada hit até WALK_STAGES

func die():
	LifeManager.killed_enemies.append(str(get_path()))  # ← str()
	queue_free()

func _ready() -> void:
	start_position = global_position
	go_to_walk_state()
	spawn_coin = false
	if str(get_path()) in LifeManager.killed_enemies:  # ← str()
		queue_free()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	match status:
		CarroState.walk:
			walk_state(delta)
		CarroState.hurt:
			hurt_state(delta)
	move_and_slide()

func go_to_walk_state():
	status = CarroState.walk
	play_walk_animation()

func play_walk_animation():
	anim.play("walk_" + str(damage_stage + 1))  # walk_1, walk_2, walk_3

func go_to_hurt_state():
	status = CarroState.hurt
	anim.play("hurt")
	hitbox.process_mode = Node.PROCESS_MODE_DISABLED
	Globals.score += enemy_score
	var fade_out_tween = create_tween()
	fade_out_tween.tween_property(anim, "modulate:a", 0, 5)
	fade_out_tween.tween_callback(die)  # ← adiciona essa linha
	drop_coin()

func walk_state(_delta):
	velocity.x = SPEED * direction
	var distance_from_start = global_position.x - start_position.x
	if distance_from_start >= PATROL_RANGE and direction == 1:
		direction = -1
		scale.x *= -1
	elif distance_from_start <= -PATROL_RANGE and direction == -1:
		direction = 1
		scale.x *= -1

func hurt_state(_delta):
	velocity = Vector2.ZERO

func take_damage():
	if damage_stage < WALK_STAGES - 1:
		# ainda não chegou no último estágio de deformação (walk_3), 
		# só deforma mais um pouco e continua patrulhando
		damage_stage += 1
		play_walk_animation()
	else:
		# já está no walk_3, esse golpe final quebra o carro de vez
		spawn_coin = true
		go_to_hurt_state()

func drop_coin():
	if spawn_coin == true:
		var coin_drop = coin.instantiate()
		coin_drop.is_dynamic = true  # ← ADICIONADO
		get_parent().call_deferred("add_child", coin_drop)
		coin_drop.set_deferred("global_position", global_position + Vector2(0, 9))

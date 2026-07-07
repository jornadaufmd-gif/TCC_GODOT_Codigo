extends CharacterBody2D

enum LulaState {
	walk,
	hurt
}

@export var enemy_score := 100
@onready var anim: AnimatedSprite2D = $anim
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var wall_detector: RayCast2D = $WallDetector
@onready var ground_detector: RayCast2D = $GroundDetector




const SPEED = 25.0
const JUMP_VELOCITY = -400.0

var status: LulaState

var direction = 1

func _ready() -> void:
	go_to_walk_state()
	
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	match status:
		LulaState.walk:
			walk_state(delta)
		LulaState.hurt:
			hurt_state(delta)
	move_and_slide() 
	
func go_to_walk_state():
	status = LulaState.walk
	anim.play("walk")
	
func go_to_hurt_state():
	status = LulaState.hurt	
	anim.play("hurt")

	Globals.score += enemy_score
	var fade_out_tween = create_tween()
	fade_out_tween.tween_property(anim, "modulate:a", 0, 1) #enquanto o bloco vai caindo a sua opacidade some junto		
	
func walk_state(_delta):
	
	
	velocity.x = SPEED * direction # se for positivo ele anda pra esquerda se for negativo ele anda para a direita
	
	if wall_detector.is_colliding():
		direction *= -1 #faz com que ande para o outro lado quando detecta uma parede
		wall_detector.scale.x *= -1	
		
	if direction == 1:
		anim.flip_h = false
	else:
		anim.flip_h = true
		
		
func hurt_state(_delta):
	velocity = Vector2.ZERO		
	
func take_damage():
	go_to_hurt_state()	
	

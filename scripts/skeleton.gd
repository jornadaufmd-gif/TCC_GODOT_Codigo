extends CharacterBody2D

enum SkeletonState {
	walk,
	attack,
	hurt
}
const coin = preload("res://scene/coin.tscn")
const SPINNING_BONE = preload("res://entities/spinning_bone.tscn")
@export var enemy_score := 100
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $hitbox
@onready var wall_detector: RayCast2D = $WallDetector
@onready var ground_detector: RayCast2D = $GroundDetector
@onready var player_detector: RayCast2D = $PlayerDetector
@onready var bone_start_position: Node2D = $BoneStartPosition
const SPEED = 20.0
const JUMP_VELOCITY = -400.0

var status: SkeletonState

var direction = 1
var can_throw = true
var spawn_coin 

func die():
	LifeManager.killed_enemies.append(str(get_path()))  # ← str()
	queue_free()

func _ready() -> void:
	go_to_walk_state()
	spawn_coin = false
	if str(get_path()) in LifeManager.killed_enemies:  # ← str()
		queue_free()
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	match status:
		SkeletonState.walk:
			walk_state(delta)
		SkeletonState.attack:
			attack_state(delta)
		SkeletonState.hurt:
			hurt_state(delta)
	move_and_slide() 
func go_to_walk_state():
	status = SkeletonState.walk
	anim.play("walk")
func go_to_hurt_state():
	status = SkeletonState.hurt	
	anim.play("hurt")
	hitbox.process_mode = Node.PROCESS_MODE_DISABLED
	Globals.score += enemy_score
	var fade_out_tween = create_tween()
	fade_out_tween.tween_property(anim, "modulate:a", 0, 1)
	fade_out_tween.tween_callback(die)  # ← adiciona essa linha
	drop_coin()
func go_to_attack_state():
	status = SkeletonState.attack
	anim.play("attack")
	velocity = Vector2.ZERO
	can_throw = true
func walk_state(_delta):
	
	if anim.frame == 3 or anim.frame == 4: #só roda a animaçao quando tiver no frame 3 ou 4 dando uma visualizaçao de parada i ida
		velocity.x = SPEED * direction # se for positivo ele anda pra esquerda se for negativo ele anda para a direita
	else:
		velocity.x = 0
	if wall_detector.is_colliding():
		direction *= -1 #faz com que ande para o outro lado quando detecta uma parede
		scale.x *= -1 #faz com que a animação do skeleto mude de lado quando detectar uma parede
	
	if not ground_detector.is_colliding(): #quando nao estiver colidindo (nao estiver chao na frente)
		direction *= -1 
		scale.x *= -1 
	
	if player_detector.is_colliding():
		go_to_attack_state()
		return
func hurt_state(_delta):
	velocity = Vector2.ZERO
func attack_state(_delta):
	if anim.frame == 2 && can_throw: #faz com que apenas um oso seja atacado por vez
		throw_bone()
		can_throw = false
func take_damage():
	spawn_coin = true
	go_to_hurt_state()
func drop_coin():
	if spawn_coin == true:
		var coin_drop = coin.instantiate()
		coin_drop.is_dynamic = true  # ← ADICIONADO
		get_parent().call_deferred("add_child", coin_drop)
		coin_drop.set_deferred("global_position", global_position + Vector2(0, 9))
func throw_bone():
	var new_bone = SPINNING_BONE.instantiate()#isso cria a instancia do osso
	add_sibling(new_bone)#posicionando ele dentro da cena
	new_bone.position = bone_start_position.global_position #self identifica a posição sendo o de quem esta sendo escrito o script
	new_bone.set_direction(self.direction) #direçao da caveira
func _on_animated_sprite_2d_animation_finished() -> void: #quando a animaçao acabar entra na func
	if anim.animation == "attack":
		go_to_walk_state()

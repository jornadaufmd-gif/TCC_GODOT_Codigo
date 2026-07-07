extends CharacterBody2D
func _ready() -> void:
	add_to_group("player")
	anim.modulate = Color(1, 1, 1, 1)
	go_to_idle_state()
	set_large_collider()
	anim.z_index = 1
	if LifeManager.has_checkpoint:
		global_position = LifeManager.checkpoint_position
	# ← ADICIONADO: restaura vidas do save ao continuar
	if SaveManager.current_save != null:
		player_life = SaveManager.current_save.player_life
		
enum PlayerState { #dando um numero para as ações do player
	idle, #1
	walk, #2
	jump, #3
	fall, #4
	duck, #5
	slide, #6
	wall, #7
	swimming, #8
	pose,#9
	dedo, #10
	hurt #11
}

@onready var jump_sound: AudioStreamPlayer = $Jump_sound as AudioStreamPlayer
@onready var hurtbox_collision_shape: CollisionShape2D = $hurtbox/CollisionShape2D
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var reload_timer: Timer = $reloadTimer
@onready var hitbox_collision_shape: CollisionShape2D = $hitbox/CollisionShape2D
@onready var leftwalldetector: RayCast2D = $leftwalldetector
@onready var rightwalldetector: RayCast2D = $rightwalldetector
#"onready" quando terminar de carregar os nos, busca referencia
#"var" criando nova variavel
#"AnimatedSprite2D" é o tipo dessa variavel 
#"$AnimatedSprite2D" é o caminho, na arvore player ele busca pelo nó animated...
@export var wall_jump_velocity = 250
@export var wall_acceleration = 40
@export var max_speed = 100.0
@export var acceleration = 250
@export var decelaration = 500
@export var slide_decelaration = 75
@export var water_max_speed = 100
@export var water_acceleration = 200
@export var water_deacceleration = 150
@export var water_jump_force = -100
const JUMP_VELOCITY = -300.0
var direction = 0
var status: PlayerState #variavel so recebe oq esta no enum playerstate
var jump_count = 0
@export var max_jump_count = 2
@export var player_life := 3

var knockback_vector := Vector2.ZERO




func load_stats(save: SaveData) -> void:
	player_life = save.player_life
	
func _physics_process(delta: float) -> void: #func chamada a cada frame do sistema

	match status: # ESSENCIAL 
		PlayerState.idle:
			idle_state(delta)
		PlayerState.walk:
			walk_state(delta)
		PlayerState.jump:
			jump_state(delta)
		PlayerState.fall:
			fall_state(delta)
		PlayerState.duck:
			duck_state(delta)	
		PlayerState.slide:
			slide_state(delta)
		PlayerState.wall:
			wall_state(delta)
		PlayerState.swimming:
			swimming_state(delta)
		PlayerState.pose:
			pose_state(delta)
		PlayerState.dedo:
			dedo_state(delta)
		PlayerState.hurt:
			hurt_state(delta)	
		
			
			
	move_and_slide() #parte do template da fisíca (calcula a posição do player a partir da fisíca)


#_____________________________MAQUINA DE ESTADOS DO PLAYER_____________________________________________________

func go_to_walk_state():
	status = PlayerState.walk
	anim.play("walk")
func go_to_jump_state():
	status = PlayerState.jump
	anim.play("jump")
	velocity.y = JUMP_VELOCITY
	jump_count += 1
	
func go_to_idle_state():
	status = PlayerState.idle
	anim.play("idle")
	
func go_to_fall_state(): 
	status = PlayerState.fall
	anim.play("fall")
func go_to_duck_state():
	status = PlayerState.duck
	anim.play("duck")
	set_samll_collider()	
func exit_from_duck_state():
	set_large_collider()
func go_to_slide_state():
	status = PlayerState.slide
	anim.play("slide")
	set_samll_collider_slide()	
func exit_from_slide_state():
	set_large_collider()
func go_to_wall_state():
	status = PlayerState.wall
	anim.play("wall")
	velocity = Vector2.ZERO
	set_anim_collider_wall()
func go_to_swimming_state(): 

	status = PlayerState.swimming
	anim.play("swimming")
	velocity.y = min(velocity.y, 150)
	
func go_to_pose_state():
	status = PlayerState.pose
	anim.play("pose")
func go_to_dedo_state():
	status = PlayerState.dedo
	anim.play("dedo")	
func go_to_hurt_state():
	
	if status == PlayerState.hurt:
		return
	
	status = PlayerState.hurt
	anim.play("hurt")
	velocity.x = 0
	hitbox_collision_shape.process_mode = Node.PROCESS_MODE_DISABLED
	collision_shape.process_mode = Node.PROCESS_MODE_DISABLED
	hurtbox_collision_shape.process_mode = Node.PROCESS_MODE_DISABLED
	reload_timer.start()
	#-------------------------func _state--------------------------------------------------
func duck_state(delta):
	update_direction()
	apply_gravity(delta)
	velocity.x = move_toward(velocity.x, 0, 800 * delta)
	if Input.is_action_just_released("duck"):
		exit_from_duck_state()
		go_to_idle_state()
		return
		
	if Input.is_action_just_released("slide"):
		exit_from_duck_state()
		go_to_idle_state()
		return
func idle_state(delta):
	anim.z_index = 1
	apply_gravity(delta)
	move(delta)
	
	if Input.is_action_just_pressed("pose"):
		go_to_pose_state()
		return
	if Input.is_action_just_pressed("dedo"):
		go_to_dedo_state()
		return	
	
	if Input.is_action_just_pressed("jump"):
		go_to_jump_state()
		jump_sound.play()
		return	
	if Input.is_action_pressed("duck"):
		go_to_duck_state()
		return
	if velocity.x != 0:
		go_to_walk_state()
		return
func walk_state(delta):
	anim.z_index = 1

	move(delta)
	apply_gravity(delta)
	if Input.is_action_just_pressed("jump"):
		go_to_jump_state()
		jump_sound.play()
		return
	if Input.is_action_just_pressed("slide"):
		go_to_slide_state()
		return
	
	if Input.is_action_just_pressed("duck"):
		go_to_duck_state()
		return
	
	if velocity.x == 0:
		go_to_idle_state()
		return
	
		
	if !is_on_floor():
		jump_count += 1 # "!" se ele nao esta no chao ele volta para a função de cair 
		go_to_fall_state()
		return
func fall_state(delta):
	move(delta)
	apply_gravity(delta)
	if Input.is_action_just_pressed("jump") && can_jump(): #se o jump count for menor que o max o jogador pula denovo
		go_to_jump_state()
		jump_sound.play()
		return
	
	if is_on_floor():
		jump_count = 0;
		if velocity.x == 0:
			go_to_idle_state()
		else:
			go_to_walk_state()
		return
		
	if (leftwalldetector.is_colliding() or rightwalldetector.is_colliding()) && is_on_wall() :
		go_to_wall_state()
		return
func jump_state(delta):
	move(delta)
	apply_gravity(delta)
	if Input.is_action_just_pressed("jump") && can_jump(): #se o jump count for menor que o max o jogador pula denovo
		go_to_jump_state()
		jump_sound.play()
		return
	if velocity.y > 0:
		go_to_fall_state()
		return
func slide_state(delta):
	velocity.x = move_toward(velocity.x, 0, slide_decelaration * delta)
	apply_gravity(delta)
	if Input.is_action_just_released("slide"):
		exit_from_slide_state()
		go_to_walk_state()
		return
		
	if velocity.x == 0:
		exit_from_slide_state()
		go_to_duck_state()
		return
func wall_state(delta):
	
	velocity.y += wall_acceleration * delta
	
	if leftwalldetector.is_colliding():
		anim.flip_h = true
		direction = 1 #1 positivo faz ele andar para direita
		anim.position.x = 1
		set_anim_collider_wall()
	elif rightwalldetector.is_colliding():
		anim.flip_h = false
		direction = -1
		anim.position.x = -1
		set_anim_collider_wall()
	else:
		anim.z_index = 1
		go_to_fall_state()
		return
		
	if is_on_floor():
		set_large_collider()
		go_to_idle_state()
		return	
		
	if Input.is_action_just_pressed("jump"):
		velocity.x = wall_jump_velocity * direction	
		go_to_jump_state()
		jump_sound.play()
func swimming_state(delta):
	update_direction()
	
	if direction:
		velocity.x = move_toward(velocity.x, water_max_speed * direction, water_acceleration * delta) 
	else:
		velocity.x = move_toward(velocity.x, 0 ,water_deacceleration * delta)
	
#	var vertical_direction = Input.get_axis("jump", "duck")
#		if vertical_direction:
#		velocity.y = move_toward(velocity.y, 100 * vertical_direction, 200 * delta)
#	else:
#		velocity.y = move_toward(velocity.y, 0, water_deacceleration * delta)
		
	velocity.y += water_acceleration * delta
	velocity.y = min(velocity.y, water_max_speed) #min cria um limitador de velocidade max
	
	if Input.is_action_just_pressed("jump"):
		velocity.y = water_jump_force #vai pra cima
		jump_sound.play()
	anim.z_index = 1
func dedo_state(delta):
	update_direction()
	apply_gravity(delta)
	
	if Input.is_action_just_released("dedo"):
		go_to_idle_state()
		return	
func pose_state(delta):
	update_direction()
	apply_gravity(delta)
	
	if Input.is_action_just_released("pose"):
		go_to_idle_state()
		return	
func hurt_state(delta):
	apply_gravity(delta)
	
#-----------------------------------------------------------------------------	
func move(delta): #sempre que acionada vai atualizar a velocidade do player em x
	update_direction()
	
	if direction:
		velocity.x = move_toward(velocity.x, direction * max_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, decelaration * delta)	
			
	if knockback_vector != Vector2.ZERO:
		velocity = knockback_vector	
func apply_gravity(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta #delta calibra a velocidade para que ela seja constante em todos os pcs (nao depende da taxa de atualização do computador)
func update_direction():
	direction = Input.get_axis("left", "right")
	
	if direction < 0:
		anim.flip_h = true # vira o persongem para a esquerda
	elif direction > 0:
		anim.flip_h = false # vira o personagem para a direita
func can_jump() -> bool: #a função da um retorno de verdadeiro ou falso 
	return jump_count < max_jump_count 
func set_samll_collider():
	collision_shape.shape.radius = 4
	collision_shape.shape.height = 10
	collision_shape.position.y = 3
	
	hitbox_collision_shape.shape.size.y = 8
	hitbox_collision_shape.position.y = 3

	hurtbox_collision_shape.shape.size.y = 8
	hurtbox_collision_shape.position.y = 3
	
	anim.position.y = 2
func set_samll_collider_slide():
	collision_shape.shape.radius = 4
	collision_shape.shape.height = 10
	collision_shape.position.y = 3
	
	hitbox_collision_shape.shape.size.y = 8
	hitbox_collision_shape.position.y = 3
	
	hurtbox_collision_shape.shape.size.y = 8
	hurtbox_collision_shape.position.y = 3
	
	anim.position.y = 5
func set_anim_collider_wall():	
	anim.z_index = 10
func set_large_collider():
	collision_shape.shape.radius = 4
	collision_shape.shape.height = 16
	collision_shape.position.y = 0

	hitbox_collision_shape.shape.size.y = 16
	hitbox_collision_shape.position.y = 0
	
	hurtbox_collision_shape.shape.size.y = 15
	hurtbox_collision_shape.position.y = -1.5
	
	anim.position.y = 0
func _on_hitbox_area_entered(area: Area2D) -> void:
	print("area hit: ", area.name, " | groups: ", area.get_groups())
	if area.is_in_group("Enemies"):
		if velocity.y <= 0:
			player_life -= 1
			print(player_life)
		take_damaege()
		hit_enemy(area)
	elif area.is_in_group("LethalArea"):
		player_life -= 1
		print(player_life)
		take_damaege()
		hit_LethalArea()
		return
func _on_hitbox_body_entered(body: Node2D) -> void: #funçao tomando dano de uma lethalarea
	print("body hit: ", body.name, " | groups: ", body.get_groups())
	if body.is_in_group("LethalArea"):
		if status == PlayerState.hurt:
			return
		velocity.y = JUMP_VELOCITY
		player_life = 0
		take_damaege()
		go_to_hurt_state()
	elif body.is_in_group("water"):
		go_to_swimming_state()
		set_samll_collider()
func _on_hitbox_body_exited(body: Node2D) -> void:
	if body.is_in_group("water"):
		go_to_jump_state()
		set_large_collider()
func hit_enemy(area: Area2D): 
	if velocity.y > 0:
		var parent = area.get_parent()
		# Só chama take_damage se o pai realmente tiver essa função
		if parent.has_method("take_damage"):
			parent.take_damage()
		anim.modulate = Color(1, 1, 1, 1)
		go_to_jump_state()
	else:
		if player_life < 1:
			go_to_hurt_state()
		else:
			var knockback_dir = sign(global_position.x - area.global_position.x)
			take_damaege(Vector2(knockback_dir * 200, -200))
			
func take_damaege(knockback_force := Vector2.ZERO, duration := 0.25):
	if player_life <= 0:
		LifeManager.player_heart -= 1
		print("Hearts:", LifeManager.player_heart)
		if LifeManager.player_heart <= 0:
			Globals.timer_minutes = -1
			Globals.timer_seconds = -1
			await get_tree().create_timer(0.5).timeout
			call_deferred("_go_to_gameover")
		else:
			await get_tree().create_timer(0.5).timeout
			call_deferred("_reload_scene")
			
		return
	
	var tween = create_tween()
	
	anim.modulate = Color(1, 0, 0, 1)
	tween.tween_interval(0.1)
	tween.tween_property(anim, "modulate", Color(1, 1, 1, 1), 0.3)
	
	if knockback_force != Vector2.ZERO:
		knockback_vector = knockback_force
		var knockback_tween := get_tree().create_tween()
		knockback_tween.tween_property(self, "knockback_vector", Vector2.ZERO, duration)	
func _reload_scene():
	get_tree().reload_current_scene()
func _go_to_gameover():
	LifeManager.killed_enemies.clear()
	get_tree().change_scene_to_file("res://scene/finalDoJogo.tscn")
func hit_LethalArea():
	if player_life < 1:
		go_to_hurt_state()
	else:
			take_damaege(Vector2(200,-200))
func _on_reload_timer_timeout() -> void:
	get_tree().reload_current_scene()
func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemiesCelcio"):
		player_life -= 1
		take_damaege()
		print(player_life)
		if player_life < 1:
			go_to_hurt_state()
		else:
			var knockback_dir = sign(global_position.x - body.global_position.x)
			take_damaege(Vector2(knockback_dir * 200, -200))
	if body.is_in_group("projetil"):
		player_life -= 1
		take_damaege()
		print(player_life)
		body.queue_free()
		if player_life < 1:
			go_to_hurt_state()
		else:
			var knockback_dir = sign(global_position.x - body.global_position.x)
			take_damaege(Vector2(knockback_dir * 200, -200))		
	

func _on_hurtbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("enemiesCelcio"):
		player_life -= 1
		take_damaege()
		print(player_life)
		if player_life < 1:
			go_to_hurt_state()
		else:
			var knockback_dir = sign(global_position.x - area.global_position.x)
			take_damaege(Vector2(knockback_dir * 200, -200))

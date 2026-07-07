extends StaticBody2D

@onready var area_2d: Area2D = $Area2D
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var brokentimer: Timer = $brokentimer
@onready var blockreset: Timer = $blockreset
var start_position: Vector2
var is_broken = false #variavel buleana

func _ready() -> void:
	start_position = global_position
	
	
func _process(_delta: float) -> void:
	if is_broken:
		return
		
	var bodies = area_2d.get_overlapping_bodies() #retorna todos os corpos que estao naquela area 
	for body in bodies: #vai percorrer a lista bodies e cada corpo que ele achar vai colocar em body
		var player: CharacterBody2D = body
		if player.is_on_floor():
			is_broken = true
			anim.play("broken")
			brokentimer.start()

func _on_brokentimer_timeout() -> void:
	anim.play("falling")
	collision_layer = 0 #nao tera colisao com nada
	
	var final_posiiton = global_position + Vector2.DOWN * 40 #derruba o bloco dando uma impressao de queda
	var fall_tween = create_tween()
	fall_tween.set_trans(Tween.TRANS_QUAD)
	fall_tween.set_ease(Tween.EASE_IN)
	fall_tween.tween_property(self, "global_position", final_posiiton, 0.5)

	var fade_out_tween = create_tween()
	fade_out_tween.tween_property(anim, "modulate:a", 0, 0.5) #enquanto o bloco vai caindo a sua opacidade some junto
	blockreset.start()
	
	
func _on_blockreset_timeout() -> void:
	is_broken = false
	anim.play("default")
	collision_layer = 1
	global_position = start_position
	var fade_in_tween = create_tween()
	fade_in_tween.tween_property(anim, "modulate:a", 1, 0.5)#volta o modulate alpha para sua cor normal

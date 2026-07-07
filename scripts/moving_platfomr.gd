extends AnimatableBody2D

@onready var target: Sprite2D = $Target

@export var time = 3

func _ready() -> void:
	
	target.visible = false
	
	var tween = create_tween() #pasiçao inicial e posiçao final: cria a animça entre os dois pontos
	#ex: tween 1 && 8 ele iria cria a sequencia 2,3,4,5,6,7
	
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "global_position", target.global_position, time) #pega a posição da plataforma na cena e se move até a posiçao do target 
	tween.tween_property(self, "global_position", global_position, time)
	tween.set_loops()#se eu deixar em branco = infinito
	

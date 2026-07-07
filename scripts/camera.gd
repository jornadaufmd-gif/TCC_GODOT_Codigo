extends Camera2D

var target: Node2D
#um objeto no jogo 
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_target()
		


# func cahmada em tds os framesCalled every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	position = target.position 
	#mudando a posição da camera para a do player



func get_target():
	var nodes = get_tree().get_nodes_in_group("player")
	if nodes.size() == 0:
		push_error("jogador nao encontrado")
		return
		
	target = nodes[0]
	#/|\ colchetes indicam a posição de um elemento dentro da lista
	# |

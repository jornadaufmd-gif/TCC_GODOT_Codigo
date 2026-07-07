extends Area2D
var triggered := false

func _ready() -> void:
	# se essa cutscene específica já foi assistida, desativa o trigger
	if str(get_path()) in LifeManager.watched_cutscenes:
		triggered = true
		return
	body_entered.connect(_on_body_entered)
	print("Trigger pronto!")

func _on_body_entered(body: Node2D) -> void:
	print("Algo entrou: ", body.name, " grupos: ", body.get_groups())
	if triggered:
		return
	if not body.is_in_group("player"):
		return
	triggered = true
	LifeManager.watched_cutscenes.append(str(get_path()))
	get_tree().get_first_node_in_group("cutscene_manager").start_cutscene()

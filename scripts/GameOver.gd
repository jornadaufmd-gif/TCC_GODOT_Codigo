extends Control
 
## Anexe este script ao node raiz "GameOver" (Control).
## Ajuste os caminhos ($ButtonsRow/RetryButton etc.) conforme sua árvore de nós.
@onready var retry_button: Button = $HBoxContainer/RetryButton
@onready var quit_button: Button = $HBoxContainer/QuitButton

 
func _ready() -> void:
	retry_button.pressed.connect(_on_retry_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
 
	# Garante que o jogo não fique travado se essa tela aparecer com pause ativo
	process_mode = Node.PROCESS_MODE_ALWAYS
 
	# Fade-in simples ao entrar na tela
	modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.4)
 
 
func _on_retry_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
 
 
func _on_quit_pressed() -> void:
	get_tree().quit()
 
 
## Chame esta função de outro script quando o jogador perder,
## passando a mensagem que deve aparecer no balão de fala.
## Exemplo de uso a partir do seu script de jogo:
##   var game_over_scene = preload("res://GameOver.tscn").instantiate()
##   game_over_scene.set_message("Você chegou atrasado.\nVamos ligar para os seus pais!!")
##   get_tree().root.add_child(game_over_scene)
func set_message(text: String) -> void:
	var bubble_label := get_node_or_null("SpeechBubble/BubbleLabel")
	if bubble_label:
		bubble_label.text = text

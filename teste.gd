extends Control


func _ready() -> void:
	var titulo_size = get_theme_font_size("titulo")
	print(titulo_size)
	add_theme_font_size_override("font_size", titulo_size)

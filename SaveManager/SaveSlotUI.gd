
extends CanvasLayer

signal slot_confirmed(slot_name: String, mode: int)
signal cancelled()
const FONT_PATH = "res://sprites/Font/fonts2d/RetroSans.ttf"

var _mode: int = 0
var _selected_slot: String = ""
var _slot_buttons: Array = []
var _confirmar_btn: Button
var _title_label: Label        # ← referência direta
var _slots_container: VBoxContainer  # ← referência direta

const SLOT_NAMES = ["slot_1", "slot_2", "slot_3"]

func _ready() -> void:
	layer = 10  # ← ADICIONADO: garante que fica na frente de tudo
	_build_ui()
	visible = false
func _get_font() -> FontFile:
	return load(FONT_PATH) as FontFile
func _apply_font(control: Control, size: int) -> void:
	var font = _get_font()
	if font:
		control.add_theme_font_override("font", font)
		control.add_theme_font_size_override("font_size", size)
func _build_ui() -> void:
	layer = 10

	var bg = ColorRect.new()
	bg.color = Color(0.05, 0.05, 0.05, 0.88)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	# Wrapper que limita a largura
	var wrapper = VBoxContainer.new()
	wrapper.custom_minimum_size = Vector2(420, 0)
	wrapper.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	center.add_child(wrapper)

	var panel = PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	wrapper.add_child(panel)
		
	# Fundo do painel levemente mais claro
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.12, 0.12, 1.0)
	style.border_color = Color(0.9, 0.6, 0.1, 1.0)  # borda dourada
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left   = 16
	style.content_margin_right  = 16
	style.content_margin_top    = 16
	style.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", style)


	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	panel.add_child(vbox)

	_title_label = Label.new()
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_color_override("font_color", Color(0.9, 0.6, 0.1))
	_apply_font(_title_label, 10)
	vbox.add_child(_title_label)

	var sep_top = HSeparator.new()
	sep_top.add_theme_color_override("color", Color(0.9, 0.6, 0.1, 0.5))
	vbox.add_child(sep_top)

	_slots_container = VBoxContainer.new()
	_slots_container.add_theme_constant_override("separation", 6)
	vbox.add_child(_slots_container)

	var sep_bot = HSeparator.new()
	sep_bot.add_theme_color_override("color", Color(0.9, 0.6, 0.1, 0.5))
	vbox.add_child(sep_bot)

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	vbox.add_child(hbox)

	var cancelar = Button.new()
	cancelar.text = "CANCELAR"
	cancelar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancelar.pressed.connect(_on_cancel)
	_style_button(cancelar, Color(0.6, 0.1, 0.1))
	_apply_font(cancelar, 8)
	hbox.add_child(cancelar)

	_confirmar_btn = Button.new()
	_confirmar_btn.text = "CONFIRMAR"
	_confirmar_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_confirmar_btn.disabled = true
	_confirmar_btn.pressed.connect(_on_confirm)
	_style_button(_confirmar_btn, Color(0.1, 0.45, 0.1))
	_apply_font(_confirmar_btn, 8)
	hbox.add_child(_confirmar_btn)
func _style_button(btn: Button, color: Color) -> void:
	var normal = StyleBoxFlat.new()
	normal.bg_color = color.darkened(0.3)
	normal.border_color = color
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(4)
	normal.content_margin_top    = 8
	normal.content_margin_bottom = 8
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover",  normal)
	btn.add_theme_stylebox_override("pressed", normal)
	btn.add_theme_color_override("font_color", Color.WHITE)
func open(mode: int) -> void:
	_mode = mode
	_selected_slot = ""
	_confirmar_btn.disabled = true
	_title_label.text = "SALVAR JOGO" if mode == 0 else "CARREGAR JOGO"  # ← direto
	_build_slots()
	visible = true

func _build_slots() -> void:
	for child in _slots_container.get_children():
		child.queue_free()
	_slot_buttons.clear()

	for slot_name in SLOT_NAMES:
		var data = SaveManager.get_save_by_slot(slot_name)
		var row = _make_slot_row(slot_name, data)  # ← agora retorna uma row
		_slots_container.add_child(row)
		
func _make_slot_btn(slot_name: String, data: Dictionary) -> Button:
	var btn = Button.new()
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size.y = 24
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_apply_font(btn, 8)	

	var num = slot_name.substr(slot_name.length() - 1)
	var is_empty = data.is_empty()

	var normal = StyleBoxFlat.new()
	normal.bg_color = Color(0.08, 0.08, 0.08) if not is_empty else Color(0.06, 0.06, 0.06)
	normal.border_color = Color(0.4, 0.4, 0.4) if not is_empty else Color(0.2, 0.2, 0.2)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(4)
	normal.content_margin_left = 10
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", normal)
	btn.add_theme_color_override("font_color",
		Color(0.85, 0.85, 0.85) if not is_empty else Color(0.4, 0.4, 0.4))

	if is_empty:
		btn.text = " SLOT %s   —   VAZIO " % num
		if _mode == 1:
			btn.disabled = true
	else:
		var coins = "%04d" % data.get("coins", 0)
		var score = "%06d" % data.get("score", 0)
		var time  = data.get("timestamp", "").left(19).replace("T", "  ")
		btn.text = " SLOT %s    🪙: %s    ⭐: %s    %s " % [num, coins, score, time]

	btn.pressed.connect(_on_slot_selected.bind(slot_name, btn))
	return btn

func _on_slot_selected(slot_name: String, btn: Button) -> void:
	_selected_slot = slot_name
	_confirmar_btn.disabled = false
	for b in _slot_buttons:
		var s = b.get_theme_stylebox("normal").duplicate()
		s.border_color = Color(0.4, 0.4, 0.4)
		b.add_theme_stylebox_override("normal", s)
	# Destaca o selecionado com borda dourada
	var selected_style = btn.get_theme_stylebox("normal").duplicate()
	selected_style.border_color = Color(0.9, 0.6, 0.1)
	selected_style.set_border_width_all(2)
	btn.add_theme_stylebox_override("normal", selected_style)

func _on_confirm() -> void:
	if _selected_slot.is_empty():
		return
	slot_confirmed.emit(_selected_slot, _mode)
	visible = false

func _on_cancel() -> void:
	cancelled.emit()
	visible = false
func _make_slot_row(slot_name: String, data: Dictionary) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)

	var btn = _make_slot_btn(slot_name, data)
	row.add_child(btn)
	_slot_buttons.append(btn)

	# Botão deletar — só aparece se o slot tiver dados
	if not data.is_empty():
		var del_btn = Button.new()
		del_btn.text = "X"
		del_btn.custom_minimum_size = Vector2(28, 28)
		_apply_font(del_btn, 8)
		_style_button(del_btn, Color(0.6, 0.1, 0.1))
		del_btn.pressed.connect(_on_delete_slot.bind(slot_name))
		row.add_child(del_btn)

	return row
	
func _on_delete_slot(slot_name: String) -> void:
	SaveManager.delete_save(slot_name)
	# Se o slot deletado estava selecionado, limpa a seleção
	if _selected_slot == slot_name:
		_selected_slot = ""
		_confirmar_btn.disabled = true
	_build_slots()  

extends CanvasLayer

var panel: PanelContainer
var speaker: Label
var message: Label
var active := false

func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel = PanelContainer.new()
	panel.position = Vector2(100, 345)
	panel.size = Vector2(760, 170)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.045, 0.10, 0.08, 0.97)
	style.set_border_width_all(2)
	style.border_color = Color(0.65, 0.78, 0.44)
	style.set_corner_radius_all(12)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	speaker = Label.new()
	speaker.add_theme_font_size_override("font_size", 24)
	speaker.modulate = Color(0.85, 0.93, 0.56)
	column.add_child(speaker)
	message = Label.new()
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.add_theme_font_size_override("font_size", 20)
	column.add_child(message)
	var button := Button.new()
	button.text = "Continuar (Enter)"
	button.pressed.connect(close)
	column.add_child(button)
	panel.hide()

func show_message(who: String, words: String) -> void:
	if active or get_tree().paused:
		return
	active = true
	speaker.text = who
	message.text = words
	panel.show()
	get_tree().paused = true

func close() -> void:
	if not active:
		return
	active = false
	panel.hide()
	get_tree().paused = false

func _input(event: InputEvent) -> void:
	if active and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		close()

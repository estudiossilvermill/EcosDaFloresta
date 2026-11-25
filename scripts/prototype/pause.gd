extends CanvasLayer
func _ready() -> void:
	$Panel.hide()
	$Panel/Buttons/Resume.pressed.connect(_toggle)
	$Panel/Buttons/Menu.pressed.connect(_menu)
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if get_tree().paused and not $Panel.visible:
			return
		_toggle()
		get_viewport().set_input_as_handled()
func _toggle() -> void:
	get_tree().paused = not get_tree().paused
	$Panel.visible = get_tree().paused
func _menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/levels/menu.tscn")

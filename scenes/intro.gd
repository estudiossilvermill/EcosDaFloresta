extends Control

func _ready() -> void:
	$Button.pressed.connect(_iniciar_fase)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_Q:
			_iniciar_fase()

func _iniciar_fase() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/fase_1.tscn")

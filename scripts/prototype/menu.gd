extends Control
func _ready() -> void:
	AudioManager.tocar_menu()
	$Center/Buttons/New.pressed.connect(_new)
	$Center/Buttons/Continue.pressed.connect(_continue)
	$Center/Buttons/Quit.pressed.connect(get_tree().quit)
func _new() -> void:
	AudioManager.parar_menu()
	get_tree().change_scene_to_file("res://scenes/levels/fase_1.tscn")
func _continue() -> void:
	AudioManager.parar_menu()
	var file := FileAccess.open("user://ecos.save", FileAccess.READ)
	var stage := 1
	if file != null and file.get_length() >= 4:
		stage = clampi(file.get_32(), 1, 5)
	get_tree().change_scene_to_file("res://scenes/levels/fase_%d.tscn" % stage)

extends Node2D
@export var index: int = 1
@export var title: String = ""
const Dialogue = preload("res://scripts/prototype/dialogue.gd")
var dialogue := Dialogue.new()
var spoken: Dictionary = {}
var restarting := false
var echoes: int = 0
var total: int = 0
var ending := false
@onready var player = $Lio
@onready var status: Label = $HUD/Status
@onready var hint: Label = $HUD/Hint
func _ready() -> void:
	AudioManager.tocar_fase()
	if has_node("Ambience"):
		$Ambience.finished.connect($Ambience.play)
	player.vida_alterada.connect(_health)
	player.personagem_morreu.connect(_death)
	add_child(dialogue)
	player.vida_maxima = 4 + index
	player.vida_atual = player.vida_maxima
	total = get_tree().get_nodes_in_group("echo").size()
	_health(player.vida_atual, player.vida_maxima)
	hint.text = "A/D mover • W saltar • Q atacar • Esc pausa"
func _health(current: int, maximum: int) -> void:
	status.text = "%s | Vida %d/%d | Ecos %d/%d" % [title, current, maximum, echoes, total]
func collect() -> void:
	echoes += 1
	_health(player.vida_atual, player.vida_maxima)
func speak_once(key: String, who: String, words: String) -> void:
	if spoken.has(key) or restarting or ending or get_tree().paused:
		return
	spoken[key] = true
	dialogue.show_message(who, words)

func _death() -> void:
	if restarting:
		return
	restarting = true
	hint.text = "Lio caiu. Reiniciando a fase..."
	await get_tree().create_timer(0.7, false).timeout
	get_tree().call_deferred("reload_current_scene")

func _physics_process(_delta: float) -> void:
	if player.global_position.y > 850 and not player.morto:
		player.invulneravel = false
		player.receber_dano(player.vida_maxima)
func finish() -> void:
	if ending or restarting:
		return
	if echoes < total or (get_tree().get_nodes_in_group("boss").size() > 0):
		hint.text = "Recolha todos os ecos e derrote o chefe desta fase."
		return
	ending = true
	AudioManager.tocar_sucesso()
	if index < 5:
		var file := FileAccess.open("user://ecos.save", FileAccess.WRITE)
		if file != null:
			file.store_32(index + 1)
		get_tree().call_deferred("change_scene_to_file", "res://scenes/levels/fase_%d.tscn" % (index + 1))
	else:
		get_tree().call_deferred("change_scene_to_file", "res://scenes/levels/vitoria.tscn")

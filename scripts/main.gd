extends Node2D
var hud: Label
var mensagem: Label
@onready var jogador = $protagonista
func _ready() -> void:
	var camada := CanvasLayer.new()
	add_child(camada)
	hud = Label.new()
	hud.position = Vector2(24, 20)
	hud.add_theme_font_size_override("font_size", 24)
	camada.add_child(hud)
	mensagem = Label.new()
	mensagem.position = Vector2(24, 60)
	camada.add_child(mensagem)
	jogador.vida_alterada.connect(_vida)
	jogador.personagem_morreu.connect(_morte)
	_vida(jogador.vida_atual, jogador.vida_maxima)
	mensagem.text = "A/D: mover | W: saltar | Q: atacar"
func _vida(atual: int, maxima: int) -> void:
	hud.text = "Vida: %d / %d" % [atual, maxima]
func _morte() -> void:
	mensagem.text = "Derrota — reiniciando..."
	await get_tree().create_timer(1.5).timeout
	get_tree().reload_current_scene()

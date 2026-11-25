extends CharacterBody2D

signal vida_alterada(vida_atual: int, vida_maxima: int)
signal personagem_morreu
@export var speed: float = 400.0
@export var jump_force: float = 600.0
@export var gravity: float = 1500.0
@export var vida_maxima: int = 3
@export var tempo_invulneravel: float = 1.5
@export var dano: int = 1
var vida_atual: int
var invulneravel: bool = false
var morto: bool = false
var ataque_restante: float = 0.0
var direcao: float = 1.0
var protecao: float = 0.0
@onready var sprite: AnimatedSprite2D = $spriteProta

func _ready() -> void:
	add_to_group("player")
	vida_atual = vida_maxima
	vida_alterada.emit(vida_atual, vida_maxima)

func _physics_process(delta: float) -> void:
	if morto:
		return
	protecao = maxf(0.0, protecao - delta)
	invulneravel = protecao > 0.0
	sprite.modulate.a = 0.55 if invulneravel else 1.0
	ataque_restante = maxf(0.0, ataque_restante - delta)
	var eixo := Input.get_axis("esquerda", "direita")
	velocity.x = eixo * speed
	if not is_on_floor():
		velocity.y += gravity * delta
	if Input.is_action_just_pressed("pulo") and is_on_floor():
		velocity.y = -jump_force
	if ataque_restante <= 0.0:
		if eixo != 0.0:
			direcao = signf(eixo)
			sprite.flip_h = eixo > 0.0
		if Input.is_action_just_pressed("atacar"):
			ataque_restante = 0.45
			sprite.play("ataque2")
			sprite.frame = 0
			for alvo in get_tree().get_nodes_in_group("inimigo"):
				if alvo is Node2D and alvo.has_method("receber_dano"):
					var distancia: Vector2 = (alvo as Node2D).global_position - global_position
					if absf(distancia.x) <= 65.0 and absf(distancia.y) <= 55.0 and distancia.x * direcao >= -5.0:
						alvo.call("receber_dano", dano)
		elif not is_on_floor():
			sprite.play("rolando" if velocity.y < 0.0 else "idle")
		else:
			sprite.play("andar" if eixo != 0.0 else "idle")
	move_and_slide()

func receber_dano(quantidade: int = 1) -> void:
	if morto or invulneravel or quantidade <= 0:
		return
	vida_atual = maxi(0, vida_atual - quantidade)
	vida_alterada.emit(vida_atual, vida_maxima)
	if vida_atual == 0:
		morto = true
		velocity = Vector2.ZERO
		personagem_morreu.emit()
	else:
		protecao = tempo_invulneravel
		invulneravel = true

func recuperar_vida(quantidade: int = 1) -> void:
	if not morto and quantidade > 0:
		vida_atual = mini(vida_maxima, vida_atual + quantidade)
		vida_alterada.emit(vida_atual, vida_maxima)

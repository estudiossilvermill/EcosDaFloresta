extends CharacterBody2D

signal vida_alterada(vida_atual: int, vida_maxima: int)
signal personagem_morreu
@export var speed: float = 400.0
@export var jump_force: float = 600.0
@export var gravity: float = 1500.0
@export var vida_maxima: int = 5
@export var tempo_invulneravel: float = 1.5
@export var dano: int = 1
var vida_atual: int
var invulneravel: bool = false
var morto: bool = false
var ataque_restante: float = 0.0
var recovery := 0.0
var direcao: float = 1.0
var protecao: float = 0.0
var impacto := 0.0
var knockback := 0.0
const Feedback = preload("res://scripts/prototype/feedback.gd")
const Combat = preload("res://scripts/prototype/combat.gd")
var combat := Combat.new()
var shield: AnimatedSprite2D
@onready var sprite: AnimatedSprite2D = $spriteProta

func _ready() -> void:
	add_to_group("player")
	add_child(combat)
	combat.setup(Vector2(32, 56), Vector2(0, -29), 8)
	sprite.flip_h = true
	sprite.sprite_frames = sprite.sprite_frames.duplicate() as SpriteFrames
	while sprite.sprite_frames.get_frame_count("ataque") > 4:
		sprite.sprite_frames.remove_frame("ataque", 4)
	sprite.sprite_frames.set_animation_loop("ataque", false)
	_configurar_animacoes_aereas()
	vida_atual = vida_maxima
	shield = AnimatedSprite2D.new()
	var frames := SpriteFrames.new()
	frames.set_animation_speed("default", 12.0)
	frames.add_frame("default", preload("res://assets/vfx/Vivid_Motion_23_ Universal_Status_Effects/ShieldEffect/Frames/ShieldEffect_00.png"))
	frames.add_frame("default", preload("res://assets/vfx/Vivid_Motion_23_ Universal_Status_Effects/ShieldEffect/Frames/ShieldEffect_01.png"))
	frames.add_frame("default", preload("res://assets/vfx/Vivid_Motion_23_ Universal_Status_Effects/ShieldEffect/Frames/ShieldEffect_02.png"))
	frames.add_frame("default", preload("res://assets/vfx/Vivid_Motion_23_ Universal_Status_Effects/ShieldEffect/Frames/ShieldEffect_03.png"))
	frames.add_frame("default", preload("res://assets/vfx/Vivid_Motion_23_ Universal_Status_Effects/ShieldEffect/Frames/ShieldEffect_04.png"))
	frames.add_frame("default", preload("res://assets/vfx/Vivid_Motion_23_ Universal_Status_Effects/ShieldEffect/Frames/ShieldEffect_05.png"))
	frames.add_frame("default", preload("res://assets/vfx/Vivid_Motion_23_ Universal_Status_Effects/ShieldEffect/Frames/ShieldEffect_06.png"))
	frames.add_frame("default", preload("res://assets/vfx/Vivid_Motion_23_ Universal_Status_Effects/ShieldEffect/Frames/ShieldEffect_07.png"))
	frames.add_frame("default", preload("res://assets/vfx/Vivid_Motion_23_ Universal_Status_Effects/ShieldEffect/Frames/ShieldEffect_08.png"))
	frames.add_frame("default", preload("res://assets/vfx/Vivid_Motion_23_ Universal_Status_Effects/ShieldEffect/Frames/ShieldEffect_09.png"))
	frames.add_frame("default", preload("res://assets/vfx/Vivid_Motion_23_ Universal_Status_Effects/ShieldEffect/Frames/ShieldEffect_10.png"))
	frames.add_frame("default", preload("res://assets/vfx/Vivid_Motion_23_ Universal_Status_Effects/ShieldEffect/Frames/ShieldEffect_11.png"))
	frames.add_frame("default", preload("res://assets/vfx/Vivid_Motion_23_ Universal_Status_Effects/ShieldEffect/Frames/ShieldEffect_12.png"))
	frames.add_frame("default", preload("res://assets/vfx/Vivid_Motion_23_ Universal_Status_Effects/ShieldEffect/Frames/ShieldEffect_13.png"))
	frames.add_frame("default", preload("res://assets/vfx/Vivid_Motion_23_ Universal_Status_Effects/ShieldEffect/Frames/ShieldEffect_14.png"))
	frames.add_frame("default", preload("res://assets/vfx/Vivid_Motion_23_ Universal_Status_Effects/ShieldEffect/Frames/ShieldEffect_15.png"))
	shield.sprite_frames = frames
	shield.position = Vector2(0, -28)
	shield.scale = Vector2(1.65, 1.65)
	shield.z_index = 3
	shield.modulate = Color(0.75, 0.95, 1.0, 0.85)
	add_child(shield)
	shield.play()
	shield.hide()
	vida_alterada.emit(vida_atual, vida_maxima)

func _physics_process(delta: float) -> void:
	if morto:
		return
	protecao = maxf(0.0, protecao - delta)
	invulneravel = protecao > 0.0
	shield.visible = invulneravel
	shield.modulate.a = 0.85 if protecao > 0.3 else 0.85 * protecao / 0.3
	recovery = maxf(0.0, recovery - delta)
	ataque_restante = maxf(0.0, ataque_restante - delta)
	var eixo := Input.get_axis("esquerda", "direita")
	impacto = maxf(0.0, impacto - delta)
	velocity.x = eixo * speed if ataque_restante <= 0.0 else 0.0
	if impacto > 0.0:
		velocity.x = knockback
	if not is_on_floor():
		velocity.y += gravity * delta
	if Input.is_action_just_pressed("pulo") and is_on_floor() and ataque_restante <= 0.0:
		velocity.y = -jump_force
	if ataque_restante <= 0.0 and impacto <= 0.0:
		if eixo != 0.0:
			direcao = signf(eixo)
			sprite.flip_h = direcao > 0.0
		if Input.is_action_just_pressed("atacar") and recovery <= 0.0:
			Feedback.sound(self, "swing")
			ataque_restante = float(sprite.sprite_frames.get_frame_count("ataque")) / sprite.sprite_frames.get_animation_speed("ataque")
			recovery = ataque_restante + 0.24
			sprite.play("ataque")
			sprite.frame = 0
			combat.begin()
			velocity.x = 0.0
		elif not is_on_floor() or velocity.y < 0.0:
			sprite.play("salto" if velocity.y < 0.0 else "queda")
		else:
			sprite.play("andar" if eixo != 0.0 else "idle")
	if ataque_restante > 0.0 and sprite.animation == &"ataque" and sprite.frame >= 2 and sprite.frame <= 3:
		combat.strike(Vector2(direcao * 43, -30), Vector2(68, 50), 16, dano, direcao)
	move_and_slide()

func _configurar_animacoes_aereas() -> void:
	var frames := sprite.sprite_frames
	# O pacote de Lio não possui salto próprio; reutiliza poses da corrida.
	for nome in [&"salto", &"queda"]:
		if not frames.has_animation(nome):
			frames.add_animation(nome)
		frames.set_animation_loop(nome, false)
		frames.set_animation_speed(nome, 10.0)
		frames.clear(nome)
	var indices_salto := [1, 2, 3]
	var indices_queda := [5, 6, 7]
	for indice in indices_salto:
		frames.add_frame("salto", frames.get_frame_texture("andar", indice))
	for indice in indices_queda:
		frames.add_frame("queda", frames.get_frame_texture("andar", indice))

func receber_dano(quantidade: int = 1, direction: float = 0.0) -> void:
	if morto or invulneravel or quantidade <= 0:
		return
	impacto = 0.16
	knockback = direction * 220.0
	ataque_restante = 0.0
	vida_atual = maxi(0, vida_atual - quantidade)
	vida_alterada.emit(vida_atual, vida_maxima)
	if vida_atual == 0:
		morto = true
		ataque_restante = 0.0
		shield.hide()
		velocity = Vector2.ZERO
		personagem_morreu.emit()
	else:
		protecao = tempo_invulneravel
		invulneravel = true
		shield.frame = 0
		Feedback.sound(self, "shield")
		Feedback.flash(self, Color(0.4, 0.85, 1.0), 38.0)

func recuperar_vida(quantidade: int = 1) -> void:
	if not morto and quantidade > 0:
		vida_atual = mini(vida_maxima, vida_atual + quantidade)
		vida_alterada.emit(vida_atual, vida_maxima)

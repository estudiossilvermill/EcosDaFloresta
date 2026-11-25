extends CharacterBody2D
@export var velocidade: float = 110.0
@export var distancia_minima: float = 32.0
@export var gravidade: float = 980.0
@export var alcance: float = 260.0
@export var vida: int = 3
@export var dano: int = 1
var intervalo: float = 0.0
var impacto: float = 0.0
var morto: bool = false
@onready var sprite: AnimatedSprite2D = $spriteLenhador

func _physics_process(delta: float) -> void:
	if morto:
		return
	intervalo = maxf(0.0, intervalo - delta)
	impacto = maxf(0.0, impacto - delta)
	if not is_on_floor():
		velocity.y += gravidade * delta
	velocity.x = 0.0
	var alvo := get_tree().get_first_node_in_group("player") as Node2D
	if is_instance_valid(alvo) and impacto <= 0.0:
		var d := alvo.global_position - global_position
		if absf(d.x) <= alcance and absf(d.y) <= 90.0:
			sprite.flip_h = d.x < 0.0
			if absf(d.x) > distancia_minima:
				velocity.x = signf(d.x) * velocidade
			elif intervalo <= 0.0 and alvo.has_method("receber_dano"):
				intervalo = 1.0
				sprite.play("ataque1")
				alvo.call("receber_dano", dano)
	if impacto > 0.0:
		sprite.play("atingido")
	elif intervalo <= 0.65:
		sprite.play("andar" if absf(velocity.x) > 0.0 else "idle")
	move_and_slide()

func receber_dano(quantidade: int) -> void:
	if morto or quantidade <= 0:
		return
	vida = maxi(0, vida - quantidade)
	impacto = 0.25
	if vida == 0:
		morto = true
		remove_from_group("inimigo")
		collision_layer = 0
		collision_mask = 0
		sprite.play("morto")
		await get_tree().create_timer(0.8).timeout
		queue_free()

func _on_area_2d_area_entered(_area: Area2D) -> void:
	pass

func _on_area_2d_body_entered(_body: Node2D) -> void:
	pass

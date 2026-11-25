extends CharacterBody2D

const Feedback = preload("res://scripts/prototype/feedback.gd")
const Combat = preload("res://scripts/prototype/combat.gd")
@export var health: int = 3
@export var speed: float = 95.0
@export var reach: float = 48.0
@export var attack_animation: String = "attack"
@export var walk_animation: String = "walk"
@export var death_animation: String = "death"
@export var patrol: float = 100.0
@export var faces_right: bool = true
@export var boss: bool = false
@export var display_name: String = "Lenhador"
@export_multiline var introduction: String = ""
@export var damage: int = 1
@export var recovery: float = 0.65
var spawn_point: Vector2
var attack_number := 0
var introduction_requested := false
var origin: float
var direction := 1.0
var cooldown := 0.0
var attacking := false
var dead := false
var impact := 0.0
var push := 0.0
var maximum: int
var attack_center_y := -30.0
var attack_height := 54.0
var combat := Combat.new()
var label: Label
@onready var sprite: AnimatedSprite2D = $Sprite

func _ready() -> void:
	spawn_point = global_position
	origin = global_position.x
	sprite.sprite_frames = sprite.sprite_frames.duplicate() as SpriteFrames
	maximum = health
	add_to_group("inimigo")
	add_child(combat)
	var body := $CollisionShape2D as CollisionShape2D
	var rectangle := body.shape as RectangleShape2D
	if boss and display_name != "Guardião":
		body.shape = rectangle.duplicate()
		rectangle = body.shape as RectangleShape2D
		rectangle.size *= 1.25
		body.position.y = -rectangle.size.y / 2.0
		sprite.scale *= 1.25
		sprite.position.y *= 1.25
		sprite.self_modulate = Color(1.0, 0.78, 0.65)
	combat.setup(rectangle.size, body.position, 16)
	attack_center_y = body.position.y
	attack_height = rectangle.size.y
	sprite.sprite_frames.set_animation_loop(attack_animation, false)
	sprite.sprite_frames.set_animation_loop(death_animation, false)
	sprite.animation_finished.connect(_animation_finished)
	if boss:
		add_to_group("boss")
		label = Label.new()
		label.position = Vector2(-75, -100)
		add_child(label)
		_update_label()

func _update_label() -> void:
	if is_instance_valid(label):
		label.text = "%s %d/%d" % [display_name, health, maximum]

func _physics_process(delta: float) -> void:
	if dead:
		return
	cooldown = maxf(0.0, cooldown - delta)
	impact = maxf(0.0, impact - delta)
	if not is_on_floor():
		velocity.y += 1500.0 * delta
	velocity.x = 0.0
	var target := get_tree().get_first_node_in_group("player") as Node2D
	if boss and not introduction_requested and is_instance_valid(target) and not target.get("morto") and absf(target.global_position.x - global_position.x) < 300.0 and absf(target.global_position.y - global_position.y) < 110.0:
		introduction_requested = true
		var words := introduction if not introduction.is_empty() else "Esta passagem está sob minha guarda!"
		get_tree().current_scene.call_deferred("speak_once", "boss", display_name, words)
	if impact > 0.0:
		velocity.x = push
	elif attacking:
		var count := sprite.sprite_frames.get_frame_count(attack_animation)
		if sprite.frame >= maxi(1, floori(count / 3.0)) and sprite.frame <= maxi(2, floori(count * 2.0 / 3.0)):
			var wide := boss and attack_number % 3 == 0
			var width := reach * (1.8 if wide else 1.0)
			combat.strike(Vector2(direction * width * 0.65, attack_center_y), Vector2(width, attack_height), 8, damage + (1 if wide else 0), direction)
	elif is_instance_valid(target) and not target.get("morto") and absf(target.global_position.x - origin) < patrol + 220.0 and absf(target.global_position.y - global_position.y) < 80.0:
		var distance := target.global_position.x - global_position.x
		if absf(distance) > 2.0:
			direction = signf(distance)
		if absf(distance) > reach * 0.85:
			velocity.x = direction * speed
		elif cooldown <= 0.0:
			attacking = true
			attack_number += 1
			Feedback.sound(self, "boss" if boss else "swing")
			Feedback.flash(self, Color(1, 0.45, 0.12), reach * 0.6)
			combat.begin()
			sprite.play(attack_animation)
			sprite.frame = 0
			sprite.speed_scale = 1.2 if boss and health <= maximum / 2.0 else 1.0
	else:
		if global_position.x >= minf(origin + patrol, 2350.0):
			direction = -1.0
		elif global_position.x <= maxf(origin - patrol, 50.0):
			direction = 1.0
		velocity.x = direction * speed * 0.5
	if not attacking:
		sprite.play(walk_animation if absf(velocity.x) > 0.0 else "idle")
	if not attacking and impact <= 0.0 and absf(velocity.x) > 1.0:
		direction = signf(velocity.x)
	sprite.flip_h = (direction < 0.0) if faces_right else (direction > 0.0)
	move_and_slide()
	if is_on_wall() and not attacking:
		direction *= -1.0
	if global_position.y > 850:
		global_position = spawn_point
		velocity = Vector2.ZERO

func _animation_finished() -> void:
	if dead:
		queue_free()
	elif attacking:
		attacking = false
		sprite.speed_scale = 1.0
		cooldown = recovery * (0.65 if boss and health <= maximum / 2.0 else 1.0)

func receber_dano(amount: int, from_direction: float = 0.0) -> void:
	if dead or amount <= 0:
		return
	Feedback.sound(self, "hit")
	Feedback.flash(self, Color(1, 0.65, 0.35), 20.0)
	health = maxi(0, health - amount)
	_update_label()
	if health == 0:
		dead = true
		remove_from_group("inimigo")
		if boss:
			remove_from_group("boss")
		combat.hurtbox.set_deferred("collision_layer", 0)
		set_deferred("collision_layer", 0)
		set_deferred("collision_mask", 0)
		sprite.play(death_animation)
		return
	if boss and attacking:
		return # O chefe não perde o golpe quando atingido.
	impact = 0.15
	push = from_direction * (80.0 if boss else 180.0)
	attacking = false
	cooldown = minf(cooldown, 0.25)
	sprite.modulate = Color(1, 0.5, 0.5)
	await get_tree().create_timer(0.15).timeout
	if not dead:
		sprite.modulate = Color.WHITE

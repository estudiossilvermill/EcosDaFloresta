extends Area2D

const Lio = preload("res://scripts/prototype/lio.gd")
const Feedback = preload("res://scripts/prototype/feedback.gd")
@export var requires_boss: bool = false
var consumed := false
@export_enum("echo", "heal", "checkpoint", "exit", "hazard", "npc") var kind: String = "echo"
func _ready() -> void:
	if kind == "echo":
		add_to_group("echo")
	body_entered.connect(_entered)
func _entered(body: Node2D) -> void:
	if consumed or not body is Lio:
		return
	if body.morto:
		return
	var level = get_tree().current_scene
	match kind:
		"echo":
			if requires_boss and not get_tree().get_nodes_in_group("boss").is_empty():
				level.hint.text = "Eco selado: derrote o chefe."
				return
			Feedback.sound(level, "echo")
			consumed = true
			level.collect()
			queue_free()
		"heal":
			if body.vida_atual >= body.vida_maxima:
				return
			consumed = true
			body.recuperar_vida(1)
			queue_free()
		"checkpoint":
			pass
		"exit": level.finish()
		"hazard": body.receber_dano(1)
		"npc": level.call_deferred("speak_once", "rabbit", "Coelho", "Siga os ecos luminosos para restaurar a floresta. O último eco só será liberado após derrotar o chefe.")

func _physics_process(_delta: float) -> void:
	if kind == "echo" and requires_boss:
		var locked := not get_tree().get_nodes_in_group("boss").is_empty()
		$Art.modulate = Color(0.5, 0.55, 0.7, 0.55) if locked else Color.WHITE
		if not locked and not consumed:
			for body in get_overlapping_bodies():
				_entered(body)
	if kind != "hazard" and kind != "exit":
		return
	for body in get_overlapping_bodies():
		if body is Lio and not body.morto:
			if kind == "hazard":
				body.receber_dano(1)
			else:
				get_tree().current_scene.finish()

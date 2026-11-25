extends AnimatedSprite2D
@export var flight: bool = false
@export var distance: float = 90.0
@export var pace: float = 35.0
var origin: Vector2
var elapsed := 0.0
func _ready() -> void:
	origin = position
	play("default")
func _process(delta: float) -> void:
	elapsed += delta
	var phase := elapsed * pace / distance
	position.x = origin.x + sin(phase) * distance
	if flight:
		position.y = origin.y + sin(phase * 2.0) * 18.0
	flip_h = cos(phase) < 0.0

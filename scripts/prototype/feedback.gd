extends Node2D

static func sound(host: Node, cue: String) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = load("res://assets/prototype/audio/%s.wav" % cue) as AudioStream
	if player.stream == null:
		player.free()
		return
	host.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

static func flash(host: Node2D, tint: Color, radius: float) -> void:
	var ring := Line2D.new()
	ring.width = 3.0
	ring.default_color = tint
	for i in range(33):
		ring.add_point(Vector2.from_angle(TAU * i / 32.0) * radius)
	host.add_child(ring)
	ring.position = Vector2(0, -30)
	var tween := ring.create_tween().set_parallel(true)
	tween.tween_property(ring, "scale", Vector2(1.7, 1.7), 0.25)
	tween.tween_property(ring, "modulate:a", 0.0, 0.25)
	tween.chain().tween_callback(ring.queue_free)

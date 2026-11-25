extends Node2D

var targets_hit: Dictionary = {}
var hurtbox: Area2D

func setup(size: Vector2, center: Vector2, layer: int) -> void:
	hurtbox = Area2D.new()
	hurtbox.name = "Hurtbox"
	hurtbox.collision_layer = layer
	hurtbox.collision_mask = 0
	hurtbox.monitoring = false
	var shape := RectangleShape2D.new()
	shape.size = size
	var collider := CollisionShape2D.new()
	collider.shape = shape
	hurtbox.add_child(collider)
	add_child(hurtbox)
	hurtbox.position = center

func begin() -> void:
	targets_hit.clear()

func strike(center: Vector2, size: Vector2, mask: int, damage: int, direction: float) -> void:
	var shape := RectangleShape2D.new()
	shape.size = size
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, global_position + center)
	query.collision_mask = mask
	query.collide_with_areas = true
	query.collide_with_bodies = false
	for result in get_world_2d().direct_space_state.intersect_shape(query, 32):
		var area := result.collider as Area2D
		if not is_instance_valid(area):
			continue
		var target: Node = area.get_parent().get_parent()
		if not is_instance_valid(target) or not target.has_method("receber_dano"):
			continue
		var id := target.get_instance_id()
		if targets_hit.has(id):
			continue
		targets_hit[id] = true
		target.call("receber_dano", damage, direction)

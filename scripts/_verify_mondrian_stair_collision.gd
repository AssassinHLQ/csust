extends Node3D

const SCENE_PATH := "res://scenes/mondrian_house_baked.tscn"


func _ready() -> void:
	var packed_scene := load(SCENE_PATH) as PackedScene
	if packed_scene == null:
		push_error("Could not load %s" % SCENE_PATH)
		get_tree().quit(1)
		return

	var house := packed_scene.instantiate() as Node3D
	add_child(house)
	var body := house.get_node_or_null("Body") as StaticBody3D
	var underfill := body.get_node_or_null("StairUnderfillShape") as CollisionShape3D if body != null else null
	var shape := underfill.shape as ConvexPolygonShape3D if underfill != null else null
	if shape == null or underfill.disabled or body.collision_layer & 1 == 0:
		push_error("Stair underfill collider is missing or inactive")
		get_tree().quit(1)
		return

	var bounds := AABB(shape.points[0], Vector3.ZERO)
	for point: Vector3 in shape.points:
		bounds = bounds.expand(point)
	if shape.points.size() != 6 or not bounds.size.is_equal_approx(Vector3(1.6, 4.2, 7.02)):
		push_error("Unexpected stair underfill dimensions %s" % str(bounds.size))
		get_tree().quit(1)
		return

	print("Stair underfill collider is present and enabled, bounds=%s" % str(bounds))
	get_tree().quit(0)

extends RefCounted
## Let an ascending mech clear the underside of scanned campus geometry.
## Exceptions belong to this actor only and expire as soon as its capsule clears.
var _passing: Array[PhysicsBody3D] = []
const TOWN_BRIDGE_POINTS := [
	Vector3(10.0, -0.02, -62.0), Vector3(10.0, 0.0, -70.0),
	Vector3(6.0, 1.0, -70.0), Vector3(4.0, 1.5, -72.0),
	Vector3(2.0, 2.0, -72.0), Vector3(0.0, 2.5, -74.0),
	Vector3(-30.0, 10.0, -74.0), Vector3(-38.0, 12.0, -82.0),
	Vector3(-38.0, 13.0, -86.0), Vector3(-38.0, 13.0, -90.0),
	Vector3(-40.0, 13.5, -92.0), Vector3(-46.0, 13.5, -98.0),
	Vector3(-46.0, 14.5, -102.0), Vector3(-46.0, 11.5, -114.0),
	Vector3(-48.0, 11.0, -116.0), Vector3(-48.0, 10.5, -118.0),
	Vector3(-50.0, 10.0, -120.0), Vector3(-50.0, 9.5, -122.0),
	Vector3(-52.0, 9.0, -124.0), Vector3(-52.0, 8.0, -128.0),
	Vector3(-58.0, 6.5, -134.0), Vector3(-58.0, 6.0, -136.0),
	Vector3(-58.0, 6.0, -138.0), Vector3(-60.0, 6.0, -140.0),
	Vector3(-60.0, 6.0, -146.0), Vector3(-62.0, 5.5, -148.0),
	Vector3(-62.0, 5.09, -152.0),
]

func prepare(body: CharacterBody3D, ascending: bool, delta: float) -> void:
	_restore_clear(body)
	_prepare_town_passage(body)
	if not ascending or body.velocity.y <= 0.0:
		return
	# Inspect only vertical motion: walking into a wall never enables passage.
	for attempt in 4:
		var hit := KinematicCollision3D.new()
		var motion := Vector3.UP * maxf(body.velocity.y * delta, 0.10)
		if not body.test_move(body.global_transform, motion, hit, body.safe_margin, true, 8):
			break
		var added := false
		for index in hit.get_collision_count():
			var collider := hit.get_collider(index) as PhysicsBody3D
			if collider == null or hit.get_normal(index).y > -0.25 or not _is_scan(collider):
				continue
			if not _passing.has(collider):
				body.add_collision_exception_with(collider)
				_passing.append(collider)
				added = true
		if not added:
			break

func _restore_clear(body: CharacterBody3D) -> void:
	if _passing.is_empty():
		return
	var capsule := body.get_node_or_null("Collision") as CollisionShape3D
	if capsule == null:
		return
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = capsule.shape
	query.transform = capsule.global_transform
	query.margin = body.safe_margin + 0.025
	query.collision_mask = body.collision_mask
	query.exclude = [body.get_rid()]
	var touching: Array[RID] = []
	for hit in body.get_world_3d().direct_space_state.intersect_shape(query, 64):
		touching.append(hit.rid)
	for index in range(_passing.size() - 1, -1, -1):
		var collider := _passing[index]
		if not is_instance_valid(collider):
			_passing.remove_at(index)
		elif not touching.has(collider.get_rid()):
			body.remove_collision_exception_with(collider)
			_passing.remove_at(index)

func pending_count() -> int:
	return _passing.size()

func _is_scan(collider: Node) -> bool:
	var node := collider
	while node != null:
		if node.name == "CampusCollision":
			return true
		node = node.get_parent()
	return false

func _prepare_town_passage(body: CharacterBody3D) -> void:
	var scene := body.get_parent()
	if scene == null or scene.get_node_or_null("RenaissanceTown/TownCollision") == null:
		scene = body.get_tree().current_scene
	if scene == null:
		return
	var town := scene.get_node_or_null("RenaissanceTown/TownCollision") as PhysicsBody3D
	if town == null or _passing.has(town) or not _near_town_bridge(body.global_position):
		return
	body.add_collision_exception_with(town)
	_passing.append(town)

func _near_town_bridge(position: Vector3) -> bool:
	for index in range(TOWN_BRIDGE_POINTS.size() - 1):
		var start: Vector3 = TOWN_BRIDGE_POINTS[index]
		var finish: Vector3 = TOWN_BRIDGE_POINTS[index + 1]
		var segment := Vector2(finish.x - start.x, finish.z - start.z)
		var offset := Vector2(position.x - start.x, position.z - start.z)
		var along := clampf(offset.dot(segment) / maxf(segment.length_squared(), 0.001), 0.0, 1.0)
		var nearest := start.lerp(finish, along)
		var horizontal := Vector2(position.x - nearest.x, position.z - nearest.z)
		if horizontal.length_squared() <= 30.25 and absf(position.y - nearest.y) <= 5.5:
			return true
	return false

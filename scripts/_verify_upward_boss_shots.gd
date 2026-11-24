extends SceneTree

const PlayerScene := preload("res://scenes/player.tscn")

var _passed := 0
var _failed := 0


class FakeBoss extends StaticBody3D:
	pass


class ShotTarget extends StaticBody3D:
	var hits: int = 0

	func take_damage(_amount: float, _point: Vector3, _direction: Vector3) -> void:
		hits += 1


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if ok:
		_passed += 1
		print("  PASS  %s" % label)
	else:
		_failed += 1
		push_error("FAIL  %s" % label)


func _make_box(parent: Node3D, name: String, position: Vector3,
			size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = name
	body.position = position
	_add_box_shape(body, Vector3.ZERO, size)
	parent.add_child(body)
	return body


func _add_box_shape(body: StaticBody3D, position: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.position = position
	collision.shape = shape
	body.add_child(collision)


func _make_boss(parent: Node3D, position: Vector3) -> FakeBoss:
	var boss := FakeBoss.new()
	boss.position = position
	boss.add_to_group("bosses")
	var shape := SphereShape3D.new()
	shape.radius = 0.6
	var collision := CollisionShape3D.new()
	collision.shape = shape
	boss.add_child(collision)
	parent.add_child(boss)
	return boss


func _ray(weapon: Weapon, from: Vector3, to: Vector3, feet_y: float = 2.5) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = false
	return weapon._raycast_shot(root.get_world_3d().direct_space_state, query, feet_y)


func _run() -> void:
	var stage := Node3D.new()
	root.add_child(stage)
	var platform := _make_box(stage, "Platform", Vector3(0, 2, 0), Vector3(10, 1, 10))
	_make_box(stage, "UpperPlatform", Vector3(0, 4, 0), Vector3(10, 0.5, 10))
	var boss := _make_boss(stage, Vector3(0, 6, 0))
	var target := ShotTarget.new()
	target.position = Vector3(2, 6, 0)
	_add_box_shape(target, Vector3.ZERO, Vector3.ONE)
	stage.add_child(target)
	var wall := _make_box(stage, "Wall", Vector3(10, 3.5, 0), Vector3(0.5, 4, 4))
	_make_boss(stage, Vector3(13, 3.5, 0))
	var shared_body := _make_box(stage, "SlabAndWall", Vector3(20, 4, 0), Vector3(5, 0.5, 4))
	_add_box_shape(shared_body, Vector3(2, 2, 0), Vector3(0.5, 4, 4))
	var player: Player = PlayerScene.instantiate() as Player
	player.position = Vector3(4, 2.5, 0)
	stage.add_child(player)
	player.set_physics_process(false)
	var weapon: Weapon = player.get_node("Weapon") as Weapon
	await physics_frame

	var space: PhysicsDirectSpaceState3D = root.get_world_3d().direct_space_state
	var camera_pos := Vector3(4, 0, 3)
	var aim := Vector3(4, 9, -2)
	var raw_query := PhysicsRayQueryParameters3D.create(camera_pos, aim, 1, [player.get_rid()])
	var raw_hit: Dictionary = space.intersect_ray(raw_query)
	_check(raw_hit.get("collider") == platform, "复现抬头时相机射线先打中脚下平台")
	weapon.spread_aim = 0.0
	weapon.spread_hip = 0.0
	player.cam.global_position = camera_pos
	player.cam.look_at(aim, Vector3.UP)
	weapon._fire_raycast()
	var expected_end: Vector3 = camera_pos + (aim - camera_pos).normalized() * weapon.range_meters
	var bolts: Array = weapon.get("_in_flight")
	_check(not bolts.is_empty() and expected_end.is_equal_approx(bolts.back()[2]),
		"实际开火时，上方没有目标，弹丸越过脚下平台和上层平台")

	var upward_hit := _ray(weapon, Vector3(0, 0, 0), Vector3(0, 10, 0))
	_check(upward_hit.get("collider") == boss,
		"向上射击穿过平台底面后命中 Boss")

	player.cam.global_position = Vector3(2, 0, 0)
	player.cam.look_at(target.global_position, Vector3.FORWARD)
	weapon._fire_raycast()
	_check(target.hits == 1, "实际开火可命中平台上方的普通目标")

	var side_hit := _ray(weapon, Vector3(6, 0, 0), Vector3(1, 5, 0))
	_check(side_hit.is_empty(), "起点在脚下时，平台的侧边也不截住向上的射线")

	var horizontal_hit := _ray(weapon, Vector3(6, 3.5, 0), Vector3(14, 3.5, 0))
	_check(horizontal_hit.get("collider") == wall, "水平射击仍被墙体遮挡")

	var downward_hit := _ray(weapon, Vector3(0, 3, 0), Vector3(0, 0, 0))
	_check(downward_hit.get("collider") == platform, "向下瞄准时能击中平台顶面")

	var shared_body_hit := _ray(weapon, Vector3(19, 2.5, 0), Vector3(25, 8.5, 0))
	_check(shared_body_hit.get("collider") == shared_body and int(shared_body_hit["shape"]) == 1,
		"穿过底面后仍能击中同一碰撞体上的墙")

	print("结果：%d 通过，%d 失败" % [_passed, _failed])
	stage.queue_free()
	await process_frame
	quit(0 if _failed == 0 else 1)

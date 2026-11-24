extends SceneTree

const WeaponScript := preload("res://scripts/weapon.gd")

var _passed := 0
var _failed := 0


class FakeBoss extends StaticBody3D:
	pass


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
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	parent.add_child(body)
	return body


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


func _ray(weapon: Node, from: Vector3, to: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = false
	return weapon.call("_raycast_upward_through_platforms_to_boss",
		root.get_world_3d().direct_space_state, query, (to - from).normalized())


func _run() -> void:
	var stage := Node3D.new()
	root.add_child(stage)
	var platform := _make_box(stage, "Platform", Vector3(0, 2, 0), Vector3(10, 1, 10))
	var boss := _make_boss(stage, Vector3(0, 6, 0))
	var wall := _make_box(stage, "Wall", Vector3(10, 3.5, 0), Vector3(0.5, 4, 4))
	var horizontal_boss := _make_boss(stage, Vector3(13, 3.5, 0))
	var weapon: Node = WeaponScript.new()
	await physics_frame

	var upward_hit := _ray(weapon, Vector3(0, 0, 0), Vector3(0, 10, 0))
	_check(upward_hit.get("collider") == boss,
		"向上射击穿过平台底面后命中平台上方的 Boss")

	var empty_upward_hit := _ray(weapon, Vector3(4, 0, 0), Vector3(4, 10, 0))
	_check(empty_upward_hit.get("collider") == platform,
		"平台上方没有 Boss 时仍命中平台")

	var horizontal_hit := _ray(weapon, Vector3(6, 3.5, 0), Vector3(14, 3.5, 0))
	_check(horizontal_hit.get("collider") == wall and horizontal_hit.get("collider") != horizontal_boss,
		"水平射击仍被墙体遮挡")

	print("结果：%d 通过，%d 失败" % [_passed, _failed])
	weapon.free()
	stage.queue_free()
	await process_frame
	quit(0 if _failed == 0 else 1)

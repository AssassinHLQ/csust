extends SceneTree
## 验证 609 画室保存的 10 个独立盒碰撞。

const EXPECTED_COUNT := 10
const MIN_GAP := 0.11

var passed := 0
var failed := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate() as Node3D
	var room := game.get_node_or_null("Room609") as Node3D
	var fixed := game.get_node_or_null("Room609/RoomCollision") as StaticBody3D
	if room == null or fixed == null:
		_check(false, "Room609 与固定碰撞存在")
		_finish()
		return
	var scattered := room.get_node_or_null("ScatteredCollisions") as StaticBody3D
	_check(scattered != null and scattered.owner == game and scattered.collision_layer == 1,
		"散布碰撞体保存在场景中并使用世界碰撞层")
	if scattered == null:
		game.free()
		_finish()
		return
	var shapes: Array[Shape3D] = []
	var boxes: Array[AABB] = []
	_check(scattered.get_child_count() == EXPECTED_COUNT, "场景里有 10 个散布碰撞体")
	for node in scattered.get_children():
		var collision := node as CollisionShape3D
		_check(collision != null and collision.owner == game and not collision.disabled,
			"%s 是保存且启用的碰撞节点" % node.name)
		if collision == null or not (collision.shape is BoxShape3D):
			continue
		_check(not shapes.has(collision.shape), "%s 使用独立 BoxShape3D 资源" % collision.name)
		shapes.append(collision.shape)
		var size: Vector3 = (collision.shape as BoxShape3D).size
		var box: AABB = collision.transform * AABB(-size * 0.5, size)
		boxes.append(box)
		for fixed_node in fixed.get_children():
			var fixed_shape := fixed_node as CollisionShape3D
			if fixed_shape == null or not (fixed_shape.shape is BoxShape3D):
				continue
			var fixed_size: Vector3 = (fixed_shape.shape as BoxShape3D).size
			var fixed_box: AABB = fixed_shape.transform * AABB(-fixed_size * 0.5, fixed_size)
			_check(not _overlaps(box, fixed_box), "%s 不与固定物件 %s 重叠" % [collision.name, fixed_shape.name])
	for i in boxes.size():
		for j in range(i + 1, boxes.size()):
			_check(not _overlaps(boxes[i].grow(MIN_GAP * 0.5), boxes[j].grow(MIN_GAP * 0.5)),
				"碰撞体 %02d 与 %02d 分离" % [i + 1, j + 1])
	var player := game.get_node("Player") as Node3D
	var player_box := AABB(player.position, Vector3(0.0, 1.6, 0.0)).grow(0.85)
	for i in boxes.size():
		_check(not _overlaps(boxes[i], player_box), "碰撞体 %02d 避开玩家出生点" % (i + 1))
	print("[Room609RandomCollisionTest] %d 通过 / %d 失败" % [passed, failed])
	game.free()
	quit(1 if failed > 0 else 0)


func _overlaps(a: AABB, b: AABB) -> bool:
	return a.position.x < b.end.x and a.end.x > b.position.x \
		and a.position.y < b.end.y and a.end.y > b.position.y \
		and a.position.z < b.end.z and a.end.z > b.position.z


func _check(ok: bool, message: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		print("[FAIL] " + message)


func _finish() -> void:
	print("[Room609RandomCollisionTest] %d 通过 / %d 失败" % [passed, failed])
	quit(1)

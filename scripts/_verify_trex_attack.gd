extends SceneTree
## Exercise the current campus attack and crossing back into town during windup.
var _fail: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var level: Node3D = (load("res://scenes/next_level.tscn") as PackedScene).instantiate()
	root.add_child(level)
	var player: Player = level.get_node("Player") as Player
	player.set_physics_process(false)
	var boss: BossAttacker = level.get_node("TrexBossA") as BossAttacker
	boss.set_process(false)
	var disk: MeshInstance3D = boss.get_node("AttackTelegraph") as MeshInstance3D
	player.global_position = boss.global_position + boss.facing() * 8.0
	for i in 8:
		await physics_frame

	boss.call("_attack", player)
	_check(disk.visible, "campus attack shows its warning disk")
	player.global_position = disk.global_position
	var original_health: float = player.health
	await create_timer(0.6).timeout
	_check(player.health < original_health, "campus attack damages a player in the warning disk")
	_check(not disk.visible, "warning disk hides after impact")
	await create_timer(1.2).timeout

	# Place the boss on a test surface spanning the boundary so the warning disk
	# can overlap town. This deliberately separates zone logic from scan terrain.
	var floor_body: StaticBody3D = StaticBody3D.new()
	var floor_shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(20, 1, 25)
	floor_shape.shape = box
	floor_body.position = Vector3(60, 39.5, -82)
	floor_body.add_child(floor_shape)
	level.add_child(floor_body)
	boss.global_position = Vector3(60, 40.1, -84)
	boss.rotation.y = 0.0
	player.global_position = Vector3(60, 40.1, -85)
	await physics_frame
	await physics_frame
	boss.call("_attack", player)
	_check(disk.visible and boss.call("_campus_chase_allowed", player),
		"attack can wind up while the player is in campus")
	player.global_position = Vector3(60, 40.1, -77)
	_check(not boss.call("_campus_chase_allowed", player)
		and Vector2(disk.global_position.x - player.global_position.x,
			disk.global_position.z - player.global_position.z).length() < 11.0,
		"player returned to town while inside the attack radius")
	original_health = player.health
	await create_timer(1.0).timeout
	_check(is_equal_approx(player.health, original_health),
		"attack damage is cancelled when the player returns to town")
	print("[verify_trex_attack] %d failures" % _fail)
	quit(1 if _fail > 0 else 0)


func _check(ok: bool, label: String) -> void:
	print("  [%s] %s" % ["PASS" if ok else "FAIL", label])
	if not ok:
		_fail += 1

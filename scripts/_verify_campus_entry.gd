extends SceneTree
## Traverse the production hall exit, original bridge and scan bridge with the real player.
var _player: CharacterBody3D
var _passed := 0
var _failed := 0

func _initialize() -> void:
	if DisplayServer.get_name() != "headless" or not OS.get_cmdline_user_args().has("--no-capture"):
		quit(2)
		return
	_run.call_deferred()

func _check(ok: bool, label: String, detail: Variant = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	print("[entry] %s %s %s" % ["PASS" if ok else "FAIL", label, detail])

func _tick(frames: int) -> void:
	for i in frames:
		await physics_frame
		_player.call("_physics_process", 1.0 / 60.0)

func _keep_collisions(node: Node) -> void:
	if node is CollisionObject3D:
		node.disable_mode = CollisionObject3D.DISABLE_MODE_KEEP_ACTIVE
	for child in node.get_children():
		_keep_collisions(child)

func _run() -> void:
	AudioServer.set_bus_mute(0, true)
	root.size = Vector2i(1600, 900)
	preload("res://scripts/ui_skin.gd").ui_font().get_string_size("COST 0123456789", HORIZONTAL_ALIGNMENT_LEFT, -1, 16)
	await process_frame
	await process_frame
	var world := (load("res://scenes/next_level.tscn") as PackedScene).instantiate() as Node3D
	_keep_collisions(world)
	world.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(world)
	_player = world.get_node("Player") as CharacterBody3D
	await _tick(8)
	var scoreboard := world.get_node_or_null("Scoreboard") as Label3D
	_check(scoreboard != null and not scoreboard.visible, "target count label hidden")
	var ground := world.get_node_or_null("CampusGround") as MeshInstance3D
	var ground_mesh := ground.mesh as BoxMesh if ground != null else null
	_check(ground_mesh != null and ground_mesh.size.is_equal_approx(Vector3(575.6, 0.08, 483.4)),
		"continuous campus ground covers the arena footprint")
	var town_collision := world.get_node_or_null("RenaissanceTown/TownCollision") as StaticBody3D
	_check(town_collision != null and town_collision.collision_layer == 1,
		"town collision is enabled")
	var town_hit := false
	var town_hit_point := Vector3.ZERO
	if town_collision != null:
		for x in range(-80, 81, 8):
			for z in range(-110, 71, 8):
				var query := PhysicsRayQueryParameters3D.create(
					Vector3(x, 60.0, z), Vector3(x, -5.0, z), 1)
				var hit := world.get_world_3d().direct_space_state.intersect_ray(query)
				if hit.get("collider") == town_collision:
					town_hit = true
					town_hit_point = hit["position"]
					break
			if town_hit:
				break
	_check(town_hit, "city building blocks a ray outside the bridge", town_hit_point)
	var spawn: Vector3 = (world.get_node("SpawnPoint") as Node3D).global_position
	var arrival: Vector3 = world.get_node("ReturnGate").call("arrival_point")
	for position in [spawn, arrival]:
		_player.global_position = position
		_player.velocity = Vector3.ZERO
		_player.set("_yaw", 0.0)
		(_player.get("rig") as Node3D).rotation.y = 0.0
		await _tick(40)
		var before: Vector3 = _player.global_position
		Input.action_press("move_right")
		await _tick(30)
		Input.action_release("move_right")
		_check(_player.global_position.x - before.x > 0.7,
			"player can walk across the plaza after landing at %s" % position)
	# Reproduce the stall against the city facade with simultaneous thrust.
	_player.global_position = spawn
	_player.velocity = Vector3.ZERO
	_player.call("set_flight_lock", true)
	Input.action_press("move_forward")
	for frame in 94:
		_player.velocity.y = 7.0
		await _tick(1)
	Input.action_release("move_forward")
	_check(_player.global_position.y > 6.0 and _player.global_position.z > 2.1,
		"mech can climb the facade without flying through its wall", _player.global_position)
	var before_steer: Vector3 = _player.global_position
	Input.action_press("move_right")
	await _tick(42)
	Input.action_release("move_right")
	_check(_player.global_position.x - before_steer.x > 1.0,
		"mech can steer sideways off the facade seam", _player.global_position)
	_player.call("set_flight_lock", false)
	_player.velocity = Vector3.ZERO
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://scenes/campus_splattransform/manifest.json"))
	var points: Array[Vector3] = [Vector3(10, -.02, -57), Vector3(10, -.02, -60)]
	for p in meta["access"]["bridge_points"]:
		points.append(Vector3(p[0], p[1], p[2]))
	points.append(points[-1] + Vector3(0, 0, -3))
	for reverse in [false, true]:
		var route := points.duplicate()
		if reverse:
			route.reverse()
		_player.global_position = route[0] + Vector3.UP * .1
		_player.velocity = Vector3.ZERO
		await _tick(60)
		var target := 1
		var stuck := 0
		var frames := 0
		Input.action_press("move_forward")
		Input.action_press("sprint")
		while target < route.size() and frames < 4000 and stuck < 90:
			var delta: Vector3 = route[target] - _player.global_position
			var yaw := atan2(-delta.x, -delta.z)
			_player.set("_yaw", yaw)
			(_player.get("rig") as Node3D).rotation.y = yaw
			var before := _player.global_position
			await _tick(1)
			frames += 1
			stuck = stuck + 1 if before.distance_to(_player.global_position) < .003 else 0
			if Vector2(delta.x, delta.z).length() < .25:
				target += 1
		Input.action_release("move_forward")
		Input.action_release("sprint")
		var contacts: Array = []
		for i in _player.get_slide_collision_count():
			var hit := _player.get_slide_collision(i)
			contacts.append({"collider": str(hit.get_collider().get_path()), "normal": str(hit.get_normal()), "at": str(hit.get_position())})
		_check(target == route.size(), "production entrance and full bridge reverse=%s" % reverse,
			{"waypoint": target, "total": route.size(), "position": str(_player.global_position), "frames": frames, "contacts": contacts})
	_check(Input.mouse_mode != Input.MOUSE_MODE_CAPTURED, "mouse remains uncaptured")
	print("[entry] RESULT %d passed / %d failed" % [_passed, _failed])
	world.free()
	quit(0 if _failed == 0 else 1)

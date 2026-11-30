extends SceneTree
## Check town collisions and fly between the town and campus with the real player.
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
	for node_name: String in ["Target1", "Target2", "Target3", "Scoreboard", "Goal", "ExitDoor"]:
		_check(not world.has_node(node_name), "legacy target challenge node removed: " + node_name)
	_check(not world.has_node("CampusGround") and not world.has_node("CampusPlinth"),
		"opaque campus floor and skirt are absent")
	var plaza_mesh := world.get_node("Plaza/Mesh") as MeshInstance3D
	var plaza_collision := world.get_node("Plaza/Collision") as CollisionShape3D
	var plaza_box := plaza_collision.shape as BoxShape3D
	_check(plaza_mesh.global_transform.is_equal_approx(plaza_collision.global_transform)
		and (plaza_mesh.mesh as BoxMesh).size.is_equal_approx(plaza_box.size),
		"plaza collision matches the enlarged mesh in size and position")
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
	_check(town_hit, "city building blocks a ray", town_hit_point)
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
	var town := world.get_node("RenaissanceTown") as Node3D
	var drum := town.get_node("TownCollision/Lantern_Drum") as CollisionShape3D
	var drum_shape := drum.shape as ConvexPolygonShape3D
	_check(drum_shape.points[0].y + drum.position.y < 45.4,
		"lantern base extends through the roof under its outer ring")
	await _verify_town_obstacles(town)
	await _verify_campus_gate(town)
	var campus := world.get_node("CampusCollision") as Node3D
	_check(campus.global_transform.is_equal_approx(Transform3D.IDENTITY),
		"campus scan collision keeps its baked world coordinates")
	_check(not campus.has_node("CampusBridgeExtension") and not world.has_node("CampusBridge"),
		"blue and yellow bridge and its base are absent")
	var carrier := _player.get_node("Arisu/CarrierForm")
	var town_start := Vector3(0, -.02, -25)
	var campus_start := Vector3(-62, 5.1, -155)
	_player.global_position = town_start + Vector3.UP * .1
	await _tick(60)
	preload("res://scripts/mech_state.gd").set_carrier_for_test(true)
	_check(bool(carrier.call("set_form", true)), "player can transform for the campus flight")
	_check(await _fly_to(carrier, campus_start), "mech flies from town to campus and lands", _player.global_position)
	_check(await _fly_to(carrier, town_start), "mech flies back to town and lands", _player.global_position)
	_check(Input.mouse_mode != Input.MOUSE_MODE_CAPTURED, "mouse remains uncaptured")
	print("[entry] RESULT %d passed / %d failed" % [_passed, _failed])
	world.queue_free()
	await process_frame
	quit(0 if _failed == 0 else 1)


func _fly_to(carrier: Node, destination: Vector3) -> bool:
	const CROSSING_HEIGHT := 32.0
	carrier.call("_take_off")
	Input.action_press("jump")
	carrier.set("_rise_held", true)
	carrier.set("_rise_pressed_at", Time.get_ticks_msec() - 1000)
	for frame in 480:
		if _player.global_position.y >= CROSSING_HEIGHT:
			break
		carrier.call("_tick_flight", 1.0 / 60.0)
		await _tick(1)
	Input.action_release("jump")
	if _player.global_position.y < CROSSING_HEIGHT:
		return false

	Input.action_press("move_forward")
	Input.action_press("sprint")
	for frame in 900:
		var delta := destination - _player.global_position
		var distance := Vector2(delta.x, delta.z).length()
		var speed := Vector2(_player.velocity.x, _player.velocity.z).length()
		# Release movement one braking distance before the landing point.
		if distance <= maxf(.35, speed * speed / 24.0):
			break
		if distance < 25.0:
			Input.action_release("sprint")
		var yaw := atan2(-delta.x, -delta.z)
		_player.set("_yaw", yaw)
		(_player.get("rig") as Node3D).rotation.y = yaw
		carrier.call("_tick_flight", 1.0 / 60.0)
		await _tick(1)
	Input.action_release("move_forward")
	Input.action_release("sprint")
	Input.action_press("crouch")
	for frame in 480:
		if not bool(carrier.call("is_flying")):
			break
		carrier.call("_tick_flight", 1.0 / 60.0)
		await _tick(1)
	Input.action_release("crouch")
	var difference := _player.global_position - destination
	return _player.is_on_floor() and absf(difference.y) < .6 and Vector2(difference.x, difference.z).length() < 2.0


func _verify_town_obstacles(town: Node3D) -> void:
	for x in [0.0, 1.4, 2.1]:
		_place_at_town(town, Vector3(x, .12, 8.6))
		_face_town(town, Vector3.FORWARD)
		await _tick(20)
		Input.action_press("move_forward")
		await _tick(100)
		Input.action_release("move_forward")
		var top := town.to_local(_player.global_position)
		_check(top.y > .90 and top.z < 5.65, "clock tower steps support walking", top)
		Input.action_press("move_back")
		await _tick(50)
		Input.action_release("move_back")
		_check(town.to_local(_player.global_position).z - top.z > 1.0, "player can back away down the steps", top)
	for height in [2.4, 7.8, 14.2]:
		_place_at_town(town, Vector3(-15.0, height, 21.2))
		_face_town(town, Vector3.BACK)
		_player.call("set_flight_lock", true)
		Input.action_press("move_forward")
		for frame in 85:
			_player.velocity.y = .7
			await _tick(1)
		Input.action_release("move_forward")
		var end := town.to_local(_player.global_position)
		_check(end.z > 24.0 and end.z < 25.0, "mech stops outside the house while rising", end)
		Input.action_press("move_back")
		for frame in 55:
			_player.velocity.y = 0.0
			await _tick(1)
		Input.action_release("move_back")
		_check(end.z - town.to_local(_player.global_position).z > 1.0, "mech can retreat from the facade", end)
	_player.call("set_flight_lock", false)


func _verify_campus_gate(town: Node3D) -> void:
	_place_at_town(town, Vector3(0.0, 0.12, 72.0))
	_face_town(town, Vector3.BACK)
	await _tick(25)
	Input.action_press("move_forward")
	for frame in 750:
		if town.to_local(_player.global_position).z >= 94.5:
			break
		await _tick(1)
	Input.action_release("move_forward")
	var campus_position: Vector3 = town.to_local(_player.global_position)
	_check(campus_position.z >= 94.5 and _player.is_on_floor(),
		"player walks through the town gate onto the scanned campus", campus_position)
	_face_town(town, Vector3.FORWARD)
	Input.action_press("move_forward")
	for frame in 750:
		if town.to_local(_player.global_position).z <= 73.0:
			break
		await _tick(1)
	Input.action_release("move_forward")
	var town_position: Vector3 = town.to_local(_player.global_position)
	_check(town_position.z <= 73.0 and _player.is_on_floor(),
		"player walks back through the town gate", town_position)


func _place_at_town(town: Node3D, at: Vector3) -> void:
	_player.call("set_flight_lock", false)
	_player.global_position = town.to_global(at)
	_player.velocity = Vector3.ZERO


func _face_town(town: Node3D, direction: Vector3) -> void:
	var motion := town.global_basis * direction
	var yaw := atan2(-motion.x, -motion.z)
	_player.set("_yaw", yaw)
	(_player.get("rig") as Node3D).rotation.y = yaw

extends SceneTree
## Headless acceptance of the real player at scan boundaries.
const SCENE := "res://scenes/campus_splattransform.tscn"
var _world: Node3D
var _player: CharacterBody3D
var _space: PhysicsDirectSpaceState3D
var _passed := 0
var _failed := 0
var _results: Array = []
var _access := "res://scenes/campus_splattransform/manifest.json"
var _scene := SCENE

func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--access="):
			_access = arg.trim_prefix("--access=")
		elif arg.begins_with("--scene="):
			_scene = arg.trim_prefix("--scene=")
	if DisplayServer.get_name() != "headless" or not OS.get_cmdline_user_args().has("--no-capture"):
		quit(2)
		return
	_run.call_deferred()

func _check(ok: bool, label: String, detail: Variant = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	_results.append({"ok": ok, "label": label, "detail": detail})
	print("[access] %s %s %s" % ["PASS" if ok else "FAIL", label, str(detail)])

func _ray(at: Vector3, top := 8.0) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(Vector3(at.x, top, at.z), Vector3(at.x, -40.0, at.z), 1)
	query.exclude = [_player.get_rid()]
	return _space.intersect_ray(query)

func _direction(to: Vector3) -> void:
	var d := to - _player.global_position
	d.y = 0.0
	if d.length_squared() > .00001:
		var yaw := atan2(-d.x, -d.z)
		_player.set("_yaw", yaw)
		(_player.get("rig") as Node3D).rotation.y = yaw

func _settle(at: Vector3) -> void:
	for action in ["move_forward", "sprint", "jump"]:
		Input.action_release(action)
	_player.global_position = at + Vector3.UP * .08
	_player.velocity = Vector3.ZERO
	for i in 120:
		await physics_frame
		_player.call("_physics_process", 1.0 / 60)

func _run() -> void:
	AudioServer.set_bus_mute(0, true)
	_world = Node3D.new()
	root.add_child(_world)
	_world.add_child((load(_scene) as PackedScene).instantiate())
	_player = (load("res://scenes/player.tscn") as PackedScene).instantiate() as CharacterBody3D
	_player.safe_margin = .004
	_world.add_child(_player)
	_player.set_physics_process(false)
	_player.set_process_input(false)
	_player.set_process_unhandled_input(false)
	var carrier := _player.get_node_or_null("Arisu/CarrierForm")
	if carrier != null:
		carrier.process_mode = Node.PROCESS_MODE_DISABLED
	for i in 6:
		await physics_frame
	_space = _world.get_world_3d().direct_space_state
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(_access))
	if meta.has("access"):
		meta = meta["access"]
	_check(_world.get_child(0).get_node_or_null("CampusBridgeExtension") == null,
		"scan wrapper has no bridge")
	await _guards(meta["guard_test_edges"] if meta.has("guard_test_edges") else meta["edges"])
	_check(Input.mouse_mode != Input.MOUSE_MODE_CAPTURED, "mouse stays uncaptured")
	var report := {"passed": _passed, "failed": _failed, "checks": _results, "rendering": "headless; no rendered FPS measured"}
	var file := FileAccess.open("res://_tools/_tmp/collision_validation/campus_access.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
	print("[access] RESULT %d passed / %d failed" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)

func _guards(edges: Array) -> void:
	var candidates: Array = []
	var capsule := CapsuleShape3D.new()
	capsule.radius = .3
	capsule.height = 1.5
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = capsule
	query.collision_mask = 1
	query.exclude = [_player.get_rid()]
	for k in range(0, edges.size(), maxi(1, edges.size() / 600)):
		var edge: Dictionary = edges[k]
		var y: float = edge["surface_y"]
		if y < -8.0 or y > 6.0:
			continue
		var outward := Vector3(edge["outward"][0], 0, edge["outward"][1])
		var center := Vector3((edge["a"][0] + edge["b"][0]) * .5, y, (edge["a"][1] + edge["b"][1]) * .5)
		var start := center - outward * .8
		var hit := _ray(start)
		if hit.is_empty() or absf(float(hit["position"].y) - y) > .7:
			continue
		start.y = float(hit["position"].y)
		query.transform.origin = start + Vector3.UP * .85
		if not _space.intersect_shape(query, 1).is_empty():
			continue
		candidates.append({"start": start, "direction": outward})
		if candidates.size() >= 32:
			break
	_check(candidates.size() >= 16, "distributed guard motion samples", candidates.size())
	var stopped := 0
	var detours := 0
	var scan_stops := 0
	var details: Array = []
	for candidate in candidates:
		var start: Vector3 = candidate["start"]
		var direction: Vector3 = candidate["direction"]
		await _settle(start)
		_direction(start + direction * 10)
		var stood := _player.is_on_floor()
		var settled := _player.global_position
		var trace: Array = []
		var supported_frames := 0
		var lowest := _player.global_position.y
		var touched := false
		var touched_scan := false
		Input.action_press("move_forward")
		for i in 100:
			await physics_frame
			_player.call("_physics_process", 1.0 / 60)
			lowest = minf(lowest, _player.global_position.y)
			var support := _ray(_player.global_position, _player.global_position.y + .4)
			if not support.is_empty() and absf(_player.global_position.y - float(support["position"].y)) < .7:
				supported_frames += 1
			if i % 10 == 0:
				trace.append({"at": str(_player.global_position), "supported": not support.is_empty()})
			for ci in _player.get_slide_collision_count():
				var collider: Object = _player.get_slide_collision(ci).get_collider()
				if collider is Node and collider.name == "ScanBoundary":
					touched = true
				elif collider is Node and collider.name.begins_with("Tile_") and absf(_player.get_slide_collision(ci).get_normal().y) < .7:
					touched_scan = true
		Input.action_release("move_forward")
		var travel := (_player.global_position - start).dot(direction)
		var sideways := absf((_player.global_position - start).dot(Vector3(-direction.z, 0, direction.x)))
		# Finite holes have corners: walking around one on measured ground is
		# valid. Keep those samples and require support on every simulated frame.
		var detour := travel >= .9 and sideways > .3 and supported_frames == 100
		var scan_stop := not touched and touched_scan and travel < .9 and supported_frames == 100
		var end := _player.global_position
		Input.action_press("move_back")
		for i in 90:
			await physics_frame
			_player.call("_physics_process", 1.0 / 60)
		Input.action_release("move_back")
		var retreat := (end - _player.global_position).dot(direction)
		var escape := Vector2(_player.global_position.x - end.x, _player.global_position.z - end.z).length()
		var escape_action := "move_back"
		# A second real wall may limit straight reverse movement. Try ordinary
		# steering along the boundary and record that separately from reversing.
		if escape <= 1.0:
			for actions in [["move_left"], ["move_right"], ["move_back", "move_left"], ["move_back", "move_right"]]:
				for action in actions:
					Input.action_press(action)
				for i in 90:
					await physics_frame
					_player.call("_physics_process", 1.0 / 60)
				for action in actions:
					Input.action_release(action)
				escape = Vector2(_player.global_position.x - end.x, _player.global_position.z - end.z).length()
				escape_action = str(actions)
				if escape > 1.0:
					break
		# Descending scanned terrain can leave a short airborne interval after
		# releasing movement. Require an actual landing before accepting escape.
		for i in 60:
			if _player.is_on_floor():
				break
			await physics_frame
			_player.call("_physics_process", 1.0 / 60)
		var support := _ray(_player.global_position, _player.global_position.y + .4)
		var escaped_safely := escape > 1.0 and not support.is_empty() and absf(_player.global_position.y - float(support["position"].y)) < .7
		var ok := stood and (touched or scan_stop) and (travel < .9 or detour) and lowest >= start.y - .7 and escaped_safely
		details.append({"start": str(start), "end": str(end), "contact": touched,
			"travel": travel, "sideways": sideways, "supported_frames": supported_frames,
			"retreat_m": retreat, "escape_m": escape, "escape_action": escape_action, "kind": "supported detour" if detour else ("scan barrier before edge" if scan_stop else "guard stop"), "ok": ok})
		if ok:
			stopped += 1
			if detour:
				detours += 1
			if scan_stop:
				scan_stops += 1
		else:
			print("[access] guard detail ", {"start": str(start), "settled": str(settled), "stood": stood, "end": str(_player.global_position), "contact": touched, "travel": travel, "trace": trace})
	_check(stopped == candidates.size(), "real player stays protected from scan void and can steer away", {"protected": stopped, "samples": candidates.size(), "supported_detours": detours, "native_scan_stops": scan_stops, "details": details})

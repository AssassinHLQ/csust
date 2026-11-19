extends SceneTree
## Regression: a non-respawning scene boss stays defeated after the scene is reloaded.

const NEXT_SCENE := "res://scenes/next_level.tscn"

var _fails := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	if not ok:
		_fails += 1
	print("  [%s] %s" % ["PASS" if ok else "FAIL", message])


func _load_next_level() -> bool:
	var err := change_scene_to_file(NEXT_SCENE)
	if err != OK:
		_check(false, "load next_level.tscn: %s" % error_string(err))
		return false
	for _i in 120:
		await process_frame
		if current_scene != null and current_scene.name == "NextLevel":
			return true
	_check(false, "NextLevel became current scene")
	return false


func _run() -> void:
	print("=== Boss scene persistence ===")
	if not await _load_next_level():
		quit(1)
		return
	var first := current_scene.get_node_or_null("TrexBossA")
	_check(first != null, "TrexBossA exists on first entry")
	if first == null:
		quit(1)
		return
	_check(first.get("_campus_footprint") != null,
		"production Trex reads the campus floor footprint")
	first.call("take_damage", 1.0e9, Vector3.ZERO, Vector3.ZERO)
	_check(first.get("_dead") == true, "TrexBossA is defeated")
	var remembered_key: String = first.get("_scene_boss_key")
	_check(not remembered_key.is_empty(), "defeat has a stable scene identity")
	_check(Boss._defeated_scene_bosses.has(remembered_key), "defeat is recorded")

	# Let the scene's unrelated asynchronous asset warmup finish before intentionally unloading it.
	await create_timer(3.0).timeout
	if not await _load_next_level():
		quit(1)
		return
	await process_frame
	_check(current_scene.get_node_or_null("TrexBossA") == null,
		"defeated boss is removed on re-entry")
	_check(current_scene.get_node_or_null("TrexBossB") != null,
		"unrelated boss remains present")
	_check(get_nodes_in_group("bosses").size() == 2,
		"defeated boss is excluded from boss targeting and HUD binding")
	_check(current_scene.get("_trex_total") == 3 and current_scene.get("_trex_left") == 2,
		"historical defeat counts toward the three-boss finale")
	for boss_name in ["TrexBossB", "TrexBossC"]:
		current_scene.get_node(boss_name).call("take_damage", 1.0e9, Vector3.ZERO, Vector3.ZERO)
	await create_timer(3.0).timeout
	if not await _load_next_level():
		quit(1)
		return
	_check(current_scene.get("_trex_total") == 3 and current_scene.get("_trex_left") == 0,
		"all previously defeated bosses are recognized without re-emitting death")
	_check(current_scene.get("_final_started") == true,
		"final phase starts when re-entry finds all three already defeated")

	Boss.clear_scene_boss_defeats()
	await create_timer(3.0).timeout
	if not await _load_next_level():
		quit(1)
		return
	_check(get_nodes_in_group("bosses").size() == 3,
		"clearing run state lets a new playthrough spawn all three bosses")
	print("=== Result: %d failures ===" % _fails)
	quit(0 if _fails == 0 else 1)

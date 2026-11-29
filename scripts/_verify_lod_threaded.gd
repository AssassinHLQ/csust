extends SceneTree
## Verify the same low-detail model stays in use from the street to the interior.

const ROOM: String = "res://scenes/esports_room.tscn"
const LOW_MODEL: String = "res://models/esports_room/esports_room.glb"
const DISABLED_ASSETS: Array[String] = [
	"res://models/esports_room/esports_room_high.glb",
	"res://models/esports_room/esports_room_mid.glb",
]

var _failures: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var scene: PackedScene = load(ROOM)
	var room: Node3D = scene.instantiate()
	room.hide()
	root.add_child(room)
	for i: int in 3:
		await process_frame
	var model: Node3D = room.get_node_or_null("Room") as Node3D
	_check(model != null and model.scene_file_path == LOW_MODEL, "uses the existing room GLB")
	_check(room.has_node("HardwareStorageRoom/PC5090Rig"), "hardware room and workstation are present")
	_check(not room.has_node("Lod"), "no separate room LOD loader")
	_check(room.has_node("BakedCollision") and room.has_node("Lights"), "collisions and lighting remain in the scene")
	if model == null:
		quit(1)
		return

	var camera := Camera3D.new()
	root.add_child(camera)
	camera.make_current()
	for distance: float in [45.0, 20.0, 3.0]:
		camera.position = Vector3(0.0, 1.6, distance)
		room.show()
		for i: int in 8:
			await process_frame
		_check(model.is_visible_in_tree(), "same model is visible at %.0f m" % distance)
	room.hide()
	_check(not model.is_visible_in_tree(), "hidden room keeps the purchase visibility behavior")
	for path: String in DISABLED_ASSETS:
		_check(not ResourceLoader.has_cached(path), "%s is absent from the runtime cache" % path.get_file())

	var preset := ConfigFile.new()
	var config_ok: bool = preset.load("res://export_presets.cfg") == OK
	var exclude: String = str(preset.get_value("preset.0", "exclude_filter", ""))
	for path: String in DISABLED_ASSETS:
		var excluded: bool = false
		for pattern: String in exclude.split(","):
			excluded = excluded or path.trim_prefix("res://").matchn(pattern.strip_edges())
		_check(config_ok and excluded, "%s is excluded from Windows export" % path.get_file())

	print("[esports-low] %d failures" % _failures)
	quit(0 if _failures == 0 else 1)


func _check(ok: bool, label: String) -> void:
	print("[esports-low] %s %s" % ["PASS" if ok else "FAIL", label])
	if not ok:
		_failures += 1

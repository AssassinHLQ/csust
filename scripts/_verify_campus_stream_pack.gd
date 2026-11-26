extends SceneTree
## Verify the release preset ships the SOG source used for runtime cache generation.

var _failures := 0
var _passed := 0


func _initialize() -> void:
	var config := ConfigFile.new()
	_check(config.load("res://export_presets.cfg") == OK, "export preset loads")
	var include_filter := str(config.get_value("preset.0", "include_filter", ""))
	_check(_matches("splatdata/school_playable.sogdata", include_filter),
		"runtime SOG source is included")
	_check(not _matches("splatdata/campus_stream/campus_full.nodes.bin", include_filter),
		"full-detail stream bin is not force-included")
	_check(not _matches("splatdata/campus_stream/campus.nodes.bin", include_filter),
		"LOD stream bin is not force-included")
	var venue := FileAccess.get_file_as_string("res://scenes/campus_venue.tscn")
	_check(venue.contains("res://scripts/splat_scene.gd"),
		"campus venue uses runtime SOG decoding")
	_check(venue.contains("res://splatdata/school_playable.sogdata"),
		"campus venue points to the included SOG source")
	print("[campus-runtime-pack] RESULT %d passed / %d failed" % [_passed, _failures])
	quit(0 if _failures == 0 else 1)


func _matches(path: String, filters: String) -> bool:
	for pattern in filters.split(","):
		if not pattern.strip_edges().is_empty() and path.matchn(pattern.strip_edges()):
			return true
	return false


func _check(ok: bool, label: String) -> void:
	if ok:
		_passed += 1
	else:
		_failures += 1
	print("[campus-runtime-pack] %s %s" % ["PASS" if ok else "FAIL", label])

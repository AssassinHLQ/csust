extends SceneTree
## Focused regression for outdoor empty columns, halo selection and mesh clipping.
const GRID := preload("res://addons/gdgs/collision/pipeline/voxel_grid.gd")
const PROCESSOR := preload("res://addons/gdgs/collision/pipeline/scene_processor.gd")
const TILING := preload("res://scripts/gs_collision_tiles.gd")
const VOXELIZER := preload("res://addons/gdgs/collision/pipeline/voxelizer.gd")
const PIPELINE := preload("res://addons/gdgs/collision/pipeline/collision_pipeline.gd")
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	print("[gsbake-test] %s %s" % ["PASS" if ok else "FAIL", label])
	if not ok:
		failures += 1

func _run() -> void:
	for sign_ in [-1.0, 1.0]:
		for radius in [0.0, 1.0]:
			var grid := GRID.new(Vector3.ZERO, 1.0, 16, 12, 16)
			grid.set_voxel_solid(8, 5, 8)
			var result := PROCESSOR.process(grid, {"scene_mode": "outdoor", "dilation": radius, "floor_y_sign": sign_})
			_check(result.get("ok", false), "outdoor fill succeeds (%s/%s)" % [sign_, radius])
			_check(not grid.is_voxel_solid(0, 0, 0) and not grid.is_voxel_solid(0, 11, 0), "empty columns remain empty")
			_check(grid.is_voxel_solid(8, 0 if sign_ < 0 else 11, 8), "known underside is filled")
			_check(not grid.is_voxel_solid(8, 11 if sign_ < 0 else 0, 8), "known air remains free")
	var affected := TILING.bucket_range(Vector3(0, 0, -180), 0.0, 8.0, 96.0)
	_check(affected.has_point(Vector2i(2, 3)) and affected.has_point(Vector2i(3, 3)) and affected.has_point(Vector2i(2, 4)) and affected.has_point(Vector2i(3, 4)), "four-way seam copies into all four buckets")
	var support := TILING.bucket_range(Vector3(-20, 0, -200), 25.0, 8.0, 96.0)
	_check(support.has_point(Vector2i(3, 4)), "Gaussian support reaches neighboring core")
	var faces := PackedVector3Array([Vector3(-2, 0, -2), Vector3(-2, 0, 2), Vector3(2, 0, 2), Vector3(-2, 0, -2), Vector3(2, 0, 2), Vector3(2, 0, -2)])
	var clipped := TILING.clip_faces(faces, Rect2(-1, -1, 2, 2))
	var area := 0.0
	var inside := true
	var upward := true
	for i in range(0, clipped.size(), 3):
		var normal := (clipped[i + 1] - clipped[i]).cross(clipped[i + 2] - clipped[i])
		area += normal.length() * 0.5
		upward = upward and normal.y > 0
	for p in clipped:
		inside = inside and p.x >= -1 and p.x <= 1 and p.z >= -1 and p.z <= 1 and p.y == 0
	_check(inside and not clipped.is_empty(), "clipped vertices stay in core")
	_check(is_equal_approx(area, 4.0), "clipping preserves exact core surface area")
	_check(upward, "clipping preserves winding without adding caps")
	var components := GRID.new(Vector3.ZERO, 1.0, 16, 12, 16)
	for x in range(4, 10):
		components.set_voxel_solid(x, 4, 4)
	components.set_voxel_solid(14, 7, 12)
	components.set_voxel_solid(14, 8, 12)
	var removed := VOXELIZER.remove_small_components(components, 4)
	_check(removed == 2 and not components.is_voxel_solid(14, 7, 12), "disconnected floater removed before floor fill")
	_check(components.is_voxel_solid(7, 4, 4), "connected measured surface retained")
	var data := PackedFloat32Array()
	data.resize(60)
	data[4] = 1.0
	data[7] = 1.0
	data[9] = 1.0
	data[10] = 0.9
	data.append_array(data.duplicate())
	var bounded := PIPELINE.generate_from_snapshot_settings({"point_count": 2, "xyz": PackedVector3Array([Vector3(-0.5, 1, 1), Vector3(-100, 1, -100)]), "point_data_float": data}, {"voxel_size": 1.0, "opacity_cutoff": 0.05, "compute_backend": "cpu", "grid_bounds": AABB(Vector3.ZERO, Vector3(4,4,4)), "keep_grid": true})
	_check(bounded.get("ok", false), "Gaussian outside core still contributes inside bounded grid")
	if bounded.get("ok", false):
		_check(bounded["grid"].origin == Vector3.ZERO and bounded["grid"].nx == 4, "grid bounds constrain computation without moving density")
	_check(not PIPELINE.normalize_settings({"grid_bounds": AABB()}).get("ok", false), "empty grid bounds rejected")
	print("[gsbake-test] RESULT %d failures" % failures)
	quit(0 if failures == 0 else 1)

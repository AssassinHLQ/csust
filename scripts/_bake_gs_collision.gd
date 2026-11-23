extends SceneTree
## 用 GDGS 自带的「泼溅 → 碰撞」管线，把校园点云**分块**烘成完整碰撞。
##
##   godot --headless --path . --script res://scripts/_bake_gs_collision.gd -- --no-capture --tiles-dir=res://_tools/_tmp/gs_candidate
##   局部验证再加 --tiles=2_3,3_3,2_4,3_4；全量验收后才允许 --install。
##
## ⚠️ 全量产物**逐块**写进 `_log/gs_tiles/`，`--install` 会把它们拷到
##    `scenes/campus_gs/` 并生成包装场景 `scenes/campus_gs.tscn`。
##    默认保留分块文件，避免单文件过大；输出目录必须为空，失败不安装。
##
## 数据来源：直接读场景里 Campus 节点的 splat_node（= 已经过裁剪/摆放的 GaussianResource），
## 用它自己的 global_transform 把点云变换到**世界坐标**，所以生成的网格天然和可见泼溅对齐。
##
## ⚠️ 体素管线的最小体素是 0.01（局部空间）；校园节点缩放 ≈75，所以**必须先把点云
##    变到世界空间再烘**，否则 0.01 体素 = 世界 0.75 m，细得毫无意义。
##
## 协方差采用 B*C*Bᵀ，保留节点旋转与缩放。先带 halo 烘焙，再裁到互不重叠的核心。

const PIPELINE := preload("res://addons/gdgs/collision/pipeline/collision_pipeline.gd")
const TILING := preload("res://scripts/gs_collision_tiles.gd")
const FLOATS_PER_SPLAT := 60
const TILES_DIR := "res://_log/gs_tiles"
const INSTALL_DIR := "res://scenes/campus_gs"
const BYTES_PER_SPLAT := FLOATS_PER_SPLAT * 4

var _voxel := 1.0
var _cutoff := 0.05
var _mesh_mode := "smooth"
var _scene_mode := "outdoor"
var _tile := 96.0
var _ymin := -8.0
var _ymax := 45.0
var _dilation := 1.6
var _tiles_dir := TILES_DIR
var _selected := PackedStringArray()
var _halo := 8.0
var _min_component := 16
var _trial := false
var _install := false
## 非空时额外合成一个单文件（**只用于本地预览**，不要提交：>100 MB）
var _out := ""
## 试跑地块（世界坐标）
var _trial_box := Rect2(-180.0, -280.0, 100.0, 100.0)


func _initialize() -> void:
	if DisplayServer.get_name() != "headless" or not OS.get_cmdline_user_args().has("--no-capture"):
		push_error("Baking requires --headless and -- --no-capture")
		quit(2)
		return
	AudioServer.set_bus_mute(0, true)
	_parse_args()
	_run.call_deferred()


func _parse_args() -> void:
	for a in OS.get_cmdline_user_args():
		if a == "--trial":
			_trial = true
		elif a.begins_with("--voxel="):
			_voxel = float(a.get_slice("=", 1))
		elif a.begins_with("--cutoff="):
			_cutoff = float(a.get_slice("=", 1))
		elif a.begins_with("--mesh="):
			_mesh_mode = a.get_slice("=", 1)
		elif a.begins_with("--scene="):
			_scene_mode = a.get_slice("=", 1)
		elif a.begins_with("--tile="):
			_tile = float(a.get_slice("=", 1))
		elif a.begins_with("--ymin="):
			_ymin = float(a.get_slice("=", 1))
		elif a.begins_with("--ymax="):
			_ymax = float(a.get_slice("=", 1))
		elif a.begins_with("--dilation="):
			_dilation = float(a.get_slice("=", 1))
		elif a.begins_with("--out="):
			_out = a.get_slice("=", 1)
		elif a.begins_with("--tiles-dir="):
			_tiles_dir = a.get_slice("=", 1).trim_suffix("/")
		elif a.begins_with("--tiles="):
			_selected = a.get_slice("=", 1).split(",", false)
		elif a.begins_with("--halo="):
			_halo = float(a.get_slice("=", 1))
		elif a.begins_with("--min-component="):
			_min_component = int(a.get_slice("=", 1))
		elif a == "--install":
			_install = true


func _run() -> void:
	var lvl := (load("res://scenes/next_level.tscn") as PackedScene).instantiate()
	root.add_child(lvl)
	for _i in 5:
		await process_frame
	# ⚠️ next_level 实例化时会把旧碰撞场景（100+ MB）一起读进来；
	#    烘焙只需要 Campus / CampusFloor，先放掉它省内存（实测全量第 25 块时崩过）。
	var old_col := lvl.get_node_or_null("CampusCollision")
	if old_col != null:
		old_col.free()
	var campus := lvl.get_node_or_null("Campus")
	if campus == null:
		print("[gsbake] 没有 Campus")
		quit(1)
		return
	campus.set("start_delay", 0.0)
	campus.set("low_priority", false)
	campus.set("unload_outside_room", false)
	campus.call("force_start")
	var t0 := Time.get_ticks_msec()
	while not bool(campus.call("is_ready")) and Time.get_ticks_msec() - t0 < 240000:
		await process_frame
	var node := campus.get("splat_node") as Node3D
	if node == null:
		print("[gsbake] splat_node 为空")
		quit(1)
		return
	var res: Resource = node.get("gaussian")
	var xf := node.global_transform
	var scale := xf.basis.get_scale().x
	var s2 := scale * scale
	var xyz: PackedVector3Array = res.get("xyz")
	var bytes: PackedByteArray = res.get("point_data_byte")
	var count := int(res.get("point_count"))
	print("[gsbake] 点 %d，体素 %.2f m，网格 %s，场景 %s，缩放 %.2f" % [
		count, _voxel, _mesh_mode, _scene_mode, scale])

	if _trial:
		var box := _trial_box
		var tr := Time.get_ticks_msec()
		var idx := PackedInt32Array()
		for i in count:
			var p := xf * xyz[i]
			if p.y < _ymin or p.y > _ymax:
				continue
			if p.x < box.position.x or p.x > box.position.x + box.size.x:
				continue
			if p.y < _ymin or p.y > _ymax:
				continue
			if p.z < box.position.y or p.z > box.position.y + box.size.y:
				continue
			idx.append(i)
		print("[gsbake] 试跑块 %s：%d 点（筛选用时 %.1f s）" % [
			str(box), idx.size(), (Time.get_ticks_msec() - tr) / 1000.0])
		var snap := _tile_snapshot(idx, xyz, bytes, xf)
		var baked := _bake_tile(snap, "Trial", 0, 0)
		var success := not baked.is_empty()
		if success:
			success = _save_scene([{"name": "Trial", "shape": baked["shape"]}],
				"res://_log/gs_trial_%s_%.1f_%s.scn" % [_mesh_mode, _voxel, _scene_mode])
		quit(0 if success else 1)
		return

	res = null
	lvl.free()
	_run_full(xf, xyz, bytes, count, s2)


## Bake a halo around each core; retain only core triangles, without closing caps.
## Gaussian support overlaps every affected bucket, including corner neighbors.
func _run_full(xf: Transform3D, xyz: PackedVector3Array,
        bytes: PackedByteArray, count: int, s2: float) -> void:
	if _tile != 96.0 or _voxel <= 0.0 or _halo < 2.0 * _dilation + 2.0 * _voxel or (_install and not _selected.is_empty()):
		push_error("Invalid tile/voxel/halo, or attempted partial production install")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_tiles_dir))
	# Output must be a new staging directory; never silently mix stale bakes.
	if not DirAccess.get_files_at(_tiles_dir).is_empty():
		push_error("Staging directory is not empty: " + _tiles_dir)
		quit(2)
		return
	var buckets: Array[PackedInt32Array] = []
	buckets.resize(36)
	var t_assign := Time.get_ticks_msec()
	for i in count:
		var p := xf * xyz[i]
		if p.y < _ymin or p.y > _ymax:
			continue
		var o := i * BYTES_PER_SPLAT
		# sqrt(trace(C)) bounds every rotated covariance axis conservatively.
		var trace_ := bytes.decode_float(o + 16) + bytes.decode_float(o + 28) + bytes.decode_float(o + 36)
		var support := 3.0 * sqrt(maxf(trace_ * s2, 0.0))
		var affected := TILING.bucket_range(p, support, _halo, _tile)
		for az in range(affected.position.y, affected.end.y):
			for ax in range(affected.position.x, affected.end.x):
				if _selected.is_empty() or _selected.has("%d_%d" % [ax, az]):
					buckets[az * 6 + ax].append(i)
	print("[gsbake] Assignment %.1f s; largest bucket %d" % [(Time.get_ticks_msec() - t_assign) / 1000.0, _max_size(buckets)])
	var total_tris := 0
	var t_all := Time.get_ticks_msec()
	var completed := PackedStringArray()
	for iz in 6:
		for ix in 6:
			if not _selected.is_empty() and not _selected.has("%d_%d" % [ix, iz]):
				continue
			var idx := buckets[iz * 6 + ix]
			var name_ := "Tile_%d_%d" % [ix, iz]
			if idx.size() < 500:
				print("[gsbake] %s empty (%d points)" % [name_, idx.size()])
				continue
			var snap := _tile_snapshot(idx, xyz, bytes, xf)
			var baked := _bake_tile(snap, name_, ix, iz)
			if baked.is_empty():
				quit(1)
				return
			var core := Rect2(-288.0 + ix * _tile, -564.0 + iz * _tile, _tile, _tile)
			var faces := TILING.clip_faces((baked["shape"] as ConcavePolygonShape3D).get_faces(), core)
			if faces.is_empty():
				print("[gsbake] %s no core geometry" % name_)
				continue
			var clipped := ConcavePolygonShape3D.new()
			clipped.set_faces(faces)
			clipped.backface_collision = true
			var tris := faces.size() / 3
			total_tris += tris
			if not _save_scene([{"name": name_, "shape": clipped}], "%s/%s.scn" % [_tiles_dir, name_]):
				quit(1)
				return
			completed.append(name_ + ".scn")
			print("[gsbake] Core %s: %d triangles; memory %.0f MiB" % [name_, tris, OS.get_static_memory_usage() / 1048576.0])
	if completed.is_empty():
		push_error("No tiles generated")
		quit(1)
		return
	if not _write_wrapper(_tiles_dir + ".tscn", _tiles_dir, completed):
		quit(1)
		return
	var manifest := FileAccess.open(_tiles_dir + "/manifest.json", FileAccess.WRITE)
	if manifest == null:
		push_error("Cannot write bake manifest")
		quit(1)
		return
	manifest.store_string(JSON.stringify({"tiles": completed, "triangles": total_tris, "voxel": _voxel, "cutoff": _cutoff, "halo": _halo, "dilation": _dilation, "min_component_voxels": _min_component, "scene_mode": _scene_mode, "mesh_mode": _mesh_mode, "core_size": _tile, "partial": not _selected.is_empty()}, "\t"))
	manifest.close()
	print("[gsbake] Complete: %d tiles, %d triangles, %.1f minutes: %s.tscn" % [completed.size(), total_tris, (Time.get_ticks_msec() - t_all) / 60000.0, _tiles_dir])
	if _install:
		if not _install_tiles():
			quit(1)
			return
	if not _out.is_empty():
		_merge_tiles(_out)
	quit(0)


## 把 `_log/gs_tiles/*.scn` 拷进 `scenes/campus_gs/`，并生成文本包装场景
func _install_tiles() -> bool:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(INSTALL_DIR))
	var files: Array[String] = []
	for f in DirAccess.get_files_at(_tiles_dir):
		if f.ends_with(".scn"):
			files.append(f)
	files.sort()
	for f in files:
		var data := FileAccess.get_file_as_bytes(_tiles_dir + "/" + f)
		var out := FileAccess.open(INSTALL_DIR + "/" + f, FileAccess.WRITE)
		if out == null:
			push_error("[gsbake] 写不了 %s" % (INSTALL_DIR + "/" + f))
			return false
		out.store_buffer(data)
		out.close()
	if not _write_wrapper("res://scenes/campus_gs.tscn", INSTALL_DIR, PackedStringArray(files)):
		return false
	print("[gsbake] Installed %d tiles" % files.size())
	return true

func _write_wrapper(path: String, directory: String, files: PackedStringArray) -> bool:
	files.sort()
	var lines := PackedStringArray(["[gd_scene load_steps=%d format=3]" % (files.size() + 1), ""])
	for i in files.size():
		lines.append('[ext_resource type="PackedScene" path="%s/%s" id="%d"]' % [directory, files[i], i + 1])
	lines.append('\n[node name="CampusCollisionGS" type="Node3D"]')
	for i in files.size():
		lines.append('[node name="%s" parent="." instance=ExtResource("%d")]' % [files[i].get_basename(), i + 1])
	var w := FileAccess.open(path, FileAccess.WRITE)
	if w == null:
		push_error("Cannot write scene wrapper: " + path)
		return false
	w.store_string("\n".join(lines) + "\n")
	var success := w.get_error() == OK
	w.close()
	return success


func _max_size(buckets: Array[PackedInt32Array]) -> int:
	var m := 0
	for b in buckets:
		m = maxi(m, b.size())
	return m


## 把一块的点与完整世界协方差整理成管线要的 snapshot
func _tile_snapshot(idx: PackedInt32Array, xyz: PackedVector3Array,
		bytes: PackedByteArray, xf: Transform3D) -> Dictionary:
	var out_xyz := PackedVector3Array()
	out_xyz.resize(idx.size())
	var out_bytes := PackedByteArray()
	var lo := Vector3(INF, INF, INF)
	var hi := Vector3(-INF, -INF, -INF)
	for k in idx.size():
		var i := idx[k]
		var p := xf * xyz[i]
		out_xyz[k] = p
		lo = lo.min(p)
		hi = hi.max(p)
		var o := i * BYTES_PER_SPLAT
		out_bytes.append_array(bytes.slice(o, o + BYTES_PER_SPLAT))
	var pd := out_bytes.to_float32_array()
	out_bytes = PackedByteArray()
	for k in idx.size():
		var b := k * FLOATS_PER_SPLAT
		var cov := Basis(Vector3(pd[b + 4], pd[b + 5], pd[b + 6]), Vector3(pd[b + 5], pd[b + 7], pd[b + 8]), Vector3(pd[b + 6], pd[b + 8], pd[b + 9]))
		cov = xf.basis * cov * xf.basis.transposed()
		pd[b + 4] = cov.x.x
		pd[b + 5] = cov.x.y
		pd[b + 6] = cov.x.z
		pd[b + 7] = cov.y.y
		pd[b + 8] = cov.y.z
		pd[b + 9] = cov.z.z

	return {
		"point_count": idx.size(),
		"xyz": out_xyz,
		"point_data_float": pd,
		"aabb": AABB(lo, hi - lo),
		"gpu_shader_source": "",
	}


## 把逐块落盘的 .scn 合成一个场景（每块单独读入，峰值只有一个块 + 已合并的节点）
func _merge_tiles(path: String) -> void:
	var root := Node3D.new()
	root.name = "CampusCollisionGS"
	var files: Array[String] = []
	for f in DirAccess.get_files_at(_tiles_dir):
		if f.ends_with(".scn"):
			files.append(f)
	files.sort()
	for f in files:
		var ps := load(_tiles_dir + "/" + f) as PackedScene
		if ps == null:
			continue
		var inst := ps.instantiate()
		root.add_child(inst)
		inst.owner = root
		_own_all(inst, root)
	var packed := PackedScene.new()
	var err := packed.pack(root)
	var serr := ResourceSaver.save(packed, path)
	var size_mb := 0.0
	if FileAccess.file_exists(path):
		size_mb = FileAccess.get_file_as_bytes(path).size() / 1048576.0
	print("[gsbake] 合并 %d 块 → %s：pack=%d save=%d，%.1f MB" % [
		files.size(), path, err, serr, size_mb])
	root.free()


func _own_all(n: Node, root: Node) -> void:
	for ch in n.get_children():
		ch.owner = root
		_own_all(ch, root)


func _save_scene(bodies: Array, path: String) -> bool:
	var root := Node3D.new()
	root.name = String(bodies[0]["name"]) if bodies.size() == 1 else "CampusCollisionGS"
	for b in bodies:
		var body := StaticBody3D.new()
		body.name = String(b["name"])
		var cs := CollisionShape3D.new()
		cs.name = "CollisionShape3D"
		cs.shape = b["shape"]
		body.add_child(cs)
		root.add_child(body)
		body.owner = root
		cs.owner = root
	var ps := PackedScene.new()
	var err := ps.pack(root)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var serr := ResourceSaver.save(ps, path)
	var size_mb := 0.0
	if FileAccess.file_exists(path):
		size_mb = FileAccess.get_file_as_bytes(path).size() / 1048576.0
	print("[gsbake] 保存 %s：pack=%d save=%d，%.1f MB" % [path, err, serr, size_mb])

	root.free()
	return err == OK and serr == OK


func _bake_tile(snap: Dictionary, name_: String, ix: int, iz: int) -> Dictionary:
	var t := Time.get_ticks_msec()
	var settings := {
		"voxel_size": _voxel,
		"opacity_cutoff": _cutoff,
		"mesh_mode": _mesh_mode,
		"scene_mode": _scene_mode,
		"compute_backend": "cpu",
		"dilation": _dilation,
		"carve": false,
		"capsule_height": 1.6,
		"capsule_radius": 0.2,
		"seed": Vector3.ZERO,
		# ⚠️ 我们喂的是**世界坐标**（Y 朝上）：管线按「局部空间的 down 方向」判正负，
		#    世界空间里 down_local = (0,-1,0) ⇒ 必须 -1；写 +1 会把**天空**封死（实测
		#    地面射线全部变成 20~56 m，等于头顶多了一层天花板）。
		"floor_y_sign": -1.0,
		"keep_grid": false,
		"min_component_voxels": _min_component,
	}
	if not _trial:
		settings["grid_bounds"] = AABB(Vector3(-288.0 + ix * _tile - _halo, _ymin - 4.0 * _voxel, -564.0 + iz * _tile - _halo), Vector3(_tile + 2.0 * _halo, _ymax - _ymin + 8.0 * _voxel, _tile + 2.0 * _halo))
	var result := PIPELINE.generate_from_snapshot_settings(snap, settings)
	if not bool(result.get("ok", false)):
		print("[gsbake] %s 失败：%s" % [name_, result.get("error", "")])
		return {}
	var fin := PIPELINE.finalize_result(result)
	if not bool(fin.get("ok", false)):
		print("[gsbake] %s finalize 失败：%s" % [name_, fin.get("error", "")])
		return {}
	var st: Dictionary = result["stats"]
	print("[gsbake] %s：%d 点 / 网格 %s / %d 体素 / %d 三角 / %d 顶点 / %.1f s（准备 %.1f 体素化 %.1f 清理 %.1f 建面 %.1f）" % [
		name_, int(st["valid_splats"]), str(st["output_grid_dimensions"]),
		int(st["occupied_voxels"]), int(st["triangles"]), int(st["vertices"]),
		(Time.get_ticks_msec() - t) / 1000.0,
		float(st["prepare_msec"]) / 1000.0, float(st["voxelize_msec"]) / 1000.0,
		float(st["cleanup_msec"]) / 1000.0, float(st["mesher_msec"]) / 1000.0])
	var shape := PIPELINE.create_collision_shape(fin["mesh"])
	if shape == null:
		print("[gsbake] %s 碰撞形状为空" % name_)
		return {}
	return {"mesh": fin["mesh"], "shape": shape, "triangles": int(st["triangles"])}

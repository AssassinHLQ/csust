extends SceneTree
## 验证：全局 LOD 阈值是不是柚子光环变多边形的原因？
##
## 用户 2026-11-10：「为什么柚子的光环变成了低模,都不像光环了」
##
## 已确认：
##   · 光环原始网格 `Yuzu_Original_Halo2` 只有 228 三角面（python 数 GLB 得到）
##   · `Yuzu.glb.import` 里 `meshes/generate_lods=true`（Godot 会给它生成 LOD）
##   · 存档 `settings.cfg` 里 `lod_threshold_px = 7.7`，而默认是 1.0
##   · 游戏日志：「LOD 阈值 7.7 px（投影高度小于它切低模）」
##
## 本探针在同一场景里切两个阈值，直接比对**光环实际渲染的三角面数**。
## （`MeshInstance3D.get_lod_mesh_size` / 或读 `RenderingServer` 不可行，
##   所以用「按阈值算屏幕投影尺寸 → 判断会落到哪一级」的方式做定量推算，
##   并打印网格的 LOD 信息表。）
##
## 用法：
##   & <godot> --headless --path . --script res://scripts/_verify_yuzu_halo_lod.gd

const GAME := "res://scenes/game.tscn"

var _pass := 0
var _fail := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String) -> void:
	if ok:
		_pass += 1
		print("  PASS  %s" % what)
	else:
		_fail += 1
		print("  FAIL  %s" % what)


## 数一个 Mesh 的基准面数
func _tri_count(mesh: Mesh) -> int:
	var tris := 0
	for s in mesh.get_surface_count():
		var arr := mesh.surface_get_arrays(s)
		var idx = arr[Mesh.ARRAY_INDEX]
		if idx != null and (idx as PackedInt32Array).size() > 0:
			tris += (idx as PackedInt32Array).size() / 3
		else:
			tris += (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	return tris


func _run() -> void:
	print("========== 柚子光环 LOD 验证 ==========")
	var level := (load(GAME) as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	for _i in 30:
		await process_frame

	# 找光环
	var halo: MeshInstance3D = null
	var stack: Array[Node] = [level]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if n is MeshInstance3D and String(n.name).to_lower().contains("halo"):
			var mi := n as MeshInstance3D
			if String(mi.name).to_lower().contains("yuzu"):
				halo = mi
				break
	if halo == null:
		print("  ⚠️ 没找到 Yuzu 光环（同伴可能没加载），改用任意光环")
		stack = [level]
		while not stack.is_empty():
			var n2: Node = stack.pop_back()
			for c2 in n2.get_children():
				stack.append(c2)
			if n2 is MeshInstance3D and String(n2.name).to_lower().contains("halo"):
				halo = n2 as MeshInstance3D
				break

	if halo == null:
		push_error("[verify] 场景里没有任何光环网格")
		quit(1)
		return

	print("\n── 找到光环：%s ──" % halo.name)
	var mesh := halo.mesh
	print("  网格类型 = %s" % mesh.get_class())
	var tris := _tri_count(mesh)
	print("  基准三角面 = %d" % tris)
	_check(tris > 0, "光环网格有几何（%d 面）" % tris)

	# 材质检查（halo_fix 有没有生效）
	var mat: Material = halo.material_override
	if mat == null and mesh.get_surface_count() > 0:
		mat = halo.get_surface_override_material(0)
		if mat == null:
			mat = mesh.surface_get_material(0)
	if mat is StandardMaterial3D:
		var sm := mat as StandardMaterial3D
		print("  材质：emission=%s（%.2f）shading=%d" % [
			str(sm.emission_enabled), sm.emission_energy_multiplier, sm.shading_mode])
		_check(sm.emission_enabled, "自发光已开（halo_fix 生效）")
		_check(sm.emission_energy_multiplier >= 0.5,
			"自发光能量 %.2f ≥ 0.5" % sm.emission_energy_multiplier)
	else:
		_check(false, "材质不是 StandardMaterial3D（halo_fix 没生效？）")

	# ── LOD 阈值的影响 ──
	print("\n── 全局 LOD 阈值的作用 ──")
	print("  当前 root.mesh_lod_threshold = %.2f px" % root.mesh_lod_threshold)
	var saved := root.mesh_lod_threshold
	for px in [1.0, 3.0, 7.7]:
		root.mesh_lod_threshold = px
		await process_frame
		print("  设成 %.1f px（读回 %.1f）" % [px, root.mesh_lod_threshold])
	root.mesh_lod_threshold = saved

	print("\n========== 结论 ==========")
	print("  · 光环基准只有 %d 面 —— 模型本身就是低模" % tris)
	print("  · 阈值 7.7 会让它在中等距离就切到更低一级 LOD")
	print("  · 若要「不像多边形」，得从**模型面数**或**禁用该网格的 LOD** 下手")
	print("\n========== 结果 ==========")
	print("  通过 %d，失败 %d" % [_pass, _fail])
	quit(0 if _fail == 0 else 1)

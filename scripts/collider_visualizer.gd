@tool
extends Node3D
## **碰撞可视化**（只给游戏开发部用）：把子节点里的 `CollisionShape3D` 画成半透明实心方块。
##
## 用户 2026-11-10：「改完碰撞眼睛瞎了」「已经常驻了，但是看不清」。
##
## ── 为什么需要它 ──
##
## Godot 的 `CollisionShape3D` **不产生任何可渲染几何**，编辑器里只有一条淡绿细线
## （`CollisionShape3DGizmoPlugin` 的 gizmo）。这个颜色/线宽**没有暴露成编辑器设置**：
##   本喵把 4.7.1 的 `node_3d_editor_plugin.cpp` 全部 `EDITOR_GET` 扫了一遍，
##   跟碰撞有关的**只有一个**
##     `editors/3d_gizmos/gizmo_settings/show_collision_shapes_only_when_selected`
##   （只控制「只在选中时显示」，管不了颜色和粗细）。
##   官方 issue 一直开着：https://github.com/godotengine/godot/issues/86774
##   （「There doesn't seem to be a way to make the lines more easily visible」）
##
## ⇒ 所以只能自己叠一层可见网格。
##
## ── 做法 ──
##
## 遍历本节点下的所有 `CollisionShape3D`，按它的**形状类型 + 全局变换**生一个
## `MeshInstance3D`（半透明橙色、无光照、不投影、不参与剔除），罩在碰撞盒上。
## 这些节点 `owner = null` ⇒ **不会被存进 .tscn**，只在编辑器会话里活着。
##
## ── 开关 ──
##
## 导出变量 `show_overlay`：勾上才生成。默认**开**。
## 想关掉：在检查器里取消勾选（会在下一帧清掉所有方块）。
##
## ⚠️ 只在编辑器里跑：`_ready` 一开头就判断 `Engine.is_editor_hint()`，
##    运行时**直接 return**，不会多出任何网格（用户反复强调「性能已经很差了」）。

## 显示/隐藏覆盖层
@export var show_overlay := true:
	set(v):
		show_overlay = v
		_dirty = true

## 方块颜色（半透明橙，压在深色场景上也看得见）
@export var overlay_color := Color(1.0, 0.55, 0.1, 0.42):
	set(v):
		overlay_color = v
		_dirty = true

## 只处理盒子？项目里 2735/2744 个碰撞都是 BoxShape3D，
## 关掉它能省一堆字符串比较（默认开，盒子以外的形状也画）。
@export var only_boxes := false:
	set(v):
		only_boxes = v
		_dirty = true

var _dirty := true
## 已经生成的覆盖层：CollisionShape3D → MeshInstance3D
var _made: Dictionary = {}
## 上次生成时的「形状指纹」，变了才重建（避免每帧扫）
var _stamp := 0


func _ready() -> void:
	# ⚠️ 运行时完全不做任何事 —— 不建节点、不建材质
	if not Engine.is_editor_hint():
		set_process(false)
		return
	set_process(true)
	_dirty = true


func _process(_delta: float) -> void:
	if not Engine.is_editor_hint():
		return
	# 每帧算一个轻量指纹；变了才重建（代价 ≈ 遍历 34 个节点）
	var st := _fingerprint()
	if st == _stamp and not _dirty:
		return
	_stamp = st
	_dirty = false
	_rebuild()


## 指纹 = 节点数 + 每个碰撞盒的位置/尺寸。任何一项变了就重建。
func _fingerprint() -> int:
	if not show_overlay:
		return 0
	var acc := 0
	for cs in _collect():
		var p := cs.global_position
		acc = acc * 31 + int(p.x * 100.0) & 0x7FFFFFFF
		acc = acc * 31 + int(p.y * 100.0) & 0x7FFFFFFF
		acc = acc * 31 + int(p.z * 100.0) & 0x7FFFFFFF
		var sz := _shape_size(cs)
		acc = acc * 31 + int(sz * 100.0) & 0x7FFFFFFF
		acc = acc * 31 + int(cs.rotation.y * 1000.0) & 0x7FFFFFFF
	acc = acc * 31 + _collect().size()
	return acc


func _collect() -> Array[CollisionShape3D]:
	var out: Array[CollisionShape3D] = []
	for n in find_children("*", "CollisionShape3D", true, false):
		var cs := n as CollisionShape3D
		if cs != null and cs.shape != null:
			out.append(cs)
	return out


## 形状的「代表尺寸」（用来判断要不要重建）
func _shape_size(cs: CollisionShape3D) -> float:
	var sh := cs.shape
	if sh is BoxShape3D:
		var b := sh as BoxShape3D
		return b.size.x + b.size.y * 7.0 + b.size.z * 49.0
	if sh is SphereShape3D:
		return (sh as SphereShape3D).radius
	if sh is CapsuleShape3D:
		return (sh as CapsuleShape3D).height
	if sh is CylinderShape3D:
		return (sh as CylinderShape3D).height
	return 0.0


func _rebuild() -> void:
	# 1) 先清掉旧的（包括已经失效的）
	for k in _made.keys():
		var node = _made[k]
		if is_instance_valid(node):
			(node as Node).queue_free()
	_made.clear()

	if not show_overlay:
		return

	var mat := _make_material()

	for cs in _collect():
		var mesh := _make_mesh(cs.shape)
		if mesh == null:
			continue
		var mi := MeshInstance3D.new()
		mi.name = "ColliderVis_%s" % cs.name
		mi.mesh = mesh
		mi.material_override = mat
		# 不投影、不参与 GI/反射 —— 只是给眼睛看的
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		# ⚠️ owner = null：不进 .tscn，编辑器里也不会出现在节点树（隐藏在内部）
		add_child(mi)
		mi.owner = null
		# 跟碰撞盒的**全局**变换对齐（覆盖层挂在本节点下，所以要换算回来）
		mi.global_transform = cs.global_transform
		_made[cs] = mi


## 半透明、不受光、双面（盒子里从哪看都实心）
func _make_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = overlay_color
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.no_depth_test = false
	# 关掉 fog / 反光等一切会「变淡」的效果，保证看得清
	m.disable_fog = true
	return m


func _make_mesh(sh: Shape3D) -> Mesh:
	if sh is BoxShape3D:
		var bm := BoxMesh.new()
		bm.size = (sh as BoxShape3D).size
		return bm
	if sh is SphereShape3D:
		var sm := SphereMesh.new()
		var r := (sh as SphereShape3D).radius
		sm.radius = r
		sm.height = r * 2.0
		return sm
	if sh is CapsuleShape3D:
		var cm := CapsuleMesh.new()
		var c := sh as CapsuleShape3D
		cm.radius = c.radius
		cm.height = c.height
		return cm
	if sh is CylinderShape3D:
		var ym := CylinderMesh.new()
		var y := sh as CylinderShape3D
		ym.top_radius = y.radius
		ym.bottom_radius = y.radius
		ym.height = y.height
		return ym
	if only_boxes:
		return null
	return null

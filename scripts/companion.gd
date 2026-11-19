class_name Companion
extends CharacterBody3D
const CombatPosition := preload("res://scripts/companion_combat_position.gd")
var _combat_position: RefCounted
## 同伴 NPC：平时跟随玩家；终局使用独立地面站位，射击交给 CompanionGun。
##
## 为什么要单独占一个「朋友层」（collision_layer = 2，见 weapon.gd）：
##   1. **子弹要穿透同伴。** Weapon 的射线用 PhysicsRayQueryParameters3D.create()，
##      默认 collision_mask 是全部层；同伴又跟得近，不屏蔽的话玩家会一直打在
##      自己人背上。weapon.gd 用 `Companion.LAYER` 反选屏蔽（改这里两边一起变）。
##   2. **玩家不该被同伴顶住。** 玩家 collision_mask 是默认的 1，碰不到第 2 层；
##      相机 SpringArm 的 mask 也是 1，所以同伴也不会把镜头顶出去。
##   于是同伴只跟「世界层 1」（地板/墙/护栏/靶子/Boss）碰撞，彼此之间也不挤。
##
## 朝向约定（**2026-10-14 修正，此前判反了**）：
##   这批 GLB（blue-archive model_viewer 导出）的**模型空间里本体朝 +Z**，
##   所以「节点 +Z = 脸朝的方向」，`rotation.y = atan2(dir.x, dir.z)` 就是脸朝 dir，
##   **不需要**再给 Rig 补 180°。
##
##   ⚠️ 上一轮判成「本体朝 −Z」是因为 _probe_companion.gd 量 Toe−Foot 时漏了
##      `skeleton.global_transform`：这批 GLB 的 Skeleton3D 节点自带 180°，
##      骨骼空间与模型空间正好差一个符号，于是结论整个反了，Rig 被多翻了 180°，
##      表现就是**同伴倒着走**（脸朝移动方向的反面）。
##   两条独立判据都指向同一结论（见 _probe_companion_row.gd）：
##     ① 世界坐标下「两眼中点 − 头骨」与「节点 +Z」的点积，七只全是负的（−0.35…−0.96）
##     ② 同一排人：相机在 +Z 侧看到的是后脑勺，在 −Z 侧才看到正脸
##   玩家 Arisu 没这个问题：player.gd 每帧直接写 model_root.rotation.y，
##   player.tscn 里那个历史遗留的 180° 会被覆盖掉。

## 朋友层的位掩码值。weapon.gd 拿它做射线反选屏蔽。
const LAYER := 2
## 与 player.gd 的 GRAVITY 保持一致，免得同伴的下落手感跟主角不一样
const GRAVITY := 22.0
const ACCEL := 14.0
const FRICTION := 20.0
## 转身平滑
const TURN_SMOOTH := 9.0
## 模型水平偏移的容忍度：超过这个值就按胯骨把模型拖回胶囊轴线（见 `_center_model_on_capsule()`）。
## 实测七只里六只偏 ≤ 0.017 m，只有凯伊偏 1.325 m —— 所以阈值定 0.12，别把对的也挪歪。
const MODEL_CENTER_TOLERANCE := 0.12
## 找胯骨时依次试这些名字（这批 GLB 都是 `Bip001 Pelvis`）
const HIPS_CANDIDATES := ["Bip001 Pelvis", "Hips", "Pelvis", "bone_Hips", "pelvis", "Root"]

@export_file("*.glb") var model_path := ""
@export var display_name := "同伴"
@export var idle_animation_override := ""
## 按导入后的 MeshInstance3D 节点名隐藏单独不需要的模型部件。
@export var hide_mesh_names: PackedStringArray = []
## 站位，玩家局部坐标：+X 右，**+Z 是玩家背后（也就是镜头那一侧）**。
##
## ⚠️ 站位有一条硬约束：**别落在「相机 ↔ 玩家」之间**。
##    相机在玩家背后 3.4~4.2 m、FOV 62°（垂直）→ 水平半视角约 47°。
##    实测：站位若放在正后方 2.4 m，同伴距相机只剩 1.8 m，
##    一块 1.6 m 高的人形在画面里能占掉近一半高度，整个视野被自己人挡死。
##    所以三名同伴都在**侧后方**：横向 2.0~3.0 m、纵向 −0.9~+0.9 m。
##    自检里有一条「同伴不能出现在画面中心区域」就是守这条约束的。
@export var slot := Vector3(-2.0, 0.0, 0.9)
@export var player_path := NodePath("../Player")
## 走过去的速度
@export var walk_speed := 2.2
## 差得远时改用这个速度追
@export var run_speed := 6.4
##
## ⚠️ 两个速度**播的是同一条 `Move_Ing`**，只靠 `speed_scale` 区分（0.42 / 1.23 倍）。
##    以前这里写的是「`walk_speed` 要压在走路动画阈值（2.4）以下」，那套「按速度切
##    `Cafe_Walk`」的逻辑已经删掉了 —— BA 的咖啡厅动画**不拿武器**（§1.17）。
## 离站位近于这个距离就停下（免得在目标点上来回抖）
@export var stop_distance := 0.45
## 差得比这个远就改跑
@export var run_distance := 1.6
## 差得比这个远（或者掉出平台）就直接拉回玩家身边
@export var teleport_distance := 26.0
## 掉到这个高度以下就拉回（跟 game.gd 的 FALL_LIMIT 同源）
@export var fall_limit := -60.0
## GLB 原点比脚底高一点点，与 player.tscn 里 Arisu 的 −0.035 一致
@export var model_y_offset := -0.035

var rig: Node3D
var model: Node3D
var anim: Node

var _player: Player
var _speed := 0.0
var _rescues := 0
## 原地待命（跑酷准备区触发后打开，见 `parkour_ready_zone.gd`）：
## 不追玩家、**也不会被「甩太远就拉回」**，就站在按下开关那一刻的位置和朝向。
var _standby := false
var _hold_yaw := 0.0

## ── 进场错峰（2026-10-27 用户的分阶段加载策略）──
## 7 只同伴的模型 + 动画修正合计约 1.25 s，原来全压在场景 `_ready()` 里，
## 进场要等这一坨跑完才画第一帧。现在 `_ready()` 立刻返回、第一帧先出来，
## 每只按序号错开 0.06 s 建模型 —— 玩家从门口走到大厅这段时间里就都长出来了。
const BOOT_FIRST_DELAY := 0.30
const BOOT_STEP_DELAY := 0.10
static var _boot_slot := 0
var _startup_complete := false


func is_startup_ready() -> bool:
	return _startup_complete


func _ready() -> void:
	add_to_group("startup_loading")
	collision_layer = LAYER
	collision_mask = 1
	_player = get_node_or_null(player_path) as Player
	if _player == null:
		push_warning("[Companion %s] 找不到玩家节点：%s" % [display_name, player_path])
	rig = get_node_or_null("Rig") as Node3D
	# 错峰建模型：用 SceneTreeTimer + 信号，而不是 `await` ——
	# 场景切换会把旧场景整个 free，await 恢复在已释放的实例上会报错；
	# 信号连接在接收者被释放时会自动断开，安全。
	var slot := _boot_slot
	_boot_slot = (_boot_slot + 1) % 8
	var timer := get_tree().create_timer(BOOT_FIRST_DELAY + float(slot) * BOOT_STEP_DELAY, true)
	timer.timeout.connect(_build_model)


func _build_model() -> void:
	# 同步构建返回前不会再轮询；失败也结束本次加载，避免开始菜单永久等待。
	_startup_complete = true
	if model_path.is_empty() or not ResourceLoader.exists(model_path):
		push_error("[Companion %s] 找不到模型：%s" % [display_name, model_path])
		return
	if rig == null:
		push_error("[Companion %s] 场景里没有 Rig 节点" % display_name)
		return
	model = (load(model_path) as PackedScene).instantiate() as Node3D
	model.position.y = model_y_offset
	rig.add_child(model)
	if not hide_mesh_names.is_empty():
		var pending: Array[Node] = [model]
		while not pending.is_empty():
			var current := pending.pop_back()
			if current is MeshInstance3D and String(current.name) in hide_mesh_names:
				(current as MeshInstance3D).visible = false
			for child in current.get_children():
				pending.append(child)
	# 本体朝 +Z（见文件头的朝向约定），Rig 保持不动 —— 这里**不要**再补 180°
	rig.rotation.y = 0.0
	# ── 脸皮分层（用户 2026-10-26：「角色眉毛部分多重表情叠加了」）──
	# `separate_face_layers`：脸皮与「眼睛+嘴」那层几乎共面 → 双层线（z-fighting）。
	# 这条以前**只对玩家调过**（见 `anim_driver.gd`），同伴这边一直是原样，现在补齐。
	#
	# ⚠️ 眉毛叠层（`simplify_brows`）**故意不调**：三版判据都会把「左右两条眉」
	#    误判成「上下两层」，删一半就成白眉（2026-10-26 爱丽丝实拍）。详见 `face_fix.gd`。
	var face_rep := FaceFix.separate_face_layers(model)
	if int(face_rep["meshes"]) > 0:
		print("[Companion %s] 脸皮分层：推开 %d 个网格 / %d 个面"
			% [display_name, int(face_rep["meshes"]), int(face_rep["surfaces"])])
	# 用户 2026-10-21：「凯伊的碰撞有问题，右偏了两个身位」
	# → 把偏得离谱的模型水平拖回胶囊轴线（六只正常的不动）
	_center_model_on_capsule()

	# 动画驱动：两个 NodePath 故意留空，让它自己在**模型子树**里找
	# AnimationPlayer / Skeleton3D（三只 GLB 的内部节点名各不相同，写死会互相冲突）
	anim = AnimDriver.new()
	anim.name = "AnimDriver"
	if not idle_animation_override.is_empty():
		anim.set("idle_animation", idle_animation_override)
	model.add_child(anim)
	if anim.has_method("set_locomotion"):
		anim.call("set_locomotion", _speed, is_on_floor(), velocity.y)
	print("[Companion %s] 模型就位：%s" % [display_name, model_path.get_file()])


## 把模型在**水平方向**对齐到碰撞胶囊的轴线上。
##
## 判据用**胯骨**而不是模型 AABB 中心：凯伊背着大枪和装甲，AABB 中心只偏 0.773 m，
## 她的胯骨却偏 1.325 m —— 拿 AABB 去对会把枪当成身体，人还是歪的。
## 只动水平（x/z），y 仍然交给 `model_y_offset`（脚底那条规矩）。
func _center_model_on_capsule() -> void:
	var skel := _best_skeleton(model)
	if skel == null:
		return
	var idx := _hips_index(skel)
	if idx < 0:
		return
	var world_hips := skel.global_transform * skel.get_bone_global_pose(idx).origin
	var local := rig.to_local(world_hips)
	var d := Vector2(local.x, local.z)
	if d.length() <= MODEL_CENTER_TOLERANCE:
		return
	model.position.x -= d.x
	model.position.z -= d.y
	print("[Companion %s] 模型水平偏了 %.3f m（胯骨「%s」）→ 已对回胶囊轴线" % [
		display_name, d.length(), skel.get_bone_name(idx)])


## 骨骼最多的那个 `Skeleton3D`（凯伊有两个骨架，别取到骨头少的那份）
func _best_skeleton(node: Node) -> Skeleton3D:
	var best: Skeleton3D = null
	for s in _skeletons(node):
		if best == null or s.get_bone_count() > best.get_bone_count():
			best = s
	return best


func _skeletons(node: Node) -> Array:
	var out: Array = []
	if node == null:
		return out
	if node is Skeleton3D:
		out.append(node)
	for c in node.get_children():
		out.append_array(_skeletons(c))
	return out


func _hips_index(skel: Skeleton3D) -> int:
	for want in HIPS_CANDIDATES:
		for i in skel.get_bone_count():
			if skel.get_bone_name(i).to_lower() == String(want).to_lower():
				return i
	for i in skel.get_bone_count():
		var n := skel.get_bone_name(i).to_lower()
		if n.contains("hip") or n.contains("pelvis") or n.contains("waist"):
			return i
	return -1


## 切「原地待命」。用户 2026-10-19：「一旦进入跑酷准备区，同伴就原地待命」。## 打开后：站定、原地待机、**连「掉出平台/被甩 26 m 就拉回」的保险也关掉** ——
## 否则玩家跑到 x = −300 时，同伴会被一条条拉过去，等于没待命。
func set_standby(on: bool) -> void:
	if _standby == on:
		return
	_standby = on
	if on:
		_hold_yaw = rotation.y
		velocity = Vector3.ZERO
		_speed = 0.0
		if anim and anim.has_method("set_locomotion"):
			anim.set_locomotion(0.0, true, 0.0)
	print("[Companion %s] %s" % [display_name,
		"原地待命" if on else "恢复跟随"])


func is_standby() -> bool:
	return _standby


func start_combat(target: Node3D, index: int) -> void:
	_combat_position = CombatPosition.new()
	_combat_position.start(self, target, index)


func combat_status() -> Dictionary:
	return _combat_position.status() if _combat_position != null else {"ready": false}


func _physics_process(delta: float) -> void:
	if _combat_position != null:
		_combat_position.tick(delta)
		_speed = Vector2(velocity.x, velocity.z).length()
		if anim and anim.has_method("set_locomotion"):
			anim.set_locomotion(_speed, is_on_floor(), velocity.y)
		return
	if _player == null:
		return

	if not is_on_floor():
		velocity.y -= GRAVITY * delta

	if _standby:
		# 站住：只把残余水平速度收掉，朝向保持待命那一刻
		var rest := Vector3(velocity.x, 0.0, velocity.z).move_toward(
			Vector3.ZERO, FRICTION * delta)
		velocity.x = rest.x
		velocity.z = rest.z
		move_and_slide()
		_speed = Vector2(velocity.x, velocity.z).length()
		rotation.y = lerp_angle(rotation.y, _hold_yaw,
			clampf(TURN_SMOOTH * delta, 0.0, 1.0))
		if anim and anim.has_method("set_locomotion"):
			anim.set_locomotion(_speed, is_on_floor(), velocity.y)
		return

	var want := slot_position()
	var flat := Vector3(want.x - global_position.x, 0.0, want.z - global_position.z)
	var dist := flat.length()

	# 保险：掉出平台或者被甩太远，直接拉回玩家身边
	if dist > teleport_distance or global_position.y < fall_limit:
		_rescues += 1
		global_position = want + Vector3.UP * 0.2
		velocity = Vector3.ZERO
		flat = Vector3.ZERO
		dist = 0.0
		print("[Companion %s] 第 %d 次被拉回玩家身边（距离 %.1f m）" % [
			display_name, _rescues, dist])

	var target_speed := 0.0
	if dist > stop_distance:
		target_speed = walk_speed if dist < run_distance else run_speed
	var dir := flat.normalized() if dist > 0.001 else Vector3.ZERO

	var horiz := Vector3(velocity.x, 0.0, velocity.z)
	if target_speed > 0.0:
		horiz = horiz.move_toward(dir * target_speed, ACCEL * delta)
	else:
		horiz = horiz.move_toward(Vector3.ZERO, FRICTION * delta)
	velocity.x = horiz.x
	velocity.z = horiz.z
	move_and_slide()
	_speed = Vector2(velocity.x, velocity.z).length()

	# 朝向：走着朝走的方向；站住时跟玩家看同一个方向（像一队人）
	var face := rotation.y
	if _speed > 0.25:
		face = atan2(velocity.x, velocity.z)
	elif _player:
		face = _player.model_root.rotation.y
	rotation.y = lerp_angle(rotation.y, face, clampf(TURN_SMOOTH * delta, 0.0, 1.0))

	if anim and anim.has_method("set_locomotion"):
		anim.set_locomotion(_speed, is_on_floor(), velocity.y)


## 站位世界坐标：把 slot 按玩家的**相机绕角**转一下。
## 用相机绕角而不是角色朝向，是为了让「左右两侧」永远跟着镜头 ——
## 玩家甩视角时同伴绕到新的侧后方，而不是绕进画面正中央。
func slot_position() -> Vector3:
	var base := _player.global_position
	var yaw := _player.rig.rotation.y
	var c := cos(yaw)
	var s := sin(yaw)
	# 绕 Y 转 yaw：局部 (x, 0, z) → 世界 (x·cos + z·sin, 0, −x·sin + z·cos)
	return base + Vector3(slot.x * c + slot.z * s, 0.0, -slot.x * s + slot.z * c)


## 当前速度（水平，米/秒）—— 自检用
func speed() -> float:
	return _speed


## 与站位的距离 —— 自检用
func slot_distance() -> float:
	return global_position.distance_to(slot_position())

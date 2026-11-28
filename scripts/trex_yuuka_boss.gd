extends BossAttacker
## 霸王龙优香 · 多段攻击版（第二关校园）。
##
## 动作来自 `models/boss/trex_yuuka_rigged.glb` —— 在 Blender 里就着原 FBX 的
## 73 根骨骼做的：下巴（Bone.005）/ 颈（Bone.003–001）/ 尾（Bone.006–.012）/
## 后腿（Bone.013、Bone.037）。Godot 直读原 FBX 时骨架会被拍平（骨骼静置全在原点），
## 所以这里必须用 GLB 那份。
##
## 攻击不再是单一招：五种打法轮流来，每种对应一段动作 + 自己的一套预警 / 伤害。
## ⚠️ 预警圈仍然**就是**伤害区（`radius` 同时给圈和判定），这条规矩别破。

## 每段攻击：clip 动作名、impact 结算时刻（秒）、len 动作全长、reach 圆心前瞻、
## radius 圈半径（= 伤害半径）、damage、knockback、interval 这段打完后隔多久再出手。
const ATTACKS := [
	{
		"clip": "bite", "label": "撕咬", "impact": 0.50, "len": 1.67,
		"reach": 8.0, "radius": 5.0, "damage": 24.0, "knockback": 8.0,
		"interval": 3.4, "color": Color(1.0, 0.18, 0.06, 0.42),
	},
	{
		"clip": "tail_sweep", "label": "尾扫", "impact": 0.83, "len": 2.00,
		"reach": 3.0, "radius": 11.0, "damage": 20.0, "knockback": 14.0,
		"interval": 4.0, "color": Color(1.0, 0.52, 0.05, 0.36),
	},
	{
		"clip": "stomp", "label": "跺地", "impact": 0.92, "len": 1.83,
		"reach": 1.0, "radius": 7.0, "damage": 28.0, "knockback": 7.0,
		"interval": 4.4, "color": Color(0.95, 0.12, 0.18, 0.40),
	},
	{
		"clip": "charge", "label": "冲锋", "impact": 1.08, "len": 2.33,
		"reach": 12.0, "radius": 5.5, "damage": 22.0, "knockback": 15.0,
		"interval": 5.0, "color": Color(0.92, 0.86, 0.12, 0.34),
	},
	{
		"clip": "roar", "label": "咆哮", "impact": 0.58, "len": 2.50,
		"reach": 8.0, "radius": 13.0, "damage": 8.0, "knockback": 18.0,
		"interval": 5.6, "color": Color(0.62, 0.22, 1.0, 0.32),
	},
]

var _anim: AnimationPlayer
var _attack_index := 0
var _busy := false
var _telegraph_mat: StandardMaterial3D

## ── 追击（高速水平追踪玩家）──
##
## ⚠️ 这份 GLB 里**没有走路动作** —— 只有 bite / charge / idle / roar / stomp / tail_sweep。
## 所以腿是**程序化**摆的：绕「模型左右轴」给大腿 + 小腿加正弦摆动，左右反相。
## （`charge` 那段是前冲顶撞、腿是钉住的，循环起来不像跑步，试过出图否掉了。）
##
## 根节点只沿水平面移动，保持校园出生高度；不追踪玩家的飞行高度，也不做障碍碰撞查询。
## `collision_mask = 0` 让移动不受世界实体影响；保留 collision layer 1 供玩家攻击命中。
## `_busy` 期间仍停下完成攻击动作。
@export var chase_speed := 16.0
## 每秒最多转多少度
@export var chase_turn_speed := 240.0
## 走到离玩家这么近就停下开打
@export var chase_stop_distance := 7.0
## 多远开始追（比拴绳小的话就是「进了校园才追」）
@export var chase_notice_range := 60.0
## 校园加载后持续追击，不受发现距离及出生点拴绳限制。
@export var persistent_chase := true
## 仅在关闭持续追击时启用返航半径
@export var chase_leash := 45.0
## 校园场景可要求玩家先穿过入口，再启用追击和攻击。
@export var chase_requires_campus_entry := false
## 同类霸王龙之间的最小水平距离，防止三只追向同一点时重叠。
@export var separation_distance := 18.0
## 分离方向对追击方向的叠加权重。
@export var separation_strength := 2.0
## 大腿摆动的最大角度（度）
@export var leg_swing_deg := 20.0
## 小腿反向弯的角度（度）
@export var leg_knee_deg := 18.0
## 每秒几个完整步频
@export var leg_cycle_hz := 1.15

var _home := Vector3.ZERO
var _walking := false
var _walk_phase := 0.0
var _town_footprint: CollisionShape3D
var _campus_footprint: CollisionShape3D
## [{ "bone": int, "axis": Vector3, "phase": float, "amp": float }]
var _leg_bones: Array[Dictionary] = []
var _leg_skel: Skeleton3D
var _model_y0 := 0.0

## ── 血量（霸王龙维持 6000；三倍血量只给最终 Boss 优香-恐怖）──
##
## 原来这三只走 `Boss.max_health` 的默认值 **3000**（`boss.gd:65`），
## 此前已经按用户要求抬到 **6000**；基类不再放大全部 Boss 的血量。
##
## 写在 `_init()` 而不是 `_ready()`：`_init` 在场景属性之前跑，所以
## `next_level.tscn` / `game.tscn` 里若某一只想单独微调，仍以场景为准
## （和 `trex_boss.gd` / `pig_boss.gd` 的写法保持一致）。
##
## ⚠️ 只动血量，**不动** `ATTACKS` 里的伤害。
const BASE_HEALTH := 6000.0


func _init() -> void:
	max_health = BASE_HEALTH


func _boot() -> void:
	super._boot()
	_setup_anim()
	_setup_legs()


func _ready() -> void:
	super._ready()
	set_meta("trex_pack_member", true)
	_town_footprint = get_parent().get_node_or_null("Plaza/Collision") as CollisionShape3D
	_campus_footprint = get_parent().get_node_or_null("CampusFloor/Collision") as CollisionShape3D
	# 飞行追击穿过场景碰撞；保留世界层，使玩家射线和武器仍能命中 Boss。
	collision_mask = 0
	if _dead:
		return
	# 出生点 = 拴绳的圆心（`_boot()` 会晚一点才跑，这里先记下来）
	_home = global_position
	# 摆腿要在 AnimationPlayer **之后**写骨骼，否则会被动画覆盖回去
	process_priority = 100
	if _telegraph != null and _telegraph.material_override is StandardMaterial3D:
		_telegraph_mat = _telegraph.material_override as StandardMaterial3D


## 找到 GLB 里的 AnimationPlayer，把 idle 设成循环并先播着。
##
## ⚠️ 同时**剥掉 idle 里两条腿骨的轨道**（方案 A，用户 2026-11-12 选的）。
##
## ── 为什么（`_probe_trex_idle_tracks` / `_probe_trex_leg_write_order` 实测）──
## `idle` 一共 19 条轨道，其中只有 **两条**碰腿：
##     轨道 16  `TrexRig/Skeleton3D:Bone.014`（**左**大腿）  TYPE_ROTATION_3D，1 个关键帧
##     轨道 17  `TrexRig/Skeleton3D:Bone.015`（**左**小腿）  TYPE_ROTATION_3D，1 个关键帧
## 右腿 `Bone.038/.039` **一条轨道都没有**。
##
## 于是两条腿的处境根本不一样：
##   · 右腿 —— 没人和本喵抢，老实按 `_tick_legs()` 摆；
##   · 左腿 —— `AnimationPlayer` 每帧都重放那条 `ROTATION_3D`，而它和
##     `set_bone_pose_rotation()` **不是同一个写入入口**，两者对同一根骨混用时会
##     互相盖。实测证据：把摆腿的起算基准一改（rest ← 原来是「上一帧姿态」），
##     **「疯掉的那条腿」就从右换到了左** —— 只有争所有权才解释得了这种换边。
##
## 而那条轨道本身**根本不动**：`_probe_trex_idle_tracks` 第 2 节量到
## 「只跑 idle：左大腿峰值 0.00°、相邻帧最大跳变 0.00°」，1 个关键帧的
## `ROTATION_3D` 就是个常量姿态。删掉它**零视觉损失**，换来两侧完全对称。
##
## ⚠️ 只删**腿**的轨道，别的一概不碰（下巴/颈/尾/脊柱的 idle 微动都还在）。
##    判据按骨名白名单走，不按轨道序号 —— 序号会随重新导出错位。
const _LEG_BONES := ["Bone.014", "Bone.015", "Bone.038", "Bone.039"]


func _setup_anim() -> void:
	if model == null:
		return
	_anim = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _anim == null:
		push_warning("[Trex] 模型里没有 AnimationPlayer，攻击只会放预警圈")
		return
	# 所有动作里都可能带腿轨道 —— 攻击中途同样会和摆腿抢，所以逐个扫一遍。
	# （`_tick_legs()` 只在 `current_animation == "idle"` 时才出手，但攻击播完
	#   切回 idle 的那一帧仍会读到残留姿态，一起剥干净最省事。）
	var stripped := 0
	for an in _anim.get_animation_list():
		var a := _anim.get_animation(an)
		if a == null:
			continue
		stripped += _strip_leg_tracks(a)
	var idle := _anim.get_animation("idle")
	if idle != null:
		idle.loop_mode = Animation.LOOP_LINEAR
		_anim.play("idle")
	print("[Trex %s] 动作就位：%s｜剥掉腿骨轨道 %d 条（腿交给程序化摆腿）" % [
		display_name, str(_anim.get_animation_list()), stripped])


## 删掉一条动画里所有落在 `_LEG_BONES` 上的轨道，返回删了几条。
##
## ⚠️ 必须**从后往前**删：`remove_track()` 会把后面的轨道整体前移，
##    正序删会跳轨（删掉第 16 条之后，原来的第 17 条变成第 16 条，循环变量却已 +1）。
func _strip_leg_tracks(a: Animation) -> int:
	var removed := 0
	for t in range(a.get_track_count() - 1, -1, -1):
		var path := String(a.track_get_path(t))
		var hit := false
		for nm in _LEG_BONES:
			# 轨道路径形如 `TrexRig/Skeleton3D:Bone.014`，按骨名精确比对尾巴
			if path.ends_with(":" + nm):
				hit = true
				break
		if hit:
			a.remove_track(t)
			removed += 1
	return removed


## 找出腿骨、算好「模型 X 轴在每根骨局部空间里的方向」。
##
## 摆腿要绕模型的左右轴（模型脸朝 +Z，所以就是 X 轴）。骨头自己的局部坐标系
## 和它错开，所以要换一次：`axis_local = bone_rest_basis⁻¹ * Vector3.RIGHT`。
## 左腿大腿 `.014` / 小腿 `.015`，右腿 `.038` / `.039`（`.013`/`.037` 是髋根骨）。
func _setup_legs() -> void:
	_leg_skel = _best_skeleton(model)
	if _leg_skel == null:
		return
	if model is Node3D:
		_model_y0 = (model as Node3D).position.y
	# 骨名 → (相位, 角度系数)：左腿相位 0，右腿相位 π（反相 = 一前一后）
	var spec := [
		["Bone.014", 0.0, 1.0], ["Bone.015", -0.35, -0.9],
		["Bone.038", 0.0, 1.0], ["Bone.039", -0.35, -0.9],
	]
	_leg_bones.clear()
	for e in spec:
		var nm: String = e[0]
		var bi := _leg_skel.find_bone(nm)
		if bi < 0:
			push_warning("[Trex] 找不到腿骨 %s，摆腿会缺一条" % nm)
			continue
		var rest := _leg_skel.get_bone_global_rest(bi)
		# ⚠️ 摆腿轴 = **模型左右轴的逆变换**（`bone_rest_basis⁻¹ × RIGHT`）。
		#
		#    2026-11-12 实测翻车（用户：「跑步动画只动右腿」）：
		#    原来这里算的是 `rest.basis.inverse() * Vector3.RIGHT`，看起来对，
		#    但量出来的**末端轨迹**是 X 0.440 / Y 0.064 / Z 0.185 m ——
		#    主位移在**左右**（拧/横摆），不是前后（迈步）。
		#    轴本身垂直于骨轴（点乘 0.000）不等于「绕它转就前后迈步」，
        #    因为它绕出来的是「骨轴 × 模型X」那个斜方向，和模型 X 差 60°。
		#    现在先把模型 X 换到**骨局部**，再直接拿它当旋转轴 —— 不再走「取垂直」那一步。
		var axis := (rest.basis.inverse() * Vector3.RIGHT).normalized()
		var phase: float = float(e[1]) + (PI if nm in ["Bone.038", "Bone.039"] else 0.0)
		var amp: float = float(e[2]) * (leg_swing_deg if e[2] > 0.0 else leg_knee_deg)
		_leg_bones.append({
			"bone": bi, "axis": axis, "phase": phase, "amp": amp,
			# set_bone_pose_rotation 接收相对父骨的姿态；全局 rest 只用于换算摆腿轴。
			"rest": _leg_skel.get_bone_rest(bi).basis.get_rotation_quaternion(),
		})
	print("[Trex %s] 飞行追击就位：%d 根腿骨（%.0f m/s）" % [
		display_name, _leg_bones.size(), chase_speed])


func _process(delta: float) -> void:
	var player := _find_player()
	if not _campus_chase_allowed(player):
		_walking = false
		_tick_legs(delta)
		return
	# ⚠️ 必须调 super：`BossAttacker._process()` 里是攻击冷却与起手判定，
	#    漏掉这一行整只 Boss 就再也不会攻击了（而且不报错，很难查）。
	super._process(delta)
	_tick_chase(delta)
	_tick_legs(delta)


# --- 追击走位 ---

func _tick_chase(delta: float) -> void:
	if _dead or _busy:
		_walking = false
		return
	var player := _find_player()
	if not _campus_chase_allowed(player):
		_walking = false
		return
	var to_player := player.global_position - global_position
	to_player.y = 0.0
	var dist := to_player.length()
	var home_flat := Vector3(global_position.x - _home.x, 0.0,
		global_position.z - _home.z)

	var target := Vector3.ZERO
	if not persistent_chase and home_flat.length() > chase_leash:
		# 拴绳优先：已经跑出太远，先回家（哪怕玩家就在眼前）
		target = _home - global_position
		target.y = 0.0
	elif dist > chase_stop_distance and (persistent_chase or dist <= chase_notice_range):
		target = to_player

	var separation := _pack_separation()
	if separation.length_squared() > 0.0001:
		if target.length_squared() > 0.0001:
			target += separation * separation_strength
		else:
			target = separation

	if target.length() > 0.01:
		_face_towards(target, delta)
		var next_position: Vector3 = global_position + target.normalized() * chase_speed * delta
		_walking = not chase_requires_campus_entry or _inside_campus(next_position)
		if _walking:
			global_position = next_position
	else:
		_walking = false
		if dist > 0.01:
			_face_towards(to_player, delta)


func _campus_chase_allowed(player: Node3D) -> bool:
	if player == null:
		return false
	if not chase_requires_campus_entry:
		return true
	return _inside_campus(player.global_position)


func _inside_campus(world_position: Vector3) -> bool:
	return _inside_footprint(_campus_footprint, world_position) \
		and not _inside_footprint(_town_footprint, world_position)


func _inside_footprint(footprint: CollisionShape3D, world_position: Vector3) -> bool:
	if not is_instance_valid(footprint) or not footprint.shape is BoxShape3D:
		return false
	var shape: BoxShape3D = footprint.shape
	var local_position: Vector3 = footprint.to_local(world_position)
	var half_size: Vector3 = shape.size * 0.5
	return absf(local_position.x) <= half_size.x and absf(local_position.z) <= half_size.z

func _pack_separation() -> Vector3:
	var push := Vector3.ZERO
	for node in get_tree().get_nodes_in_group("bosses"):
		var other := node as Node3D
		if other == null or other == self or not bool(other.get_meta("trex_pack_member", false)):
			continue
		if bool(other.get("_dead")):
			continue
		var away := Vector3(global_position.x - other.global_position.x, 0.0,
			global_position.z - other.global_position.z)
		var distance := away.length()
		if distance < 0.001:
			var angle := deg_to_rad(float(abs(name.hash() % 360)))
			away = Vector3(cos(angle), 0.0, sin(angle))
			distance = 0.001
		if distance < separation_distance:
			push += away.normalized() * ((separation_distance - distance) / separation_distance)
	return push


## 把朝向朝 `dir` 转，最多 `chase_turn_speed` 度/秒
func _face_towards(dir: Vector3, delta: float) -> void:
	if dir.length_squared() < 0.0001:
		return
	var flat_dir := Vector2(dir.x, dir.z)
	if flat_dir.length_squared() < 0.0001:
		flat_dir = Vector2(sin(rotation.y), cos(rotation.y))
	var want := atan2(flat_dir.x, flat_dir.y)
	var diff := wrapf(want - rotation.y, -PI, PI)
	var step := deg_to_rad(chase_turn_speed) * delta
	rotation.y += clampf(diff, -step, step)
	if model != null:
		var pitch := -atan2(dir.y, flat_dir.length())
		model.rotation.x = move_toward(model.rotation.x, pitch, step)


# --- 程序化摆腿 ---

func _tick_legs(delta: float) -> void:
	if _leg_skel == null or _leg_bones.is_empty() or _dead:
		return
	if not _walking or _anim == null or _anim.current_animation != "idle":
		# 腿部动画轨道已移除，停步或放技能时必须主动恢复，不能遗留半空中的迈步姿态。
		for e in _leg_bones:
			_leg_skel.set_bone_pose_rotation(int(e["bone"]), e["rest"] as Quaternion)
		if model is Node3D and not _dead:
			(model as Node3D).position.y = _model_y0
		return
	_walk_phase = fmod(_walk_phase + delta * TAU * leg_cycle_hz, TAU)
	for e in _leg_bones:
		var bi: int = e["bone"]
		var ang := deg_to_rad(float(e["amp"])) * sin(_walk_phase + float(e["phase"]))
		# ⚠️ 必须从**静置姿态**起算，不能在 `get_bone_pose_rotation()` 上叠。
		#
		#    2026-11-12 实测翻车（用户：「跑步动画只动右腿」）：
		#    原来写的是 `q = get_bone_pose_rotation(bi); set(…, q * Quaternion(axis, ang))`
		#    —— 每帧都在**上一帧结果**上再乘一次，等于把摆角**积分**起来。
		#    左腿 sin 一正一负、误差自己抵消（峰值 29.38°，看着正常）；
		#    右腿相位差 π，每帧往同一侧推 —— 峰值量到 **160.53°**，小腿 118.03°，
		#    表现就是「右腿在转圈、左腿像没动」（左右幅度比 5.46）。
		#    现在每帧用 `rest` 重置，左右都老实按 `amp` 摆，比值回到 1.0 附近。
		_leg_skel.set_bone_pose_rotation(bi,
			(e["rest"] as Quaternion) * Quaternion(e["axis"] as Vector3, ang))
	if model is Node3D:
		# 身体随步频颠一下（两步一个周期）
		(model as Node3D).position.y = _model_y0 + sin(_walk_phase * 2.0) * 0.12


func _attack(player: Player) -> void:
	if _busy:
		return
	_busy = true
	_attacking = true
	var cfg: Dictionary = ATTACKS[_attack_index % ATTACKS.size()]
	_attack_index += 1
	_attack_cooldown = float(cfg.interval)

	var reach: float = cfg.reach
	var radius: float = cfg.radius
	var center := global_position + facing() * reach
	_set_telegraph_color(cfg.color)
	# Keep the warning on the scanned surface. Shorten its reach at missing
	# scan regions rather than drawing a floating disk over an unscanned void.
	var space := get_world_3d().direct_space_state
	var surface: Dictionary = {}
	for fraction in [1.0, .75, .5, .25, 0.0]:
		center = global_position + facing() * reach * float(fraction)
		var query := PhysicsRayQueryParameters3D.create(
			Vector3(center.x, global_position.y + 3.0, center.z),
			Vector3(center.x, global_position.y - 6.0, center.z), 1)
		query.exclude = [get_rid()]
		surface = space.intersect_ray(query)
		if not surface.is_empty():
			break
	if surface.is_empty():
		_busy = false
		_attacking = false
		return
	_telegraph.global_position = Vector3(center.x, float(surface["position"].y) + .10, center.z)
	_telegraph.scale = Vector3(radius * 0.55, 1.0, radius * 0.55)
	_telegraph.visible = true

	if _anim != null:
		_anim.play(cfg.clip)

	var tw := create_tween()
	tw.tween_property(_telegraph, "scale", Vector3(radius, 1.0, radius), float(cfg.impact))
	await tw.finished
	if not is_instance_valid(self) or _dead:
		_telegraph.visible = false
		_attacking = false
		_busy = false
		return

	var now_player := _find_player()
	if _campus_chase_allowed(now_player):
		var flat := Vector3(now_player.global_position.x - center.x, 0.0,
			now_player.global_position.z - center.z)
		if flat.length() <= radius:
			now_player.take_damage(float(cfg.damage), global_position, float(cfg.knockback))
	_telegraph.visible = false

	# 等这一段动作播完再回 idle，别让下一招把上一招切断
	var left: float = maxf(0.0, float(cfg.len) - float(cfg.impact))
	if left > 0.0:
		await get_tree().create_timer(left).timeout
	if not is_instance_valid(self) or _dead:
		return
	if _anim != null:
		_anim.play("idle")
	_attacking = false
	_busy = false


func _set_telegraph_color(c: Color) -> void:
	if _telegraph_mat == null:
		return
	_telegraph_mat.albedo_color = c
	_telegraph_mat.emission = Color(c.r, c.g, c.b)


## 倒下时停掉动作，交给基类的扑倒动画。
func _die(by_damage: float) -> void:
	_telegraph.visible = false
	if _anim != null:
		_anim.stop()
	super._die(by_damage)
	if not respawn_on_death:
		# 死亡保留短暂的扑倒表现，随后隐藏模型，避免尸体一直占在校园里。
		var tw := create_tween()
		tw.tween_interval(0.7)
		tw.tween_callback(_hide_dead_model)


func _hide_dead_model() -> void:
	if not is_instance_valid(self) or not _dead:
		return
	if model != null:
		model.visible = false
	_telegraph.visible = false

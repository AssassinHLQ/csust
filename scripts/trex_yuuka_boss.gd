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

## ── 追击（2026-11-11 用户：「霸王龙要能跑动，追人那种」）──
##
## ⚠️ 这份 GLB 里**没有走路动作** —— 只有 bite / charge / idle / roar / stomp / tail_sweep。
## 所以腿是**程序化**摆的：绕「模型左右轴」给大腿 + 小腿加正弦摆动，左右反相。
## （`charge` 那段是前冲顶撞、腿是钉住的，循环起来不像跑步，试过出图否掉了。）
##
## 走位本身很简单 —— 这只是一只 `StaticBody3D`，直接改 `global_position` 就能动。
## 三个必须一起做的配套：
##   · **拴绳**：跑太远要回家，不然它会一路追出校园
##   · **贴地**：向下打一条射线，走坡不浮空也不陷进去
##   · **停下来才打**：`_busy` 期间不挪窝，免得一边滑一边咬
@export var chase_speed := 12.0
## 每秒最多转多少度（25 m 长的大块头，转太快像陀螺）
@export var chase_turn_speed := 80.0
## 走到离玩家这么近就停下开打
@export var chase_stop_distance := 7.0
## 多远开始追（比拴绳小的话就是「进了校园才追」）
@export var chase_notice_range := 60.0
## 校园加载后持续追击，不受发现距离及出生点拴绳限制。
@export var persistent_chase := true
## 拴绳：离出生点超过这个距离就往回走
@export var chase_leash := 45.0
## 霸王龙体型大，校园扫描地面有断面和急坎；专用探针允许它跨过这些崎岖处。
@export var chase_ground_probe_up := 8.0
@export var chase_ground_probe_down := 12.0
@export var chase_ground_max_step := 6.0
@export var chase_ground_probe_radius := 2.0
@export_range(0.1, 1.0, 0.05) var chase_ground_snap_strength := 0.85
## 大腿摆动的最大角度（度）
@export var leg_swing_deg := 20.0
## 小腿反向弯的角度（度）
@export var leg_knee_deg := 18.0
## 每秒几个完整步频
@export var leg_cycle_hz := 1.15

var _home := Vector3.ZERO
var _walking := false
var _walk_phase := 0.0
## [{ "bone": int, "axis": Vector3, "phase": float, "amp": float }]
var _leg_bones: Array[Dictionary] = []
var _leg_skel: Skeleton3D
var _model_y0 := 0.0

## ── 血量（基类统一 ×3；本类基础值仍保留此前的 6000）──
##
## 原来这三只走 `Boss.max_health` 的默认值 **3000**（`boss.gd:65`），
## 此前已经按用户要求抬到 **6000**；现在 `Boss._ready()` 再统一乘三，最终为 **18000**。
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
	print("[Trex %s] 跑动就位：%d 根腿骨（%.0f m/s，拴绳 %.0f m）" % [
		display_name, _leg_bones.size(), chase_speed, chase_leash])


func _process(delta: float) -> void:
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
	if player == null:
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

	if target.length() > 0.01:
		_face_towards(target, delta)
		# 朝**当前朝向**走，而不是直接朝目标走 —— 这样它是「先转身再迈步」，
		# 不会横着平移过去（大块头横向滑步特别假）
		var previous := global_position
		var step := facing() * chase_speed * delta
		var guard := preload("res://scripts/boss_terrain_guard.gd")
		var moved := false
		global_position = previous + step
		if _snap_to_ground() and guard.can_move(self, previous, global_position):
			moved = true
		else:
			global_position = previous
			# Seek a supported route around walls instead of pushing into them.
			for angle in [35.0, -35.0, 70.0, -70.0, 110.0, -110.0]:
				var direction := facing().rotated(Vector3.UP, deg_to_rad(float(angle)))
				global_position = previous + direction * chase_speed * delta
				if _snap_to_ground() and guard.can_move(self, previous, global_position):
					_face_towards(direction, delta)
					moved = true
					break
				global_position = previous
		# 校园扫描碰撞含有窄台阶、悬空边缘和不连续的建筑体积。
		# 持续追击时不能因为体积扫掠误判就永久卡住，贴地成功即可继续追人。
		if not moved and persistent_chase:
			global_position = previous + step
			if not _snap_to_ground():
				global_position = previous
			else:
				moved = true
		_walking = moved
	else:
		_walking = false
		# 站住的时候也慢慢转向玩家（对峙感）
		if dist > 0.01:
			_face_towards(to_player, delta * 0.7)


## 把朝向朝 `dir` 转，最多 `chase_turn_speed` 度/秒
func _face_towards(dir: Vector3, delta: float) -> void:
	if dir.length_squared() < 0.0001:
		return
	var want := atan2(dir.x, dir.z)
	var diff := wrapf(want - rotation.y, -PI, PI)
	var step := deg_to_rad(chase_turn_speed) * delta
	rotation.y += clampf(diff, -step, step)


## 向下打一组射线贴地：走坡不浮空也不陷进去。
## 霸王龙允许跨过扫描地面的急坎和碎片化断面，但仍要求命中朝上的地面，
## 不会因为撞到墙面就把墙当成地板。只影响霸王龙自己的追击。
func _snap_to_ground() -> bool:
	var space := get_world_3d().direct_space_state
	if space == null:
		return false
	var current_y := global_position.y
	var best_y := -INF
	var best_normal_y := -INF
	# 中心 + 四个脚边采样。中心落在扫描缝隙时，脚边命中仍可继续追击。
	var offsets := [
		Vector3.ZERO,
		Vector3.RIGHT * chase_ground_probe_radius,
		Vector3.LEFT * chase_ground_probe_radius,
		Vector3.FORWARD * chase_ground_probe_radius,
		Vector3.BACK * chase_ground_probe_radius,
	]
	for offset: Vector3 in offsets:
		var sample: Vector3 = global_position + offset
		var from: Vector3 = sample + Vector3.UP * chase_ground_probe_up
		var to: Vector3 = sample + Vector3.DOWN * chase_ground_probe_down
		var q := PhysicsRayQueryParameters3D.create(from, to, 1)
		q.exclude = [get_rid()]
		for group in ["bosses", "player"]:
			for actor in get_tree().get_nodes_in_group(group):
				if actor is PhysicsBody3D and actor != self:
					q.exclude.append(actor.get_rid())
		var hit := space.intersect_ray(q)
		if hit.is_empty():
			continue
		var normal := hit["normal"] as Vector3
		# 只接受有向上支撑分量的面；允许很陡的坡，但拒绝垂直墙和天花板。
		if normal.y < 0.08:
			continue
		var gy: float = (hit["position"] as Vector3).y
		if absf(gy - current_y) > chase_ground_max_step:
			continue
		if normal.y > best_normal_y or (is_equal_approx(normal.y, best_normal_y) and gy > best_y):
			best_normal_y = normal.y
			best_y = gy
	if best_y == -INF:
		return false
	# 平滑贴地：地面有起伏时不要一格一格地跳；较高的强度保证能爬上急坎。
	global_position.y = lerpf(current_y, best_y, chase_ground_snap_strength)
	return true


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
	if now_player != null:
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

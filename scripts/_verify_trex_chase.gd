extends SceneTree
## 验「霸王龙追人」：水平追踪、保持地面高度、会转身与停下攻击，腿部仍有动作。
##
## 背景（2026-11-11 用户：「霸王龙要能跑动，追人那种」）：
## GLB 里没有走路动作，腿是程序化摆的（`trex_yuuka_boss.gd::_tick_legs()`）。
##
##   godot --headless --path . --script res://scripts/_verify_trex_chase.gd -- --splat=off

const BOSS := "TrexBossA"
## 水平追击速度 16 m/s。
const RUN_FRAMES := 90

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


func _run() -> void:
	root.size = Vector2i(1600, 900)
	# dummy 渲染后端先完成字体纹理初始化，再加载带贴图的骨架。
	var font = preload("res://scripts/ui_skin.gd").ui_font()
	font.get_string_size("COST 0123456789", HORIZONTAL_ALIGNMENT_LEFT, -1, 16)
	await process_frame
	await process_frame
	var GameSettingsScript := load("res://scripts/game_settings.gd")
	# 关掉 Boss 攻击：这段测的是走位，不是伤害（而且 `_busy` 期间会停止移动，会干扰）
	GameSettingsScript.call("set_value", "boss_attack", false)

	# 走位回归使用连续平地。真实校园扫描的断面会让 _snap_to_ground 正确拒绝前进，
	# 不能把「没有地面所以停下」误判成追击或腿动画失败。
	var level := Node3D.new()
	var floor_body := StaticBody3D.new()
	var floor_shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(400, 1, 400)
	floor_shape.shape = box
	floor_shape.position.y = -0.5
	floor_body.add_child(floor_shape)
	level.add_child(floor_body)
	var fixture_boss := (load("res://scenes/trex_yuuka_boss.tscn") as PackedScene).instantiate()
	fixture_boss.name = BOSS
	fixture_boss.boot_distance = 0.0
	fixture_boss.boot_max_wait = 0.0
	level.add_child(fixture_boss)
	root.add_child(level)
	await process_frame
	await process_frame
	var fixture_player := (load("res://scenes/player.tscn") as PackedScene).instantiate()
	fixture_player.position = Vector3(0, 0.05, 30)
	level.add_child(fixture_player)
	# 测量目标点固定，避免角色重力、Boss 实体挤压和存档重生改变参照点。
	fixture_player.set_physics_process(false)
	for i in 4:
		await process_frame
	var boss := level.get_node_or_null(BOSS)
	if boss == null:
		print("!! 找不到 %s" % BOSS)
		quit(1)
		return
	if not bool(boss.get("_booted")):
		boss.call("_boot")
	for i in 40:
		await process_frame

	var player := level.get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		print("!! 场景里没有玩家")
		quit(1)
		return
	# 以下帧数按 60 fps 计时；用户保存的 144/240 fps 设置不能缩短测量区间。
	Engine.max_fps = 60

	print("")
	print("========== 1. 会朝玩家跑过来 ==========")
	# 把玩家放到 Boss 前方 30 m（在通知范围 60 m 内、拴绳 45 m 内）
	var home: Vector3 = boss.get("_home")
	boss.global_position = home
	player.global_position = home + Vector3(0, 0, 30)
	for i in 10:
		await process_frame
	var d0 := _flat_dist(boss, player)
	var pp0 := player.global_position
	var p0: Vector3 = boss.global_position
	# ⚠️ 2026-11-12 修：这里原来只 `set` 一次玩家位置就不管了，实测翻车 ——
	#    玩家是 `CharacterBody3D`，被放到半空之后会**掉下来 + 滑走**，
	#    90 帧里自己跑出去几十米。于是「距离」变成
	#    `26.1 m → 121.3 m（拉近 −95.2 m）` 这种荒谬读数（本体明明前进了 19.2 m），
	#    看起来像「霸王龙不追」，其实是**量具跟着被测对象一起跑了**。
	#    探针要量的是「霸王龙会不会靠近**那个点**」，所以每帧把玩家钉在原地。
	for i in RUN_FRAMES:
		player.global_position = pp0
		player.velocity = Vector3.ZERO
		await process_frame
	var d1 := _flat_dist(boss, player)
	var moved := _flat_len(p0, boss.global_position)
	var player_drift := _flat_len(pp0, player.global_position)
	print("        距离 %.1f m → %.1f m（拉近 %.1f m）｜ 本体移动 %.1f m ｜ 玩家漂移 %.2f m" % [
		d0, d1, d0 - d1, moved, player_drift])
	_check(d1 < d0 - 8.0, "玩家不动时它会主动贴近（拉近 %.1f m > 8 m）" % (d0 - d1))
	_check(moved > 8.0, "本体真的在移动（%.1f m > 8 m）" % moved)
	# 顺带钉死「玩家确实没跑」—— 否则上面两条又会被同一个假象骗到
	_check(player_drift < 1.0, "玩家被钉在原地（漂移 %.2f m < 1 m）" % player_drift)

	print("")
	print("========== 2. 会转身朝向玩家 ==========")
	var to_player: Vector3 = player.global_position - boss.global_position
	to_player.y = 0.0
	var f: Vector3 = boss.call("facing")
	var dot := f.normalized().dot(to_player.normalized())
	print("        朝向点积 %.3f（1 = 正对）" % dot)
	_check(dot > 0.85, "正面朝着玩家（点积 %.2f > 0.85）" % dot)

	print("")
	print("========== 3. 不会贴到玩家身上（停在攻击距离外）==========")
	# 把玩家挪到 Boss 面前 2 m —— 比 chase_stop_distance(7 m) 还近，它应该**不前进**
	for i in 20:
		await process_frame
	var near_before := _flat_dist(boss, player)
	player.global_position = boss.global_position + f.normalized() * 2.0
	player.global_position.y = boss.global_position.y
	for i in 40:
		await process_frame
	var near_after := _flat_dist(boss, player)
	var stop_dist: float = boss.get("chase_stop_distance")
	print("        玩家贴到 2 m，%.2f s 后距离 %.2f m（停下阈值 %.1f m）" % [
		40.0 / 60.0, near_after, stop_dist])
	_check(near_after < stop_dist + 6.0,
		"没有一直顶着玩家往前碾（最终 %.2f m < %.1f m）" % [near_after, stop_dist + 6.0])
	_check(near_after > 0.5, "也没有和玩家重合在一起（%.2f m）" % near_after)

	print("")
	print("========== 4. 腿真的在摆（不是滑步）==========")
	# 让玩家回到 30 m 外，重新跑起来，抓同一根大腿骨在两个时刻的旋转
	player.global_position = boss.global_position + f.normalized() * 30.0
	for i in 10:
		await process_frame
	var skel: Skeleton3D = boss.call("_best_skeleton", boss.get("model"))
	var thigh := skel.find_bone("Bone.014") if skel != null else -1
	if thigh < 0:
		_check(false, "找得到大腿骨 Bone.014")
	else:
		var qs: Array[Quaternion] = []
		for i in 24:
			await process_frame
			qs.append(skel.get_bone_pose_rotation(thigh))
		var max_delta := 0.0
		for k in range(1, qs.size()):
			max_delta = maxf(max_delta, qs[k].angle_to(qs[k - 1]))
		print("        大腿骨相邻帧最大转动 %.2f°（0 = 完全没动）" % rad_to_deg(max_delta))
		_check(rad_to_deg(max_delta) > 0.15,
			"跑动时大腿骨在摆动（%.2f° > 0.15°）" % rad_to_deg(max_delta))

	print("")
	print("========== 5. 水平追踪高处玩家，不跟着升空 ==========")
	var flight_home: Vector3 = boss.global_position
	var flight_player_pos := flight_home + Vector3(30.0, 24.0, 0.0)
	var wall := StaticBody3D.new()
	var wall_shape := CollisionShape3D.new()
	var wall_box := BoxShape3D.new()
	wall_box.size = Vector3(12.0, 2.0, 12.0)
	wall_shape.shape = wall_box
	wall.add_child(wall_shape)
	wall.position = flight_home + Vector3.UP * 8.0
	level.add_child(wall)
	player.global_position = flight_player_pos
	player.velocity = Vector3.ZERO
	var flight_start: Vector3 = boss.global_position
	var horizontal_start := _flat_dist(boss, player)
	for i in 30:
		await process_frame
	var flight_rise: float = boss.global_position.y - flight_start.y
	var horizontal_end := _flat_dist(boss, player)
	print("        垂直位移 %.2f m｜水平距离 %.1f → %.1f m｜碰撞 mask %d｜layer %d" % [
		flight_rise, horizontal_start, horizontal_end, boss.collision_mask, boss.collision_layer])
	_check(absf(flight_rise) < 0.5,
		"玩家在高处时霸王龙仍保持地面高度（垂直位移 %.2f m）" % flight_rise)
	_check(horizontal_end < horizontal_start - 5.0,
		"玩家在高处时霸王龙仍沿水平面追近（%.1f → %.1f m）" % [horizontal_start, horizontal_end])
	_check(boss.collision_mask == 0 and boss.collision_layer == 1,
		"穿障碍移动且仍可被玩家攻击命中")
	wall.queue_free()

	print("")
	print("========== 6. 追击不会离开地面高度 ==========")
	var y0: float = boss.global_position.y
	var y_min := y0
	var y_max := y0
	for i in 60:
		await process_frame
		y_min = minf(y_min, boss.global_position.y)
		y_max = maxf(y_max, boss.global_position.y)
	print("        y 范围 %.2f ~ %.2f（玩家 y = %.2f）" % [y_min, y_max, player.global_position.y])
	_check(y_max - y_min < 0.5,
		"连续追击时高度保持稳定（范围 %.2f m）" % (y_max - y_min))

	print("")
	print("========== 7. 校园持续追击：不受旧发现距离和拴绳限制 ==========")
	var far_pos: Vector3 = home + Vector3(0, 0, 200)
	player.global_position = far_pos
	var far_distance := _flat_dist(boss, player)
	for i in 30:
		await process_frame
	var stay := _flat_len(boss.global_position, home)
	print("        玩家被丢到 200 m 外，%d 帧后本体离出生点 %.1f m（拴绳 %.1f m）" % [
		30, stay, float(boss.get("chase_leash"))])
	_check(bool(boss.get("persistent_chase")) and _flat_dist(boss, player) < far_distance - 2.0,
		"玩家超过 60 m 仍被追击，不返回出生点")
	# The optional legacy leash remains available for non-campus encounters.
	boss.set("persistent_chase", false)
	boss.global_position = home + Vector3(0, 0, 70)
	boss.rotation.y = PI
	for i in 90:
		await process_frame
	_check(_flat_len(boss.global_position, home) < 60.0, "显式关闭持续追击后仍可使用旧拴绳")

	print("")
	print("========== 结果 ==========")
	if _fail == 0:
		print("全部 %d 项通过" % _pass)
	else:
		print("%d 项通过，%d 项失败" % [_pass, _fail])
	GameSettingsScript.call("set_value", "boss_attack", true)
	level.queue_free()
	await process_frame
	await process_frame
	quit(0 if _fail == 0 else 1)


func _flat_dist(a: Node3D, b: Node3D) -> float:
	return _flat_len(a.global_position, b.global_position)


func _flat_len(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

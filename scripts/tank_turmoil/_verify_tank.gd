extends SceneTree

class AimProbe:
	extends "res://scripts/tank_turmoil/tank_main.gd"
	var all_unsafe := false
	func _ai_shot_safe(_owner: int, shot_angle: float, _weapon: String) -> bool:
		return not all_unsafe and shot_angle > 0.005
	func play_sound(_stream: AudioStream, _pitch := 1.0, _gain_multiplier := 1.0) -> void:
		pass

class CornerProbe:
	extends "res://scripts/tank_turmoil/tank_main.gd"
	var force_blocked_line: bool = true
	func clear_line(a: Vector2, b: Vector2) -> bool:
		return false if force_blocked_line else super.clear_line(a, b)
	func play_sound(_stream: AudioStream, _pitch := 1.0, _gain_multiplier := 1.0) -> void:
		pass
## 坦克动荡 · 无窗口自检（2026-11-14）
##
## 用法：
##   godot --headless --path <工程根> --script res://scripts/tank_turmoil/_verify_tank.gd
##
## 只验「搬进主工程以后有没有坏」，不验玩法平衡：
##   ① 脚本能编译、节点能实例化（搬过来的资源路径都还在）
##   ② 五人编队：玩家 = 爱丽丝，四台 AI = 才羽绿 / 柚子 / 才羽桃井 / 凯伊
##   ③ AI 档位 = 优香档（0.075 s / 12 方向 / 30 步 / 拆 2 组）
##   ④ 大地图：默认 19 × 9，CELL 合理，墙网格生成得出来
##   ⑤ 没有音乐播放器、没有 `p1_*` 输入动作依赖
##   ⑥ 输入：喂 WASD 事件 → 主角真的动 / 真的转向
##   ⑦ 宿主接线：`scripts/esports_arcade.gd`（电竞房街机柜）挂得住，
##      且小屋电脑那侧的入口**确实撤掉了**（用户 2026-11-14「搬到电竞房」）

const SCENE := "res://scripts/tank_turmoil/tank_main_scene.tscn"
const ROUND_FRAMES := 240

var _fails := 0
var _checks := 0
var _tank: Node2D
var _frames := 0
var _stage := 0
var _start_pos := Vector2.ZERO
var _start_angle := 0.0
var _finishing := false


func _init() -> void:
	print("========== 坦克动荡 · 搬入主工程自检 ==========")
	var packed := load(SCENE) as PackedScene
	_check(packed != null, "场景能加载：%s" % SCENE)
	if packed == null:
		_finish()
		return
	_tank = packed.instantiate() as Node2D
	_check(_tank != null, "场景能实例化")
	if _tank == null:
		_finish()
		return
	_check(is_equal_approx(float(_tank.get("master_volume")), 1.0) and is_equal_approx(float(_tank.get("sfx_volume")), 1.0), "新游戏默认总音量和音效均为 100%")
	# ⚠️ 必须有 1000×800 的 SubViewport 包着：逻辑尺寸写死在 `W` / `H`。
	#    直接挂到 `root`（--headless 下是 1152×648）会走 `_open_own_viewport()` 的警告分支。
	var sub := SubViewport.new()
	sub.size = Vector2i(1000, 800)
	sub.gui_disable_input = true
	get_root().add_child(sub)
	sub.add_child(_tank)
	_tank.set_process(false)
	_run.call_deferred()


func _verify_momoi_laser_modes() -> void:
	var arena := CornerProbe.new()
	arena.force_blocked_line = false
	_tank.get_parent().add_child(arena)
	arena.set_process(false)
	arena.start_game(1)
	var order: Array[int] = []
	for activation: int in 4:
		arena.momoi_cheat_next_round = true
		arena.new_round()
		order.append(arena.momoi_cheat_mode)
		arena.new_round()
	_check(order == [1, 2, 3, 1], "开挂局按激光、无限反射、穿墙激光循环，普通局不推进循环")

	arena.momoi_cheat_active = true
	arena.momoi_cheat_mode = CornerProbe.MomoiCheat.REFLECTION
	arena.walls = [
		Rect2(200, 200, 600, 6), Rect2(200, 340, 600, 6),
		Rect2(200, 200, 6, 140), Rect2(800, 200, 6, 146),
		Rect2(320, 220, 6, 60),
	]
	arena.tanks[3].pos = Vector2(240, 240)
	arena.tanks[3].weapon = "laser"
	arena.tanks[3].ammo = -1
	arena.tanks[0].pos = Vector2(420, 260)
	arena.tanks[1].pos = Vector2(375, 305)
	arena.tanks[2].pos = Vector2(280, 280)
	arena.tanks[4].pos = Vector2(460, 220)
	var ricochet: Dictionary = arena._trace_momoi_beam(3, PI / 4.0, CornerProbe.MomoiCheat.REFLECTION)
	_check(int(ricochet.bounces) == 20 and ricochet.points.size() == 22,
		"无限反射激光执行 20 次反射，并终止于下一次墙面接触")
	_check(ricochet.hits.size() == 4 and 3 not in ricochet.hits,
		"反射光束精确命中四个对手，且每个对手只记一次")
	var angle_before: float = arena.tanks[3].angle
	arena.update_ai(3, 0.0)
	_check(arena.laser_beams.size() == 1 and arena.round_over and arena.tanks[3].alive
		and is_equal_approx(float(arena.tanks[3].angle), angle_before),
		"反射模式自动瞄准并击败四个对手，瞄准时保持车身方向")

	arena.new_round()
	arena.momoi_cheat_active = true
	arena.momoi_cheat_mode = CornerProbe.MomoiCheat.WALL_PIERCE
	arena.walls.assign([Rect2(320, 220, 6, 60)])
	arena.tanks[3].pos = Vector2(240, 240)
	arena.tanks[3].weapon = "laser"
	arena.tanks[3].ammo = -1
	for index: int in [0, 1, 2, 4]:
		arena.tanks[index].pos = Vector2(420.0 + 65.0 * index, 240)
	arena.update_ai(3, 0.0)
	var piercing: Dictionary = arena.laser_beams.back() if not arena.laser_beams.is_empty() else {}
	_check(not piercing.is_empty() and int(piercing.bounces) == 0 and piercing.points.size() == 2
		and piercing.hits.size() == 4 and arena.round_over and int(arena.tanks[3].ammo) == -1,
		"穿墙模式自动瞄准，一条直线穿墙命中四个对手，且不反射")
	arena.free()


func _run() -> void:
	await _wait_frames(2)
	_check(_tank.get("intro_playing") == false, "开场视频已跳过（不搬 ogv）")

	# ── ① 资源路径 ──
	var portraits := ["PORTRAIT_MIDORI", "PORTRAIT_YUZU", "PORTRAIT_MOMOI", "PORTRAIT_ALICE",
		"PORTRAIT_KEI", "PORTRAIT_YUUKA"]
	for pname in portraits:
		var tex: Texture2D = _tank.get(pname)
		_check(tex != null, "立绘 %s 已加载（%d×%d）" % [pname, tex.get_width() if tex else 0,
			tex.get_height() if tex else 0])
	var defeat: AudioStream = _tank.get("SOUND_MOMOI_DEFEAT")
	_check(defeat != null, "桃井败北音效已加载")
	var ex_skill: AudioStream = _tank.get("SOUND_MOMOI_EX_SKILL")
	_check(ex_skill != null and ex_skill.get_length() > 0.0, "桃井强化语音已加载")
	var victory: AudioStream = _tank.get("SOUND_ALICE_VICTORY")
	_check(victory != null and absf(victory.get_length() - 1.16) < 0.01, "爱丽丝获胜语音已加载，时长约 1.16 秒")

	# ── ② 没有音乐播放器、没有歌单 ──
	_check(_tank.get("music_player") == null, "没有自己的 AudioStreamPlayer（音乐交给电竞房）")
	var paths: Array = _tank.get("IMPORTED_MUSIC_PATHS")
	_check(paths.is_empty(), "曲库路径表为空（没把 37.9 MB 音乐搬进来）")

	# ── ③ 大地图 ──
	var cols: int = _tank.get("COLS")
	var rows: int = _tank.get("ROWS")
	_check(cols >= 15 and rows >= 9, "默认大地图：%d × %d" % [cols, rows])

	# ── ④ 开一局，验编队 + AI 档位 ──
	_tank.call("start_game", 1)
	var tanks: Array = _tank.get("tanks")
	_check(tanks.size() == 5, "五人同时在场：实际 %d 台" % tanks.size())
	if tanks.size() == 5:
		_check(str(tanks[0]["name"]) == "爱丽丝", "主角是爱丽丝（实际 %s）" % tanks[0]["name"])
		var enemies := []
		for i in range(1, 5):
			enemies.append(str(tanks[i]["name"]))
		enemies.sort()
		var expect := ["才羽桃井", "才羽绿", "凯伊", "柚子"]
		expect.sort()
		_check(enemies == expect, "四台 AI = %s（实际 %s）" % [str(expect), str(enemies)])
		_check(bool(tanks[1].get("boss", true)) == false, "队友没有 BOSS 耐久（一炮就死）")

	var cell: float = _tank.get("CELL")
	_check(cell > 30.0 and cell < 75.0, "格子尺寸合理：%.1f px" % cell)
	var walls: Array = _tank.get("walls")
	_check(walls.size() > 20, "迷宫墙生成：%d 面" % walls.size())

	# ── ⑤ AI 档位 = 优香档 ──
	var interval: float = _tank.get("ai_danger_interval")
	var dirs: int = _tank.get("ai_evade_directions")
	var steps: int = _tank.get("ai_evade_steps")
	var squads: int = _tank.get("ai_squads")
	_check(is_equal_approx(interval, 0.12), "危险预测间隔 0.12 s（实际 %.3f）" % interval)
	_check(dirs == 8, "躲避方向数 8（实际 %d）" % dirs)
	_check(steps == 20, "远期步数 20（实际 %d）" % steps)
	_check(squads == 2, "四台拆成 2 组错峰（实际 %d）" % squads)
	_check(is_equal_approx(float(_tank.get("ai_fire_tolerance")), 0.022),
		"开火容差 = 优香的 0.022 弧度")
	var squads_seen := {}
	for i in range(1, tanks.size()):
		squads_seen[int(tanks[i].get("squad", -1))] = true
	_check(squads_seen.size() == 2, "四台确实分布在两组（%s）" % str(squads_seen.keys()))
	_check(is_equal_approx(float(_tank.call("ai_skill", 1)), 1.0)
		and is_equal_approx(float(_tank.call("ai_skill", 2)), 1.0)
		and is_equal_approx(float(_tank.call("ai_skill", 3)), 0.62)
		and is_equal_approx(float(_tank.call("ai_skill", 4)), 0.70),
		"角色基础技能系数恢复：小桃 0.62、凯伊 0.70，其余 1.0")
	_tank.call("tank_was_hit", 0)
	_check(not bool(_tank.get("round_over")), "爱丽丝出局后继续观战")
	_check(int(_tank.call("homing_target", 1, tanks[2]["pos"])) == 2, "AI 能追踪其他存活角色")
	tanks[1].pos = Vector2(400, 400)
	tanks[1].target_index = 2
	tanks[2].pos = Vector2(500, 400)
	tanks[3].pos = Vector2(450, 400)
	tanks[4].pos = Vector2(900, 700)
	_check(int(_tank.call("_stable_ai_target", 1, tanks[1].pos)) == 2, "距离相近时 AI 保持目标，避免追击来回切换")
	tanks[3].pos = Vector2(410, 400)
	_check(int(_tank.call("_stable_ai_target", 1, tanks[1].pos)) == 3, "新目标明显更近时 AI 会及时切换")
	for i in [1, 2, 3]: _tank.call("tank_was_hit", i)
	var momoi_volume := INF
	for child in _tank.get_children():
		if child is AudioStreamPlayer and child.stream == defeat: momoi_volume = child.volume_db
	_check(is_equal_approx(momoi_volume, linear_to_db(maxf(0.0001, float(_tank.get("master_volume")) * float(_tank.get("sfx_volume")))) - 3.0), "桃井败北语音遵循音效音量，不再额外放大")
	_check(bool(_tank.get("round_over")) and str(_tank.get("round_message")).contains("凯伊"), "最后存活的凯伊获胜")
	_check(int(_tank.get("scores")[4]) == 1, "胜场记在获胜角色名下")
	var before_win_voice := 0
	for child in _tank.get_children():
		if child is AudioStreamPlayer and child.stream == victory: before_win_voice += 1
	_check(before_win_voice == 0, "其他角色获胜不会播放爱丽丝语音")
	_tank.call("new_round")
	var status_tanks: Array = _tank.get("tanks")
	status_tanks[0].alive = false
	status_tanks[2].alive = false
	var spectator_text: String = _tank.call("spectator_status")
	var eliminated: PackedStringArray = _tank.call("eliminated_names")
	var lists_all_eliminated := eliminated.size() == 2 and spectator_text.ends_with("已出局 · 正在观战")
	for eliminated_name in eliminated: lists_all_eliminated = lists_all_eliminated and spectator_text.contains(eliminated_name)
	_check(lists_all_eliminated, "观战状态列出所有已淘汰角色")
	_tank.call("new_round")
	for i in [1, 2, 3, 4]: _tank.call("tank_was_hit", i)
	var win_voice_count := 0
	for child in _tank.get_children():
		if child is AudioStreamPlayer and child.stream == victory: win_voice_count += 1
	_check(win_voice_count == 1, "爱丽丝获胜时播放一次专属语音")
	_tank.call("new_round")
	var battle: Array = _tank.get("tanks")
	battle[0].alive = false
	battle[1].pos = Vector2(400, 400)
	battle[1].angle = PI / 2.0
	battle[1].cooldown = 0.0
	battle[2].pos = Vector2(500, 400)
	battle[3].pos = Vector2(900, 600)
	battle[4].pos = Vector2(1000, 200)
	_tank.get("walls").clear()
	_tank.call("build_prediction_mask")
	_tank.set("ai_danger_budget", 0)
	_tank.call("update_ai", 1, 1.0 / 60.0)
	_check(int(battle[1].get("target_index", -1)) == 2, "观战期间 AI 转向其他 AI")
	_check(int(battle[1].burst_remaining) == 5, "小绿面对侧方敌人立即使用五连发")
	_tank.call("update_weapon_bursts", 1.0 / 60.0)
	_check(not (_tank.get("bullets") as Array).is_empty(), "爱丽丝出局后 AI 仍然开火")
	_tank.call("new_round")
	battle = _tank.get("tanks")
	_check(bool(_tank.call("_kei_protects_alice", 4, 0)), "凯伊保护爱丽丝")
	_check(not bool(_tank.call("_kei_protects_alice", 0, 4)), "爱丽丝仍可攻击凯伊")
	_check(int(_tank.call("homing_target", 4, battle[0].pos)) != 0, "凯伊不会以爱丽丝为目标")
	_check(is_equal_approx(float(_tank.call("ai_skill", 3)), 0.62)
		and is_equal_approx(float(_tank.call("ai_skill", 4)), 0.70), "桃井与凯伊保留角色技能系数")
	_check(is_equal_approx(float(_tank.call("ai_movement_scale", 1)), 1.0)
		and is_equal_approx(float(_tank.call("ai_movement_scale", 2)), 1.0)
		and is_equal_approx(float(_tank.call("ai_movement_scale", 3)), 1.0)
		and is_equal_approx(float(_tank.call("ai_movement_scale", 4)), 1.0),
		"普通局四台 AI 线速度倍率均为 1 倍")
	var speed_test_tanks: Array = _tank.get("tanks")
	(_tank.get("walls") as Array).clear()
	var speed_test_positions: Array[Vector2] = []
	for i in speed_test_tanks.size():
		speed_test_tanks[i].pos = Vector2(180.0 + float(i) * 120.0, 400.0)
		speed_test_positions.append(speed_test_tanks[i].pos)
		_tank.call("move_tank_direct", i, Vector2.RIGHT, 0.1)
	var equal_movement_speed := true
	for i in speed_test_tanks.size():
		equal_movement_speed = equal_movement_speed and is_equal_approx(
			Vector2(speed_test_tanks[i].pos).distance_to(speed_test_positions[i]), 12.0)
	_check(equal_movement_speed, "五名角色的实测移动速度均为 120 px/s")
	_check(is_equal_approx(float(_tank.call("ai_laser_skill", 2)), 0.72) and is_equal_approx(float(_tank.call("ai_laser_skill", 4)), 1.0), "凯伊激光瞄准精度提升到 100%（仍保留慢转向）")
	battle[4].kei_rage = true
	_check(is_equal_approx(float(_tank.call("ai_skill", 4)), 0.90)
		and is_equal_approx(float(_tank.call("ai_laser_skill", 4)), 1.1), "凯伊无限火力战斗系数为 1.1，基础移动与反应保持不变")
	battle[4].kei_rage = false
	battle[1].pos = Vector2(400, 400)
	battle[1].angle = PI / 2.0
	battle[1].weapon = "laser"
	battle[1].ammo = 1
	battle[1].cooldown = 0.0
	battle[0].pos = Vector2(500, 400)
	for i in [2, 3, 4]: battle[i].pos = Vector2(900, 600)
	_tank.get("walls").clear()
	_tank.call("build_prediction_mask")
	_tank.set("ai_danger_budget", 0)
	_tank.call("update_ai", 1, 1.0 / 60.0)
	_check(not bool(battle[0].alive), "小绿持激光快速瞄准并命中")
	_tank.call("new_round")
	battle = _tank.get("tanks")
	_tank.get("walls").clear()
	_tank.get("walls").append(Rect2(float(_tank.get("OX")), float(_tank.get("OY")), float(_tank.get("COLS")) * float(_tank.get("CELL")), 6.0))
	_tank.get("walls").append(Rect2(float(_tank.get("OX")), float(_tank.get("OY")) + float(_tank.get("ROWS")) * float(_tank.get("CELL")) - 6.0, float(_tank.get("COLS")) * float(_tank.get("CELL")), 6.0))
	_tank.get("walls").append(Rect2(float(_tank.get("OX")), float(_tank.get("OY")), 6.0, float(_tank.get("ROWS")) * float(_tank.get("CELL"))))
	_tank.get("walls").append(Rect2(float(_tank.get("OX")) + float(_tank.get("COLS")) * float(_tank.get("CELL")) - 6.0, float(_tank.get("OY")), 6.0, float(_tank.get("ROWS")) * float(_tank.get("CELL"))))
	var shooter_pos := Vector2(350, 350)
	var target_pos := Vector2(650, 350)
	_tank.get("walls").append(Rect2(480, 220, 6, 220))
	_tank.call("build_prediction_mask")
	for i in [2, 3, 4]: battle[i].alive = false
	battle[1].pos = shooter_pos
	battle[1].weapon = "laser"
	battle[1].ammo = 1
	battle[1].cooldown = 0.0
	battle[0].pos = target_pos
	var search_duration := 0
	var longest_search_slice := 0
	var bank_angle := NAN
	for _slice in 45:
		var search_started := Time.get_ticks_usec()
		bank_angle = _tank.call("find_laser_bank_angle", 1, 0)
		var slice_duration := Time.get_ticks_usec() - search_started
		search_duration += slice_duration
		longest_search_slice = maxi(longest_search_slice, slice_duration)
		if not is_nan(bank_angle): break
	_check(not bool(_tank.call("clear_line", shooter_pos, target_pos)) and not is_nan(bank_angle) and bool(_tank.call("_laser_path_hits_target", 1, 0, bank_angle)), "小绿能计算隔墙折射后命中目标的激光路径")
	_check(longest_search_slice < 30000 and search_duration < 500000, "折射搜索分帧执行，最长单帧 %.1f ms" % (float(longest_search_slice) / 1000.0))
	_tank.set("ai_danger_budget", 0)
	for _frame in 46:
		_tank.call("update_ai", 1, 1.0 / 60.0)
		if not bool(battle[0].alive): break
	_check(not bool(battle[0].alive), "小绿不需露面或直视目标即可远程折射狙击")
	battle[0].alive = true
	battle[0].pos = target_pos
	battle[1].weapon = "laser"
	battle[1].cooldown = 0.0
	battle[1].laser_solver_timer = 0.2
	_tank.call("update_ai", 1, 0.05)
	_check(is_equal_approx(float(battle[1].laser_solver_timer), 0.15), "小绿折射搜索受冷却节流，不会每帧重复")
	battle[1].laser_search_target = 0
	battle[1].laser_search_target_pos = target_pos
	battle[1].laser_search_origin = battle[1].pos
	battle[1].laser_search_next_degree = 80
	battle[0].pos = target_pos + Vector2(70, 0)
	var moved_target_angle: float = _tank.call("find_laser_bank_angle", 1, 0)
	_check(not is_nan(moved_target_angle) or int(battle[1].laser_search_next_degree) < 80, "小绿目标移动后重启折射扫描，避免使用旧位置解")
	_tank.call("new_round")
	battle = _tank.get("tanks")
	_tank.get("walls").clear()
	_tank.call("build_prediction_mask")
	for i in [2, 3, 4]: battle[i].alive = false
	battle[1].pos = Vector2(400, 400)
	battle[1].angle = 0.0
	battle[1].weapon = "laser"
	battle[1].ammo = 1
	battle[1].cooldown = 0.0
	battle[1].laser_search_target = 0
	battle[1].laser_search_target_pos = Vector2(600, 400)
	battle[1].laser_search_origin = battle[1].pos
	battle[1].laser_search_next_degree = 8
	battle[0].pos = Vector2(600, 400)
	_tank.get("bullets").append({"pos": Vector2(450, 400), "vel": Vector2(-200, 0), "owner": 0, "weapon": "normal", "life": 2.0, "grace": 0.0, "bounces": 0})
	_tank.set("ai_danger_budget", 0)
	var midori_before_evade: Vector2 = battle[1].pos
	_tank.call("update_ai", 1, 1.0 / 60.0)
	_check(battle[1].pos.distance_to(midori_before_evade) > 0.1 and Vector2(battle[1].danger_velocity).length_squared() > 0.0, "小绿分帧瞄准期间优先躲避即将命中的子弹")
	_check(str(battle[1].weapon) == "laser" and int(battle[1].ammo) == 1, "小绿遇到迫近子弹时暂停激光，不会为瞄准挨打")
	_tank.call("new_round")
	battle = _tank.get("tanks")
	_tank.get("walls").clear()
	_tank.call("build_prediction_mask")
	for i in [0, 3, 4]: battle[i].alive = false
	battle[0].alive = true
	battle[2].pos = Vector2(300, 400)
	battle[2].name = "柚子"
	battle[2].angle = 0.0
	battle[2].weapon = "laser"
	battle[2].ammo = 1
	battle[2].cooldown = 0.0
	battle[1].pos = Vector2(500, 400)
	battle[1].angle = 0.0
	battle[0].pos = Vector2(300, 600)
	_tank.call("fire", 2)
	_check(is_zero_approx(float(battle[2].angle)) and bool(battle[0].alive), "柚子开激光不瞬间校准炮口，允许射偏")
	_tank.call("new_round")
	battle = _tank.get("tanks")
	for i in [0, 2, 3]: battle[i].alive = false
	battle[0].alive = true
	battle[4].name = "凯伊"
	battle[4].pos = Vector2(800, 400)
	battle[4].angle = 0.0
	battle[4].weapon = "laser"
	battle[4].ammo = 1
	battle[4].cooldown = 0.0
	battle[4].kei_rage = true
	battle[1].name = "才羽绿"
	battle[1].pos = Vector2(900, 400)
	battle[0].pos = Vector2(800, 600)
	_tank.call("fire", 4)
	_check(is_zero_approx(float(battle[4].angle)) and bool(battle[0].alive), "凯伊开激光不瞬间校准炮口，允许射偏")
	_tank.call("new_round")
	battle = _tank.get("tanks")
	_tank.get("walls").clear()
	_tank.call("build_prediction_mask")
	_tank.set("ai_danger_budget", 0)
	battle[1].pos = Vector2(400, 400)
	battle[1].weapon = "shotgun"
	battle[1].cooldown = 10.0
	battle[0].pos = Vector2(500, 400)
	for i in [2, 3, 4]: battle[i].pos = Vector2(900, 600)
	_tank.get("pickups").append({"pos": Vector2(420, 400), "kind": "shotgun"})
	_tank.get("pickups").append({"pos": Vector2(400, 600), "kind": "laser"})
	_tank.call("update_ai", 1, 1.0 / 60.0)
	_check(battle[1].path_goal == _tank.call("point_cell", Vector2(400, 600)), "小绿持其他武器且附近有敌人时优先寻找激光")
	battle[1].pos = Vector2(400, 600)
	_tank.set("pickup_timer", 100.0)
	_tank.call("update_pickups", 0.0)
	_check(str(battle[1].weapon) == "laser", "小绿到达后成功拾取激光")
	var pickups_before_laser_overlap := (_tank.get("pickups") as Array).size()
	_tank.get("pickups").append({"pos": Vector2(400, 600), "kind": "shotgun"})
	_tank.call("update_pickups", 0.0)
	_check(str(battle[1].weapon) == "laser" and (_tank.get("pickups") as Array).size() == pickups_before_laser_overlap + 1, "小绿持激光时不会覆盖武器或捡走其他道具")
	_tank.call("new_round")
	battle = _tank.get("tanks")
	_tank.get("walls").clear()
	_tank.call("build_prediction_mask")
	battle[4].pos = Vector2(400, 400)
	battle[4].weapon = "normal"
	battle[4].cooldown = 10.0
	battle[1].pos = Vector2(500, 400)
	for i in [2, 3]: battle[i].pos = Vector2(900, 600)
	_tank.get("pickups").append({"pos": Vector2(420, 400), "kind": "shotgun"})
	_tank.get("pickups").append({"pos": Vector2(400, 600), "kind": "laser"})
	_tank.call("update_ai", 4, 1.0 / 60.0)
	_check(battle[4].path_goal == _tank.call("point_cell", Vector2(400, 600)), "凯伊与小绿一样优先寻找激光道具")
	battle[4].pos = Vector2(400, 600)
	_tank.set("pickup_timer", 100.0)
	_tank.call("update_pickups", 0.0)
	_check(str(battle[4].weapon) == "laser", "凯伊到达后成功拾取激光")
	var kei_pickups_before_overlap := (_tank.get("pickups") as Array).size()
	_tank.get("pickups").append({"pos": Vector2(400, 600), "kind": "shotgun"})
	_tank.call("update_pickups", 0.0)
	_check(str(battle[4].weapon) == "laser" and (_tank.get("pickups") as Array).size() == kei_pickups_before_overlap + 1, "凯伊持激光时与小绿一样保留武器")
	_tank.call("new_round")
	battle = _tank.get("tanks")
	_tank.get("walls").clear()
	_tank.get("walls").append(Rect2(480, 220, 6, 220))
	_tank.call("build_prediction_mask")
	for i in [0, 1, 3]: battle[i].alive = false
	battle[2].pos = Vector2(650, 350)
	battle[4].pos = Vector2(350, 350)
	battle[4].weapon = "laser"
	battle[4].cooldown = 0.0
	_tank.set("ai_danger_budget", 0)
	_tank.call("update_ai", 4, 1.0 / 60.0)
	_check(int(battle[4].laser_search_next_degree) > 0 or not bool(battle[2].alive), "凯伊持激光时与小绿一样扫描折射路径")
	_tank.call("new_round")
	battle = _tank.get("tanks")
	battle[1].pos = Vector2(400, 400)
	battle[1].angle = 0.0
	battle[1].cooldown = 0.0
	battle[1].weapon = "laser"
	battle[1].ammo = 1
	for i in [0, 2, 3, 4]: battle[i].pos = Vector2(900, 600)
	battle[0].pos = Vector2(900, 400)
	_tank.get("walls").clear()
	_tank.get("walls").append(Rect2(480, 300, 8, 200))
	_tank.call("build_prediction_mask")
	_check(not bool(_tank.call("_ai_shot_safe", 1, 0.0, "laser")), "预测激光反弹自伤")
	_check(not bool(_tank.call("_ai_shot_safe", 1, 0.0, "minigun")), "预测子弹反弹自伤")
	_tank.call("fire", 1)
	_check(bool(battle[1].alive) and str(battle[1].weapon) == "laser", "危险激光不会发射或消耗")
	_tank.call("fire_laser", 1)
	_check(not bool(battle[1].alive), "自伤规则仍生效而非免疫")
	_tank.call("new_round")
	battle = _tank.get("tanks")
	_tank.get("walls").clear()
	_tank.call("build_prediction_mask")
	battle[2].pos = Vector2(400, 400)
	battle[2].angle = 0.4
	battle[2].cooldown = 0.0
	battle[0].pos = Vector2(500, 400)
	for i in [1, 3, 4]: battle[i].alive = false
	_tank.get("pickups").append({"pos": Vector2(700, 600), "kind": "shotgun"})
	_tank.set("ai_danger_budget", 0)
	for i in 120: _tank.call("update_ai", 2, 1.0 / 60.0)
	var yuzu_fired := false
	for projectile in _tank.get("bullets"):
		if int(projectile.owner) == 2: yuzu_fired = true
	_check(yuzu_fired, "柚子后退时仍能瞄准开火，不被远处道具分心")
	_tank.get("bullets").clear()
	battle[2].pos = Vector2(400, 400)
	battle[2].angle = 0.0
	for i in 4:
		_tank.get("bullets").append({"pos": Vector2(800, 100 + i * 30), "vel": Vector2(0, -200), "owner": 0, "weapon": "normal", "life": 2.0, "grace": 0.0, "bounces": 0})
	_tank.get("bullets").append({"pos": Vector2(470, 400), "vel": Vector2(-200, 0), "owner": 0, "weapon": "normal", "life": 2.0, "grace": 0.0, "bounces": 0})
	_check((_tank.call("find_ai_evasion", battle[2].pos, battle[2].angle, 2) as Vector2).length_squared() > 0.0, "柚子优先预测靠近的危险子弹")
	_check(bool(_tank.call("_yuzu_immediate_threat", 2)), "柚子立即识别近身来弹")
	_tank.get("bullets").clear()
	battle[2].danger_velocity = Vector2.UP
	battle[2].danger_timer = 1.0
	battle[2].cooldown = 0.0
	battle[0].pos = Vector2(500, 400)
	_tank.call("update_ai", 2, 1.0 / 60.0)
	_check(not (_tank.get("bullets") as Array).is_empty(), "柚子躲避时仍能向可见敌人开火")
	_tank.call("new_round")
	battle = _tank.get("tanks")
	_tank.get("walls").clear()
	_tank.call("build_prediction_mask")
	for i in [1, 3, 4]: battle[i].alive = false
	battle[2].pos = Vector2(300, 400)
	battle[2].angle = 0.0
	battle[2].cooldown = 0.0
	battle[0].pos = Vector2(600, 400)
	battle[0].angle = PI / 2.0
	battle[0].measured_velocity = Vector2(0, 100)
	_tank.get("bullets").clear()
	_tank.set("ai_danger_budget", 0)
	_tank.call("update_ai", 2, 0.0)
	var volley: Array = _tank.get("bullets")
	_check(volley.size() == 5, "柚子安全远距离自动发射五发预判")
	if volley.size() == 5:
		var origin := Vector2(300, 400)
		var hit_paths := true
		for pair in [[0, Vector2.ZERO], [1, Vector2(0, 100)], [2, Vector2(0, -100)]]:
			var projectile: Dictionary = volley[pair[0]]
			var velocity: Vector2 = pair[1]
			var intercept: Vector2 = _tank.call("_yuzu_intercept", origin, Vector2(600, 400), velocity)
			var flight_time := (origin.distance_to(intercept) - float(_tank.get("MUZZLE_OFFSET"))) / 200.0
			var bullet_pos: Vector2 = Vector2(projectile.pos) + Vector2(projectile.vel) * flight_time
			hit_paths = hit_paths and bullet_pos.distance_to(Vector2(600, 400) + velocity * flight_time) < 0.1
		_check(hit_paths, "五发中的三发分别命中静止、前进和后退轨迹")
		_check(Vector2(volley[3].vel).y * Vector2(volley[4].vel).y < 0.0, "另外两发覆盖目标两侧误差")
	volley.clear()
	for i in 20: volley.append({"owner": 0, "weapon": "normal"})
	_check(bool(_tank.call("_yuzu_predictive_volley", 2, 0)) and volley.size() == 25 and int(_tank.call("normal_bullet_count", 2)) == 5, "其他角色的子弹不阻挡柚子五发预判，预判弹计入普通弹上限")
	volley.clear()
	volley.append({"owner": 2, "weapon": "normal"})
	_check(not bool(_tank.call("_yuzu_predictive_volley", 2, 0)) and volley.size() == 1, "柚子已有普通弹时不会发射超出五发上限的预判")
	volley.clear()
	battle[2].cooldown = 0.0
	battle[2].pos = Vector2(300, 400)
	battle[0].pos = Vector2(450, 400)
	battle[0].measured_velocity = Vector2(0, 100)
	battle[0].angle = PI / 2.0
	for i in [1, 3, 4]: battle[i].alive = false
	_tank.call("update_ai", 2, 0.0)
	var close_shot: Dictionary = volley[0] if not volley.is_empty() else {}
	var close_hit := false
	if not close_shot.is_empty():
		var intercept: Vector2 = _tank.call("_yuzu_intercept", Vector2(300, 400), Vector2(450, 400), Vector2(0, 100))
		var flight_time := (Vector2(300, 400).distance_to(intercept) - float(_tank.get("MUZZLE_OFFSET"))) / 200.0
		var bullet_at_target := Vector2(close_shot.pos) + Vector2(close_shot.vel) * flight_time
		close_hit = bullet_at_target.distance_to(Vector2(450, 400) + Vector2(0, 100) * flight_time) < 1.0
	_check(close_hit, "柚子近距离普通弹按目标移动速度预判")
	volley.clear()
	battle[0].pos = Vector2(600, 400)
	battle[0].measured_velocity = Vector2(0, 100)
	volley.append({"owner": 2, "weapon": "minigun", "skill": true})
	_check(bool(_tank.call("_yuzu_predictive_volley", 2, 0)) and volley.size() == 6 and int(_tank.call("normal_bullet_count", 2)) == 5, "道具弹不占柚子的普通弹名额")
	volley.clear()
	_tank.get("walls").append(Rect2(440, 300, 10, 200))
	_tank.call("build_prediction_mask")
	_check(not bool(_tank.call("_yuzu_predictive_volley", 2, 0)) and volley.is_empty(), "墙壁阻挡时不发射预判弹")
	_tank.get("walls").clear()
	_tank.call("build_prediction_mask")
	volley.append({"pos": Vector2(360, 400), "vel": Vector2(-200, 0), "owner": 0, "weapon": "normal", "life": 2.0, "grace": 0.0, "bounces": 0})
	battle[2].cooldown = 0.0
	battle[2].danger_velocity = Vector2.UP
	_tank.call("update_ai", 2, 0.0)
	_check(volley.size() <= 2, "柚子遭遇近身来弹时不会发射五发预判")
	_tank.call("new_round")
	battle = _tank.get("tanks")
	_tank.get("walls").clear()
	_tank.call("build_prediction_mask")
	for i in [0, 2, 3, 4]: battle[i].alive = false
	battle[1].pos = Vector2(400, 400)
	battle[1].burst_remaining = 5
	battle[1].burst_timer = 0.0
	_tank.get("bullets").clear()
	for i in 5: _tank.call("update_weapon_bursts", 0.1)
	_check((_tank.get("bullets") as Array).size() == 5 and int(_tank.call("normal_bullet_count", 1)) == 5 and not (_tank.get("bullets")[0] as Dictionary).has("life"), "小绿普通五连发计入上限并按反弹次数保留")
	var equal_bullet_speed := true
	for projectile: Dictionary in _tank.get("bullets"):
		equal_bullet_speed = equal_bullet_speed and is_equal_approx(Vector2(projectile.vel).length(), 200.0)
	_check(equal_bullet_speed, "小绿五连发与其他普通弹统一为 200 px/s")
	var persistent_bullet: Dictionary = _tank.get("bullets")[0]
	persistent_bullet.pos = Vector2(500, 700)
	persistent_bullet.vel = Vector2.ZERO
	_tank.get("bullets").clear()
	_tank.get("bullets").append(persistent_bullet)
	_tank.call("update_bullets", 2.5)
	_check((_tank.get("bullets") as Array).size() == 1, "小绿普通五连发不再按时间消失")
	_tank.get("bullets")[0].bounces = 8
	_tank.call("update_bullets", 0.0)
	_check((_tank.get("bullets") as Array).is_empty(), "小绿普通五连发达到 8 次反弹后消失")
	_tank.get("bullets").clear()
	battle[1].burst_remaining = 5
	battle[1].burst_timer = 0.0
	for i in 5: _tank.call("update_weapon_bursts", 0.1)
	battle[1].burst_remaining = 5
	_tank.call("update_weapon_bursts", 0.1)
	_check((_tank.get("bullets") as Array).size() == 5 and int(battle[1].burst_remaining) == 0, "小绿五发仍在场时不能继续普通连发")
	_tank.get("bullets").clear()
	for i in 4: _tank.get("bullets").append({"owner": 1, "weapon": "normal"})
	battle[1].burst_remaining = 5
	battle[1].burst_timer = 0.0
	for i in 5: _tank.call("update_weapon_bursts", 0.1)
	_check((_tank.get("bullets") as Array).size() == 5 and int(_tank.call("normal_bullet_count", 1)) == 5, "小绿只剩一个普通弹名额时连发最多补一发")
	_tank.get("bullets").clear()
	for i in 24: _tank.get("bullets").append({"owner": 0, "weapon": "normal"})
	battle[1].burst_remaining = 5
	_tank.call("update_weapon_bursts", 0.1)
	_check((_tank.get("bullets") as Array).size() == 25 and int(battle[1].burst_remaining) == 4, "小绿五连发不受其他角色的子弹数量限制")
	battle[1].burst_remaining = 0
	_tank.get("bullets").clear()
	battle[0].alive = true
	battle[0].pos = Vector2(700, 400)
	battle[0].weapon = "normal"
	battle[0].cooldown = 0.0
	_tank.get("bullets").clear()
	_tank.call("fire", 0)
	_tank.call("fire", 0)
	_check(int(_tank.call("normal_bullet_count", 0)) == 2 and is_zero_approx(float(battle[0].cooldown)), "玩家连续开火没有攻击间隔")
	_tank.get("bullets").clear()
	for i in 5: _tank.get("bullets").append({"owner": 0, "weapon": "normal"})
	_tank.call("fire", 0)
	_check((_tank.get("bullets") as Array).size() == 5, "普通子弹满五发后不能发射第六发")
	battle[0].weapon = "minigun"
	battle[0].ammo = 1
	_tank.call("fire", 0)
	for i in 5: _tank.call("update_weapon_bursts", 0.1)
	_check((_tank.get("bullets") as Array).size() == 10 and int(_tank.call("normal_bullet_count", 0)) == 5, "普通弹满额时拾取的机关枪仍可完整连发")
	_tank.get("bullets").resize(5)
	battle[0].cooldown = 0.0
	battle[0].weapon = "homing"
	battle[0].ammo = 1
	_tank.call("fire", 0)
	_check((_tank.get("bullets") as Array).size() == 6 and int(_tank.call("normal_bullet_count", 0)) == 5, "普通弹满额时追踪道具仍可发射且不占普通弹名额")
	_tank.get("bullets").clear()
	for i in 24: _tank.get("bullets").append({"owner": 1, "weapon": "normal"})
	battle[0].weapon = "normal"
	battle[0].cooldown = 0.0
	_tank.call("fire", 0)
	_check((_tank.get("bullets") as Array).size() == 25 and int(_tank.call("normal_bullet_count", 0)) == 1, "其他角色的子弹不会占用自己的五发名额")
	_tank.call("new_round")
	battle = _tank.get("tanks")
	_tank.get("walls").clear()
	_tank.set("ai_danger_budget", 0)
	_tank.call("build_prediction_mask")
	battle[4].pos = Vector2(400, 400)
	battle[4].angle = 0.0
	battle[4].role = 0
	battle[4].cooldown = 10.0
	battle[1].pos = Vector2(700, 400)
	battle[0].pos = Vector2(900, 600)
	for i in [2, 3]: battle[i].alive = false
	_tank.call("update_ai", 4, 0.05)
	var normal_distance := float(battle[4].pos.x) - 400.0
	for i in 5:
		_tank.get("bullets").append({"owner": 4, "weapon": "normal"})
	battle[4].cooldown = 0.0
	_tank.call("fire", 4)
	_check((_tank.get("bullets") as Array).size() == 5, "爱丽丝存活时凯伊仍受 5 发限制")
	_tank.call("tank_was_hit", 0)
	_check(bool(battle[4].kei_rage), "爱丽丝被击败后凯伊进入无限火力")
	for i in 19: _tank.get("bullets").append({"owner": 1, "weapon": "normal"})
	battle[4].cooldown = 0.0
	_tank.call("fire", 4)
	_check((_tank.get("bullets") as Array).size() == 25, "无限火力突破个人普通子弹上限")
	_check(is_equal_approx(float(battle[4].cooldown), 0.12 / 1.1), "无限火力开火间隔按 1.1 系数缩短")
	_check(is_equal_approx(float((_tank.get("bullets") as Array)[24].get("life", -1.0)), 2.4)
		and bool((_tank.get("bullets") as Array)[24].get("skill", false)),
		"强化技能子弹保留原有 2.4 秒消失逻辑")
	_tank.get("bullets").clear()
	battle[4].pos = Vector2(400, 400)
	battle[4].angle = 0.0
	battle[4].cooldown = 10.0
	_tank.call("update_ai", 4, 0.05)
	_check(absf((float(battle[4].pos.x) - 400.0) - normal_distance) < 0.01, "无限火力期间凯伊移动速度保持一致")
	battle[4].cooldown = 0.0
	battle[4].danger_velocity = Vector2.UP
	_tank.call("update_ai", 4, 0.05)
	_check((_tank.get("bullets") as Array).is_empty(), "无限火力期间凯伊优先躲避，不在移动中继续开火")
	_tank.get("bullets").append({"pos": Vector2(450, 400), "vel": Vector2(-200, 0), "owner": 1, "life": 2.0, "grace": 0.0, "weapon": "normal", "bounces": 0})
	battle[4].pos = Vector2(400, 400)
	battle[4].angle = 0.0
	battle[4].danger_velocity = Vector2.ZERO
	battle[4].danger_timer = 1.0
	battle[4].cooldown = 0.0
	var kei_before_dodge: Vector2 = battle[4].pos
	_tank.call("update_ai", 4, 0.05)
	_check(battle[4].pos.distance_to(kei_before_dodge) > 0.1 and (_tank.get("bullets") as Array).size() == 1, "无限火力凯伊识别迫近子弹并闪避，暂停本轮射击")
	_tank.get("walls").clear()
	_tank.get("walls").append(Rect2(450, 300, 5, 200))
	battle[4].pos = Vector2(400, 400)
	battle[4].angle = 0.0
	_tank.call("move_tank_direct", 4, Vector2.RIGHT, 0.5)
	_check(float(battle[4].pos.x) < 450.0 and not bool(_tank.call("tank_hits_wall", battle[4].pos, battle[4].angle)), "凯伊以统一速度移动时不会穿过墙壁")
	var corner := CornerProbe.new()
	_tank.get_parent().add_child(corner)
	corner.set_process(false)
	corner.start_game(1)
	corner.walls.clear()
	corner.maze_links.clear()
	var a := Vector2i(4, 3)
	var b := Vector2i(4, 4)
	var c := Vector2i(5, 4)
	var d := Vector2i(6, 4)
	for edge in [[a, b], [b, c], [c, d]]:
		corner.maze_links[corner.edge_key(edge[0], edge[1])] = true
	var center: Vector2 = corner.cell_center(b)
	var cell_size: float = corner.CELL
	corner.walls.append(Rect2(center.x + cell_size * 0.5 - 3.0, center.y - 1.5 * cell_size, 6.0, cell_size + 3.0))
	corner.walls.append(Rect2(center.x - 0.5 * cell_size, center.y + 0.5 * cell_size - 3.0, 3.0 * cell_size, 6.0))
	corner.build_prediction_mask()
	for i in [0, 2, 3]: corner.tanks[i].alive = false
	corner.tanks[1].pos = corner.cell_center(d)
	corner.tanks[4].pos = corner.cell_center(a)
	corner.tanks[4].kei_rage = true
	corner.tanks[4].ai_timer = 0.0
	corner.tanks[4].danger_timer = 100.0
	var corner_collision := false
	for frame in 240:
		corner.update_ai(4, 1.0 / 60.0)
		corner_collision = corner_collision or corner.tank_hits_wall(corner.tanks[4].pos, corner.tanks[4].angle)
	var corner_passed: bool = corner.tanks[4].pos.x > corner.cell_center(c).x + 5.0
	_check(corner_passed and not corner_collision, "强化凯伊通过 L 型转角且不穿墙")
	corner.tanks[4].alive = false
	corner.tanks[3].alive = true
	corner.tanks[3].pos = corner.cell_center(a)
	corner.tanks[3].angle = PI / 2.0
	corner.tanks[3].weapon = "laser"
	corner.tanks[3].cooldown = 10.0
	corner.momoi_cheat_active = true
	corner.momoi_cheat_mode = CornerProbe.MomoiCheat.LASER
	var momoi_corner_collision: bool = false
	for frame: int in 120:
		corner.update_ai(3, 1.0 / 60.0)
		momoi_corner_collision = momoi_corner_collision or corner.tank_hits_wall(corner.tanks[3].pos, corner.tanks[3].angle)
	_check(corner.tanks[3].pos.x > corner.cell_center(c).x and not momoi_corner_collision,
		"桃井开挂时即使激光冷却，也会通过 L 型转角且不穿墙")
	corner.free()
	_tank.call("new_round")
	_check(not bool(_tank.get("tanks")[4].kei_rage), "新一局重置无限火力")
	var probe := AimProbe.new()
	probe.tanks = [probe.tank(Vector2(600, 400), 0.0, Color.WHITE, "爱丽丝"), probe.tank(Vector2(400, 400), 0.0, Color.WHITE, "柚子")]
	var alternate: float = probe._safe_ai_aim(1, 0, 0.0, "normal")
	_check(not is_nan(alternate) and alternate > 0.005, "正前方不安全时选择仍能命中目标的偏转角度")
	probe.mode = 1
	probe.tanks[0].name = "对手"
	for character in ["柚子", "才羽绿", "凯伊", "才羽桃井"]:
		probe.tanks[1].name = character
		probe.tanks[1].angle = 0.0
		probe.tanks[1].cooldown = 0.0
		probe.bullets.clear()
		probe.fire(1)
		_check(probe.bullets.size() == 1 and float(probe.tanks[1].angle) > 0.005, "%s 选择安全方向后开火" % character)
	probe.all_unsafe = true
	probe.bullets.clear()
	probe.tanks[1].cooldown = 0.0
	probe.fire(1)
	_check(probe.bullets.is_empty() and float(probe.tanks[1].reposition_timer) > 0.0, "无安全角度时不发射并尝试侧移")
	probe.free()
	var laser_probe := AimProbe.new()
	laser_probe.mode = 1
	laser_probe.tanks = [laser_probe.tank(Vector2(800, 700), 0.0, Color.WHITE, "对手"),
		laser_probe.tank(Vector2(400, 400), 0.1, Color.WHITE, "凯伊")]
	laser_probe.tanks[1].weapon = "laser"
	laser_probe.tanks[1].ammo = 1
	laser_probe.tanks[1].kei_rage = true
	laser_probe.fire(1)
	_check(str(laser_probe.tanks[1].weapon) == "laser" and int(laser_probe.tanks[1].ammo) == 1
		and is_equal_approx(float(laser_probe.tanks[1].cooldown), 0.55 / 1.1)
		and not laser_probe.laser_beams.is_empty(),
		"无限火力凯伊连续发射激光且按 1.1 系数缩短间隔")
	laser_probe.free()
	_tank.call("new_round")
	var old_cell := float(_tank.get("CELL"))
	var viewport := _tank.get_viewport() as SubViewport
	viewport.size = Vector2i(1422, 800)
	_tank.call("resize_arena")
	_check(float(_tank.get("CELL")) > old_cell, "宽屏地图格子随画布增大")
	_check(not bool(_tank.call("tank_hits_wall", _tank.get("tanks")[0]["pos"], float(_tank.get("tanks")[0]["angle"]))), "画布调整后玩家未卡入墙内")
	_tank.set("countdown", 0.0)
	var shot := InputEventKey.new()
	shot.physical_keycode = KEY_J
	shot.pressed = true
	_tank.call("feed", shot)
	_tank.call("_process", 1.0 / 60.0)
	var player_fired := false
	for projectile in _tank.get("bullets"):
		if int(projectile.owner) == 0: player_fired = true
	_check(player_fired, "键盘单次开火在清除按键边沿前执行")
	_tank.call("release_all")
	_tank.call("new_round")
	_tank.get("walls").clear()
	var space := InputEventKey.new()
	space.physical_keycode = KEY_SPACE
	space.pressed = true
	_tank.call("feed", space)
	_tank.call("ui_event", space)
	_check(is_zero_approx(float(_tank.get("countdown"))) and bool(_tank.get("suppress_space_fire")), "物理空格跳过倒计时，当前这次按键不误发射")
	space.pressed = false
	_tank.call("feed", space)
	_tank.call("ui_event", space)
	_check(not bool(_tank.get("suppress_space_fire")), "中文输入法下释放物理空格解除抑制")
	_tank.call("_clear_frame_presses")
	space.pressed = true
	_tank.call("feed", space)
	_tank.call("ui_event", space)
	_tank.call("update_human", 0, 1.0 / 60.0)
	player_fired = false
	for projectile in _tank.get("bullets"):
		if int(projectile.owner) == 0: player_fired = true
	_check(player_fired, "跳过倒计时后再次按物理空格可发射")
	_tank.set("suppress_space_fire", true)
	_tank.call("release_all")
	_check(not bool(_tank.get("suppress_space_fire")), "退出与重新进入时清除残留空格抑制")
	_tank.set("momoi_losses", 4)
	_tank.call("new_round")
	var loss_round: Array = _tank.get("tanks")
	for i in [1, 2, 4]: loss_round[i].alive = false
	_tank.call("tank_was_hit", 3)
	_check(bool(_tank.get("momoi_cheat_next_round")) and int(_tank.get("momoi_losses")) == 0,
		"桃井第五次败局会预约强化局")
	_tank.call("new_round")
	var powered_round: Array = _tank.get("tanks")
	_check(bool(_tank.get("momoi_cheat_active")) and str(powered_round[3].weapon) == "laser"
		and int(powered_round[3].ammo) == -1, "下一局桃井开场拥有无限弹药激光")
	_check(is_equal_approx(float(_tank.call("ai_skill", 3)), 1.0)
		and is_equal_approx(float(_tank.call("ai_movement_scale", 3)), 1.0),
		"强化局桃井保留技能效果，移动速度仍与其他角色一致")
	var ex_skill_playing := false
	for child in _tank.get_children():
		if child is AudioStreamPlayer and child.stream == ex_skill and child.playing:
			ex_skill_playing = true
	_check(ex_skill_playing, "强化局开场播放桃井 EX 技能语音")
	_tank.get("walls").clear()
	_tank.call("build_prediction_mask")
	for i in [2, 4]: powered_round[i].alive = false
	powered_round[1].pos = Vector2(950, 750)
	powered_round[3].pos = Vector2(400, 400)
	powered_round[3].angle = 0.0
	powered_round[3].cooldown = 0.0
	powered_round[0].pos = Vector2(800, 600)
	_tank.get("bullets").append({"pos": Vector2(350, 400), "vel": Vector2(200, 0),
		"owner": 0, "weapon": "normal", "life": 2.0, "grace": 0.0, "bounces": 0})
	_tank.set("ai_danger_budget", 0)
	_tank.call("update_ai", 3, 1.0 / 60.0)
	_check(Vector2(powered_round[3].danger_velocity).length_squared() > 0.0,
		"强化桃井会像柚子一样优先预测并躲避来袭子弹")
	_tank.get("bullets").clear()
	powered_round[1].alive = true
	powered_round[1].pos = Vector2(950, 750)
	powered_round[3].pos = Vector2(400, 400)
	powered_round[3].angle = 0.0
	powered_round[3].cooldown = 0.0
	powered_round[0].pos = Vector2(500, 400)
	_tank.call("fire", 3)
	_check(not bool(powered_round[0].alive) and int(powered_round[3].ammo) == -1,
		"桃井激光沿用小绿命中逻辑且射击不消耗弹药")
	var powered_beams: Array = _tank.get("laser_beams")
	_check(not powered_beams.is_empty(), "强化桃井发射后记录激光束")
	if not powered_beams.is_empty():
		_check(is_equal_approx(float(powered_beams.back().get("width_scale", 1.0)), 3.0),
			"强化桃井激光线宽提高至 3 倍")
	powered_round[0].alive = true
	powered_round[3].cooldown = 0.0
	_tank.call("fire", 3)
	_check(not bool(powered_round[0].alive) and int(powered_round[3].ammo) == -1,
		"桃井可重复连发激光且弹药保持无限")
	_tank.call("new_round")
	_check(not bool(_tank.get("momoi_cheat_active")) and str((_tank.get("tanks") as Array)[3].weapon) == "normal",
		"强化效果只持续一局")
	_verify_momoi_laser_modes()

	# ── ⑥ 输入：喂一个 W 事件，主角应该动 ──
	# 倒计时（2.8 秒）走完之前 `_process()` 不动坦克，所以先把倒计时清零并放一帧。
	_tank.set("countdown", 0.0)
	tanks = _tank.get("tanks")
	_start_pos = tanks[0]["pos"]
	_start_angle = float(tanks[0]["angle"])
	var key := InputEventKey.new()
	key.physical_keycode = KEY_W
	key.pressed = true
	_tank.call("feed", key)
	_tank.set_process(true)
	_stage = 1
	_frames = 0


func _process(_delta: float) -> bool:
	_frame_pulse.emit()
	if _stage == 1:
		_frames += 1
		if _frames == ROUND_FRAMES:
			var tanks: Array = _tank.get("tanks")
			var moved: float = (tanks[0]["pos"] as Vector2).distance_to(_start_pos)
			_check(moved > 1.0, "按住 W 240 帧后主角移动了 %.2f px" % moved)
			var key := InputEventKey.new()
			key.physical_keycode = KEY_W
			key.pressed = false
			_tank.call("feed", key)
			# ── 转向检查：先**重开一局**，把 AI 全部清掉，免得它们干扰 ──
			#
			# ⚠️ 坑 1：`_process()` 里 `return false` 并不等于停 —— 引擎照样每帧调
			#    `_tank._process()`，四台 AI 一直在追着打。前面的检查要跑 240 帧，
			#    实测有一半概率主角在这期间就被打爆，之后 `update_human()` 第一句
			#    `if not tanks[index].alive: return` 直接退出，按 A 当然一点反应都没有。
			# ⚠️ 坑 2：主角 `alive = false` 后 `round_over` 仍为 false（`tank_was_hit`
			#    里 `tanks[0]` 那条分支只置 `round_over`），所以这里要手动把 AI 清干净。
			# 做法：`new_round()` 重置整局，然后把 1..4 号直接标死、倒计时清零。
			_tank.call("new_round")
			_tank.set("countdown", 0.0)
			var fresh: Array = _tank.get("tanks")
			for i in range(1, fresh.size()):
				fresh[i]["alive"] = false
			_check(bool(fresh[0]["alive"]), "重开一局后主角活着（干净的转向测试）")
			_start_angle = float(fresh[0]["angle"])
			var left := InputEventKey.new()
			left.physical_keycode = KEY_A
			left.pressed = true
			_tank.call("feed", left)
			_stage = 2
			_frames = 0
	elif _stage == 2:
		_frames += 1
		if _frames == 60:
			var tanks: Array = _tank.get("tanks")
			var facing := Vector2.from_angle(float(tanks[0]["angle"]))
			# ⚠️ 这里**不能**断言「朝向左」（facing.x 接近 −1）：
			#    地图每局随机生成，主角出生点旁边可能就是墙，而
			#    `move_tank_direct()` 有一条「转过去会撞墙就退回原角度」的保护
			#    （`tank_main.gd`），于是它会卡在某个斜角转不过去 —— 实测出现过
			#    (−0.46, 0.89) 这种「转了 117° 就被墙挡住」的正常情况。
			#    所以断言改成「确实朝左转了一大截」：x 分量明显变负即可。
			_check(facing.x < -0.3, "按住 A 60 帧后明显朝左转（朝向 %s）" % str(facing))
			var left := InputEventKey.new()
			left.physical_keycode = KEY_A
			left.pressed = false
			_tank.call("feed", left)
			# ⚠️ 这里**必须同步调用 `_check_host()`，不能 `await`**：
			#    本分支跑在 `_process()` 的调用栈里，`_process` 里一 await 整个主循环就挂起。
			_check_host()
			_finish()
	return false


func _check_host() -> void:
	# ⚠️ 这一整段**只能同步跑**：本函数在 `_process()` 的调用栈里被调，里面一 `await`
	#    整个主循环就挂起（实测日志每次都断在半路）。
	#    实例化的功能检查在 `scripts/_verify_esports_play.gd`，这里只做静态接线。
	print("  … 开始检查宿主接线（电竞房「坐下开黑」过场）")

	# ── ① 小屋电脑**不该**再有坦克入口（用户 2026-11-14：「搬到电竞房」）──
	var hut := load("res://scripts/hut_computer.gd") as Script
	_check(hut != null, "小屋电脑脚本能加载")
	if hut != null:
		var hut_methods := []
		for m in hut.get_script_method_list():
			hut_methods.append(str(m["name"]))
		_check(not hut_methods.has("is_tank_open"), "小屋电脑的坦克入口已撤掉（只留 Arch 终端）")
		_check(not hut_methods.has("open_tank_for_test"), "小屋电脑不再暴露小游戏开关")

	# ── ② `game.gd` 里接得上 ──
	var gs := load("res://scripts/game.gd") as Script
	_check(gs != null, "game.gd 能加载")
	if gs != null:
		var gm := []
		for m in gs.get_script_method_list():
			gm.append(str(m["name"]))
		_check(gm.has("_build_esports_desk_play"), "game.gd 有 _build_esports_desk_play()")
		_check(gm.has("_sync_esports_play_visibility"), "game.gd 有显隐同步 _sync_esports_play_visibility()")
		_check(gm.has("_is_esports_minigame_playing"), "game.gd 只在电竞小游戏实际游玩时隐藏性能浮层")
		_check(not gm.has("_build_esports_arcade"), "旧的街机柜入口已经拿掉")

	# ── ③ 新宿主脚本在、接口齐 ──
	var host_script := load("res://scripts/esports_desk_play.gd") as Script
	_check(host_script != null, "过场脚本 esports_desk_play.gd 能加载")
	if host_script != null:
		var hm := []
		for m in host_script.get_script_method_list():
			hm.append(str(m["name"]))
		for want in ["begin", "is_playing", "screens", "tick_for_test", "_process"]:
			_check(hm.has(want), "过场脚本有 %s()" % want)

	# ── ④ 本小游戏给「界面那一路」留了入口（`ui_event`）──
	# ⚠️ 没有它，菜单里点「开始对战」是没反应的：菜单走 `_handle_menu_keys` /
	#    `_handle_gameplay_mouse`，而宿主在 SubViewport 里、那两个回调不会被触发。
	var tank_script := load("res://scripts/tank_turmoil/tank_main_scene.tscn") as PackedScene
	var tank_methods := []
	if tank_script != null:
		var inst := tank_script.instantiate()
		if inst != null:
			for m in inst.get_script().get_script_method_list():
				tank_methods.append(str(m["name"]))
			inst.free()
	_check(tank_methods.has("ui_event"), "坦克动荡暴露出 ui_event()（菜单能点）")




## 等 n 个**引擎帧**（不是 `await process_frame`）。
##
## ⚠️ 实测坑：`--script` 模式下 `SceneTree` 的主循环不是我们推的，
##    `await process_frame` 的信号**根本不发**，协程永久挂起 ——
##    日志会停在两行 `✓` 之后、`_finish()` 永远不执行，
##    进程靠 Godot 自己的「没有帧驱动就退出」收场（exit code 是没意义的）。
##    `_process()` 和 `_physics_process` 是引擎照常调用的，所以用帧计数来等。
func _wait_frames(n: int) -> void:
	for i in n:
		await _one_frame_passed()


signal _frame_pulse

func _one_frame_passed() -> void:
	# 每帧由 `_process()` 里发一次；收到就继续。
	await _frame_pulse


func _check(ok: bool, what: String) -> void:
	_checks += 1
	if ok:
		print("  ✓ %s" % what)
	else:
		_fails += 1
		print("  ✗ %s" % what)


func _finish() -> void:
	if _finishing:
		return
	_finishing = true
	_stage = -1
	if is_instance_valid(_tank):
		_tank.call("shutdown")
		_tank.queue_free()
	print("---------- %d 项，失败 %d ----------" % [_checks, _fails])
	print("★ 全部通过" if _fails == 0 else "✗ 有 %d 项没过" % _fails)
	# Let the audio server retire its playback references before engine teardown.
	create_timer(0.2).timeout.connect(quit.bind(0 if _fails == 0 else 1))




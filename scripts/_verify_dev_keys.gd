extends SceneTree
## 验开发者快捷键 + 巡航者加速（用户 2026-11-08）。
##
##   F2 → 开发者模式下银行卡直接入账 ¥999,999
##   F3 → 开发者模式开关（帧率面板归 `game.gd`，本自检只管开关本身）
##   F4 → 下一场景（**只在开发者模式打开后生效**）
##   F5 → 秒杀 `bosses` 分组里的敌人
##   F6 → 角色速度 ×3 / 恢复
##   巡航者倍率 1.6 → 2.6（用户：「巡航者太慢了」）
##
##   & D:\GAME\godot\Godot_v4.7.1-stable_win64_console.exe --headless --path . \
##       --script res://scripts/_verify_dev_keys.gd

const PlayerScene := preload("res://scenes/player.tscn")
const MechState := preload("res://scripts/mech_state.gd")
const CarrierForm := preload("res://scripts/carrier_form.gd")
const DevMode := preload("res://scripts/dev_mode.gd")
const BankCard := preload("res://scripts/bank_card.gd")
const GameController := preload("res://scripts/game.gd")

class FakeFutures extends Node:
	const Card := preload("res://scripts/bank_card.gd")
	var bank_yuan := 0

	func add_bank(yuan: int, _label: String) -> void:
		bank_yuan += yuan
		Card.add(yuan)

var _pass := 0
var _fail := 0
var _bank_before_test := 0


## 假的 Boss：只记「吃了多少伤害」。
class FakeBoss extends StaticBody3D:
	var dmg := 0.0
	func take_damage(amount: float, _p := Vector3.ZERO, _d := Vector3.ZERO) -> void:
		dmg += amount


func _initialize() -> void:
	_run()


func _check(ok: bool, what: String) -> void:
	if ok:
		_pass += 1
		print("  PASS  %s" % what)
	else:
		_fail += 1
		print("  FAIL  %s" % what)


func _run() -> void:
	_bank_before_test = BankCard.balance()
	MechState.set_carrier_for_test(true)
	DevMode.set_on(false)

	var stage := Node3D.new()
	stage.name = "DevStage"
	root.add_child(stage)
	var floor_body := StaticBody3D.new()
	var fm := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(400, 400)
	fm.mesh = plane
	floor_body.add_child(fm)
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(400, 0.4, 400)
	col.shape = box
	col.position.y = -0.2
	floor_body.add_child(col)
	stage.add_child(floor_body)

	var player := PlayerScene.instantiate() as Player
	stage.add_child(player)
	await process_frame
	await process_frame

	print("")
	print("========== 1. 开发者模式默认关，F4/F5/F6 不该生效 ==========")
	_check(not DevMode.is_on(), "默认是关的")
	_check(not bool(player.call("_dev_key", KEY_F2)), "F2 在开发者模式关闭时不生效")
	_check(not bool(player.call("_dev_key", KEY_F4)), "F4 在关着时不被吃掉")
	_check(not bool(player.call("_dev_key", KEY_F5)), "F5 在关着时不被吃掉")
	_check(not bool(player.call("_dev_key", KEY_F6)), "F6 在关着时不被吃掉")

	print("")
	print("========== 2. F3 开开发者模式 ==========")
	# ⚠️ 2026-11-10：F3 **不再归 player**，改由 `game.gd::_input` 统一处理
	#    （player 的 `_input` 吃掉 F3 后 game 就收不到 → 帧率浮层打不开，
	#     用户报的「F3 不见了」就是它）。所以这里验 `_dev_key` **不再认领** F3，
	#    再直接验开关本身。真实按键链路见 `_probe_f3.gd`（那才是端到端的）。
	_check(not bool(player.call("_dev_key", KEY_F3)),
		"F3 不被 player 认领（归 game.gd，避免两边抢）")
	# 再验开关本身（直接置位，不经过按键链路 —— 那部分由 `_probe_f3.gd` 端到端负责）
	DevMode.set_on(true)
	_check(DevMode.is_on(), "开发者模式已开（直接置位）")
	_check(float(player.get("_dev_speed_scale")) == 1.0, "刚开时倍速还是 1.0（要按 F6 才变）")
	var game_root := Node3D.new()
	stage.add_child(game_root)
	game_root.set_script(GameController)
	var bank_before_global_f2 := BankCard.balance()
	var global_f2 := InputEventKey.new()
	global_f2.keycode = KEY_F2
	global_f2.pressed = true
	game_root.call("_input", global_f2)
	_check(BankCard.balance() == bank_before_global_f2 + 999999,
		"主场景总控兜底处理 F2（小游戏接管输入时仍能加钱）")
	var bank_before_f2 := BankCard.balance()
	_check(bool(player.call("_dev_key", KEY_F2)), "F2 被吃掉")
	_check(BankCard.balance() == bank_before_f2 + 999999,
		"F2 将 ¥999,999 直接记入银行卡（余额 %d）" % BankCard.balance())
	var futures := FakeFutures.new()
	futures.add_to_group("futures")
	futures.bank_yuan = BankCard.balance()
	stage.add_child(futures)
	_check(bool(player.call("_dev_key", KEY_F2)), "期货场景的 F2 被吃掉")
	_check(futures.bank_yuan == bank_before_f2 + 1999998
		and BankCard.balance() == futures.bank_yuan,
		"有期货账本时银行卡与 HUD 余额同步（余额 %d）" % BankCard.balance())

	print("")
	print("========== 3. F6 五倍速，真的作用到移动上 ==========")
	# 先量一遍正常速度
	player.global_position = Vector3(0, 0.6, 0)
	Input.action_press("move_forward")
	for i in 60:
		await physics_frame
	var v1 := Vector2(player.velocity.x, player.velocity.z).length()
	_check(bool(player.call("_dev_key", KEY_F6)), "F6 被吃掉")
	_check(absf(float(player.get("_dev_speed_scale")) - 5.0) < 0.001, "倍速变成 ×5")
	for i in 90:
		await physics_frame
	var v5 := Vector2(player.velocity.x, player.velocity.z).length()
	print("       移动速度：×1 = %.2f m/s   ×5 = %.2f m/s" % [v1, v5])
	_check(v5 > v1 * 4.0, "五倍速真的更快（%.2f → %.2f）" % [v1, v5])
	# 再按一次恢复
	player.call("_dev_key", KEY_F6)
	_check(absf(float(player.get("_dev_speed_scale")) - 1.0) < 0.001, "再按 F6 恢复 ×1")
	Input.action_release("move_forward")

	print("")
	print("========== 4. F5 秒杀 bosses 分组 ==========")
	var b1 := FakeBoss.new()
	var b2 := FakeBoss.new()
	b1.add_to_group("bosses")
	b2.add_to_group("bosses")
	stage.add_child(b1)
	stage.add_child(b2)
	_check(bool(player.call("_dev_key", KEY_F5)), "F5 被吃掉")
	print("       两个假 Boss 各吃了 %.0f 伤害" % b1.dmg)
	_check(b1.dmg >= 1.0e9 and b2.dmg >= 1.0e9, "场上敌人都被结算了致命伤害")

	print("")
	print("========== 5. 巡航者倍率 1.6 → 2.6 ==========")
	var cf := player.get_node_or_null("Arisu/CarrierForm") as CarrierForm
	if cf == null:
		_check(false, "拿得到 CarrierForm")
		_done()
		return
	_check(cf.set_form(true), "变形成机甲")
	cf.call("_take_off")
	await process_frame
	player.global_position.y = 40.0
	cf.set("_hold_y", 40.0)
	Input.action_press("move_forward")
	# 先量普通飞行速度
	for i in 90:
		await physics_frame
	var fly_normal := Vector2(player.velocity.x, player.velocity.z).length()
	cf.call("set_cruise", true)
	_check(absf(float(player.get("_fly_scale")) - 2.6) < 0.001,
		"巡航倍率 = 2.6（实际 %.2f）" % float(player.get("_fly_scale")))
	for i in 120:
		await physics_frame
	var fly_cruise := Vector2(player.velocity.x, player.velocity.z).length()
	print("       飞行速度：普通 %.2f m/s   巡航 %.2f m/s（×%.2f）" % [
		fly_normal, fly_cruise, fly_cruise / maxf(fly_normal, 0.01)])
	_check(fly_cruise > fly_normal * 2.0, "巡航明显更快（%.2f → %.2f）" % [fly_normal, fly_cruise])
	Input.action_release("move_forward")

	DevMode.set_on(false)
	MechState.set_carrier_for_test(false)
	_done()


func _done() -> void:
	BankCard.set_balance(_bank_before_test)
	print("")
	print("========== 结果 ==========")
	if _fail == 0:
		print("全部 %d 项通过" % _pass)
	else:
		print("%d 项通过，%d 项失败" % [_pass, _fail])
	quit(0 if _fail == 0 else 1)

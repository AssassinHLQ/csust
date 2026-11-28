extends Node3D
## 第二个场景（构成主义大厅）的关卡逻辑。
##
## 用户 2026-10-27：「完善第二个场景，做关卡，这次使用构成主义」。
## 建筑本体在 `scenes/constructivist_hall_baked.tscn`（`constructivist_hall.gd` 烘的），
## 本脚本只管玩法：
##   1. 从场景门进来时落在门前；直接跑这个场景则用 SpawnPoint
##   2. 收集场上 3 个 `Target`，击破全部 → 高台终点解锁（圆盘变亮、Area 开始监测）
##   3. 玩家踩上终点圆盘 → 「关卡完成」提示
##
## 靶子的 `respawn_time` 在场景里设成 9999 s —— 关卡里不许复活，不然「击破全部」
## 永远完不成。

const SceneFlow := preload("res://scripts/scene_flow.gd")
## 开发者模式开关（全静态）。F3 归本脚本处理 —— 和 `game.gd` 一套逻辑。
##
## ⚠️⚠️ 2026-11-11 用户：「为什么第二场景开不了开发者模式」。
##
## 原因：F3 的处理**只写在 `game.gd::_input()` 里**（开帧率浮层 + 调 `DevMode.enable()`），
## 而 `next_level.gd` 连 `_input` 都没有 —— 第二场景压根没人听 F3。
## `player.gd` 那边只认领 F4/F5/F6，而且它们都先判 `DevMode.is_on()`，
## 所以第二场景里不仅 F3 没反应，连 F4/F5/F6 也全废（开关永远打不开）。
##
## 状态本身没问题：`DevMode` 把值存在 `GameSettings`（`dev_mode` 那一项），
## 跨场景保留。缺的只是"谁来按"。
const DevMode := preload("res://scripts/dev_mode.gd")
## 终局「校园封锁 + 最终 BOSS」（用户 2026-11-13）。见 `scripts/arena_lock.gd`。
const ArenaLockScript := preload("res://scripts/arena_lock.gd")
const EndingPVScript := preload("res://scripts/ending_pv.gd")
const MechState := preload("res://scripts/mech_state.gd")
## 自由摄像头（开发者模式 F7，2026-11-12 用户要的拍摄工具）。见 `free_camera.gd`。
const FreeCamScript := preload("res://scripts/free_camera.gd")
## 和 `game.gd::PERF_KEY` 保持一致
const PERF_KEY := KEY_F3
## 浮层刷新间隔（秒），和 `game.gd::PERF_REFRESH` 一致
const PERF_REFRESH := 0.2
## 帧耗时滑窗长度
const PERF_WINDOW := 120
## Begin building when the player leaves the workshop toward the town edge.
const CAMPUS_APPROACH_Z: float = -12.0

var _perf_layer: CanvasLayer
## 自由摄像头（F7 懒建；和 `game.gd::_toggle_free_cam()` 同一套）
var _free_cam: Camera3D
var _perf_label: Label
var _perf_clock := 0.0
var _perf_dts: Array[float] = []
var _perf_phys_sum := 0.0
var _perf_frames := 0
var _perf_steps := 0
var _perf_phys_frames := 0

## F4/F5/F6 按键回显（2026-11-11 用户选 C 方案）。
## 单独一个 Label，**不复用** `LevelUI/Message` —— 那条被关卡提示占着
## （「击破 N 个机关…」），混用会互相盖掉。懒建：第一次按 F4/F5/F6 才建节点。
var _echo: Label
var _echo_t := 0.0
const ECHO_HOLD := 3.0

## 天空盒：和主场景同一批 AllSky Free 全景（assets/sky，MIT），进关卡时随机抽一张。
## 命令行 `-- --sky=<key>` 可以固定；key 见下面的表。
const SKY_PATHS := {
	"pink": "res://assets/sky/sky_pink.jpg",
	"day": "res://assets/sky/sky_day.jpg",
	"night": "res://assets/sky/sky_night.jpg",
	"dusk": "res://assets/sky/sky_dusk.jpg",
	"overcast": "res://assets/sky/sky_overcast.jpg",
	"space": "res://assets/sky/sky_space.jpg",
	"cartoon": "res://assets/sky/sky_cartoon.jpg",
	"coldnight": "res://assets/sky/sky_coldnight.jpg",
	"coldsunset": "res://assets/sky/sky_coldsunset.jpg",
	"bluesunset": "res://assets/sky/sky_bluesunset.jpg",
}
## 每张天空配的雾色（取各地平线平均色压暗，和主场景 game.gd 的表一致）。
const SKY_FOG := {
	"pink": Color(0.62, 0.48, 0.55),
	"day": Color(0.55, 0.62, 0.72),
	"night": Color(0.10, 0.11, 0.18),
	"dusk": Color(0.26, 0.18, 0.20),
	"overcast": Color(0.54, 0.53, 0.52),
	"space": Color(0.08, 0.07, 0.08),
	"cartoon": Color(0.19, 0.31, 0.49),
	"coldnight": Color(0.05, 0.08, 0.13),
	"coldsunset": Color(0.55, 0.58, 0.60),
	"bluesunset": Color(0.36, 0.45, 0.57),
}
## 默认随机池：十张里挑「室外好看」的这几张。夜景/太空/深暮放进来会让
## 室外一片黑（泼溅是烘焙亮度，不会跟着变暗，反而更怪）。
## 想用其余五张：`-- --sky=night` 这样直接指定。
const SKY_POOL := ["day", "pink", "overcast", "coldsunset", "bluesunset"]
## 默认和初始场景保持一致（粉紫黄昏）；想随机抽：-- --sky=random
const SKY_DEFAULT := "pink"
## 上一次抽到的 key：避免连续两次同一张（关卡来回切的时候很明显）。
static var _last_sky := ""
static var _workshop_kei_departed := false

@onready var _player: Node3D = $Player
@onready var _hud: CanvasLayer = $HUD
@onready var _score: Label3D = $Scoreboard
@onready var _goal: Area3D = $Goal
@onready var _pad: MeshInstance3D = $Goal/Pad
@onready var _goal_light: OmniLight3D = $Goal/Light
@onready var _message: Label = $LevelUI/Message
@onready var _fall: Area3D = $FallReset
@onready var _campus: Node3D = get_node_or_null("Campus")
@onready var _door: Node3D = $ExitDoor

var _targets: Array = []
var _left := 0
var _total := 0
var _complete := false
var _door_open := false
## 校园泼溅只在玩家出了大厅时才显示：大厅里墙体挡着，没必要付每帧的泼溅成本。
var _campus_shown := false
var _campus_requested: bool = false
var _msg_tween: Tween
var _pad_off: Material
var _pad_on: Material

## ── 终局：三只霸王龙全部倒下 → 校园封锁 + 最终 BOSS（2026-11-13 用户）──
##
## 用户原话：「在打败三只霸王龙之后，围墙会上升锁住我们，此时围墙变成半透明红色
## 并且有上下红色密集线条封锁，天空盒变成末日风格的，然后最终 boss 优香-恐怖登场」
##
## 三只霸王龙在 `next_level.tscn` 里都写了 `respawn_on_death = false`，
## 所以每只的 `died` 只会来一次 —— 直接数次数，不用防重复。
## 真正的演出在 `scripts/arena_lock.gd`，这里只负责「数到 0 就开演」。
var _trex_total := 0
var _trex_left := 0
var _final_started := false
var _ending_started := false
var _arena_lock: Node3D


func _enter_tree() -> void:
	_setup_sky()


## 随机/指定天空盒。放 `_enter_tree`，第一帧就有天，不会先闪一下场景里的预览天空。
func _setup_sky() -> void:
	var we := get_node_or_null("WorldEnvironment") as WorldEnvironment
	if we == null or we.environment == null:
		return
	var key := SKY_DEFAULT
	var want_random := false
	for a in OS.get_cmdline_user_args():
		if a == "--sky=random":
			want_random = true
		elif a.begins_with("--sky="):
			key = a.substr(6).strip_edges().to_lower()
	if want_random:
		# 最多试 4 次抽到和上一关不同的；实在撞了就随它
		for _i in 4:
			var k := String(SKY_POOL[randi() % SKY_POOL.size()])
			if k != _last_sky:
				key = k
				break
	elif not SKY_PATHS.has(key):
		push_warning("[ConstructivistLevel] 没有叫「%s」的天空，用默认 %s" % [key, SKY_DEFAULT])
		key = SKY_DEFAULT
	_last_sky = key
	var tex := load(SKY_PATHS[key]) as Texture2D
	if tex == null:
		push_warning("[ConstructivistLevel] 天空贴图加载失败：%s" % SKY_PATHS[key])
		return
	var mat := PanoramaSkyMaterial.new()
	mat.panorama = tex
	mat.filter = true
	var sky := Sky.new()
	sky.sky_material = mat
	sky.process_mode = Sky.PROCESS_MODE_REALTIME
	sky.radiance_size = Sky.RADIANCE_SIZE_256
	we.environment.sky = sky
	we.environment.background_mode = Environment.BG_SKY
	# 雾不能糊到天空（和 game.gd 里同一个坑）
	we.environment.fog_sky_affect = 0.0
	we.environment.fog_light_color = SKY_FOG.get(key, we.environment.fog_light_color)
	print("[ConstructivistLevel] 天空盒 = %s（%d×%d）"
		% [key, tex.get_width(), tex.get_height()])


## ── 画面设置（2026-11-06 补上的）────────────────────────────────────────────
## 用户：「next_level.gd（校园场景）完全不碰任何画面设置 是为什么,需要同步画面设置」。
##
## 确实是这样：`game.gd` 有一整套 `_apply_render()`，而这里**一个画面关键词都没有**。
## 后果是设置界面（本场景也有 `SettingsMenu`）里的「3D 渲染缩放 / 帧率上限 /
## 垂直同步 / 抗锯齿 / 阴影质量 / SSAO / 辉光 / SSR / 雾 / 渲染距离 / 窗口模式」
## 在校园里**全部失效** —— 界面照样改数字、照样落盘，就是画面不动。
##
## 现在真正的落地逻辑只有一份：`scripts/render_env.gd::RenderEnv.apply()`。
## 两个场景各留一层薄壳（下面这三个函数），调的是同一个函数，
## 所以再加新旋钮不会再出现「只加给一个场景」。
##
## ⚠️ 校园的远处全靠摄像机 `far` 兜着：97 个块的中心范围 x −83~116、z −236~−85，
##    校园半径约 150~180 m，默认渲染距离 300 m 覆盖得住（`player.tscn` 原本写死
##    `far = 500.0`）。**滑块拖到 100 m 就会真的切掉远处的楼** —— 那是这个旋钮
##    本该有的语义。
##
## ⚠️ 本场景**没有** `RenderDistance` 节点（主场景是代码里 `RenderDistance.new()` 建的），
##    `RenderEnv` 用 `get_node_or_null()` 取，取不到就跳过剔除那一层，只剩远裁剪面。
var _auto_scale := 1.0


## 窗口尺寸变了：重算「自动分辨率上限」，再落地一次。
## ⚠️ 必须 `call_deferred()`：`window_set_mode()` 会**同步**再触发 `size_changed`，
##    直接调就是无限递归（主场景踩过，5000+ 条错误 + 窗口疯狂重建）。
func _fit_render_scale() -> void:
	var vp := get_viewport()
	var size := Vector2(vp.size)
	if size.x <= 0.0 or size.y <= 0.0:
		return
	_auto_scale = RenderEnv.auto_scale_for(size)
	print("[ConstructivistLevel] 渲染尺寸 %s → 自动上限 %.3f" % [str(size), _auto_scale])
	_apply_render.call_deferred()


## 画面旋钮 → 实际渲染参数。逻辑全在 `RenderEnv.apply()`，这里只打日志。
func _apply_render() -> void:
	var r := RenderEnv.apply(self, _auto_scale)
	if r.is_empty():
		return
	print("[ConstructivistLevel] 画面：3D 缩放 %.2f（自动上限 %.2f）  %s  %s  AA %s  "
		% [float(r["scale"]), _auto_scale,
			"垂直同步" if bool(GameSettings.value("vsync")) else "不开垂直同步",
			"不限帧" if int(r["fps"]) <= 0 else "%d fps" % int(r["fps"]),
			GameSettings.value_text("aa_mode", GameSettings.value("aa_mode"))]
		+ "阴影 %s  渲染距离 %d m  LOD %.1f px  SSAO %s  辉光 %s  SSR %s  雾 %s"
		% [GameSettings.value_text("shadow_quality", GameSettings.value("shadow_quality")),
			int(r["rd"]), float(r["lod"]),
			"开" if bool(GameSettings.value("ssao")) else "关",
			"开" if bool(GameSettings.value("glow")) else "关",
			"开" if bool(GameSettings.value("ssr")) else "关",
			"开" if bool(GameSettings.value("fog")) else "关"])


## 设置变了：画面相关的键统统走 `_apply_render`（其余设置由各自的系统自己 listen）。
func _on_setting_changed(key: String, _value: Variant) -> void:
	if key == "window_mode":
		RenderEnv.apply_window_mode()
	if key in GameSettings.RENDER_KEYS:
		_apply_render()


func _input(event: InputEvent) -> void:
	# ── F3：开发者模式开关（2026-11-11 补）──
	#
	# 和 `game.gd::_input()` 完全同一套做法：
	#   · 只在**按下**、且不是长按重复（`echo`）时响应；
	#   · `keycode` 和 `physical_keycode` 都判（有的键盘布局只填其中一个）；
	#   · **不要** `set_input_as_handled()` —— `player.gd` 的 `_input` 还要吃 F4/F5/F6，
	#     吃掉 F3 不影响它们，但保持和 `game.gd` 一致更安全。
	#
	# 本场景节点在 `next_level.tscn` 里是根节点 `NextLevel`，而 `Player` 是它的子节点，
	# 所以 `_input` 的调用顺序是 **父先于子** —— 和 `game.tscn` 那边一致。
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo:
			# ── F3：开启开发者模式（整局锁存，再按不关）+ 浮层显隐 ──
			if key.keycode == PERF_KEY or key.physical_keycode == PERF_KEY:
				_toggle_perf_overlay()
				DevMode.enable()
				print("[Dev] F3 → 开发者模式 = %s（整局保持）" % str(DevMode.is_on()))
				return
			# ── F7：自由摄像头（拍摄用；激活时它自己先吃掉 F7/Esc）──
			if key.keycode == KEY_F7 or key.physical_keycode == KEY_F7:
				if DevMode.is_on():
					_toggle_free_cam()
					get_viewport().set_input_as_handled()
				else:
					print("[Dev] F7：先按 F3 开开发者模式")
				return
			# ── F4/F5/F6：**回显**（2026-11-11 用户选 C 方案）──
			#
			# 用户报「第二场景仍然不能用 f456」，可探针实测三键逻辑都正常
			# （F5 能把三只 Boss 打到 health=0，F6 能把倍速 1.0→5.0）。
			# 既然代码没错，就要在**真机上**分清是「按键没到」还是「到了但看不见效果」。
			#
			# 所以这里对 F4/F5/F6 做三件事，一件都不省：
			#   ① 屏幕角落闪一行字，说明「按到了什么、开发者模式开没开」
			#      —— 不用翻日志，游戏里当场能看见；
			#   ② `print()` 一行带 `[Dev]` 前缀，日志里也能对；
			#   ③ **不吃事件**（不 `set_input_as_handled`），
			#      留给 `player.gd` 去执行真正的动作。
			#
			# ⚠️ 这段只做"回显"，不代替 `player.gd::_dev_key()` 干活 ——
			#    否则同一件事会被执行两次（比如 F5 打两遍伤害、F6 翻两次倍速）。
			if key.keycode == KEY_F4 or key.keycode == KEY_F5 or key.keycode == KEY_F6:
				var nm := "F4" if key.keycode == KEY_F4 \
					else ("F5" if key.keycode == KEY_F5 else "F6")
				var on := DevMode.is_on()
				_show_key_echo("%s 收到 · 开发者模式 %s" % [nm, "开" if on else "关（先按 F3）"])
				print("[Dev] %s 按键到达 next_level.gd（开发者模式=%s）" % [nm, str(on)])


## 自由摄像头开关（F7）：懒建，挂成最后一个子节点 —— `Node._input` 倒序派发，
## 放最后才能让它先吃掉 F7/Esc/F8（见 `scripts/free_camera.gd`）。
func _toggle_free_cam() -> void:
	if _free_cam == null or not is_instance_valid(_free_cam):
		var fc := FreeCamScript.new() as Camera3D
		fc.name = "FreeCam"
		add_child(fc)
		fc.call("setup", self)
		_free_cam = fc
	_free_cam.call("toggle")


## 屏幕右下角闪一行「按到了什么」（F4/F5/F6 回显，2026-11-11 用户选 C 方案）。
##
## 单独一个 `Label`，**不复用** `LevelUI/Message` —— 那条被关卡提示占着
## （「击破 N 个机关…」），混用会互相盖掉。
##
## 第一次调用时才建节点（懒建），之后只改文字 + 重置计时。
func _show_key_echo(text: String) -> void:
	if _echo == null:
		var layer := $LevelUI as CanvasLayer
		if layer == null:
			return
		var box := PanelContainer.new()
		box.name = "KeyEcho"
		# 右下角，避开血条（顶部）和 COST（右下偏上）
		box.anchor_left = 1.0
		box.anchor_right = 1.0
		box.anchor_top = 1.0
		box.anchor_bottom = 1.0
		box.offset_left = -420.0
		box.offset_right = -16.0
		box.offset_top = -70.0
		box.offset_bottom = -30.0
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0, 0, 0, 0.62)
		sb.set_corner_radius_all(4)
		sb.set_content_margin_all(6)
		box.add_theme_stylebox_override("panel", sb)
		layer.add_child(box)
		_echo = Label.new()
		_echo.name = "KeyEchoLabel"
		_echo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_echo.add_theme_font_size_override("font_size", 15)
		_echo.add_theme_color_override("font_color", Color(1.0, 0.95, 0.7))
		_echo.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		_echo.add_theme_constant_override("outline_size", 4)
		box.add_child(_echo)
	_echo.text = text
	_echo_t = ECHO_HOLD


func _tick_key_echo(delta: float) -> void:
	if _echo == null or _echo_t <= 0.0:
		return
	_echo_t -= delta
	if _echo_t <= 0.0:
		# 不销毁节点（下次还要用），只是淡出到不可见
		var p := _echo.get_parent() as CanvasItem
		if p != null:
			p.modulate.a = 0.0
	elif _echo_t < 0.6:
		var p2 := _echo.get_parent() as CanvasItem
		if p2 != null:
			p2.modulate.a = _echo_t / 0.6
	else:
		var p3 := _echo.get_parent() as CanvasItem
		if p3 != null:
			p3.modulate.a = 1.0


## F3 浮层：和 `game.gd::_toggle_perf_overlay()` 同一套（本场景独立一份，
## 因为两个场景互不引用、各自是根节点，共享组件反而要多一层依赖）。
func _toggle_perf_overlay() -> void:
	if _perf_layer == null:
		_build_perf_overlay()
	_perf_layer.visible = not _perf_layer.visible
	_perf_clock = 0.0
	_perf_dts.clear()
	if _perf_layer.visible:
		_update_perf_overlay()
	else:
		print("[NextLevel] F3 性能浮层：关")


func _build_perf_overlay() -> void:
	_perf_layer = CanvasLayer.new()
	_perf_layer.name = "PerfOverlay"
	_perf_layer.layer = 200
	_perf_layer.visible = false
	add_child(_perf_layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(16, 132)
	_perf_layer.add_child(panel)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.55)
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", sb)
	_perf_label = Label.new()
	_perf_label.add_theme_font_size_override("font_size", 14)
	_perf_label.add_theme_color_override("font_color", Color(1, 1, 1))
	_perf_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.92))
	_perf_label.add_theme_constant_override("outline_size", 4)
	panel.add_child(_perf_label)


func _tick_perf_overlay(delta: float) -> void:
	if _perf_layer == null or not _perf_layer.visible:
		return
	_perf_dts.append(delta * 1000.0)
	if _perf_dts.size() > PERF_WINDOW:
		_perf_dts.pop_front()
	_perf_phys_sum += float(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)) * 1000.0
	_perf_frames += 1
	var pf := Engine.get_physics_frames()
	if _perf_phys_frames > 0:
		_perf_steps += pf - _perf_phys_frames
	_perf_phys_frames = pf
	_perf_clock += delta
	if _perf_clock < PERF_REFRESH:
		return
	_perf_clock = 0.0
	_update_perf_overlay()


func _update_perf_overlay() -> void:
	if _perf_label == null:
		return
	var n := maxi(_perf_frames, 1)
	var phys := _perf_phys_sum / float(n)
	var steps := float(_perf_steps) / float(n)
	_perf_phys_sum = 0.0
	_perf_frames = 0
	_perf_steps = 0
	var dts := _perf_dts.duplicate()
	dts.sort()
	var p50 := 0.0
	var p99 := 0.0
	var mx := 0.0
	if not dts.is_empty():
		p50 = dts[dts.size() / 2]
		p99 = dts[mini(int(float(dts.size()) * 0.99), dts.size() - 1)]
		mx = dts[dts.size() - 1]
	var pos := Vector3.ZERO
	if _player != null:
		pos = _player.global_position
	var stat := "最近 %d 帧 p50 %5.1f / p99 %5.1f / max %5.1f ms" % [dts.size(), p50, p99, mx]
	if dts.is_empty():
		stat = "正在采样…（0.2 s 出数）"
	_perf_label.text = "\n".join([
		"F3 性能浮层（第二关）—— 再按一次关闭",
		"FPS %6.1f    %s" % [Engine.get_frames_per_second(), stat],
		"draw call %5d      图元 %9d" % [
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))],
		"显存 %7.0f MiB      物体 %6d" % [
			float(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)) / 1048576.0,
			int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))],
		"物理 %6.2f ms      物理步/帧 %4.2f（上限 %d）" % [
			phys, steps, Engine.max_physics_steps_per_frame],
		"位置 (%7.2f, %6.2f, %7.2f)" % [pos.x, pos.y, pos.z],
		"开发者模式 %s（F4 切场景 / F5 秒杀 / F6 加速）"
			% ("开" if DevMode.is_on() else "关"),
	])


func _ready() -> void:
	# 画面设置：先接上视口尺寸信号与设置监听，再走一次落地（和主场景同一套，
	# 真正的逻辑在 `scripts/render_env.gd`）。
	var vp := get_viewport()
	if not vp.size_changed.is_connected(_fit_render_scale):
		vp.size_changed.connect(_fit_render_scale)
	GameSettings.listen(_on_setting_changed)
	_fit_render_scale()

	var entry := SceneFlow.consume_entry()
	var gate := SceneFlow.find_gate(self, String(entry.get("gate", "")))
	var point: Vector3 = ($SpawnPoint as Node3D).global_position
	if gate != null:
		point = gate.call("arrival_point")
	_player.global_position = point
	_player.set("velocity", Vector3.ZERO)
	# 一个场景一个存档点：这一关的复活点就是入口（从门进来就是门前，直接跑就是 SpawnPoint）
	_player.set_respawn_point(point)
	if not _player.died.is_connected(_on_player_died):
		_player.died.connect(_on_player_died)
	_hud.bind(_player, _player.get_node("Weapon"))

	for c in get_children():
		if c is Target:
			_targets.append(c)
	_total = _targets.size()
	_left = _total
	for t in _targets:
		if not t.died.is_connected(_on_target_died):
			t.died.connect(_on_target_died)

	_pad_off = _pad.get_surface_override_material(0)
	_pad_on = _make_pad_on(_pad_off)
	if not _goal.body_entered.is_connected(_on_goal_body):
		_goal.body_entered.connect(_on_goal_body)
	if not _fall.body_entered.is_connected(_on_fall):
		_fall.body_entered.connect(_on_fall)
	# 场上的泼溅（长沙理工校园）挂到 HUD 的状态行：解码进度/就绪都看得见
	var splats: Array = []
	for c in get_children():
		if c.has_method("force_start") and c.has_method("is_ready"):
			splats.append(c)
	if not splats.is_empty() and _hud.has_method("bind_splats"):
		_hud.bind_splats(splats)

	# ── Boss 血条（2026-11-11 补）──
	#
	# ⚠️⚠️ 用户：「怎么没血条啊」（三只恐龙优香都在场上，但头顶/顶部一条都没有）。
	#
	# 病因和 F3 那个一模一样：**血条建在 `hud.gd::bind_bosses()` 里，
	# 但只有 `game.gd` 调过它** —— `next_level.gd` 从来没调，
	# 所以第二场景的三只 `TrexBossA/B/C` 就算活着也没人给它们建条。
	#
	# 这里照 `game.gd` 的同一套收：从 `bosses` 组（`boss.gd::_ready()` 里加的）
	# 里挑出**属于本场景**的（`is_ancestor_of`，防止把别处的也算进来），
	# 再交给 HUD 全量重绑。
	var bosses: Array = []
	for node in get_tree().get_nodes_in_group("bosses"):
		var b := node as Boss
		if b == null or not is_ancestor_of(b):
			continue
		bosses.append(b)
	if not bosses.is_empty() and _hud.has_method("bind_bosses"):
		_hud.bind_bosses(bosses)
		print("[ConstructivistLevel] Boss 血条：绑了 %d 位（%s）"
			% [bosses.size(), ", ".join(bosses.map(func(b): return String(b.name)))])

	# ── 终局钩子：全部霸王龙倒下 → 封锁 + 优香-恐怖（2026-11-13）──
	_trex_total = bosses.size() + Boss.defeated_scene_boss_count(
		scene_file_path, "TrexBoss")
	_trex_left = bosses.size()
	for b in bosses:
		if b != null and not b.died.is_connected(_on_boss_died):
			b.died.connect(_on_boss_died)
	print("[ConstructivistLevel] 终局监视：霸王龙 %d 只" % _trex_total)
	if _trex_left == 0 and _trex_total > 0:
		_final_started = true
		_begin_final_phase.call_deferred()

	_set_goal_open(false)
	_update_scoreboard()
	print("[ConstructivistLevel] 关卡就绪：靶子 %d 个，玩家落点 %s"
		% [_total, str(point.snappedf(0.01))])
	SceneFlow.report_memory("构成主义关卡就绪")


	_maybe_enable_campus_ggs()

func _make_pad_on(base: Material) -> Material:
	var m: StandardMaterial3D = (base as StandardMaterial3D).duplicate() \
		if base is StandardMaterial3D else StandardMaterial3D.new()
	m.albedo_color = Color(0.90, 0.16, 0.12)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.25, 0.16)
	m.emission_energy_multiplier = 2.6
	return m


func _on_target_died(_by: float) -> void:
	if _complete:
		return
	_left = maxi(_left - 1, 0)
	_update_scoreboard()
	if _left <= 0:
		_set_goal_open(true)
		_open_exit_door()
		Sfx.play("ui_open", -2.0)
		print("[ConstructivistLevel] 机关清空，终点解锁 + 北门开启")


## ── 终局（2026-11-13 用户）────────────────────────────────────────────────
## 「在打败三只霸王龙之后，围墙会上升锁住我们…然后最终 boss 优香-恐怖登场！」

## 某只霸王龙倒下。数到 0 就开演。
func _on_boss_died(_by: float) -> void:
	if _final_started:
		return
	_trex_left = maxi(_trex_left - 1, 0)
	var down := _trex_total - _trex_left
	print("[ConstructivistLevel] 霸王龙倒下 %d / %d（还剩 %d）" % [down, _trex_total, _trex_left])
	if _trex_left > 0:
		_show_message("霸王龙倒下 %d / %d" % [down, _trex_total], 2.5)
		return
	_final_started = true
	_begin_final_phase.call_deferred()


## 封锁 + 换天 + 最终 BOSS。中间留 1.4 s 让玩家反应一下，
## 别让"最后一只倒下"和"墙升起来"糊在同一帧。
func _begin_final_phase() -> void:
	_show_message("三只霸王龙全部倒下 —— 校园封锁启动", 4.0)
	Sfx.play("ui_open", -6.0)
	print("[ConstructivistLevel] 终局开始：封锁 + 换天 + 最终 BOSS")
	await get_tree().create_timer(1.4).timeout
	if not is_inside_tree():
		return
	var lock := ArenaLockScript.new() as Node3D
	if lock == null:
		push_error("[ConstructivistLevel] 封锁控制器建不出来")
		return
	add_child(lock)
	_arena_lock = lock
	lock.connect("boss_spawned", _on_final_boss_spawned)
	lock.connect("finished", _on_final_cleared)
	var env := get_node_or_null("WorldEnvironment") as WorldEnvironment
	var sun := get_node_or_null("Sun") as DirectionalLight3D
	lock.call("start", env, sun, _player, _arena_bounds())
	# 终局期间死在封锁区里，不该被送回大厅（要重新走进校园打第二遍）。
	# 存一个**刻意的**封锁区存档点：墙升起来那一刻玩家站的位置
	# （刚打完最后一只霸王龙，脚下是实地；跑着摔下去这种例外就不挪存档点）。
	var vel := Vector3.ZERO
	if _player != null:
		vel = _player.get("velocity")
	if _player != null and _player.has_method("set_respawn_point") and vel.length() < 6.0:
		_player.call("set_respawn_point", _player.global_position)
		print("[ConstructivistLevel] 终局存档点 → %s" % str(_player.global_position.snappedf(0.1)))


## 最终 BOSS 出来了：血条重绑到它身上（三只霸王龙已经死了，旧条不该还留着）。
func _on_final_boss_spawned(boss: Node3D) -> void:
	var b := boss as Boss
	if b == null:
		return
	_spawn_party(boss)
	if _hud != null and _hud.has_method("bind_bosses"):
		_hud.bind_bosses([b])
		if boss.has_signal("summon_spawned"):
			boss.connect("summon_spawned", _hud.add_summon)
		print("[ConstructivistLevel] Boss 血条 → 优香-恐怖")
	_show_message("优香-恐怖 登场", 5.0)
	# 打空第一条血 → 20 s 无敌 + 回血；这段时间枪打不动，必须**当场告诉玩家**，
	# 否则会被当成"卡了 / 打不中"。
	if boss.has_signal("revive_started"):
		boss.connect("revive_started", _on_final_boss_revive)
	if boss.has_signal("phase_changed"):
		boss.connect("phase_changed", _on_final_boss_phase)


## 血量打空后的复活演出（20 s 无敌）
func _on_final_boss_revive() -> void:
	_show_message("优香-恐怖 正在复苏 —— 20 秒内打不动她，但她照样会开火", 4.0)
	print("[ConstructivistLevel] 终局：BOSS 进入复活演出（20 s 无敌）")


## 二阶段开始（攻击 ×3、出招更快、受伤减半）
func _on_final_boss_phase(phase: int) -> void:
	if phase >= 2:
		_show_message("第二阶段 —— 她的攻击翻了三倍", 4.0)
		print("[ConstructivistLevel] 终局：BOSS 进入第二阶段")


## 优香-恐怖 倒下、封锁解除。
func _on_final_cleared() -> void:
	if _ending_started:
		return
	_ending_started = true
	print("[ConstructivistLevel] 终局完成：优香-恐怖 已被击破")
	# 先让 Boss 的 died 回调清掉召唤物与技能，再进入片尾。
	_play_ending.call_deferred()


func _play_ending() -> void:
	var ending := EndingPVScript.new()
	add_child(ending)
	ending.start(self)


## ── 主角团（用户 2026-11-14）──
## 「加强主角团，主角团就不要带优香了，小雪也不是打仗的暂时下线，诺亚不好打优香，下线」
## 所以终局到场的是：小桃 / 小绿 / 柚子 / 凯伊。
## 优香（BOSS 本人）、小雪（不打仗）、诺亚（对优香不好打）都不来。
## 每人除了枪还有**一个技能**（用户 2026-11-14：「加技能，攻击力不变」）：
## 小桃=三连榴弹、小绿=狙击、柚子=霰弹扫射、凯伊=轨道炮。见 companion_gun.gd。
const PARTY := [
	{"name": "小桃", "model": "res://models/companions/Momoi.glb",
		"slot": Vector3(-2.6, 0.0, 1.6), "skill": CompanionGun.Skill.GRENADE,
		"color": Color(1.0, 0.62, 0.78), "width": 0.014},
	{"name": "小绿", "model": "res://models/companions/Midori.glb",
		"slot": Vector3(2.6, 0.0, 1.6), "skill": CompanionGun.Skill.SNIPE,
		"color": Color(0.45, 1.0, 0.78), "width": 0.016},
	{"name": "柚子", "model": "res://models/companions/Yuzu.glb",
		"slot": Vector3(-3.6, 0.0, -1.8), "skill": CompanionGun.Skill.SHRED,
		"color": Color(1.0, 0.82, 0.45), "width": 0.012},
	{"name": "凯伊", "model": "res://models/companions/Kei_ext.glb",
		"slot": Vector3(3.6, 0.0, -1.8), "skill": CompanionGun.Skill.RAIL,
		"color": Color(0.72, 0.4, 1.0), "width": 0.03},
]

var _party: Array[Node3D] = []


## 终局开场把主角团叫过来（`companion.gd` 自带枪，会自己打 `bosses` 组）
func _spawn_party(boss: Node3D) -> void:
	if _player == null or _party.size() > 0:
		return
	_remove_workshop_kei()
	var ps := load("res://scenes/companion.tscn") as PackedScene
	if ps == null:
		push_warning("[ConstructivistLevel] 找不到 companion.tscn，主角团没来")
		return
	var i := 0
	for spec in PARTY:
		var c := ps.instantiate() as Node3D
		if c == null:
			continue
		c.name = "Party%d" % i
		c.set("display_name", String(spec["name"]))
		c.set("model_path", String(spec["model"]))
		c.set("slot", spec["slot"])
		var gun := c.get_node_or_null("Gun")
		if gun != null:
			gun.set("skill", int(spec["skill"]))
			gun.set("tracer_color", spec["color"])
			gun.set("tracer_width", float(spec["width"]))
		add_child(c)
		var off: Vector3 = spec["slot"]
		var at := _player.global_position + off
		at.y = _player.global_position.y + 0.1
		c.global_position = at
		c.call("start_combat", boss, i)
		at = c.global_position
		Vfx.ring(self, at + Vector3.UP * 0.1, Color(0.45, 0.75, 1.0, 0.9), 5.0, 0.5)
		Vfx.burst(self, at + Vector3.UP * 1.0, Color(0.45, 0.75, 1.0), 24, 1.2,
			10.0, 0.45, -2.0)
		_party.append(c)
		i += 1
	if i > 0:
		_show_message("队友赶到 —— 一起上", 3.5)
		print("[ConstructivistLevel] 主角团到场：%d 人（小桃/小绿/柚子/凯伊）" % i)


## 校园围墙的 footprint（= 用户建的那圈墙），给封锁罩用。
##
## 实测（`_probe_campuswall.gd`）：`CampusCollision` 是一个 `Node3D` 包着一个
## `StaticBody3D`，body 里只有一个 18 万面的 `ConcavePolygonShape3D`，
## 世界包围盒 **573.17 × 53.68 × 483.39**（x ±287、z −558 ~ −75）。
## 所以从**形状顶点**量；量不出来再退到 `CampusFloor` 那块大板的 x/z。
func _arena_bounds() -> AABB:
	var plate := _plate_aabb()
	var cc := get_node_or_null("CampusCollision")
	if cc != null:
		var b := _collision_aabb(cc)
		if b.size.x > 10.0 and b.size.z > 10.0:
			# ⚠️ 2026-11-14：碰撞换成 GDGS 分块网格后，每块都比 96 m 格子外扩几米
			#    （点云 3σ + outdoor 填充 + 网格对齐），量出来会变成 624×552，
			#    把封锁墙推到校园扫描范围外 20~45 m。这里**夹到 CampusFloor 平板的
			#    footprint**（= 校园真正可走的内容范围），保持原来的场地大小。
			if plate.size.x > 10.0 and plate.size.z > 10.0:
				var clamped := b.intersection(plate)
				if clamped.size.x > 10.0 and clamped.size.z > 10.0:
					b = clamped
			print("[ConstructivistLevel] 校园范围（碰撞网格，已夹到平板 footprint）%s"
				% str(b.size.snappedf(0.01)))
			return b
	if plate.size.x > 10.0 and plate.size.z > 10.0:
		print("[ConstructivistLevel] 校园范围（地面板兜底）%s" % str(plate.size.snappedf(0.01)))
		return plate
	push_warning("[ConstructivistLevel] 量不出校园范围，用写死的兜底值")
	return AABB(Vector3(-287.8, -1.0, -558.4), Vector3(575.6, 60.0, 483.4))


## CampusFloor 碰撞板的 x/z footprint（顶面 -0.02）
func _plate_aabb() -> AABB:
	var fl := get_node_or_null("CampusFloor/Collision") as CollisionShape3D
	if fl != null and fl.shape is BoxShape3D:
		var s := (fl.shape as BoxShape3D).size
		var c := fl.global_position
		return AABB(Vector3(c.x - s.x * 0.5, -1.0, c.z - s.z * 0.5),
			Vector3(s.x, 60.0, s.z))
	return AABB()


## 把一个节点（含子孙）里所有碰撞形状的顶点并成世界 AABB。
## ⚠️ 18 万个面逐个变换太慢；抽样（每 13 个面取 1 个）量包围盒完全够，
##    误差是"极值面可能被跳过"，几百米尺度上最多差几米。
func _collision_aabb(from: Node) -> AABB:
	var out := AABB()
	var seen := false
	var stack: Array[Node] = [from]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		if c is CollisionShape3D:
			var cs := c as CollisionShape3D
			var sh := cs.shape
			if sh is ConcavePolygonShape3D:
				var faces := (sh as ConcavePolygonShape3D).get_faces()
				if not faces.is_empty():
					var xf := cs.global_transform
					var b := AABB(xf * faces[0], Vector3.ZERO)
					var i := 0
					while i < faces.size():
						b = b.expand(xf * faces[i])
						i += 13
					out = b if not seen else out.merge(b)
					seen = true
			elif sh is BoxShape3D:
				var bs := (sh as BoxShape3D).size
				var b2: AABB = cs.global_transform * AABB(-bs * 0.5, bs)
				out = b2 if not seen else out.merge(b2)
				seen = true
		for ch in c.get_children():
			stack.append(ch)
	return out


func _set_goal_open(on: bool) -> void:	# 这个函数可能在 `died` 信号的物理刷新里被调，直接改 monitoring 会被引擎拒绝
	_goal.set_deferred("monitoring", on)
	_goal_light.light_energy = 2.6 if on else 0.6
	_pad.set_surface_override_material(0, _pad_on if on else _pad_off)


func _on_goal_body(body: Node3D) -> void:
	if _complete or _left > 0:
		return
	if body == null or not body.is_in_group("player"):
		return
	_complete = true
	_goal.set_deferred("monitoring", false)
	_goal_light.light_energy = 4.5
	_show_message("关卡完成 · 蒙德里安大楼", 8.0)
	Sfx.play("ui_open")
	print("[ConstructivistLevel] 关卡完成（靶子 %d/%d）" % [_total - _left, _total])


## 掉出广场（校园泼溅没有碰撞，掉下去就是无底洞）→ 送回大厅出生点。
func _on_fall(body: Node3D) -> void:
	if body == null or not body.is_in_group("player"):
		return
	_player.global_position = ($SpawnPoint as Node3D).global_position
	_player.set("velocity", Vector3.ZERO)
	_show_message("掉出广场 —— 已送回大厅", 2.5)
	print("[ConstructivistLevel] 玩家掉出广场，已送回出生点")


## 被击倒后由玩家自己等待 5 秒原地复活，关卡只负责提示。
func _on_player_died() -> void:
	_show_message("被击倒 —— 5 秒后原地复活", 5.0)
	print("[ConstructivistLevel] 玩家倒下，5 秒后原地复活")


## 北门下沉（动画 1.8 s），把碰撞一起沉到地板下面。
func _open_exit_door() -> void:
	if _door_open or _door == null:
		return
	_door_open = true
	var tw := create_tween()
	tw.tween_property(_door, "position:y", -3.3, 1.8) 		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	print("[ConstructivistLevel] 北门下沉")


func _process(delta: float) -> void:
	_update_workshop_kei()
	_update_campus_visibility()
	_tick_perf_overlay(delta)
	_tick_key_echo(delta)


func _update_workshop_kei() -> void:
	if _workshop_kei_departed:
		_remove_workshop_kei()
		return
	if not MechState.carrier_unlocked():
		return
	if not is_instance_valid(_player):
		return
	var local_pos := to_local(_player.global_position)
	if absf(local_pos.x) > 15.0 or absf(local_pos.z) > 10.0:
		_remove_workshop_kei()


func _remove_workshop_kei() -> void:
	_workshop_kei_departed = true
	var kei := get_node_or_null("Kei")
	if is_instance_valid(kei):
		kei.queue_free()


## 校园泼溅的可见性闸门：
##   · 还没加载完 → 不动（保持隐藏）
##   · 玩家还在大厅里 → **藏起来**（墙本来就挡着，没必要为它付每帧 500 ms）
##   · 出了大厅 → 一律显示
##
## ⚠️ 以前还有一条「朝着校园那半边才显示」的朝向判断，结果是玩家在广场上
##    一转身校园整片消失、只剩近乎全黑的背景色，看起来就像「突然没光照了」
##    （用户 2026-10-28 报）。朝向判断已删：宁可多付渲染成本，也不能让场景
##    在玩家转视角时凭空消失。
func _update_campus_visibility() -> void:
	if campus_ggs_mode:
		# GGS 模式：校园由 campus_ggs.gd 画，GDGS 那份泼溅必须一直藏着，
		# 否则两套渲染器同时用 RenderingDevice，管线会打架（实测掉到 23 fps + 刷错误）
		if is_instance_valid(_campus) and bool(_campus.call("is_ready")):
			var ggs_node := _campus.get("splat_node") as Node3D
			if ggs_node != null and ggs_node.visible:
				ggs_node.visible = false
		return
	if _campus == null or _player == null:
		return
	if not _campus.has_method("is_ready") or not bool(_campus.call("is_ready")):
		if not _campus_requested and (_player.global_position.z <= CAMPUS_APPROACH_Z or _player.global_position.y > 15.0):
			_campus_requested = true
			_campus.call("start")
		return
	var node := _campus.get("splat_node") as Node3D
	if node == null:
		return
	var pos := _player.global_position
	var want: bool = not (_campus.get("hide_inside_aabb") as AABB).has_point(pos)
	if want != _campus_shown or node.visible != want:
		_campus_shown = want
		node.visible = want
		print("[ConstructivistLevel] 校园泼溅 %s" % ("显示" if want else "隐藏（大厅里）"))


func _update_scoreboard() -> void:
	_score.text = "机关 %d / %d" % [_left, _total]


## 给场景里的门（`scene_gate.gd`）在 HUD 上显示一行提示。
##
## ⚠️ 为什么需要它：2026-11-02 用户要求「浮空字去掉」，`scene_gate.gd` 于是把门上的
##    `Title` / `Prompt` 两个 Label3D 全设成 invisible —— 结果**门上没有任何按键提示**，
##    用户 2026-11-08 直接找不到回第一场景的门（本喵查日志才发现）。
##    这里把那句提示挪到 HUD 的 `Message` 标签上：不违反「不要浮在场景里的字」，
##    而且看得到。只在第一次走近时弹一次，4 秒后淡出（复用 `_show_message`）。
func show_gate_hint(text: String) -> void:
	if text != "":
		_show_message(text, 4.0)


func _show_message(text: String, seconds: float) -> void:
	if _msg_tween != null and _msg_tween.is_valid():
		_msg_tween.kill()
	_message.text = text
	_message.visible = true
	_message.modulate = Color(1, 1, 1, 1)
	if seconds > 0.0:
		_msg_tween = create_tween()
		_msg_tween.tween_interval(seconds)
		_msg_tween.tween_property(_message, "modulate:a", 0.0, 0.8)
		_msg_tween.tween_callback(_hide_message)


func _hide_message() -> void:
	_message.visible = false


## 校园渲染：**默认走 GDGS（Compute）全量点**。
##
## ── 2026-11-11 重大转向：从 GGS 改回 GDGS ──
##
## 用户点破了本喵一直搞错的一件事：
##   「校园改回 gdgs,raster 这么快,原来是把点全部砍掉了,也不要 lod 了」
##
## 当年（2026-10-28）拿来对比的那组 fps 根本**不可比**：
##     Compute  3.2 fps  ← **全量 615 万点**全画
##     Raster  50.1 fps  ← 只画 3×3 窗口内约 120 万点 + 粗层（q4，153 万点铺满全场）
## GGS 的「快」是**砍点换来的**：窗口外的点一个都不画，远处靠 1/4 抽稀的粗层顶。
## 于是画面稀疏、远近不一致、还容易出白屏 —— 那些都是"省点"的代价，不是画质调参能救的。
##
## 现在：**GDGS 全量**，不切窗口、不用粗层 LOD。一次解码 6,144,827 点全在显存里。
##
## 代价（实测，如实说）：
##   · 首次解码约 **115 s**（有 `.gdgsrt` 缓存时约 0.5 s；缓存 1.5 GB 在 exe 旁边 `_cache/splat/`）
##   · 显存约 **2.9 GB**（615 万点 × 240 B ≈ 1.47 GB，GDGS 还要一份合并缓冲）
##   · 8 GB 的 4060 Laptop 上要留意和画室 609 同时加载
##
## 开关：
##   `-- --ggs-campus=on`   改用旧的 GGS 分块窗口（快，但砍点）
##   `-- --campus-splat=off` 完全不画校园泼溅（只留实体网格）
var campus_ggs_mode := false


## 校园泼溅总开关。默认开启，由 Campus 的流式适配器选择渲染器。
var campus_splat_enabled := true


func _wants_campus_splat() -> bool:
	for a in OS.get_cmdline_user_args():
		if a == "--campus-splat=off" or a == "--no-campus-splat":
			return false
		if a == "--ggs-campus=on" or a == "--campus-splat=on":
			return true
	return campus_splat_enabled


## 要不要用 GGS（分块窗口）那套。默认 **false** = 走 GDGS 全量点。
func _wants_campus_ggs() -> bool:
	for a in OS.get_cmdline_user_args():
		if a == "--ggs-campus=on":
			return true
		if a == "--ggs-campus=off" or a == "--no-ggs-campus":
			return false
	return false


func _maybe_enable_campus_ggs() -> void:
	var want := _wants_campus_splat()
	# GDGS 那份（`Campus` 节点）：不画就整棵放掉，省显存也省那 115 s 解码
	if not want and is_instance_valid(_campus):
		_campus.queue_free()
		_campus = null
		print("[NextLevel] 校园泼溅已关闭（只留实体网格）")
		return
	if not want:
		return
	# 走 GGS 才挂 `CampusGGS`，并把 GDGS 那份藏起来/放掉（`campus_ggs.gd` 自己会处理）
	if not _wants_campus_ggs():
		var renderer := "gdgs_direct"
		if is_instance_valid(_campus) and _campus.has_method("debug_state"):
			renderer = str(_campus.call("debug_state").get("renderer", renderer))
		print("[NextLevel] 校园泼溅：", renderer)
		return
	for a in OS.get_cmdline_user_args():
		if a == "--ggs-campus=off" or a == "--no-ggs-campus":
			return
	campus_ggs_mode = true
	var ggs = load("res://scripts/campus_ggs.gd").new()
	ggs.name = "CampusGGS"
	add_child(ggs)

class_name GameSettings
extends RefCounted
## 全局设置：存值 + 落盘（`user://settings.cfg`）+ 变更广播。
##
## ⚠️ **为什么是纯静态类，而不是 autoload**（这一条是踩出来的）：
##    自检是用 `godot --script res://scripts/_verify_xxx.gd` 跑的，而在**这个模式下
##    autoload 的名字并不是编译期可见的全局标识符** —— 只要产品脚本里写了
##    `GameSettings.value(...)`，`--script` 就会
##        `Compile Error: Identifier not found: GameSettings`
##    于是 `player.gd` 整份编译失败、Player 退化成裸 `CharacterBody3D`，
##    所有自检跟着崩（正常启动反而没事，所以只有自检中招）。
##    改成 `class_name` + 全静态成员后，**两种启动方式都能编译**。
##    代价：静态类**不能声明 `signal`**，广播改用静态回调表（见 `listen()`）。
##
## ⚠️ 加一条新设置要动三处：
##   1. `DEFAULTS`（默认值）——**这里是唯一的真相来源**，「恢复默认」就是重铺这张表
##   2. `RANGES`（滑块范围）——只有数值型才需要；不写就当布尔开关处理
##   3. **要用它的那个系统**里的 `_apply_settings()` + 对 `listen()` 的注册

const PATH := "user://settings.cfg"
const SECTION := "settings"

## ── 渲染距离的梯子 ──
## 用户的原话：「滑块到线段上任意一处，后方数字是 100m~1000m 的无极调节，
## 但实际上分段的：100m, 200m, 300m, 以此类推」。
## 所以：滑块 min/max/step = 100 / 1000 / 1（连续），生效值 = 对 100 取整。
const RD_MIN := 100.0
const RD_MAX := 1000.0
const RD_STEP := 100.0

# Internal overrides for combat tests. The game always starts with both enabled.
const COMBAT_TEST_DEFAULTS := {"companion_fire": true, "boss_attack": true}

const DEFAULTS := {
	"mouse_sensitivity": 0.0022,
	"fov": 62.0,
	"master_volume": 1.0,
	# ── 画面：2026-10-20 用户要求 **不再用「一档画质全包」** ──
	# 「画质不要这样子调，要单独调帧率、单独调分辨率、单独调抗锯齿之类的。」
	# 于是原来的 `render_quality`（极致/高/中/低/省电，一档同时改缩放+SSAO+辉光+限帧）
	# 被拆成下面这些**各自独立**的旋钮，互不覆盖。
	"resolution_scale": 1.0,
	"fps_limit": 120.0,
	"vsync": true,
	"aa_mode": 0.0,
	"shadow_quality": 1.0,
	"ssao": false,
	"glow": false,
	"ssr": false,
	"fog": false,
	# ── 渲染距离（2026-10-22 用户计划第 2 条，参考 Minecraft）──
	# 「渲染距离以外的物体、生物不加载（假如该物体或生物一部分包含在渲染距离内也需加载）」
	# 界面上的滑块是**连续**的（1 m 一格，肉眼看就是无极），但生效值**按 100 m 分段**
	# （100 / 200 / … / 1000），取整只发生在 `render_distance()` 一处。
	"render_distance": 100.0,
	# ── 全局 LOD 距离（2026-11-06）──
	# 用户：「由于会加入大量资产，现在设置需要可以主动调节 lod 全局距离」。
	#
	# 走 `Viewport.mesh_lod_threshold`（实测 4.7 有这个属性、运行时能改并立即回读），
	# 单位是**像素**：物体在屏幕上投影高度小于这个值就切到下一级 LOD。
	#   ↑ 调大 = 更早切低模 = 省性能、远处糊
	#   ↓ 调小 = 更晚切低模 = 画质好、耗性能
	# 引擎默认 1.0（`rendering/mesh_lod/lod_change/threshold_pixels`）。
	#
	# ⚠️ 只对有 LOD 的模型有效。全项目 39 个 glb 里 38 个是 `meshes/generate_lods=true`，
	#    只有 `Arisu.glb` 关着 —— 那个模型不受这个滑块影响。
	"lod_threshold_px": 8.0,
	# ── 一天有多长（时间系统，2026-11-04）──
	# 游戏内 1 天 = 现实多少分钟。**0 = 时间不流动**（太阳钉在 8:00）。
	# `scripts/time_of_day.gd` 每帧读这个值，滑完立刻生效，不用重启。
	"day_minutes": 24.0,
	"window_mode": "maximized",
	# ── 泼溅显存：离开泼溅场地就卸载、回去再重载（2026-11-06，2026-11-11 扩到校园）──
	# 用户原话：「只在609内部开，出去直接释放显存，设置可以开关这个选项，
	#           默认关闭，如果打开就是显存很友好，但是每次进入609要加载」。
	#
	# 关：泼溅一旦载入就**常驻**，出门只是 `visible = false`，GPU 缓冲一直占着。
	#   好处是回去立刻就有画面。
	# 开：走出场地范围就**真的把节点释放掉**（GDGS 注册表会跟着
	#   `cleanup_all()` 还掉全部 GPU 缓冲），回到范围内再后台重解码。
	#   ⚠️ 2026-11-11 用户要求**默认开启**：「跨出门框就释放，进门再开」。
	#      判据是墙碰撞盒内沿（`splat_scene.gd::_remember_room_xz`），零延迟触发。
	#
	# ── 实测（2026-11-11 `_probe_vram_release.gd` / `_probe_vram.gd`）──
	#   画室609：门里侧 z=−6.0 仍算房内；跨到 z=−7.2 就释放，0.28 s 内掉 1333 MiB。
	#   **校园**（2026-11-11 起也吃这个开关，因为第二关主要就是校园）：
	#     在场内 VRAM 3377 MB → 走回大厅 **504 MB**，**省 2872.9 MB（85.1%）**，
	#     2 帧内完成；走回校园 **3.9 s** 重新加载好
	#     （"复用内存里的展开结果"，跳过真解码）。
	#     同样省下的量，和「切场景 + `release_gpu()`」实测是同一个数字
	#     （504.3 vs 506.1 MB，差 1.8 MB 噪声）—— 所以离开学校就够了，
	#     不需要每次都换场景来清显存。
	#   ⚠️ 反过来也成立：**站在校园里那 3.0 GB 必须占着**。
	#     消费级 8 GB 卡（实测 4060 Laptop）上它已经吃得很紧，
	#     这时再同时加载画室609（+1.3 GB）会爆。
	# ⚠️ 这是**唯一的**「泼溅相关」设置，且**不改变任何渲染参数** ——
	#    它的效果只是「有没有」，不是「好不好看」。
	"splat_unload_outside": true,
	# ── 准星（2026-10-22 用户：颜色 / 双色渐变 / 粗细 / 每个部件的透明度 都要能调）──
	# ⚠️ 三个尺寸单位都是**物理像素**（不是逻辑 px）：HUD 会按 `crosshair_scale()`
	#    换算成逻辑坐标再摆，见 `hud.gd::_layout_crosshair` 那两大段注释。
	# ⚠️ 两个 alpha 是**乘在颜色自带的 alpha 上**的（`crosshair_color*.a × 部件 alpha`），
	#    所以颜色选纯白、只动这两个滑块，就是纯粹的「这个部件有多透」。
	"crosshair_color": Color(1.0, 1.0, 1.0, 1.0),
	"crosshair_color2": Color(0.35, 0.85, 1.0, 1.0),
	"crosshair_gradient": false,
	"crosshair_dot_px": 3.0,
	"crosshair_thick_px": 3.0,
	"crosshair_arm_px": 8.0,
	"crosshair_dot_alpha": 0.95,
	"crosshair_arm_alpha": 0.75,
}

## 数值型设置的 [最小值, 最大值, 步长]
const RANGES := {
	"mouse_sensitivity": [0.0005, 0.0060, 0.0001],
	"fov": [50.0, 90.0, 1.0],
	"master_volume": [0.0, 1.0, 0.05],
	# ── 画面（2026-10-20 晚）──
	# 用户：「帧率上限要那种滑块调节」「3d 渲染缩放也要滑块调节」「抗锯齿、阴影质量
	# 也要滑块调节」。所以这四个从**分段按钮**改成滑块 —— 滑块按数值存，
	# 离散的那两个（AA / 阴影）用**整数档位**当值，界面显示人话名字。
	"resolution_scale": [0.50, 1.00, 0.05],
	"fps_limit": [0.0, 240.0, 5.0],       # 0 = 不限帧；支持 165 Hz 屏幕对应的上限
	"aa_mode": [0.0, 5.0, 1.0],           # 0 关 / 1 FXAA / 2 MSAA2× / 3 4× / 4 8× / 5 TAA
	"shadow_quality": [0.0, 3.0, 1.0],    # 0 关 / 1 低 / 2 中 / 3 高
	# 渲染距离：滑块 100~1000 m，步长 1 m（**故意不设成 100** —— 那会变成
	# 「只能停在 10 个刻度上」，用户要的是「能滑到任意一处，数字跳档」）
	"render_distance": [RD_MIN, RD_MAX, 1.0],
	# 全局 LOD 阈值（像素高度）。1 = 引擎默认。
	# 0 会让所有 LOD 立刻切到最低级（等于关掉 LOD），所以下限给 0.1；
	# 上限 8 —— 再大就什么都变糊了。
	"lod_threshold_px": [0.1, 8.0, 0.1],
	# 一天长度：0（不变）~ 120 分钟，1 分钟一格
	"day_minutes": [0.0, 120.0, 1.0],
	# ── 准星（单位：物理像素）──
	"crosshair_dot_px": [1.0, 15.0, 1.0],
	"crosshair_thick_px": [1.0, 10.0, 1.0],
	"crosshair_arm_px": [2.0, 24.0, 1.0],
	"crosshair_dot_alpha": [0.0, 1.0, 0.05],
	"crosshair_arm_alpha": [0.0, 1.0, 0.05],
}

## 抗锯齿 / 阴影的档位名字（滑块取整数值，界面显示这些）
const AA_NAMES := ["关", "FXAA", "MSAA 2×", "MSAA 4×", "MSAA 8×", "TAA"]
const SHADOW_NAMES := ["关", "低", "中", "高"]
## 旧版本的代号（2026-10-20 之前这两个是字符串选项）。**次序和上面两张表一一对应**，
## 读旧存档时按 `find()` 换算成新档位，别让人一升级抗锯齿就被重置成「关」。
const AA_OLD := ["off", "fxaa", "msaa2", "msaa4", "msaa8", "taa"]
const SHADOW_OLD := ["off", "low", "medium", "high"]

## ── 画面各旋钮的取值 ──
##
## 为什么拆开：GPU 占用几乎只由「每帧画多少像素」决定，而像素数 = 分辨率缩放 ×
## 抗锯齿的采样倍数 × 阴影图。以前它们被绑成一个「画质档位」，想单独把 MSAA 关掉
## 降发热就必须连缩放一起掉；用户明确说不要这样。
##
## 每个键都**独立**落盘、独立生效（`game.gd::_apply_render` 里一个个读）。
const WINDOW_CHOICES := ["windowed", "maximized", "fullscreen"]

## 离散型设置：值只能取列表里的那些。设置界面据此画**分段按钮**而不是滑块/开关。
##
## ⚠️ 2026-10-20 晚只剩「窗口模式」是离散的 —— 用户要求把帧率 / 缩放 / 抗锯齿 /
##    阴影都改成滑块，所以那四个搬进了 `RANGES`。
##    另外 **`exclusive`（独占全屏）被删掉了**：切过去之后窗口会卡在全屏坐标系里，
##    再选「窗口」只得到黑边包围的一小块画面（用户截图就是这个）。全屏只留
##    引擎的 `WINDOW_MODE_FULLSCREEN`，切回窗口时 `game.gd` 还会**显式重设尺寸并居中**。
const CHOICES := {
	"window_mode": WINDOW_CHOICES,
}

## 设置界面里显示的名字
const LABELS := {
	"mouse_sensitivity": "鼠标灵敏度",
	"fov": "视野 FOV",
	"master_volume": "主音量",
	"resolution_scale": "3D 渲染缩放",
	"fps_limit": "帧率上限",
	"vsync": "垂直同步",
	"aa_mode": "抗锯齿",
	"shadow_quality": "阴影质量",
	"ssao": "环境光遮蔽 SSAO",
	"glow": "辉光",
	"ssr": "屏幕空间反射 SSR",
	"fog": "雾",
	"render_distance": "渲染距离",
	"lod_threshold_px": "LOD 切换阈值 (px，越大越省性能)",
	"day_minutes": "一天长度 (分钟，0=不变)",
	"window_mode": "窗口模式",
	"splat_unload_outside": "出画室609 / 校园 就释放泼溅显存（回去要重新加载）",
	"crosshair_color": "准星颜色",
	"crosshair_color2": "渐变第二色",
	"crosshair_gradient": "双色渐变",
	"crosshair_dot_px": "中心点大小 (px)",
	"crosshair_thick_px": "准星粗细 (px)",
	"crosshair_arm_px": "准星臂长 (px)",
	"crosshair_dot_alpha": "中心点透明度",
	"crosshair_arm_alpha": "十字臂透明度",
}

## 「画面」分组：设置界面在这些键之前插一个小标题
const RENDER_KEYS := ["resolution_scale", "fps_limit", "vsync", "aa_mode",
	"shadow_quality", "ssao", "glow", "ssr", "fog", "render_distance",
	"lod_threshold_px", "day_minutes", "window_mode", "splat_unload_outside"]

## 「准星」分组：同上，第一个键之前插小标题「准星」。
## ⚠️ 顺序就是设置界面里的顺序，DEFAULTS 里也按这个顺序排过一遍 —— 两处别走散。
const CROSSHAIR_KEYS := ["crosshair_color", "crosshair_color2", "crosshair_gradient",
	"crosshair_dot_px", "crosshair_thick_px", "crosshair_arm_px",
	"crosshair_dot_alpha", "crosshair_arm_alpha"]

## 「颜色型」设置。**必须显式列表**，不能靠 `value is Color` 去猜：
## 读盘失败时 `value()` 会回落到 DEFAULTS，类型是对的；但 `_coerce()` 之前
## 拿到的可能是字符串，界面按类型分支会在那一瞬间把颜色画成开关。
const COLOR_KEYS := ["crosshair_color", "crosshair_color2"]

static var _values := {}
static var _loaded := false
static var _listeners: Array[Callable] = []


## 注册变更回调（静态类没有 `signal`，这是它的替代品）。
## 回调签名：`func(key: String, value: Variant) -> void`
static func listen(cb: Callable) -> void:
	if not _listeners.has(cb):
		_listeners.append(cb)


static func unlisten(cb: Callable) -> void:
	_listeners.erase(cb)


static func value(key: String, fallback: Variant = null) -> Variant:
	_ensure()
	if _values.has(key):
		return _values[key]
	if DEFAULTS.has(key):
		return DEFAULTS[key]
	return COMBAT_TEST_DEFAULTS.get(key, fallback)


static func set_value(key: String, v: Variant) -> void:
	_ensure()
	# Developer mode and combat test overrides are session-only.
	if key == "dev_mode" or COMBAT_TEST_DEFAULTS.has(key):
		if value(key) == v:
			return
		_values[key] = v
		_emit(key, v)
		return
	if not DEFAULTS.has(key):
		push_warning("[GameSettings] 未知设置项：%s" % key)
		return
	if RANGES.has(key):
		# 滑块直接给 float：先夹到范围里、再对齐步长（防止浮点误差让 `value` 越界）
		var sp: Array = RANGES[key]
		var step := float(sp[2])
		v = clampf(float(v), float(sp[0]), float(sp[1]))
		if step > 0.0:
			v = snappedf(v, step)
	elif CHOICES.has(key) and not (v in CHOICES[key]):
		push_warning("[GameSettings] %s 不接受「%s」，可选：%s" % [key, str(v), str(CHOICES[key])])
		return
	if _values.get(key) == v:
		return
	_values[key] = v
	if key == "master_volume":
		_apply_audio()
	_save()
	_emit(key, v)


## 「恢复默认」：把 DEFAULTS 整张表重铺一遍（逐项走 set_value，所以每一项都会广播）
static func reset_all() -> void:
	for key in DEFAULTS.keys():
		set_value(key, DEFAULTS[key])


## 数值型的 [min, max, step]；布尔型返回空数组（调用方据此决定用滑块还是开关）
static func spec(key: String) -> Array:
	return RANGES.get(key, [])


static func is_numeric(key: String) -> bool:
	return RANGES.has(key)


## 离散型（画质档位这类）—— 取值必须来自 `choices(key)`
static func is_choice(key: String) -> bool:
	return CHOICES.has(key)


## 颜色型（界面给 ColorPickerButton，不是开关）
static func is_color(key: String) -> bool:
	return key in COLOR_KEYS


static func choices(key: String) -> Array:
	return CHOICES.get(key, [])


## 离散型的显示名（内部值是代号，界面上要写人话）
static func choice_label(key: String, v: Variant) -> String:
	var s := str(v)
	match key:
		"window_mode":
			return {"windowed": "窗口", "maximized": "最大化",
				"fullscreen": "全屏"}.get(s, s)
	return s


## 右侧那列「当前值」的人话。数值型（滑块）和离散型都走这里，
## 免得设置界面里再抄一份格式化代码（`settings_menu.gd::_format` 直接转调）。
static func value_text(key: String, v: Variant) -> String:
	match key:
		"mouse_sensitivity":
			return "%.4f" % float(v)
		"master_volume":
			return "%d%%" % int(round(float(v) * 100.0))
		"fov":
			return "%d" % int(round(float(v)))
		"resolution_scale":
			return "%.2f×" % float(v)
		"fps_limit":
			return "不限" if float(v) <= 0.0 else "%d fps" % int(round(float(v)))
		"aa_mode":
			return AA_NAMES[clampi(int(round(float(v))), 0, AA_NAMES.size() - 1)]
		"shadow_quality":
			return SHADOW_NAMES[clampi(int(round(float(v))), 0, SHADOW_NAMES.size() - 1)]
		"render_distance":
			# 显示的是**生效值**（分段后的），不是滑块的连续位置 —— 否则用户会看到
			# 「437 m」却感觉不到任何变化（100 m 一档，437 和 400 是同一个东西）。
			return "%d m" % int(round(snappedf(clampf(float(v), RD_MIN, RD_MAX), RD_STEP)))
		"lod_threshold_px":
			# 1.0 是引擎默认，标出来；其余直接给数值，好对照
			var t := float(v)
			if is_equal_approx(t, 1.0):
				return "%.1f px（默认）" % t
			return "%.1f px" % t
		"crosshair_dot_px", "crosshair_thick_px", "crosshair_arm_px":
			return "%d px" % int(round(float(v)))
		"crosshair_dot_alpha", "crosshair_arm_alpha":
			return "%d%%" % int(round(float(v) * 100.0))
	if v is Color:
		return "#" + (v as Color).to_html(false).to_upper()
	if v is bool:
		return "开" if bool(v) else "关"
	if CHOICES.has(key):
		return choice_label(key, v)
	return str(v)


## 生效的渲染距离（米，**已按 100 m 分段**）。
## 存的值是滑块的连续位置，用的时候一律走这里 —— 摄像机 `far`、裁切判据、
## HUD/日志、界面右侧的数字，四者必须同一个数，否则会出现「写着 400、实际 437」。
static func render_distance() -> float:
	return snappedf(clampf(float(value("render_distance")), RD_MIN, RD_MAX), RD_STEP)


## 把「全局 LOD 阈值」应用到当前视口（`Viewport.mesh_lod_threshold`）。
##
## 为什么放在 GameSettings 里：`settings_menu.gd` 在 `game.tscn` 和 `next_level.tscn`
## **两个场景里都有**，从它那里统一落地就能一次覆盖全部场景；
## 而 `next_level.gd` 根本不碰任何画面设置（原来那些画面滑块在校园里其实没生效）。
##
## 语义：物体在屏幕上的投影高度小于这个像素值 → 切下一级 LOD。
## 返回实际写入的值（钳到 0.1~8.0，和 `RANGES` 一致）。
static func apply_lod_threshold() -> float:
	var px := clampf(float(value("lod_threshold_px")), 0.1, 8.0)
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null and tree.root != null:
		if not is_equal_approx(tree.root.mesh_lod_threshold, px):
			tree.root.mesh_lod_threshold = px
	return px


static func label(key: String) -> String:
	return LABELS.get(key, key)


static func keys() -> Array:
	# ⚠️ 排除 `dev_mode`：它是运行时开关，不是设置项，不该在 Esc 菜单里长出一行
	return DEFAULTS.keys()


## 懒加载：静态类没有 `_ready()`，所以第一次访问时把盘上的值读进来。
## ⚠️ 必须先置 `_loaded` 再 `_load()` / `_apply_audio()` —— 后两者都会回调 `value()`，
##    不先置位就会递归回来（虽然 `_loaded` 一置就断，但顺序反了会真的绕一圈）。
static func _ensure() -> void:
	if _loaded:
		return
	_loaded = true
	_values = DEFAULTS.duplicate()
	_load()
	_apply_audio()


static func _emit(key: String, v: Variant) -> void:
	for cb in _listeners:
		if cb.is_valid():
			cb.call(key, v)


## 主音量作用在 Master 总线上。0 要真的静音 ——
## ⚠️ `linear_to_db(0)` 是 -inf，会污染总线；所以先判静音，再对下限取 max。
static func _apply_audio() -> void:
	var v := clampf(float(value("master_volume")), 0.0, 1.0)
	var bus := AudioServer.get_bus_index("Master")
	if bus < 0:
		return
	AudioServer.set_bus_mute(bus, v <= 0.001)
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(v, 0.001)))


static func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	for key in DEFAULTS.keys():
		if cfg.has_section_key(SECTION, key):
			_values[key] = _coerce(key, cfg.get_value(SECTION, key))


## 旧存档的迁移 + 类型归一。
##
## 2026-10-20 之前：`resolution_scale` / `fps_limit` 是字符串，`aa_mode` /
## `shadow_quality` 是代号（"fxaa" / "high"），`window_mode` 还可能存着
## **已经删掉的 `exclusive`**（独占全屏）。这里统统换算成新值 ——
## 否则一升级，抗锯齿会被当成 0（关）、阴影掉到「关」、窗口还会卡在独占全屏。
static func _coerce(key: String, v: Variant) -> Variant:
	match key:
		"aa_mode":
			if v is String:
				return float(maxi(AA_OLD.find(v), 0))
			return float(v)
		"shadow_quality":
			if v is String:
				return float(maxi(SHADOW_OLD.find(v), 0))
			return float(v)
		"fps_limit":
			if v is String:
				return 0.0 if v == "unlimited" else float(v)
			return float(v)
		"resolution_scale":
			return float(v)
		"window_mode":
			var s := String(v)
			return "fullscreen" if s == "exclusive" else s
		# 颜色：老存档/手改的 ini 可能把它存成 "#RRGGBB" 字符串，这里兜住
		"crosshair_color", "crosshair_color2":
			if v is String:
				return Color.from_string(String(v), Color.WHITE)
			if v is Color:
				return v
			return DEFAULTS.get(key, Color.WHITE)
	return v


static func _save() -> void:
	var cfg := ConfigFile.new()
	for key in DEFAULTS.keys():
		cfg.set_value(SECTION, key, _values[key])
	cfg.save(PATH)

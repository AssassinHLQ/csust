extends CanvasLayer
## Esc 设置界面。
##
## ⚠️ 它**接管了 Esc**：原来 `player.gd` 里 Esc 只是来回切「鼠标捕获」，
##    现在改成「开 / 关设置界面」，打开时一并释放鼠标 + 暂停游戏。
##
## ⚠️ 为什么必须是 `PROCESS_MODE_ALWAYS`：菜单一打开就把游戏暂停了，
##    如果它自己也跟着暂停，`_input()` 就再也收不到 Esc —— **一开就关不掉**。
##    这也是为什么 Esc 的监听放在这里、而不是留在 player 那边：
##    player 在暂停时收不到输入，它没法负责「关掉菜单」。
##
## UI 全部**代码构建**（与 `hud.gd` 里 Boss 血条的做法一致），不写 .tscn。
##
## 皮肤是**可换的一整套**（见 `ui_skin.gd` 的 `SKINS`）：一个目录 + 一套配色 + 九宫格边距。
## 两套皮肤的文件名刻意保持一致（`panel.png` / `button*.png` / `font.ttf`），
## 所以「换皮肤」只是换目录，加载代码一行都不用动。

signal opened_changed(is_open: bool)

## 皮肤候选，**按优先级**排：第一套关键文件齐就用它，否则顺延。
##
## ⚠️ Sprout Lands 那套**不在版本库里** —— 它的授权原文写着
##    「You can not redistribute or resale, even if modified.」，
##    属于「可本地使用、不可再分发」，和角色模型 / 泼溅数据同一类处理：
##    本地放进 `assets/ui_sprout/` 就自动启用，克隆仓库的人没有它会回退到
##    仓库自带的 Kenney 那套（CC0，可分发）。详见 THIRD_PARTY.md。
## 皮肤数据（两套目录 + 配色 + 九宫格边距）搬去了 `ui_skin.gd`：
## HUD 的血条和 Boss 血条要用**同一套**配色，各留一份迟早会走散。
## 这里只留布局常量。

const FONT_SIZE := 16
const LABEL_WIDTH := 150.0
const VALUE_WIDTH := 84.0
const PANEL_WIDTH := 620.0
const ROW_GAP := 10
## 致谢面板：比设置面板宽一倍（每条素材要排下「作者 / 许可 / 来源 / 备注」四行）
const CREDITS_WIDTH := 900.0
## 滚动区高度。1600×900 的窗口下，这个高度不会让面板超出屏幕。
const CREDITS_HEIGHT := 520.0

## 操作说明。**只留按键这一行** —— 用户明确要求删掉「7 名同伴会帮你打……」
## 和「屋内是画室609，平台下是校园」那两句介绍，所以这里是单行常量。
##
## 原来它是 HUD 底部的一个 `Label`（`HUD/Hint`），常驻画面、右端还会被右下角的
## 弹药面板压住。用户要求收进这里 —— **只在 Esc 设置打开时出现**，平时不占画面。
##
## 2026-11-05 补两条：`F 交互`（凯伊 / 芹香 / 电脑都是 F）与 `G 变形`
## （阿比·埃舒载具形态，见 `carrier_form.gd`；**没找凯伊改装之前按 G 不会有反应**）。
const HELP_TEXT := "WASD 移动　Shift 跑动　Ctrl 蹲行　空格 跳跃　右键 瞄准　左键 开火　R 换弹　滚轮 远近　F 交互　G 变形"

var is_open := false

var _root: Control
## 致谢面板（懒建：第一次点「致谢与素材署名」才生成）
var _credits_root: Control
var _credits_scroll: ScrollContainer
var _skin: Dictionary = {}
## key -> {"control": Control, "value": Label}
var _rows := {}


func _ready() -> void:
	layer = 10                       # 压在 HUD（默认层）之上
	process_mode = Node.PROCESS_MODE_ALWAYS
	_skin = _pick_skin()
	_build()
	_root.visible = false
	GameSettings.listen(_on_setting_changed)
	# 全局 LOD 阈值要**开局就落地**：`_on_setting_changed` 只在改动时触发，
	# 不改的话校园场景里永远是引擎默认 1.0。放在这里是因为本菜单两个场景都有。
	GameSettings.apply_lod_threshold()
	print("[SettingsMenu] 皮肤 = %s（%s）" % [_skin["label"], _skin["dir"]])


## 挑皮肤的判据在 `ui_skin.gd`：只查面板与字体，有这两样就能画出完整界面；
## 按钮缺 `button_hover.png` 时会退回 normal + 提亮（见 `UiSkin.button_style`）。
func _pick_skin() -> Dictionary:
	return UiSkin.pick()


func _tex(name: String) -> String:
	return UiSkin.tex(_skin, name)


# --- 开关 ---

func _input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo or key.keycode != KEY_ESCAPE:
		return
	# ── 小屋电脑的终端开着时，Esc 归终端（2026-10-26 用户实拍）──
	#
	# 用户原话：「电脑按 esc 怎么退不出而是打开了设置还被终端遮住了」。
	# 病根是**派发顺序**：`Node._input` 由 SceneTree 按节点树**倒序**发下去，
	# 而 `game.tscn` 里 MeshHut（电脑挂在它下面）排在 SettingsMenu **前面**，
	# 倒序之后菜单反而先拿到 Esc —— 于是菜单先 toggle 并把事件吃掉，
	# 终端那边**永远收不到**（它的页脚写着「Esc 或 Ctrl+Q 退出电脑」；
	# 2026-11-12 之前写的是「按 F（或 Esc、或输入 exit）」，F 那条已废 —— 见
	# `hut_computer.gd::_input()` 里为什么不能用单个字母当退出键）。
	# 更难看的是层号：电脑那层 CanvasLayer 是 **40**、这个菜单是 **10**，终端会盖在菜单上面。
	#
	# 这里**故意不 `set_input_as_handled()`**：让 Esc 继续往下走到电脑，
	# 由终端自己关掉（`hut_computer.gd::_input()` → `ArchTerminal.feed()` → `exit_requested`）。
	var pc := get_tree().get_first_node_in_group("hut_computer") as HutComputer
	if pc != null and pc.is_using():
		return
	if get_tree().has_group(&"computer_terminal_active"):
		return
	# 致谢面板开着时，Esc 先关它（不然一按就直接退出整个设置界面）
	if _credits_root != null and _credits_root.visible:
		close_credits()
		get_viewport().set_input_as_handled()
		return
	toggle()
	# 吃掉这次 Esc：不然它还会漏给别的节点（比如 player 的转向门控）
	get_viewport().set_input_as_handled()


func toggle() -> void:
	if is_open:
		close()
	else:
		open()


func open() -> void:
	if is_open:
		return
	is_open = true
	_root.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	# 打一行日志：这个菜单会**暂停游戏 + 释放鼠标**，症状和「进游戏动不了」一模一样。
	# 有这行，下次在控制台就能一眼分辨「是我按了 Esc」还是别的原因。
	print("[SettingsMenu] 打开：已暂停 + 释放鼠标（再按 Esc 或点关闭恢复）")
	Sfx.play("ui_open")
	opened_changed.emit(true)


func close() -> void:
	if not is_open:
		return
	close_credits()
	is_open = false
	_root.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var dialogue: DialogueBox = get_node_or_null("../DialogueBox") as DialogueBox
	get_tree().paused = dialogue != null and dialogue.is_active()
	print("[SettingsMenu] 关闭：%s + 重新捕获鼠标" % ("对话仍在播放" if get_tree().paused else "已恢复"))
	Sfx.play("ui_close")
	opened_changed.emit(false)


# --- 构建 UI ---

func _build() -> void:
	_root = Control.new()
	_root.name = "Root"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.theme = _make_theme()
	add_child(_root)

	# 压暗背景：既提示「游戏已暂停」，也让面板上的字更清楚
	var dim := ColorRect.new()
	dim.color = _skin["dim"]
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(PANEL_WIDTH, 0.0)
	# ⚠️ 面板要**不透明**：半透明会让背后的模型透上来压着文字
	#    （Sprout 的面板本身实心米色，Kenney 那张要靠这个 tint 压成深色）
	panel.add_theme_stylebox_override("panel",
		_make_style(_tex("panel.png"), _skin["panel_tint"]))
	center.add_child(panel)

	var margin := MarginContainer.new()
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 22)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 18)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", ROW_GAP)
	margin.add_child(vbox)

	# BA 观感：标题背后压一块**斜切白牌**，下面一道**亮黄底划线**
	# （见 `ui_skin.gd::title_tag_style` / `title_rule_style`）。
	# 贴图皮肤下这两个函数返回 `StyleBoxEmpty`，等于什么都没画。
	# ⚠️ 这个块要 `SIZE_SHRINK_CENTER`：`VBoxContainer` 默认把子项**拉满宽度**，
	#    不 shrink 的话牌子会横跨整个面板、斜切两端顶到边框，看着像画错了。
	if UiSkin.is_procedural(_skin):
		var tag := PanelContainer.new()
		tag.name = "TitleTag"
		tag.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tag.custom_minimum_size = Vector2(0.0, UiSkin.TITLE_TAG_HEIGHT)
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.add_theme_stylebox_override("panel", UiSkin.title_tag_style(_skin))
		var tl := Label.new()
		tl.text = "  设置  "
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tl.add_theme_font_size_override("font_size", 24)
		tl.add_theme_color_override("font_color", _skin["text"])
		tag.add_child(tl)
		vbox.add_child(tag)
		var rule := Panel.new()
		rule.name = "TitleRule"
		rule.custom_minimum_size = Vector2(0.0, UiSkin.TITLE_RULE_HEIGHT)
		rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rule.add_theme_stylebox_override("panel", UiSkin.title_rule_style(_skin))
		vbox.add_child(rule)
	else:
		var title := Label.new()
		title.text = "设置"
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size", 24)
		title.add_theme_color_override("font_color", _skin["text"])
		vbox.add_child(title)
	vbox.add_child(HSeparator.new())

	# 三种控件：离散型给分段按钮、数值型给滑块、其余给开关 ——
	# 判据全在 GameSettings 里（CHOICES / RANGES）
	#
	# 2026-10-20：设置项从 6 条涨到 15 条（画面拆成 10 个独立旋钮），一屏放不下，
	# 所以装进一个固定高度的 `ScrollContainer`。
	var scroll := ScrollContainer.new()
	scroll.name = "SettingsScroll"
	scroll.custom_minimum_size = Vector2(0.0, 560.0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	# BA 皮肤：细的深藏蓝轨 + 青蓝圆角滑块（贴图皮肤不动）
	UiSkin.style_scroll(_skin, scroll)

	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 6)
	scroll.add_child(rows)

	var render_header_done := false
	var cross_header_done := false
	for key in GameSettings.keys():
		if key in GameSettings.RENDER_KEYS and not render_header_done:
			render_header_done = true
			_add_header(rows, "画面")
		if key in GameSettings.CROSSHAIR_KEYS and not cross_header_done:
			cross_header_done = true
			_add_header(rows, "准星")
		# ⚠️ 颜色必须排在 is_choice / is_numeric 之前判 —— 它既不是离散型也不是数值型，
		#    落到最后的 `else` 会被画成一个毫无意义的开关。
		if GameSettings.is_color(key):
			_add_color(rows, key)
		elif GameSettings.is_choice(key):
			_add_choice(rows, key)
		elif GameSettings.is_numeric(key):
			_add_slider(rows, key)
		else:
			_add_check(rows, key)

	vbox.add_child(HSeparator.new())

	# 操作说明（原来贴在 HUD 底部那两行）
	var help_title := Label.new()
	help_title.text = "操作"
	help_title.add_theme_font_size_override("font_size", 15)
	help_title.add_theme_color_override("font_color", _skin["text"])
	vbox.add_child(help_title)

	var help := Label.new()
	help.name = "Help"
	help.text = HELP_TEXT
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.custom_minimum_size.x = PANEL_WIDTH - 44.0
	help.add_theme_font_size_override("font_size", 13)
	help.add_theme_color_override("font_color", _skin["subtext"])
	vbox.add_child(help)

	vbox.add_child(HSeparator.new())

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 14)
	vbox.add_child(buttons)
	buttons.add_child(_make_button("致谢与素材署名", open_credits))
	buttons.add_child(_make_button("恢复默认", _on_reset))
	buttons.add_child(_make_button("关闭 (Esc)", close))

	var hint := Label.new()
	hint.text = "Esc 关闭并回到游戏"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", _skin["subtext"])
	hint.add_theme_font_size_override("font_size", 13)
	vbox.add_child(hint)


## 分组小标题（「画面」/「准星」—— 上面压一条分隔线，视觉上和设置项分开）。
## 抽成函数是因为 2026-10-22 加了第二组「准星」，再抄一遍就该走散了。
## ⚠️ 2026-11-10：BA 皮肤下小标题改成**青蓝色块 + 深藏蓝粗字**（原来是一行灰字），
##    和下面一排亮青斜切按钮呼应；贴图皮肤保持原样（灰色小字）。
func _add_header(parent: Node, text: String) -> void:
	var h := Label.new()
	h.text = text
	h.add_theme_font_size_override("font_size", 14)
	if UiSkin.is_procedural(_skin):
		h.add_theme_color_override("font_color", _skin["accent"])
		h.add_theme_constant_override("outline_size", 0)
		parent.add_child(HSeparator.new())
		parent.add_child(h)
		return
	h.add_theme_color_override("font_color", _skin["subtext"])
	parent.add_child(HSeparator.new())
	parent.add_child(h)


## 颜色型（准星颜色 / 渐变第二色）：`ColorPickerButton` —— 点开是引擎自带调色板。
##
## ⚠️ 关掉 `edit_alpha`：准星颜色的透明度由「中心点透明度 / 十字臂透明度」两个滑块管，
##    颜色里再带一个 alpha 就有两个地方能改同一件事，调起来会互相打架。
func _add_color(parent: Node, key: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)

	var name_label := Label.new()
	name_label.text = GameSettings.label(key)
	name_label.custom_minimum_size.x = LABEL_WIDTH
	name_label.add_theme_color_override("font_color", _skin["text"])
	row.add_child(name_label)

	var picker := ColorPickerButton.new()
	picker.color = Color(GameSettings.value(key, Color.WHITE))
	picker.edit_alpha = false
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	picker.custom_minimum_size = Vector2(0.0, 28.0)
	picker.add_theme_font_size_override("font_size", 13)
	picker.add_theme_color_override("font_color", _skin["text"])
	row.add_child(picker)

	var value_label := Label.new()
	value_label.text = GameSettings.value_text(key, picker.color)
	value_label.custom_minimum_size.x = VALUE_WIDTH
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.add_theme_color_override("font_color", _skin["text"])
	row.add_child(value_label)

	picker.color_changed.connect(func(c: Color) -> void:
		Sfx.play("ui_slider")
		GameSettings.set_value(key, c))
	_rows[key] = {"control": picker, "value": value_label}


func _add_slider(parent: Node, key: String) -> void:
	var spec := GameSettings.spec(key)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)

	var name_label := Label.new()
	name_label.text = GameSettings.label(key)
	name_label.custom_minimum_size.x = LABEL_WIDTH
	name_label.add_theme_color_override("font_color", _skin["text"])
	row.add_child(name_label)

	var slider := HSlider.new()
	slider.min_value = spec[0]
	slider.max_value = spec[1]
	slider.step = spec[2]
	slider.value = float(GameSettings.value(key))
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size.y = 26.0
	# ⚠️ **滚轮不许改值**（用户 2026-11-13：「这些设置条子，不要让滚轮去改变他们，
	#    只能够通过鼠标点击拖动更改」）。
	#    Godot 的 `Slider.scrollable` 默认是 true —— 面板本身在 ScrollContainer 里，
	#    用户滚动页面时指针正好压在滑条上，值就被顺手改掉了（改完还没察觉）。
	#    `scrollable = false` 只保留「点一下跳到那里 / 按住拖」这两条路。
	slider.scrollable = false
	_style_slider(slider)
	row.add_child(slider)

	var value_label := Label.new()
	value_label.text = _format(key, slider.value)
	value_label.custom_minimum_size.x = VALUE_WIDTH
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.add_theme_color_override("font_color", _skin["text"])
	row.add_child(value_label)

	slider.value_changed.connect(func(v: float) -> void:
		Sfx.play("ui_slider")
		GameSettings.set_value(key, v))
	_rows[key] = {"control": slider, "value": value_label}


func _add_check(parent: Node, key: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)

	var name_label := Label.new()
	name_label.text = GameSettings.label(key)
	name_label.custom_minimum_size.x = LABEL_WIDTH
	name_label.add_theme_color_override("font_color", _skin["text"])
	row.add_child(name_label)

	var check := CheckButton.new()
	check.button_pressed = bool(GameSettings.value(key))
	# ⚠️ 不能 EXPAND_FILL：开关会跟着撑满整行，变成一条长绿条（第一版就是这样）。
	#    固定成一个小控件、靠右对齐即可。
	check.size_flags_horizontal = Control.SIZE_SHRINK_END
	check.custom_minimum_size = Vector2(76.0, 28.0)
	_style_check(check)
	row.add_child(check)

	var value_label := Label.new()
	value_label.text = _on_off(check.button_pressed)
	value_label.custom_minimum_size.x = VALUE_WIDTH
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.add_theme_color_override("font_color", _skin["text"])
	row.add_child(value_label)

	check.toggled.connect(func(on: bool) -> void:
		Sfx.play("ui_toggle")
		GameSettings.set_value(key, on))
	_rows[key] = {"control": check, "value": value_label}


## 离散型（画质档位）：一排**分段按钮**，选中的那个用 `pressed` 皮肤。
##
## 为什么不用 OptionButton：那是个下拉弹窗，弹出来的列表不受本皮肤控制，
## 在像素风面板上会很突兀；分段按钮直接复用已有的按钮三态皮肤，两套皮肤都不用改。
##
## ⚠️ 用 `ButtonGroup`（`allow_unpress = false`）而不是自己管高亮：这样「同时只有一个
##    按下」由 Godot 保证，切换时也自动重画皮肤。
## ⚠️ 回调必须用 `bind(key, choice)` 而不是在循环里写 lambda —— GDScript 的 lambda
##    捕获的是变量本身，循环变量会被后续迭代改写，五个按钮会一起指向最后一个档位。
func _add_choice(parent: Node, key: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)

	var name_label := Label.new()
	name_label.text = GameSettings.label(key)
	name_label.custom_minimum_size.x = LABEL_WIDTH
	name_label.add_theme_color_override("font_color", _skin["text"])
	row.add_child(name_label)

	var group := ButtonGroup.new()
	group.allow_unpress = false
	# 分段按钮用 **HFlowContainer**：抗锯齿有 6 档、帧率有 8 档，一行塞不下就自动换行
	# （普通 HBox 会被挤成「MS… / M…」，字都看不清）。
	var seg := HFlowContainer.new()
	seg.add_theme_constant_override("h_separation", 4)
	seg.add_theme_constant_override("v_separation", 4)
	seg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(seg)

	var current := str(GameSettings.value(key))
	var buttons := {}
	for choice in GameSettings.choices(key):
		var b := _make_button(GameSettings.choice_label(key, choice), Callable())
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = (String(choice) == current)
		b.custom_minimum_size = Vector2(58.0, 30.0)
		b.add_theme_font_size_override("font_size", 13)
		b.pressed.connect(_on_choice_pressed.bind(key, choice))
		seg.add_child(b)
		buttons[String(choice)] = b

	var value_label := Label.new()
	value_label.text = _choice_value_text(key)
	value_label.custom_minimum_size.x = VALUE_WIDTH
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.add_theme_color_override("font_color", _skin["text"])
	row.add_child(value_label)

	_rows[key] = {"control": seg, "value": value_label, "buttons": buttons}


func _on_choice_pressed(key: String, choice: Variant) -> void:
	Sfx.play("ui_press")
	GameSettings.set_value(key, choice)


## 分段按钮右侧那列数值：就是当前选中项的人话名字（列表换行后也能一眼看到现在是什么）
func _choice_value_text(key: String) -> String:
	return GameSettings.choice_label(key, GameSettings.value(key))


func _make_button(text: String, handler: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(160.0, 40.0)
	b.add_theme_stylebox_override("normal", _button_style("normal"))
	b.add_theme_stylebox_override("hover", _button_style("hover"))
	b.add_theme_stylebox_override("pressed", _button_style("pressed"))
	# 像素风不需要焦点虚线框
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_font_size_override("font_size", FONT_SIZE)
	b.add_theme_color_override("font_color", _skin["text"])
	b.add_theme_color_override("font_hover_color", _skin["text"])
	b.add_theme_color_override("font_pressed_color", _skin["text"])
	# ⚠️ 空 Callable 不能 connect（会报 `at: connect`）——分段按钮自己接
	#    `_on_choice_pressed`，所以这里允许传空。
	if handler.is_valid():
		b.pressed.connect(func() -> void:
			Sfx.play("ui_press")
			handler.call())
	return b


## 按钮三态由 `UiSkin.button_style` 给，HUD 想画按钮时也是同一份实现。
## ⚠️ 返回类型是 `StyleBox` 不是 `StyleBoxTexture`：BA 那套是**程序化皮肤**，
##    给的是 `StyleBoxFlat`（斜切块），贴图皮肤才给 `StyleBoxTexture`。
func _button_style(kind: String) -> StyleBox:
	return UiSkin.button_style(_skin, kind)


## 滑块 / 开关 / 方块的圆角。贴图那两套是**像素风 → 0**；
## BA 是圆角 UI → 用皮肤给的 `flat_radius`。取不到就退回 0（老皮肤行为不变）。
func _flat_radius() -> int:
	return int(_skin.get("flat_radius", 0))


## 滑块：**刻意不用九宫格素材** —— 槽只有约 8 px 高，而九宫格的边距有 8~12 px，
## 一拉伸就直接错位。这里改用与皮肤同色系的平色块，grabber 用代码生成的方块，
## 既统一配色又保持像素感（Godot 默认那颗圆点和整套 UI 不搭）。
func _style_slider(slider: HSlider) -> void:
	var r := _flat_radius()
	var trough := StyleBoxFlat.new()
	trough.bg_color = _skin["trough"]
	trough.border_color = _skin["text"]
	trough.border_color.a = 0.45
	trough.set_border_width_all(2)
	trough.set_corner_radius_all(r)
	slider.add_theme_stylebox_override("slider", trough)

	var fill := StyleBoxFlat.new()
	fill.bg_color = _skin["fill"]
	fill.set_corner_radius_all(r)
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill)

	var grab: Color = _skin["grabber"]
	# ⚠️ 抓手大小也跟着皮肤：BA 是圆角 UI，直角小方块抓手会毛刺（见 UiSkin.knob_texture）
	var gs := 16 if UiSkin.is_procedural(_skin) else 12
	slider.add_theme_icon_override("grabber", UiSkin.knob_texture(_skin, gs, grab))
	slider.add_theme_icon_override("grabber_highlight",
		UiSkin.knob_texture(_skin, gs, grab.lightened(0.15)))
	slider.add_theme_icon_override("grabber_disabled",
		UiSkin.knob_texture(_skin, gs, grab.darkened(0.35)))


## 开关（CheckButton）。默认那颗深色椭圆胶囊和米色面板对比太冲，改成
## 「凹槽 + 方块指示」：关=米色槽+深色方块，开=草绿槽+米白方块，都是像素块。
func _style_check(check: CheckButton) -> void:
	var r := _flat_radius()
	var off := StyleBoxFlat.new()
	off.bg_color = _skin["trough"]
	off.border_color = _skin["text"]
	off.border_color.a = 0.55
	off.set_border_width_all(2)
	off.set_corner_radius_all(r)
	check.add_theme_stylebox_override("normal", off)
	check.add_theme_stylebox_override("hover", off)

	var on := StyleBoxFlat.new()
	on.bg_color = _skin["fill"]
	on.border_color = _skin["text"]
	on.border_color.a = 0.55
	on.set_border_width_all(2)
	on.set_corner_radius_all(r)
	check.add_theme_stylebox_override("pressed", on)
	check.add_theme_stylebox_override("hover_pressed", on)

	var ks := 16 if UiSkin.is_procedural(_skin) else 14
	check.add_theme_icon_override("checked", UiSkin.knob_texture(_skin, ks, _skin["grabber"]))
	check.add_theme_icon_override("unchecked", UiSkin.knob_texture(_skin, ks, _skin["subtext"]))
	check.add_theme_icon_override("checked_disabled",
		UiSkin.knob_texture(_skin, ks, _skin["grabber"].darkened(0.3)))
	check.add_theme_icon_override("unchecked_disabled",
		UiSkin.knob_texture(_skin, ks, _skin["subtext"].darkened(0.3)))


## 纯色小方块纹理（给 grabber 用）。像素风不需要渐变和圆角。
static func _solid_texture(size: int, color: Color) -> ImageTexture:
	return UiSkin.solid_texture(size, color)


## 九宫格贴图样式。
## ⚠️ **程序化皮肤（BA）没有贴图目录** —— `_tex("panel.png")` 会拼出 `res://panel.png`
##    然后 `load()` 报 "Resource file not found"，样式盒拿到空贴图 ⇒ 面板**全透明**，
##    深藏蓝的字压在深藏蓝的遮罩上直接看不见（实测就是这样）。
##    所以程序化皮肤一律退回同色系的平色面板。
func _make_style(tex_path: String, tint: Color) -> StyleBox:
	if UiSkin.is_procedural(_skin):
		return UiSkin.panel_style(_skin)
	return UiSkin.make_style(_skin, tex_path, tint)


func _make_theme() -> Theme:
	return UiSkin.make_theme(_skin)


# --- 致谢与素材署名（用户要求：所有资源都要署名）---

## 面板内容全部来自 `credits.gd` 的 `ENTRIES` —— **不在这里抄第二份**，
## 否则「游戏里写的」和「仓库里写的」迟早会走散。
func open_credits() -> void:
	if _credits_root == null:
		_build_credits()
	_credits_root.visible = true
	if _credits_scroll != null:
		_credits_scroll.scroll_vertical = 0
	Sfx.play("ui_press")


func close_credits() -> void:
	if _credits_root != null:
		_credits_root.visible = false


func _build_credits() -> void:
	_credits_root = Control.new()
	_credits_root.name = "CreditsPanel"
	_credits_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_credits_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_credits_root.theme = _make_theme()
	add_child(_credits_root)

	var dim := ColorRect.new()
	dim.color = _skin["dim"]
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_credits_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_credits_root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(CREDITS_WIDTH, 0.0)
	panel.add_theme_stylebox_override("panel",
		_make_style(_tex("panel.png"), _skin["panel_tint"]))
	center.add_child(panel)

	var margin := MarginContainer.new()
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 22)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	# 和设置菜单同一个标题装饰（斜切白牌 + 亮黄底划线）。
	# ⚠️ 牌子要 `SIZE_SHRINK_CENTER`，理由见设置菜单那一处。
	if UiSkin.is_procedural(_skin):
		var ctag := PanelContainer.new()
		ctag.name = "TitleTag"
		ctag.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ctag.custom_minimum_size = Vector2(0.0, UiSkin.TITLE_TAG_HEIGHT)
		ctag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ctag.add_theme_stylebox_override("panel", UiSkin.title_tag_style(_skin))
		var ctl := Label.new()
		ctl.text = "  致谢与素材署名  "
		ctl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ctl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ctl.add_theme_font_size_override("font_size", 22)
		ctl.add_theme_color_override("font_color", _skin["text"])
		ctag.add_child(ctl)
		vbox.add_child(ctag)
		var crule := Panel.new()
		crule.name = "TitleRule"
		crule.custom_minimum_size = Vector2(0.0, UiSkin.TITLE_RULE_HEIGHT)
		crule.mouse_filter = Control.MOUSE_FILTER_IGNORE
		crule.add_theme_stylebox_override("panel", UiSkin.title_rule_style(_skin))
		vbox.add_child(crule)
	else:
		var title := Label.new()
		title.text = "致谢与素材署名"
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size", 22)
		title.add_theme_color_override("font_color", _skin["text"])
		vbox.add_child(title)
	vbox.add_child(HSeparator.new())

	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.custom_minimum_size = Vector2(0.0, CREDITS_HEIGHT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	# BA 皮肤：滚动条和设置菜单同一套
	UiSkin.style_scroll(_skin, scroll)
	_credits_scroll = scroll

	var body := Label.new()
	body.name = "Body"
	body.text = Credits.plain_text()
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.x = CREDITS_WIDTH - 52.0
	body.add_theme_font_size_override("font_size", 13)
	body.add_theme_color_override("font_color", _skin["subtext"])
	scroll.add_child(body)

	vbox.add_child(HSeparator.new())
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(row)
	row.add_child(_make_button("返回设置 (Esc)", close_credits))


# --- 控件 <-> 设置 同步 ---

## 任何来源的改动都同步回控件（最典型的是「恢复默认」）。
## ⚠️ 必须用 `set_value_no_signal` / `set_pressed_no_signal`：
##    普通 setter 会再发一次 value_changed → set_value → changed → 回到这里，
##    变成回环（值相同所以不会死循环，但会白写盘好几次）。
func _on_setting_changed(key: String, _value: Variant) -> void:
	# 全局 LOD 阈值不是本菜单某一行的控件状态，而是引擎参数，改动后立刻落地
	if key == "lod_threshold_px":
		GameSettings.apply_lod_threshold()
	if not _rows.has(key):
		return
	var row: Dictionary = _rows[key]
	var control: Control = row["control"]
	var value_label: Label = row["value"]
	if control is HSlider:
		var slider := control as HSlider
		slider.set_value_no_signal(float(GameSettings.value(key)))
		value_label.text = _format(key, slider.value)
	elif control is CheckButton:
		var check := control as CheckButton
		check.set_pressed_no_signal(bool(GameSettings.value(key)))
		value_label.text = _on_off(check.button_pressed)
	elif control is ColorPickerButton:
		# `set_pick_color` 不发 `color_changed`（Godot 源码里只 update + queue_redraw），
		# 所以不会回到 `set_value` 绕圈；这里只是把颜色和右侧「#RRGGBB」同步过来。
		var picker := control as ColorPickerButton
		picker.set_pick_color(Color(GameSettings.value(key, Color.WHITE)))
		value_label.text = GameSettings.value_text(key, picker.color)
	elif row.has("buttons"):
		# ⚠️ 必须 `set_pressed_no_signal`：普通 setter 会再发一次 pressed → set_value → 回到这里
		var buttons: Dictionary = row["buttons"]
		var current := str(GameSettings.value(key))
		for choice in buttons.keys():
			(buttons[choice] as Button).set_pressed_no_signal(String(choice) == current)
		value_label.text = _choice_value_text(key)


func _on_reset() -> void:
	GameSettings.reset_all()


func _on_off(on: bool) -> String:
	return "开" if on else "关"


## 右侧那列「当前值」。格式化**只写在 `GameSettings.value_text()` 一处** ——
## 游戏里（日志 / HUD）和这里必须用同一套写法人话，不然「1.00×」和「1×」会打架。
func _format(key: String, v: float) -> String:
	return GameSettings.value_text(key, v)


## 当前用的皮肤目录（自检/调试用）
func skin_dir() -> String:
	return String(_skin.get("dir", ""))


func skin_label() -> String:
	return String(_skin.get("label", ""))

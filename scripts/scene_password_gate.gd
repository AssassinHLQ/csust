class_name ScenePasswordGate
extends CanvasLayer
## 进入第二场景前的密码面板。
##
## 视觉沿用 UiSkin 的 Blue Archive 程序化皮肤：白色信息卡、青蓝斜切按钮、
## 深藏蓝文字与黄色标题装饰。密码验证成功后由调用方继续场景切换。

const PASSWORD := "alszwsjsd"

var _root: Control
var _password_input: LineEdit
var _error: Label
var _accept_callback: Callable
var _previous_mouse_mode := Input.MOUSE_MODE_CAPTURED
var _previous_paused := false
var _skin: Dictionary
var _submit_scheduled := false


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_skin = UiSkin.pick()
	_build()
	_root.visible = false


func _build() -> void:
	_root = Control.new()
	_root.name = "Root"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.theme = UiSkin.make_theme(_skin)
	add_child(_root)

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
	panel.custom_minimum_size = Vector2(620.0, 0.0)
	panel.add_theme_stylebox_override("panel", UiSkin.panel_style(_skin))
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	margin.add_child(column)

	var title := Label.new()
	title.text = "场景访问许可"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", _skin["text"])
	column.add_child(title)

	var rule := Panel.new()
	rule.custom_minimum_size = Vector2(0.0, 4.0)
	rule.add_theme_stylebox_override("panel", UiSkin.title_rule_style(_skin))
	column.add_child(rule)

	var subtitle := Label.new()
	subtitle.text = "请输入密码以进入第二场景"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_color_override("font_color", _skin["subtext"])
	column.add_child(subtitle)

	_password_input = LineEdit.new()
	_password_input.name = "Password"
	_password_input.custom_minimum_size = Vector2(0.0, 52.0)
	_password_input.placeholder_text = "输入密码"
	_password_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_password_input.secret = true
	_password_input.max_length = PASSWORD.length()
	_password_input.add_theme_font_size_override("font_size", 22)
	_password_input.add_theme_color_override("font_color", _skin["text"])
	_password_input.add_theme_color_override("caret_color", _skin["accent"])
	_password_input.add_theme_stylebox_override("normal", UiSkin.flat_panel(
		_skin, _skin["halflight"], _skin["panel_edge"], int(_skin["flat_radius"]), 12.0))
	_password_input.add_theme_stylebox_override("focus", UiSkin.flat_panel(
		_skin, Color(1.0, 1.0, 1.0, 1.0), _skin["accent"], int(_skin["flat_radius"]), 12.0))
	column.add_child(_password_input)

	_error = Label.new()
	_error.custom_minimum_size = Vector2(0.0, 22.0)
	_error.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_error.add_theme_color_override("font_color", Color("d94141"))
	column.add_child(_error)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	column.add_child(buttons)

	var cancel := Button.new()
	cancel.text = "取消"
	cancel.custom_minimum_size = Vector2(150.0, 46.0)
	_style_button(cancel)
	cancel.pressed.connect(close)
	buttons.add_child(cancel)

	var confirm := Button.new()
	confirm.text = "确认进入"
	confirm.custom_minimum_size = Vector2(180.0, 46.0)
	_style_button(confirm)
	confirm.pressed.connect(_submit)
	buttons.add_child(confirm)
	_password_input.text_submitted.connect(_on_text_submitted)


func _style_button(button: Button) -> void:
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_color", _skin["btn_text"])
	button.add_theme_color_override("font_hover_color", _skin["btn_text"])
	button.add_theme_stylebox_override("normal", UiSkin.button_style(_skin, "normal"))
	button.add_theme_stylebox_override("hover", UiSkin.button_style(_skin, "hover"))
	button.add_theme_stylebox_override("pressed", UiSkin.button_style(_skin, "pressed"))


func open(on_accept: Callable) -> void:
	if _root == null or _root.visible:
		return
	_accept_callback = on_accept
	_submit_scheduled = false
	_previous_mouse_mode = Input.mouse_mode
	_previous_paused = get_tree().paused
	_password_input.clear()
	_error.text = ""
	_root.visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_password_input.grab_focus.call_deferred()


func close() -> void:
	if _root == null or not _root.visible:
		return
	_hide()


func _hide() -> void:
	_root.visible = false
	get_tree().paused = _previous_paused
	Input.mouse_mode = _previous_mouse_mode
	_accept_callback = Callable()


func _on_text_submitted(_value: String) -> void:
	_submit()


func _submit() -> void:
	if _root == null or not _root.visible or _submit_scheduled:
		return
	if _password_input.text.strip_edges().to_lower() != PASSWORD:
		_error.text = "密码错误，请重新输入"
		_password_input.select_all()
		return
	var callback := _accept_callback
	_submit_scheduled = true
	_hide()
	if callback.is_valid():
		# 先让密码层完整收起并提交一帧画面，再开始同步换场景。
		# 这样不会把 UI 收起、鼠标恢复和目标场景实例化挤在同一个输入事件里；
		# 也能避免回车同时触发 _input 与 LineEdit.text_submitted 时重复进入。
		callback.call_deferred()


func _input(event: InputEvent) -> void:
	if _root == null or not _root.visible:
		return
	var key_event := event as InputEventKey
	if key_event == null or not key_event.pressed or key_event.echo:
		return
	var key := key_event.keycode if key_event.keycode != KEY_NONE else key_event.physical_keycode
	if key == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()
	elif key == KEY_ENTER or key == KEY_KP_ENTER:
		_submit()
		get_viewport().set_input_as_handled()

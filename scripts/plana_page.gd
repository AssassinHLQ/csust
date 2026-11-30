class_name PlanaPage
extends Control
## 普拉娜的独立对话页面，使用与终端相同的透明视频。

const CompanionVideo := preload("res://scripts/companion_video.gd")
const FONT_PATH := "res://assets/ui/font.ttf"

## 画面占屏幕高度的比例（剩下留给对话框）
const IMAGE_H_RATIO := 0.78
## 横向位置：0 = 最左，1 = 最右。0.62 让她偏右站，气泡留在左下
const IMAGE_X_RATIO := 0.62

## 台词（普拉娜语气：安静、话少、句尾软）—— 和 `arona_page.gd` 的元气形成对比
const LINES := [
	"……老师，我在这里。",
	"需要我做什么吗？",
	"这个屏幕，是我暂时的房间。",
	"……老师，你已经很久没休息了。",
	"我看见了哦。老师刚才在发呆。",
	"不用担心，我会一直看着的。",
	"……嗯。就这样，安静一会儿也好。",
]

const TYPE_SPEED := 22.0
const HOLD := 4.0

var _video: CompanionVideo

var _line_i := 0
var _typed := 0.0
var _hold := 0.0
var _blink := 0.0

var _font: Font
var _sb_bubble: StyleBoxFlat
var _sb_plate: StyleBoxFlat


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = load(FONT_PATH) as Font if ResourceLoader.exists(FONT_PATH) \
		else ThemeDB.fallback_font

	_sb_bubble = StyleBoxFlat.new()
	_sb_bubble.bg_color = Color(0.07, 0.08, 0.13, 0.84)
	_sb_bubble.set_corner_radius_all(14)
	_sb_bubble.set_border_width_all(2)
	_sb_bubble.border_color = Color(0.72, 0.62, 0.92, 0.85)

	_sb_plate = StyleBoxFlat.new()
	_sb_plate.bg_color = Color(0.72, 0.62, 0.92, 0.22)
	_sb_plate.set_corner_radius_all(10)

	resized.connect(_layout_video)
	visible = false
	set_process(false)


func open() -> void:
	visible = true
	set_process(true)
	_line_i = randi() % LINES.size()
	_typed = 0.0
	_hold = 0.0
	if _video == null:
		_video = CompanionVideo.new()
		add_child(_video)
	if not _video.play_clip("plana"):
		push_warning("[PlanaPage] 缺少普拉娜视频")
	_layout_video()
	queue_redraw()


func close() -> void:
	visible = false
	set_process(false)
	if _video != null:
		_video.stop()
		_video.queue_free()
		_video = null


func _layout_video() -> void:
	if _video == null:
		return
	var bounds := Rect2(size.x * (IMAGE_X_RATIO - 0.31),
		size.y * (1.0 - IMAGE_H_RATIO) - 96.0, size.x * 0.62, size.y * IMAGE_H_RATIO)
	_video.fit_in(bounds, Vector2(0.5, 1.0))


func feed(event: InputEvent) -> bool:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return false
	match k.keycode:
		KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_BACKSPACE:
			close_requested_safe()
			return true
		KEY_SPACE:
			_next_line()
			return true
	return true


func close_requested_safe() -> void:
	# 用信号通知上层（保持和 AronaPage 一致的用法）
	close_requested.emit()


signal close_requested


func _next_line() -> void:
	_line_i = (_line_i + 1) % LINES.size()
	_typed = 0.0
	_hold = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	# 台词
	var full := String(LINES[_line_i]).length()
	if _typed < float(full):
		_typed = minf(_typed + TYPE_SPEED * delta, float(full))
	else:
		_hold += delta
		if _hold >= HOLD:
			_next_line()
			return
	_blink += delta
	queue_redraw()


func _draw() -> void:
	# ⚠️ 不画整屏不透明底 —— 但这里没有 3D 垫底，所以要给个深色底 + 一点点舞台光
	var bg := Color(0.055, 0.06, 0.085)
	draw_rect(Rect2(Vector2.ZERO, size), bg)
	# 底部渐深，衬托对话框
	var grad_h := 170.0
	var steps := 24
	for i in steps:
		var f := float(i) / float(steps - 1)
		draw_rect(Rect2(0, size.y - grad_h + grad_h * f, size.x,
			grad_h / float(steps) + 1.0), Color(0.02, 0.02, 0.04, 0.55 * f * f))

	# ── 名牌 ──
	var plate := Rect2(22.0, size.y - 132.0, 176.0, 34.0)
	draw_style_box(_sb_plate, plate)
	draw_string(_font, plate.position + Vector2(14.0, 23.0), "普拉娜",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(0.94, 0.94, 1.0))
	draw_string(_font, plate.position + Vector2(88.0, 22.0), "PLANA",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.78, 0.72, 0.98, 0.9))

	# ── 对话框 ──
	var bubble := Rect2(22.0, size.y - 92.0, size.x - 44.0, 62.0)
	draw_style_box(_sb_bubble, bubble)
	var full := String(LINES[_line_i])
	var shown := full.substr(0, int(_typed))
	var tx := bubble.position.x + 18.0
	var ty := bubble.position.y + 26.0
	draw_string(_font, Vector2(tx, ty), shown, HORIZONTAL_ALIGNMENT_LEFT,
		bubble.size.x - 36.0, 16, Color(0.95, 0.95, 1.0))
	if int(_typed) < full.length() or fmod(_blink, 1.0) < 0.5:
		var w := _font.get_string_size(shown, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		draw_rect(Rect2(tx + w + 2.0, ty - 13.0, 8.0, 15.0),
			Color(0.78, 0.72, 1.0, 0.9))

	# ── 提示 ──
	draw_string(_font, Vector2(size.x - 250.0, size.y - 12.0),
		"Space 换一句 · Esc 退出", HORIZONTAL_ALIGNMENT_LEFT, -1, 12,
		Color(0.55, 0.60, 0.70))

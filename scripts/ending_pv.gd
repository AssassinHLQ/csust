extends CanvasLayer
## 最终胜利后的黑底滚动署名。世界暂停，片尾使用独立的真实时间与音轨。

signal completed
signal returned

const CreditsData := preload("res://scripts/credits.gd")
const MusicLib := preload("res://scripts/music.gd")
const UiSkinLib := preload("res://scripts/ui_skin.gd")
const AUDIO := "res://assets/music/ending_theme.ogg"
const VICTORY_TEXT := "拯救长沙理工大学"
const VICTORY_SECONDS := 4.0
const FADE_SECONDS := 4.5
const END_HOLD := 4.8
const PAGE := Vector2(1280, 720)
enum SlideAxis { AUTO, HORIZONTAL, VERTICAL }
const SLIDES := [
	"res://assets/ending_pv/01_gamedev.jpg",
	"res://assets/ending_pv/02_aris.png",
	"res://assets/ending_pv/03_teaser.jpg",
	"res://assets/ending_pv/04_millenium_18.jpg",
	"res://assets/ending_pv/05_millenium_58.jpg",
	"res://assets/ending_pv/06_pv4.jpg",
	"res://assets/ending_pv/07_decagrammaton.jpg",
	"res://assets/ending_pv/08_bilibili_1169901954195783682.jpg",
	"res://assets/ending_pv/09_bilibili_1231877932869222409.jpg",
	"res://assets/ending_pv/10_bilibili_818141203480444931.jpg",
	"res://assets/ending_pv/11_bilibili_1271152264868790278.jpg",
	"res://assets/ending_pv/12_bilibili_1270410098810814499_a.png",
	"res://assets/ending_pv/13_bilibili_1270410098810814499_b.png",
	"res://assets/ending_pv/14_bilibili_1270410098810814499_c.png",
	"res://assets/ending_pv/15_bilibili_1168709572506943526.png",
	"res://assets/ending_pv/16_blue_archive_official_a.webp",
	"res://assets/ending_pv/17_blue_archive_official_b.webp",
	"res://assets/ending_pv/18_blue_archive_official_c.webp",
	"res://assets/ending_pv/19_blue_archive_official_d.jpg",
]
const SLIDE_SECONDS := 9.5
const SLIDE_CROPS := [
	Vector4(0.05, 0.0, 0.05, 0.0), Vector4(0.05, 0.0, 0.05, 0.0),
	Vector4(0.05, 0.0, 0.05, 0.0), Vector4(0.05, 0.0, 0.05, 0.0),
	Vector4(0.05, 0.0, 0.05, 0.0), Vector4(0.05, 0.0, 0.05, 0.0),
	Vector4(0.05, 0.0, 0.05, 0.0),
	Vector4(0.08, 0.0, 0.08, 0.0), Vector4(0.08, 0.0, 0.08, 0.0),
	Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO,
	Vector4(0.08, 0.0, 0.08, 0.0), Vector4.ZERO, Vector4.ZERO, Vector4.ZERO,
]
const SLIDE_AXES := [
	SlideAxis.VERTICAL, SlideAxis.VERTICAL, SlideAxis.VERTICAL, SlideAxis.VERTICAL,
	SlideAxis.VERTICAL, SlideAxis.VERTICAL, SlideAxis.VERTICAL, SlideAxis.AUTO, SlideAxis.AUTO,
	SlideAxis.AUTO, SlideAxis.AUTO, SlideAxis.AUTO, SlideAxis.AUTO,
	SlideAxis.AUTO, SlideAxis.AUTO, SlideAxis.AUTO, SlideAxis.AUTO, SlideAxis.AUTO,
	SlideAxis.AUTO,
]
const SLIDE_ZOOM := 1.08
const SLIDE_DURATIONS := [
	SLIDE_SECONDS, SLIDE_SECONDS, SLIDE_SECONDS, SLIDE_SECONDS, SLIDE_SECONDS,
	SLIDE_SECONDS, SLIDE_SECONDS, SLIDE_SECONDS, SLIDE_SECONDS, SLIDE_SECONDS,
	SLIDE_SECONDS, SLIDE_SECONDS, SLIDE_SECONDS, SLIDE_SECONDS, SLIDE_SECONDS,
	SLIDE_SECONDS, SLIDE_SECONDS, SLIDE_SECONDS, 12.0,
]

enum Phase { IDLE, VICTORY, FADE, CREDITS, COMPLETE, RETURN }
var phase := Phase.IDLE
var _elapsed := 0.0
var _roll_duration := 179.3
var _roll_distance := 0.0
var _last_usec := 0
var _started := false
var _owns_state := false
var _previous_pause := false
var _previous_music_hold := false
var _previous_mouse := Input.MOUSE_MODE_VISIBLE
var _previous_disable_3d := false
var _previous_music := ""
var _root: Control
var _page: Control
var _slide: TextureRect
var _slide_index := -1
var _pending_slide: int = -1
var _failed_slides: Dictionary[int, bool] = {}
var _slide_cache: Dictionary[int, Texture2D] = {}
var _black: ColorRect
var _victory: VBoxContainer
var _roll: VBoxContainer
var _end_card: VBoxContainer
var _skip: Button
var _music: AudioStreamPlayer
var _hidden_layers: Array[CanvasLayer] = []


static func slide_crop(index: int) -> Vector4:
	if index < 0 or index >= SLIDE_CROPS.size():
		return Vector4.ZERO
	return SLIDE_CROPS[index]


static func slide_duration(index: int) -> float:
	if index < 0 or index >= SLIDE_DURATIONS.size():
		return SLIDE_SECONDS
	return float(SLIDE_DURATIONS[index])


static func slide_start_time(index: int) -> float:
	var result := 0.0
	for i in range(clampi(index, 0, SLIDES.size())):
		result += slide_duration(i)
	return result


static func slide_total_duration() -> float:
	var result := 0.0
	for i in SLIDES.size():
		result += slide_duration(i)
	return result


static func slide_axis(index: int, image_size: Vector2, viewport_size: Vector2 = PAGE) -> int:
	if index >= 0 and index < SLIDE_AXES.size() and SLIDE_AXES[index] != SlideAxis.AUTO:
		return SLIDE_AXES[index]
	# Match the pan to the image shape after cropping.
	return SlideAxis.VERTICAL if image_size.x / image_size.y < viewport_size.x / viewport_size.y \
		else SlideAxis.HORIZONTAL


func start(world: Node, resume_track: String = "mondrian") -> void:
	if _started:
		return
	_started = true
	name = "EndingPV"
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_previous_pause = get_tree().paused
	_previous_mouse = Input.mouse_mode
	_previous_disable_3d = get_viewport().disable_3d
	_previous_music_hold = MusicLib.is_held()
	_previous_music = resume_track
	_owns_state = true
	MusicLib.hold(true)
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# 战斗 HUD、开发浮层和设置菜单都不应穿过黑底。
	for node in world.find_children("*", "CanvasLayer", true, false):
		var canvas := node as CanvasLayer
		if canvas != self and canvas.visible:
			_hidden_layers.append(canvas)
			canvas.hide()
	_build()
	phase = Phase.VICTORY
	_last_usec = Time.get_ticks_usec()
	print("[EndingPV] 最终胜利：" + VICTORY_TEXT)
	# 容器排版完成后再计算总路程，保证最后一条署名也完整滚出画面。
	await get_tree().process_frame
	await get_tree().process_frame
	_roll_distance = PAGE.y + _roll.size.y
	if _music.stream != null:
		_roll_duration = maxf(_music.stream.get_length() - END_HOLD, 1.0)
	print("[EndingPV] 署名 %d 条 / 路程 %.0f px / %.1f s / %.1f px/s" % [
		CreditsData.ENTRIES.size(), _roll_distance, _roll_duration,
		_roll_distance / _roll_duration])


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	_black = ColorRect.new()
	_black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_black.color = Color(0, 0, 0, 0.0)
	_root.add_child(_black)
	_page = Control.new()
	_page.size = PAGE
	_page.clip_contents = true
	_root.add_child(_page)
	_slide = TextureRect.new()
	_slide.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_slide.stretch_mode = TextureRect.STRETCH_SCALE
	_slide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slide.hide()
	_root.add_child(_slide)
	_root.move_child(_slide, _page.get_index())
	var font := UiSkinLib.ui_font()
	if font != null:
		var theme := Theme.new()
		theme.default_font = font
		_page.theme = theme
	_victory = VBoxContainer.new()
	_victory.position = Vector2(100, 285)
	_victory.size.x = 1080
	_victory.add_theme_constant_override("separation", 24)
	_page.add_child(_victory)
	_label(_victory, VICTORY_TEXT, 40, Color.WHITE)
	_roll = VBoxContainer.new()
	_roll.position = Vector2(100, PAGE.y)
	_roll.size.x = 1080
	_roll.add_theme_constant_override("separation", 18)
	_page.add_child(_roll)
	_label(_roll, "爱丽丝梦游长理", 42, Color.WHITE)
	_label(_roll, "署名与致谢", 24, Color(0.75, 0.8, 0.86))
	_gap(_roll, 70)
	for section in CreditsData.ending_sections():
		_label(_roll, section["group"], 30, Color(0.94, 0.86, 0.65))
		_gap(_roll, 14)
		for row in section["rows"]:
			var line := HBoxContainer.new()
			line.add_theme_constant_override("separation", 40)
			_roll.add_child(line)
			var works := _label(line, "\n".join(row["titles"]), 20, Color(0.68, 0.72, 0.78))
			works.custom_minimum_size.x = 425
			works.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			var names := VBoxContainer.new()
			names.custom_minimum_size.x = 615
			line.add_child(names)
			var author := _label(names, row["author"], 24, Color.WHITE)
			author.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			if not String(row["platform"]).is_empty():
				var platform := _label(names, row["platform"], 18, Color(0.7, 0.76, 0.82))
				platform.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			for source in row["sources"]:
				var source_label := _label(names, "来源：" + source, 15, Color(0.75, 0.8, 0.85))
				source_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_gap(_roll, 48)
	_label(_roll, "免责声明", 28, Color(0.94, 0.86, 0.65))
	_label(_roll, CreditsData.DISCLAIMER, 23, Color(0.8, 0.82, 0.86))
	_gap(_roll, 80)
	_label(_roll, "也谢谢你，老师。", 36, Color.WHITE)
	_label(_roll, "感谢游玩", 24, Color(0.75, 0.8, 0.86))
	_gap(_roll, 60)
	_end_card = VBoxContainer.new()
	_end_card.position = Vector2(240, 265)
	_end_card.size.x = 800
	_end_card.add_theme_constant_override("separation", 28)
	_end_card.hide()
	_page.add_child(_end_card)
	_label(_end_card, VICTORY_TEXT, 40, Color.WHITE)
	var back := Button.new()
	back.text = "返回校园"
	back.custom_minimum_size.y = 52
	back.add_theme_font_size_override("font_size", 24)
	back.add_theme_color_override("font_color", Color.WHITE)
	back.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.92))
	back.add_theme_constant_override("shadow_offset_x", 2)
	back.add_theme_constant_override("shadow_offset_y", 2)
	back.pressed.connect(return_to_campus)
	_end_card.add_child(back)
	_skip = Button.new()
	_skip.text = "跳过片尾"
	_skip.position = Vector2(1080, 657)
	_skip.size = Vector2(150, 40)
	_skip.modulate.a = 0.55
	_skip.add_theme_color_override("font_color", Color.WHITE)
	_skip.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.92))
	_skip.add_theme_constant_override("shadow_offset_x", 2)
	_skip.add_theme_constant_override("shadow_offset_y", 2)
	_skip.focus_mode = Control.FOCUS_NONE
	_skip.hide()
	_skip.pressed.connect(_finish_credits)
	_page.add_child(_skip)
	_music = AudioStreamPlayer.new()
	_music.bus = "Master"
	_music.volume_db = -7.0
	add_child(_music)
	if ResourceLoader.exists(AUDIO):
		# 独立副本，不能改变资源缓存中的循环参数。
		_music.stream = (load(AUDIO) as AudioStream).duplicate()
		if _music.stream is AudioStreamOggVorbis:
			(_music.stream as AudioStreamOggVorbis).loop = false
	_layout()
	_request_slide(0)
	get_viewport().size_changed.connect(_layout)


func _request_slide(index: int) -> void:
	if _pending_slide != -1 or _slide_cache.has(index) or _failed_slides.has(index):
		return
	var path: String = SLIDES[index]
	# 片尾图片来自用户桌面，直接读取常规图片格式，不依赖编辑器是否已经
	# 完成 .import 扫描。这样新增的 JPG、PNG、WebP 在首次运行也能出现。
	var image: Image = Image.new()
	if FileAccess.file_exists(path) and image.load(ProjectSettings.globalize_path(path)) == OK:
		_slide_cache[index] = ImageTexture.create_from_image(image)
	elif ResourceLoader.exists(path) and ResourceLoader.load_threaded_request(path, "Texture2D") == OK:
		_pending_slide = index
	else:
		_failed_slides[index] = true


func _collect_slide(wanted: int) -> void:
	if _pending_slide == -1:
		return
	var path: String = SLIDES[_pending_slide]
	var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(path)
	if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return
	if status == ResourceLoader.THREAD_LOAD_LOADED or status == ResourceLoader.THREAD_LOAD_FAILED:
		var texture: Texture2D = ResourceLoader.load_threaded_get(path) as Texture2D
		if texture == null:
			_failed_slides[_pending_slide] = true
		elif _pending_slide == wanted:
			_slide_cache[_pending_slide] = texture
	else:
		_failed_slides[_pending_slide] = true
	_pending_slide = -1


static func _discard_slide_request(tree: SceneTree, path: String) -> void:
	var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(path)
	while status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await tree.process_frame
		status = ResourceLoader.load_threaded_get_status(path)
	if status == ResourceLoader.THREAD_LOAD_LOADED or status == ResourceLoader.THREAD_LOAD_FAILED:
		ResourceLoader.load_threaded_get(path)


func _release_slides() -> void:
	_slide_cache.clear()
	if _pending_slide != -1:
		_discard_slide_request(get_tree(), SLIDES[_pending_slide])
		_pending_slide = -1


func _update_slide(seconds: float) -> void:
	var total_duration := slide_total_duration()
	var cursor := fmod(maxf(seconds, 0.0), total_duration)
	var index := 0
	var slide_progress := 0.0
	for i in SLIDES.size():
		var duration := slide_duration(i)
		if cursor < duration:
			index = i
			slide_progress = cursor / duration
			break
		cursor -= duration
	var next_index: int = (index + 1) % SLIDES.size()
	_collect_slide(index if index != _slide_index else next_index)
	if index != _slide_index:
		# Keep the displayed image until its replacement is ready.
		for cached_index: int in _slide_cache.keys():
			if cached_index != _slide_index and cached_index != index:
				_slide_cache.erase(cached_index)
		_request_slide(index)
		var texture: Texture2D = _slide_cache.get(index)
		if texture == null:
			return
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		var size := texture.get_size()
		var crop := slide_crop(index)
		atlas.region = Rect2(
			size.x * crop.x,
			size.y * crop.y,
			size.x * (1.0 - crop.x - crop.z),
			size.y * (1.0 - crop.y - crop.w))
		_slide.texture = atlas
		_slide_cache.erase(_slide_index)
		_slide_index = index
		_slide.show()
		_request_slide(next_index)
	var image_size := _slide.texture.get_size()
	var viewport_size := get_viewport().get_visible_rect().size
	var axis := slide_axis(index, image_size, viewport_size)
	# Cover the viewport and keep enough overscan to make even near-16:9 slides visibly move.
	var scale_factor := maxf(viewport_size.x / image_size.x, viewport_size.y / image_size.y) * SLIDE_ZOOM
	_slide.size = image_size * scale_factor
	var overflow := _slide.size.y - viewport_size.y if axis == SlideAxis.VERTICAL \
		else _slide.size.x - viewport_size.x
	if axis == SlideAxis.VERTICAL:
		_slide.position = Vector2((viewport_size.x - _slide.size.x) * 0.5, -overflow * slide_progress)
	else:
		_slide.position = Vector2(-overflow * slide_progress, (viewport_size.y - _slide.size.y) * 0.5)


func _label(parent: Node, text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.92))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _gap(parent: Node, height: float) -> void:
	var space := Control.new()
	space.custom_minimum_size.y = height
	parent.add_child(space)


func _layout() -> void:
	var viewport := get_viewport().get_visible_rect().size
	var fit := minf(viewport.x / PAGE.x, viewport.y / PAGE.y)
	_page.scale = Vector2.ONE * fit
	_page.position = (viewport - PAGE * fit) * 0.5


func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	var seconds := float(now - _last_usec) / 1000000.0
	_last_usec = now
	_advance(seconds)


## 以真实秒推进；F6 游戏倍速和帧率不改变片尾节奏。
func _advance(seconds: float) -> void:
	if phase == Phase.IDLE or phase == Phase.COMPLETE:
		return
	_elapsed += seconds
	match phase:
		Phase.VICTORY:
			if _elapsed >= VICTORY_SECONDS:
				_elapsed -= VICTORY_SECONDS
				phase = Phase.FADE
		Phase.FADE:
			var ratio := clampf(_elapsed / FADE_SECONDS, 0.0, 1.0)
			_black.color.a = lerpf(0.0, 1.0, smoothstep(0.0, 1.0, ratio))
			_victory.modulate.a = 1.0 - smoothstep(0.25, 0.95, ratio)
			if _elapsed >= FADE_SECONDS:
				_elapsed = 0.0
				phase = Phase.CREDITS
				_roll_distance = PAGE.y + _roll.get_combined_minimum_size().y
				_victory.hide()
				_roll.show()
				_update_slide(0.0)
				# 黑底正片期间停掉校园的3D绘制，保留滚动署名与音频。
				get_viewport().disable_3d = true
				Sfx.stop_all()
				if _music.stream != null:
					_music.play()
		Phase.CREDITS:
			_update_slide(_elapsed)
			_roll.position.y = PAGE.y - _roll_distance * minf(_elapsed / _roll_duration, 1.0)
			_skip.visible = _elapsed >= 5.0
			if _elapsed >= _roll_duration:
				_finish_credits()
		Phase.RETURN:
			_root.modulate.a = 1.0 - clampf(_elapsed / 1.5, 0.0, 1.0)
			if _elapsed >= 1.5:
				_restore_state()
				returned.emit()
				queue_free()


func _input(event: InputEvent) -> void:
	# 不让击杀时还按着的开火/空格误跳片尾，也不让 Esc 打开隐藏菜单。
	if event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion:
		if phase == Phase.COMPLETE and event.is_action_pressed("ui_accept"):
			return_to_campus()
		get_viewport().set_input_as_handled()


func _finish_credits() -> void:
	if phase != Phase.CREDITS:
		return
	phase = Phase.COMPLETE
	_roll.hide()
	_skip.hide()
	_slide.hide()
	_slide.texture = null
	_release_slides()
	_end_card.show()
	completed.emit()


func return_to_campus() -> void:
	if phase != Phase.COMPLETE:
		return
	phase = Phase.RETURN
	_elapsed = 0.0
	_music.stop()
	_end_card.hide()
	get_viewport().disable_3d = _previous_disable_3d
	for canvas in _hidden_layers:
		if is_instance_valid(canvas):
			canvas.show()
	print("[EndingPV] 返回校园")


func _restore_state() -> void:
	if not _owns_state:
		return
	_owns_state = false
	get_tree().paused = _previous_pause
	get_viewport().disable_3d = _previous_disable_3d
	MusicLib.hold(_previous_music_hold)
	if not _previous_music_hold and not _previous_music.is_empty():
		MusicLib.play(_previous_music)
	for canvas in _hidden_layers:
		if is_instance_valid(canvas):
			canvas.show()
	Input.mouse_mode = _previous_mouse
	# 后台探针/未聚焦窗口永远不能捕获鼠标。
	if OS.get_cmdline_user_args().has("--no-capture") or not DisplayServer.window_is_focused():
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _exit_tree() -> void:
	_release_slides()
	_restore_state()

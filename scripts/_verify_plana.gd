extends SceneTree
## 验证普拉娜独立页面的视频和对话。

const OFF := preload("res://scripts/offscreen_window.gd")
const VP := Vector2i(1280, 720)

var _pass := 0
var _fail := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await OFF.apply(self, Vector2i(900, 720))
	for _i in 3:
		await process_frame
	print("═══ 普拉娜视频播放 · 独立验收 ═══\n")

	var page := PlanaPage.new()
	page.name = "PlanaPage"
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(page)
	# 模拟 SubViewport 的尺寸（真实场景里是 PRESET_FULL_RECT 撑满 1280×720）
	page.set_deferred("size", Vector2(VP))
	await _wait(4)
	page.size = Vector2(VP)

	page.open()
	await _wait(4)
	_check(page.visible, "open() 之后可见")
	var video: VideoStreamPlayer = page.get("_video") as VideoStreamPlayer
	_check(video != null and video.stream != null and video.is_playing(), "视频已开始播放")
	if video != null:
		_check(video.loop and video.material is ShaderMaterial, "循环播放并使用透明度着色器")
		_check(video.get_video_texture().get_width() > 0 and video.size.x > 0.0, "视频纹理和布局有效")
		var began: float = video.stream_position
		await create_timer(0.3).timeout
		_check(video.stream_position > began, "视频播放时间前进")

	# 台词打字
	var ty0 := float(page.get("_typed"))
	await _wait(20)
	var ty1 := float(page.get("_typed"))
	_check(ty1 >= ty0, "台词在打字（%.1f → %.1f）" % [ty0, ty1])

	await _shot("plana_a")
	await _wait(45)
	await _shot("plana_b")

	# Esc 关闭
	#
	# ⚠️ 必须先把 `close_requested` 接上 `close()` —— 真实接线在
	#    `hut_computer._close_plana()` 里，这个独立探针没有那个上层，
	#    不接的话按 Esc 只会发信号、没人收，页面照样可见（第一版就是这条红）。
	page.close_requested.connect(page.close)
	var e := InputEventKey.new()
	e.pressed = true
	e.keycode = KEY_ESCAPE
	page.feed(e)
	await _wait(3)
	_check(not page.visible, "Esc 关闭")
	_check(page.get("_video") == null, "关闭时释放视频播放器")

	_summary()
	quit(0 if _fail == 0 else 1)


func _wait(n: int) -> void:
	for _i in n:
		await process_frame


func _shot(name: String) -> void:
	var out := ProjectSettings.globalize_path("res://").path_join("..").simplify_path() \
		.path_join("_arisu_captures").path_join("_plana")
	DirAccess.make_dir_recursive_absolute(out)
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join("%s.png" % name))
	print("  [img] %s" % out.path_join("%s.png" % name))


func _check(ok: bool, what: String) -> void:
	if ok:
		_pass += 1
		print("  ✓ %s" % what)
	else:
		_fail += 1
		print("  ✗ %s" % what)


func _summary() -> void:
	print("\n═══ 通过 %d / 失败 %d ═══" % [_pass, _fail])

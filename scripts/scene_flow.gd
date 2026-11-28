extends RefCounted
## 场景切换的唯一入口：淡出 → 换场景 → 淡入，并记录显存。
##
## 为什么用 `SceneTree.change_scene_to_file()`，而不是「隐藏旧场景、叠加新场景」：
## 用户 2026-10-27 的要求是「进入下一个场景得去除上一个场景加载的东西，
## 这样子显存不会爆炸」。换场景时 SceneTree 会把**旧场景整棵树**从根节点摘下并
## `free`：
##   · 旧场景里的网格 / 材质 / 纹理引用计数归零，GPU 资源随之释放；
##   · 画室609 的泼溅节点走 `_exit_tree()`，GDGS 的合并缓冲按剩余节点重建；
##   · 工程里没有 static 变量按住 `GaussianResource`（`sog_runtime.gd` 的缓存
##     只落磁盘 user://splat_cache，不留在内存），所以点数据会被真正回收。
## 换句话说，显存是**掉下来**的，而不是只把节点设成 `visible = false`。
##
## 本脚本**不是 autoload**（用户不让动 project.godot），靠 `preload` + `static`
## 在场景之间共享状态：脚本资源本身常驻，static 变量换场景后仍然有效。
##
## 用法：
##   入口节点（`scene_gate.gd`）调用 `switch_scene(target, spawn_gate, gate_id)`；
##   目标场景在自己的 `_ready()` 里调用 `consume_entry()` 取落点，然后
##   `find_gate()` + `arrival_point()` 把玩家放到门前。

const GATE_GROUP := "scene_gates"
const FADE_OUT_SECONDS := 0.28
const FADE_IN_SECONDS := 0.32
## 换完场景后再等这么久记一次显存：GPU 资源释放 / GDGS 缓冲重建不在同一帧
const SETTLE_SECONDS := 0.75

## 正在切换（淡出中 / 新场景还没就绪）。入口节点用它屏蔽重复触发。
static var switching := false
## 当前场景是不是「从别的场景进来的」。目标场景 `consume_entry()` 后清掉。
static var entered_via_gate := false
## 目标场景里要落在哪个门前（门节点的 `gate_id`；空 = 用目标场景自己的出生点）
static var pending_spawn := ""
## 触发这次切换的门（只用于日志，方便对账）
static var last_from_gate := ""


## 目标场景调用：取出「从哪个门进来」，并清掉状态。没经过门就返回空字典。
static func consume_entry() -> Dictionary:
	if not entered_via_gate:
		return {}
	entered_via_gate = false
	var entry := {"gate": pending_spawn}
	pending_spawn = ""
	return entry


## 按 `gate_id` 找场上的门节点。找不到返回 null。
static func find_gate(root: Node, gate_id: String) -> Node3D:
	if root == null or gate_id.is_empty() or root.get_tree() == null:
		return null
	for n in root.get_tree().get_nodes_in_group(GATE_GROUP):
		if not is_instance_valid(n):
			continue
		if not n.has_method("arrival_point"):
			continue
		if String(n.get("gate_id")) == gate_id:
			return n as Node3D
	return null


## 切场景。`spawn_gate` 是目标场景里的落点门 id；`from_gate` 是本门的 id。
## `preload_splats` = 黑屏期间把目标场景的高斯泼溅**加载完再淡入**。
## 泼溅的点数据上传（GDGS 合并 + GPU buffer）在主线程上要 1~2 s，
## 放到进场后再加载就是一次肉眼可见的卡顿；藏在「载入中……」后面就只剩多等一会儿。
static func switch_scene(path: String, spawn_gate: String, from_gate: String,
		preload_splats := false) -> void:
	if switching:
		return
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	if path.is_empty() or not ResourceLoader.exists(path):
		push_warning("[SceneFlow] 目标场景不存在：%s" % path)
		return

	switching = true
	pending_spawn = spawn_gate
	last_from_gate = from_gate
	entered_via_gate = true
	report_memory("切换前（%s → %s）" % [from_gate, path])

	var overlay := _make_overlay(tree)
	var rect := overlay.get_child(0) as ColorRect
	var loading := overlay.get_node_or_null("Loading") as Label
	var out := tree.create_tween()
	out.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	out.tween_property(rect, "color:a", 1.0, FADE_OUT_SECONDS)
	await out.finished

	# ⚠️ 顺序很重要：**先 free 旧场景，再加载新场景**。
	#    `SceneTree.change_scene_to_file()` 是先 `load()` 新场景（.tscn 里所有
	#    ext_resource 的网格/纹理此刻就进显存）再 free 旧的 —— 两个场景会同时
	#    各占一份显存。现在下一关还小看不出差别；等下一关也挂一份几 GiB 的泼溅时，
	#    那个瞬时峰值正好会撞上「显存爆炸」。所以这里手动先把旧的摘掉。
	var old := tree.current_scene
	var old_path := old.scene_file_path if old != null else ""
	# ⚠️ GGS 校园（`campus_ggs.gd`）自己那份显存**必须在 free 旧树之后再放**：
	#    它手里握着 `Texture2DRD` + 光栅器 context，`queue_free()` 只摘树，
	#    真正的 RID 要等 `_exit_tree()` 之后、且不等 GC 才落下来。
	var ggs := old.get_node_or_null("CampusGGS") if old != null else null
	if old != null:
		old.queue_free()
		await tree.process_frame
		await tree.process_frame
	# 旧场景 free 完了，但它留下的 GPU 缓冲还没还 —— 见下面 `_release_backend_gpu()`。
	if ggs != null and is_instance_valid(ggs) and ggs.has_method("release_gpu_for_scene_change"):
		ggs.call("release_gpu_for_scene_change")
	_release_backend_gpu()
	report_memory("旧场景已释放（%s）" % old_path)
	if loading != null:
		loading.visible = true
	var load_start: int = Time.get_ticks_msec()
	var request: Error = ResourceLoader.load_threaded_request(path, "PackedScene", true)
	var packed: PackedScene
	if request == OK:
		var progress: Array = []
		var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(path, progress)
		while status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			if loading != null and not progress.is_empty():
				loading.text = "载入中…… %d%%" % int(float(progress[0]) * 100.0)
			await tree.process_frame
			status = ResourceLoader.load_threaded_get_status(path, progress)
		if status == ResourceLoader.THREAD_LOAD_LOADED or status == ResourceLoader.THREAD_LOAD_FAILED:
			packed = ResourceLoader.load_threaded_get(path) as PackedScene
	print("[SceneFlow] 后台读取场景 %d ms" % (Time.get_ticks_msec() - load_start))
	var instantiate_start: int = Time.get_ticks_msec()
	var err: Error = tree.change_scene_to_packed(packed) if packed != null else ERR_CANT_OPEN
	if err != OK:
		push_error("[SceneFlow] 换场景失败（%s）：%s" % [error_string(err), path])
		switching = false
		entered_via_gate = false
		pending_spawn = ""
		# 旧场景已经 free 了，新场景又没加载起来 —— 把原场景装回去，别把玩家晾在黑屏里
		if not old_path.is_empty():
			push_warning("[SceneFlow] 恢复原场景：%s" % old_path)
			tree.change_scene_to_file(old_path)
			await tree.process_frame
			await tree.process_frame
		var back := tree.create_tween()
		back.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		back.tween_property(rect, "color:a", 0.0, FADE_IN_SECONDS)
		await back.finished
		overlay.queue_free()
		return

	# 换场景是延迟执行的：等两帧让新场景真正成为 current_scene
	await tree.process_frame
	await tree.process_frame
	report_memory("切换后（%s）" % path)
	print("[SceneFlow] 场景实例化及就绪 %d ms" % (Time.get_ticks_msec() - instantiate_start))
	if preload_splats:
		# 预载时 `_load_splats_behind_fade` 已经把「等泼溅就绪」这件事做完了，
		# 不用再空等 SETTLE_SECONDS。
		await _load_splats_behind_fade(tree)
	else:
		# GPU 资源的释放 / GDGS 缓冲重建会晚一点，再记一次
		await tree.create_timer(SETTLE_SECONDS, true).timeout
		report_memory("切换后 %.2f s" % SETTLE_SECONDS)

	var fade := tree.create_tween()
	fade.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade.tween_property(rect, "color:a", 0.0, FADE_IN_SECONDS)
	await fade.finished
	overlay.queue_free()
	switching = false


## 把「后端常驻」的那块 GPU 缓冲**当帧**还掉（切场景用）。
##
## ── 为什么光 `queue_free()` 不够（2026-11-07 用户：「进入第二场景不释放第一场景的显存」）──
## 用户看到的真实现象（`logs\godot.log`，进入 `next_level.tscn` 那一次）：
##   ```
##   切换前          VRAM 2152.3 MiB（纹理 579.7 / 缓冲 1306.1）
##   旧场景已释放     VRAM 1731.7 MiB（纹理 179.8 / 缓冲 1285.4）   ← 纹理掉了 400，缓冲只掉 21
##   切换后          VRAM 1741.5 MiB（纹理 188.2 / 缓冲 1286.8）
##   ```
## 也就是说网格/纹理确实跟着旧场景释放了，但**「缓冲」这一栏从 1306 到 1287，之后
## 一直纹丝不动**。原因有两个，都要单独收拾：
##
##  ① **GDGS Compute 管理器的 splats 缓冲**：渲染管理器挂在本场景树的 `root` 下
##     （`gaussian_compute_backend.gd::_ensure_manager()`），`change_scene_to_file()`
##     不动 root，所以它跨场景常驻。注册表点数归零后 `cleanup_all()` 会触发，
##     但那只是丢掉 `context` 引用 —— RID 还攒在 `deletion_queue` 里等
##     `NOTIFICATION_PREDELETE`，真正落显存得等 GC。
##  ② **GGS 校园光栅器**：粗层 153 万点一份 656 MB、细层再加几百 MB，
##     同理要等 GC 才还（走 `campus_ggs.gd::release_gpu_for_scene_change()`）。
##
## ── 时机 ──
## 只在「旧场景已经 free、新场景还没 `load()`」这个空档调：
##   · 早了：旧场景还活着，泼溅节点还在往那套缓冲里写，提前还 = 正在用的资源被释放；
##   · 晚了：`change_scene_to_file()` 已经把新场景的纹理/网格塞进同一个 device，
##           两份同时在线，峰值又回去了。
## 两个后端都自带「下一次渲染整份重注入」（`request_rearm()`），所以放完不会
## 让新场景的泼溅永远不显示。
##
## ⚠️ GGS 校园不走这里：它挂在**当前场景**下（`next_level.gd` 的 `CampusGGS`），
##    由 `switch_scene()` 在 free 旧树之后单独调
##    `campus_ggs.gd::release_gpu_for_scene_change()`。
static func _release_backend_gpu() -> void:
	var before := _vram_line()
	var gdgs := load("res://addons/gdgs/runtime/render/backend/gaussian_backend_selector.gd")
	if gdgs != null and gdgs.has_method("release_gpu"):
		gdgs.call("release_gpu")
	print("[SceneFlow] 后端 GPU 缓冲已当帧释放（GDGS）：VRAM %.1f → %.1f MiB"
		% [before, _vram_line()])


## 只看显存总量（MiB），给上面的对账用
static func _vram_line() -> float:
	return float(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)) / 1048576.0


## 黑屏还没撤的时候，把目标场景里的泼溅全部加载完（含主线程那 1~2 s 的
## GDGS 合并 / 上传）。加载期间画面是「载入中……」，玩家不会看到卡顿。
static func _load_splats_behind_fade(tree: SceneTree) -> void:
	var scene := tree.current_scene
	if scene == null:
		return
	# ⚠️ 不能用 `find_children("*", "SplatScene")`：类型过滤走 `is_class()`，
	#    只认引擎内置类，脚本的 `class_name SplatScene` 不算。按方法名递归找。
	var splats: Array[Node] = []
	var stack: Array[Node] = [scene]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n.has_method("force_start") and n.has_method("is_ready") 				and n.get("preload_on_gate") == true:
			splats.append(n)
		for c in n.get_children():
			stack.append(c)
	if splats.is_empty():
		return
	var t0 := Time.get_ticks_msec()
	for s in splats:
		s.call("force_start")
	while float(Time.get_ticks_msec() - t0) / 1000.0 < 20.0:
		var done := true
		for s in splats:
			if s.call("is_ready") != true and s.get("load_failed") != true:
				done = false
				break
		if done:
			break
		await tree.process_frame
	print("[SceneFlow] 泼溅预载（黑屏内）%.1f s：%d 份" % [
		float(Time.get_ticks_msec() - t0) / 1000.0, splats.size()])
	report_memory("泼溅预载后")


## 把显存 / 资源数打到日志。窗口模式才有意义（headless 下这些值恒为 0）。
static func report_memory(tag: String) -> void:
	var vram := float(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)) / 1048576.0
	var tex := float(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)) / 1048576.0
	var buf := float(Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED)) / 1048576.0
	var objs := int(Performance.get_monitor(Performance.OBJECT_COUNT))
	var nodes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	print("[SceneFlow] %s：VRAM %.1f MiB（纹理 %.1f / 缓冲 %.1f）｜对象 %d、节点 %d"
		% [tag, vram, tex, buf, objs, nodes])


## 黑幕挂在 `root`（Window）下，而不是当前场景下：换场景只换 current_scene，
## root 不动，所以淡入那一段不会被跟着 free 掉。
static func _make_overlay(tree: SceneTree) -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.name = "SceneFlowFade"
	layer.layer = 128
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child(layer)
	var rect := ColorRect.new()
	rect.name = "Fade"
	rect.color = Color(0.0, 0.0, 0.0, 0.0)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# 全黑后显示后台加载进度。
	var loading := Label.new()
	loading.name = "Loading"
	loading.text = "载入中……"
	loading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	loading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	loading.add_theme_font_size_override("font_size", 22)
	loading.add_theme_color_override("font_color", Color(0.82, 0.88, 1.0, 0.92))
	loading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loading.visible = false
	layer.add_child(loading)
	loading.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return layer

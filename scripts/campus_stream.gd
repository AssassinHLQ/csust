extends "res://scripts/splat_scene.gd"
## Runtime campus venue. The source-to-world frame is shared with the scan collision.

const Builder := preload("res://scripts/campus_sog_lod.gd")
const StreamNode := preload("res://addons/gdgs/runtime/nodes/gaussian_stream_node.gd")
const StreamPack := preload("res://addons/gdgs/runtime/stream/gaussian_stream_pack.gd")

@export var source_to_local: Transform3D = Transform3D.IDENTITY
@export_range(16, 4096, 1) var stream_budget_nodes: int = 192
@export_range(0.5, 64.0, 0.5) var stream_sse: float = 1.0

var _pack: GaussianStreamPack
var _ready_for_view: bool = false
var _from_cache: bool = false


func _ready() -> void:
	super._ready()
	unload_outside_room = false


func start() -> void:
	if _cli_skipped or loading or load_failed or is_instance_valid(splat_node):
		return
	if DisplayServer.get_name() == "headless" or Engine.is_editor_hint():
		return
	if not FileAccess.file_exists(sog_path):
		load_failed = true
		failed.emit("找不到原始校园 SOG：" + sog_path)
		return
	loading = true
	_start_ms = Time.get_ticks_msec()
	_thread = Thread.new()
	var error: Error = _thread.start(_worker.bind(sog_path), Thread.PRIORITY_LOW)
	if error != OK:
		_thread = null
		load_failed = true
		loading = false
		failed.emit("无法启动校园 LOD 构建线程")


func load_now(progress_cb: Callable = Callable()) -> Dictionary:
	_start_ms = Time.get_ticks_msec()
	var report: Callable = progress_cb if progress_cb.is_valid() else _on_progress_from_thread
	var result: Dictionary = Builder.new().get_or_build(sog_path, report, Callable())
	_finish(result)
	return result


func _worker(source: String) -> void:
	var mutex: Mutex = _mutex
	var result: Dictionary = Builder.new().get_or_build(source,
		_on_progress_from_thread, _should_abort_worker, cache_mode == "refresh")
	mutex.lock()
	_result = result
	mutex.unlock()


func _finish(result: Dictionary) -> void:
	if not bool(result.get("ok", false)):
		loading = false
		load_failed = true
		failed.emit(str(result.get("message", "校园 LOD 构建失败")))
		push_error(str(result.get("message", "校园 LOD 构建失败")))
		return
	_pack = StreamPack.new()
	if _pack.load_from(result["manifest"]) != OK:
		loading = false
		load_failed = true
		failed.emit("无法打开校园 LOD 缓存")
		return
	_from_cache = result["from_cache"]
	splat_center = result["center"]
	splat_aabb = _pack.world_aabb
	point_count = _pack.source_splats
	var stream := StreamNode.new()
	stream.name = "GaussianStream"
	stream.budget_nodes = stream_budget_nodes
	stream.max_sse = stream_sse
	stream.max_loads_per_frame = 8
	stream.stream_pack = _pack
	splat_node = stream
	apply_transform()
	_update_inside_hide()
	add_child(stream)
	load_phase = "按视角加载校园"
	load_ratio = maxf(load_ratio, 0.99)


func _process(delta: float) -> void:
	super._process(delta)
	if _ready_for_view or not is_instance_valid(splat_node):
		return
	var state: Dictionary = splat_node.stats()
	if int(state.get("resident_splats", 0)) <= 0:
		return
	_ready_for_view = true
	loading = false
	load_ratio = 1.0
	load_phase = "done"
	elapsed_seconds = float(Time.get_ticks_msec() - _start_ms) / 1000.0
	print("[CampusStream] %d original points, %d LOD nodes, cache=%s, %.1f s" % [
		point_count, _pack.node_count, _from_cache, elapsed_seconds])
	loaded.emit({"point_count": point_count, "aabb": splat_aabb,
		"content_world": content_world_aabb(), "elapsed": elapsed_seconds,
		"source": sog_path, "from_cache": _from_cache, "renderer": "godot-gsplat-stream"})


func _apply_unload_setting() -> void:
	# The stream already releases view-dependent residency. Do not apply the
	# indoor room unload rule to the campus.
	unload_outside_room = false


func _on_load_progress(phase: String, done: int, total: int) -> void:
	if phase == "index" or phase == "write_lod":
		load_phase = phase
		load_ratio = maxf(load_ratio, 0.96 if phase == "index" else 0.98)
	else:
		super._on_load_progress(phase, done, total)


func apply_transform() -> void:
	if is_instance_valid(splat_node):
		splat_node.transform = source_to_local.translated_local(splat_center)


func is_ready() -> bool:
	return _ready_for_view


func content_world_aabb() -> AABB:
	return splat_node.global_transform * splat_aabb if is_instance_valid(splat_node) else AABB()


func content_top_y() -> float:
	return content_world_aabb().end.y


func debug_state() -> Dictionary:
	var state: Dictionary = {}
	if is_instance_valid(splat_node):
		state = splat_node.stats()
		state["selections"] = splat_node.get_stream_runtime().selections
	state.merge({"renderer": "godot-gsplat-stream", "lod_enabled": true,
		"source_splats": point_count, "from_cache": _from_cache})
	return state

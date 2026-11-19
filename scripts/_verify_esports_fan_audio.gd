extends SceneTree
## 电竞房小房间风扇环境音自检：循环、距离音量与坦克小游戏静音。

var _room: Node3D
var _storage: Node
var _listener: Node3D
var _fan: AudioStreamPlayer3D
var _frame_count := 0
var _checks := 0
var _fails := 0


func _initialize() -> void:
	call_deferred("_start")


func _start() -> void:
	var packed := load("res://scenes/esports_room.tscn") as PackedScene
	_check(packed != null, "电竞房场景能加载")
	if packed == null:
		_finish()
		return
	_room = packed.instantiate() as Node3D
	root.add_child(_room)
	_listener = Node3D.new()
	_listener.name = "FanAudioTestListener"
	_listener.add_to_group("player")
	root.add_child(_listener)


func _process(_delta: float) -> bool:
	_frame_count += 1
	if _frame_count > 120:
		_check(false, "风扇音源在 120 帧内建成")
		_finish()
		return true
	if _fan != null:
		return false
	_storage = _room.get_node_or_null("HardwareStorageRoom")
	if _storage == null or not is_instance_valid(_storage):
		return false
	_fan = _storage.get_node_or_null("BoxFanAmbience") as AudioStreamPlayer3D
	if _fan == null:
		return false

	var stream := _fan.stream as AudioStreamOggVorbis
	_check(stream != null and stream.loop, "12.5 秒 Ogg 风扇片段启用循环")
	_listener.global_position = _fan.global_position
	_storage.call("_process", 1.0 / 60.0)
	_check(_fan.playing and absf(_fan.volume_db) < 0.1, "靠近风扇时声音启动并达到近距离音量")
	_listener.global_position = _fan.global_position + Vector3(_fan_radius() * 0.5, 0.0, 0.0)
	_storage.call("_process", 1.0 / 60.0)
	_check(_fan.playing and _fan.volume_db < -4.0, "距离增加后音量下降")
	_storage.call("set_minigame_suppressed", true)
	_storage.call("_process", 1.0 / 60.0)
	_check(not _fan.playing and _fan.volume_db <= -80.0, "坦克小游戏期间风扇声停止")
	_storage.call("set_minigame_suppressed", false)
	_listener.global_position = _fan.global_position + Vector3(_fan_radius(), 0.0, 0.0)
	_storage.call("_process", 1.0 / 60.0)
	_check(not _fan.playing, "离开五米范围后风扇声停止")
	_finish()
	return true


func _fan_radius() -> float:
	return float(_storage.get_script().get_script_constant_map().get("FAN_AUDIBLE_RADIUS", 0.0))


func _check(ok: bool, description: String) -> void:
	_checks += 1
	if not ok:
		_fails += 1
		push_error("[esports-fan] FAIL: " + description)
	else:
		print("[esports-fan] PASS: " + description)


func _finish() -> void:
	print("[esports-fan] %d checks, %d failures" % [_checks, _fails])
	if is_instance_valid(_room):
		_room.queue_free()
	quit(1 if _fails > 0 else 0)

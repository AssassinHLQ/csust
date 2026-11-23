@tool
extends Node3D
## Compact hardware display for the esports room's storage alcove.

const PC_RIG := preload("res://scenes/pc_5090_rig.tscn")
const DESK_MODEL := preload("res://models/keyboard_computer_desk/source/keyboard_computer_desk.glb")
const MONITOR_MODEL := preload("res://models/monitor/monitor.glb")
const INDUSTRIAL_FAN_PATH := "res://models/industrial_fan/a_windy_day.glb"
const BOX_FAN_STREAM := preload("res://assets/sfx/boxfan_pixabay_359880.ogg")
const ROOM_CENTER_LOCAL := Vector3(-0.935, 2.9333, 4.63)
const ROOM_FLOOR_Y := 0.465
const FAN_AUDIBLE_RADIUS := 5.0
const FAN_MIN_DB := -80.0

var _built := false
var _collision: StaticBody3D
var _mat_metal: StandardMaterial3D
var _mat_case: StandardMaterial3D
var _mat_led: StandardMaterial3D
var _mat_screen: StandardMaterial3D
var _fan_player: AudioStreamPlayer3D
var _minigame_suppressed := false
var _fan_frames: Array[Node3D] = []
var _fan_frame_time := 0.0


func _ready() -> void:
	add_to_group("esports_storage_room_audio")
	call_deferred("_build")


func _process(_delta: float) -> void:
	_update_fan_animation(_delta)
	if _fan_player == null or not is_instance_valid(_fan_player):
		return
	if _minigame_suppressed or not is_visible_in_tree():
		_stop_fan_audio()
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		_stop_fan_audio()
		return
	var distance := player.global_position.distance_to(_fan_player.global_position)
	if distance >= FAN_AUDIBLE_RADIUS:
		_stop_fan_audio()
		return
	var proximity := clampf(1.0 - distance / FAN_AUDIBLE_RADIUS, 0.0, 1.0)
	var gain := pow(proximity, 1.35)
	if not _fan_player.playing:
		_fan_player.play()
	_fan_player.volume_db = linear_to_db(maxf(gain, 0.0001))


func _stop_fan_audio() -> void:
	if _fan_player.playing:
		_fan_player.stop()
	_fan_player.volume_db = FAN_MIN_DB


func _build() -> void:
	if _built:
		return
	var host := get_parent() as Node3D
	if host == null:
		return
	_built = true

	var anchor := host.to_global(ROOM_CENTER_LOCAL)
	anchor.y = ROOM_FLOOR_Y
	set_as_top_level(true)
	global_position = anchor
	var doorway := host.to_global(Vector3(0.0, 0.0, 10.0))
	var toward_doorway := doorway - anchor
	toward_doorway.y = 0.0
	global_rotation.y = atan2(-toward_doorway.x, -toward_doorway.z)
	scale = Vector3.ONE

	_build_materials()
	_collision = StaticBody3D.new()
	_collision.name = "HardwareStorageCollision"
	_collision.collision_layer = 1
	_collision.collision_mask = 1
	add_child(_collision)

	_build_workstation()
	_build_lights()
	if not Engine.is_editor_hint():
		_build_fan_audio()
	print("[EsportsStorage] Pro 9995WX + 8x RTX 5090 展示已放在地面：中心 %s"
		% str(global_position.snappedf(0.01)))


func _build_fan_audio() -> void:
	var stream := BOX_FAN_STREAM as AudioStreamOggVorbis
	if stream == null:
		push_warning("[EsportsStorage] 风扇环境音资源未正确导入")
		return
	stream.loop = true
	_fan_player = AudioStreamPlayer3D.new()
	_fan_player.name = "BoxFanAmbience"
	_fan_player.stream = stream
	_fan_player.position = Vector3(0.0, 1.2, 0.0)
	_fan_player.unit_size = 1.0
	_fan_player.max_distance = FAN_AUDIBLE_RADIUS
	_fan_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	_fan_player.volume_db = FAN_MIN_DB
	add_child(_fan_player)
	_fan_player.play()
	print("[EsportsStorage] Pixabay 风扇环境音开始循环播放，距离衰减半径 %.1f m" % FAN_AUDIBLE_RADIUS)


func set_minigame_suppressed(suppressed: bool) -> void:
	_minigame_suppressed = suppressed


func _build_materials() -> void:
	_mat_metal = _mat(Color(0.10, 0.115, 0.13), 0.85, 0.25)
	_mat_case = _mat(Color(0.035, 0.045, 0.055), 0.55, 0.24)
	_mat_led = _mat(Color(0.10, 0.72, 1.0), 0.25, 0.35)
	_mat_led.emission_enabled = true
	_mat_led.emission = Color(0.10, 0.72, 1.0)
	_mat_led.emission_energy_multiplier = 1.8
	_mat_screen = _mat(Color(0.008, 0.025, 0.04), 0.15, 0.16)
	_mat_screen.emission_enabled = true
	_mat_screen.emission = Color(0.015, 0.12, 0.20)
	_mat_screen.emission_energy_multiplier = 0.8


func _mat(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material


func _build_workstation() -> void:
	var rig := PC_RIG.instantiate() as Node3D
	rig.name = "PC5090Rig"
	rig.position = Vector3(-0.68, 0.02, 0.94)
	rig.rotation.y = 0.0
	rig.scale = Vector3.ONE * 0.82
	add_child(rig)
	var plate := rig.get_node_or_null("PlateText") as Label3D
	if plate != null:
		plate.text = "Pro 9995WX\n8x RTX 5090"

	_add_box("CPU9995WX_Pedestal", Vector3(0.46, 0.10, 0.46),
		Vector3(0.78, 0.05, 0.94), _mat_metal, true)
	_add_box("CPU9995WX_PedestalTop", Vector3(0.38, 0.018, 0.38),
		Vector3(0.78, 0.109, 0.94), _mat_led, false)
	_add_cpu_model(Vector3(0.78, 0.13, 0.94))
	_build_desk()
	_build_industrial_fan()


func _build_desk() -> void:
	var desk := DESK_MODEL.instantiate() as Node3D
	desk.name = "SketchfabKeyboardComputerDesk"
	desk.rotation.y = PI * 0.5
	desk.scale = Vector3.ONE * 0.85
	add_child(desk)
	var bounds := _bounds_in_node_space(desk)
	desk.position = Vector3(0.05 - bounds.get_center().x, -bounds.position.y,
		0.05 - bounds.get_center().z)
	var desk_collision := CollisionShape3D.new()
	desk_collision.name = "GamingDeskTopCollision"
	var desk_shape := BoxShape3D.new()
	desk_shape.size = Vector3(1.58, 0.07, 0.74)
	desk_collision.shape = desk_shape
	desk_collision.position = Vector3(0.05, 0.55, 0.05)
	_collision.add_child(desk_collision)

	var monitor := MONITOR_MODEL.instantiate() as Node3D
	if monitor != null:
		monitor.name = "ProvidedMonitorAsset"
		monitor.position = Vector3(-0.17, 0.56, 0.30)
		monitor.rotation.y = PI
		monitor.scale = Vector3.ONE * 0.78
		add_child(monitor)
	else:
		_add_box("GamingMonitor_Bezel", Vector3(0.92, 0.53, 0.045),
			Vector3(-0.17, 1.00, 0.30), _mat_case, false)
		_add_box("GamingMonitor_Screen", Vector3(0.85, 0.46, 0.012),
			Vector3(-0.17, 1.01, 0.273), _mat_screen, false)
		_add_box("GamingMonitor_Stand", Vector3(0.045, 0.19, 0.045),
			Vector3(-0.17, 0.73, 0.30), _mat_metal, false)
		_add_box("GamingMonitor_Base", Vector3(0.24, 0.025, 0.13),
			Vector3(-0.17, 0.615, 0.28), _mat_metal, false)

	_add_box("Showcase_PSU_1600W", Vector3(0.31, 0.17, 0.23),
		Vector3(0.52, 0.69, 0.20), _mat_metal, false)
	_add_box("Showcase_PSU_Label", Vector3(0.20, 0.055, 0.008),
		Vector3(0.52, 0.695, 0.322), _mat_led, false)
	_add_fan("Showcase_CaseFan", Vector3(0.50, 0.67, -0.04), 0.105)


func _build_industrial_fan() -> void:
	var packed := load(INDUSTRIAL_FAN_PATH) as PackedScene
	if packed == null:
		push_warning("[EsportsStorage] Imported industrial fan scene is unavailable")
		return
	var fan := packed.instantiate() as Node3D
	if fan == null:
		push_warning("[EsportsStorage] Missing provided industrial fan asset")
		return
	fan.name = "ProvidedIndustrialFan"
	fan.position = Vector3(1.08, 0.04, -0.16)
	fan.rotation.y = PI
	fan.scale = Vector3.ONE * 0.42
	add_child(fan)
	var animation_player := fan.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if animation_player != null:
		animation_player.stop()
		var frame_root := fan.get_node_or_null("Sketchfab_model/sketchfab_timeframe") as Node3D
		if frame_root != null:
			for child in frame_root.get_children():
				if child is Node3D and String(child.name).begins_with("Object_"):
					_fan_frames.append(child as Node3D)
		_fan_frames.sort_custom(func(a: Node3D, b: Node3D) -> bool:
			return int(String(a.name).trim_prefix("Object_")) < int(String(b.name).trim_prefix("Object_")))
		_set_fan_frame(0)
		if _fan_frames.is_empty():
			push_warning("[EsportsStorage] Industrial fan has no discrete animation frames")


func _update_fan_animation(delta: float) -> void:
	if _fan_frames.is_empty():
		return
	_fan_frame_time += delta
	var frame_index := int(floor(_fan_frame_time * 30.0)) % _fan_frames.size()
	_set_fan_frame(frame_index)


func _set_fan_frame(active_index: int) -> void:
	for i in _fan_frames.size():
		_fan_frames[i].scale = Vector3.ONE if i == active_index else Vector3.ZERO


func _bounds_in_node_space(node: Node3D) -> AABB:
	var bounds := AABB()
	var first := true
	for child in node.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := child as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		var relative := node.global_transform.affine_inverse() * mesh_instance.global_transform
		var mesh_bounds := relative * mesh_instance.get_aabb()
		bounds = mesh_bounds if first else bounds.merge(mesh_bounds)
		first = false
	return bounds


func _add_fan(name: String, at: Vector3, radius: float) -> void:
	var fan := Node3D.new()
	fan.name = name
	fan.position = at
	add_child(fan)
	var ring := MeshInstance3D.new()
	ring.name = "Frame"
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = radius * 0.78
	ring_mesh.outer_radius = radius
	ring_mesh.rings = 16
	ring_mesh.ring_segments = 8
	ring.mesh = ring_mesh
	ring.material_override = _mat_led
	fan.add_child(ring)
	for i in 4:
		var blade := MeshInstance3D.new()
		blade.name = "Blade%d" % i
		var blade_mesh := BoxMesh.new()
		blade_mesh.size = Vector3(radius * 0.88, 0.012, radius * 0.16)
		blade.mesh = blade_mesh
		blade.material_override = _mat_metal
		blade.rotation.y = TAU * float(i) / 4.0
		blade.position = Vector3(0.0, 0.009, 0.0)
		fan.add_child(blade)
	var hub := MeshInstance3D.new()
	hub.name = "Hub"
	var hub_mesh := CylinderMesh.new()
	hub_mesh.top_radius = radius * 0.2
	hub_mesh.bottom_radius = radius * 0.2
	hub_mesh.height = 0.018
	hub.mesh = hub_mesh
	hub.material_override = _mat_led
	hub.position.y = 0.012
	fan.add_child(hub)


func _add_cpu_model(at: Vector3) -> void:
	var packed := load("res://models/cpu_9950x3d/ryzen_9995wx_pro.glb") as PackedScene
	if packed == null:
		push_warning("[EsportsStorage] Missing Pro 9995WX CPU model")
		_add_box("CPU9995WX_Substrate", Vector3(0.27, 0.035, 0.27), at, _mat_case, false)
		_add_box("CPU9995WX_Heatspreader", Vector3(0.19, 0.025, 0.19),
			at + Vector3(0.0, 0.04, 0.0), _mat_metal, false)
		return

	var cpu := packed.instantiate() as Node3D
	cpu.name = "Pro9995WX_Model"
	cpu.scale = Vector3.ONE * 2.4
	cpu.position = at
	add_child(cpu)


func _build_lights() -> void:
	var fill := OmniLight3D.new()
	fill.name = "StorageFill"
	fill.position = Vector3(0.0, 2.2, 0.1)
	fill.light_color = Color(0.72, 0.86, 1.0)
	fill.light_energy = 1.1
	fill.omni_range = 4.2
	fill.shadow_enabled = false
	add_child(fill)


func _add_box(name: String, size: Vector3, at: Vector3,
		material: StandardMaterial3D, collidable: bool) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = name
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	add_child(instance)
	if collidable:
		var shape := CollisionShape3D.new()
		shape.name = name + "Shape"
		var box := BoxShape3D.new()
		box.size = size
		shape.shape = box
		shape.position = at
		_collision.add_child(shape)
	return instance

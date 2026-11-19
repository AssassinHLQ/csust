@tool
extends Node3D
## 电竞房右侧硬件存放/维修房。
##
## 红框区域是电脑区后面的空房间：这里专门放 5090、9995WX 等主机，
## 同时保留一张检修桌、显示器和工业风扇。脚本使用世界轴创建家具，
## 这样电竞房父节点的镜像缩放不会把货架和文字翻坏。

const ROOM_CENTER_LOCAL := Vector3(2.8705, 2.9333, -0.5487)

var _built := false
var _collision: StaticBody3D

var _mat_metal: StandardMaterial3D
var _mat_rack: StandardMaterial3D
var _mat_case: StandardMaterial3D
var _mat_case_blue: StandardMaterial3D
var _mat_led: StandardMaterial3D
var _mat_screen: StandardMaterial3D
var _mat_wood: StandardMaterial3D


func _ready() -> void:
	call_deferred("_build")


func _build() -> void:
	if _built:
		return
	var host := get_parent() as Node3D
	if host == null:
		return
	_built = true

	# 继承模型实际地板位置，再以世界轴摆放家具，避免镜像缩放把家具翻转。
	var anchor := host.to_global(ROOM_CENTER_LOCAL)
	set_as_top_level(true)
	global_position = anchor
	global_rotation = Vector3.ZERO
	scale = Vector3.ONE

	_build_materials()
	_collision = StaticBody3D.new()
	_collision.name = "HardwareStorageCollision"
	_collision.collision_layer = 1
	_collision.collision_mask = 1
	add_child(_collision)

	_build_racks()
	_build_workbench()
	_build_fan()
	_build_lights()
	_build_signs()
	print("[EsportsStorage] 硬件陈列已对齐原房间地板：中心 %s"
		% str(global_position.snappedf(0.01)))


func _build_materials() -> void:
	_mat_metal = _mat(Color(0.10, 0.115, 0.13), 0.85, 0.25)
	_mat_rack = _mat(Color(0.16, 0.18, 0.20), 0.75, 0.30)
	_mat_case = _mat(Color(0.035, 0.045, 0.055), 0.55, 0.24)
	_mat_case_blue = _mat(Color(0.055, 0.16, 0.24), 0.60, 0.24)
	_mat_led = _mat_emissive(Color(0.10, 0.72, 1.0), 2.2)
	_mat_screen = _mat_emissive(Color(0.22, 0.72, 0.95), 2.8)
	_mat_wood = _mat(Color(0.25, 0.15, 0.09), 0.10, 0.58)


func _mat(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var out := StandardMaterial3D.new()
	out.albedo_color = color
	out.metallic = metallic
	out.roughness = roughness
	return out


func _mat_emissive(color: Color, energy: float) -> StandardMaterial3D:
	var out := _mat(color, 0.25, 0.35)
	out.emission_enabled = true
	out.emission = color
	out.emission_energy_multiplier = energy
	return out


func _build_racks() -> void:
	# 原模型的小房间已经有墙和地板，这里只陈列硬件与家具。
	var rack_z := [-2.15, -0.70, 0.75, 2.20]
	for i in rack_z.size():
		var z: float = rack_z[i]
		var base := "HostRack_%02d" % i
		_add_box(base + "_left", Vector3(0.82, 0.055, 0.055), Vector3(0.84, 0.30, z - 0.48), _mat_rack, true)
		_add_box(base + "_right", Vector3(0.82, 0.055, 0.055), Vector3(0.84, 0.30, z + 0.48), _mat_rack, true)
		for y in [0.72, 1.46, 2.20]:
			_add_box(base + "_shelf_%s" % str(y), Vector3(0.82, 0.055, 1.02),
				Vector3(0.84, y, z), _mat_rack, true)
		# 两组显卡与处理器展示件。
		_add_host_case(Vector3(0.76, 0.95, z - 0.22), "RTX 5090")
		_add_host_case(Vector3(0.76, 1.68, z + 0.20), "Pro 9995WX")

	# 货架旁边的防倾倒立柱和橙色警示条。
	for z in [-2.65, 2.65]:
		_add_box("RackEndPost_%s" % str(z), Vector3(0.08, 2.80, 0.08),
			Vector3(0.46, 1.40, z), _mat_metal, true)
		_add_box("RackWarning_%s" % str(z), Vector3(0.025, 0.55, 0.75),
			Vector3(0.42, 1.68, z), _mat_led, false)


func _add_host_case(at: Vector3, label: String) -> void:
	var display_base := at - Vector3(0.0, 0.20, 0.0)
	if label == "RTX 5090":
		_add_gpu_model(display_base)
	else:
		_add_cpu_model(display_base)
	var tag := Label3D.new()
	tag.name = "Label_%s" % label
	tag.text = label
	tag.font_size = 26
	tag.pixel_size = 0.008
	tag.outline_size = 5
	tag.modulate = Color(0.78, 0.93, 1.0)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.position = at + Vector3(-0.25, 0.0, 0.0)
	add_child(tag)


func _add_gpu_model(at: Vector3) -> void:
	var mesh := load("res://models/rtx5090/RTX5090.obj") as Mesh
	if mesh == null:
		_add_box("RTX5090_FallbackPCB", Vector3(0.62, 0.07, 0.22), at, _mat_case_blue, false)
		_add_box("RTX5090_FallbackCooler", Vector3(0.48, 0.08, 0.20),
			at + Vector3(0.0, 0.075, 0.0), _mat_metal, false)
		return

	var holder := Node3D.new()
	holder.name = "RTX5090_Model"
	var bounds := mesh.get_aabb()
	var rotation := Vector3.ZERO
	if bounds.size.y >= bounds.size.x and bounds.size.y >= bounds.size.z:
		rotation.z = deg_to_rad(-90.0)
	elif bounds.size.z >= bounds.size.x and bounds.size.z >= bounds.size.y:
		rotation.y = deg_to_rad(90.0)
	holder.rotation = rotation
	add_child(holder)
	var model := MeshInstance3D.new()
	model.mesh = mesh
	holder.add_child(model)
	var rotated_bounds := Transform3D(holder.basis, Vector3.ZERO) * bounds
	var longest := maxf(rotated_bounds.size.x, maxf(rotated_bounds.size.y, rotated_bounds.size.z))
	var factor := 0.62 / maxf(longest, 0.001)
	holder.scale = Vector3.ONE * factor
	holder.position = at + Vector3(0.0, 0.05, 0.0) - rotated_bounds.get_center() * factor


func _add_cpu_model(at: Vector3) -> void:
	var packed := load("res://models/cpu_9950x3d/ryzen_9995wx_pro.glb") as PackedScene
	if packed == null:
		push_warning("[EsportsStorage] Missing Pro 9995WX CPU model")
		_add_box("CPU9995WX_Substrate", Vector3(0.27, 0.035, 0.27),
			at + Vector3(0.0, 0.02, 0.0), _mat_case, false)
		_add_box("CPU9995WX_Heatspreader", Vector3(0.19, 0.025, 0.19),
			at + Vector3(0.0, 0.05, 0.0), _mat_metal, false)
		return

	var cpu := packed.instantiate() as Node3D
	cpu.name = "Pro9995WX_Model"
	cpu.scale = Vector3.ONE * 3.0
	cpu.position = at
	add_child(cpu)


func _build_workbench() -> void:
	# 检修桌靠南端，和货架保持一条通道；显示器朝向入口。
	var desk := Vector3(-0.45, 1.02, -2.12)
	_add_box("WorkbenchTop", Vector3(1.25, 0.10, 2.10), desk, _mat_wood, true)
	for z in [-2.94, -1.30]:
		_add_box("WorkbenchLeg_%s" % str(z), Vector3(0.10, 1.0, 0.10),
			Vector3(-0.92, 0.51, z), _mat_metal, true)
		_add_box("WorkbenchLegR_%s" % str(z), Vector3(0.10, 1.0, 0.10),
			Vector3(0.02, 0.51, z), _mat_metal, true)
	_add_box("WorkbenchShelf", Vector3(0.92, 0.07, 1.42),
		Vector3(-0.45, 0.48, -2.12), _mat_rack, true)

	# 主机检修显示器：亮屏上写硬件房状态，方便一眼看出用途。
	_add_box("BenchMonitor", Vector3(0.08, 0.58, 0.95),
		Vector3(-0.47, 1.54, -2.12), _mat_screen, false)
	_add_box("BenchMonitorStand", Vector3(0.10, 0.34, 0.10),
		Vector3(-0.47, 1.22, -2.12), _mat_metal, true)
	var label := Label3D.new()
	label.name = "BenchMonitorText"
	label.text = "5090 / Pro 9995WX\nSERVICE BENCH"
	label.font_size = 28
	label.pixel_size = 0.004
	label.outline_size = 6
	label.modulate = Color(0.70, 0.95, 1.0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3(-0.53, 1.55, -2.12)
	add_child(label)

	# 地面上放两只待检修箱，避免房间显得像空壳。
	_add_box("ServiceCrateA", Vector3(0.62, 0.45, 0.72), Vector3(-0.36, 0.25, -0.95), _mat_case, true)
	_add_box("ServiceCrateB", Vector3(0.52, 0.36, 0.62), Vector3(0.45, 0.20, -0.98), _mat_case_blue, true)


func _build_fan() -> void:
	# 工业风扇靠入口北墙，转轴沿 X，进门能直接看到风扇正面。
	var fan := Node3D.new()
	fan.name = "IndustrialFan"
	fan.position = Vector3(0.55, 1.85, 2.35)
	fan.rotation_degrees.y = 90.0
	add_child(fan)

	var rim := CylinderMesh.new()
	rim.top_radius = 0.78
	rim.bottom_radius = 0.78
	rim.height = 0.10
	rim.radial_segments = 32
	var ring := MeshInstance3D.new()
	ring.name = "FanGuard"
	ring.mesh = rim
	ring.material_override = _mat_metal
	fan.add_child(ring)

	var hub := CylinderMesh.new()
	hub.top_radius = 0.16
	hub.bottom_radius = 0.16
	hub.height = 0.16
	hub.radial_segments = 20
	var centre := MeshInstance3D.new()
	centre.name = "FanHub"
	centre.mesh = hub
	centre.material_override = _mat_led
	fan.add_child(centre)

	for i in 4:
		var blade := MeshInstance3D.new()
		blade.name = "Blade%d" % i
		var blade_mesh := BoxMesh.new()
		blade_mesh.size = Vector3(0.08, 0.62, 0.20)
		blade.mesh = blade_mesh
		blade.material_override = _mat_case_blue
		blade.rotation_degrees.z = float(i) * 90.0
		blade.position = Vector3(0.0, 0.30, 0.0)
		fan.add_child(blade)

	_add_box("FanStand", Vector3(0.10, 1.10, 0.10), Vector3(0.55, 0.58, 2.35), _mat_metal, true)
	_add_box("FanFoot", Vector3(0.60, 0.08, 0.36), Vector3(0.55, 0.06, 2.35), _mat_metal, true)


func _build_lights() -> void:
	var fill := OmniLight3D.new()
	fill.name = "StorageFill"
	fill.position = Vector3(0.0, 2.95, 0.0)
	fill.light_color = Color(0.72, 0.86, 1.0)
	fill.light_energy = 1.0
	fill.omni_range = 7.5
	fill.shadow_enabled = false
	add_child(fill)

	var warm := OmniLight3D.new()
	warm.name = "StorageWarm"
	warm.position = Vector3(-1.0, 1.8, 5.7)
	warm.light_color = Color(1.0, 0.48, 0.22)
	warm.light_energy = 0.48
	warm.omni_range = 4.0
	warm.shadow_enabled = false
	add_child(warm)


func _build_signs() -> void:
	var note := Label3D.new()
	note.name = "StorageRoomNote"
	note.text = "RTX 5090  ·  Pro 9995WX  ·  TEST / REPAIR"
	note.font_size = 22
	note.pixel_size = 0.0038
	note.outline_size = 5
	note.modulate = Color(0.64, 0.88, 1.0)
	note.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	note.position = Vector3(0.75, 2.72, -2.45)
	add_child(note)


func _add_box(name: String, size: Vector3, at: Vector3,
		material: StandardMaterial3D, collidable: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = name
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = material
	mi.position = at
	add_child(mi)
	if collidable:
		var shape := CollisionShape3D.new()
		shape.name = name + "Shape"
		var box := BoxShape3D.new()
		box.size = size
		shape.shape = box
		shape.position = at
		_collision.add_child(shape)
	return mi

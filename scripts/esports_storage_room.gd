@tool
extends Node3D
## Compact hardware display for the esports room's storage alcove.

const PC_RIG := preload("res://scenes/pc_5090_rig.tscn")
const ROOM_CENTER_LOCAL := Vector3(2.8705, 2.9333, -0.5487)
const ROOM_FLOOR_Y := 0.465

var _built := false
var _collision: StaticBody3D
var _mat_metal: StandardMaterial3D
var _mat_case: StandardMaterial3D
var _mat_led: StandardMaterial3D


func _ready() -> void:
	call_deferred("_build")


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
	global_rotation = Vector3.ZERO
	scale = Vector3.ONE

	_build_materials()
	_collision = StaticBody3D.new()
	_collision.name = "HardwareStorageCollision"
	_collision.collision_layer = 1
	_collision.collision_mask = 1
	add_child(_collision)

	_build_workstation()
	_build_lights()
	print("[EsportsStorage] Pro 9995WX + 8x RTX 5090 展示已放在地面：中心 %s"
		% str(global_position.snappedf(0.01)))


func _build_materials() -> void:
	_mat_metal = _mat(Color(0.10, 0.115, 0.13), 0.85, 0.25)
	_mat_case = _mat(Color(0.035, 0.045, 0.055), 0.55, 0.24)
	_mat_led = _mat(Color(0.10, 0.72, 1.0), 0.25, 0.35)
	_mat_led.emission_enabled = true
	_mat_led.emission = Color(0.10, 0.72, 1.0)
	_mat_led.emission_energy_multiplier = 1.8


func _mat(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material


func _build_workstation() -> void:
	var rig := PC_RIG.instantiate() as Node3D
	rig.name = "PC5090Rig"
	rig.position = Vector3(-0.35, 0.02, -0.15)
	rig.scale = Vector3.ONE * 0.82
	add_child(rig)
	var plate := rig.get_node_or_null("PlateText") as Label3D
	if plate != null:
		plate.text = "Pro 9995WX\n8x RTX 5090"

	_add_box("CPU9995WX_Pedestal", Vector3(0.46, 0.10, 0.46),
		Vector3(0.72, 0.05, -0.10), _mat_metal, true)
	_add_box("CPU9995WX_PedestalTop", Vector3(0.38, 0.018, 0.38),
		Vector3(0.72, 0.109, -0.10), _mat_led, false)
	_add_cpu_model(Vector3(0.72, 0.13, -0.10))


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

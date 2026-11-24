class_name PC5090Rig
extends Node3D
## 柴关电脑城买下的八卡 5090 整机：买完后出现（2026-11-04 起放在**电竞房北墙**，
## 之前挂在游戏开发部活动室；部室那边已撤掉）。
## 在机箱正面按 F 切换电源。
## ⚠️ 买之前 `_set_active(false)` —— 整机隐藏、碰撞也关掉，别让玩家撞到看不见的机箱。

const POWER_BUTTON_RADIUS: float = 1.9
const POWER_BUTTON_HEIGHT: float = 1.5
const GPU_FAN_SPEED: float = 34.0
const GPU_FAN_ACCELERATION: float = 55.0
const POWER_ON_HINT: String = "按F开机"
const POWER_OFF_HINT: String = "按F关机"

signal power_changed(powered_on: bool)

@export_group("Power Button")
## Maximum horizontal distance from the power button in world meters.
@export_range(0.2, 3.0, 0.05, "suffix:m") var power_button_radius: float = POWER_BUTTON_RADIUS
## Maximum angle to either side of the case's forward direction.
@export_range(15.0, 90.0, 1.0, "degrees") var power_button_front_angle_degrees: float = 82.0

@onready var body: StaticBody3D = $Body
@onready var shape: CollisionShape3D = $Body/Collision
@onready var power_button: Node3D = get_node_or_null("PowerButton") as Node3D
@onready var hint: Label3D = $Hint if power_button == null else power_button.get_node("Hint") as Label3D
@onready var status: Label3D = $Status if power_button == null else power_button.get_node("Status") as Label3D
@onready var fans: Node3D = $Fans
@onready var light: OmniLight3D = $Light

var _booted: bool = false
var _near: bool = false
var _power_prompt_suppressed: bool = false
var _gpu_fan_speed: float = 0.0
var _gpu_rotors: Array[Node3D] = []
var _gpu_fan_lights: Array[Node3D] = []


func _ready() -> void:
	for rotor: Node in find_children("GPUFanRotor*", "Node3D", true, false):
		_gpu_rotors.append(rotor as Node3D)
	for ring: Node in find_children("GPUFanRing*", "Node3D", true, false):
		_gpu_fan_lights.append(ring as Node3D)
	_set_active(ShopClerk.is_bought())
	set_process(true)


func _process(delta: float) -> void:
	if not visible and ShopClerk.is_bought():
		_set_active(true)
	if _booted and is_visible_in_tree():
		if fans.visible:
			for fan: Node3D in fans.get_children():
				fan.rotate_y(delta * 22.0)
		_gpu_fan_speed = move_toward(_gpu_fan_speed, GPU_FAN_SPEED, delta * GPU_FAN_ACCELERATION)
		for rotor: Node3D in _gpu_rotors:
			rotor.rotate_y(_gpu_fan_speed * delta)
	_update_near()


func _set_active(on: bool) -> void:
	visible = on
	body.collision_layer = 1 if on else 0
	body.collision_mask = 1 if on else 0
	for cs in body.get_children():
		if cs is CollisionShape3D:
			(cs as CollisionShape3D).disabled = not on
	_update_power_visuals()
	_update_near()


func is_powered_on() -> bool:
	return _booted and is_visible_in_tree()


func set_power_prompt_suppressed(suppressed: bool) -> void:
	if _power_prompt_suppressed == suppressed:
		return
	_power_prompt_suppressed = suppressed
	_update_near()


func _update_power_visuals() -> void:
	var powered_on: bool = is_powered_on()
	light.light_energy = 1.6 if powered_on and _gpu_fan_lights.is_empty() else 0.0
	for ring: Node3D in _gpu_fan_lights:
		ring.visible = powered_on
	if not powered_on:
		_gpu_fan_speed = 0.0


func _update_near() -> void:
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	_near = is_visible_in_tree() and player != null and _can_reach_power_button(player.global_position)
	hint.visible = _near and not _power_prompt_suppressed and not _booted
	status.visible = _near and not _power_prompt_suppressed and _booted


func _can_reach_power_button(player_position: Vector3) -> bool:
	if power_button == null:
		return global_position.distance_to(player_position) < 2.6
	var offset: Vector3 = player_position - power_button.global_position
	var horizontal: Vector2 = Vector2(offset.x, offset.z)
	if absf(offset.y) > POWER_BUTTON_HEIGHT or horizontal.length_squared() > power_button_radius * power_button_radius:
		return false
	# The button cylinder's local +Y axis faces out of the case.
	var normal: Vector3 = power_button.global_basis.y
	var front: Vector2 = Vector2(normal.x, normal.z).normalized()
	var front_cos: float = cos(deg_to_rad(power_button_front_angle_degrees))
	return horizontal.dot(front) > front_cos * horizontal.length()


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var k: InputEventKey = event as InputEventKey
	if k == null or not k.pressed or k.echo or k.keycode != KEY_F:
		return
	_update_near()
	if not _near:
		return
	_booted = not _booted
	hint.text = POWER_ON_HINT
	status.text = POWER_OFF_HINT
	_update_power_visuals()
	_update_near()
	power_changed.emit(_booted)
	get_viewport().set_input_as_handled()

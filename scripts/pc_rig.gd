class_name PC5090Rig
extends Node3D
## 柴关电脑城买下的八卡 5090 整机：买完后出现（2026-11-04 起放在**电竞房北墙**，
## 之前挂在游戏开发部活动室；部室那边已撤掉）。
## 靠近按 F 开机：风扇转、机箱灯亮、状态牌亮起。
## ⚠️ 买之前 `_set_active(false)` —— 整机隐藏、碰撞也关掉，别让玩家撞到看不见的机箱。

const POWER_BUTTON_RADIUS: float = 1.9
const POWER_BUTTON_HEIGHT: float = 1.5
const POWER_BUTTON_FRONT_COS: float = 0.45
const GPU_FAN_SPEED: float = 34.0
const GPU_FAN_ACCELERATION: float = 55.0

@onready var body: StaticBody3D = $Body
@onready var shape: CollisionShape3D = $Body/Collision
@onready var power_button: Node3D = get_node_or_null("PowerButton") as Node3D
@onready var hint: Label3D = $Hint if power_button == null else power_button.get_node("Hint") as Label3D
@onready var status: Label3D = $Status if power_button == null else power_button.get_node("Status") as Label3D
@onready var fans: Node3D = $Fans
@onready var light: OmniLight3D = $Light

var _booted: bool = false
var _near: bool = false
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
	hint.visible = false
	status.visible = _booted if on else false
	light.light_energy = 1.6 if (on and _booted) else 0.0
	for ring: Node3D in _gpu_fan_lights:
		ring.visible = on and _booted


func _update_near() -> void:
	if not is_visible_in_tree() or _booted:
		_near = false
		hint.visible = false
		return
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	_near = player != null and _can_reach_power_button(player.global_position)
	hint.visible = _near


func _can_reach_power_button(player_position: Vector3) -> bool:
	if power_button == null:
		return global_position.distance_to(player_position) < 2.6
	var offset: Vector3 = player_position - power_button.global_position
	var horizontal: Vector2 = Vector2(offset.x, offset.z)
	if absf(offset.y) > POWER_BUTTON_HEIGHT or horizontal.length_squared() > POWER_BUTTON_RADIUS * POWER_BUTTON_RADIUS:
		return false
	# The button cylinder's local +Y axis faces out of the case.
	var normal: Vector3 = power_button.global_basis.y
	var front: Vector2 = Vector2(normal.x, normal.z).normalized()
	return horizontal.dot(front) > POWER_BUTTON_FRONT_COS * horizontal.length()


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or _booted:
		return
	var k: InputEventKey = event as InputEventKey
	if k == null or not k.pressed or k.echo or k.keycode != KEY_F:
		return
	_update_near()
	if not _near:
		return
	_booted = true
	hint.visible = false
	status.visible = true
	light.light_energy = 1.6
	for ring: Node3D in _gpu_fan_lights:
		ring.show()
	get_viewport().set_input_as_handled()

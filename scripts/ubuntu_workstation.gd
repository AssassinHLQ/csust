extends Node3D
## Binds the terminal viewport to the curved display in the esports room.

const Terminal := preload("res://scripts/ubuntu_terminal.gd")
const DISPLAY_SIZE: Vector2i = Vector2i(1600, 680)
const USE_RADIUS: float = 1.25
const INPUT_GROUP: StringName = &"computer_terminal_active"

@export var monitor_path: NodePath = ^"../ProvidedMonitorAsset"
@export var rig_path: NodePath = ^"../PC5090Rig"

@onready var _rig: PC5090Rig = get_node(rig_path) as PC5090Rig
var _screen: MeshInstance3D
var _display: SubViewport
var _terminal: ArchTerminal
var _overlay: Control
var _hint: Label
var _player: Node3D
var _using: bool = false
var _powered: bool = false
var _player_uses_process: bool
var _player_uses_physics: bool
var _player_uses_input: bool
var _saved_mouse_mode: Input.MouseMode


func _ready() -> void:
	var monitor: Node3D = get_node(monitor_path) as Node3D
	_screen = monitor.find_child("AM261_029_screen", true, false) as MeshInstance3D
	if _screen == null:
		push_error("Ubuntu workstation: display mesh not found")
		set_process(false)
		set_process_input(false)
		return
	_build_display()
	_rig.power_changed.connect(_on_power_changed)
	_sync_power()


func _process(_delta: float) -> void:
	_sync_power()
	_hint.visible = _can_use(_current_player()) and not _using
	_rig.set_power_prompt_suppressed(_using or _hint.visible)


func _on_power_changed(_powered_on: bool) -> void:
	_sync_power()


func _sync_power() -> void:
	var on: bool = _rig.is_powered_on()
	if _screen.material_override != null and on == _powered:
		return
	_powered = on
	var material: StandardMaterial3D = _screen.material_override as StandardMaterial3D
	if material == null:
		material = StandardMaterial3D.new()
		material.resource_name = "Ubuntu Display"
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.texture_repeat = false
		# The monitor UV atlas reserves only this rectangle for the curved panel.
		var uv_min := Vector3(0.000988, 0.578305, 0.0)
		var uv_span := Vector3(0.998024, 0.420539, 1.0)
		material.uv1_scale = Vector3.ONE / uv_span
		material.uv1_offset = -uv_min / uv_span
		_screen.material_override = material
	material.albedo_texture = _display.get_texture() if on else null
	material.albedo_color = Color.WHITE if on else Color("#17131b")
	_display.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if on else SubViewport.UPDATE_DISABLED
	_terminal.set_process(on)
	if not on:
		_close()
	else:
		_terminal.reset()


func _build_display() -> void:
	_display = SubViewport.new()
	_display.name = "UbuntuViewport"
	_display.size = DISPLAY_SIZE
	_display.disable_3d = true
	_display.gui_disable_input = true
	add_child(_display)
	_terminal = Terminal.new()
	_terminal.name = "UbuntuTerminal"
	_terminal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_terminal.exit_requested.connect(_close)
	_display.add_child(_terminal)

	var ui := CanvasLayer.new()
	ui.layer = 40
	add_child(ui)
	_hint = Label.new()
	_hint.text = "按 F 使用 Ubuntu"
	_hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_hint.offset_left = -130
	_hint.offset_right = 130
	_hint.offset_top = -155
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 20)
	_hint.add_theme_color_override("font_shadow_color", Color.BLACK)
	_hint.add_theme_constant_override("shadow_offset_y", 2)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.hide()
	ui.add_child(_hint)

	var background := ColorRect.new()
	background.color = _terminal.background_color
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.hide()
	ui.add_child(background)
	_overlay = background
	var image := TextureRect.new()
	image.texture = _display.get_texture()
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_SCALE
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(image)
	get_viewport().size_changed.connect(_fit_overlay_display)


func _fit_overlay_display() -> void:
	if not _using:
		return
	var window_size: Vector2 = _overlay.get_viewport_rect().size
	if window_size.x <= 0.0 or window_size.y <= 0.0:
		return
	var scale_factor: float = minf(window_size.x / DISPLAY_SIZE.x, window_size.y / DISPLAY_SIZE.y)
	_display.size = Vector2i((window_size / scale_factor).round())


func _current_player() -> Node3D:
	return get_tree().get_first_node_in_group(&"player") as Node3D


func _can_use(player: Node3D) -> bool:
	if not _powered or player == null or not player.is_physics_processing():
		return false
	var offset: Vector3 = player.global_position - _screen.global_position
	var flat := Vector2(offset.x, offset.z)
	if absf(offset.y) > 1.35 or flat.length_squared() > USE_RADIUS * USE_RADIUS:
		return false
	var normal: Vector3 = _screen.global_basis.z
	var front: Vector2 = Vector2(normal.x, normal.z).normalized()
	if flat.dot(front) <= 0.45 * flat.length():
		return false
	if _rig.power_button != null:
		var case_offset: Vector3 = player.global_position - _rig.power_button.global_position
		if Vector2(case_offset.x, case_offset.z).length_squared() < flat.length_squared():
			return false
	return true


func _input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if _using:
		if key != null and key.pressed and key.ctrl_pressed and key.keycode == KEY_Q:
			_close()
		else:
			_terminal.feed(event)
		get_viewport().set_input_as_handled()
		return
	if key == null or not key.pressed or key.echo or key.keycode != KEY_F:
		return
	var player: Node3D = _current_player()
	if _can_use(player):
		_open(player)
		get_viewport().set_input_as_handled()


func _open(player: Node3D) -> void:
	_using = true
	_player = player
	_saved_mouse_mode = Input.mouse_mode
	_player_uses_process = player.is_processing()
	_player_uses_physics = player.is_physics_processing()
	_player_uses_input = player.is_processing_input()
	if player is CharacterBody3D:
		(player as CharacterBody3D).velocity = Vector3.ZERO
	player.set_process(false)
	player.set_physics_process(false)
	player.set_process_input(false)
	add_to_group(INPUT_GROUP)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_hint.hide()
	_fit_overlay_display()
	_overlay.show()
	Sfx.play("ui_open", -6.0)


func _close() -> void:
	if not _using:
		return
	_using = false
	remove_from_group(INPUT_GROUP)
	if is_instance_valid(_player):
		_player.set_process(_player_uses_process)
		_player.set_physics_process(_player_uses_physics)
		_player.set_process_input(_player_uses_input)
	_player = null
	Input.mouse_mode = _saved_mouse_mode
	_overlay.hide()
	_display.size = DISPLAY_SIZE
	Sfx.play("ui_close", -6.0)


func _exit_tree() -> void:
	_close()
	if is_instance_valid(_rig) and _rig.is_inside_tree():
		_rig.set_power_prompt_suppressed(false)

extends SceneTree

const Level := preload("res://scripts/next_level.gd")
const Mech := preload("res://scripts/mech_state.gd")
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, message: String) -> void:
	print("[kei-departure] ", "PASS " if condition else "FAIL ", message)
	if not condition:
		failures += 1

func _run() -> void:
	Mech._loaded = true
	Mech._carrier = false
	Level._workshop_kei_departed = false
	var scene := (load("res://scenes/next_level.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	var player := scene.get_node("Player") as Node3D
	player.set_physics_process(false)
	scene.set_process(false)
	player.position = Vector3(16, 1, 0)
	scene._update_workshop_kei()
	await process_frame
	_check(scene.has_node("Kei"), "未购买时离开大厅仍可回来购买")
	Mech._carrier = true
	player.position = Vector3(0, 1, 5)
	scene._update_workshop_kei()
	await process_frame
	_check(scene.has_node("Kei"), "购买后在屋内凯伊仍在")
	player.position = Vector3(16, 1, 0)
	scene._update_workshop_kei()
	await process_frame
	_check(not scene.has_node("Kei"), "购买后离开大厅凯伊退场")
	var replacement := Node3D.new()
	replacement.name = "Kei"
	scene.add_child(replacement)
	player.position = Vector3(0, 1, 5)
	scene._update_workshop_kei()
	await process_frame
	_check(not is_instance_valid(replacement), "同局返回后凯伊不重新出现")
	Level._workshop_kei_departed = false
	Mech._carrier = false
	var workshop := Node3D.new()
	workshop.name = "Kei"
	scene.add_child(workshop)
	scene._remove_workshop_kei()
	await process_frame
	_check(not is_instance_valid(workshop) and Level._workshop_kei_departed, "队友到场前清理屋内凯伊")
	scene.queue_free()
	await process_frame
	print("[kei-departure] ", failures, " failures")
	quit(1 if failures else 0)

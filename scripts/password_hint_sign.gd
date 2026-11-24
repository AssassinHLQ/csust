@tool
extends Node3D
## 密码门旁的木质提示牌，只在通往第二场景的门上显示。

const PASSWORD_SCENE := "res://scenes/next_level.tscn"


func _ready() -> void:
	_update_visibility()


func _update_visibility() -> void:
	var gate := get_parent()
	visible = gate == null or not "target_scene" in gate or str(gate.get("target_scene")) == PASSWORD_SCENE
	$Solid.collision_layer = 1 if visible else 0

extends SceneTree
## 同伴枪口位置自检（用户 2026-11-15：「为什么他们攻击时,是头上发射子弹?改成枪口」）
##
## 同伴的枪口是**纯公式**：`同伴位置 + 上 muzzle_height + 朝前 muzzle_forward`，
## 不跟骨骼。所以只要常量写高一点，光束就会从脸上/头顶冒出去 —— 实测这批 chibi
## 模型只有 **1.27 m** 高，原来的 1.15 m 就是 91% 身高（≈脸）。
##
## 这里钉住三件事，防止以后又调回去：
##   ① muzzle_height 落在「胸口」区间（模型高的 55%~80%）；
##   ② muzzle_forward 够远（≥0.35 m），光束不从身体里冒出来；
##   ③ `muzzle_position()` 公式没被改成别的算法（含有 muzzle_height / muzzle_forward）。
##
##   godot --headless --path . --script res://scripts/_verify_companion_muzzle.gd

const GUN := "res://scripts/companion_gun.gd"
## 实测：`_probe_companion_muzzle.gd` 量出同伴模型高 1.27 m
const MODEL_H := 1.27

var _fails := 0
var _checks := 0


func _initialize() -> void:
	print("========== 同伴枪口位置自检 ==========")
	var script := load(GUN) as Script
	_check(script != null, "脚本能加载：%s" % GUN)
	if script == null:
		_finish()
		return

	var gun := script.new() as Node3D
	_check(gun != null, "能 new 出节点")
	if gun == null:
		_finish()
		return

	var h := float(gun.get("muzzle_height"))
	var f := float(gun.get("muzzle_forward"))
	var ratio := h / MODEL_H
	print("  muzzle_height = %.2f m   muzzle_forward = %.2f m   模型高 %.2f m → 枪口在身高的 %.0f%%"
		% [h, f, MODEL_H, ratio * 100.0])

	_check(ratio >= 0.55 and ratio <= 0.80,
		"枪口在胸口高度（身高 55~80%%，实际 %.0f%%）" % (ratio * 100.0))
	_check(h < 1.10, "枪口没有高到脸/头顶（<1.10 m，实际 %.2f）" % h)
	_check(f >= 0.35, "枪口够靠前，不从身体里冒出来（前 %.2f m）" % f)
	_check(gun.has_method("muzzle_position"), "仍有 muzzle_position()")

	# 源码层面确认公式没被换掉
	var src := FileAccess.get_file_as_string(GUN)
	_check(src.contains("muzzle_height") and src.contains("muzzle_forward"),
		"源码里 muzzle_position() 仍使用这两个常量")
	gun.free()
	_finish()


func _check(ok: bool, what: String) -> void:
	_checks += 1
	if ok:
		print("  ✓ %s" % what)
	else:
		_fails += 1
		print("  ✗ %s" % what)


func _finish() -> void:
	print("---------- %d 项，失败 %d ----------" % [_checks, _fails])
	print("★ 全部通过" if _fails == 0 else "✗ 有 %d 项没过" % _fails)
	quit(0 if _fails == 0 else 1)

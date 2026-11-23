extends SceneTree
## 查：成交后东侧三块现身，「游戏开发部」里面到底有几件网格？
## 直接写 ShopClerk._bought = true 强制成交，然后数 GameDevRoom 的网格数。
##
##   & godot --script res://scripts/_verify_east_content.gd -- --splat=off --story=off

const ShopClerkScript := preload("res://scripts/shop_clerk.gd")

var _fails := 0


func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	DisplayServer.window_set_position(Vector2i(-4000, -4000))
	_run.call_deferred()


func _check(ok: bool, what: String) -> void:
	if ok:
		print("[east] OK   %s" % what)
	else:
		_fails += 1
		print("[east] FAIL %s" % what)


func _count_mesh(n: Node) -> int:
	var c := 0
	if n is MeshInstance3D:
		c += 1
	for ch in n.get_children():
		c += _count_mesh(ch)
	return c


func _run() -> void:
	for _i in 3:
		await process_frame

	# 强制成交
	ShopClerkScript._bought = true
	print("[east] 已强制 ShopClerk._bought = true")

	var game: Node = load("res://scenes/game.tscn").instantiate()
	root.add_child(game)
	for _i in 40:
		await process_frame

	print("======== 东侧三块内容统计 ========")
	for nm in ["LotEast", "GameDevRoom", "EsportsRoom"]:
		var n := game.get_node_or_null(nm)
		if n == null:
			print("[east] %-14s <不存在>" % nm)
			_fails += 1
			continue
		var n3 := n as Node3D
		var meshes := _count_mesh(n)
		print("[east] %-14s visible=%-5s in_tree=%-5s meshes=%-5d pos=%s"
			% [nm, str(n3.visible), str(n3.is_visible_in_tree()), meshes, str(n3.global_position)])
		_check(n3.visible, "%s 已现身" % nm)
		_check(meshes > 0, "%s 里面有网格（%d 个）" % [nm, meshes])

	print("======== GameDevRoom 里前 20 个网格 ========")
	var gd := game.get_node_or_null("GameDevRoom")
	if gd != null:
		var shown := 0
		for mi in gd.find_children("*", "MeshInstance3D", true, false):
			var m := mi as MeshInstance3D
			var aabb := m.get_aabb()
			print("[east]   %-40s aabb_size=%s" % [m.name, str(aabb.size)])
			shown += 1
			if shown >= 20:
				break
		if shown == 0:
			print("[east]   （一个网格都没有！）")

	print("[east] DONE fails=%d" % _fails)
	quit(0 if _fails == 0 else 1)

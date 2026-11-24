extends SceneTree

const FinalBoss := preload("res://scripts/yuuka_horror_boss.gd")
const HudScene := preload("res://scenes/hud.tscn")
const Arena := preload("res://scenes/next_level.tscn")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var floor_body := StaticBody3D.new()
	var floor_collision := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(200, 1, 200)
	floor_collision.shape = floor_box
	floor_body.position.y = -0.5
	floor_body.add_child(floor_collision)
	root.add_child(floor_body)
	var player := Node3D.new()
	player.add_to_group("player")
	player.position.z = 30
	root.add_child(player)
	var boss := FinalBoss.new()
	root.add_child(boss)
	boss.set_physics_process(false)
	var hud := HudScene.instantiate()
	root.add_child(hud)
	hud.bind_bosses([boss])
	boss.summon_spawned.connect(hud.add_summon)
	await physics_frame
	boss._raise_shield()
	var shield_anchor := boss.get_node_or_null("ShieldAnchor") as Node3D
	if not _check(shield_anchor != null and shield_anchor.has_node("ShieldCinders")
			and boss._shield_orbits.size() == 7, "shield builds at model center with orbit and cinder FX"):
		return
	var model_rest_y: float = boss.model.position.y
	boss.model.position.y += 8.0
	boss._tick_shield(0.0)
	if not _check(is_equal_approx(shield_anchor.position.y,
			boss.height * 0.5 + boss.model.position.y - model_rest_y),
			"shield anchor follows the boss leap" ):
		return
	boss.model.position.y = model_rest_y
	boss._clear_shield_fx()
	boss._shield_hp = 0.0
	boss._shield_left = 0.0
	boss.debug_cast("pigs")
	await create_timer(1.15).timeout
	boss.debug_cast("summon")
	await create_timer(1.25).timeout
	var bars := hud.get_node_or_null("SummonBars")
	if not _check(boss._alive_pigs() == 3
			and bars != null and bars.get_child_count() == 3, "spawn and HUD"):
		return
	var pig := boss._pigs[0] as Boss
	pig.set_physics_process(false)
	pig.call("_physics_process", 46.0)
	if not _check(boss._alive_pigs() == 3 and not bool(pig.get("_dying")), "permanent summons"):
		return
	var bar := bars.get_child(0).get_child(1) as ProgressBar
	pig.take_damage(50.0)
	if not _check(is_equal_approx(bar.value, pig.health), "independent HP"):
		return
	var protected_hp := boss.health
	boss.take_damage(200.0)
	if not _check(is_equal_approx(boss.health, protected_hp), "pigs protect boss"):
		return
	boss.health -= 500.0
	var hp := boss.health
	for i in 60:
		boss._physics_process(1.0 / 60.0)
	if not _check(is_equal_approx(boss.health, hp + 100.0), "100 HP per second"):
		return
	boss.health = boss.max_health - 0.5
	boss._physics_process(1.0 / 60.0)
	if not _check(boss.health == boss.max_health, "heal cap"):
		return
	for summon in boss._pigs:
		summon.take_damage(1000000.0)
	await process_frame
	if not _check(boss._alive_pigs() == 0, "all pigs defeated"):
		return
	protected_hp = boss.health
	boss.take_damage(200.0)
	if not _check(boss.health < protected_hp, "boss vulnerable after pigs defeated"):
		return
	boss.health -= 500.0
	hp = boss.health
	boss._physics_process(1.0 / 60.0)
	if not _check(bars.get_child_count() == 0 and boss.health == hp, "death removes bars and regen"):
		return
	boss.debug_cast("pigs")
	await create_timer(1.15).timeout
	boss.debug_reset()
	await create_timer(0.55).timeout
	if not _check(bars.get_child_count() == 0 and boss._alive_pigs() == 0, "encounter cleanup"):
		return
	print("Yuuka summons checks passed")
	quit(0)


func _check(condition: bool, detail: String) -> bool:
	if not condition:
		push_error(detail)
		quit(1)
	return condition

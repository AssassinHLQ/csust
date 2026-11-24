class_name MondrianHouse
extends Node3D
## 蒙德里安风格的两层大房子 —— 盖在「柴关电脑城」商店**正对面**那片空地上。
##
## ── 用户 2026-10-26 的原话 ──
## ① 「新建场景，进入入口在这个商店对面建个大房子，要有一二层，使用蒙德里安风格建筑做」
## ② 「房子靠后到接近边缘，不要挡店铺」
## ③ 「蒙德里安是风格，不要明写出来」
##
## ── 盖在哪（全部现场量过，不是估的）──
## `_probe_mondrian_spot.gd` 的结论（位置由 `game.gd::MONDRIAN_POS` 给）：
##   商店门中心 (27.30, 2.35, −12.66)；商店地板 Deck 铺到 x 20.01 ~ 40.00、
##   z −20.00 ~ +20.00（`shop.gd::_build_deck`）；Deck 南沿 z = +20.00 就是地块边。
## 本节点摆在 **(27.30, 0, +13.50)**：
##   南墙 z = +19.50、屋檐外沿 z = +20.00 —— 屋檐正好压在 Deck 南沿上；
##   北墙 z = +7.50 → 与商店门留 **20.16 m** 空地（② 要的就是这个「别挡店铺」）；
##   x 与商店门同心，从店里出来直走就能进这个大门。
##
## ⚠️ 本楼的一层地面**只有视觉、没有碰撞**（见 `_build_floor_slab()`），
##    玩家踩的是 Deck / 主平台，所以摆位时九个采样点（四角 + 四边中点 + 中心）
##    逐点打过射线确认处处有地 —— 挪楼之前先跑 `_probe_mondrian_spot.gd`。
##
## ── 门头上**不写字**（③）──
##    第一版门头挂了一块黑底白字的牌子，写「蒙德里安」。用户指出那是**风格名**，
##    不是这栋楼的名字 —— 把风格名挂在自己门头上，就像给一栋楼写「巴洛克式」。
##    所以牌子整块撤掉，只留立面原有那条黑门头（`DoorHead`）：黑白格子 + 红黄蓝，
##    风格自己说话。以后想给楼起名，在 `_build_lights()` 末尾按老写法加一个 Label3D 就行
##    （注意 `font_size × pixel_size` 才是字高，`outline_size` 必须给够，
##     `no_depth_test = true`，字面朝 −Z 时 `rotation.y = PI`）。
##
## ── 为什么是「代码建」而不是在编辑器里一块块摆 ──
## ① 蒙德里安的立面是**一张网格**：黑线把白底切成格子，再往格子里填红/蓝/黄。
##    这种构图用几十个盒子在编辑器里手摆，改一个数就要动一片；写成参数，改 `HALF_W`
##    整张立面跟着重排。
## ② 楼梯要「看得见的是台阶、踩上去是斜坡」（见下面 `_build_stairs()` 那段），
##    这种「视觉与碰撞故意不是同一个形状」的做法没法只靠摆节点表达。
##
## ── 尺寸一览（本节点局部坐标，单位米）──
##   外墙：x ±8.00、z ±6.00、高 8.00（一层 4.20 + 二层 3.80），墙厚 0.25
##   门洞：x ±1.10、高 2.60，开在北墙（−Z）
##   楼梯（斜坡）：贴西墙内侧，宽 1.60，从 y=0 斜着爬到 y=4.20（31°，见 `_build_stairs()`）
##   屋顶：8.00 ~ 8.30，四周挑檐 0.50
##
## ── 三个容易踩的坑（都写在正文对应位置）──
##   · 台面/柜体接地的那个面会和地砖**共面**（都在 y = 0）→ 一律往地下多伸 `SINK`。
##   · `CharacterBody3D` **不会上台阶**（`_verify_mesh_hut.gd` 量过：10 cm 的坎就把
##     `cast_motion` 的 safe 从 1.000 打到 0.387）→ 台阶只能当装饰，碰撞用整块斜坡。
##   · 立面上黑线与彩色板必须**一层压一层、各有各的凸出量**，否则两块的正面共面 = 闪。

## 相邻两块互相插进去的深度（米）。
## 两个盒子「正好贴着」= 两个面共面 = z-fighting，用户 2026-10-21 在柴关电脑城 上踩过一次。
const TUCK := 0.02
## 底部往地下多伸的深度（米）。凡是底面落在 y = 0 的东西都要加 ——
## 否则它的底面和地砖顶面（都在 y = 0）共面，走动时会闪。
const SINK := 0.02

# ══════════════════════════ 尺寸 ══════════════════════════

## 外墙半宽（x 方向）。±8.00 → 总面宽 **16.00 m**。
const HALF_W := 8.00
## 外墙半深（z 方向）。±6.00 → 总进深 **12.00 m**。
const HALF_D := 6.00
## 墙厚
const WALL_T := 0.25
## 一层地面 → 二层地面（= 二层楼板顶面）
const FLOOR_H := 4.20
## 二层地面 → 墙顶
const TOP_H := 8.00
## 楼板厚（二层楼板：3.95 ~ 4.20）
const SLAB_T := 0.25
## 屋顶板厚
const ROOF_T := 0.30
## 屋顶挑檐（四周各伸出多少）
const EAVE := 0.50

## 门洞半宽、门洞高
const DOOR_HALF := 1.10
const DOOR_H := 2.60

## 楼梯（2026-10-27 改成斜坡，见 `_build_stairs()`）
const STAIR_W := 1.60
## 斜坡总水平段长（z 上跨过的距离）
const STAIR_RUN := 7.00
## 斜坡总爬升
const STAIR_RISE := FLOOR_H
## 低 z 端（斜坡起点）的 z
const STAIR_Z0 := -4.30

## 立面线条的凸出量：彩色板 < 竖线 < 横线。
## 三级不同的凸出量保证**任何两条线交叉处都不共面**（共面就会闪）。
const FACE_PANEL := 0.05
## 立面上的每块装饰**都要埋进墙里**，而且埋得**各有各的深度**。
##
## ⚠️ 两个都试过、都不行的做法：
##    ① 背面贴墙（埋 0）：所有线块的背面都和墙的外表面共面 → 和墙抢像素；
##    ② 背面离墙留缝：所有线块的背面对齐到同一个平面上 → **它们互相**抢像素。
##       `_verify_mondrian.gd` 量出成对的「PillarN ↔ BandN 轴2 0.084 m²」，
##       正是用户 2026-10-21 在柴关电脑城 上看到的那类闪烁。
## 现在：每块都往墙里埋，三种元素埋得**不一样深**（板 0.11 < 竖线 0.08 < 横线 0.05），
## 背面全在墙体内部（被墙的正面挡住、根本不渲染），彼此也不在同一平面上。
const EMBED_PANEL := 0.11
const EMBED_PILLAR := 0.08
const EMBED_BAND := 0.05
const FACE_PILLAR := 0.07
const FACE_BAND := 0.09

## 横线**不要顶到墙的边**：屋顶/墙的分缝线、墙角线都在 ±HALF_W / ±HALF_D 上，
## 横线的端面一落在那里就和墙的端面**同向共面**（`_verify_mondrian.gd` 抓出 40 组，
## 每组 ~0.015 m²：站在墙角边上走动时那一条 30 cm × 5 cm 会闪）。
## 现在每条横线两端各缩 `EDGE` —— 离墙边 12 mm，肉眼看不出来，但不再共面。
const EDGE := 0.012

## 单独 instance 出来看效果时打开；`game.gd` 里是显式 `build()`（和 shop.gd 一个套路）
@export var auto_build := false

var _mat: Dictionary[String, Material] = {}
var _body: StaticBody3D
var _decor: Node3D
var _built := false
var solid_count := 0
var decor_count := 0


func _ready() -> void:
	if auto_build:
		build()
	# 音乐触发区：烘焙版（`mondrian_house_baked.tscn`）和程序化版都要建，
	# 所以放在 `auto_build` 判断之外（见 `_build_music_zone`）。
	_build_music_zone()


func build() -> void:
	if _built:
		return
	_built = true
	_make_materials()
	_body = StaticBody3D.new()
	_body.name = "Body"
	add_child(_body)
	_decor = Node3D.new()
	_decor.name = "Decor"
	add_child(_decor)
	_build_walls()
	_build_floor_slab()
	_build_stairs()
	_build_roof()
	_build_facade()
	_build_interior()
	_build_lights()
	_report()


# ══════════════════════════ 材质 ══════════════════════════

## 蒙德里安的四种颜色取自他自己的画（Composition with Red Blue and Yellow, 1930）：
## 红 #DD0100、蓝 #225095、黄 #FAC901，底是**略带暖调的灰白**（不是纯白 ——
## 纯白在室外阳光下会过曝成一团死白，反而看不出格子）。
func _make_materials() -> void:
	_mat["white"] = _std(Color(0.945, 0.937, 0.910), 0.86)
	_mat["black"] = _std(Color(0.075, 0.075, 0.075), 0.55)
	_mat["red"] = _std(Color(0.855, 0.098, 0.086), 0.62)
	_mat["blue"] = _std(Color(0.106, 0.286, 0.596), 0.62)
	_mat["yellow"] = _std(Color(0.965, 0.749, 0.086), 0.62)
	# 室内地面：暖灰（比外墙深一档，脚下有分量）
	_mat["floor"] = _std(Color(0.62, 0.60, 0.56), 0.88)
	# 二层地面：浅一号，进深方向不会糊成一片
	_mat["floor2"] = _std(Color(0.70, 0.68, 0.64), 0.86)
	# 楼梯踏面
	_mat["stair"] = _std(Color(0.78, 0.76, 0.72), 0.80)
	# 玻璃：半透明、双面（从里往外也要看得见）
	var glass := _std(Color(0.62, 0.80, 0.88, 0.18), 0.06)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass.metallic_specular = 0.9
	_mat["glass"] = glass
	# 灯管
	var lamp := _std(Color(0.96, 0.94, 0.86), 0.60)
	lamp.emission_enabled = true
	lamp.emission = Color(1.0, 0.92, 0.74)
	lamp.emission_energy_multiplier = LAMP_EMISSION
	_mat["lamp"] = lamp


func _std(col: Color, rough: float, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m


# ══════════════════════════ 建模小工具 ══════════════════════════

## 有碰撞的盒子（网格 + `BoxShape3D` 成对出现）。
## ⚠️ 不走 CSG：CSG 的碰撞要 `use_collision = true` 才生成，而且布尔运算在
##    8 m 高的墙上会把门洞切成许多碎面，反而更难维护。
func _solid(node_name: String, center: Vector3, size: Vector3, mat: Material) -> void:
	_box_into(_body, node_name, center, size, mat, true)
	solid_count += 1


## 纯装饰（看得见摸不着）
func _deco(node_name: String, center: Vector3, size: Vector3, mat: Material) -> void:
	_box_into(_decor, node_name, center, size, mat, false)
	decor_count += 1


## 只有碰撞、没有网格（楼梯那块隐形斜坡用这个）
func _collide(node_name: String, center: Vector3, size: Vector3,
		basis: Basis = Basis.IDENTITY) -> void:
	var cs := CollisionShape3D.new()
	cs.name = node_name
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.transform = Transform3D(basis, center)
	_body.add_child(cs)
	solid_count += 1


func _box_into(parent: Node3D, node_name: String, center: Vector3, size: Vector3,
		mat: Material, with_collision: bool) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.name = _unique_name(parent, node_name)
	mi.position = center
	parent.add_child(mi)
	if with_collision:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		cs.shape = bs
		cs.name = mi.name + "Shape"
		cs.position = center
		parent.add_child(cs)


## 同名兄弟（立面上一排竖线、一排台阶）自动加 _1 _2 后缀，
## 免得 Godot 自动改成 `@MeshInstance3D@108` 这种读不懂的名字。
func _unique_name(parent: Node3D, base: String) -> String:
	var nm := base
	var n := 1
	while parent.has_node(NodePath(nm)):
		nm = "%s_%d" % [base, n]
		n += 1
	return nm


# ══════════════════════════ 屋壳（四面墙 + 门窗洞）══════════════════════════

## 四面墙。每面墙**按门窗洞切成若干块**再逐块建 —— 这是「用盒子拼出洞口」的唯一办法。
##
## 为什么不用 CSG 一次挖出来：见 `_solid()` 上面那段（碰撞要单独开关、布尔会产生碎面）。
## 为什么四面墙都从 y = −SINK 起：见 `SINK` 的注释（底面与地砖共面会闪）。
##
## 洞口一览：
##   北墙（−Z）：门 x ±1.10、y 0~2.60
##   南墙（+Z）：窗 x 2.50~6.50、y 5.00~7.20（二层）
##   东墙（+X）：窗 z −4.00~0.00，y 1.00~3.20（一层）/ 5.00~7.20（二层）
##   西墙（−X）：窗 z 0.50~4.50，y 1.00~3.20（一层）/ 5.00~7.20（二层）
func _build_walls() -> void:
	var w: Material = _mat["white"]
	var y0 := -SINK
	var y1 := TOP_H
	var full_h := y1 - y0
	var mid_y := (y0 + y1) * 0.5
	var oz := HALF_D - WALL_T * 0.5      # 南北墙在 z 上的中心
	var ox := HALF_W - WALL_T * 0.5      # 东西墙在 x 上的中心
	# ⚠️ 东西墙的 z 范围要**缩在两个墙厚之间**（±(HALF_D − WALL_T) = ±5.75）。
	#    第一版让它们也铺到 ±6.00（= 南北墙的外表面），四个墙角就各有一对
	#    「共面 + 重叠 2.005 m²」的面 —— `_verify_mondrian.gd` 一次抓出 72 组，
	#    正是用户 2026-10-21 在柴关电脑城 上看到的那种「边上一走动就闪」。
	#    现在：南北墙占满全宽（x ±8.00），东西墙夹在它们中间（z ±5.75），
	#    四角是**贴边对接**而不是互相插进去。
	var zin := HALF_D - WALL_T           # 5.75

	# ── 北墙：门 x ±1.10、高 2.60 ──
	_solid("WallN_W", Vector3((-HALF_W - DOOR_HALF) * 0.5, mid_y, -oz),
		Vector3(HALF_W - DOOR_HALF, full_h, WALL_T), w)
	_solid("WallN_E", Vector3((HALF_W + DOOR_HALF) * 0.5, mid_y, -oz),
		Vector3(HALF_W - DOOR_HALF, full_h, WALL_T), w)
	# 门楣：门顶 2.60 → 墙顶 8.00
	_solid("WallN_Lintel", Vector3(0.0, (DOOR_H + y1) * 0.5, -oz),
		Vector3(DOOR_HALF * 2.0, y1 - DOOR_H, WALL_T), w)

	# ── 南墙：二层窗 x 2.50~6.50、y 5.00~7.20 ──
	_solid("WallS_W", Vector3((-HALF_W + 2.50) * 0.5, mid_y, oz),
		Vector3(2.50 + HALF_W, full_h, WALL_T), w)
	_solid("WallS_Sill", Vector3(4.50, (y0 + 5.00) * 0.5, oz),
		Vector3(4.00, 5.00 - y0, WALL_T), w)
	_solid("WallS_Head", Vector3(4.50, (7.20 + y1) * 0.5, oz),
		Vector3(4.00, y1 - 7.20, WALL_T), w)
	_solid("WallS_E", Vector3((6.50 + HALF_W) * 0.5, mid_y, oz),
		Vector3(HALF_W - 6.50, full_h, WALL_T), w)
	_deco("GlassS", Vector3(4.50, (5.00 + 7.20) * 0.5, oz),
		Vector3(4.00, 7.20 - 5.00, 0.06), _mat["glass"])

	# ── 东墙：窗 z −4.00~0.00，两层各一扇（z 夹在 ±5.75 之间）──
	# ⚠️ 2026-10-26 修：北侧这块的 z 跨度原来写成 `4.00 - zin` = **−1.75（负数）**，
	#    `BoxShape3D` 直接报 "size cannot be negative"，而且**这块墙压根没生成** ——
	#    东墙 z −5.75 ~ −4.00 那一段是个洞，从外面能直接看进屋里（启动日志里那行
	#    ERROR 就是它）。现在按注释里的范围算：跨度 = `zin − 4.00`、中心不变。
	_solid("WallE_N", Vector3(ox, mid_y, (-zin - 4.00) * 0.5),
		Vector3(WALL_T, full_h, zin - 4.00), w)                      # −5.75 ~ −4.00
	_solid("WallE_S", Vector3(ox, mid_y, (zin + 0.00) * 0.5),
		Vector3(WALL_T, full_h, zin), w)                             # 0.00 ~ +5.75
	_solid("WallE_Sill1", Vector3(ox, (y0 + 1.00) * 0.5, -2.00),
		Vector3(WALL_T, 1.00 - y0, 4.00), w)
	_solid("WallE_Mid", Vector3(ox, (3.20 + 5.00) * 0.5, -2.00),
		Vector3(WALL_T, 5.00 - 3.20, 4.00), w)
	_solid("WallE_Top", Vector3(ox, (7.20 + y1) * 0.5, -2.00),
		Vector3(WALL_T, y1 - 7.20, 4.00), w)
	_deco("GlassE1", Vector3(ox, (1.00 + 3.20) * 0.5, -2.00),
		Vector3(0.06, 3.20 - 1.00, 4.00), _mat["glass"])
	_deco("GlassE2", Vector3(ox, (5.00 + 7.20) * 0.5, -2.00),
		Vector3(0.06, 7.20 - 5.00, 4.00), _mat["glass"])

	# ── 西墙：窗 z 0.50~4.50，两层各一扇 ──
	_solid("WallW_N", Vector3(-ox, mid_y, (0.50 - zin) * 0.5),
		Vector3(WALL_T, full_h, zin + 0.50), w)                      # −5.75 ~ +0.50
	_solid("WallW_S", Vector3(-ox, mid_y, (zin + 4.50) * 0.5),
		Vector3(WALL_T, full_h, zin - 4.50), w)                      # +4.50 ~ +5.75
	_solid("WallW_Sill1", Vector3(-ox, (y0 + 1.00) * 0.5, 2.50),
		Vector3(WALL_T, 1.00 - y0, 4.00), w)
	_solid("WallW_Mid", Vector3(-ox, (3.20 + 5.00) * 0.5, 2.50),
		Vector3(WALL_T, 5.00 - 3.20, 4.00), w)
	_solid("WallW_Top", Vector3(-ox, (7.20 + y1) * 0.5, 2.50),
		Vector3(WALL_T, y1 - 7.20, 4.00), w)
	_deco("GlassW1", Vector3(-ox, (1.00 + 3.20) * 0.5, 2.50),
		Vector3(0.06, 3.20 - 1.00, 4.00), _mat["glass"])
	_deco("GlassW2", Vector3(-ox, (5.00 + 7.20) * 0.5, 2.50),
		Vector3(0.06, 7.20 - 5.00, 4.00), _mat["glass"])


# ══════════════════════════ 一层地面 + 二层楼板 ══════════════════════════

## 一层地面：**视觉有、碰撞没有**。
##
## 顶面在 0.02，而地砖在 0.00 —— 差 2 cm。这一版玩家已经能上 0.30 m 的台阶
## （`step_climb.gd`），2 cm 的坎完全不是问题；但**依然不给碰撞**，原因是
## 「底面和地砖共面」这个老毛病：给碰撞就得让底面落到 y = 0，而 0 和地砖顶面
## 重合 → 闪。代价只是玩家小腿陷进去 2 cm（4 m 外的越肩相机上约 2 px，看不出来）
## —— `mesh_hut.tscn` 的 `FloorPlate` 是同一个取舍。
##
## ⚠️ 底面从 −0.01 起（不是 0）：0 会和地砖顶面共面 → 闪。
func _build_floor_slab() -> void:
	_deco("FloorPlate", Vector3(0.0, (-0.01 + 0.02) * 0.5, 0.0 - 0.0),
		Vector3(HALF_W * 2.0 - WALL_T * 2.0, 0.03, HALF_D * 2.0 - WALL_T * 2.0),
		_mat["floor"])

	# ── 二层楼板：整块**减去**楼梯井 ──
	# 井口 = x −7.75 ~ −6.15、z −4.30 ~ +2.70（正好罩住整段楼梯，见 `_build_stairs()`）。
	# 拆成三块：东侧一大块 + 西侧南北两条窄带。
	var slab_y := FLOOR_H - SLAB_T * 0.5
	var xe1 := -HALF_W + WALL_T          # −7.75 西墙内表面
	var xe2 := -HALF_W + WALL_T + STAIR_W  # −6.15 楼梯东沿
	var zi0 := HALF_D - WALL_T           # +5.75
	var stair_lo := STAIR_Z0             # −4.30 斜坡起点
	var stair_hi := STAIR_Z0 + STAIR_RUN                        # +2.70 斜坡终点（接二层楼板）
	# 东侧主体：x −6.15 ~ +7.75
	_solid("SlabE", Vector3((xe2 + HALF_W - WALL_T) * 0.5, slab_y, 0.0),
		Vector3(HALF_W - WALL_T - xe2, SLAB_T, zi0 * 2.0), _mat["floor2"])
	# 西侧北条：z −5.75 ~ −4.30
	var n_len := stair_lo + zi0
	_solid("SlabWN", Vector3((xe1 + xe2) * 0.5, slab_y, (-zi0 + stair_lo) * 0.5),
		Vector3(STAIR_W, SLAB_T, n_len), _mat["floor2"])
	# 西侧南条：z +2.70 ~ +5.75
	_solid("SlabWS", Vector3((xe1 + xe2) * 0.5, slab_y, (stair_hi + zi0) * 0.5),
		Vector3(STAIR_W, SLAB_T, zi0 - stair_hi), _mat["floor2"])


# ══════════════════════════ 楼梯（斜坡）══════════════════════════
#
# 2026-10-27 用户：「楼梯换斜坡」。
#
# 原来 20 级真踏步（0.21 高 × 0.35 深，31°）+ 21 块阶梯状栏板：
#   · 每上一级都要 `step_climb` 抬一次身体，镜头一跳一跳；
#   · 截图里相机贴着走时还卡进了竖直栏板。
# 现在整段改成**一整块 31° 斜坡**：
#   · 视觉 = `PrismMesh` 楔块（底面贴地、斜面朝上、高的一端竖直收口）；
#   · 碰撞 = 一块同角度的旋转盒，**顶面与斜面重合**；
#   · 栏板 = 沿坡面倾斜的板（不再是阶梯），底面贴着斜面。
# Godot 的 `CharacterBody3D` 只要坡度小于 `floor_max_angle`（默认 45°）就能直接走上去，
# 这里 31° 富余，所以**不再依赖 `step_climb`**。反过来：以后把坡度调陡过 45°，
# 人会走不上去，得同步改玩家的 `floor_max_angle`。
#
# 尺寸沿用原楼梯：宽 1.60（x −7.75 ~ −6.15）、水平 7.00（z −4.30 ~ +2.70）、高 4.20。
# 楔块往 z 多伸 2 cm（`RAMP_OVERLAP`），让高的一端塞进二层楼板底下 ——
# 否则楔块的竖直背面和楼板端面在 z = 2.70 共面，站在一层会看到一条闪的接缝。
const RAMP_OVERLAP := 0.02
const RAMP_THICKNESS := 0.24
const GUARD_HEIGHT := 0.95

func _build_stairs() -> void:
	var run := STAIR_RUN + RAMP_OVERLAP              # 7.02
	var rise := STAIR_RISE                           # 4.20
	var angle := atan2(rise, run)                    # ≈ 30.9°
	var slope_len := sqrt(run * run + rise * rise)   # ≈ 8.18
	var z0 := STAIR_Z0                               # −4.30
	var cx := -HALF_W + WALL_T + STAIR_W * 0.5       # 楼梯中线 x = −6.95
	var mid := Vector3(cx, rise * 0.5, z0 + run * 0.5)
	# 斜面法线（朝上、朝 −Z）与「盒的 +Y 沿法线」的旋转
	var normal := Vector3(0.0, cos(angle), -sin(angle))
	var tilt := Basis(Vector3.RIGHT, -angle)

	# ── ① 楔块视觉：三角形截面在 XY，沿 Z 挤出；绕 Y 转 −90° 后
	#      「竖直边」落在 +Z（高的一端），挤出方向变成世界 X（宽度）。
	var prism := PrismMesh.new()
	prism.size = Vector3(run, rise, STAIR_W)
	prism.left_to_right = 1.0                        # 顶点靠 +X = 直角三角形
	var ramp := MeshInstance3D.new()
	ramp.name = "Ramp"
	ramp.mesh = prism
	ramp.material_override = _mat["stair"]
	ramp.rotation.y = -PI * 0.5
	ramp.position = mid
	_decor.add_child(ramp)
	decor_count += 1

	# ── ② 碰撞：旋转盒。中心沿法线往下半个厚度 ⇒ 顶面严格落在斜面上。
	_collide("RampShape", mid - normal * (RAMP_THICKNESS * 0.5),
		Vector3(STAIR_W, RAMP_THICKNESS, slope_len), tilt)
	var underfill := CollisionShape3D.new()
	underfill.name = "StairUnderfillShape"
	var underfill_shape := ConvexPolygonShape3D.new()
	var x_west := cx - STAIR_W * 0.5
	var x_east := cx + STAIR_W * 0.5
	var z_high := z0 + run
	underfill_shape.points = PackedVector3Array([
		Vector3(x_west, 0.0, z0), Vector3(x_east, 0.0, z0),
		Vector3(x_west, 0.0, z_high), Vector3(x_east, 0.0, z_high),
		Vector3(x_west, rise, z_high), Vector3(x_east, rise, z_high),
	])
	underfill.shape = underfill_shape
	_body.add_child(underfill)
	solid_count += 1

	# ── ③ 东侧斜栏板：底面贴斜面，垂直坡面往上 0.95 m
	# 护栏放在楼梯**外侧**（原来缩进 0.06，1.6 m 宽的楼梯只剩 0.94 m 可走，
	# 东侧靠边的玩家会被端头卡在入口）
	var guard_x := cx + STAIR_W * 0.5 + 0.06
	var guard_c := Vector3(guard_x, mid.y, mid.z) + normal * (GUARD_HEIGHT * 0.5)
	var guard_mesh := MeshInstance3D.new()
	guard_mesh.name = "Guard"
	var gm := BoxMesh.new()
	gm.size = Vector3(0.12, GUARD_HEIGHT, slope_len)
	guard_mesh.mesh = gm
	guard_mesh.material_override = _mat["black"]
	guard_mesh.transform = Transform3D(tilt, guard_c)
	_decor.add_child(guard_mesh)
	decor_count += 1
	_collide("GuardShape", guard_c, gm.size, tilt)

	# ── ③b 东侧三角封板 + 南端竖墙：把楼梯底下封成实体 ──
	# 不封的话玩家会从东边钻进坡道底下，抬头看到一整块灰色底面，
	# 误以为「楼梯被堵住」（用户 2026-11-02 截图就是坡道底面）。
	# 东侧三角梯帮：视觉是一块直角三角形（跟着坡度收口），
	# 碰撞用一块贴坡面的厚盒把楼梯底下封死 —— 玩家从东边钻不进去。
	var side_x := cx + STAIR_W * 0.5 + 0.08
	var side := MeshInstance3D.new()
	side.name = "StairSide"
	var sp := PrismMesh.new()
	sp.size = Vector3(run, rise, 0.14)
	sp.left_to_right = 1.0
	side.mesh = sp
	side.material_override = _mat["white"]
	side.rotation.y = -PI * 0.5
	side.position = Vector3(side_x, rise * 0.5, z0 + run * 0.5)
	_decor.add_child(side)
	decor_count += 1
	_collide("StairSideShape", Vector3(side_x, rise * 0.5, z0 + run * 0.5) - normal * 1.2,
		Vector3(0.14, 2.4, slope_len), tilt)
	# 南端竖墙：封住楼梯背面。宽缩 4 cm、顶停 4.10（埋在楼板里）、北面退到 2.72，
	# 避免和二层楼板的北面/顶面共面闪。
	_solid("StairEnd", Vector3(cx, 2.05, z0 + run + 0.08),
		Vector3(STAIR_W - 0.04, 4.10, 0.14), _mat["white"])
	# 南端指示牌：从屋里南侧过来会先撞到这面墙，牌子上写「楼梯 →」绕到东侧上口
	_deco("StairSignPlate", Vector3(cx, 1.90, z0 + run + 0.18),
		Vector3(2.00, 0.70, 0.05), _mat["black"])
	var sign := Label3D.new()
	sign.name = "StairSign"
	sign.text = "楼梯 →"
	var sign_font := load("res://assets/ui/gamedev_sign_12px.ttf") as FontFile
	if sign_font != null:
		sign.font = sign_font
	sign.font_size = 12
	sign.pixel_size = 0.035
	sign.position = Vector3(cx, 1.90, z0 + run + 0.21)
	sign.modulate = Color(0.95, 0.93, 0.86, 1)
	sign.outline_size = 0
	sign.alpha_cut = 1
	sign.alpha_antialiasing_mode = 0
	sign.texture_filter = 2
	_decor.add_child(sign)
	decor_count += 1

	# ── ④ 侧面（朝屋里的 +X 面）贴三块色板：整块三角白墙太素，
	#      照原来彩色踏步的配色留三段颜色。都在斜面下方的三角形里、凸出侧面 1.2 cm。
	for spec in [["RampRed", -3.95, -2.95, 0.05, 0.75, "red"],
			["RampBlue", -1.70, -0.30, 0.10, 1.90, "blue"],
			["RampYellow", 0.40, 1.50, 0.15, 3.10, "yellow"]]:
		var pz0: float = spec[1]
		var pz1: float = spec[2]
		var py0: float = spec[3]
		var py1: float = spec[4]
		var panel := MeshInstance3D.new()
		panel.name = str(spec[0])
		var pm := BoxMesh.new()
		pm.size = Vector3(0.02, py1 - py0, pz1 - pz0)
		panel.mesh = pm
		panel.material_override = _mat[str(spec[5])]
		panel.position = Vector3(cx + STAIR_W * 0.5 + 0.002,
			(py0 + py1) * 0.5, (pz0 + pz1) * 0.5)
		_decor.add_child(panel)
		decor_count += 1

	# ── ⑤ 三道彩色横带（蒙德里安配色）：贴着斜面上方 2 mm，纯装饰
	for spec in [["BandRed", 0.20, "red"], ["BandBlue", 0.47, "blue"],
			["BandYellow", 0.74, "yellow"]]:
		var t: float = spec[1]
		var at := Vector3(cx, lerpf(0.0, rise, t), lerpf(z0, z0 + run, t)) + normal * 0.012
		var band := MeshInstance3D.new()
		band.name = str(spec[0])
		var bm := BoxMesh.new()
		bm.size = Vector3(STAIR_W - 0.02, 0.02, 0.32)
		band.mesh = bm
		band.material_override = _mat[str(spec[2])]
		band.transform = Transform3D(tilt, at)
		_decor.add_child(band)
		decor_count += 1


# ══════════════════════════ 屋顶 ══════════════════════════

## 屋顶 = 一块厚 0.30 的白板 + 四周一圈黑檐口（Mondrian 的黑线在这里收口）。
## 板底 8.00 = 墙顶，**贴边**不是重叠；檐口再往外挑 0.50。
func _build_roof() -> void:
	_solid("Roof", Vector3(0.0, TOP_H + ROOF_T * 0.5, 0.0),
		Vector3((HALF_W + EAVE) * 2.0, ROOF_T, (HALF_D + EAVE) * 2.0), _mat["white"])
	# 檐口：四条边的黑边，比屋面板**薄**一点但更往外一点，形成一圈阴影线
	var t := 0.22
	for spec in [
		["EaveN", Vector3(0.0, TOP_H + ROOF_T + 0.10, -(HALF_D + EAVE))],
		["EaveS", Vector3(0.0, TOP_H + ROOF_T + 0.10, HALF_D + EAVE)],
	]:
		_deco(str(spec[0]), spec[1] as Vector3,
			Vector3((HALF_W + EAVE) * 2.0 + 0.30, t, 0.34), _mat["black"])
	for spec in [
		["EaveW", Vector3(-(HALF_W + EAVE), TOP_H + ROOF_T + 0.10, 0.0)],
		["EaveE", Vector3(HALF_W + EAVE, TOP_H + ROOF_T + 0.10, 0.0)],
	]:
		# ⚠️ 东西这两条要**缩到南北两条之间**：(HALF_D + EAVE) × 2 − 0.34。
		#    第一版两条都顶到角上，四个角各有一对 0.054 m² 的共面面 → 会闪。
		_deco(str(spec[0]), spec[1] as Vector3,
			Vector3(0.34, t, (HALF_D + EAVE) * 2.0 - 0.34), _mat["black"])


# ══════════════════════════ 立面（蒙德里安）══════════════════════════
#
# 构图规则（照着 Mondrian 的 Composition 系列）：
#   · 白底；
#   · 若干**等宽黑线**把白底切成大小不一的矩形；
#   · 只有少数几个矩形被填成红/蓝/黄，其余一律留白；
#   · 线的粗细一致、位置不对称 —— 这是「画」和「贴瓷砖」的区别。
#
# ⚠️ 三条硬性规矩（都是踩过坑之后定下来的）：
#   1. **三种元素的凸出量必须互不相同**（`FACE_PANEL` < `FACE_PILLAR` < `FACE_BAND`）：
#      彩色板和黑线一旦同深，两条边在转角处就共面 → 用户 2026-10-21 在柴关电脑城 上
#      看到的那种「边上一走动就闪」。三层深度让横线永远压在竖线上面。
#   2. **线不许等距**：等距的网格读起来是窗棂、是瓷砖，不是画。每个立面的竖线
#      间距都刻意做得长短不一。
#   3. **黑线不贯穿整面**：Mondrian 的线常常在半途停住。贯穿 + 等距 = 格子布。
#      所以每条线单独给起止，不是「一根从东墙量到西墙」。
func _build_facade() -> void:
	_build_facade_north()
	_build_facade_south()
	_build_facade_side(1.0)      # +X 东
	_build_facade_side(-1.0)     # −X 西


## 北立面（正面，朝商店）。门开在这里，所以门两侧的线要避开洞口。
func _build_facade_north() -> void:
	var zf := -HALF_D                     # 北立面外表面
	# 中心 = 正面与背面中点；正面在墙外 FACE_x、背面在墙内 EMBED_x
	var z_p := zf + (EMBED_PILLAR - FACE_PILLAR) * 0.5
	var z_d := zf + (EMBED_PANEL - FACE_PANEL) * 0.5
	var z_b := zf + (EMBED_BAND - FACE_BAND) * 0.5
	var t_p := FACE_PILLAR + EMBED_PILLAR
	var t_d := FACE_PANEL + EMBED_PANEL
	var t_b := FACE_BAND + EMBED_BAND

	# ── 竖线：x 位置 / 起点 y / 终点 y（门那两条从门顶起）──
	# 长度刻意不齐：−5.00 只到 6.30 就停，3.20 从 2.90 才起 —— 这是「画」的关键。
	# ⚠️ 门那两条的**下端点要抬 0.01**：原来是正好 DOOR_H = 2.60，
	#    和 `WallN_Lintel` 的底面同高 → 同向共面 0.011 m²（门口上方那两条竖线会闪）。
	for spec in [[-6.60, 0.0, TOP_H - 0.02], [-5.00, 0.0, 6.30],
			[-DOOR_HALF, DOOR_H + 0.01, TOP_H - 0.02], [DOOR_HALF, DOOR_H + 0.01, TOP_H - 0.02],
			[3.20, 2.90, TOP_H - 0.02], [6.10, 0.0, 4.20]]:
		var px: float = spec[0]
		var y0: float = spec[1]
		var y1: float = spec[2]
		_deco("PillarN", Vector3(px, (y0 + y1) * 0.5, z_p),
			Vector3(0.28, y1 - y0, t_p), _mat["black"])

	# ── 横线：y 位置 / x 起点 / x 终点（在门洞上方断开）──
	# ⚠️ 顶到墙边的两条（±HALF_W）各缩 `EDGE`，见 `EDGE` 的注释。
	for spec in [[2.90, -HALF_W, -2.30], [2.90, 2.30, HALF_W],
			[FLOOR_H, -HALF_W, HALF_W], [6.30, -7.40, 1.60],
			[TOP_H - 0.22, -HALF_W, HALF_W]]:
		var py: float = spec[0]
		var x0: float = spec[1]
		var x1: float = spec[2]
		_deco("BandN", Vector3((x0 + x1) * 0.5, py, z_b),
			Vector3(maxf(x1 - x0 - EDGE * 2.0, 0.05), 0.30, t_b), _mat["black"])

	# ── 彩色矩形：贴在格子里，四周留出黑线的位置 ──
	_deco("PanelNRed", Vector3(-7.05, 5.05, z_d), Vector3(1.10, 1.90, t_d),
		_mat["red"])
	_deco("PanelNYellow", Vector3(4.30, 7.35, z_d), Vector3(2.80, 1.00, t_d),
		_mat["yellow"])
	_deco("PanelNBlue", Vector3(5.55, 3.60, z_d), Vector3(1.10, 1.00, t_d),
		_mat["blue"])

	# ── 门套：黑门楣 + 深色门槛 ──
	# ⚠️ 门头这块要**比门楣（2.60 起）抬高 2 cm**：
	#    同底面时 `_verify_mondrian.gd` 会报「WallN_Lintel ↔ DoorHead 轴1 −面 0.110 m²」。
	_deco("DoorHead", Vector3(0.0, DOOR_H + 0.17, z_b),
		Vector3(DOOR_HALF * 2.0 + 0.56, 0.30, t_b), _mat["black"])
	# ⚠️ 门槛要**比一层地面低一档**（顶面 0.020 → 0.040），否则和
	#    `FloorPlate`（顶面 0.020）在 y 上共面、面积 0.110 m² → 会闪。
	_deco("DoorSill", Vector3(0.0, 0.020, -HALF_D + WALL_T * 0.5),
		Vector3(DOOR_HALF * 2.0, 0.04, WALL_T + 0.10), _mat["black"])


## 南立面（背面）。二层那扇窗 x 2.50~6.50 / y 5.00~7.20 要避开线。
func _build_facade_south() -> void:
	var zf := HALF_D
	var z_p := zf - (EMBED_PILLAR - FACE_PILLAR) * 0.5
	var z_d := zf - (EMBED_PANEL - FACE_PANEL) * 0.5
	var z_b := zf - (EMBED_BAND - FACE_BAND) * 0.5
	var t_p := FACE_PILLAR + EMBED_PILLAR
	var t_d := FACE_PANEL + EMBED_PANEL
	var t_b := FACE_BAND + EMBED_BAND

	for spec in [[-6.90, 0.0, TOP_H - 0.02], [-4.10, 0.0, 4.98], [1.20, 5.02, TOP_H - 0.02],
			[6.90, 0.0, 7.18]]:
		var px: float = spec[0]
		var y0: float = spec[1]
		var y1: float = spec[2]
		_deco("PillarS", Vector3(px, (y0 + y1) * 0.5, z_p),
			Vector3(0.28, y1 - y0, t_p), _mat["black"])
	for spec in [[2.20, -HALF_W, 2.50], [2.20, 6.50, HALF_W],
			[TOP_H - 0.22, -HALF_W, HALF_W]]:
		var py: float = spec[0]
		var x0: float = spec[1]
		var x1: float = spec[2]
		_deco("BandS", Vector3((x0 + x1) * 0.5, py, z_b),
			Vector3(maxf(x1 - x0 - EDGE * 2.0, 0.05), 0.30, t_b), _mat["black"])

	_deco("PanelSBlue", Vector3(-7.10, 6.60, z_d), Vector3(0.90, 2.20, t_d),
		_mat["blue"])
	_deco("PanelSYellow", Vector3(-1.30, 1.60, z_d), Vector3(2.20, 1.40, t_d),
		_mat["yellow"])


## 东/西立面。`side` = +1 东、−1 西。
## 这两面各有一扇 4 m 宽的窗（一层 y 1.00~3.20、二层 y 5.00~7.20），
## 线要绕开窗洞，所以竖线只放在窗洞之外，横线在窗上下各压一道。
func _build_facade_side(side: float) -> void:
	var xf := HALF_W * side
	var x_p := xf + (FACE_PILLAR - EMBED_PILLAR) * 0.5 * side
	var x_b := xf + (FACE_BAND - EMBED_BAND) * 0.5 * side
	var t_p := FACE_PILLAR + EMBED_PILLAR
	var t_b := FACE_BAND + EMBED_BAND
	var t_d := FACE_PANEL + EMBED_PANEL
	var tag := "E" if side > 0.0 else "W"
	# 窗的 z 范围（和 `_build_walls()` 里的一致）
	var wz0 := -4.00 if side > 0.0 else 0.50
	var wz1 := 0.00 if side > 0.0 else 4.50
	var zp_left := wz0 - 1.60
	var zp_right := wz1 + 1.60

	for spec in [[zp_left, 0.0, TOP_H - 0.02], [zp_right, 0.0, 4.98]]:
		var pz: float = spec[0]
		var y0: float = spec[1]
		var y1: float = spec[2]
		_deco("Pillar%s" % tag, Vector3(x_p, (y0 + y1) * 0.5, pz),
			Vector3(t_p, y1 - y0, 0.28), _mat["black"])
	# 窗洞上下各一道（贴着窗台/窗顶走，绕开玻璃）
	# ⚠️ 横线的**顶/底面不能和墙的分缝平面重合**（墙在 y = 1.00 / 3.20 / 5.00 / 7.20
	#    处分块），否则「BandE ↔ WallE_Sill1 轴1 +面 0.200 m²」这种成对共面会闪。
	#    原来四条分别在 0.85 / 3.35 / 4.85 / 7.35，**四条全中**；而且 7.35 那条
	#    还横穿窗洞。现在改成窗下 0.82、两层窗之间 4.10、窗上 7.62。
	for spec in [[0.82, -HALF_D, HALF_D], [4.10, wz0 - 0.10, wz1 + 0.10],
			[7.62, -HALF_D, HALF_D]]:
		var py: float = spec[0]
		var z0: float = spec[1]
		var z1: float = spec[2]
		_deco("Band%s" % tag, Vector3(x_b, py, (z0 + z1) * 0.5),
			Vector3(t_b, 0.30, maxf(z1 - z0 - EDGE * 2.0, 0.05)), _mat["black"])

	# 彩色板：一块吊在二层高处，一块压在一层低处。
	# 三种元素埋进墙里的深度不同（板 0.11 > 竖线 0.08 > 横线 0.05），见 `EMBED_*`。
	var hi_mat: Material = _mat["blue"] if side > 0.0 else _mat["red"]
	var lo_mat: Material = _mat["red"] if side > 0.0 else _mat["yellow"]
	var xdp := xf + (FACE_PANEL - EMBED_PANEL) * 0.5 * side
	_deco("Panel%sHi" % tag, Vector3(xdp, 6.20, zp_left), Vector3(t_d, 1.90, 2.20),
		hi_mat)
	_deco("Panel%sLo" % tag, Vector3(xdp, 0.55, zp_right), Vector3(t_d, 0.90, 2.40),
		lo_mat)


# ══════════════════════════ 室内家具 ══════════════════════════

## 两层各摆几件，别让 16 × 12 m 的空间空成仓库。
## 家具全部**贴墙或靠角**，中间留出从大门直通楼梯的走道。
func _build_interior() -> void:
	var wood: Material = _mat["floor"]
	# ── 一层：南墙一张长桌 + 两把条凳 ──
	_solid("TableTop", Vector3(2.20, 2.02, 4.30), Vector3(4.20, 0.12, 1.10), wood)
	for sx in [-1.0, 1.0]:
		_solid("TableLeg", Vector3(2.20 + sx * 1.85, 1.0, 4.30),
			Vector3(0.14, 2.0, 0.90), wood)
	for dz in [-1.0, 1.0]:
		_solid("Bench", Vector3(2.20, 0.44, 4.30 + dz * 1.15),
			Vector3(3.40, 0.12, 0.42), wood)
		_solid("BenchLeg", Vector3(2.20, 0.22, 4.30 + dz * 1.15),
			Vector3(0.12, 0.44, 0.36), wood)

	# ── 一层：南墙上挂一幅「画」（框 + 白底 + 三色块）──
	# 这是整栋楼的点题之处：屋里也挂一张蒙德里安。
	var art_z := HALF_D - WALL_T - 0.06
	_deco("ArtFrame", Vector3(-2.60, 2.90, art_z), Vector3(4.40, 2.90, 0.10), _mat["black"])
	_deco("ArtCanvas", Vector3(-2.60, 2.90, art_z - 0.06), Vector3(4.16, 2.66, 0.06),
		_mat["white"])
	_deco("ArtRed", Vector3(-3.60, 3.60, art_z - 0.10), Vector3(1.30, 1.10, 0.04),
		_mat["red"])
	_deco("ArtBlue", Vector3(-1.45, 2.20, art_z - 0.10), Vector3(1.70, 0.90, 0.04),
		_mat["blue"])
	_deco("ArtYellow", Vector3(-3.75, 1.90, art_z - 0.10), Vector3(1.00, 0.70, 0.04),
		_mat["yellow"])

	# ── 二层：东墙一组矮柜 + 中央一张长桌 ──
	var y2 := FLOOR_H
	_solid("Cabinet", Vector3(HALF_W - WALL_T - 0.30, y2 + 0.45, 1.20),
		Vector3(0.55, 0.90, 3.20), _mat["yellow"])
	_solid("DeskTop", Vector3(-1.20, y2 + 0.76, 0.60), Vector3(3.60, 0.10, 1.30), wood)
	for sx in [-1.0, 1.0]:
		_solid("DeskLeg", Vector3(-1.20 + sx * 1.55, y2 + 0.38, 0.60),
			Vector3(0.12, 0.76, 1.10), wood)

	# ── 二层：楼梯井四周的栏杆（东沿，从北墙一直拦到楼梯上口）──
	# 只拦到 z = −0.10：再往南就是楼梯的出入口，拦上人就上不来二层了。
	_solid("RailE", Vector3(-(HALF_W - WALL_T) + STAIR_W - 0.05,
		FLOOR_H + 0.475, (-(HALF_D - WALL_T) - 0.10) * 0.5),
		Vector3(0.10, 0.95, (HALF_D - WALL_T) - 0.10), _mat["black"])


# ══════════════════════════ 灯 ══════════════════════════

## 两层各两盏（关阴影：本项目对功耗敏感，shop.gd 里也是这么做的）。
## 没有实体灯管的话，8 m 高的室内白天也是一片灰，看不出红/蓝/黄。
##
## ⚠️ 关阴影有个副作用：**一层那两盏会穿过二层楼板照到二层**（见 `LIGHT_ENERGY` 那段）。
##    所以能量不能按"照亮一层"来给，得按"天花板离灯只有 0.11 m"来给。
##
## ⚠️⚠️ 2026-10-26 用户：「灯又没有挂到天花板上而是浮空了」——**又**踩了小屋吊灯那个坑。
##    灯管原来固定挂在 y = 3.40 / 7.20，而两层天花板的下表面分别是
##    **3.950**（二层楼板底）和 **8.000**（屋顶底）：
##
##      第一版  Tube1 顶面 3.540 → 离天花板 **0.410 m**（悬空）
##              Tube2 顶面 7.340 → 离天花板 **0.660 m**（悬空更明显）
##      商店的同类灯管顶面 4.950、天花板 4.950 → 0.000（贴着，这才是对的）
##
##    现在按**天花板下表面**算：灯管顶面比它**高 0.02**（埋进楼板/屋顶 2 cm，
##    和全楼 `SINK`/`TUCK` 的规矩一致，避免和天花板下表面共面）。
##    灯管厚 0.08，所以中心 = 天花板下表面 − 0.02；点光源再往下 0.13。
const TUBE_T := 0.08
const TUBE_EMBED := 0.02

## 单盏天花板灯的能量 / 照明半径。
##
## ⚠️⚠️ 调参记录（2026-11-11 用户：「为什么蒙德里安大楼这么亮堂，瞎死我了」+ 室内截图）──
##   旧值 **2.4 / 13.0** 实测：二层过曝像素（RGB 全 ≥245）**14.25%**、平均亮度 **222/255**，
##   而同一场景**室外**只有 169/255 —— 屋里比屋外还亮，所以"瞎"。
##
##   根因（不是"灯太多"，是**灯离天花板太近 + 没有阴影**）：
##     · 灯挂在天花板下 **0.11 m** → 距离衰减系数 (1 − 0.11/13) ≈ **0.99**，
##       两盏各给天花板 2.38，**合计 4.76**；
##     · 一层那两盏在二层楼板**下面**、`shadow_enabled = false` → 光**穿过楼板**
##       照到二层天花板（距 4.0 m，系数 (1−4/9) = 0.56，再补 0.85×0.56×2）。
##       实测（探针里的 `B2_2fonly`）：只把二层两盏降到 0.85、一层留旧值 2.4，
##       二层平均亮度**仍有 198.2/255**；四盏一起降才是 171.9 —— **差的 26 点
##       全部来自穿楼板的一层灯**。所以只降二层那两盏是没用的。
##     · 天花板一共拿到 **≈ 8 个光单位**，乘 0.945 的接近纯白反照率 → 必爆。
##     · 二层地面同样被正上方 3.69 m 的两盏打到 3.4 个单位 → 也爆。
##
##   现在 **0.85 / 9.0**：二层过曝降到 **1.50%**（剩下的基本就是窗外天空 + 灯管本身）、
##   平均亮度 **172/255**，和室外 169 齐平。
##   实测图 `_arisu_captures/_mondrian_light/{A_now,F_085}_2f.png`，
##   探针 `scripts/_probe_mondrian_bright.gd`（会同时打一二层 + 室外对照）。
##   想更暗 → 0.65 / 8.5（G）；想更亮 → 1.05 / 10（E）。两档都出过图。
const LIGHT_ENERGY := 0.85
const LIGHT_RANGE := 9.0
## 门口那盏：只在门口补一点，别把整个门厅一起照亮（原值 2.0）
const DOOR_ENERGY := 1.0
## 灯管自发光强度。原值 2.0，配 `glow_intensity = 0.25` 会在天花板上糊成一大团白。
## 1.3 之后灯管仍然明显是"发光体"，但不再糊成一坨。
const LAMP_EMISSION := 1.3

func _build_lights() -> void:
	# [天花板下表面 y, 标签]
	for row in [[FLOOR_H - SLAB_T, "1"], [TOP_H, "2"]]:
		var ceil_y: float = row[0]
		var tag: String = row[1]
		var tube_y := ceil_y + TUBE_EMBED - TUBE_T * 0.5
		for sx in [-1.0, 1.0]:
			var l := OmniLight3D.new()
			l.name = "Light%s%s" % [tag, "W" if sx < 0.0 else "E"]
			l.position = Vector3(sx * 3.20, tube_y - TUBE_T * 0.5 - 0.05, 0.40)
			l.light_color = Color(1.0, 0.94, 0.84)
			l.light_energy = LIGHT_ENERGY
			l.omni_range = LIGHT_RANGE
			l.shadow_enabled = false
			add_child(l)
			_deco("Tube%s%s" % [tag, "W" if sx < 0.0 else "E"],
				Vector3(sx * 3.20, tube_y, 0.40), Vector3(1.80, TUBE_T, 0.30), _mat["lamp"])

	# ── 门口灯：门头正上方一盏，晚上/背光时门口不至于是个黑洞 ──
	# ⚠️ 灯体原来挂在 z = −HALF_D − 0.22（墙面外 0.22 m），**悬在门前空中**；
	#    现在补一根 0.06 厚的支架把它和墙面接起来（用户 2026-10-26 的「浮空」）。
	var door_light := OmniLight3D.new()
	door_light.name = "DoorLight"
	door_light.position = Vector3(0.0, DOOR_H + 0.55, -HALF_D - 0.90)
	door_light.light_color = Color(1.0, 0.95, 0.86)
	door_light.light_energy = DOOR_ENERGY
	door_light.omni_range = 7.5
	door_light.shadow_enabled = false
	add_child(door_light)
	_deco("DoorLampArm", Vector3(0.0, DOOR_H + 0.55, -HALF_D - 0.11),
		Vector3(0.10, 0.06, 0.24), _mat["black"])
	_deco("DoorLampBody", Vector3(0.0, DOOR_H + 0.55, -HALF_D - 0.26),
		Vector3(0.60, 0.10, 0.26), _mat["lamp"])

	# ── 门头上**没有招牌字** ──
	#
	# 2026-10-26 用户：「蒙德里安是风格，不要明写出来」。
	# 第一版这里挂了一块黑底白字的牌子写「蒙德里安」—— 那是**风格名**，不是楼名
	# （等于给一栋楼写「巴洛克式」）。整块牌子连同 `Label3D` 一起撤掉，只留
	# `_build_facade_north()` 里那条本来就有的黑门头 `DoorHead`：
	# 白格子黑线 + 红黄蓝三色，风格自己就说得清。
	#
	# 想给楼起名时照这个模板加回来（`summon_pad.gd` 那套经验）：
	#   · `font_size × pixel_size` 才是字高（米），96 × 0.0032 ≈ 0.31 m；
	#   · `outline_size` 必须够大，深色底板上的浅字没描边会糊进去；
	#   · `no_depth_test = true`，否则字的后半截被自己的底板吃掉；
	#   · 字面朝 −Z（朝走道/朝商店）要 `rotation.y = PI`。


# ══════════════════════════ 自检输出 ══════════════════════════

func _report() -> void:
	var p := global_position
	print("[Mondrian] 两层大房子：占地 %.2f × %.2f m、墙高 %.2f（一层 %.2f + 二层 %.2f）、墙厚 %.2f"
		% [HALF_W * 2.0, HALF_D * 2.0, TOP_H, FLOOR_H, TOP_H - FLOOR_H, WALL_T])
	print("[Mondrian] 世界位置 (%.2f, %.2f, %.2f)：x %.2f ~ %.2f、z %.2f ~ %.2f"
		% [p.x, p.y, p.z, p.x - HALF_W, p.x + HALF_W, p.z - HALF_D, p.z + HALF_D])
	print("[Mondrian] 门洞：宽 %.2f × 高 %.2f，开在北墙 z = %.2f（朝商店）"
		% [DOOR_HALF * 2.0, DOOR_H, p.z - HALF_D])
	print("[Mondrian] 招牌：**无字**，只留黑门头（用户 2026-10-26：「蒙德里安是风格，不要明写出来」）")
	print("[Mondrian] 楼梯：一整块斜坡（31° 附近，水平 %.2f m、爬升 %.2f m），楔块 + 旋转盒碰撞"
		% [STAIR_RUN, STAIR_RISE])
	print("[Mondrian] 碰撞盒 %d 个、装饰 %d 个" % [solid_count, decor_count])


# ══════════════════════ BGM 触发区 ══════════════════════
#
# 用户要求第一场景蒙德里安小楼改用 P10「Shooting Stars（剧情）」；
# 第二场景门厅继续使用 `mondrian` 的 Midsummer Cat。
# 曲目表见 `scripts/music.gd`（逻辑名 `mondrian_house`）。
#
# ── 为什么放在 `mondrian_house.gd` 而不是另开脚本 ──
# 烘焙版 `mondrian_house_baked.tscn` 的根节点本来就挂着本脚本
# （`auto_build = false`，不会重建房子），一个节点只能挂一个脚本，
# 所以音乐区直接写在这里，和商店／部室／电竞房／小屋一个套路。
#
# ── 尺寸怎么来的 ──
# 按本脚本自己的常量算，不写死数字：外墙 x ±`HALF_W`、z ±`HALF_D`，
# 内壁再各收一个墙厚 `WALL_T`，最后再内缩 `MUSIC_INSET`。
# ⚠️ 用户 2026-11-12 在小屋那边要求过「要进门才行，别站边上就响」，
#    所以这里同样**往内缩**，不外扩。
# 高度覆盖两层（0 ~ `MUSIC_TOP`），楼梯上楼、二楼照样有音乐。
const MUSIC_TRACK := "mondrian_house"
## 触发区比内壁再内缩多少米（每边）。0 = 贴到内壁，墙角也有音乐；
## 内壁以内才算室内，站墙外不会触发，所以不需要内缩。
const MUSIC_INSET := 0.0
## 触发区顶面高度（米）。房子总高 8.00（一层 4.20 + 二层 3.80），
## 取 7.60 留 0.40 余量 —— 二楼地板在 4.20，站二楼当然在区内。
const MUSIC_TOP := 7.60
## 触发区节点名（自检按名字找）
const MUSIC_ZONE := "MusicZone"

var _music_zone: Area3D
var _music_inside := 0


## 建 BGM 触发区。**幂等**：已经有了就不再建。
func _build_music_zone() -> void:
	if get_node_or_null(MUSIC_ZONE) != null:
		return
	# 内壁尺寸：外框减两侧墙厚，再减两侧内缩
	var half_x := HALF_W - WALL_T - MUSIC_INSET
	var half_z := HALF_D - WALL_T - MUSIC_INSET
	if half_x <= 0.5 or half_z <= 0.5:
		push_warning("[Mondrian] 内壁算出来太小（%.2f × %.2f），BGM 触发区不建" % [half_x, half_z])
		return
	var area := Area3D.new()
	area.name = MUSIC_ZONE
	area.collision_layer = 0          # 自己不被撞
	area.collision_mask = 1           # 只感应世界层（玩家在第 1 层）
	area.monitoring = true
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(half_x * 2.0, MUSIC_TOP, half_z * 2.0)
	cs.shape = box
	cs.position = Vector3(0.0, MUSIC_TOP * 0.5, 0.0)   # 本节点空间，房子中心在原点
	area.add_child(cs)
	add_child(area)
	# ⚠️ 用「计数」而不是布尔：玩家被瞬移时可能先 entered B 再 exited A，
	#    布尔量会在同一帧里被后到的 exited 抹掉（理由详见 `shop.gd`）。
	area.body_entered.connect(_on_music_body.bind(1))
	area.body_exited.connect(_on_music_body.bind(-1))
	_music_zone = area
	print("[Mondrian] BGM 触发区：%.2f × %.2f × %.2f m（内壁 %.2f × %.2f，每边内缩 %.1f）曲目 `%s`"
		% [box.size.x, box.size.y, box.size.z,
			(HALF_W - WALL_T) * 2.0, (HALF_D - WALL_T) * 2.0, MUSIC_INSET, MUSIC_TRACK])


func _on_music_body(body: Node3D, delta: int) -> void:
	if not body.is_in_group("player"):
		return
	_music_inside = maxi(_music_inside + delta, 0)
	if _music_inside > 0:
		Music.play(MUSIC_TRACK)
	elif Music.current() == MUSIC_TRACK:
		# 只在「放的正好是自己这首」时才停 —— 免得别的房间共用同一台播放器时
		# 走到门口把人家的 BGM 掐掉
		Music.stop()


## 房子被释放 / 换场景时别把 BGM 留在空气里飘。
func _exit_tree() -> void:
	if _music_inside > 0 and Music.current() == MUSIC_TRACK:
		Music.stop()

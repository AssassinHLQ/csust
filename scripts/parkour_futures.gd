class_name ParkourFutures
extends Node3D

const BankCard := preload("res://scripts/bank_card.gd")
## 第 3 段「同花顺期货通」的运行期总控。**场景里只有一个空节点**
## （`scenes/parkour.tscn` 的 `Futures`），会动的方块 / 蓝块强平 / 薛定谔坍缩 / 负债 HUD
## 全部在 `_build()` 里按**路线上的落脚板**算出来 —— 几何的唯一真相仍然是那 13 块板。
##
## 用户原话：「三阶段同花顺其实是：同花顺期货通，出现究极蓝色方块，地形更加复杂，
## 不是一直往前，而是四面八方的红绿块，突然出现的蓝块则是强制平仓，不仅本金全部
## 打水漂，还会背上巨额债务。方块会上下移动，有的甚至会左右移动，还有布朗运动，
## 同时还会出现薛定谔的方块，在你踩上去之前，不知道是什么颜色。」
##
## ── 四个机制 ──
## 1. **升降台 / 平移台 / 布朗块**（`parkour_drift.gd`）：两块板之间那条「直跳过不去」的
##    裂缝里放一块会动的板（缺口 6.0 / 6.2 m > 射程，绕不过去）。
## 2. **究极蓝块 = 强制平仓**：每 `blue_period` 秒一轮，先 `blue_warn` 秒半透明预警、
##    再 `blue_live` 秒实体。碰到就**爆仓**：本金归零、负债累加、屏幕白闪、送回检查点。
## 3. **薛定谔块**：踩上去之前是灰紫色（场景里带 `metadata/schrodinger` 的那三块），
##    第一次踩到时才坍缩成红（阳线）/ 绿（阴线），涨跌幅牌子也是那时才写。
## 4. **负债 HUD**：右上角一路累加，强平横幅闪一下就走。
##
## 5. **第 4 段「比特币三线」**（2026-10-18）：分叉台 `J0` 之后三条平行道
##    （现货 `SP1..3` / 永续 `PP1..3` / 币圈 `BC1..3`），各 3 块 + 1 个渡船，
##    最后并到结算台 `M0`。三道的**牌价规则不一样**（固定 / 两档交替 / 四档轮转），
##    所以「踩哪一块、什么时候踩」是决策而不是运气；保证金够 11 万就在 `M0`
##    解锁「对冲」，之后强平块只扣 35% 不爆仓。
##
## 6. **第 1 段「稳定基金」/ 第 2 段「体育彩票」**（2026-10-19）：这两段的每一块
##    落脚板都是一次结算 —— 基金固定 **+0.10%**（复利），彩票 **78% 没中
##    （−0.4~−1.6%）、22% 中个小奖（+0.2~+0.8%）**。没有牌子，规则写死在
##    `FUND_PCT` / `lottery_pct()` 里；见 `_collect_plates()` 的 `kind` 字段。
##
## ⚠️ 判「踩到蓝块」用的是**盒子重叠**，不是 `Area3D.body_entered`：
##    蓝块是「凭空出现」的，人可能**已经站在里面**才轮到它变实体，`body_entered`
##    那一刻根本不会发。

signal liquidated(debt_total: int, loss: int)
signal collapsed(plate: String, up: bool, pct: float)

const BLUE := Color(0.16, 0.55, 1.0)
const SCH_UP := Color(0.82, 0.13, 0.17)
const SCH_DN := Color(0.09, 0.55, 0.29)
const SCH_UNKNOWN := Color(0.34, 0.30, 0.46)

## 一轮蓝块周期 / 预警时长 / 实体时长（秒）
@export var blue_period := 9.0
@export var blue_warn := 2.0
@export var blue_live := 3.0
## 强平一次欠多少（万）
@export var debt_min := 2
@export var debt_max := 9
## 强平后的冷却（秒）：别让同一次碰撞连扣八次
@export var cooldown := 1.2
## 初始保证金（万）—— 用户 2026-10-18：「修改保证金初始是 10w」
@export var start_margin := 10.0
## 在结算台 M0 上，保证金 ≥ 这个数就解锁「对冲」
@export var hedge_target := 11.0
## 对冲之后，强平块只扣当前保证金的这个比例（不再爆仓）
@export var hedge_cut := 0.35

## ── 第 0 段「起点」/ 第 1 段「稳定基金」/ 第 2 段「体育彩票」──
##
## 用户 2026-10-19 原话：「跑酷第一段是稳定基金，每次加百分之 0.1，第二段是体育彩票
## 大部分输钱小部分赚小钱」。
##
## ⚠️ 2026-11-11 用户：「起点不要牌子,也不要加钱0.5」——
##    所以**第 0 段（起点平台那一段）现在什么都不算**：不结算、不出规则牌。
##    收益从第 1 段才开始。判据见 `_collect_plates()` 里的 `seg == 0` 直接跳过。
##    （以前 `seg <= 1` 把第 0 段也当 `fund`，于是玩家还没起跑就先白拿 +0.50%，
##      起跑点还飘着一块「稳定基金 每踩一块 +0.10%」的牌子 —— 用户觉得出戏。）
##
## 剩下两段的规则（仍生效）：
##   · 稳定基金（第 1 段）：每踩一块 **+0.50%**（按当前保证金复利）；
##   · 体育彩票（第 2 段）：**22% 中奖（+0.20% ~ +0.80%）、78% 没中（−0.40% ~ −1.60%）**。
##     「小部分赚小钱」是字面意思：赢的上限只有输的下限的两倍，期望约 −0.67%/注。
##
## ⚠️ 这两段**没有牌子**（`Pct` Label3D），涨跌幅是这里算出来的，不是读牌子 ——
##    所以 `_settle()` 里按 `pl["kind"]` 分流，别再去找 `Pct`。
const FUND_PCT := 0.50
const LOT_WIN_P := 0.22
const LOT_WIN_LO := 0.20
const LOT_WIN_HI := 0.80
const LOT_LOSE_LO := 0.40
const LOT_LOSE_HI := 1.60
## 盈利倍率：**1.0 = 不放大**（2026-11 用户：「钱突然变那么多会带坏别人」，
## 把之前调到 3.0 的暴富倍率关掉了；留着这个常量方便以后微调）。
## 原来一局最多把 10 万滚到十几万，够不到商店那 67 万的坎（2026-11 门槛从 50 万提到 67 万）。
const PROFIT_MULT := 1.0

## ── HUD 显隐（用户 2026-11-11）──
##
## 用户原话：「保证金这一块HUD不要常态显示,只要开始跑酷后显示,到平台就渐渐隐藏,
## 到了平台只要留银行卡的余额就行了」。
##
## 所以拆成两行，各管各的：
##   · `_debt_label`（保证金/负债/资产/强平）—— **只在跑酷中显示**；
##   · `_bank_label`（只有银行卡余额）        —— **独立一行常驻**（跑酷中也亮着）。
##
## ⚠️ 用户 2026-11-11 第二次修正原话：「跑酷中全显示,不要淡出bank」。
##    本喵第一版写成了「两行互斥」—— 跑酷中把 `Bank` 藏起来，那是错的。
##    正确规则见 `_tick_hud_visibility()`：跑酷中两行都亮，到平台才让 `Debt` 淡出。
##
## 判据用 `_pk.timer_running`（起跑=真、停表=假），而不是距离：
##   「开始跑酷」这件事在 `parkour.gd` 里就是 `_start_timer()`，
##   「到平台」就是 `_disarm()` / `_stop_timer()` —— 别另造一套判据。
## 淡入淡出用时（秒）。用户要的是「渐渐隐藏」，不是啪一下没。
const HUD_FADE := 0.45
## 当前这一行该不该亮（补间在跑时不要每帧重设，否则会一直重启补间）
var _hud_showing := -1
var _hud_tw: Tween = null
var _bank_label: Label

## ── 账户（单位：万）──
## `margin` = 保证金（真实结算：每块 K 线第一次踩上去，就按它牌子上那个涨跌幅结算一次）
## `debt`   = 负债（强平累加）/ `liquidations` 强平次数 / `collapses` 薛定谔坍缩次数
var margin := 10.0
var debt := 0
var liquidations := 0
var collapses := 0
## ── 资产（实物，2026-10-20）──
##
## 用户原话：「除了保证金、负债，还要新增资产，内存条那边……捡到的内存条换算成为资产」。
## 所以第三本账是**元**（内存条几百到一万多，用「万」看太糊）：
##   `assets_yuan` 累计金额 / `ram_count` 根数 / `ram_inventory` 每种规格各几根。
##
## ⚠️ 强平（爆仓）**只归零保证金**：内存条是你兜里的货，爆仓不清算、不抵债、也不
##    会被「重新开仓」那 0.9 s 的补钱覆盖。三本账各管各的。
var assets_yuan := 0
var ram_count := 0
var ram_inventory := {}
## 非内存条的实物件数（屋顶那四张 RTX 5090）
var gpu_count := 0
## 银行卡（元）：结算区把「资产 + 保证金」转进来，负债也从这里扣。
var bank_yuan := 0

## 交互提示（「按 F …」）：同一时刻只允许一个 owner，免得两个可交互物抢提示。
var _prompt_owner: Object = null
var _prompt_label: Label
## Boss 出场台词（大号居中，4 s 淡出）
var _line_label: Label
## 结算过几次 / 最近一次结算的文案
var settlements := 0
var _last_settle := ""
## 已经结算过的板（一块只结算一次，免得来回走刷钱）
var settled := {}
## 每块板第一次结算时的涨跌幅（回到旧格子时用来说「这格已经算过了」）
var _settled_pct := {}
## 当前脚下踩着的板名（空 = 不在任何板上）：跨帧比较，判断「刚跳上新的一格」
var _on_plate := ""
## 13 块 K 线的包围盒 + 台面 + 牌子（结算要用）
var plates: Array[Dictionary] = []
## 第 4 段：会跳价的牌子（现货 / 永续 / 币圈）—— 每帧按 `pct_period` 换档
var quotes: Array[Dictionary] = []
## 在 M0 上解锁的「对冲」：之后强平块只扣钱、不爆仓
var hedged := false
var _hedge_checked := false
## 期权那一段的「到期」总开关：第一次踩到 opt 系的板时记时，行权超时 → 0%
var _opt_t0 := -1.0

var drifts: Array[ParkourDrift] = []
var hazards: Array[Node3D] = []
var schro: Array[Node3D] = []

var _pk: Parkour
var _player: Player
var _rng := RandomNumberGenerator.new()
## 体育彩票专用随机流：**独立种子**，这样加不加彩票都不影响薛定谔块的坍缩序列
## （那三块的涨跌幅是 `_rng` 抽的，自检里有一节按它核对区间）。
var _lot_rng := RandomNumberGenerator.new()
var _t := 0.0
var _cool := 0.0
var _hud_layer: CanvasLayer
var _debt_label: Label
var _result_label: Label
var _banner: Label
## 大字横幅的淡出 tween：新的一条要先把旧的掐掉，不然透明度会被旧 tween 抢着改
var _banner_tw: Tween
var _flash: ColorRect


func _ready() -> void:
	add_to_group("futures")
	# 银行卡是全项目共用的一份（商店也读它），进场时从存档同步过来
	bank_yuan = BankCard.balance()
	_rng.seed = 2067
	_lot_rng.seed = 2068          # 独立流，见 `_lot_rng` 的注释
	margin = start_margin
	_build.call_deferred()


func _build() -> void:
	_pk = get_parent() as Parkour
	if _pk == null:
		push_warning("[Futures] 父节点不是 Parkour，期货通不工作")
		return
	# 用户 2026-11「移动块要移动快很多」：原来的 1.4~2.2 m/s 整体翻倍，
	# 端点停靠时间不动（上下船窗口要留着）。
	_make_drift("K5", "K6", ParkourDrift.Mode.LIFT, 2.4, 3.6)
	_make_drift("K7", "K8", ParkourDrift.Mode.SLIDE, 1.8, 4.4)
	_make_drift("K9", "K10", ParkourDrift.Mode.BROWNIAN, 1.8, 2.8)
	_make_hazard("K4", 0.0)
	_make_hazard("K9", blue_period / 3.0)
	_make_hazard("K12", blue_period * 2.0 / 3.0)
	_collect_schro()
	_collect_quotes()
	_collect_plates()
	_build_branch()
	_build_rule_signs()
	_build_hud()
	print("[Futures] 期货通就位：会动的块 %d、蓝块 %d、薛定谔块 %d、跳价牌 %d、结算板 %d（含彩票段 %d 块；起点段已停用）"
		% [drifts.size(), hazards.size(), schro.size(), quotes.size(), plates.size(),
			plates.filter(func(p): return String(p["kind"]) != "").size()])


## 第 4 段：三条道各一个渡船 + 蓝块 + 结算台。
## 三道在 z 上拉开 9 m（跨道缺口 6 m > 平地直跳 5.09 m，跳不过去）。
func _build_branch() -> void:
	# 三台渡船同样翻倍（用户 2026-11「移动块要移动快很多」），快慢次序保持：
	# 现货最稳 < 永续 < 币圈快船（到岸只停 1 s）。
	_make_ferry_x("SP2", "SP3", 3.0, 3.2, 1.5)
	_make_ferry_x("PP2", "PP3", 2.6, 2.8, 1.5)
	_make_ferry_x("BC2", "BC3", 2.6, 4.4, 1.0)
	# 蓝块：币圈道两个（落偏就爆），结算台之后两个（对冲有没有解锁，从这里开始不一样）
	_make_hazard("BC1", 0.0)
	_make_hazard("BC3", blue_period * 0.5)
	_make_hazard("M0", blue_period * 0.25, 5.5)
	_make_hazard("M0", blue_period * 0.75, -5.5)
	print("[Futures] 第 4 段三线：现货 %s / 永续 %s / 币圈 %s；结算门槛 %.0f 万"
		% [_quote_summary("A"), _quote_summary("B"), _quote_summary("C"), hedge_target])


func _quote_summary(lane: String) -> String:
	var n := 0
	var lo := 999.0
	var hi := -999.0
	for q in quotes:
		if String((q["node"] as Node3D).get_meta("lane", "")) != lane:
			continue
		n += 1
		for v in (q["seq"] as Array):
			lo = minf(lo, float(v))
			hi = maxf(hi, float(v))
	if n == 0:
		return "（没有跳价牌）"
	return "%d 块 %+.1f%% ~ %+.1f%%" % [n, lo, hi]


# --- 造东西 ---------------------------------------------------------------------

func _index_of(label: String) -> int:
	for i in _pk.node_count():
		if _pk.label_at(i) == label:
			return i
	return -1


func _box_named(label: String) -> AABB:
	var i := _index_of(label)
	if i >= 0:
		return _pk.box_at(i)
	# 第 4 段的永续道 / 币圈道**不在 `route` 里**（走它们不算检查点），
	# 所以不能只查 route —— 直接按节点名去 `Route` 底下捞。
	var n := _pk.get_node_or_null("Route/" + label) as Node3D
	return _aabb_of(n) if n != null else AABB()


func _top_named(label: String) -> float:
	var i := _index_of(label)
	if i >= 0:
		return _pk.top_at(i)
	var b := _box_named(label)
	return b.position.y + b.size.y


## 一个站的包围盒：优先用 `Col`（碰撞就是真值），没有就退回 Mesh 的 AABB。
func _aabb_of(n: Node3D) -> AABB:
	if n == null:
		return AABB()
	var col := n.get_node_or_null("Col") as CollisionShape3D
	if col != null and col.shape is BoxShape3D:
		var s: Vector3 = (col.shape as BoxShape3D).size
		return col.global_transform * AABB(-s * 0.5, s)
	var mi := n.get_node_or_null("Mesh") as MeshInstance3D
	if mi != null and mi.mesh != null:
		return mi.global_transform * mi.get_aabb()
	return AABB()


## 两块板之间放一块会动的板。
##
## 位置是**算出来的**：x 取两块板之间那条缺口的中点；y 取「低的那块板面」
## （登船平、到岸也平）；平移台的 z 两端各压住岸边 0.30 m。
func _make_drift(a_name: String, b_name: String, mode: int, size_z: float,
		move_speed: float) -> void:
	var a := _box_named(a_name)
	var b := _box_named(b_name)
	if a.size.x <= 0.0 or b.size.x <= 0.0:
		push_warning("[Futures] 找不到 %s / %s" % [a_name, b_name])
		return
	var ac := a.position + a.size * 0.5
	var bc := b.position + b.size * 0.5
	var top_a := a.position.y + a.size.y
	var top_b := b.position.y + b.size.y
	var low := minf(top_a, top_b)
	var size := Vector3(2.4, 0.4, size_z)
	var d := ParkourDrift.new()
	d.name = "Drift_%s" % a_name
	d.mode = mode
	d.speed = move_speed
	var x := (ac.x + bc.x) * 0.5
	if mode == ParkourDrift.Mode.LIFT:
		d.point_a = Vector3(x, low - size.y * 0.5, (ac.z + bc.z) * 0.5)
		d.point_b = Vector3(x, maxf(top_a, top_b) - size.y * 0.5, (ac.z + bc.z) * 0.5)
	elif mode == ParkourDrift.Mode.SLIDE:
		d.point_a = Vector3(x, low - size.y * 0.5,
			ac.z - a.size.z * 0.5 - size_z * 0.5 + 0.30)
		d.point_b = Vector3(x, low - size.y * 0.5,
			bc.z + b.size.z * 0.5 + size_z * 0.5 - 0.30)
	else:
		size = Vector3(1.8, 0.4, 1.8)
		d.roam = 2.2
		# ⚠️ 不能浮在跳跃弧线正上方：K9→K10 的跳跃顶点 6.66 m，它原来吊在 6.6 m，
		#    真输入回放一跳就撞到它底面掉下去。现在**和板面齐平、往南让开 3.2 m**。
		d.position = Vector3(x, minf(top_a, top_b) - size.y * 0.5,
			(ac.z + bc.z) * 0.5 - 3.2)
	add_child(d)
	d.add_child(_block_mesh(size, Color(0.95, 0.72, 0.18)
		if mode != ParkourDrift.Mode.BROWNIAN else Color(0.85, 0.42, 0.75)))
	d.add_child(_block_col(size))
	drifts.append(d)


## **沿 x 走的渡船**（第 4 段三道用）。
##
## ⚠️ 不能直接复用 `_make_drift()` 的 LIFT / SLIDE：那两台的端点是「一上一下」和
##    「z 方向左右」，而三道是**一条直线往西**、缺口在 x 上 —— 照抄 SLIDE 会让船
##    飘到隔壁道去（第一版就这么翻车的：人站上去被带走，然后掉进真空）。
##    这里显式给两个端点，y 跟着两岸的台面走（B 道、C 道都是爬上坡）。
## 停船位置离岸边 **0.7 m**：胶囊半径 0.3，缝再小就「腿够长」直接跨过去了。
func _make_ferry_x(a_name: String, b_name: String, size_z: float, move_speed: float,
		hold: float) -> void:
	var a := _box_named(a_name)
	var b := _box_named(b_name)
	if a.size.x <= 0.0 or b.size.x <= 0.0:
		push_warning("[Futures] 找不到 %s / %s" % [a_name, b_name])
		return
	var top_a := a.position.y + a.size.y
	var top_b := b.position.y + b.size.y
	var size := Vector3(2.4, 0.4, size_z)
	var z := (a.position.z + a.size.z * 0.5 + b.position.z + b.size.z * 0.5) * 0.5
	var d := ParkourDrift.new()
	d.name = "Ferry_%s" % a_name
	d.mode = ParkourDrift.Mode.LIFT      # 端点自己给，mode 只是个标签
	d.speed = move_speed
	d.wait_time = hold
	d.point_a = Vector3(a.position.x - 1.9, top_a - size.y * 0.5, z)
	d.point_b = Vector3(b.position.x + b.size.x + 1.9, top_b - size.y * 0.5, z)
	d.position = d.point_a
	add_child(d)
	d.add_child(_block_mesh(size, Color(0.95, 0.72, 0.18)))
	d.add_child(_block_col(size))
	drifts.append(d)


## 究极蓝块：预警（半透明）→ 实体 → 消失，循环。「突然出现」= 从无到有、还带自发光。
## `dz`：沿 z 挪多远（结算台 22 m 宽，两个蓝块得分开摆，不然叠成一坨）。
func _make_hazard(near: String, phase_offset: float, dz := 2.2) -> void:
	var b := _box_named(near)
	if b.size.x <= 0.0:
		return
	var c := b.position + b.size * 0.5
	var n := Node3D.new()
	n.name = "MarginCall_%s_%+.1f" % [near, dz]
	# ⚠️ 不能吊在板心正上方：那样「站着不动」每 9 秒必死一次，跑酷就变成等红灯了。
	#    挪到板沿外 1.9 m：站中心安全，但**落偏到板边**就会被逮到 —— 这才是「强平」该有的味道。
	n.position = Vector3(c.x, b.position.y + b.size.y + 1.2, c.z + dz)
	n.set_meta("offset", phase_offset)
	var mi := MeshInstance3D.new()
	mi.name = "Mesh"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.9, 1.6, 1.9)
	mi.mesh = mesh
	mi.material_override = _mat(BLUE, 0.9, 0.32)
	n.add_child(mi)
	n.set_meta("mesh", mi)
	n.visible = false
	add_child(n)
	hazards.append(n)


## 把 13 块 K 线（站名 `K1`…`K13`）连包围盒一起收进来 —— 结算要看「踩在哪块上」。
func _collect_plates() -> void:
	for i in _pk.node_count():
		var nm := _pk.label_at(i)
		var seg := _pk.segment_of(i)
		# ⚠️ 2026-11-11 用户：「起点不要牌子,也不要加钱0.5」——
		#    第 0 段（起跑「起跳・极限跳」，站 0-8）**什么都不结算**。
		#    以前是 `seg <= 1` 把 seg=0 也当 `fund`，玩家还没起跑就先白拿 +0.50%，
		#    起跑点上方还飘着「稳定基金」的牌子。
		# ⚠️ 段号是 `_probe_segments.gd` **实测**出来的，别拿 `seg_names` 猜：
		#      seg=0 站 0-8  = 原稳定基金段（现已停用）
		#      seg=1 站 9-19 = 体育彩票段（站名 `T1` 起）
		#      seg=2 起      = K 线 / 跳价牌，走下面的 `Pct` 分支
		if seg == 0:
			continue
		if seg == 1:
			_add_plate(nm, _pk.get_node_or_null(NodePath(String(_pk.route[i]))),
				_pk.box_at(i), _pk.top_at(i), "lottery")
			continue
		var is_k_line := nm.begins_with("K") and nm.substr(1).is_valid_int()
		var is_market := seg == 9 and nm.begins_with("W")
		if not is_k_line and not is_market:
			continue
		_add_plate(nm, _pk.get_node_or_null(NodePath(String(_pk.route[i]))), _pk.box_at(i),
			_pk.top_at(i))
	# 第 4 段三道：牌子会跳，但结算规则一样 —— **踩上去那一刻的牌价就是结算价**
	for q in quotes:
		var n := q["node"] as Node3D
		var b := _aabb_of(n)
		_add_plate(String(n.name), n, b, b.position.y + b.size.y)


## `kind` 空 = 读牌子上的 `Pct`（K 线/三道/期权）；`fund`/`lottery` = 按规则算。
func _add_plate(nm: String, node: Node, b: AABB, top: float, kind := "") -> void:
	if node == null or b.size.x <= 0.0:
		return
	plates.append({"name": nm, "node": node, "kind": kind,
		"x0": b.position.x, "x1": b.position.x + b.size.x,
		"z0": b.position.z, "z1": b.position.z + b.size.z, "top": top})


## 第 4 段的跳价牌，靠 `metadata/pct_kind` 认：
##   `spot` 现货 —— `pct_seq` 只有一档，永不跳（稳）
##   `swap` 永续 —— 两档交替，`period` 秒一轮（看时机）
##   `btc`  币圈 —— 四档轮转，波动最大（赌）
## 第 1 段「体育彩票」的规则牌 —— 运行时挂一个 Label3D。
##
## ⚠️ 2026-11-11 用户：「起点不要牌子,也不要加钱0.5」——
##    原来这里还有一块 seg=0 的「稳定基金 每踩一块 +0.10%」（挂在起跑段
##    第一块板上方 3.2 m，玩家刚站上开始平台就看见它飘在眼前，很出戏），已删。
##    seg=0 现在**既不结算也不挂牌**，见 `_collect_plates()` 的 `seg == 0`。
##
## ⚠️ 段号对照（`_probe_segments.gd` 实测，别靠 `seg_names` 猜）：
##    seg=0「起跳・极限跳」站 0-8    ← 原来是稳定基金段，现已停用
##    seg=1「独木桥・绕角・台阶链」站 9-19   ← 体育彩票在这段（站名 `T1` 起）
##    seg=2「同花顺期货通」站 20-32         ← 这里是 K 线 / 跳价牌，不是彩票
##    以前这块牌子写的 `seg: 1` 是对的，别被段名「独木桥」骗了。
##
## 为什么不写进 `scenes/parkour.tscn`：那段的几何是**另一个生成器**（早期版本）
## 摆的，往里塞节点要动 `tools/make_flush_section.py`，而且 0.05 m 网格 / 静态体
## 那些自检都会跟着响。这个牌子纯装饰（`Label3D`，自检的网格检查本来就跳过它），
## 挂在 `Futures` 下最省事。
##
## 位置：本段第一块板的正中、台面往上 3.2 m、往 +Z 让开 2 m —— 避开跑道上已有的
## 「第 N 段 · 起点」信号桅杆。
func _build_rule_signs() -> void:
	var specs := [
		{"seg": 1, "text": "体育彩票\n78% 没中（−0.4~−1.6%）\n22% 中奖（+0.2~+0.8%）"},
	]
	for spec in specs:
		var i := _pk.segment_start(int(spec["seg"]))
		var b := _pk.box_at(i)
		if b.size.x <= 0.0:
			continue
		var lab := Label3D.new()
		lab.name = "RuleSign_S%d" % int(spec["seg"])
		lab.text = String(spec["text"])
		lab.font_size = 40
		lab.outline_size = 12
		lab.pixel_size = 0.010
		lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		# ⚠️ 原来是 `true` —— 那等于**强制画在所有东西前面**，隔着泼溅墙也能看见，
		#    整张地图飘着「第 N 段」大字。用户 2026-11-06：「把这些穿墙大字去掉，
		#    只有站在最附近才可以显示」。改成正常深度测试 + 近距离门控
		#    （数值与 `parkour.gd` 的 LABEL_NEAR_END / LABEL_NEAR_MARGIN 保持一致）。
		lab.no_depth_test = false
		lab.visibility_range_end = 6.0
		lab.visibility_range_end_margin = 2.0
		lab.modulate = Color(1.0, 0.92, 0.55)
		lab.position = Vector3(b.position.x + b.size.x * 0.5,
			_pk.top_at(i) + 3.2, b.position.z + b.size.z * 0.5 + 2.0)
		add_child(lab)


func _collect_quotes() -> void:
	var route := _pk.get_node_or_null("Route")
	if route == null:
		return
	for child in route.get_children():
		var n := child as Node3D
		if n == null or not n.has_meta("pct_kind"):
			continue
		var lab := n.get_node_or_null("Pct") as Label3D
		if lab == null:
			continue
		var seq: Array[float] = []
		for v in String(n.get_meta("pct_seq")).split(","):
			seq.append(float(v))
		if seq.is_empty():
			continue
		quotes.append({
			"node": n, "label": lab, "kind": String(n.get_meta("pct_kind")),
			"seq": seq, "period": float(n.get_meta("pct_period", 0.0)),
			"phase": float(n.get_meta("pct_phase", 0.0)), "last": "", "deadline": 0.0,
		})
		quotes[-1]["deadline"] = float(n.get_meta("deadline", 0.0))


## 每帧刷新跳价牌 —— 只有数字真变了才写 Label（一帧改 9 个 Label3D 会掉帧）
func _tick_quotes() -> void:
	for q in quotes:
		var seq: Array = q["seq"]
		var pct := float(seq[0])
		var period := float(q["period"])
		if period > 0.01 and seq.size() > 1:
			var step := period / float(seq.size())
			var t := fmod(_t + float(q["phase"]), period)
			pct = float(seq[mini(int(t / step), seq.size() - 1)])
		var txt := "%+.2f%%" % pct
		# 期权：牌子上带倒计时（「12.0s」→ 0 就作废），踩上去之前就能看见剩余时间
		var dl := float(q["deadline"])
		if dl > 0.0 and _opt_t0 >= 0.0:
			txt += "  %.1fs" % maxf(0.0, dl - (_t - _opt_t0))
		if txt == String(q["last"]):
			continue
		q["last"] = txt
		var lab := q["label"] as Label3D
		if lab == null:
			continue
		lab.text = txt
		lab.modulate = Color(1.0, 0.35, 0.35) if pct >= 0.0 else Color(0.35, 1.0, 0.55)


func _collect_schro() -> void:
	var route := _pk.get_node_or_null("Route")
	if route == null:
		return
	for child in route.get_children():
		if child is Node3D and (child as Node3D).has_meta("schrodinger"):
			var st := child as Node3D
			var i := _index_of(String(st.name))
			st.set_meta("top", _pk.top_at(i))
			var b := _pk.box_at(i)
			st.set_meta("x0", b.position.x)
			st.set_meta("x1", b.position.x + b.size.x)
			st.set_meta("z0", b.position.z)
			st.set_meta("z1", b.position.z + b.size.z)
			schro.append(st)


func _block_mesh(size: Vector3, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = _mat(col, 0.35, 1.0)
	return mi


func _block_col(size: Vector3) -> CollisionShape3D:
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = size
	cs.shape = bx
	return cs


func _mat(col: Color, emission: float, alpha: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	m.metallic = 0.15
	m.roughness = 0.5
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = emission
	return m


# --- HUD ---------------------------------------------------------------------

func _build_hud() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.name = "FuturesHUD"
	_hud_layer.layer = 2
	add_child(_hud_layer)

	_debt_label = Label.new()
	_debt_label.name = "Debt"
	_debt_label.anchor_left = 1.0
	_debt_label.anchor_right = 1.0
	_debt_label.offset_left = -960.0
	_debt_label.offset_right = -28.0
	_debt_label.offset_top = 100.0
	_debt_label.offset_bottom = 136.0
	_debt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_debt_label.add_theme_font_size_override("font_size", 22)
	_debt_label.add_theme_color_override("font_color", Color(1.0, 0.62, 0.62, 1))
	_debt_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_debt_label.add_theme_constant_override("outline_size", 6)
	# 常态**不显示**（用户 2026-11-11）—— 起跑后才淡入，见 `_tick_hud_visibility()`。
	_debt_label.modulate.a = 0.0
	_hud_layer.add_child(_debt_label)

	# 常驻那一行：**只有银行卡余额**（用户：「到了平台只要留银行卡的余额就行了」）。
	# 单独放在 Debt 下方，避免两个 Label 在跑酷中同时显示时互相覆盖。
	_bank_label = Label.new()
	_bank_label.name = "Bank"
	_bank_label.anchor_left = 1.0
	_bank_label.anchor_right = 1.0
	_bank_label.offset_left = -960.0
	_bank_label.offset_right = -28.0
	_bank_label.offset_top = 138.0
	_bank_label.offset_bottom = 174.0
	_bank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_bank_label.add_theme_font_size_override("font_size", 22)
	_bank_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.55, 1))
	_bank_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_bank_label.add_theme_constant_override("outline_size", 6)
	_hud_layer.add_child(_bank_label)

	# 第二行：最近一次结算（踩板时 +2.31% / −3.87% 就写在这儿，钱也跟着变）
	_result_label = Label.new()
	_result_label.name = "Result"
	_result_label.anchor_left = 1.0
	_result_label.anchor_right = 1.0
	_result_label.offset_left = -620.0
	_result_label.offset_right = -28.0
	_result_label.offset_top = 176.0
	_result_label.offset_bottom = 208.0
	_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_result_label.add_theme_font_size_override("font_size", 19)
	_result_label.add_theme_color_override("font_color", Color(0.8, 0.85, 0.95, 1))
	_result_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_result_label.add_theme_constant_override("outline_size", 5)
	# ⚠️ 初始**留空**，不要写「最近结算：—」：
	#    用户 2026-11-13 截图问「为什么常态不显示银行卡余额而显示这个」——
	#    一行永远填不上的「—」占着位置，反而把真正的信息（银行卡）挤掉了。
	#    现在这行只在**真的结算过一次**（`_last_settle`）之后才出现，
	#    `_result_label.text` 由结算 / 捡钱 / 重新开仓那几处赋值。
	_result_label.text = ""
	_hud_layer.add_child(_result_label)

	_banner = Label.new()
	_banner.name = "Banner"
	_banner.anchor_left = 0.5
	_banner.anchor_right = 0.5
	_banner.offset_left = -520.0
	_banner.offset_right = 520.0
	_banner.offset_top = 150.0
	_banner.offset_bottom = 230.0
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.add_theme_font_size_override("font_size", 46)
	_banner.add_theme_color_override("font_color", BLUE)
	_banner.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	_banner.add_theme_constant_override("outline_size", 10)
	_banner.text = ""
	_banner.modulate.a = 0.0
	_hud_layer.add_child(_banner)

	# 交互提示（「按 F 拾取…」）：屏幕下方居中，常驻直到 clear_prompt()
	_prompt_label = Label.new()
	_prompt_label.name = "Prompt"
	_prompt_label.anchor_left = 0.5
	_prompt_label.anchor_right = 0.5
	_prompt_label.anchor_top = 1.0
	_prompt_label.anchor_bottom = 1.0
	_prompt_label.offset_left = -420.0
	_prompt_label.offset_right = 420.0
	_prompt_label.offset_top = -150.0
	_prompt_label.offset_bottom = -104.0
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_font_size_override("font_size", 24)
	_prompt_label.add_theme_color_override("font_color", Color(1.0, 0.90, 0.55, 1))
	_prompt_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	_prompt_label.add_theme_constant_override("outline_size", 8)
	_prompt_label.modulate.a = 0.0
	_prompt_label.text = ""
	_hud_layer.add_child(_prompt_label)

	# Boss 台词（两行：「敢动我 5090?！」/「爱丽丝还我十万美刀！！！」）：大字、居中、淡出
	_line_label = Label.new()
	_line_label.name = "BossLine"
	_line_label.anchor_left = 0.5
	_line_label.anchor_right = 0.5
	_line_label.offset_left = -560.0
	_line_label.offset_right = 560.0
	# 台词框：用户 2026-10-21 把登场词改成**两行**（先「敢动我 5090?!」再讨债），
	# 所以框高从 100 放到 160、竖直居中 —— 一行 / 两行都在这块区域里居中，
	# 不会出现「两行往下坠、压到血条」。（autowrap 保持关：换行只认台词里的 \n）
	_line_label.offset_top = 280.0
	_line_label.offset_bottom = 440.0
	_line_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_line_label.add_theme_font_size_override("font_size", 54)
	_line_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.35, 1))
	_line_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	_line_label.add_theme_constant_override("outline_size", 12)
	_line_label.modulate.a = 0.0
	_line_label.text = ""
	_hud_layer.add_child(_line_label)

	_flash = ColorRect.new()
	_flash.name = "Flash"
	_flash.color = Color(0.85, 0.93, 1.0, 0.0)
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_layer.add_child(_flash)

	# ⚠️ **必须在所有 HUD 标签都建好之后再刷一次文本**。
	#    这里原来在「建完 `_debt_label`、还没建 `_bank_label`」的时候就调了一次
	#    `_update_hud_text()`，而那个函数里 `_bank_label` 还是 null 被直接跳过
	#    ⇒ **银行卡那行永远是空字符串**，常态只看得到「最近结算：—」
	#    （用户 2026-11-13 截图问的正是这个）。后面只有结算/捡钱/买卖才会再刷，
	#    所以「啥也没干」的时候余额栏一直是空的。
	_update_hud_text()


# --- 每帧 ---------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if _pk == null:
		return
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Player
	_t += delta
	_cool = maxf(0.0, _cool - delta)
	_tick_quotes()
	_tick_hazards()
	_tick_schro()
	_tick_plates()
	_tick_hud_visibility(delta)


func _tick_hazards() -> void:
	var live_from := blue_period - blue_live
	var warn_from := live_from - blue_warn
	for h in hazards:
		var phase := fmod(_t + float(h.get_meta("offset")), blue_period)
		var live := phase >= live_from
		var warn := phase >= warn_from and not live
		h.visible = live or warn
		var mi := h.get_meta("mesh") as MeshInstance3D
		if mi != null and mi.material_override is StandardMaterial3D:
			var m := mi.material_override as StandardMaterial3D
			# 预警半透明，实体不透明；「实体」那一瞬间有一下提亮
			m.albedo_color.a = 1.0 if live else 0.32
			m.emission_energy_multiplier = 2.2 if live else 0.9
		if live and _player != null and _cool <= 0.0 and _inside(h.global_position,
				_player.global_position + Vector3(0, 0.9, 0)):
			liquidate()


func _inside(center: Vector3, p: Vector3) -> bool:
	return absf(p.x - center.x) < 1.10 and absf(p.z - center.z) < 1.10 \
		and absf(p.y - center.y) < 1.30


func _tick_schro() -> void:
	if _player == null:
		return
	for plate in schro:
		if plate.has_meta("resolved"):
			continue
		var top := float(plate.get_meta("top"))
		var p := _player.global_position
		if absf(p.y - top) > 0.45:
			continue
		if p.x < float(plate.get_meta("x0")) - 0.25 or p.x > float(plate.get_meta("x1")) + 0.25:
			continue
		if p.z < float(plate.get_meta("z0")) - 0.25 or p.z > float(plate.get_meta("z1")) + 0.25:
			continue
		_resolve(plate, top)


## 脚下踩着的那块结算板（不在任何板上 → 空字典）
func _plate_at(p: Vector3) -> Dictionary:
	for pl in plates:
		if absf(p.y - float(pl["top"])) > 0.45:
			continue
		if p.x < float(pl["x0"]) - 0.25 or p.x > float(pl["x1"]) + 0.25:
			continue
		if p.z < float(pl["z0"]) - 0.25 or p.z > float(pl["z1"]) + 0.25:
			continue
		return pl
	return {}


## 结算：**每块 K 线第一次踩上去**，按它牌子上那个涨跌幅结算一次保证金。
##
## ⚠️ 牌子上写的就是真数：`+2.31%` 就是保证金 ×1.0231，`−3.87%` 就是 ×0.9613。
##    薛定谔块先坍缩（`_tick_schro` 在上一行跑）再结算，所以「踩上去才知道」这件事
##    真的会体现在钱上 —— 这是用户问「踩了 −3.87% 为什么保证金不掉」之后补的。
func _tick_plates() -> void:
	if _player == null:
		return
	var p := _player.global_position
	var pl := _plate_at(p)
	var here := String(pl.get("name", ""))
	if here.is_empty():
		_on_plate = ""
	else:
		# 只在**刚跳上这一格**时给反馈：站在同一块板上不动不刷屏。
		# 用户 2026-11：「跳一个格子就弹出一次」——第一遍每格都要结算大字；
		# 回到结算过的格子也给一句，免得让人以为漏结算了。
		if here != _on_plate:
			if settled.has(here):
				_on_plate = here
				_announce_settled(here)
			else:
				_settle(pl)
				# 薛定谔块牌子还是「?」时 `_settle` 会提前返回 —— 这时先别记「已经在板上」，
				# 下一帧坍缩完还要再结一次。
				if settled.has(here):
					_on_plate = here
	# 结算台 M0：保证金够门槛就解锁「对冲」（一次判定，站在上面就触发）
	if _hedge_checked:
		return
	var mb := _box_named("M0")
	if mb.size.x <= 0.0:
		return
	var mt := mb.position.y + mb.size.y
	if absf(p.y - mt) > 0.45:
		return
	if p.x < mb.position.x - 0.25 or p.x > mb.position.x + mb.size.x + 0.25:
		return
	if p.z < mb.position.z - 0.25 or p.z > mb.position.z + mb.size.z + 0.25:
		return
	_hedge_checked = true
	_try_hedge()


## 结算台结算：够 11 万 → 本段剩下的强平块只扣钱；不够 → 照旧爆仓（这就是「决策」的代价）
func _try_hedge() -> void:
	if margin >= hedge_target:
		hedged = true
		_banner_text("保证金 %.2f 万 → 解锁「对冲」：强平只扣 %.0f%%"
			% [margin, hedge_cut * 100.0], Color(0.45, 1.0, 0.55))
		Sfx.play("ui_toggle", 2.0)
	else:
		_banner_text("保证金 %.2f 万 < %.0f 万：未解锁对冲"
			% [margin, hedge_target], Color(1.0, 0.72, 0.35))
	_update_merge_sign()


func _update_merge_sign() -> void:
	var sign_node := _pk.get_node_or_null("Route/M0/Sign_M0") as Label3D
	if sign_node == null:
		return
	var gain := margin / maxf(start_margin, 0.001) - 1.0
	sign_node.text = "结算台\n本段 %.2f 万（%+.1f%%）\n对冲：%s" % [
		margin, gain * 100.0, "已解锁" if hedged else "未解锁"]


func _settle(pl: Dictionary) -> void:
	var node := pl["node"] as Node3D
	if node == null:
		return
	var kind := String(pl.get("kind", ""))
	var pct := 0.0
	var what := String(pl["name"])
	if kind == "fund":
		# 第 1 段「稳定基金」：每踩一块 +0.10%，没有别的花样
		pct = FUND_PCT
		what = "稳定基金"
	elif kind == "lottery":
		# 第 2 段「体育彩票」：大部分没中、小部分中个小奖
		pct = lottery_pct(_lot_rng.randf())
		what = "体育彩票·中奖" if pct > 0.0 else "体育彩票·未中"
	else:
		var lab := node.get_node_or_null("Pct") as Label3D
		if lab == null:
			return
		pct = _parse_pct(lab.text)
		if is_nan(pct):
			return                       # 薛定谔还没坍缩（牌子还是「?」）→ 下一帧再说
		# 期权：第一次踩到 opt 系的板就开始计时；超时的「行权」按 0% 结算（买方作废）
		var qkind := String(node.get_meta("pct_kind", ""))
		var dl := float(node.get_meta("deadline", 0.0))
		if qkind.begins_with("opt") and _opt_t0 < 0.0:
			_opt_t0 = _t
		if dl > 0.0 and _opt_t0 >= 0.0 and _t - _opt_t0 > dl:
			pct = 0.0
			_banner_text("期权到期：行权作废（0%）", Color(1.0, 0.72, 0.35))
	settled[pl["name"]] = true
	# 正收益 ×PROFIT_MULT（亏损不加成），见常量注释
	if pct > 0.0:
		pct *= PROFIT_MULT
	var before := margin
	margin = maxf(0.0, margin * (1.0 + pct / 100.0))
	_settled_pct[pl["name"]] = pct
	settlements += 1
	var tail := "%s %+.2f%%　%+.2f 万" % [what, pct, margin - before]
	_last_settle = "最近结算：" + tail
	if _result_label != null:
		_result_label.text = _last_settle
		_result_label.add_theme_color_override("font_color",
			Color(1.0, 0.55, 0.55, 1) if pct < 0.0 else Color(0.55, 1.0, 0.65, 1))
	# 每一格都弹大字：钱变了就得让人看见。
	# 用户 2026-11：「跳一个格子就弹出一次，现在只弹几个特定的格子」——
	# 以前只有彩票段弹，K 线 / 跳价牌 / 稳定基金都只写小字行，走过路过感觉不到钱在动。
	_banner_text(tail, Color(0.55, 1.0, 0.65) if pct > 0.0 else Color(1.0, 0.55, 0.55))
	_update_hud_text()
	Sfx.play("ui_slider", 0.0)
	if margin <= 0.0:
		liquidate("保证金耗尽")


## 回到已经结算过的格子（摔落 / 回头重跳）：也给一次大字，
## 说明这格的钱已经算过了，别让人误以为漏结算。
func _announce_settled(nm: String) -> void:
	var pct := float(_settled_pct.get(nm, 0.0))
	_banner_text("本格已结算 %s %+.2f%%　保证金 ¥%.2f 万" % [nm, pct, margin],
		Color(0.72, 0.84, 1.0))


## 体育彩票一注的结果（**纯函数**，自检直接调它核对规则）：
## `r ∈ [0, 1)` 前 22% 中奖（+0.20% ~ +0.80%），后 78% 没中（−0.40% ~ −1.60%）。
##
## ⚠️ 两个区间**故意不对称**：赢的上限（+0.80）只有输的下限（−0.40）的两倍，
##    而输的概率是中奖的 3.5 倍 —— 期望 ≈ 0.22×0.50 − 0.78×1.00 = −0.67%/注。
##    这就是用户说的「大部分输钱、小部分赚小钱」。
func lottery_pct(r: float) -> float:
	var x := clampf(r, 0.0, 0.999999)
	if x < LOT_WIN_P:
		return lerpf(LOT_WIN_LO, LOT_WIN_HI, x / LOT_WIN_P)
	return -lerpf(LOT_LOSE_LO, LOT_LOSE_HI, (x - LOT_WIN_P) / (1.0 - LOT_WIN_P))


## 从牌子文字里取百分比：「+2.31%」→ 2.31；「?」/空 → NAN
func _parse_pct(t: String) -> float:
	# 牌子上可能带倒计时（「+25.00%  8.4s」）—— 只取 `%` 之前那段
	var v := t.strip_edges()
	var k := v.find("%")
	if k >= 0:
		v = v.substr(0, k)
	v = v.replace("＋", "+").strip_edges()
	if v.is_empty() or not (v.is_valid_float() or (v.begins_with("+") and v.substr(1).is_valid_float())):
		return NAN
	return v.to_float()


## 薛定谔坍缩：红（阳线）/ 绿（阴线）各一半，涨跌幅随机 1.0 ~ 15.0%。
func _resolve(plate: Node3D, _top: float) -> void:
	plate.set_meta("resolved", true)
	var up := _rng.randf() < 0.5
	var pct := _rng.randf_range(1.0, 15.0)
	var mesh := plate.get_node_or_null("Mesh") as MeshInstance3D
	if mesh != null:
		mesh.material_override = _mat(SCH_UP if up else SCH_DN, 0.30, 1.0)
	var lab := plate.get_node_or_null("Pct") as Label3D
	if lab != null:
		lab.text = "%s%.2f%%" % ["+" if up else "-", pct]
		lab.modulate = Color(1, 0.35, 0.35) if up else Color(0.35, 1, 0.55)
	collapses += 1
	Sfx.play("ui_toggle", 2.0)
	collapsed.emit(String(plate.name), up, pct)


# --- 强制平仓 ----------------------------------------------------------------

func liquidate(reason := "强制平仓") -> void:
	if _cool > 0.0:
		return
	_cool = cooldown
	liquidations += 1
	# **对冲**：在结算台 M0 上保证金够 11 万就解锁了 —— 之后只是扣钱，不会爆仓送回。
	# 这是「第 4 段选哪条道」的直接后果：现货道（+9.27%）注定够不着门槛。
	if hedged:
		var cut := margin * hedge_cut
		margin = maxf(0.0, margin - cut)
		debt += int(round(cut))
		if margin <= 0.0:
			margin = start_margin
		_update_hud_text()
		_banner_text("对冲生效：%s 只扣 %.2f 万（剩 %.2f 万）"
			% [reason, cut, margin], Color(0.55, 0.9, 1.0))
		_flash_screen()
		Sfx.play("ui_toggle", 6.0)
		liquidated.emit(debt, int(round(cut)))
		return
	var loss := _rng.randi_range(debt_min, debt_max)
	debt += loss
	margin = 0.0
	_update_hud_text()
	_banner_text("%s！本金归零　负债 +%d 万" % [reason, loss], BLUE)
	_flash_screen()
	Sfx.play("ui_close", 8.0)
	if _player != null and _pk != null:
		_player.global_position = _pk.respawn_point(_pk.respawn_station())
		_player.velocity = Vector3.ZERO
	# 0.9 s 之后「重新开仓」：不这么做的话，一次爆仓之后整局就没钱可掉了
	# （负债留着、越滚越大，那才是这段的主题）
	#
	# ⚠️ 回调里**先确认还是 0** 再补钱：这个 tween 是 0.9 s 后才跑的，期间可能有
	#    另一笔结算/测试把 `margin` 改过（自检 §5d 就会手动设 12 万去测对冲）——
	#    不判一下就补，会把别人刚设好的保证金直接盖成 `start_margin`。
	var tw := create_tween()
	tw.tween_interval(0.9)
	tw.tween_callback(func() -> void:
		if margin > 0.0:
			return
		margin = start_margin
		_update_hud_text()
		if _result_label != null:
			_result_label.text = "重新开仓：保证金 ¥%.2f 万（负债不清）" % start_margin)
	liquidated.emit(debt, loss)


## 捡到一根内存条 → 记进资产账。由 `RamMarket._pick()` 调（规格与价格都算好了）。
##
## 价格用 `RamSpec.price_yuan()`（2026-10 行情，见那个脚本顶部的注释）。
func add_ram(spec: Dictionary, price: int) -> void:
	var key := RamSpec.describe(spec, true)
	ram_inventory[key] = int(ram_inventory.get(key, 0)) + 1
	ram_count += 1
	_add_asset(RamSpec.describe(spec), price)


## 非内存条的资产（屋顶那四张 RTX 5090，¥59,999/张）——同一本账。
func add_asset(label: String, price: int) -> void:
	gpu_count += 1
	_add_asset(label, price)


## 直接进银行卡的钱（609 屋顶的 9950X3D 用）：同步更新 HUD 的「银行卡」列，
## 否则结算时 `BankCard.set_balance(bank_yuan)` 会把直接入账的钱盖掉。
func add_bank(yuan: int, label: String) -> void:
	var amount := maxi(yuan, 0)
	if amount <= 0:
		return
	bank_yuan += amount
	BankCard.add(amount)
	_update_hud_text()
	_banner_text("%s → 银行卡 +¥%s（余额 ¥%s）" % [
		label, _fmt_yuan(amount), _fmt_yuan(bank_yuan)], Color(1.0, 0.86, 0.42))


## 商店买整机用：从银行卡扣钱，同步 HUD 的「银行卡」列和结算用的 `bank_yuan`。
## 只调 `BankCard.spend()` 的话 HUD 不会动，而且下一次结算
## `BankCard.set_balance(bank_yuan)` 会把已经花掉的钱**写回去**。
func spend_bank(yuan: int, label: String) -> bool:
	var amount := maxi(yuan, 0)
	if amount <= 0:
		return true
	if not BankCard.spend(amount):
		return false
	bank_yuan = BankCard.balance()
	_update_hud_text()
	_banner_text("%s ← 银行卡 -¥%s（余额 ¥%s）" % [
		label, _fmt_yuan(amount), _fmt_yuan(bank_yuan)], Color(1.0, 0.7, 0.42))
	return true


## 打怪掉落的现金：**先记成本轮资产**，踩结算台时才转进银行卡。
## 用户 2026-11「为什么我还没有结算就 40w 了」——掉落直接进卡会让卡里凭空多钱；
## 资产栏里能看到，结算台照旧一次转卡，钱的来路才说得清。
func add_loot(yuan: int, label: String) -> void:
	var amount := maxi(yuan, 0)
	if amount <= 0:
		return
	_add_asset(label, amount)


func _add_asset(label: String, price: int) -> void:
	var yuan := maxi(price, 0)
	assets_yuan += yuan
	_update_hud_text()
	if _result_label != null:
		_result_label.text = "刚捡到：%s　+¥%s　（资产 ¥%s）" % [
			label, _fmt_yuan(yuan), _fmt_yuan(assets_yuan)]
		_result_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.55, 1))
	_banner_text("拾到 %s → 资产 +¥%s（合计 ¥%s）" % [
		label, _fmt_yuan(yuan), _fmt_yuan(assets_yuan)],
		Color(1.0, 0.86, 0.42))


## ── 结算区（2026-10-20）──
##
## 用户：「这个房子是结算区，可以将资产转银行卡……保证金可以退回银行卡了，转化完毕
## 后，负债可以用银行卡里面扣钱抵押」。所以一次结算 = 三件事，顺序固定：
##   ① 资产（内存条 + 5090）按面值全部卖进银行卡；
##   ② 保证金退回银行卡（结算完保证金归 0，要跑下一轮得重新开仓）；
##   ③ 用银行卡余额还负债（不够就还到 0 为止，剩下的债继续挂着）。
## 返回一句人话总结，调用方（结算台）拿去弹横幅。
func settle_all() -> String:
	if assets_yuan <= 0 and margin <= 0.0 and bank_yuan <= 0 and debt <= 0:
		return "没有可结算的东西"
	var sold := assets_yuan
	var ram_n := ram_count
	var gpu_n := gpu_count
	var refund := int(round(margin * 10000.0))
	bank_yuan += sold + refund
	assets_yuan = 0
	ram_count = 0
	gpu_count = 0
	ram_inventory.clear()
	margin = 0.0
	var paid := mini(bank_yuan, debt * 10000)
	bank_yuan -= paid
	debt -= int(round(float(paid) / 10000.0))
	_update_hud_text()
	BankCard.set_balance(bank_yuan)   # 落盘：商店那边读的是同一张卡
	var msg := "结算：资产 ¥%s（RAM %d 根 + 5090 ×%d）+ 保证金 ¥%s → 银行卡 ¥%s；还债 ¥%s（剩 %d 万）" % [
		_fmt_yuan(sold), ram_n, gpu_n, _fmt_yuan(refund), _fmt_yuan(bank_yuan),
		_fmt_yuan(paid), debt]
	_banner_text(msg, Color(0.55, 1.0, 0.7))
	Sfx.play("ui_slider", 2.0)
	print("[Futures] " + msg)
	return msg


## ── 交互提示 / Boss 台词 ──
##
## `owner` 是发起提示的节点：同一时刻只有一个，别的可交互物调 `ask_prompt` 会被拒绝，
## 免得「按 F 拾取」和「按 F 结算」两句话叠在一起。
func ask_prompt(owner: Object, text: String) -> void:
	if _prompt_label == null:
		return
	if _prompt_owner != null and _prompt_owner != owner:
		return
	_prompt_owner = owner
	_prompt_label.text = text
	_prompt_label.modulate.a = 1.0


func clear_prompt(owner: Object) -> void:
	if _prompt_label == null or _prompt_owner != owner:
		return
	_prompt_owner = null
	_prompt_label.text = ""
	_prompt_label.modulate.a = 0.0


func prompt_owner() -> Object:
	return _prompt_owner


## Boss 出场台词：大字居中，4 秒后淡出。
## 文本里的 `\n` 就是换行（`Label.autowrap` 关着，别指望它自己折行）。
func boss_line(text: String) -> void:
	if _line_label == null:
		return
	_line_label.text = text
	_line_label.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(2.8)
	tw.tween_property(_line_label, "modulate:a", 0.0, 1.2)


## 三本账合起来：保证金（万→元）+ 实物资产 − 负债
func net_worth_yuan() -> int:
	return int(round(margin * 10000.0)) + assets_yuan - debt * 10000


## "12650" → "12,650"（HUD 上的钱要能一眼数清位数）
static func _fmt_yuan(v: int) -> String:
	var s := str(v)
	var out := ""
	var n := s.length()
	for i in n:
		if i > 0 and (n - i) % 3 == 0:
			out += ","
		out += s[i]
	return out


func _update_hud_text() -> void:
	if _debt_label == null:
		return
	var extra := "" if gpu_count <= 0 else " + %d 件" % gpu_count
	_debt_label.text = "保证金 ¥%.2f 万　负债 ¥%d 万　资产 ¥%s 元（%d 根%s）　强平 %d 次%s" % [
		margin, debt, _fmt_yuan(assets_yuan), ram_count, extra,
		liquidations,
		"　对冲✓" if hedged else ""]
	# 常驻那行只写余额（见 `HUD_FADE` 那段）
	if _bank_label != null:
		_bank_label.text = "银行卡 ¥%s 元" % _fmt_yuan(bank_yuan)


## 每帧决定两行 HUD 谁亮（用户 2026-11-11）。
##
## 规则（用户第二次修正：「跑酷中全显示,不要淡出bank」）：
##   · **跑酷中**（`timer_running`）→ 两行**都显示**：`Debt` 写完整账目，
##     `Bank` 写「银行卡余额」单独一行，谁也不淡出；
##   · **到平台**（停表）       → `Debt` 淡出，只留 `Bank` 那行余额。
##
## ⚠️ 判据是**跑酷计时器**，不是距离：`timer_running` 为真的那一段就是「正在跑酷」，
##    停表（`_disarm()` / `_stop_timer()`）就是「到平台了」。
##    自己另算一套「离平台多远」会在骑火箭、坠落、传送时判错 —— 那些时刻计时器都没在跑。
##
## ⚠️ 补间只起一次：`_hud_showing` 记住「上一次的目标值」，每帧重设会让补间永远重启，
##    表现就是「一直半透明、怎么说都不亮」。
func _tick_hud_visibility(_delta: float) -> void:
	if _debt_label == null or _bank_label == null:
		return
	var running := _pk != null and bool(_pk.get("timer_running"))
	var want := 1 if running else 0
	if want == _hud_showing:
		return
	_hud_showing = want
	if _hud_tw != null and _hud_tw.is_valid():
		_hud_tw.kill()
	_hud_tw = create_tween()
	_hud_tw.set_parallel(true)
	# `Debt`：跑酷中亮、到平台淡出
	_hud_tw.tween_property(_debt_label, "modulate:a", float(want), HUD_FADE)
	# `Bank`：**永远亮着**（跑酷中也是，用户明确说不要淡出）。
	# ⚠️ 不要写成 `1 - want`：那会让跑酷中把余额那行藏起来 —— 用户专门纠正过一次。
	_hud_tw.tween_property(_bank_label, "modulate:a", 1.0, HUD_FADE)


func _banner_text(text: String, col: Color) -> void:
	if _banner == null:
		return
	_banner.text = text
	_banner.add_theme_color_override("font_color", col)
	_banner.modulate.a = 1.0
	if _banner_tw != null and _banner_tw.is_valid():
		_banner_tw.kill()
	_banner_tw = create_tween()
	_banner_tw.tween_interval(1.6)
	_banner_tw.tween_property(_banner, "modulate:a", 0.0, 0.9)


func _flash_screen() -> void:
	if _flash == null:
		return
	_flash.color.a = 0.75
	var tw := create_tween()
	tw.tween_property(_flash, "color:a", 0.0, 0.55)

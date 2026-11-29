# 爱丽丝梦游长理

## V1.0

- 开场 PV 后进入画室 609。第一关包括射击场、电脑城、游戏开发部、电竞房和跑酷路线。第二关从文艺复兴小镇进入长沙理工大学校园，迎战三只霸王龙优香和最终 Boss。
- 游戏内一天默认等于现实 **24 分钟**，仍可在设置中调整。同伴和 Boss 按各自的战斗逻辑攻击，设置面板已移除这两个开关。
- 新玩家及「恢复默认」使用以下画面设置。已有画面设置会随存档保留。

| 画面设置 | 默认值 |
|---|---|
| 3D 渲染缩放 | 1.00× |
| 帧率上限 | 120 fps |
| 垂直同步 | 开 |
| 抗锯齿 | 关 |
| 阴影质量 | 低 |
| SSAO、辉光、SSR、雾 | 关 |
| 渲染距离 | 100 m |
| LOD 切换阈值 | 8.0 px |

Windows x64 本地构建中，双击同目录的 `启动游戏.exe`，并保留 `arisu.exe` 和 `arisu.pck`。电竞房使用低模和硬件间。校园保留原始 6,155,054 个高斯点和 LOD，运行时在游戏目录生成缓存。GitHub 提供源码与版本记录，素材获取及许可见 [THIRD_PARTY.md](THIRD_PARTY.md)。

击破最终 Boss 后可观看片尾并返回校园。片尾配乐约 3 分 5 秒，署名滚动时按需加载当前与下一张图片。

> 工程与窗口标题：`爱丽丝梦游长理`（`project.godot` 的 `config/name`）。
> 历史名：`长沙理工：2067`（文档正文里仍会用「长沙理工」指代**地点**，那是游戏里的地名，不是工程名）。
> 下面是这个沙盒里做过的事。

> **A third-person shooter + parkour + trading sandbox in Godot 4.7** — over-the-shoulder
> camera, turn-to-aim firing gate, 60-round magazine, a hand-rolled animation driver,
> a 12-segment / 571 m parkour course over a **3D Gaussian Splatting campus**, bosses,
> companions, a two-level campaign, and a margin/debt/liquidation ledger.
> Code and docs are **MIT**; the character models and the splat data are *not* included.

一个用 Godot 4.7 手搓的**越肩射击 + 跑酷 + 期货交易沙盒**：一边在 12 段 / 571 m 的
悬浮跑酷路线上跳，一边在「保证金 / 负债 / 强平」的账本里赌命；路上有 7 名同伴、
6 位 Boss，还有一间能召唤同伴的小屋。

**第一关**是悬浮平台上的射击场和跑酷路线。**第二关**连接文艺复兴小镇和校园。

> 📌 **最新一轮改动（2026-11-07 → 11-09）见 §13** ——
> 坐火箭往返 / 泼溅显存与「整屏白」/ 机甲与巡航者 / **COST 费用系统 + BA 风格自绘费用条**，
> 以及 **三个「几何改了、约束没跟着验」的坑**（画室609 墙没了、电脑城地板没碰撞、终点红垫站不下人）。

## 现在能玩到什么（2026-11-03）

| 模块 | 内容 |
|---|---|
| **跑酷** | **12 段 / 99 站 / 84 跳 + 9 处机关，571 m**：极限跳 → 独木桥 → 同花顺期货通（红绿 K 线 / 会动的块 / 蓝块强平 / 薛定谔块）→ 比特币三线 → 期权 / A股 / 外汇 → 暗网黑市 → 内存条市场（天降内存条）→ 螺旋塔 → 机关区 → 螺旋下降 → 终点岛 |
| **经济** | 右上角一直在记账：**保证金 ¥10 万起 / 负债 / 强平次数 / 对冲**。第 1 段「稳定基金」每块 +0.10%（复利）；第 2 段「体育彩票」78% 没中（−0.4~−1.6%）、22% 中个小奖（+0.2~+0.8%）；第 3 段起按牌子上的真实涨跌幅结算，踩到蓝块直接爆仓 |
| **Boss** | 飞猪优香 + 备用 6 位（霸王龙 / 倭瓜 / 霍德 / 佩洛洛斯拉 / 比纳 / 哥利亚）。**第 8 段的霍德**进黑市才加载，**2200 血**，绕着爱丽丝飞 + 四个技能（弹幕 / 三连炮 / 震地波 / 触手砸击），打倒后躺 5 s 淡出消失 |
| **同伴** | 7 名同伴跟随（越肩站位不挡镜头）。跑酷准备区让她们**原地待命**；跑完回小屋踩金垫子**把她们召唤回来** |
| **场景** | 真人尺度画室 609（**277 万点**高斯泼溅）+ 40 × 40 m 悬浮记忆平台 + 手工小屋 + AllSky 全景天空盒 |
| **第二关** | `scenes/next_level.tscn`：文艺复兴小镇、长沙理工大学校园、三只霸王龙优香和终局战斗 |
| **商店** | 「**柴关电脑城**」：芹香站柜台，可买整机、看两张**可悬停的配置单**（1188 × 720，每行独立零件图），成交同步扣期货账户与 HUD |
| **房间** | 部室（27 个盒碰撞 + 哑光材质 + 像素字招牌）、开发部（凹面三角网格碰撞）、**电竞房**（4 主力位 + 凯伊 1 桌 + 8 卡 9995WX 开放架，世界坐标 `(52, 0.01, 13)`） |
| **COST（费用）** | 右下角那条 BA 风格的费用量：**上限 10 / 开局 0 / 每秒回 1**，攒够 **6** 点放爱丽丝的 EX（§13.11）。条是照官方 `Common_Bg_Raius5px` 的**比例自己画的**（白外底 / 深蓝内槽 / 青蓝填充、三层斜切、10 格刻度），**没有搬原作贴图** |
| **界面** | 全套 UI 是 **BA（蔚蓝档案）皮肤**（§13.12）：浅色圆角板 + 亮青斜切按钮 + 深藏蓝剧情框 + 装饰黄。**程序化皮肤、一张贴图都不用**，克隆下来就是这个样子 |
| **性能** | 局内按 **F3** 开性能浮层：FPS / p50·p99·max 帧间隔 / draw call / 图元 / 显存 / 物体数 / 物理耗时 / 玩家坐标，自身开销 −1.6%（§12.3） |

> 详细设计、实测数据、踩过的坑都在下面：先看 **§1.16 跑酷**、**§1.16.3 霍德**、
> **§1.16.4 内存条市场**、**§1.16.0a 小屋召唤台**、**§1.16.0b 稳定基金 / 体育彩票**，
> 以及 **第十二节**（2026-10-19 之后的变更记录）。

**许可：除模型与美术素材外，本仓库全部以 [MIT](LICENSE) 授权。** 详见
[THIRD_PARTY.md](THIRD_PARTY.md)。

> ⚠️ **模型与泼溅数据不在本仓库里**（`.gitignore` 已排除，克隆后需自行补齐，
> 见 `models/README.md` 与 `splatdata/README.md`）。
> `models/Arisu.glb` / `Arisu_ext.glb` 是从《碧蓝档案》(Blue Archive) 提取的模型，
> 角色形象、模型、贴图与动作版权归 **NEXON / Yostar** 所有，**没有任何可商用授权**；
> 校园泼溅扫描由使用者提供，权利状态未核实。两者都**不得再分发**。
> 本工程刻意独立于工作区里任何要发布的项目，**不要把这里的模型或贴图搬进发行版**。

日常编辑从 `scenes/` 找关卡、`scripts/` 找玩法脚本、`assets/` 和 `models/` 找素材，校园点云数据在 `splatdata/`。
测试日志放在 `_log/`，临时副本和测试工程放在 `_tools/_tmp/`。这两个目录通过 `.gdignore` 从主工程的 Godot FileSystem 面板和资源扫描中排除，测试子工程可以独立打开。

| 场景 | 用途 |
|---|---|
| `scenes/game.tscn` | **默认启动场景**（F5 直接玩：射击 + 跑酷 + 经济 + 商店 + 第二关入口） |
| `scenes/next_level.tscn` | **第二关**：文艺复兴小镇、校园泼溅与终局战斗 |
| `scenes/esports_room.tscn` | 电竞房（已实例化进 `game.tscn`，世界坐标 `(52, 0.01, 13)`） |
| `scenes/gamedev_room.tscn` | 开发部（凹面三角网格碰撞） |
| `scenes/main.tscn` | 动画查看器：24 条动作逐条播、切镜头 |

没有素材也能跑射击部分：

```powershell
& <godot> --path . -- --splat=off     # 跳过高斯泼溅（没有 .sogdata 时也建议加）
```

---

# 一、第三人称射击原型

## 1.1 操作

| 按键 | 动作 |
|---|---|
| `W A S D` / 方向键 | 相对相机移动（**四个方向都能跑**，见 §1.15） |
| `Shift` | 跑动（**6.8 m/s**，比走路快 2.8 倍） |
| `Ctrl` | 蹲行（1.3 m/s） |
| `空格` | 跳跃（峰值 **1.32 m**、滞空 0.70 s，见 §1.15） |
| 鼠标右键（按住） | **开镜**：相机拉近过肩、FOV 62→34、散布收窄、移速降到 1.9 m/s |
| **鼠标左键（按住）** | **开火**：约 13 发/秒，**60 发弹匣**。打空自动换弹，**换完不用再点一次，按住就继续射**。**背对准星时不会开枪，会先转身** |
| `R` | 手动换弹（1.05 s）。手动换弹同样不打断「按住」状态 |
| 鼠标移动 | 视角 |
| `Esc` | **打开 / 关闭设置界面**（打开时暂停游戏并释放鼠标，便于用鼠标拖滑块；再按一次回到游戏）。见 §1.12 |
| 滚轮 | 拉近拉远。**越近支点越低**：远景仍是 1.62 m 平视取景，滚到近处相机支点会平滑降到爱丽丝的身体中心（0.52 m）、肩偏移同时收到 0.30 m，所以 **1.1 m 就能把她整只框进画幅**（占画幅 83%），且准星落在她身侧的空白地面上、不压在她身上（横向偏 204 px / 1600 ≈ 13%；旧值 0.10 只偏 4.3%，准星正好压在她头发边缘）。最近距离仍由 `player.min_zoom_for_full_body()` 兜底 —— 判据改成「头顶（含光环）和脚底都要落在垂直 FOV 里」的对称算法，FOV 调小会自动变远，不会切脚。历史：先固定 1.8 m（只剩头发肩膀）、后按 `1.62/tan(fov/2)+0.30` 算成 3.0 m（看得见但只占下半截，用户 2026-11-09：「推进视角还不够近，而且推进方向还得偏一点」）。量法与图见 `_probe_body_extent.gd` / `_probe_zoom_fit.gd` |

HUD 右下角：弹药 / 当前状态（腰射 / 瞄准 / 跑动 / 蹲行 / 换弹中 / **转向中**）/ 实际速度 / 换弹进度条。
准星会随移动扩散、随瞄准收拢。左上角是**校园泼溅状态行**（解码进度 / 就绪信息）。

子弹是**可见弹丸**：从枪口沿弹道以 260 m/s 飞行，弹着火花等弹丸真的飞到才炸开。

**场地是「悬浮记忆平台」**：40 × 40 m 的竞技场悬在空中，**没有护栏**（走出去就会掉下去，
掉到 y < −60 由保险送回出生点）。平台上摆着一间真人尺度的画室609（有墙碰撞、朝场地
开了一个门洞），脚下的平台下方是下沉的校园泼溅。
下方 12 m 是一片 ×25 的**校园高斯泼溅**（211 × 160 m，6,150,154 点），
走到平台边缘低头就能看见。接法与取舍见**第六节**。

**平台表面铺的是程序生成的地砖**（2026-10-18）。原来那块 `Floor` 只有一个纯色
`albedo_color = (0.21,0.23,0.27)`、**一张贴图都没有**，站在上面就是一块光板。
现在 `game.gd::_dress_empty_lot()` 把材质换成 `assets/tex/lot_paver.png`
（512²、2×2 方砖、带灰缝和污渍）+ 同名法线图，UV 重复 16 次（一块砖 1.25 m）。
贴图由 `tools/make_lot_paver.py` 程序生成（完全可平铺，不用外网素材）。

> ⚠️ **只铺平台这一块，平台外一格都不铺。** 用户 2026-10-18：
> 「场地最外面不要填上，因为会有影响跑酷」——
> 跑酷的失败判定就是「掉下去」，外面补地面会让掉出平台的人踩住不掉。
> `_probe_lot.gd` 里钉了一条断言：「平台外不许出现本工程加的地面节点」，
> 并额外拍一张「从平台往外面看」的图（应当全是天空）。
> 换材质必须在 `_carve_fallback_floor()` **之前**做 —— 挖洞复制的是
> `mesh.get_active_material(0)`，晚一步洞就是没贴图的那块。
>
> **挖洞的尺寸只挖房间那一块**（10.40 × 20.34 m，= `Room609/RoomCollision`
> 的世界矩形各收 15 cm），**不是**泼溅的内容盒 —— 内容盒被 yaw 一旋是
> 22.34 × 16.50 m，里面还装着窗外校园和离群点，会把平台中间挖出一圈**没有
> 地板的真空**（用户：「地板中间没填满啊」）。详见 §6.9 坑三。

**开局是标准越肩视角**：镜头在角色**背后**（后脑勺对着你），
画面正前方就是靶区（`z = -3 … -16` 的 5 个靶子），一进场就能开打。
实现是 `player.gd` 的 `_ready()` 里 `_yaw = 0` + `_facing_yaw = _yaw + PI`。

⚠️ 这里曾经设成 `_yaw = PI`（想要「一进场看到正脸」），结果相机绕到了角色**正面**、
朝着空旷方向看，画面里一个靶子都没有。**「看到正脸」和「能看到靶场」在第三人称里
是互斥的**，需求确认后取后者。相机绕角与视线的换算见 §1.4。

## 1.2 代码结构

```
scenes/game.tscn          竞技场：地面 + 3 根石柱 + 5 个靶子 + 2 位 Boss + 3 名同伴 + 灯光 + HUD
scenes/player.tscn        Player(CharacterBody3D)
                          ├─ Collision   胶囊
                          ├─ Arisu       模型节点（绕 Y 转 180°，见 §1.4）
                          │  └─ Model    Arisu.glb 实例
                          │     └─ AnimDriver   动画驱动
                          ├─ Weapon      武器逻辑 + Muzzle 挂点
                          └─ CameraRig → SpringArm3D → Camera3D
scenes/companion.tscn     Companion(CharacterBody3D)：Collision + Rig（模型运行时装进 Rig）
scenes/mesh_hut.tscn      手工网格小屋：基元 + CSG（§1.13）
scenes/parkour.tscn       跑酷路线 v8：12 段 / 99 站 / 84 跳 + 9 处机关（§1.16，**世界坐标**写的；期货通负债 HUD）
scripts/player.gd         移动积分、相机、朝向、开火转身门控
scripts/companion.gd      同伴跟随：站位 / 走近跑近 / 朋友层（第八节）
scripts/parkour.gd        跑酷总控：路线顺序 + 摔落回检查点 + 回平台传送台（§1.16）
scripts/parkour_futures.gd 第 3 段「同花顺期货通」：蓝块强平 / 薛定谔坍缩 / 负债 HUD（§1.16）
scripts/parkour_drift.gd  会动的方块：升降台 / 平移台 / 布朗运动（§1.16）
scripts/anim_driver.gd    动画驱动（直接用 AnimationPlayer；开火 / 换弹分**静止 / 移动两层**叠加，§1.18 / §1.20）
scripts/weapon.gd         射线命中、弹药、换弹、弹丸、开火门控、特效
scripts/target.gd         可击毁靶子（掉血 → 闪白 → 塌下 → 4 秒重生）
scripts/boss.gd           Boss 基类（建模 / 碰撞 / 贴图 / 血量 / 受击闪白 / 倒地重生）
scripts/boss_attacker.gd  Boss 攻击机制：预警圈 = 伤害区、冷却、击退（§7.5）
scripts/trex_boss.gd      霸王龙优香（重击型）：参数 + 蓄力低头（§7.5）
scripts/pig_boss.gd       飞猪优香（骚扰型）：参数 + 蓄力上蹦（§7.5）
scripts/companion_gun.gd  同伴的枪：自己选目标开火，不误伤 / 不隔墙（§8.7）
scripts/hud.gd            准星、弹药、状态、速度、换弹条、Boss 血条组（§1.19：条两端的像素圆角）
scripts/game_settings.gd  全局设置：存值 / 落盘 / 广播（**静态类**，§1.12）
scripts/settings_menu.gd  Esc 设置界面：代码构建 UI + 暂停 + 像素皮肤（§1.12）
scripts/ui_skin.gd        界面皮肤（两套）+ 血条 / MC Boss 条样式（§1.19：九宫格固定帽宽）+ 中文字体（§9.5）
scripts/story_script.gd   剧情剧本解析 + 校验（**静态类**，第九节）
scripts/dialogue_box.gd   剧情对话框：打字机 / 翻页 / 播放时暂停世界（第九节）
scripts/game.gd           玩法总控（按类型收 Boss / 同伴；进关卡开播剧情）
scripts/main.gd           动画查看器主控
```

## 1.3 ⚠️ 输入为什么写在 `_input` 而不是 `_unhandled_input`

**实测：`_unhandled_input` 收不到鼠标事件。**

在 Godot 4.7.1 真窗口下（`Input.mouse_mode = 2` 已捕获、`window_is_focused() = true`）：

```
_unhandled_input 里注入鼠标移动 → yaw 完全不变，左键也收不到
_input 里注入同样事件         → yaw 正常转，左键正常开火
```

所以 `player.gd` 把视角、开镜、开火、换弹全放在 `_input`（它在 GUI 之前收到事件，
不会被 UI 消费）。左键的「按下 / 松开」用事件里的 `pressed` 判定，另外每帧用
`Input.is_mouse_button_pressed()` 兜底纠正一次，防止丢事件导致扳机卡住。

## 1.4 ⚠️ 角色朝向（踩过三轮坑，改动前务必看这段）

骨架局部坐标系的实测事实（模型局部坐标，单位 m）：

| 量 | 值 | 含义 |
|---|---|---|
| `L Foot` | z = -0.299 | 脚在骨盆 −Z 侧 |
| `L Toe0` | z = -0.344 | 脚趾更靠 −Z |
| `Move_Ing` 触地期脚 | z 从 -0.237 → -0.150 | 脚朝 **+Z** 迈 |

**铁证（把相机放到角色 +Z 侧渲图，看到的是正脸）**：

```
model_root.rotation.y = 0   →  脸朝世界 +Z      （相机在 +Z 侧拍到正脸）
model_root.rotation.y = PI  →  脸朝世界 -Z      （相机在 +Z 侧拍到后背）
```

所以「脸朝向」= `(sin(rotation.y), cos(rotation.y))`，
要让脸对着方向 `dir`，就是 **`rotation.y = atan2(dir.x, dir.z)`**。

> ⚠️ 骨架局部的「脚趾指向 -Z」和「脸朝 +Z」并存，说明这套骨骼的局部轴跟直观不一样。
> **别用 肩线叉乘 / 节点 basis 推脸的方向**，本喵在这上面错了三轮。
> 唯一可靠判据是**渲图看**；眼睛骨只能做定性核对（有约 46° 固有偏差，见 §1.11）。

### 1.4.1 ⚠️ 相机视线 = `-(sin(_yaw), cos(_yaw))`（差 180° 就会「转身转反」）

实测（`_probe_view.gd` 打印 + 四方位渲图）：

```
cam 在 rig 本地坐标 = (-0.42, 0.17, +4.2)    ← 挂在 rig 的 +Z 侧
相机看向 rig 的 -Z
→ 相机视线 camera_forward() = -(sin(_yaw), 0, cos(_yaw))
→ 角色脸朝向               =  (sin(_facing_yaw), 0, cos(_facing_yaw))
→ 「朝着准星、背对镜头」就是 _facing_yaw = _yaw + PI
```

**相机视线和角色脸朝向的正负号是反的**，代码里用常量 `CAMERA_FORWARD_OFFSET := PI` 表达。
写成 `_facing_yaw = _yaw` 正好差 180°，表现就是这两个 bug：

| 现象 | 原因 |
|---|---|
| 一进场看不见靶子（镜头朝空场地） | `_ready()` 里 `_yaw = PI` → 视线 = +Z，靶区在 -Z |
| 开火前强制转身却「转过去面对镜头」 | `_facing_yaw = _yaw` → 脸朝 `-(视线)` = 朝镜头 |
| 按 W 朝前跑时点左键，人整个翻过来 | 同上：移动朝向用的是 `atan2(vel.x, vel.z)`（= 视线方向），一开火被改成 `_yaw`（= 反方向） |

另一个坑：判定「转到位了没」必须**现算**，不能读上一物理帧缓存的 `_facing_yaw`。
甩镜头 + 点左键时，`_input` 先跑（`_fire_held` 立刻为 true），武器的 `_process`
可能排在角色 `_physics_process` 之前 —— 那一刻缓存的还是旧朝向，就会「朝旧方向漏出一发」。
所以 `player.gd` 有：

```gdscript
func aim_facing_yaw() -> float:
    if aiming or _fire_held:
        return _yaw + CAMERA_FORWARD_OFFSET   # 现算，不看缓存
    return _facing_yaw
```

`is_aim_aligned()` / `align_error_deg()` 都走这个函数。

当前朝向逻辑（`player.gd`）：

```gdscript
## 角色自己的朝向。必须独立于 _yaw ——
## 否则松开移动键后 horiz 归零，朝向会回落成相机朝向，角色自己转回去面对镜头。
var _facing_yaw := 0.0

# 出生：相机绕角 0 → 相机在背后、视线 -Z，靶区正好在正前方
func _ready() -> void:
    _yaw = 0.0
    _facing_yaw = _yaw + CAMERA_FORWARD_OFFSET   # = PI
    model_root.rotation.y = _facing_yaw
    rig.rotation.y = _yaw

# 每帧：开火/开镜时必对准准星；在移动就朝行进方向；都不满足则保持不动
var want_face_aim := aiming or _fire_held
if want_face_aim:
    _facing_yaw = _yaw + CAMERA_FORWARD_OFFSET
elif horiz.length_squared() > 0.25:
    _facing_yaw = atan2(horiz.x, horiz.z)
var turn_speed := TURN_SMOOTH_FIRE if want_face_aim else TURN_SMOOTH
model_root.rotation.y = _lerp_angle_smooth(model_root.rotation.y, _facing_yaw, turn_speed, delta)
```

注意 `atan2(horiz.x, horiz.z)` 这条**不需要**加偏移：移动方向 `horiz` 本身就是
「相机视线方向」（按 W 时 `dir = -rig.basis.z`），它和脸朝向用的是同一套 `(sin, cos)` 约定，
两者天然一致 —— 所以「朝前跑时开火不会突然转身」。

> ⚠️ 骨架局部的「脚趾指向 -Z」和「脸朝 +Z」并存，说明这套骨骼的局部轴跟直观不一样。
> **别用 肩线叉乘 / 节点 basis 推脸的方向**，本喵在这上面错了三轮。
> 可靠判据只有两个：**渲图看**，或者用**眼睛骨**做定性核对（有约 46° 固有偏差，见 §1.11）。

**「停止后不回退」就是靠「只在真的移动（或开火/开镜）时才更新 `_facing_yaw`」实现的**：
松开按键后两个分支都不进，朝向自然冻结。实测：

```
松开后 3 帧:  facing_yaw=1.5708  model.rot.y=-4.7124  相机_yaw=0.0000
再等 180 帧: facing_yaw=1.5708  model.rot.y=-4.7124  相机_yaw=0.0000
[PASS] facing_yaw 停止后不变（角色没有转回去）
[PASS] 转视角时角色朝向不动（相机转了 -158.8 度，角色只漂 1.8 度）
```

## 1.5 ⚠️ 开火前强制转身（不能背对靶子把子弹打出去）

`player.gd` 把「朝向目标」的条件从「开镜」扩到「开火或开镜」（代码见 §1.4），
`weapon.gd` 的 `shoot()` 里加一道闸门：

```gdscript
## 角色还没转向准星方向就先不开火。扳机保持按住，转到位后自然放行。
if _player and not _player.is_aim_aligned():
    _turning = true
    return false
_turning = false
```

转身速度用更快的 `TURN_SMOOTH_FIRE = 26`（平时 14），否则「点了没反应」的迟滞感明显。
真机 60fps 下 180° 转身约 0.15~0.2 秒。HUD 在卡住时显示「转向中」。

⚠️ **转身目标必须是准星方向 `_yaw + PI`，不是 `_yaw`** —— 写成 `_yaw` 就会「转过去面对镜头」，
见 §1.4.1。这一轮修的就是这个。

实测（`_verify_turnfire.gd`，模拟「背对准星时扣扳机」）：

```
相机视线 = (0.0, 0.0, -1.0)    目标朝向 = _yaw + PI = 3.142 rad
当前 model_root.rotation.y = 0.000 rad
[PASS] 起手确实是「背对准星」
扣扳机后 2 帧射出 0 发（应 0）
[PASS] 没转到位前不出子弹
[PASS] 没转到位前靶子不掉血
[PASS] 是「先转身、后开火」而不是同帧开火
开火时旋转误差在容差内（16.5 度）
[PASS] 对准后连发正常
[PASS] 子弹朝着准星飞（靶子掉血）      ← 这条同时证明转身目标没反
失败 0 项
```

另有一组「甩镜头 + 按住左键」的真实鼠标事件测试（`_verify_spawnview.gd`），
专门覆盖 `_input` 与 `_physics_process` 的时序：

```
甩镜头后 _yaw = -2.112 rad（-121 度）
此刻「准星方向」= _yaw+PI = 1.030 rad   角色朝向 = -3.142 rad   差 121.0 度
点后第 11 帧开出第一枪   曾出现「转向中」= true
★ 开火瞬间：align_error = 12.5 度（容差 22）   脸·准星方向 = +0.976
[PASS] 开火瞬间角色朝着准星方向（旧 bug 时是 -1）
[PASS] 转身目标是背对镜头
失败 0 项
```

## 1.6 ⚠️ 连发与自动换弹（踩过的坑）

需求：「按住左键打空 → 自动换弹 → 换完继续射，不用再点一次」。

```gdscript
## ❌ 错的：换弹时把「按住」状态清掉，换完必须重新点鼠标
func try_reload() -> void:
    _reloading = true
    _reload_timer = reload_time
    _trigger = false          # ← 就是这一行毁掉了连续射击
```

正解是**全程不动 `_trigger`**：

```gdscript
func try_reload() -> void:
    _reloading = true
    _reload_timer = reload_time
    # 不要清 _trigger！保持不动，换完弹 _process 里那句 shoot() 会自动接上
    reload_started.emit()

func _process(delta):
    if _reloading:
        _reload_timer -= delta
        if _reload_timer <= 0.0:
            _finish_reload()
        return
    if _trigger and auto_fire and _cooldown <= 0.0:
        shoot()

func shoot() -> bool:
    if _reloading or _cooldown > 0.0:
        return false
    if current_ammo <= 0:
        try_reload()          # 打空自动换弹
        return false
    ...
```

`_finish_reload()` 里给 `_cooldown` 垫一个 `post_reload_delay`（默认 0.12 s），
让收招动作播完再吐子弹，避免视觉上「动作被腰斩」。该延迟不影响连续射击。

实测（`_verify_mag.gd`）：

```
弹药归零（第 529 帧）  _trigger = true
[PASS] 60 发全部打完
[PASS] 打空后自动进入换弹（没让玩家手动按 R）
[PASS] 换弹期间左键仍是「按住」状态
换弹结束（第 174 帧）  弹药 = 60 / 60
[PASS] 换完弹自动继续射击（不用再点一次鼠标）
[PASS] 松开左键后停火
```

## 1.7 动画驱动为什么不使用 AnimationTree

**实测结论：在这套场景里，AnimationTree 完全不驱动骨骼。**

| 试过的做法 | 结果 |
|---|---|
| `AnimationNodeBlendSpace1D` 做 Locomotion | 走动时骨骼不动，逐帧截图 0 像素差异 |
| `AnimationNodeBlend2` + `AnimationNodeBlendTree` | 同样 0 像素差异 |
| `AnimationNodeAnimation`（直接播单一动作） | 同样 0 像素差异 |
| **`AnimationPlayer.play()` 直接播** | **正常**，每个动作 40/40 帧姿态都不同 |

所以 `anim_driver.gd` 退回到最朴素的做法：**直接用 `AnimationPlayer`**，
自己按速度在 `Normal_Idle` / `Move_Ing` 之间切（带 0.18 s 交叉淡入），
用 `speed_scale` 让播放速率跟着实际速度走。一次性动作用 `animation_finished` 回落。

**动作命名与实际内容相反**（按脚的摆幅和时长判定）：

- `Move_Ing`（0.67 s，脚摆 ±0.16 m）= **跑 / 走都用它**（战斗移动动画）
- `Cafe_Walk`（1.27 s，脚摆 ±0.03 m）= 蓝档咖啡厅的**漫步** —— **本工程不用**，
  因为它**不拿武器**（素材把武器骨 scale 缩到 ≈0），§1.17 有完整的实测与取舍

> ⚠️ 这条「按速度切 `Cafe_Walk` / `Move_Ing`」曾经存在过（阈值 `WALK_THRESHOLD = 2.8`），
> 后来**删掉了**：它会让走动时把手里的枪藏起来，小桃/小绿还会多出个游戏机。
> 现在走 / 跑 / 蹲 / 开镜**都播 `Move_Ing`**，快慢只靠 `speed_scale` 区分。
> 详见 **§1.17**。

开火/换弹这类一次性动作给了倍速（`FIRE_SPEED = 2.5`、`RELOAD_SPEED = 1.9`），
否则 2.67 秒的开火动作配 13 发/秒的射速，手感很卡。

## 1.8 ⚠️ 怎么判断「骨骼到底有没有动」

**这是个坑：`get_bone_pose().origin` 对旋转轨是恒定的。**

这套动作里绝大多数骨骼的**位移轨只有 1 个关键帧**（origin 永远不变），
真正在变的是**旋转轨**。所以：

```gdscript
# ❌ 错：判定恒为「没动」
skel.get_bone_pose(bone).origin

# ✅ 对：看旋转
skel.get_bone_pose_rotation(bone)
# ✅ 或看子骨的全局位置
skel.get_bone_global_pose(child_bone).origin
```

更硬的判据：**连续截图逐像素比对**。走动时相邻帧差异像素应远大于 0。

## 1.9 ⚠️ 瞄准姿态问题（这个模型的硬伤）

**Arisu.glb 的枪不在手上，24 条动作里枪始终挂在身体以外约 0.6 m 处。**

实测（`_probe_muzzle.gd` / `_probe_timeline.gd`）：

| 动作 | 枪口到右手骨距离 |
|---|---|
| `Normal_Idle` | 0.607 m |
| `Normal_Attack_Ing` | 整条时间线稳定 0.606 m |
| `Move_Ing` | 0.547 m |
| `Vital_Death` | 0.762 m |

原因：`Bip001_Weapon` 是**骨架的根级骨骼**（170 根骨里索引 147，父级为空），
武器网格单独绑在这套 Weapon 骨上。导出 glTF 时这套骨被拍平到根，
每条动作只烘了它的世界变换——**枪的位置是世界坐标动画，不跟随右手**。

由此引出**弹道起点不能走枪口**：枪口在腰侧（y≈0.45），相机在眼睛高度（y≈1.5），
「枪口 → 准星远点」这条线在近距离会擦着目标过去，表现为
**「准星明明压在靶子上，开枪就是不掉血」**。

改成 `相机位置 + muzzle_offset` 作为弹道起点，起点落在准星那条线上：

```
[raycast] origin=(5.82, 1.6, -0.15) dir=(0.0, -0.02, -1.0)
在 z=-10 平面上 y = 1.400        （靶子碰撞盒 y 范围 0.80 ~ 1.95）
[raycast] hit Target1 @ (5.82, 1.41, -9.73)      ← 满血 100 → 82
```

枪口火光与弹丸仍从真实枪口骨出来，观感不受影响。

**想要真正的 TPS 枪感**（枪管指着弹道方向），需要额外做一步：

1. 武器网格改成 `BoneAttachment3D` 挂到 `Bip001 R Hand`，运行时手调偏移摆正
2. 运行时用 `SkeletonModifier3D` 覆盖 `Bip001_Weapon` 的朝向
3. 换原生 TPS 骨架的模型

## 1.10 已知观感问题：跑动前倾偏大

> **已解决（走下面的方案 1：重做动作数据）**，并且**已在 `scenes/player.tscn` 里启用**
> （`Model` 现在引用 `Arisu_ext.glb`，见 §5.1）。
> Blender 侧：胸腔前倾 **+13.5°（峰值 +19.4°）→ +5.2°（峰值 +11.0°）**。
> Godot 侧复测（`_probe_ext_glb.gd`，度量方式不同所以绝对值不同，看差值）：
> **+36.5°（峰值 +40.1°）→ +29.6°（峰值 +32.5°）**，即改善约 7~8°，与 Blender 的 −8.3° 吻合。
> 剪影叠加对照图：`_arisu_captures/_lean_side/overlay.png`（红=修正前，蓝=修正后）。
> 下面这段保留为问题分析与当时的排查记录。

### 1.10.1 第二轮：运行时改动作数据（用户报「还是有点倾斜」）

第一轮把胸腔从 +36.5° 压到 +29.6° 之后用户仍觉得斜。用
`scripts/_probe_run_lean.gd` 把躯干**逐段拆开量**（骨架空间，正 = 向前）：

| 段 | 修正前 | 修正后 |
|---|---|---|
| 骨盆 → 脊 | +31.8° | +29.0° |
| 脊 → 胸 | +40.3° | +33.5° |
| 胸 → 颈 | +29.6° | +18.3° |
| 颈 → 头 | **+39.5°** | **+10.4°** |
| 躯干（骨盆 → 颈） | +33.1° | +25.9° |

**关键读数**：侧倾只有 +8.3°（还不如待机姿势的 +13.6° —— 那是正常的胯部重心偏移），
所以「看着斜」**不是左右歪，是整体前倾**，而且**头低着 40°** 最扎眼。

修法：`scripts/pose_fix.gd`（`AnimDriver._ready()` 里调用），在动作装载后、播放前
**直接改写 `Move_Ing` 的关键帧四元数**（左乘 `delta`）。这等价于改源数据，
所以不存在「被 AnimationPlayer 每帧覆盖」的问题 —— 它读的就是这份数据。
修正量：骨盆 5°、脊 8°、胸 8°、颈 14°、头 6°（`LEAN_DEG`，调参秒级）。

> ⚠️ 下面「运行时修不了」那句是**当时的错误结论**，别再引用：
> 关键帧左乘四元数确实能把躯干掰回来。真正坑人的是
> **夹到哪个空间** —— `Skeleton3D` 的姿势是 `global = 父全局 × 姿势 × 本骨 rest`，
> 所以 `delta = P⁻¹ · R · P`（父骨）。用本骨 rest 夹的话，脊椎那些 rest 基≈单位阵的骨
> 看不出问题，**唯独骨盆会反着转**（实测 pelvis→spine 从 +31.8° 变 +36.0°，越修越趴）。

`Move_Ing`（跑动）的躯干前倾明显偏大，加上长发向后飘，视觉上更夸张。

**本喵试过但无效**：给 `Bip001 Pelvis` / `Bip001 Spine` 加 ±10°~30° 的反向旋转
（各轴都试了）。原因是这套 Biped 骨在动画里被当成近似 armature 空间驱动
（实测 `Pelvis→Head` 在动画里几乎是恒定的 +Z 方向，不管怎么转骨盆都不变），
**局部加旋转传导不到躯干**。所以运行时用 `SkeletonModifier3D` 修不了这个。

**可用的调节手段**（按效果排序）：

1. **重做跑动动作** —— 走 `..\_blender_arisu\build_anim.py` 那套管线（见第五节），
   把躯干前倾角度改小。这是根治办法。
2. **换一条动作** —— `Move_End_Normal` / `Public01` 的前倾都比 `Move_Ing` 小。
   ⚠️ **`Cafe_Walk` 不能选**：它不拿武器（§1.17），为了减前倾把枪藏起来不值当。
   把 `anim_driver.gd` 里 `_update_locomotion()` 的 `"Move_Ing"` 换成其中一条即可，
   **但它们的步频/脚程与 6.8 m/s 不一定匹配，可能要一并调 `speed_scale`**。
3. **调相机** —— `player.gd` 的 `hip_height`（默认 1.62）与 `_pitch`（默认 -0.04）。
   俯角越小、相机越平，前倾看起来越轻。
   ⚠️ 注意 `hip_height` 是**远景**取景高度：滚轮推到近处时支点会降到
   `zoom_look_height`（默认 0.52，爱丽丝的身体中心）—— 因为模型是 Q 版，
   脚底 0、头顶含光环才 1.02 m，用 1.62 m 当支点等于从她头顶上方平视，
   她只会缩在画面下半截。近景想再高/再低，调 `zoom_look_height`。
   近景想让她离准星更远/更近，调 `zoom_shoulder_close`（默认 0.30，0 = 正压在准星上）。
   这一项是量出来挑的，不是拍的：`_probe_zoom_fit.gd --shoulders=0.10,0.22,0.30,0.38`
   一次把几个候选全拍出来，输出的「居中偏移」那一列就是她偏离画面中线多少像素。

## 1.11 自检与截图

一条命令全量自检（真渲染，不要 `--headless`）：

```powershell
$g    = "D:\SOFTWARE\Godot-4.7.1-dotnet\Godot_v4.7.1-stable_mono_win64\Godot_v4.7.1-stable_mono_win64_console.exe"
$p    = "C:\Users\WY157\Desktop\GODOT\_arisu_learn"
$data = "C:\Users\WY157\Desktop\GODOT\_godot_editor_data"
$env:APPDATA = "$data\Roaming"; $env:LOCALAPPDATA = "$data\Local"

& $g --path $p --script res://scripts/_verify_final.gd      # 17 项：输入/移动/朝向/动画/命中/换弹
& $g --path $p --script res://scripts/_verify_facing.gd     # 14 项：出生越肩视角/停止保持朝向/开镜朝向
& $g --path $p --script res://scripts/_verify_mag.gd        # 16 项：开局视角/弹匣/自动换弹/连续射击/光弹几何
& $g --path $p --script res://scripts/_verify_turnfire.gd   # 8 项：开火前强制转身（连子弹都必须朝准星飞）
& $g --path $p --script res://scripts/_verify_spawnview.gd  # 12 项：初始视角 + 甩镜头点左键的真实鼠标时序
& $g --path $p --script res://scripts/_verify_settings.gd   # 29 项：Esc 设置界面（开关 / 各项真的生效 / 落盘 / 恢复默认 + 渲图，§1.12）
& $g --path $p --script res://scripts/_verify_boss.gd       # 19 项：霸王龙模型/碰撞/受击/倒地重生（第七节）
& $g --path $p --script res://scripts/_verify_boss_pig.gd   # 40 项：飞猪模型 + HUD 双血条 + 它也会攻击（§7.5 / §7.6）
& $g --path $p --script res://scripts/_verify_trex_attack.gd   # 9 项：Boss 攻击预警圈 / 伤害 / 击退 / 躲避（§7.5）
& $g --path $p --script res://scripts/_verify_companion_attack.gd # 10 项：同伴开火 + 不误伤 / 不隔墙 / 背后停火（§8.7）
& $g --path $p --script res://scripts/_verify_companion.gd  # 100 项：七名同伴跟随 + 不挡镜头 + 朝向/接地（第八节）
& $g --path $p --script res://scripts/_verify_splat.gd      # 24 项：泼溅摆放 / 悬浮平台 / 走出边缘会掉（第六节）
& $g --path $p --script res://scripts/_verify_room.gd       # 49 项通过 + 3 项**已知失败**（§6.8 那三条门洞相关的）
& $g --path $p --script res://scripts/_verify_story.gd      # 88 项：剧本解析/报错/编码/排版 + 对话框播放与暂停交接 + **角色表/场景表**（第九节）
& $g --path $p --script res://scripts/_verify_sfx.gd        # 44 项：音效库/素材/调用点对账 + 真场景接线（§1.14）
& $g --path $p --script res://scripts/_verify_move_feel.gd  # 19 项：移动手感（四方向速度/加速/跳跃/空中机动/转向，§1.15）
& $g --path $p --script res://scripts/_verify_attack_move.gd # 34 项：开火/换弹只叠上半身 —— 站定开火脚不动、跑动开火脚还在跑，且躯干不被掰成站桩（§1.18 / §1.20）
& $g --path $p --script res://scripts/_verify_bar_caps.gd    # 19 项：Boss 血条两端的像素圆角不随血量缩水（逐像素量真渲染，§1.19）
& $g --path $p --script res://scripts/_verify_parkour.gd    # 约 220 项：跑酷 v8（结构/胶囊/实测跳跃能力/84 跳逐跳回放/期货通四机制/三道决策/期权到期/暗网霍德/反例/不打架/终点，§1.16）
& $g --path $p --script res://scripts/_verify_mesh_hut.gd   # 35 项：手工网格小屋（门洞能走/墙能挡/网格纪律/不撞既有东西，§1.13）
& $g --path $p --script res://scripts/_probe_view.gd         # 诊断：打印视线/朝向数值，并从四方位渲图
```

合计 **690 项**（全量实测：**690 PASS / 3 FAIL**）。那 3 项 FAIL **全部**来自
`_verify_room` 的门洞那三条，是**已知、且与本次改动无关**的既有失败（§6.8）；
其余 19 套一律 0 失败。

> ⚠️ **截图那一步曾经把一套自检挂死过**：`await RenderingServer.frame_post_draw`
> 是**无界**的 —— 窗口没画出新帧时它永远不返回（被最小化 / 被别的窗口遮住 /
> GPU 被另一个 Godot 抢着）。2026-10 的全量回归就这么卡在 `_verify_boss` 第 4 节
> 19 分钟。现在两头都堵：脚本里先等 `Engine.get_frames_drawn()` 动一格、2 s 等不到
> 就跳过那张图（`_verify_boss`），运行器再给每套加 6 分钟进程级看门狗（超时强杀、
> 记 exit 124、后面的套件照跑）。

逐套件的实测 PASS 数（合计数以这张表为准）：

| 套件 | PASS | 套件 | PASS |
|---|---|---|---|
| `_verify_final` | 17 | `_verify_trex_attack` | 9 |
| `_verify_facing` | 14 | `_verify_companion_attack` | 10 |
| `_verify_mag` | 16 | `_verify_companion` | 100 |
| `_verify_turnfire` | 8 | `_verify_story` | 88 |
| `_verify_spawnview` | 12 | `_verify_sfx` | 44（§1.14） |
| `_verify_settings` | 29 | `_verify_splat` | 24 |
| `_verify_boss` | 19 | `_verify_mesh_hut` | 31（§1.13） |
| `_verify_boss_pig` | 40 | `_verify_move_feel` | 19（§1.15） |
| | | `_verify_attack_move` | 34（§1.18 / §1.20） |
| | | `_verify_bar_caps` | 19（§1.19） |
| | | `_verify_parkour` | 108（§1.16） |
| | | `_verify_room` | 49（另 3 FAIL） |
| | | **合计** | **690** |

> ⚠️ 上面命令行注释里写的项数是**各套件自己标的**（比如 `_verify_room` 标 54、
> 实测 52 条断言），和实测对不上时**以实测为准** —— 旧版本的合计数写成过 352，
> 那是个没对上的错数字。
>
> ⚠️ **合计数只能逐套重数，不能拿旧总数做加减。** 这一轮就栽过：有人按
> 「609 − 58(旧 parkour) + 106(新 parkour) = 657」推，漏了同一轮里
> `_verify_attack_move` 从 22 涨到 34、以及新增的 `_verify_bar_caps` 19 ——
> 逐套重数（再补上本喵加的 2 条）是 **690**。上面那张表才是真相，
> 合计是它的和。

除 **`_verify_splat`、`_verify_room`、`_verify_mesh_hut`** 三套外，建议都加
`-- --splat=off`：615 万点的逐帧光栅化会让这些渲染相关用例慢很多（第六节实测，
`_verify_final` 第 5 节甚至会卡住）。那三套自己就要泼溅数据 —— `_verify_splat`
验的是校园那份、`_verify_room` 验的就是画室本身、`_verify_mesh_hut` 第 4 节要拿
画室的**真 footprint** 对账（不加载就是零，整节变成空跑）。

> ⚠️ **自检里「等」什么，都要按状态或真实秒数，不要按帧数。**
> 帧率在**两个方向**上都坑过本喵：
>
> - **headless 极低**（约 6 fps）：等 60 帧其实只推进了 0.1 s
> - **真渲染窗口极高**（实测能到约 2000 fps）：等 4000 帧只过了 2 秒 ——
>   `_verify_mag` 的「60 发打空」因此只打出 41 发就被判失败，连带
>   「自动换弹 / 换弹后满弹 / 自动续射」假红 6 条；`_verify_final` 的换弹等待同理
>
> 所以：等状态用 `while not cond: await process_frame`，
> 等时长用 `while Time.get_ticks_msec() - t0 < 毫秒: await process_frame`。
>
> ⚠️ 另一个坑：**测试自己驱动武器时，必须先关掉玩家的输入处理。**
> `player.gd` 的 `_input()` / `_poll_mouse_buttons()` 只要收到真实鼠标左键「松开」，
> 就会调 `weapon.trigger_up()`。本喵跑全量回归时手上正好有鼠标动作，`_trigger` 被打断
> （日志里白纸黑字写着 `_trigger = false`），「按住不放」相关的用例集体假红。
> 处理办法：`player.set_process_input(false)` —— 但**要测转身就不能关
> `_physics_process`**，转身逻辑跑在里面。
>
> ⚠️ 还有一条**环境**要求：**跑自检时别碰鼠标和键盘。**
> 移动鼠标会直接改 `player._yaw`（`_verify_spawnview` 第 1 节量的就是出生朝向，会红）；
> 按 `Esc` 更糟 —— 设置界面（§1.12）会**暂停游戏**，之后所有移动 / 动画 / 站位类断言
> 会一起变红，看起来像大面积回归，其实只是被暂停了。
>
> ⚠️ **还有一条「刀刃式」断言**（不是环境问题，跑几次就会撞上）：
> `_verify_companion` 的「同伴不在画面正中央 20% 宽度内」用
> `|屏幕 x − 800| > 160`，而**柚子**的站位恰好压在 160 这条线上 ——
> 隔离重跑实测 161 px（过），连跑 13 套时 151 px（红），**余量只有 1 像素**。
> 撞上时先隔离重跑该套件确认；**根治要动站位** —— 即 `scenes/game.tscn` 里各
> `Companion*` 节点的 `slot` 导出（`scripts/companion.gd` 的 `slot_position()`
> 会把它按相机绕角旋转）。**不要放宽阈值** —— 那条断言表达的是
> 「同伴不许挡住准星」，是真要求。
>
> ⚠️ 补充：`game.tscn` 第 327 行那段注释里，**小绿与柚子的实测屏幕 x 互相写反了**
> （注释记「小绿 632 / 柚子 1040」，实测是「小绿 ≈1062 / 柚子 ≈649」）。
> 所以注释里「都离画面中心 > 160 px」这句对**柚子已经不成立** ——
> 实际就在 640 这条线上，只有 1~9 px 余量。改站位前先跑 `_probe_slot.gd` 重扫，
> 别信那段注释。

其它工具（都靠环境变量触发，平时空转）：

```powershell
$env:ARISU_PLAY = "1";    & $g --path $p res://scenes/game.tscn   # 玩法全流程截图 → _play/
$env:ARISU_CAPTURE = "1"; & $g --path $p res://scenes/main.tscn   # 24 条动作取样帧
$env:ARISU_POSE = "1";    & $g --path $p res://scenes/main.tscn   # 多机位姿势检查
& $g --headless --path $p --script res://scripts/_probe_ext_glb.gd   # 两个 glb 的动作/时长/前倾对比
& $g --path $p --script res://scripts/_probe_lean_side.gd            # 跑动侧视 4 相位（做前倾对照）
& $g --path $p --script res://scripts/_probe_platform.gd            # 泼溅摆放调参：扫缩放/下沉量
& $g --path $p --script res://scripts/_probe_fps.gd                 # 泼溅吃多少 fps
& $g --path $p --script res://scripts/_probe_splat_render.gd -- --scale=25 --cache=auto
& $g --path $p --script res://scripts/_probe_collapse.gd -- --sog=res://splatdata/collapse_test.sogdata `
      --scale=2.5 --mode=staggered --stagger=0.6 --brown=0.02 --t=0,0,0.4,0.7,0.9,1.0   # 动态 3DGS（§6.9）
& $g --path $p --script res://scripts/_probe_collapse.gd -- `
      --rise=0.6 --risejitter=0.8 --risespan=1.5 --riseloop=0 --risestep=0.3 --t=0,0,0,0  # 粒子上升（§6.9）
& $g --headless --path $p --script res://scripts/_probe_sort_cost.gd  # Raster 排序耗时 + 源顺序局部性（§6.10）
& $g --path $p --script res://scripts/_probe_stale_order.gd          # 转身后排序表多久才更新（§6.10）
& $g --headless --path $p --script res://scripts/_probe_room_collision.gd  # 导出房间碰撞的 5 个盒（§6.8）
& $g --path $p --script res://scripts/_probe_gameplay_shot.gd -- --tag=story --story --splat=off
                                                       # 剧情对话框出图 + 量「有没有压住右下角弹药面板」（第九节）
& $g --path $p --script res://scripts/_probe_platform_free.gd   # 量平台上还剩哪块空地（§1.13，**不加 --splat=off**）
& $g --path $p --script res://scripts/_probe_hut_shot.gd -- --splat=off   # 给网格小屋出 5 张图（§1.13）
& $g --path $p --script res://scripts/_probe_hut_view.gd -- --splat=off   # 小屋门/屋顶 5 张 + 碰撞体清单 + 门洞射线剖面（§1.13 坑⑦）
& $g --path $p --script res://scripts/_probe_roomdoor.gd -- --splat=off   # 609 代理门 5 张（门框顶那道缝修没修好）
& $g --path $p --script res://scripts/_probe_skies.gd                     # 10 个天空盒逐个 load()（§1.16）
```

## 1.12 设置界面（`Esc`）

按 `Esc` 呼出，**打开时暂停游戏并释放鼠标**（不然拖不动滑块），再按一次回到游戏。

| 设置项 | 作用对象 | 说明 |
|---|---|---|
| 鼠标灵敏度 | `player.mouse_sensitivity` | 0.0005 ~ 0.0060 |
| 视野 FOV | `player.hip_fov` / `aim_fov` | 开镜按固定比例跟着走（`AIM_FOV_RATIO = 0.55`） |
| 主音量 | `AudioServer` 的 **Master** 总线 | 拉到 0 走 `set_bus_mute`，**不是** `-inf dB` |
| 一天长度 | 游戏内昼夜周期 | 默认 24 分钟，设为 0 时暂停昼夜变化 |
| **画面（10 项独立）** | 缩放 / 帧率 / 垂直同步 / AA / 阴影 / SSAO / 辉光 / SSR / 雾 / 窗口 | 2026-10-20 从「一档画质」拆成单项，见下 |

### 画面设置：**10 个旋钮，各管各的**（2026-10-20）

用户原话：「画质不要这样子调，要单独调帧率，单独调分辨率，单独调抗锯齿之类的，
还有什么可以单独调的也写上去」。以前是一个「画质」档位（极致/高/中/低/省电）
同时改缩放 + SSAO + 辉光 + 限帧，想单独关 MSAA 降发热就得连分辨率一起掉。现在拆成：

| 设置项 | 落到哪儿 | 取值 |
|---|---|---|
| 3D 渲染缩放 | `Viewport.scaling_3d_scale` = 自动上限 × 系数 | **滑块** 0.50 ~ 1.00（步长 0.05） |
| 帧率上限 | `Engine.max_fps` | **滑块** 0 ~ 240（步长 5，最左 = 不限帧） |
| 垂直同步 | `DisplayServer.window_set_vsync_mode` | 开 / 关 |
| 抗锯齿 | `msaa_3d` / `screen_space_aa` / `use_taa` | **滑块 0~5 档**：关 / FXAA / MSAA 2× / 4× / 8× / TAA（**互斥**，选 TAA 时 MSAA 自动关） |
| 阴影质量 | 每盏灯**原本**的 `shadow_enabled` + 平行光 `directional_shadow_max_distance` | **滑块 0~3 档**：关 / 低 40 m / 中 60 m / 高 120 m（不会把本来不投影的路灯强行打开） |
| SSAO | `Environment.ssao_enabled` | 开 / 关 |
| 辉光 | `Environment.glow_enabled` | 开 / 关 |
| SSR | `Environment.ssr_enabled` | 开 / 关 |
| 雾 | `Environment.fog_enabled` | 开 / 关 |
| 窗口模式 | `DisplayServer.window_set_mode` | 窗口 / 最大化 / 全屏（**独占全屏已删**，见下） |

实现在 `game.gd::_apply_render()`（一个键改了就整套重读，**互不覆盖**），落地立刻生效并
存盘；`--headless` 下窗口模式那一步直接跳过。设置界面里「画面」是一组，项多了以后塞进
一个 560 px 高的滚动区。

**2026-10-20 晚（用户第二次调画面）**：

- **四个旋钮改成滑块**：`resolution_scale` / `fps_limit` / `aa_mode` / `shadow_quality`
  从分段按钮搬进 `GameSettings.RANGES`（滑块 = 数值型）；抗锯齿与阴影的滑块值是**整数档位**，
  右侧照旧显示人话（「MSAA 2×」「高」），格式化统一在 `GameSettings.value_text()` 一处。
- 分组标题从「画面（每个都能单独调）」简化成「**画面**」。
- **删掉「独占全屏」**：切进 `WINDOW_MODE_EXCLUSIVE_FULLSCREEN` 之后窗口会卡在全屏坐标系里，
  再选「窗口」只剩黑边包围的一小块画面（用户截图就是这个）。现在只留
  `WINDOW_MODE_FULLSCREEN`，并且**切回窗口时显式重设尺寸（≤1600×900）并居中**
  （`game.gd::_apply_window_mode()`），从全屏 / 最大化回来都不会再「调不回去」。
- 旧存档迁移：`aa_mode` 的 `"fxaa"/"msaa2"...`、`shadow_quality` 的 `"off"/"low"/"medium"/"high"`、
  `fps_limit` 的 `"unlimited"`、`window_mode` 的 `"exclusive"` 全在 `_load()` 里换算成新值
  （`GameSettings._coerce()`），升级不会把抗锯齿 / 阴影重置成「关」」。

**⚠️ 深夜补丁：切窗口模式会把界面搞坏（用户：「窗口模式看不完整界面，设置都点不到；
全屏下面一条黑，全屏也点东西点不到，鼠标感觉是歪了一点」）。** 两个真 bug：

1. **无限递归**：`window_set_mode()` 会**同步**发 `size_changed` →
   `_fit_render_scale()` → `_apply_render()` → 又回到 `_apply_window_mode()`。
   那一刻 `window_get_mode()` 还没变成新值，于是再 `window_set_mode()` 一次……
   实测一轮刷了 **5000+ 条** `Index p_screen = 0 is out of bounds`，窗口在
   窗口 / 全屏之间疯狂重建 —— 画面、视口、鼠标自然全歪。
   修法：`_applying_window` 重入闸 + `_fit_render_scale()` 里改成
   `_apply_render.call_deferred()`（切断同步回环）。
2. **窗口被摆到屏幕外**：切换瞬间 `window_get_current_screen()` 可能短暂返回非法值，
   `screen_get_usable_rect()` 于是给一个**空矩形**；旧代码拿空矩形算居中 =
   `(0,0) - size/2` = **负坐标**，窗口半个身子在屏幕左上角外面 ——
   看到的正是「界面不完整 + 点不到 + 鼠标歪」。
   修法：`_restore_window_rect()` 在 `get_screen_count() <= 0` 或可用区小于
   640×480 时**直接返回**（宁可不动，也不摆到屏幕外）。

默认窗口模式仍是**最大化**（`project.godot` 的 `window/size/mode=2`，
`DEFAULTS["window_mode"] = "maximized"`）；只有用户自己选过「窗口」才会记住窗口尺寸。
修完实测四种状态的几何（`_probe_window_geom.gd`，出图在
`_arisu_captures/_wingeom/`）：启动 2560×1334 最大化、全屏 2560×1440（画面铺满、
无黑边）、窗口 1600×900 居中在 (480, 234)、关闭按钮矩形始终在视口内。

#### ⚠️ 实测：**降分辨率几乎不省电，限帧才省**（旧档位测的，结论仍然成立）

每档跑一次真实游戏，用 `nvidia-smi` 采 8 秒平均（本机 RTX 4060 Laptop，2560×1440@60）：

| 档位 | GPU | 功耗 | 温度 | 显存 |
|---|---|---|---|---|
| 极致 | 100% | 94.6 W | 71 °C | 6419 MiB |
| **高** | **100%** | **94.8 W** | 72 °C | 6432 MiB |
| 中 | 100% | 94.2 W | 72 °C | 6186 MiB |
| 低 | 100% | **93.5 W** | 72 °C | 6176 MiB |
| **省电** | **74%** | **78.2 W** | 70 °C | 6178 MiB |

**1.00× → 0.70×（像素只剩 49%）只省 1.4%；60 → 30 fps 省 17.5%。**

原因是 Compute 后端的分工：**逐高斯的投影（`gsplat_projection.glsl`）与 GPU 基数排序
是分辨率无关的固定成本** —— 277 万个高斯每帧都要过一遍；只有最后的瓦片光栅化跟像素数
走。所以只要目标还是 60 fps，显卡就被那段固定成本填满，降像素腾不出多少。

> 推论：**想真正大幅省电，得减「点数」（crop / 降采样泼溅），不是减「像素」。**
> 另外注意 78.2 W 已经≈桌面基线（本机空闲 76~78 W），也就是**游戏在 30 fps 下几乎
> 不额外花钱，在 60 fps 下多花约 17 W**。

> ⚠️ **GPU 爆满通常不是游戏造成的**。实测本机「桌面空闲 + 编辑器开着、没开游戏」就已经
> **64~69% / 76~78 W / SM 频率钉在 2625 MHz**：**Godot 编辑器的 3D 视口在逐帧光栅化
> 277 万高斯**（GDGS 是 `@tool` 插件），外加 Wallpaper Engine（785 MB）、OBS、
> 15 个 Firefox + 20 个 WebView2 进程。**编辑脚本时把编辑器切到 Script / 2D 标签页**，
> 比调任何画质档都管用。
>
> ⚠️ `nvidia-smi` 的 `utilization.gpu` 在有常驻渲染时是**饱和**的 —— 五档里四档都读 100%，
> 只有「省电」掉到 74%。要分辨差别请看**功耗**。
>
> ⚠️ `Engine.max_fps` 是**进程级**的。`scripts/_probe_splat_perf.gd` 因此显式把它清成 0 ——
> 否则所有超过 60 的档位都会被截到 60，帧率对照表就废了。

改完即时生效，并存到 `user://settings.cfg`（`ConfigFile` 纯文本，坏档直接删掉重启即可）。
「恢复默认」就是把 `DEFAULTS` 整张表重铺一遍。

### ⚠️ 为什么设置类是**静态类**，而不是 autoload

`game_settings.gd` 是 `class_name GameSettings extends RefCounted` + **全静态成员**。
原因只有一个，但很硬：

> 自检是用 `godot --script res://scripts/_verify_xxx.gd` 跑的，而**在这个模式下
> autoload 的名字不是编译期可见的全局标识符**。第一版写成了 autoload，结果产品脚本里的
> `GameSettings.value(...)` 直接报
> `Compile Error: Identifier not found: GameSettings` → `player.gd` 整份编译失败 →
> Player 退化成裸 `CharacterBody3D` → **所有自检一起崩**。
> 而 `--script` 以外的启动方式一切正常，所以**只有自检中招**，非常难查
> （从现象看像是「自检卡死」，其实是编译期就废了）。

代价：静态类**不能声明 `signal`**，所以变更广播改成了一个静态回调表
（`GameSettings.listen(callable)`，回调签名 `func(key, value) -> void`）。

### ⚠️ 为什么 `Esc` 的监听在菜单里，而不是留在 player

菜单一打开就把游戏 `paused = true`，而 **`player.gd` 在暂停时收不到输入** ——
它没法负责「关掉菜单」。所以由 `settings_menu.gd` 自己用 `PROCESS_MODE_ALWAYS` 监听
`Esc`（暂停也收得到）；原来 `player.gd` 里那段「`Esc` 来回切鼠标捕获」已经删掉了。

### UI 与皮肤（**可整套切换**）

UI 全部**代码构建**（和 `hud.gd` 里 Boss 血条同一套做法）。皮肤是**一整套**：
一个目录 + 一套配色 + 九宫格边距，定义在 **`ui_skin.gd`** 的 `SKINS` 里
（原来写在 `settings_menu.gd`，HUD 也要跟着换皮时抽出来了，免得两边配色走散），
**按优先级**挑第一套文件齐的。两套皮肤的文件名刻意保持一致，所以换皮肤只是换目录：

| 皮肤 | 目录 | 授权 | 仓库里有吗 |
|---|---|---|---|
| **Sprout Lands**（优先） | `assets/ui_sprout/` | 免费，但**限非商业 + 禁止再分发** | ❌ 本地自备 |
| Kenney（兜底） | `assets/ui/` | CC0 / OFL | ✅ 随仓库分发 |

文件名约定（两套一致）：`panel.png`、`button.png`、`button_pressed.png`、
可选的 `button_hover.png`、`font.ttf`。

⚠️ **字体不归皮肤管**（这一条是换显示字体那轮改的）：皮肤只管面板九宫格和配色，
**整套 UI 的字**由 `ui_skin.gd` 的 `UI_FONT_CANDIDATES` 决定，优先级是
`assets/ui_font/*`（本地自备）→ `assets/ui/font.ttf`（OFL 兜底）→ 皮肤自带字体。
所以换皮肤时对话框的木头板会跟着换，**字不变**。见 §9.5 坑 1。

⚠️ **Sprout Lands 那套为什么不在仓库里**：它的授权原文写着
`You can not redistribute or resale, even if modified.` —— 提交进仓库就等于「再分发」。
所以 `.gitignore` 把它排除了，需要自己从
[itch](https://cupnooble.itch.io/sprout-lands-ui-pack) 取得后放进 `assets/ui_sprout/`。
**没有它会自动回退到 Kenney 那套**，不报错、也不缺图。
同样处理的还有 `assets/ui_font/`（现在放的是商用需授权的「Aa暗夜深渊」）。

现在 `assets/ui_sprout/` 里用的是从 `可用素材_待接入` 裁出来的三样：
`Setting menu.png` 的空白面板（106×122，九宫格边距取 12）、
`Square Buttons 26x26.png` 的 normal / pressed 两格（各 48×48）、
以及官方 `pixelFont-7-8x14-sproutLands.ttf`（118 KB —— 比 Kenney 那套的 7 MB 中文字体小得多）。

### ⚠️ 这里踩过的四个坑

1. **面板切片可能是「中空边框」**（中心 `alpha = 0`）。Kenney 的 `tile_0008.png` 就是，
   直接当面板用会让背后的游戏画面透上来压着文字（第一版截图里能清楚看到后面的同伴）。
   已把中心填成白色，颜色完全交给 `modulate_color`。**裁新素材前务必先查中心像素 alpha。**
2. **`CheckButton` 不能给 `SIZE_EXPAND_FILL`**：开关会跟着撑满整行、变成一条长绿条。
   固定小尺寸（`76 × 28`）+ `SIZE_SHRINK_END` 才对。
3. **滑块刻意不用九宫格素材**：槽只有约 8 px 高，而九宫格边距有 8~12 px，一拉伸就错位。
   改用与皮肤同色系的平色块 + 代码生成的方块 grabber。
4. **不要在运行时改 `FontFile` 的 `antialiasing` / `hinting`**：会触发字形缓存重建，
   中文字体字形多、很慢。用字体原生的设计尺寸即可；真要关抗锯齿请去**导入设置**里配。

自检 `_verify_settings.gd`（29 项），会顺带渲一张
`_arisu_captures/_ui/96_settings_menu.png` 供人眼核对皮肤。

---

## 1.13 手工网格场景：小屋子（`MeshHut`）

平台上的**第三块场地**。前两块都是**扫描数据**（泼溅），这一块是**一格一格摆出来的**：
`scenes/mesh_hut.tscn`，47 个 `Node3D` / **1 个网格资源** / 8 个材质，全部由 Godot
内置基元（方块 + 一个圆柱）+ CSG 布尔拼成，**不依赖任何外部素材** ——
所以它也是克隆者（没有模型、没有泼溅数据）一定看得见的那块场地。

| | |
|---|---|
| 位置 | 平台**东北空场** `(14, 0, −15.5)`，门朝**西**（对着场地中心，走过去正好看见门） |
| 体量 | 屋壳 6.6 × **2.5** × 5.6，屋顶 7.4 × 0.2 × 6.4 往外挑 0.4 m，总高 **2.70**；灯柱顶 3.70 |
| 屋里 | 桌子（台面 1.6 × 0.8、高 0.80）、带靠背的凳子、三层货架 |
| 屋外 | 三只木箱（两只并排 + 一只叠上去）、一盏灯柱 |
| 碰撞 | 屋壳（CSG 的 `use_collision`）+ 家具粗盒 + 木箱 + 灯柱杆；**室内地板薄板故意没有碰撞**（见坑 ①） |

> 2026-10-20 用户两轮：「最后这个平台的房子，矮一点点」→「还是太高了，要矮一点」——
> 墙 **3.00 → 2.50**、屋顶 **3.10 → 2.60**、窗 **1.85 → 1.60**（门 2.20 高不变），
> 全部仍在 0.05 m 网格上。`_verify_mesh_hut.gd` 的屋顶射线是按节点算的。
>
> 2026-10-21 用户：「这个开始平台房子顶上的板子也要删掉」—— 门上方那块 **1.60 × 1.00 的
> 雨篷（`Canopy`）整块删了**。它把门框上方那 0.30 m 墙条（y 2.20 ~ 2.50）整个罩进自己的
> 阴影里，站在门外看就是「门上有一条黑缝」；删掉之后那块墙正常受光。屋壳子节点从 **7 → 6**
> 个（UNION 从 3 → 2），墙高/门高都没动。
>
> 同一天用户还说「门这里上面有破绽要去除」—— **病根是 CSG 的布尔顺序，不是门**（见坑 ④）。

出图：`_arisu_captures/_hut/`（5 个机位，`_probe_hut_shot.gd` 生成，
`10_outside` / `11_door` / `12_top` / `13_inside` / `14_window`）。

### 怎么搭的：三条规矩

1. **整份场景只有一个网格资源。** `Box_unit`（1 × 1 × 1）被 40 多个节点共用，
   每件东西靠节点的 `scale` 拉伸成需要的尺寸 —— 所以「尺寸」写在 `scale` 里。
   只有灯柱用 `CylinderMesh`，因为它是圆的。
2. **所有位置与尺寸都落在 0.05 m 网格上。** 这不是审美，是**可执行的纪律**：
   `_verify_mesh_hut.gd` 第 2 节逐个核对（现在 47 个位置 + 36 个尺寸），
   把「手改成 1.5234」这种手滑当场抓出来。
3. **只有屋壳用 CSG。** 因为要在墙上掏出「门 + 两扇窗」—— 这正是不做布尔运算就
   干不成的事。桌子/凳子/货架只是几个方块，直接 `MeshInstance3D` + 一个粗碰撞盒，
   比 CSG 更省、也更好改。

### ⚠️ 七个坑（都踩过）

**① 抬高的地板 = 台阶，而 `CharacterBody3D` 不会自己上台阶。**
这一版最反直觉的一条，是量出来的：`_verify_mesh_hut` 第 3 节在门口临时放一道
**10 cm** 的坎，胶囊的 `cast_motion` 安全比例从 **1.000 掉到 0.387** —— 人就被挡在
门外了。所以屋壳的「掏空」盒**往下捅穿**（到 y = −0.20），屋里**没有地板**，
直接踩平台地面，也就没有台阶。

室内那块好看的混凝土地面是一块 **0.05 厚、没有碰撞**的薄板（中心在 y = 0，
顶面 +0.025）：没有碰撞 ⇒ **绝不可能挡人**，代价只是玩家的小腿陷进去 2.5 cm
（4 m 外的越肩相机上约 2~3 px）。「正确」的做法是照 `game.gd` 给画室609 挖地板洞
那样把小屋 footprint 里的平台地板也挖掉（§6.8），但那条路要改
`_carve_fallback_floor()`，而且 `--splat=off` 时不挖洞、两块地面会共面闪烁。
原型阶段不值当 —— 真要正经用，就走挖洞那条。

**② CSG 的碰撞要 `use_collision = true` 才生成，默认是关的。**
忘了开 = 房子能穿墙、子弹也打不中。而且**碰撞只在 CSG 树的根节点上生成**，
设在子节点上没有用。现在射线打中的 `collider` 就是 `/root/Game/MeshHut/Hut`。

**③ 减法节点上的 `material` 决定「挖出来的那些面」用什么材质。**
不给的话门套/窗套是 Godot 的默认白灰，在暖色墙上格外突兀（第一版截图一眼就能看出）。
现在门窗都给了 `Mat_trim`，读起来是特意做的框。

**④ 布尔顺序错了不会崩，只会让屋顶中间多一个洞。**
Godot 按**子节点顺序**依次合并。`Cavity`（掏空）必须排在 `Roof`（屋顶）之前 ——
它往上捅到 y = 3.40，排在屋顶后面就会把屋顶也挖掉一块，而这在编辑器里相当不显眼。
所以第 1 节两头都验：看子节点下标，再用一条**垂直射线**确认屋顶没通。

> **同一把刀的第二面（2026-10-21 用户「门这里上面有破绽要去除」）**：
> 减法不只挖「它后面要盖的东西」，而是挖**它之前已经累积的全部几何**。原来顺序是
> `外壳 → 掏空 → 屋顶 → 雨篷 → 门 → 两窗`，门洞顶在 y = 2.20、雨篷底面在 y = 2.05，
> 两者在高度上重叠 ⇒ 门这道减法顺手把**雨篷靠墙那一截**（x −3.60 ~ −3.10、|z| ≤ 0.60）
> 也咬掉了，门框正上方于是多一道能看穿的缝。现在顺序改成
> `外壳 → 掏空 → 门 → 两窗 → 屋顶`：**门窗只挖得到墙**，屋顶/雨篷在它们之后加回来。
> 复验不只看下标，还打两条水平射线（`_verify_mesh_hut` 第 1 节）：
> y = 2.35（门顶与墙顶之间）必须**打在墙面**（实测 x = 10.70 就停住），
> y = 2.05（门洞里）必须**一路通到屋里**（实测穿过 8.4 m 打到对面墙）。

**⑤ 别把 `Light3D` 算进「场景包围盒」。**
`Light3D` 是 `VisualInstance3D`，它的 `get_aabb()` 返回的是**光照影响范围**
（`omni_range = 14` → 28 m 的立方体）。本喵第一版算进去了，于是小屋的包围盒变成
`x ∈ [−4.2, 23.8]、y ∈ [−10.8, 17.2]`，「不与既有东西相交」那四条断言**集体假红**。
只收 `GeometryInstance3D` 与 `CollisionShape3D`，并且**跳过 `CSGBox3D`** ——
那些是布尔运算的原料（掏空盒比屋子还大、还捅到地下 0.2 m），不是几何本身。

**⑥ 写测试时，带 `await` 的函数忘了 `await` 调用 = 白丢几条断言。**
`_test_walkway()` 里有 `await`（等物理帧），不 `await` 调用它就是个协程：
跑到第一个 `await` 就把控制权交回来，**后面三条检查永远轮不到**，而输出里只是
「少了几行」——极容易看漏。本喵第一版就是这么丢掉三条的（26 项 vs 应有 29 项）。

**⑦ 「我在编辑器里删了几个挡视野的方块，为什么游戏里还有碰撞？」**
2026-10-21 用户原话。查下来**文件里一个节点都没少**（`git diff` 对比：`mesh_hut.tscn`
没动过，`parkour.tscn` 那次保存只多了 `unique_id=`，节点数与 HEAD 逐个对得上），
所以是两种「删了但没真删」之一：

1. **删的是 `MeshInstance3D`，碰撞在隔壁。** 木箱/家具的碰撞是**兄弟节点**
   `Crates/Shape0..2`、`FurnitureBody/DeskShape…`（`StaticBody3D` + `CollisionShape3D`），
   跟网格是两套东西 —— 把网格删了，看不见了，但**撞上去照样被挡住**。
   要整件消失，得连 `CollisionShape3D` 一起删（或者删它们的父 `StaticBody3D`）。
   而屋壳正好相反：它只有一个 `Hut`（`CSGCombiner3D`），网格和碰撞都由那棵 CSG 树生成，
   删任何一个 `CSGBox3D` / `CSGCombiner3D` 子节点，**两边一起变**。
2. **删在「正在运行的游戏」的 Remote 树上。** 那是运行时改动，不写回 `.tscn`，
   F5 一跑全都回来；而且「保存」只对编辑器里**当前场景**生效 —— 改完记得 `Ctrl+S`
   看标题栏的 `*` 消失（或者至少看文件 mtime）。

怎么当场查清楚：`_probe_hut_view.gd` 会把小屋底下**每一个 `CollisionShape3D`** 的世界坐标
和形状尺寸列出来（现在 8 个：木箱 ×3、灯柱、桌/凳/货架、召唤台触发区），
再从门外沿 +X 打一排射线、每 10 cm 一条，打印「哪一层透、哪一层实」。
**没有网格的碰撞体在这种清单里一眼就能看见。**

**⑧ 「编辑器卡在『正在导入或重新导入资产 0%』、标题栏 (未响应)」—— `.sog` 别放进 `res://`**
2026-10-21 本喵干的：把 70.8 MB 的 `shop_raw.sog` 复制进 `splatdata/`（想着"以后要用"）。
`addons/gdgs` 是**导入插件**（`importers/gaussian_import_plugin.gd` 声明支持
`ply / splat / sog`），编辑器一扫到就开解码 —— 实测 **70.8 MB → `.godot/imported/` 里
一个 2.47 GB 的 `.res`**，`.godot` 从 98 MB 涨到 2.4 GB，主线程被占死，进度条停在 0%。
等它写完（约 1 分钟）编辑器会自己活过来，但那个 `.res` 就是用户说的「爆炸显存」的实体。

规矩：**`.sog` / `.ply` / `.splat` 永远放 `res://` 外面** —— 现在在
`C:\Users\WY157\Desktop\GODOT\_arisu_assets\`。要用就走运行时按需加载，
别塞进工程目录让导入器去烘焙。恢复手法（实测不用重启编辑器）：
移走源文件 → 删 `splatdata/xxx.sog.import` 和 `.godot/imported/<hash>.res`，
两者一没，编辑器下一次扫描标题栏就正常了。`.gitignore` 里补了
`/splatdata/*.import`、`/splatdata/*.sog.import` 两行兜底。

### 摆哪儿：先跑探针，别手算

平台只有 40 × 40，上面已经挤着画室609（**斜的**）、两位 Boss、3 根柱子、5 个靶子，
还有一条**不能碰的自检弹道**（玩家(6,−4) → 靶1(6,−10)，§7.3 踩过：猪猪当初摆在
x = 9 就吃掉了它，害得 3 套自检集体变红）。所以先量再摆：

```powershell
& $g --path $p --script res://scripts/_probe_platform_free.gd
```

它打印三样东西：

1. 每个障碍物的世界 AABB（画室那份来自 `content_world_aabb()`，不是猜的）；
2. 平台的 **40 × 40 ASCII 地图**，一格 1 m —— 画室画的是**真旋转矩形**而不是包围盒
   （它的包围盒 23.9 × 27.2 m 比房间自己大一圈，四个角其实是空的）；
3. 「这块 footprint 能放哪些格点」按净距排序的表 + 第二张地图。

判交用的是**分离轴**（旋转矩形 ↔ 轴对齐矩形），不是拿包围盒糊弄。
**以后往平台上摆任何东西，先跑它。**

量出来的结果：`(14, −15.5)` 与最近障碍留 **2.92 m**（Pillar1 的碰撞盒），
离平台东边缘 1.35 m，且完全避开了那条弹道。

> ⚠️ 改小屋位置要同时改**三处**：`game.tscn` 的 `MeshHut` 节点、
> `_verify_mesh_hut.gd` 的 `EXPECT_POS`、`story/设定.md` 场景表里那一行
> （`_verify_story` 会拿表和场景对账）。

### 自检

```powershell
& $g --path $p --script res://scripts/_verify_mesh_hut.gd      # 35 项
```

⚠️ **这一套不要加 `--splat=off`**（和别的套件相反）：第 4 节要和画室609 的**真实**
footprint 对账，而那来自 `content_min/max` —— 不加载泼溅就是零，整节变成空跑。

五节分别是：结构（布尔顺序 + 屋顶射线 + 单一网格资源）、网格纪律、
**门洞能走 / 墙能挡**（真胶囊 shape cast + 反向对照）、不与既有东西打架、
子弹与灯。其中「门能走」那一条用的是抬起来 5 cm 的胶囊 —— 真玩家的胶囊底面正好
贴在地面 y = 0 上，一放上去就和地板接触，`cast_motion()` 会立刻返回 0，
什么都验不出来（坑 ① 里那道 10 cm 的坎就是这条的反向对照，证明它真的量得出来）。

### 性能

47 个节点 / 1 个 `BoxMesh` / 8 个材质 / 2 盏**关着阴影**的 `OmniLight3D`，
帧率上看不出变化 —— 和它对面那两块「277 万 / 615 万点」的泼溅不在一个量级上。
这正是搭它的初衷：**不想再扫一份数据的时候，手工搭一块是可行的。**

---

## 1.14 音效（Kenney CC0 + 静态音效库）

在这之前，**工程里一个音频文件都没有**（`master_volume` 那条设置一直就在，只是没东西可听）。
现在第一批接了**用户选的两组**：武器（枪声 / 换弹两头 / 空仓扣扳机）和界面（按钮 / 开关 / 滑条 / 开关菜单）。

| | |
|---|---|
| 素材 | 13 个 `.ogg`，共 **102.7 KB**，全部来自 Kenney 的三个音频包（Interface Sounds / Sci-fi Sounds / RPG Audio） |
| 许可 | **CC0** —— 所以**故意提交进仓库**，克隆者不用做任何事就有声音（见 `assets/sfx/LICENSE_Kenney_CC0.md`） |
| 库 | `scripts/sfx.gd`：9 个逻辑名 → 候选文件 + 基准音量 + 音高抖动 + 最小间隔 |
| 接线 | `weapon.gd` 三处（开火 / 换弹开始 / 换弹完成 / 空仓）、`settings_menu.gd` 五处（开 / 关 / 按钮 / 开关 / 滑条） |
| 音量 | 直接走**已有的** `master_volume`（设置界面那个滑条，作用在 `Master` 总线上）—— 没有新增设置 |

```
weapon.gd / settings_menu.gd          ← 调用点只写「逻辑名」：Sfx.play("fire")
        │
        └─ scripts/sfx.gd  SPEC 表      ← 逻辑名 → 候选文件 + db + pitch + gap_ms
                │
                └─ assets/sfx/*.ogg     ← 真正的文件（Kenney 原始文件名，便于追溯来源）
```

### 三条刻意的取舍

1. **文件缺失 = 静默。** 加载不到只 `push_warning` 一次并记进 `missing_files()`，
   绝不影响玩法 —— 克隆者删掉整个 `assets/sfx/` 也照样能跑。
2. **暂停时照样响。** 宿主与播放器的 `process_mode` 都是 `ALWAYS`：设置菜单一开
   `get_tree().paused = true`，而那正是 UI 音效最需要响的时候。自检第 5 节拿**真场景**
   验了这条（`世界已暂停（true），ui_open 照样响了`）。
3. **玩家自己的枪走 2D（非定位）。** 枪永远「在耳边」，用 3D 定位反而会随镜头左右漂；
   世界里的声音（命中 / Boss / 脚步，下一批）走 `Sfx.play_at(name, pos)`。

### 加一条新音效 = 两处

1. `.ogg` / `.wav` 丢进 `assets/sfx/`（**保持原始文件名**，来源可查）；
2. `scripts/sfx.gd` 的 `SPEC` 里加一行；然后 `--headless --path . --import`。

**调用点不用改，别的代码也不用改。** 反过来，调用点里写错一个字母会被自检抓出来
（见下面第 2 节）—— 这条是整套音效自检里最值钱的一项：**声音加了没接、或者接的名字
打错了，两种错都不会报错、也不会有声音，自己几乎发现不了。**

### ⚠️ 四个坑（都踩过）

**① 静态函数**绝对不能**叫 `reset_state()` —— 引擎会静默接管。**
这是本工程踩过最阴的一个坑，也是这一节最该记住的一条：

**`Script` / `GDScript` 自带一个原生方法就叫 `reset_state`**（实测
`ClassDB.class_has_method("Script", "reset_state") == true`，而 `Object` 没有）。
而 `class_name Sfx` 的**类名本身就是那个脚本对象** —— 于是 `Sfx.reset_state()`
解析到了**原生方法**上去：自己写的静态函数**一行都不执行，也不报任何错**。
本喵当时在自检里连函数体第一行的 `print` 都看不到，查了三轮才用 `ClassDB` 问出来。
（第 3 节现在把这两条钉成了断言，免得以后有人再起这个名字。）

> 推论：给 `class_name` 脚本的静态函数起名时，要避开的是**`Script` / `GDScript`
> 的原生方法名**，不是 `Object` 的。`play` / `stop_all` / `has` / `names` 这些都没事。

**② `[&"Master"] == ["Master"]` 是 `false`。**
`AudioStreamPlayer.bus` 的类型是 **`StringName`**，而数组的 `==` 不放过元素类型差异。
自检里「播放器都走 Master 总线」那条因此假红过一次 —— 比较前必须 `String(bus)`。

**③ 时长下限别写太严。** Kenney 的 `click_002.ogg` 只有 **10 ms**（就是个「嗒」），
本喵第一版把「合理时长」下限写成 20 ms，把它判成了坏文件。

**④ 别把 `play()` 和 `last_reason()` 塞进同一个表达式。**
实参求值顺序不能想当然，读到的可能是**上一次**调用留下的说明 —— 本喵就因此被一条
假线索带偏了一轮。**先取值、再 `_check()`** 是这里的规矩。

### 自检

```powershell
& $g --path $p --script res://scripts/_verify_sfx.gd -- --splat=off   # 44 项
```

五节：素材与库表（文件都在、能加载、时长正常）、**调用点 ↔ 库表双向对账**、
播放机制（真能响 / 多声不互切 / gap 节流 / 3D 定位 / **暂停时也响**）、
与设置系统的接线（主音量拉 0 真的静音，且**测完改回原值**）、
**真场景里的接线**（菜单开→关、开一枪、走一次换弹，各验「真的响了」）。

⚠️ 要加 `--splat=off`（第 5 节会 instantiate `game.tscn`），
而且**不要用 `--headless`** —— headless 的音频驱动是空的，「真的在播」测不出东西。

### 还没接的（第二批候选，文件都在本地、表也留好了位置）

命中（`impactMetal_light` / `impactWood_medium`）、打爆靶子、Boss 蓄力预警、
玩家受伤、脚步（`footstep_concrete` 走平台 / `footstep_wood` 走进画室609）、
剧情打字机逐字声（`tick_001`）、小屋那块场地的室内嗡鸣。
**加它们只需要往 `SPEC` 里加行 + 在对应事件里加一次 `Sfx.play*()`。**

---

## 1.15 移动手感（调过一轮，有自检守着）

用户报了一组主观问题：「加速度少了 / 机动性差 / 跳的不高 / 速度要快点 /
**为什么往后走不能跑步** / 转向时角色需要更灵活」。
这一节把**主观感受量成数字**（`_verify_move_feel.gd`），顺便防止以后改回去。

### 实测手感一览（`_verify_move_feel.gd` 每次都会打这张表）

| | 现在 | 改之前 |
|---|---|---|
| 跑（**任意方向**，含后退） | **6.80 m/s** | 5.20（**后退只有 2.00**） |
| 走（不按 Shift） | 2.40 m/s | 2.00 |
| 蹲行 | 1.30 m/s | 1.10 |
| 开镜 | 1.90 m/s | 1.60 |
| 静止 → 90% 满速 | **250 ms** | 约 570 ms |
| 松开 → 停住 | 217 ms | 约 300 ms |
| 跳跃峰值 / 滞空 | **1.32 m / 700 ms** | 0.87 m / 560 ms |
| 空中横改（0.2 s 内） | **1.80 m/s** | 0.60 m/s |
| 换向收到 5° 以内 | **100 ms** | 约 240 ms |

### 改了哪四组数（`player.gd` 顶部）

```gdscript
SPEED_WALK 2.0 → 2.4      SPEED_RUN 5.2 → 6.8      SPEED_CROUCH 1.1 → 1.3   SPEED_AIM 1.6 → 1.9
ACCEL_GROUND 12 → 26      ACCEL_AIR 3 → 9          FRICTION 20 → 30
GRAVITY 22 → 20           JUMP_VELOCITY 6.2 → 7.1
TURN_SMOOTH 14 → 24       TURN_SMOOTH_FIRE 26 → 34
```

### ⚠️ 改这组数之前必须知道的四条约束

1. **动画那边只有 `Normal_Idle` / `Move_Ing` 两条循环**：走 / 跑 / 蹲 / 开镜都用
   `Move_Ing`（战斗动画 = 两只手在枪上），快慢只靠 `speed_scale`。
   **不要再按速度去切 `Cafe_Walk`** —— BA 的咖啡厅动画不拿武器（§1.17）。
   （这条以前写的是「`SPEED_WALK` 必须小于 `WALK_THRESHOLD` 2.8」，那个阈值已删。）
2. **改了速度不要跟着改 `CYCLE_SPEED`。** `anim_driver.gd` 的
   `speed_scale = 速度 / CYCLE_SPEED[clip]` 是**按实际位移补脚步**的（防脚底打滑）——
   `CYCLE_SPEED` 是「这条动画按多快的地面速度录的」，不是「想让玩家跑多快」。
   6.8 / 5.2 = 1.31 倍播放，步幅不变，只是踩得更快。
3. 跳跃高度 = `JUMP² / (2 × GRAVITY)`、滞空 = `2 × JUMP / GRAVITY`。
   现在 `7.1² / 40 = 1.26 m`（实测 1.32，多出来的是物理步进的量化）。
4. 转身是**指数逼近**（每帧 `lerp(TURN_SMOOTH × delta)`），不是恒速：
   24 在 60 fps 下每帧走 40%，约 5 帧收到 5° 以内。**帧率无关**（`exp(-speed × T)`），
   所以高刷窗口下手感一致。

### 「往后不能跑步」的真凶

`sprinting` 里原本有一句 **`input.y < 0.1`**，本意是「不许倒着跑」。但
`Input.get_vector(..., "move_forward", "move_back")` 里 **`move_back` 的 `input.y` 是 +1** ——
于是按 `S` 永远拿不到跑速，表现就是「往后走不能跑步」。现在四个方向一视同仁。

> 这一条在 `_verify_move_feel.gd` 里有**专门一条**盯着（而且失败信息里直接写着
> 「以前这里恒为 2.40」），别再把它加回来。

### 转向为什么「更灵活」了：朝向改成跟**输入**走

原来角色朝向跟的是**速度方向**：

```gdscript
elif horiz.length_squared() > 0.25:        # horiz = 当前速度
	_facing_yaw = atan2(horiz.x, horiz.z)
```

速度受加速度限制，换向时要拖小半秒才拐过去 —— 那正是「转向不灵活」的观感。
现在**有输入就立刻朝意图方向**：

```gdscript
elif dir.length_squared() > 0.01:          # dir = 相对相机的输入方向
	_facing_yaw = atan2(dir.x, dir.z)
elif horiz.length_squared() > 0.25:        # 没输入但在滑行：保持朝滑行方向
	_facing_yaw = atan2(horiz.x, horiz.z)
```

第二条 `elif` 不能删：松手后不能回落到相机朝向，否则又会出现 §1.4 那个
「松开移动键后角色自己转回去面对镜头」的老毛病。`_verify_facing.gd` 第 3 节
（「松开后 `facing_yaw` 完全冻结」）守着这件事；`_verify_final` §4
（「跑动时脸朝移动方向」）在稳态下两种写法等价，所以不受影响。

自检里最漂亮的一条是这个**分叉判据**：先朝 −Z 跑满速，再突然换成 +X，
30 ms 后量「朝向离目标多远」与「速度方向离目标多远」——
实测 **32° vs 84°**，证明朝向确实**领先于速度**（若还是跟速度走，两个数会几乎相等）。

### 自检

```powershell
& $g --path $p --script res://scripts/_verify_move_feel.gd -- --splat=off   # 19 项
```

六节：四个方向的稳态速度（都带 Shift）、加速度与刹车、跳跃高度与滞空、
空中机动、转向灵活性、各档位速度的递增关系。

⚠️ 两条纪律（`--script` 里量物理量最容易在这里翻车）：
**等真实时间不等帧数**（真渲染窗口能跑到 1000+ fps），
以及**开局把鼠标设成 `VISIBLE`**（`player._input` 只在 CAPTURED 时吃鼠标移动，
否则跑自检时碰一下鼠标就把视角带歪、把转向测量搞脏）。

---

## 1.16 跑酷路线：12 段 / 99 站 / 84 跳 —— 左右、上下、机关都要用上，第 3 段「同花顺期货通」、第 4 段三条路线「比特币」、第 5~7 段「期权/A股/外汇」、第 8 段「暗网黑市 + 霍德」、第 9~10 段「内存条市场」（天降内存条）+ 全景天空盒

**一句话**：从平台**西边缘**（`x = −20`）跳出去，**12 段 / 99 站 / 84 跳 + 5 段「走过去」
+ 8 处机关跳**，x 跨度 **393.3 m**，高度剖面 `0.00 → +22.20 → +8.00`，
最后落到 393 m 外的悬浮岛（16 × 16 m，台面 `y = +8.00`）—— 那就是「下一个区域」。
文件：`scenes/parkour.tscn`（**按世界坐标写**，不是道具那样带自己的原点）
+ `tools/make_flush_section.py`（第 3 段那 12 根蜡烛是它生成的）
+ `scripts/parkour.gd` + 五个机关脚本（见下面「六处机关」那张表）。

> **v2（4 段 / 33 站 / 206 m）只解决了「往前冲」**：全程同一个方向，一路按 W 就能过。
> v3 把用户那句「**跑酷不是全部往前冲的，还需要左右、上下、特殊交互**」拆成三件事补上：
> **横跳区 + 移动平台**、**第 4 / 6 段绕柱螺旋（上 + 下）**、**机关区四种机关**。
> 第 1~2 段保持 v2 原样（那两段本来就有前后与横移）。
>
> **v4**：用户要「**3D 版同花顺**：跑酷完第二阶段是同花顺跑酷，红绿配色的方块，注意高低起伏，
> 方块需要富有变化」—— 在第 2 段之后插入第 3 段（红绿蜡烛 `K1…K13`），原 3~6 段**整体西移**、
> 站号 +13，段数 6 → 7。插入由 `tools/make_flush_section.py` 负责（`route` / `segments` /
> 机关清单 / 后面四段的路标一起改）。
>
> **v5（本轮）**：用户接着说「三阶段同花顺其实是**同花顺期货通**：究极蓝色方块 = 强制平仓，
> 地形更复杂，不是一直往前而是**四面八方的红绿块**，方块会**上下 / 左右移动**，还有**布朗运动**，
> 还要有**薛定谔的方块**（踩上去之前不知道颜色）」—— 于是把第 3 段整个重排：
> **13 块散在 z −11 ~ −3、台面 2.00 → 6.80 → 2.00**，中间两条「直跳过不去」的裂缝交给
> **升降台 / 平移台**，另加**布朗块**、**3 个究极蓝块（强制平仓 + 负债 HUD）**、
> **3 块薛定谔**。见下面「第 3 段」那节。

| 段 | 主题 | 站号 | 站数 | 跳距合计 |
|---|---|---|---|---|
| 1 | 起跳・极限跳 | 0–8（`Launch` … `C1`） | 9 | 30.8 m |
| 2 | 独木桥・绕角・台阶链 | 9–19（`B1` … `C2`） | 11 | 30.1 m |
| 3 | **同花顺期货通**（13 块 + 4 个机制） | 20–32（`K1` … `K13`） | 13 | 43.9 m |
| 4 | **横跳区・移动平台**（左右） | 33–40（`X1` … `C3`） | 8 | 27.2 m |
| 5 | **绕柱螺旋塔**（上下） | 41–48（`W1` … `C4`） | 8 | 6.9 m |
| 6 | **机关区**（特殊交互） | 49–61（`E1` … `C5`） | 13 | 38.2 m |
| 7 | **螺旋下降・竖井 → 终点岛**（上下） | 62–71（`R1` … `Island`） | 10 | 43.2 m |

```
段1 跑道10m → P1..P7 → C1 ║ 段2 B1 → 独木桥(断开) → 绕角 → 台阶链 → T1..T6 → C2
                              ↑ 极限跳 ×2                        ↑ neo ×2 / 每级 +0.40
║ 段3 K1 → K2 → 中阳 → 十字星 → 大阳 →〔升降台〕→ 一字板(峰 6.20) → 薛定谔 →〔平移台〕→ 大阴
      → 薛定谔 →〔布朗块〕→ 大阴 → 长下影 → 薛定谔 → 收盘 → X1
        ↑ 四面散开（z −11 ~ −3）、台面 2.00 → 6.80 → 2.00；蓝块 = 强制平仓（板沿外 2.2 m）
║ 段4 X1⇄X2⇄X3⇄X4⇄X5（z 向「之」字，每跳左右交替 3.0 m）→ MoverA → F1 → MoverB → F2 → C3
        ↑ 窄板 2.2×1.6                                  ↑ 两座移动平台摆渡 5.1 m 缺口
║ 段5 W1 → W2 → W3 → W4 → W5 → W6 → W7 → C4   绕柱每站 90°、每级 +0.80（绕一周 +3.20）
║ 段6 E1 → Q1 弹跳 → H1(+4.40) → V1..V4 消失方块 → L1 → U1 气流(+5.00) → U2 → Q2 弹跳
      → H2(+4.40) → 传送门(跨 12 m) → C5
║ 段7 R1..R5（绕柱螺旋每级 −1.40）→ J1..J4（竖井，开口错开 3.2 m）→ 终点岛(+8.00)
```

除了横跳 / 螺旋 / 竖井 / 机关，v2 那七个 Minecraft 套路照旧留在段 1~2：
**4 格极限跳** ×2、**0.80 m 独木桥中间断开**、**绕角 neo** ×2（西 → 北 → 西）、
**单块台阶链** ×4（每级 +0.40）。

### 第 3 段「同花顺期货通」：13 块四面散开 + 四个「期货」机制

用户原话两段，第二段才是真正的需求：

> 「**3D 版的同花顺**，跑酷完第二阶段是同花顺跑酷，红绿配色的方块，注意高低起伏，方块富有变化。」
>
> 「三阶段同花顺其实是：**同花顺期货通**，出现**究极蓝色方块**，地形更加复杂，不是一直往前，
> 而是**四面八方的红绿块**，突然出现的蓝块则是**强制平仓**，不仅本金全部打水漂，还会背上巨额债务。
> 方块会**上下移动**，有的甚至会**左右移动**，还有**布朗运动**，同时还会出现**薛定谔的方块**，
> 在你踩上去之前，不知道是什么颜色。」

于是第 3 段从「一条直线上的 12 根蜡烛」改成「一块交易大厅」：

| 机制 | 实现 | 实测 |
|---|---|---|
| **四面八方的红绿块** | 13 块散在 x −143~−221 / **z −11 ~ −3** / 台面 **2.00 → 6.80 → 2.00**；仍守红涨绿跌 | 台面起伏 **4.80 m**、最大抬升 +0.80、最大落差 −1.00 |
| **上下移动** | `ParkourDrift`（LIFT）：`K5 →〔升降台〕→ K6`，台面 4.60 → 6.20 | 站上去不动被抬 **+1.60 m**，落到 K6（自检 5c PASS） |
| **左右移动** | SLIDE：`K7 →〔平移台〕→ K8`，z −6.2 → −10.2 | 横渡 **2.10 m**，站上去不动到对岸 |
| **布朗运动** | BROWNIAN：在半径 2.2 m 的盒子里随机游走，1.1 s 换一个目标 | 2.6 s 走 1.83 m、离出生点最远 1.80 m（不许跑飞） |
| **究极蓝色方块 = 强制平仓** | 3 块，每 9 s 一轮：**2 s 半透明预警 → 3 s 实体**，实体时碰到就爆仓 | 本金归零、**负债 +529 万**、屏幕白闪、**送回复活点**（1.2 s 冷却只扣一次），0.9 s 后重新开仓 |
| **薛定谔的方块** | 3 块带 `metadata/schrodinger`：踩之前是**灰紫**，第一次踩到才坍缩成红（阳线）/ 绿（阴线） | 坍缩一次、结果必是红或绿、牌子上写真实涨跌幅（实测「−3.39%」） |
| **保证金真结算** | 每块 K 线**第一次**踩上去，就按牌子上那个涨跌幅乘一次保证金（`+2.31% ⇒ ×1.0231`）；薛定谔先坍缩再结算 | 实测 `K7 −3.39%`：**¥1000 → ¥966 万**（自检 5c 断言「牌子写多少、钱就掉多少」） |

**13 块板**（间距 / 抬升 / 余量都由生成器算，`--dry-run` 会打这张表）：

| 站 | 形态 | 台面 | z | 进深 × 宽 | 抬升 | 间距 | 余量 |
|---|---|---|---|---|---|---|---|
| `K1` | 开盘十字星 | 2.00 | −4.90 | 3.60 × 3.80 | 0.00 | 3.25 | 1.84 |
| `K2` | 小阳线 | 2.60 | −8.20 | 3.00 × 3.20 | +0.60 | 2.70 | 1.69 |
| `K3` | 中阳线 | 3.30 | −3.90 | 3.00 × 3.00 | +0.70 | 2.16 | 2.08 |
| `K4` | 十字星（长影） | 3.90 | −9.20 | 2.60 × 2.60 | +0.60 | 2.66 | 1.73 |
| `K5` | 大阳线 | 4.60 | −4.90 | 3.20 × 3.00 | +0.70 | 2.05 | 2.19 |
| `K6` | 一字板（涨停留） | 6.20 | −8.40 | 4.00 × 2.00 | **+1.60** | **6.08** | **渡船** |
| `K7` | 薛定谔・十字星 | 6.80 | −6.20 | 2.80 × 2.80 | +0.60 | 2.80 | 1.59 |
| `K8` | 大阴线 | 6.20 | −10.20 | 3.40 × 3.20 | −0.60 | **6.28** | **渡船** |
| `K9` | 薛定谔 | 5.40 | −5.90 | 3.20 × 3.00 | −0.80 | 3.70 | 2.10 |
| `K10` | 大阴线 | 4.60 | −10.20 | 3.00 × 2.60 | −0.80 | 3.90 | 1.90 |
| `K11` | 阴线・长下影 | 3.60 | −6.30 | 3.20 × 3.00 | −1.00 | 3.96 | 2.00 |
| `K12` | 薛定谔・锤头 | 2.60 | −9.50 | 2.80 × 2.80 | −1.00 | 4.31 | 1.64 |
| `K13` | 收盘阴线 | 2.00 | −4.60 | 3.20 × 3.40 | −0.60 | 3.33 | 2.31 |
| `X1` | （接回原线） | 2.00 | −1.70 | 3.70 × 3.70 | 0.00 | 3.50 | 1.59 |

- **84 跳**：余量 **0.47 ~ 2.31 m**，常规跳全部 ≥ 0.80；紧张区（0.80~0.90）**9/84 = 11% ≤ 1/4**
- **8 处机关跳**：6 处老机关 + 升降台 `K6` + 平移台 `K8`（`special_hops`）
- 两条渡船裂缝 **6.08 / 6.28 m > 射程**（自检 5c 直接断言「直跳过不去」，绕不过去）

**账户**：保证金从 **1000 万** 起；踩板按涨跌幅结算（一块只结一次，免得来回走刷钱）；
强平 → 保证金归零、负债累加（120 ~ 980 万），**0.9 s 后重新开仓**（负债不清，越滚越大）；
保证金被跌幅吃到 ≤ 0 也会触发强平（和蓝块同一条路）。HUD 两行：
`保证金 ¥1121 万　负债 ¥0 万　强平 0 次` / `最近结算：K9 +3.49%　+38 万`。

> ⚠️ **蓝块不能吊在板心正上方**：第一版就是那么放的，结果「站着不动每 9 秒必死一次」，
> 跑酷变成了等红灯 —— 而且自检里 K9→K10、K11→K12 的真输入回放全红（人被平仓送走了）。
> 现在放在**板沿外 2.2 m**：站板心安全，落偏到板边才被逮到。
>
> ⚠️ **布朗块不能浮在跳跃弧线正上方**：K9→K10 的跳跃顶点 6.66 m，它原来吊在 6.6 m，
> 一跳就撞到它底面掉下去。现在和板面齐平、往南让开 3.2 m。
>
> ⚠️ **1.20 m 的「一字板」当不了跳板**：它是升降台的落点，下一跳要从它上面起跑，
> 而 z 只有 1.2 m ⇒ `_exit_dist` 判定「没有助跑距离」，连续通关卡在 K6→K7。
> 加宽到 **2.00 m**（仍是全场最窄），并把 K7 从 z −3.9 挪到 −6.2，让下一跳变成「往前跳」。

> **插一段要动六处**：`route`（插 13 项）、`segments`（6 → 7，`X1` 那段起点 20 → 33）、
> `seg_names`（插「同花顺期货通」）、`special_hops` / `short_hops`（站号 ≥ 20 的全部 +13，
> 渡船落点也算机关跳）、后面四段那 4 块「第 N 段 · 终点」路标、以及**原 3~6 段 49 个节点
> 整体西移 ~85 m**（含移动平台的 `point_a` / `point_b`）。任何一处漏掉都是**静默**的。
> 生成器**可重入**：再跑一次 Δ = 0，不会二次平移。

### 六处机关（四种交互，全部「踩上去就生效」）

⚠️ **没有改 `player.gd`、没有加输入键** —— 四种机关都是**被动式**：从外面写玩家的
`velocity` / `global_position`。之所以成立，是因为 `player.gd:253` 的重力
**只在离地时**扣：

```gdscript
if not is_on_floor():
    velocity.y -= GRAVITY * delta
elif Input.is_action_just_pressed("jump"):
    velocity.y = JUMP_VELOCITY
```

落地状态下外界写进去的 `velocity.y` 会原样留到 `move_and_slide()`，下一帧就离地了。

| 机关 | 脚本 | 实测 |
|---|---|---|
| **弹跳板** ×2 | `parkour_bounce.gd`（`Area3D`） | `velocity.y = 13.5` ⇒ 峰值 **+4.56 m**，落进 +4.40 m 高台 |
| **消失方块** ×4 | `parkour_vanisher.gd`（`StaticBody3D` + `Trigger` 子 `Area3D`） | 踩上 **567 ms** 撤碰撞（配置 600）、**2252 ms** 回来（配置 2500） |
| **上升气流** ×1 | `parkour_updraft.gd`（`Area3D`） | +30 m/s²、封顶 8 ⇒ 托到 **+6.70 m**，从 +5.00 的出口台出来 |
| **传送门** ×1 对 | `parkour_portal.gd`（`Area3D` ×2） | 跨 **13.20 m**；计数器 = 1（防乒乓生效） |
| **移动平台** ×2 | `parkour_mover.gd`（`AnimatableBody3D`） | 单程 **5.10 m / 1.8 m/s**、端点停 **1.2 s**；人**站着不动**被带走（相对位移 0.00 m） |
| **升降台 / 平移台** ×2 | `parkour_drift.gd`（`AnimatableBody3D`，LIFT / SLIDE） | 抬升 **+1.60 m** / 横渡 **2.10 m**，端点停 1.5 s；人不动被送达（自检 5c） |
| **布朗块** ×1 | `parkour_drift.gd`（BROWNIAN） | 2.2 m 半径随机游走、1.1 s 换目标；2.6 s 实测走 1.83 m |
| **究极蓝块（强制平仓）** ×3 | `parkour_futures.gd` | 9 s 一轮：**2 s 预警 → 3 s 实体**；碰到 → 本金归零 + 负债 +529 万 + 送回检查点 |
| **薛定谔块** ×3 | `parkour_futures.gd` | 踩之前灰紫，第一次踩到坍缩成红/绿（各一半）+ 写真实涨跌幅 |

四条**必须这么写**的理由（都踩过）：

1. **弹跳高度是 `v² / (2 × 20)`** —— 玩家重力是 **20** 不是 9.8。随手写的 11.5 只到
   3.31 m，够不着 4.5 m 的高台；要 +4.5 m 得 `√(2 × 20 × 4.5) = 13.42`（这里取 13.5）。
   `peak_height()` 直接拿 `Player.GRAVITY` 算，不把 20 抄第二遍。
   另外触发条件加了 `velocity.y <= 0.2`：**只有正在下落 / 站着**才弹 —— 不然从侧面
   蹭进区域（横跳擦边）也会被弹飞。
2. **移动平台必须是 `AnimatableBody3D` + `sync_to_physics = true`**：玩家走的是
   `move_and_slide()`，只有它才会被 Godot 的移动平台机制认账（`platform_on_leave`
   默认 `ADD_VELOCITY`），用 `StaticBody3D` 自己推位置是推不动的。平台在端点还要
   **压住两岸的边**（重叠 ~0.3 m）—— 只留一条缝的话 `CharacterBody3D` 不会迈那一步。
   端点停 **1.2 s**（原 0.8 s）：0.8 s 时人还没走两步平台就**开始往回开**，走路 2.4 m/s
   对平台 1.8 m/s 只净剩 0.6 m/s，600 ms 只挪 0.36 m —— 自检的「连续通关」就是卡在
   `F2` 那一站（离对岸差 0.11 m）。改 1.2 s 后 71 站一口气能过（除既有的 `R3`）。
3. **传送门要两道保险**：落点偏移（放在目标门触发盒**外面**）+ **两台门共用的 0.6 s
   冷却**。少一道就变乒乓球（传过去那一帧人还在盒子里，下一帧又被送回来）。
   传送只清**竖直**速度、保留水平速度，手感才连贯。
4. **消失方块改碰撞走 `set_deferred("disabled", true)`**：物理回调里同步改形状状态
   会警告 + 丢帧；网格 `visible` 一起切。

### 设计依据：这一跳到底跳不跳得过去

跑酷是**唯一一种「几何算对了也未必能过」**的东西，所以这一节的每个数都是量的
（`_verify_parkour.gd` 每次都会重量一遍，在空域里二分法试跳）：

| 量 | 实测 | 解析 | 说明 |
|---|---|---|---|
| 平跳最远 | **5.09 m** | 4.83 m | `跑速 × 2v/g`；实测多 5%（起跳点能站到边缘外、离地后还在加速） |
| 抬升 0.80 m 最远 | **4.23 m** | 3.87 m | 抬升吃掉射程，这是「上坡跳」便宜不了的原因 |
| 落差 1.00 m 最远 | —— | 5.65 m | 往下跳能跳得**更远**，所以下降链给到 5.45 ~ 5.60 m |
| 标定系数 `k` | **1.055** | —— | 实测 / 解析；每跳的「实测余量」= 解析射程 × k − 必须跨 |
| 挂边容忍 | **+0.20 ~ +0.30 m** | +0.30 m | 见下面那条「几何定死」的注释 |
| 0.80 m 独木桥上，人能偏多少 | **中心 ±0.60 m** | —— | 桥半宽 0.40 + 挂边；所以「窄」其实比看上去宽容 |

84 跳的完整表（必须跨 / 抬升 / 解析 / 实测 / 余量 / 入板深度 / 落点）由
`_probe_parkour.gd` 每次都打一遍，**并把「任一跳余量 < 门槛」做成退出码 1 的设计闸门**
（常规 0.80、塔内短跳 0.40、入板判据含 0.30 m 挂边容忍 —— 和 `_verify_parkour.gd` 同一套）。
汇总（84 跳 + 5 处「走过去」+ 9 处机关跳）：

| | 值 |
|---|---|
| 实测余量范围 | **0.47 ~ 2.31 m**（常规跳 ≥ 0.80、螺旋塔短跳 ≥ 0.40；最大那 2.31 是 `K13→X1`） |
| 落在紧张区间 0.80 ~ 0.90 的 | **9/58 = 16% ≤ 1/4**（只数「勉强够」的；低于门槛的塔内短跳另算） |
| 最难三跳 | 塔内短跳 `W5→W6` / `W1→W2` / `W4→W5`：缝隙 0.99 m / +0.80 / **0.47**（短跳门槛 0.40） |
| 常规最紧 | `P1→P2` **0.84**、`C5→R1` **0.84**、`J4→Island` **0.83** |
| 期货通最紧 | `K7→X1` 线里最紧的是 `K7` **1.59**；两条渡船裂缝 6.08 / 6.28 m（直跳过不去） |
| 最大抬升 / 最大落差 | 跳跃 +0.80 m（`K5→K6`）、机关 +5.00 m / 落差 −1.60 m |

> 剩下那 23 跳是刻意留的「喘息跳」：一路贴脸是没法玩的，难度得**有起伏**。
> v1 是「每一跳都留 1.09 m 以上」，所以整条线只是长、不难。

> ⚠️ **螺旋塔每站转 90°，不是 45°** —— 原因是**净空**而不是射程：
> 45° 一步的水平位移只有 `2R·sin22.5° = 0.77R`，板在 x 上的投影会重叠；而两级只差
> 0.80 m 高、玩家碰撞身高 1.5 m ⇒ 站在下一级会被上一级的板挡住头。90°/站的位移是
> (±2.35, ±2.35)，2.35 m 的板之间还留 **0.99 m** 缝（胶囊半径 0.30，够钻过去）。
>
> ⚠️ **2026-10-17 的血案：塔曾经被扩成 11 跳 / 3 圈，每级只 +0.50**。于是每 4 级
> 又叠回同一个 xz，层间只有 `2.05 − 0.50 = 1.55 m` 净空 —— 玩家 1.5 m 身高只剩 5 cm，
> 一起跳就撞到上一块板的底面，`velocity.y` 被 `move_and_slide()` 清零，**物理上根本跳不了**。
> 现场日志（`user://logs/godot2026-10-17T10.34.14.log`）里塔内 8 次摔落、每跳都要重试，
> 根因就是这个，不是手残。现在退回 **7 跳 / 8 站**：4 级 = 3.20 m 高差，板厚从 0.50 压到
> **0.30**（节点 y +0.10，台面高度不变）⇒ 净空 **2.90 m**，大于跳跃最高头顶
> `1.50 + 1.26 = 2.76 m`。**以后改塔先算这条净空，再算射程。**
>
> 塔的起跳方式：弦长 4.31 m、缝隙 0.99 m，`air_hop_reach(+0.80) = 1.46 m` —— 站定、
> 瞄下一块板中心、起跳后按住 W 就能落进板里；想全速冲过去也可以，但落地余量只剩
> 0.4 m 左右，连续 90° 转弯时会因为横向惯性擦边，**站稳再跳最稳**。

> 「余量」的算法：**实测标定一个系数 `k = 平跳实测 / 平跳解析 ≈ 1.055`**，
> 任意抬升的预期射程 = `解析射程 × k`，再减掉「必须跨过的距离」。
> 只要两次标定（平跳 + 一次抬升）就能把每一跳都管住 —— 自检第 3 节就是这么算的，
> 它同时会核对 `抬升 0.80` 的实测值与模型值对不对得上（要求 ≤ 0.45 m）。
> 而**真的跳给看**是第 4 节：每一跳都拿真输入跑一遍，还比对解析落点。

> ⚠️ **改了 `player.gd` 的 `SPEED_RUN` / `JUMP_VELOCITY` / `GRAVITY`，必须重跑
> `_verify_parkour.gd`。** 第 3 节会先「空域二分法量出实测能力」，再拿它去核对
> 每一跳 —— 余量掉到 0.40 m 以下就红。这条线的难度是**绑定在移动手感上的**，
> §1.15 那次提速（5.2 → 6.8 m/s）如果晚做，这条路线就得整体重排。

### 三条物理结论（跑酷直接吃它们）

1. **挂边容忍是几何定死的 = 胶囊半径。** `floor_max_angle` 45°、
   胶囊半径 0.30 ⇒ 球心站到面外 `0.30 × tan45° = 0.30 m` 时接触法线正好 45°，
   再远一毫米就不算「地面」了。实测 **+0.20 ~ +0.30**：轻放能到 0.30，
   从 2.5 m 高摔下来只有 0.20（临界点上跟落地那一下的动能有关）。
   **所以落脚板的有效面积比它看上去大一圈**（每边 +0.2~0.3 m）。
2. **`CharacterBody3D` 不会上台阶**（§1.13 那条）。所以：
   - 跑道/传送台**一律不能有台唇** —— 跑道就是画在地上的标记板，**故意没有碰撞**
     （2.5 cm 的坎就够把人挡在外面）；传送台是 10 cm 厚的**发光贴面**，同样没有碰撞。
   - 每一块落脚板的碰撞形状都用**同一个 1×1×1 的 `BoxShape3D` + 节点的 `scale`**
     拉出来（实测可行：正中和内沿都精确站在台面 `+0.000`）。好处是「一块板多大」
     只有 `scale` 这一处真相，网格和碰撞不可能走散（自检第 1 节逐个核对两者 AABB）。
3. **跳跃高度 1.26 m 是硬顶。** 所以全程单跳抬升都压在 **+0.80 m 以下**，
   而且抬升越大给的间距越短（
   `+0.80 → 3.87 m`、`+0.50 → 4.29 m`、`0 → 4.83 m`、`−1.00 → 5.65 m`）。

### 摔下去怎么办：回**最近踩过的落脚点** + 计时 + 传送台 + **重进回初始位置**

整条线先上坡（0 → +22.20）再下坡（→ +8.00），中段回头跳不回去。所以：

- `parkour.gd` 把「掉出路线」的兜底线从 `game.gd` 的 `y < −60` **抬到 `y < −12`**，
  并把人送回**最近踩过的那一站**。没有这一步，每摔一次都要从出生点重新跑 300 m
  （穿过画室、绕过两位 Boss），跑酷地图根本没法玩。
- ⚠️ 复活点曾经是「本段起点」，用户玩过之后反馈**太难**（摔一次要重跑整段，最长 45 m），
  所以改回「最近踩过的落脚点」。段起点（`segments = [0, 9, 20, 28, 36, 49]`，
  即 `Launch` / `B1` / `X1` / `W1` / `E1` / `R1`）现在只是**视觉地标**（4 m 休息台 +
  5 m 信号桅杆），不再是复活点。
- **进度会落盘**（`user://parkour_run.cfg`，每推进一站写一次），但 **启动时默认不恢复**：
  `Parkour.resume_on_start = false` ⇒ 重进游戏 / 退出再进都从 `game.tscn` 的初始出生点
  开始，不会被传送到上次的塔或机关上。想做「继续游戏」把 `resume_on_start` 勾上即可
  （数据一直都在）。
- **计时段内用时 + 最好成绩**：离开起跳跑道开始计时、撞到终点岛停表，
  best 写 `user://parkour_best.cfg`（`ConfigFile`）；踩传送台回平台一起清空。
  **画面上不显示**：原来那套 `Parkour/ParkourHUD`（`CanvasLayer` + `TIME/BEST` 与
  `SEG n/7` 两个 `Label`）按用户 2026-10-18 的要求**整块删掉了**
  ——「还有这些 ui 太挡视线了不需要」。成绩只留在 `elapsed_seconds()` /
  `best_seconds()` 这两个接口上，自检和探针读它们。
- **解除武装的条件是「站在主平台上、且脚下不是路线上的落脚点」** —— 否则一个
  只是在平台边上失足的路人会被凭空塞到跑酷中段、计时器也跟着乱跳。回到主平台只停表，
  **检查点保留**（用户要的「进度不丢」）。
- 岛上那台**「传送台：回平台」**不是装饰：检查点会把人留在第 4 段，
  没有它玩家到了终点就**再也回不来**（16 × 16 m 的孤岛，四周是真的真空）。
- 崩线之外还有 `game.gd` 的老兜底：不在跑酷里摔下去，照样送出生点。

### 怎么跑 / 怎么验

```powershell
python tools/make_flush_section.py                                          # 重新生成第 3 段那 12 根蜡烛（打印余量表；可重入）
& $g --path $p --script res://scripts/_probe_parkour.gd        -- --splat=off  # 段总览 + 84 跳余量表 + 紧张区统计（退出码 = 设计闸门）
& $g --path $p --script res://scripts/_verify_parkour.gd       -- --splat=off  # 161 项 / 约 3.3 min，含真输入逐跳回放 + 期货通四机制
& $g --path $p --script res://scripts/_probe_tower_chain.gd    -- --splat=off  # 螺旋塔专项：7 跳站定跳逐跳验收
& $g --path $p --script res://scripts/_probe_start_pos.gd      -- --splat=off  # 存档专项：重进必须回初始点（checkpoint = −1）
& $g --path $p --script res://scripts/_probe_parkour_shot.gd   -- --splat=off  # 机位图 → _arisu_captures/_parkour/
```

`_verify_parkour.gd` 七节：结构（网格↔碰撞 AABB 一致、0.05 网格、碰撞层）、
胶囊与台面（挂边 / 独木桥，真物理量）、**实测跳跃能力（二分法）+ 逐跳余量核对**、
逐跳回放（真输入真物理，第 3 段起**全跑**，塔内 7 跳全过，每跳还比对「解析预测落点 vs
实际落点」）、反例（不按跳过不去、**各段验一次「掉下去回最近踩过的站」**、
计时器、传送台）、与平台既有东西不打架、终点区域。

其中最有说服力的一条是**连续通关**：不重置、不松键，从跑道一路打到岛上。
2026-10-18 这一轮它已经**完整穿过同花顺期货通（K1 → … → K13，含升降台 / 平移台）、
两座移动平台、螺旋塔、整个机关区**，进到第 12 段的螺旋下降，最后仍在**既有的 `R3` 处红**
（下降段的老问题，本轮没碰；那 4 跳的解析余量 1.72 ~ 1.93 m，不是射程不够）。
塔专项 `_probe_tower_chain.gd` 是 **7/7 全过**，存档专项 `_probe_start_pos.gd` 是 **PASS**。
**329 条断言里 327 条绿，红的那 3 条全是这一个 `R3` 的下游**（连续通关 / 到终点 / 计时器收尾）。
2026-10-20 晚这一轮又追加 13 条（房顶碰撞 + 台阶、屋檐下收不到 5090、站屋顶才提示、
牢笼 66 根、镜头锁定、天降红圈 / 40 伤害 / 击退峰值、倒下后牢笼解除、不复活、爱丽丝 250），
全绿 —— 其中「击退」那条第一版站爆心测，人被压进倭瓜的碰撞体里速度被吃成 0（假红），
现在改成站圈内 2.4 m 处量峰值。
2026-10-20 这一轮新增 19 条（`§1b` 的 `LaunchMark` 删除 / `§5h` 的频率轴、台边可捡、
不补货、4 个价格锚点、房顶 5090、F 两次确认、牢笼、倭瓜优香、结算台），全绿；`§5g` 那条「离开范围就停雨」的时序 flake 也修了（先等在飞的落点圈
落地再采样）。同一天按「外汇长一点点、暗网短一点点」把外汇 4 → 5 块、暗网 10 → 9 块
（`FX5` 新块、`DK10` 删掉），总站数仍是 99、X1 之后 Δ=0，连续通关照样跑到 `R3` 才停。
2026-10-19 这一轮新增 36 条，三节全绿（`§1b` 跑酷准备区 / `§5f` 霍德 / `§5g` 内存条市场）：
- `§5f`（霍德延迟加载 / 血条 ×3 / 死后收条 / 删掉段名下的说明牌）：开场没有
  `Route/DarkBoss` → 闸门东边 6 m 仍不加载 → 跨过闸门才生成（2200 血、名字「霍德」、
  HUD 补一条）→ 四个技能轮着放 → **没打完会追到内存条市场（96.8 → 88.4 m）** →
  打死后血条收起、1.5 s 不复活。
- `§5g`（内存条市场）：天空盒是 4096×2048 全景、`fog_sky_affect = 0`；`RamMarket`
  121 根装饰条 + 2 个 MultiMesh；范围内 2.2 s 内真的掉内存条；强制砸中掉血
  100 → 90；走出范围立刻停雨。
- 同一天再加三节（`§1c` 小屋召唤台 / `§1d` 稳定基金+体育彩票 / `§5f` 霍德消失），
  见 §1.16.0a / §1.16.0b 与 §1.16.3。

> ⚠️ 合成按键（`Input.action_press`）在 headless 里偶尔不会被
> `is_action_just_pressed` 看到；塔专项用 `player._jump_at` 触发跳跃缓冲，
> 走的是**同一套** `_physics_process` / 重力 / `move_and_slide`，只绕开按键相位。
> 真人键盘没有这个问题（跳跃缓冲本来就是为「快按一下」加的）。

### 本轮踩的坑（都留了断言或注释）

1. **新建 `class_name` 要先用编辑器扫一次。** `--script` 是拿
   `.godot/global_script_class_cache.cfg` 认全局类名的，新写的
   `parkour.gd` 不在里面 —— 探针直接 `Could not find type "Parkour"`。
   跑一次 `godot --path <工程> --headless --editor --quit` 就登记上了。
2. **绕角跳必须每帧朝目标转向**（`_run_hop(..., steer=true)`）。
   固定一个对角方向只够过「单独测那一跳」的场合；连续跑的时候人是**边飞边转**的，
   不转向就会从板边擦过去。
3. **小板（1.6 m）放不下 1.6 m 的助跑。** 下降链那几块 1.6 m 的石头，
   按「从上一跳冲进来的速度起步」算才对 —— 真实玩法就是这样（人是带着速度落下来的），
   硬按「从板心静止起跑」会得出「跳不过去」的假结论。
4. **计时 HUD 最后是整块删掉的**（2026-10-18，用户：「还有这些 ui 太挡视线了不需要」）。
   它最初摆在左上角 `(24,20)–(368,112)`，正好压在血量面板（`hud.gd` 的
   `HP_PANEL_POS` / `HP_PANEL_SIZE`）上，而 `Parkour` 在 `game.tscn` 里排在 `HUD`
   **前面** —— 两个 `CanvasLayer` 同为 layer 1 时按树序画，计时文字被整个挡掉。
   之后挪到右上角、用 `get_global_rect()` 比矩形验过不重叠（`cb25aa0`），
   但用户还是嫌它挡视线，于是**连节点带 `_update_hud()` / `_process()` 一起删了**。
   自检第 1 节现在反过来断言 `ParkourHUD` **不存在**；专项探针 `_probe_parkour_hud.gd`
   随之下线。
5. **自检会真跑完一次全程**，于是它会写 `user://parkour_best.cfg`。
   这一套在跑前备份、`_quit()` 里原样还回去 —— 否则每跑一次自检就把玩家的
   真实最好成绩覆盖掉。
6. （v1 留下的两条仍然有效）挂边探针不能拿「紧贴着同高窄梁的那条边」测（人其实是
   站在梁上，量出来 +0.40 m、比几何极限还大）；布尔量兼作状态标志会把整段逻辑吃掉
   （v1 的「走过去」那一站第一版压根没跑）。
7. ⚠️⚠️ **`await` 的协程里抛运行时错误 = 那一节静默不跑，而汇总照样全绿。**
   v3 的「连续通关 59 站一口气」就是这么没的：`route[idx].get_script().resource_path`
   碰到**没有脚本的普通板**（移动平台的两个落点 F2 / C3）返回 null，`.resource_path`
   当场抛 `SCRIPT ERROR`，协程直接死掉 ⇒ 那一节**一条断言都没记**，
   `133 项 0 失败` 看着完美，只有汇总里 `连续通关用时 0.00 s` 露了馅。
   现在收尾会核对**每一节的「真的跑到了」章** + **断言总数 ≥ 130**。
   本喵修掉这个错之后，那条断言**立刻变红**（`X3→X4 没跑到边缘`），
   顺带暴露出横跳区的小板（2.2 × 1.6 m）转不了向 —— 这是 v3 唯一一条硬证据，
   绿了才算数。**凡是要「跑一长串流程」的自检节，都要盖一个章：运行时错误不是 FAIL。**

### 1.16.0 跑酷准备区：踏进去，同伴原地待命（2026-10-19；2026-10-20 扩到 14×8）

用户原话：「现在跑酷第一段前，设置跑酷准备区，一旦进入，同伴就原地待命，爱丽丝单枪
匹马前去」。
2026-10-20 又补了三句：「跑酷准备区短了，要延伸到……」「召回所有人后再次跑酷，
准备区用不了了」「准备区没有覆盖到边缘，边缘有一小块多余的黄色条要去掉不然会
z-fighting」。

- 位置：第 1 段跑道 `Launch`（x −20 ~ −10 / z 2.5 ~ 5.5）上，
  `(-13, 0, 4)` 一块 **14 × 8 m 的金色垫子**（x **−20** ~ −6、z 0 ~ 8）——
  **整条 10 m 跑道 + 西端那 1 m 都在垫子里**，从屋子那边绕过来、从侧面插进跑道、
  甚至站在起跑线最西头都躲不开。
  四角 1 m 矮柱 + 一块**永远面向镜头的悬浮牌**（「跑酷准备区」/「同伴在此待命 ·
  爱丽丝单枪匹马」）。
  > 2026-10-19 第一版只有 **6 × 4 m**（x −12 ~ −6），只盖住跑道东口；从北/南绕过来
  > 的人一脚都踩不到，同伴就一路跟到跑道上（用户反馈）。
  > 牌子也从「平铺在地上的字」换成了 billboard：Label3D 平铺要自己算欧拉角，
  > A~F 六种都试过，从玩家那边看总是镜像/倒着（对照图在 `_arisu_captures/_label/`）。
- **删掉 `LaunchMark`**（2026-10-20）：跑道最西端原来压着一条 0.6 × 3 m 的金条，
  顶面 y = 0.025 和跑道**完全共面** —— 就是用户说的「边缘一小块多余的黄色条，会
  z-fighting」。它压在 x −19.7 ~ −19.4，正好在旧垫子（从 −19 起）之外，所以看着像
  「准备区没盖住的一条边」。现在节点删了，垫子也延到 −20 把它原来那块盖住。
- 触发：`Area3D`（`scripts/parkour_ready_zone.gd`，`collision_layer = 0`、
  `collision_mask = 1`），只认玩家，垫子本身**没有碰撞**。
- **可以反复触发**（2026-10-20）：以前 `_fired` 一旦置真就永远不再响 —— 去小屋把
  同伴**召回**之后再跑，垫子已经死了。现在**离开垫子 + 0.4 s 冷却**就重新武装。
- **兜底**：踩上第 1 站 `Launch` 本身也算进准备区（`game.gd` 接
  `Parkour.checkpoint_reached(0)`）—— 从跑道西头倒着走回来也不会漏。
- 触发后 `game.gd` 给每名 `Companion` 调 `set_standby(true)`：
  - 不追玩家；
  - **连「被甩太远（26 m）就拉回玩家身边」的保险也关掉** —— 不关的话玩家跑到
    x = −300 时同伴会被一条条拉过去，等于没待命；
  - 就地站定、朝向保持不变，只播待机动作。
- 自检 §1b（9 条）：垫子 14×8、覆盖范围对得上（x ≤ −20）、`LaunchMark` 已删 →
  进区前待命 0 名 → 踏入后 **7/7**
  → 玩家跑到 29 m 外同伴**最大位移 0.00 m** → **离开再进来还能再触发**（召回后
  照常待命） → **没踩垫子、只踩到 `Launch`（x −19.5）也 7/7 待命**。

> 顺手修掉一个真 bug：`parkour.gd` 的起表判据原来是 `here != 0`，而站在平台上时
> `here = −1` —— 于是「起表 → 下一帧停表 → 再起表」**每帧抖**，日志一秒刷几百行
> 「回到主平台：停表」。现在改成 `here > 0`（真的踩到第 1 站之后才起表）。

---

### 1.16.0a 小屋里的「召唤同伴」台：跑完跑酷把她们叫回来（2026-10-19）

用户原话：「在你做的这个房子里面可以召唤同伴，如果不玩跑酷了，可以在这里重新
呼叫同伴回来」。

- 位置：**手工小屋 `MeshHut` 里面**，局部 `(1.0, 0.03, 0.3)` → 世界 **`(15.0, 0.03, -15.2)`**。
  门开在 −X、走道沿局部 z ∈ [−0.9, 0.9]；桌子（z −2.2）、凳子（z −1.3）在 −Z 侧，
  货架在 z = +2.4 —— 这块垫子正好落在「进门就看得到、又不撞家具」的空地上。
  挂在 `MeshHut` 下（不是 `Game` 下）：以后挪小屋，垫子跟着走。
- 外观：**2.4 × 1.8 m 金垫子** + 四角 0.8 m 矮柱 + 一块**永远面向镜头的悬浮牌**
  （「召唤同伴」/「站上来召回全员」）。
  > ⚠️ 牌子为什么是 billboard 而不是平铺在地上：Label3D 平铺要自己算欧拉角，
  > 算歪了就是**左右镜像**（看到的是背面）。为这块 2.4 m 的垫子试了 4 种角、
  > 在小屋里并排摆了 4 块对照牌（`_arisu_captures/_label/`），仍然没法保证
  > 从门口看是正的 —— billboard 没有这个问题，代价只是一块「游戏味」的浮空字。
- 触发：`Area3D`（`scripts/summon_pad.gd`，`collision_layer = 0`、`collision_mask = 1`），
  只认玩家；垫子**没有碰撞**，踩上去不会垫脚。
  **可以反复踩**（离开再回来 = 再召唤一次，1.2 s 冷却）—— 这一点和跑酷准备区相反，
  那边是**一次性** latch。
- 踩上去之后（`game.gd::_on_summon`）：7 名同伴 `set_standby(false)` + **瞬移**到垫子
  旁边站成一排：小屋局部 `x ∈ [−1.9, +2.3]`（居中 0.2、间隔 **0.7 m**）、`z = 1.2`，
  也就是**避开桌子/凳子**的那条空地。垫子上的字变成「已召回 N 人」，2.6 s 后复原。
- 自检 §1c（7 条）：垫子在小屋里（离小屋中心 1.98 m < 3.1 m 半宽）→ 踩之前
  7/7 还在跑道口待命（最远 26 m）→ 踩上去 **7/7 回到小屋且全部解除待命**、
  最远 2.4 m 以内、牌子写「已召回」→ 离开再回来**还能再召唤一次**。

---

### 1.16.0b 第 1 段「稳定基金」/ 第 2 段「体育彩票」（2026-10-19）

用户原话：「跑酷第一段是稳定基金，每次加百分之 0.1，第二段是体育彩票大部分输钱
小部分赚小钱」。

这两段的**每一块落脚板**都是一次结算（`parkour_futures.gd` 的 `plates` 里多了
`kind = "fund" / "lottery"` 两类；它们**没有牌子**，规则是算出来的）：

| 段 | 板数 | 规则 | 期望 |
|---|---|---|---|
| 第 1 段 稳定基金 | 9 块（`Launch` + P1~P7 + C1） | 每踩一块 **+0.10%**（按当前保证金复利） | 10 万 → 10.0905 万（**+0.90%**） |
| 第 2 段 体育彩票 | 11 块（B1, BA, S1, BB, T1~T6, C2） | **22% 中奖 +0.20% ~ +0.80%**；**78% 没中 −0.40% ~ −1.60%** | **−0.67%/注**（约 −7%） |

- 「小部分赚小钱」是字面意思：赢的上限（+0.80%）只有输的下限（−0.40%）的两倍，
  而输的概率是中奖的 3.5 倍 —— 所以整段跑下来**大概率是亏的**，但亏得慢。
- 每块板**只结算一次**（`settled` 字典按站名去重）：来回走刷不出钱。
- 两块规则牌（`Label3D`，billboard，挂在 `Futures` 下、本段第一块板上方 3.2 m）：
  「稳定基金 / 每踩一块 +0.10%」和「体育彩票 / 78% 没中 / 22% 中奖」。
  纯运行时生成，不动 `tools/make_flush_section.py` 的几何。
- 第一次踩到时弹一次规则横幅；彩票**每一注**都给一条「中奖 / 未中」横幅。
- HUD 右上角那行照旧：`最近结算：稳定基金 +0.10%　+0.01 万` /
  `最近结算：体育彩票·未中 -0.77%　-0.08 万`。
- 自检 §1d（8 条）：抽 1000 注中奖 **20.6% ~ 22%**（区间 18%~26%）、涨跌幅落在
  −1.60% ~ +0.80%、均摊 **< −0.5%/注**（期望为负）；踩 P1 → 10.0000 → **10.0100 万**
  且 HUD 写「稳定基金」；同一块板再站一次**不再结算**；踩 T1 → 按彩票规则变动、
  HUD 写「体育彩票」，一注不会把保证金打到 0。
  > 彩票用**独立随机流**（`_lot_rng`，种子 2068）：加不加彩票都不该改变薛定谔块
  > 那三块的坍缩序列（它们用的是 `_rng`，自检按区间核对）。

---

### 1.16.1 第 4 段「同花顺期货通 · 比特币」：三条路线，得动脑子选

用户原话：「后面也要同花顺期货通，但是这次加上比特币。修改保证金初始是 10w；
后面的不能只是方块换颜色，要更多不同的方块，不同的方块移动变化逻辑，多条路线选择，
不是纯看操作了，而是要动脑子，决策路线。」

K13 之后是 **分叉台 `J0`（5 × 22 m）**，三种走法并排往西，最后并到 **结算台 `M0`**：

| 道 | 板 | 牌价规则 | 理论期末（起始 10 万） | 渡船 |
|---|---|---|---|---|
| A 现货（稳） | `SP1..SP3` | **+3.00% 固定**，牌子纹丝不动 | **10.93 万**（永远够不着 11 万的门槛） | 慢船 1.6 m/s，靠岸停 1.5 s |
| B 永续（时机） | `PP1..PP3` | **+8.00% / −5.00% 交替**，3 s 一轮 | **8.57 ~ 12.60 万** | 中船 1.4 m/s，顺带爬 0.6 m |
| C 币圈（赌） | `BC1..BC3` | **−14% / −3% / +9% / +22% 四档轮转**，**1.6 s** 一轮（每档 0.4 s） | **6.36 ~ 18.16 万** | 快船 2.2 m/s，靠岸只停 1 s |

- **三道在 z 上拉开 9 m**：板宽 3 m ⇒ 跨道缺口 6.0 / 6.1 m，而全速直跳射程
  4.83 × 1.054 ≈ **5.09 m** —— 横着跨不过去，**只能选一条**（`check_branch()` 生成期断言）。
- **结算门槛 11 万**：站上 `M0` 时保证金 ≥ 11 万就**解锁「对冲」**，之后强平块只扣
  35% 的保证金、**不爆仓也不送回**；没到门槛就照旧爆仓。现货道「稳」但有上限
  （+9.27% 的乘法上限就是 10.93 万）—— **这就是决策**：要稳，还是要够得着门槛。
- **只有现货道进 `route`**（正统路线、连续通关按它走）。永续道 / 币圈道的板
  **故意不算检查点**：站上去 `_station_at()` 返回 −1，掉下去回分叉台重选 ——
  选错的代价是时间，不是进度。
- 结算台的牌子会在踩上去时改写成「本段 x.xx 万（+x.x%）　对冲：已解锁/未解锁」。

**三种新的方块逻辑**（不是换颜色）：

1. **跳价牌**（`spot` / `swap` / `btc` 三类，靠 `metadata/pct_kind` + `pct_seq` +
   `pct_period` 驱动）：运行时按周期换牌面数字和红绿，**踩上去那一刻的牌价才是结算价**
   —— 所以「站上一块板等一个好价」是有效操作，这是这段唯一的「等」。
2. **沿 x 走的渡船**：段 3 的船是「上下」和「z 左右」的，而三道是一条直线往西、
   缺口在 x 上 —— 照抄 `_make_drift()` 的 SLIDE 会让船飘到隔壁道去（实测：人站上去
   被带走 6 m 后掉进真空）。新写了 `_make_ferry_x()`，端点直接给。
3. **币圈快船**：2.2 m/s、靠岸只停 1 s，不等你就被带回对岸（「见顶回落」）。

⚠️ 这段踩过的四个坑：

1. **`_ride_drift()` 按 mode 找车必须 `break`** —— 不 break 会拿到**最后一台**同模式的车，
   K6 的升降台被币圈道的快船顶替，人被送到隔壁道掉进真空（第一版就是这样）。
2. **大平台（J0 / M0，5 × 22 m）不能用「瞄板心」的逻辑**：板心在 8 m 外的侧面，
   一跑就斜着冲出起跳板（自检报「落点 −238.18,−17.96 y = −41.62」）。现在 ≥ 4 m 的板
   改成瞄「离起跳点最近的点再往里 0.5 m」，入板判据也跳过（那种尺寸算出来的
   「入板深度」是假的）。
3. **保证金单位从「万」改小到 10 万之后，所有写死的站号/阈值都要跟着查**：
   `debt_min/max` 从 120~980 改成 2~9，`_verify_parkour` 里 `margin = 1000.0` 改成
   `start_margin`，结算断言的容差从 0.6 收到 0.02。
4. **自检里写死的站号是定时炸弹**：`[51, 60]`（弹跳板）和 `[39, 40]`（移动平台）
   在插了 K 段（+13）之后还侥幸对，插完第 4 段（+5）就从「Q1→H1」漂成「W6→V4」
    —— 那两块是普通板，当然不弹。现在一律 `_idx("H1")` / `_idx("F2")` 按名字查。

---

### 1.16.2 第 5~7 段：期权 / A股 / 外汇 —— **比比特币更疯**

用户原话：「后面这个阶段的三种东西，比比特币更加疯狂」。三段都是**直线**（不再分叉），
每段 4 块板（外汇 7 块）、一个规则牌，规则一套比一套野：

> 2026-10-20 用户两轮：「外汇长一点点，暗网短一点点」→「外汇还要加长，暗网还要缩短，
> 外汇加长 2，暗网减少 2」。现在：外汇 4 → **7 块**（`FX5` ±40% 杠杆 / 0.4 s、
> `FX6` 闪崩 **+30 / −20**、`FX7` ±15%），暗网 10 → **7 块**（`DK1..DK7`）。一加一减各
> 18.0 m / 17.8 m，X1 之后只差 **Δ = −0.20 m**，总站数仍是 99、总跳数仍是 84。
>
> 2026-11 用户「司马 FX 扣我这么多钱」→「固定的也变成可以赚钱的，会玩还是很赚钱」：
> 两块闪崩从**只会亏的 −30%** 改成 `+30 / −20`（1.2 s 翻一次），卡准反弹就是赚；
> 七块连乘期望由 −51% 变成 **+10%**，会看牌的最好能打出 **×5**。

| 段 | 板 | 规则 | 极端值 |
|---|---|---|---|
| 5 期权交易 | `OPT1..OPT4` | 权利金先付钱，**行权 8 秒内有效**（超时按 0% 结算） | −1.00% ×2 → **+25% / +60%** |
| 6 A股 | `AS1..AS4` | **天地板 ±20%** 每 0.9 s 翻一次；一字板只有 1.2~1.4 m 宽、5~6 m 长 | +20 / −20 / ±20 翻转 |
| 7 外汇 | `FX1..FX7` | 汇率 **0.5 s** 一跳；杠杆块 **±40%**（0.3~0.4 s 一跳）；闪崩块 **+30 / −20**（1.2 s 翻转） | ±40% |

- **期权**：`metadata/deadline = 8.0`，第一次踩到 `opt` 系的板开始计时，`行权` 牌上会
  实时显示 `+25.00%  7.4s`（牌面自己带倒计时，不占 HUD）。超时就 `0%` + 横幅
  「期权到期：行权作废」—— 买方的残酷。
- **A股**：`ash_*` 是固定/翻转价，**天地板**（`ash_lei`，`+20/−20` 每 0.9 s）让你没法
  等；一字板的几何（宽 1.2~1.4 m、长 5~6 m）是这段唯一的「走位」考验。
- **外汇**：`fx` / `fx_lev` / `fx_crash` 三种，周期 0.3~1.2 s —— 站在上一块板上
  根本来不及等，只能凭节奏跳。±40% 的杠杆块能把 11 万打成 6.6 万，也能打成 15.4 万；
  闪崩块现在是 `+30 / −20` 来回翻，**卡准反弹点就能赚**。

⚠️ 一句实话：这段的「决策」是**要不要踩**（不是像三道那样选一条路）——
所以规则牌必须一眼看清（每段桅杆上两块牌：段名 + 规则），踩之前心里有数。

---

### 1.16.2b 世界招牌的可见距离：**两档**（2026-11-07）

背景：画室 609 的泼溅是走 Compositor 画的，**不写引擎深度缓冲**，所以实体墙挡得住
`Label3D`、泼溅墙挡不住。2026-11-06 的解法是「全部 6 m 内可见」，结果整条跑道上
「第 N 段」「+15.00%」这些牌子全得踩上去才看得见 —— 跑起来就不知道前面是哪儿。

2026-11-07 用户重新划界：**「只要开始平台上面的字，在六米内才显示就可以了，
跑酷那一长段不要这样子」**。现在 `scripts/parkour.gd::_gate_world_labels()` 分两档：

| 档 | 范围 | `visibility_range_end` |
|---|---|---|
| **近档** | `SignPost`（跑酷 · 12 段 → / 第 1 段 · 起点）、`ReadyZone`（跑酷准备区）、`Island`（信号塔 / 传送台） | `LABEL_NEAR_END = 6` m（余量 2 m） |
| **远档** | 其余全部，主要是 `Route` 下的 `Pct` 跳价牌、`Beacon_*` 段名桅杆、规则牌 | `0`（不限距离，引擎默认） |

- 两档都强制 `no_depth_test = false`（靠真深度测试挡住实体墙）；
  **人在画室 609 盒子里时全部招牌隐藏**（`_update_label_visibility()` 那条没改）。
- `Route/P1` **不算**站台：它是跑道第一块砖，「第 1 段 · 起点」那两根桅杆挂在
  `Route/Beacon_K1` 上，所以它会跟着远档走。
- 想挪某一棵子树进近档，改 `LABEL_NEAR_ROOTS`；只想改半径，改 `LABEL_NEAR_END`。
- 自检 `scripts/_verify_label_gate.gd` 已同步成两档判据（71 块牌子：7 近 / 64 远）。

---

### 1.16.3 第 8 段「暗网黑市交易」：边跑边打**霍德**（不会复活，绕着爱丽丝飞）

用户原话：「再后面是暗网黑市交易，比纳 boss 将出现向我们发射激光、炮弹。这个更加危险，
这一阶段也持续久点道路长点，我们需要跑酷同时击败 boss，这个 boss 不会复活。」
2026-10-21 用户：「后面需要改一下黑市的boss，比纳放上去还是很生硬换成霍德，
而且不要一直在一个地方，要在爱丽丝附近到处飞来飞去」。

> **2026-10-21：模型换成霍德 + 走位改成绕飞。**
> - 模型 `models/boss_hod/HOD_Original.fbx`（**30070 面 / 164 骨 / 没有 AnimationPlayer**），
>   3 个材质的 `resource_name` 是 `HOD_Original` / `HOD_Original_Halo` /
>   `HOD_TemporaryTower`（`_probe_hod.gd` 量出来的，`texture_map` 的 key 必须一字不差）。
>   血条名字改成「**霍德**」，血量、攻击、消失逻辑全部不变。
> - 走位从「贴着一个固定偏移平移」（原来 `want = (pc.x − 6, 自己 y, pc.z)`，看起来像吊在
>   一根看不见的杆子上）改成**绕着爱丽丝飞**：位置拆成三个绑在玩家身上的量 ——
>   方位角 / 半径 / 高度偏移，每 **2.0 s**（±35%）重掷一组，所以整圈都会去；
>   半径带 **5.0 ~ 9.5 m**、高度 **+6.0 m**、最高 **18 m/s**（玩家全速约 20 m/s，追得上）。
>   速度按距离收敛 + 速度平滑 + 转弯**侧倾**（`_orbit_dyaw` 喂给 `model.rotation.z`，±0.22 rad）。
> - 还兜了一道**近距下限**：换到对面时它是直线飞过去的，实测会从爱丽丝脸前 **2.9 m**
>   擦过（糊镜头），现在水平距离小于 `fly_radius_min − 1` 就直接抵回去。
> - 实测（`_probe_dark_boss.gd`，玩家站出生平台）：4 s 内**路径 20.0 m**，
>   水平距离 **4.2 ~ 7.5 m**，高度 **6.6 ~ 7.9 m** —— 一直在动、也一直在附近。
> - 动画仍然只能程序化做（FBX 没有动画）：悬停上下浮 0.28 m + 摆头 ±0.10 rad + 侧倾。

### 1.16.3b 霍德的骨骼动画：待机 / 施法 / 开火（2026-10-21，2026-11 删激光后改）

用户：「你可以做霍德动画吗，攻击与待机」。

**这份 FBX 里没有任何动画剪辑**（164 骨、纯静态、连 `AnimationPlayer` 都没有），
所以动画是**直接扭骨头**：每帧往 `Skeleton3D.set_bone_pose_rotation()` 写四元数
（pose 是**相对 rest** 的，恒等就是原姿势），全部正弦叠加，没有关键帧资源、没有烘焙。

挑的骨头（`_probe_hod_bones.gd` 导出的名字）：

| 骨头 | 用途 | 幅度 |
|---|---|---|
| `bone_center` | 整只的呼吸俯仰 / 侧摆 | 0.035 / 0.045 rad |
| `bone_Head_01` / `_02` | 待机左右看（±9°）+ 点头；**施法时低头**（−0.20 rad） | 0.16 / 0.05 |
| `bone_L_Lasergun` / `bone_R_Lasergun` | 待机轻晃 / **施法抬起 0.35 rad** / **开火反冲 +0.55 rad** | — |
| `bone_Body_Tentacle_{B,L,LB,R,RB}_00..11` | 身上五排骨链：行波，越靠链尾摆得越大 | 0.035 → 0.08 |
| `bone_Tentacle_{L,R}_00..15` | 两条主触手：更慢更大，**开火时外张 +0.12** | 0.07 → 0.13 |

- 两个驱动量：
  - `_cast`：放技能瞬间置 1，按 3/s 衰掉 —— 抬头/低头、抬枪全靠它；
  - `_pulse`：开火瞬间置 1，按 5/s 衰掉（≈0.2 s）—— 炮的反冲、触手外张全靠它。
- 幅度写得都不大（0.03~0.16 rad）：6 m 高的 Boss，1° 的晃动在屏幕上已经很明显；
  早期给 0.3 rad 远看像抽搐。
- ⚠️ 整只的「呼吸位移」（`model.position.y` 0.28 m）+ 节点 yaw 摇摆 + 转弯侧倾仍在
  （`_process`），骨骼动画是叠在上面的第二层；`_dead` 之后两者都停手，
  免得和父类 `_die()` 的前扑 tween 打架。
- 出图：`_probe_hod_anim.gd` → `_arisu_captures/_hodanim/`（待机 8 帧 / 瞄准 4 帧 / 开火 4 帧
  + 拼好的 `sheet.png`）。自检 §5f 新增两条：骨架 + 5 排骨链 + 2 条主触手、0.4 s 内骨骼转了角度。

- **和外汇并列最长**：`DK1..DK7` 七块板（其余主题段 4 块），台面 2.00 → 3.00 → 2.20
  来回起伏，**每块 +1.00%**（黑市宝藏，七块 ≈ +7.2%）。2026-11 用户：
  「变成宝藏丰富的危险黑市，从固定扣 0.8 变成固定加 1，代价是增强霍德」——
  板材也从暗紫（`0.16,0.13,0.24`）改成**暗金**（`0.24,0.18,0.08` + 金色自发光）。
  > 2026-10-20 顺手把 `DK6` 2.40 → **2.60**、`DK7` 2.00 → **2.20**：原来 3.00 → 2.40
  > 那一跳落差 0.6 m，按实测射程算**全速跳会落到板沿只剩 7 cm**（自检「入板」那条
  > 差 3 cm 就红的刀口）。抬完落差是 0.4 / 0.4 m，落点回到板中间。
- **霍德**（`DarkBoss` / `dark_boss.gd`，`HOD_Original.fbx`）：飞在爱丽丝附近，
  每 2.2 s 轮着放**四个技能**（激光已按用户要求删掉）：
  | 技能 | 预警 | 效果 |
  |---|---|---|
  | **弹幕** | 炮弹本身可见 | 两发，间隔 0.12 s，跟着你的落点修正 |
  | **三连炮** | 炮弹本身可见 | 按 0.5 s 后的预判点，左中右三发 |
  | **震地波** | 脚下 3.4 m 圆盘，0.9 s | −16 血 + **9 m/s 击退** |
  | **触手砸击** | 预判点 2.2 m 圆盘 + 天降光柱，1.1 s | −24 血 + **13 m/s 击退** |
  真正的威胁不是掉血（掉到 0 会 1 s 后在原地回满），而是**被击退掉下板**。
- **打它**：它是个普通 `Boss`（`StaticBody3D` + 模型碰撞），枪的射线命中就掉血，
  **2200 血**（900 → 用户要求 ×3 的 2700 → 又嫌太肉，2026-10-19 削到 2200，−18.5%）打完就倒。
  **`_respawn()` 被覆写成「淡出消失」→ 倒下就不再站起来，几秒后连尸体也没有**
  （用户先要求「不会复活」，再要求「死后过一段时间消失」）。
- 玩法上就是「跑酷 + 射击」并行：看到预警圈就别停，炮弹来了要么跳走要么硬吃
  （注意击退方向）；黑市七块板每块 +1%，是整条跑酷里少有的「越危险越有得赚」。

**血条 / 动作**（2026-10-18 用户：「怎么没有血条呀」「boss 没有动画吗」）：
- **血条**：`game.gd` 原来只收 **game 的直接子节点**里的 `Boss`，而它当时挂在
  `Parkour/Route/DarkBoss` 下 —— 于是它既没有血条、`died` 也没接上。现在按
  `bosses` 组再收一遍（`Boss._ready()` 自己进组，子节点先跑）。
- **名字**：血条上只写「**霍德**」，没有「· 暗网黑市」后缀（2026-10-21 换模型时一并改）。
- **动作**：这份 FBX **没有动画**（164 骨、纯静态、连 AnimationPlayer 都没有）。所以
  `_process` 里做程序化动作：悬停上下浮 0.28 m + 摆头 ±0.10 rad + 转弯侧倾；
  施法/开火时 `_kick()` 缩一下再弹回。
  倒下那一下仍用父类的「前扑」tween（`_dead` 之后 `_process` 立刻停手，免得打架）。

**「黑市太黑了」+ 牌子挡视线**（2026-10-19）：
- 板材 `Mat_s_dark` 的 albedo 从 **(0.02, 0.018, 0.03)** 抬到 **(0.16, 0.13, 0.24)**、
  自发光提到 0.30 —— 上一版进场景几乎纯黑，板沿和台面高度全看不出来；
  2026-11 又把深紫改成**暗金**（`0.24, 0.18, 0.08` + 金色自发光 0.35），配合「宝藏黑市」。
- **两个生成器 bug**（这才是那团糊字的真凶）：
  ① `SECTION_HOSTS` 只列了期权/A股/外汇三根桅杆，**漏了「Beacon_暗网黑市交易」**
  → 每跑一次生成器就再叠一根，跑到第 8 次时场上站着 **8 根桅杆 + 8 块「第 8 段」牌 +
  8 块叠在一起的说明牌**；② 现在按段名生成 `Beacon_*` / `Rule_*` 的清除名单，
  生成器真正可重入了（`Route` 下 `Beacon_*` 恒为 11 根）。
- **段名下面的说明牌全部删掉**：`Rule_期权交易` / `Rule_A股` / `Rule_外汇` /
  `Rule_暗网黑市交易` 四块三行文字牌不再生成（规则只留在本 README）。
  段起点桅杆和「第 N 段 · 段名」保留。

**延迟加载**（2026-10-19 用户：「比纳不能一开始就加载，得进入黑市才加载」）：
- `parkour.tscn` 里**不再摆** `DarkBoss`，只摆一个空节点 `Route/DarkGate`
  （`scripts/dark_gate.gd`，没有网格、没有碰撞）。
- 玩家跑到 `x ≤ trigger_x`（本段第一块板东沿 +2 m，实例里是 **−340.95**）时，
  闸门才 `instantiate` `scenes/dark_boss.tscn`，挂到 `Route` 下、名字仍叫 `DarkBoss`，
  出场位置 = 闸门 + (−12, +10, 0)。
- 那一刻 `game.gd`（按 `dark_gates` 组连线 `boss_spawned`）把它补进 `_bosses`、
  接上 `died` 计分，HUD 用 `add_boss()` **只加一行**（不重绑前面的 Boss）。
- ⚠️ 开场不再加载那份 44 骨 FBX + 凹包碰撞 —— 这就是用户要的「别一开始就加载」。

**死亡后收条**（2026-10-19 用户：「死亡后不要一直残留空血条」）：
- HUD 的 `_on_boss_health` 在血量归零时把这一行的**名字 + 条一起隐藏**
  （`_show_boss_row(index,false)`），泼溅状态行跟着往回挪；
  会复活的 Boss 重生时 `health_changed` 再发一次满血，那一行自己回来。
- 霍德不复活 → 它那条倒下后就**永久收起**，不会再挂一条空的紫条。

**死后过一会儿消失**（2026-10-19 用户：「比纳死后过一段时间消失」）：
- 父类 `Boss._die()` 的 tween 是「前扑 0.55 s → 等 `respawn_time` → 回调 `_respawn()`」。
  `dark_boss.gd` 把 `respawn_time` 接到导出参数 **`vanish_delay = 5.0`**，再把 `_respawn()` 覆写成
  **消失**：淡出 + 下沉 1.4 s（`vanish_time`）后 `queue_free()`，`Route/DarkBoss` 整个不存在。
- 淡出是逐材质把 `albedo_color.a` → 0（`_materials` 里那几份 `StandardMaterial3D`），
  同时往下沉 1.4 m、缩到 0.6 倍 —— 不是「啪」一下消失。
- 自检 §5f 加了一条：倒下后约 **6.7 s**（5.0 + 1.4 + 一点余量）节点已被释放。

⚠️ 自检 §5f 验六件事：开场没有 `Route/DarkBoss` → 闸门东边 6 m 仍不加载 →
跨过闸门才 instantiate（血 2200、名字「霍德」、HUD 补出血条）→ 两套火力 → 打死后
血条收起、等 1.5 s 仍不复活 → **再过几秒尸体消失**。§1~§4 的逐跳回放/连续通关会把**闸门**关掉
（`DarkGate.set_physics_process(false)`）—— 不然跑酷回放会被炮弹击退打断。

**追到内存条市场**（2026-10-19 用户：「如果比纳没打完，也会追过来的」）：
`dark_boss.gd::_physics_process` 里把「追击」和「开火」拆开了：
- **追击不看距离** —— 玩家跑过第 8 段、进了第 9 段的内存条市场，它照样以 7 m/s 飞过去；
- **开火才看 `engage_range`（46 m）** —— 追不上的时候不浪费炮弹。
自检 §5f 里有一条：把它丢到 90 m 外、玩家站到 `x = −416`（X3），1.2 s 后距离必须
缩短 ≥ 3 m（实测 −8 m 左右，就是 7 m/s × 1.2 s）。

---

### 1.16.4 第 9~10 段「内存条市场」：一百多根内存条 + 天降内存条（2026-10-19）

用户原话：「后面横跳区/螺旋塔全改成内存条区域……一边跑一边躲从天空掉下来的内存条，
说到天空我想起来该加天空盒了」。

**思路：只换皮，不动几何。** 第 9 段（横跳区 X1..X5 + 移动平台）和第 10 段（绕柱螺旋塔
W1..C4）的**站台、碰撞、跳距全部原样保留** —— 所以 §1~§4 的 100 多条跳跃断言一条都不用
改。新加的 `Parkour/RamMarket`（`scripts/ram_market.gd`）只做两件事：

| 层 | 内容 | 数量 |
|---|---|---|
| **平台插槽** | 每块站台顶面压一层深绿 PCB（比台面高 8 mm，避免深度打架）+ 南北两条金手指 | 16 块板 |
| **斜插的内存条** | 每块板东西两侧各一根，往外倒 20°，缩放 10（1.83 m 长 / 0.51 m 高） | 32 根 |
| **头顶桁架 + 吊架** | y = 13.8 一根贯通横梁，每 6 m 一串、每串 5 根**倒吊**内存条（y ≈ 10.2，跳不到） | 13 串 / 65 根 |
| **塔身鳍片** | 螺旋塔每层向外插 3 根（像散热鳍片） | 24 根 |
| 合计 | | **121 根** |

**性能**：模型 1168 三角面 / 两个 surface。没有 121 个节点，而是把两个 surface 各做成
一个 **MultiMeshInstance3D**（同一批变换喂给两个），全场 **2 个 draw call**。
⚠️ Sketchfab 的 GLB 把「缩小 0.0254」挂在**祖先节点**上，网格顶点还是 7.2 个原始单位 ——
所以每根条子的变换是 `摆位 × rel`（`rel` = 网格 → GLB 根），直接拿 `mi.mesh` 去 instance
会得到 7 米长的巨型内存条（本喵第一版就是这样）。

**天降内存条**（`RamMarket._tick_rain`）：
- 只在玩家 `x ∈ [−478, −397]`（第 9~10 段）时下，出了范围立刻停。
- 节奏 0.55~1.05 s 一根；先在地上亮一个**金色落点圈**（0.6 s 预警，圈会变大变亮），
  然后内存条从 20 m 高、重力 30 m/s² 砸下来（约 1.15 s），命中判定半径 0.95 m，
  **−10 血 + 3 m/s 击退**。落点取「玩家前方 1.5~5 m、左右 ±2.6 m」，并用射线找板面。
- 自检 §5g：范围外不生成 → 范围内 2.2 s 内真的掉 → 强制砸一根真的掉血 → 走出范围停雨。

**头顶吊架别叠在一起**（2026-10-20 用户截图：「这个地方是内存条叠在一起吗，
z-fighting 了」）：那一排 5 根原来全是 yaw = 90°（长边 2.2 m 沿 z），而间距只有
0.55 m，比条子自身的宽度（0.61 m）还窄 —— 五根互相穿模。现在长边沿 x（和桁架同向）、
沿 z 并排、间距 **0.72 m**，留 0.11 m 缝。

**天空盒**（`game.gd::_setup_sky`）：
- 素材 [AllSky Free（Godot Edition）](https://github.com/rpgwhitelock/AllSkyFree_Godot)：
  **MIT**（Richard Whitelock）。原图 8192~16384 的 equirect PNG，缩到 **4096×2048** 转
  JPEG（一张 83~889 KB），放 `assets/sky/`。
- **10 张全都在**（2026-10-21 用户：「天空盒之前是 4 个，总共 10 个，现在想把 10 个天空盒
  都加入备用」）—— 那一包本身刚好 10 张，之前只转了 4 张。现在命令行随便切（写在 `--` 之后）：

  | key | 文件 | JPEG | 长什么样 |
  |---|---|---|---|
  | `pink`（默认） | `sky_pink.jpg` | 889 KB | 粉紫黄昏，最贴「长沙 2067」的调子 |
  | `day` | `sky_day.jpg` | 224 KB | 正午晴空，蓝天白云 |
  | `night` | `sky_night.jpg` | 245 KB | 月夜 + 星 |
  | `dusk` | `sky_dusk.jpg` | 200 KB | 深暮，很暗（只适合夜景调试） |
  | `overcast` | `sky_overcast.jpg` | 154 KB | 阴天灰云，最平、最省眼的对照 |
  | `space` | `sky_space.jpg` | 369 KB | 异星太空，地平线上压着行星 |
  | `cartoon` | `sky_cartoon.jpg` | 95 KB | 卡通夜空，插画感深蓝 |
  | `coldnight` | `sky_coldnight.jpg` | 83 KB | 寒夜，几乎纯黑 |
  | `coldsunset` | `sky_coldsunset.jpg` | 512 KB | 冷色日落，灰蓝 + 厚雾 |
  | `bluesunset` | `sky_bluesunset.jpg` | 483 KB | 蓝调日落，橙地平线 + 蓝顶，对比最强 |

- 雾色 `SKY_FOG` 后 6 条是**量出来的**：取全景图「地平线那一带」（纵向 42 %~56 %）的平均色
  再压暗 15 %（雾比天色略深，远景才有层次），换算脚本 `_arisu_captures/_sky_convert.py`。
  例：`overcast` #A09D9B → 雾 (0.54, 0.53, 0.52)、`coldnight` #0E1725 → (0.05, 0.08, 0.13)。
- 打错 key 不再静默回退：`push_warning` 会把 10 个可用的 key 全列出来（日志里一眼看到）。
- ⚠️ **必须 `fog_sky_affect = 0`**：这场的 `fog_density = 0.006` 是指数雾，天空在无穷远，
  默认 `fog_sky_affect = 1.0` 会把整张全景图糊成一片均匀雾色（日志里材质明明挂上了，
  画面还是那块灰蓝）。雾色按天空分别配（`SKY_FOG`），免得远处板子被压成脏色。
- 不自检「看起来对不对」（截图靠 `_probe_parkour_shot` 的 36/37 两张），只自检
  「挂的是 `PanoramaSkyMaterial` + 贴图 ≥ 2048 宽 + `fog_sky_affect = 0`」；
  另有一支 `_probe_skies.gd` 把 10 张全 `load()` 一遍，防「登记了但文件没导入」。


**内存条模型授权** ⚠️：`models/ram/random_access_memory_ram_ddr4.glb` 来自 Sketchfab
（作者 **suuugar_mommy**），**CC BY-NC 4.0** —— 署名、**不可商用**。GLB 的 `asset.extras`
里就写着。游戏若要卖钱，这个文件必须换成自建模型（本喵可以写程序化版，见 §1.16.4 开头
那套盒子结构）。

**段名 / 牌子**：`seg_names` 第 9/10 段改成「内存条市场・横跳」「内存条螺旋塔」；
顺手修了 `bump_labels()` 的一个 bug —— 它按 `nd["name"]` 找 `Beacon_C3`，可牌子本体叫
`Sign`（父节点才是 `Beacon_C3`），所以 C3/C4/C5 三块终点牌一直写着「第 3/4/5 段」，
现在按**宿主桅杆**匹配，正确显示「第 9/10/11 段 · 终点」。

**第 9 / 10 段的起点牌（2026-10-20 补）** ⚠️：用户问「第九段内存条的提示怎么没显示」——
查下来**不是牌子写坏了，是根本没生成**：`make_flush_section.py` 只给第 3~8 段立了
`Beacon_<段名>`；X 区 / W 区是从旧的「第 3~4 段」整体平移过来的，老桅杆上只有
「第 9/10 段 · 终点」，**起点**那根牌子一直不存在。现在 `RamMarket._build_seg_signs()`
在 `X1` / `W1` 前面各立一块 billboard 牌，第 9 段那块写着：

```
第 9 段 · 内存条市场・横跳
地上的、插在台边的都能捡（天上掉的不算）
每根随机：代 / 频率 / 2~64G / ECC·非ECC（132 种）
```

自检 §5h 盯着它的 `text` 里必须有「地上」「天上掉的不算」「频率」—— 以后谁把牌子弄丢，这条会红。

---

### 1.16.4a 地上的内存条：**捡起来 → 折成资产**（2026-10-20）

用户原话：「除了保证金、负债，还要新增资产，内存条那边，内存条是可拾取的，每次捡到内存条，
随机是 ddr3 / ddr4 / ddr5，内存容量随机是 2g / 4g / 8g / 16g / 32g / 64g……还有一个，每次
随机是 ecc 服务器内存条，非 ecc 普通台式内存条。捡到的内存条换算成为资产，价格行情自己查
网络。**天上掉下来的内存条不算，只有躺在地上的可以捡**」。
第二轮（同一天）：「**这些看见的都要可以捡，但是不要刷新了**，价格我看看，应该不对，
**频率也加上**」。

**① 规格：加了频率，现在 132 种。**
四个独立轴（`scripts/ram_spec.gd`）：

| 轴 | 取值 | 个数 |
|---|---|---|
| 代 + 频率 | DDR3 1333/1600/1866、DDR4 2133/2400/2666/3200、DDR5 4800/5600/6400/7200 | 3 + 4 + 4 = 11 |
| 容量 | 2 / 4 / 8 / 16 / 32 / 64 GB | 6 |
| 类型 | 非 ECC 台式（UDIMM） / ECC 服务器（RDIMM） | 2 |

组合数 = 11 × 6 × 2 = **132**（`RamSpec.combo_count()`，自检 §5h 拿 20000 次抽样核过 132/132）。

**② 估价：按 2026-10 的真行情。** 2025 年 Q2 起 AI 算力把消费级 DRAM 产能吸干，到 2026 年
10 月：华强北 DDR4 16G 从「100 多元」涨到**最低 600 多元**、DDR5 16G 从「200 多元」涨到
**最低 1400 元以上**、金士顿某款 DDR3 从 218 元涨到 **499 元**
（[证券时报/界面 2026-10-08](https://www.stcn.com/article/detail/4207734.html)）；
DDR5 32G 从 500 多元涨到 **3500 元**（[南方网/千龙 2026-03-20](https://finance.qianlong.com/2026/0320/8643104.shtml)）；
服务器条更狠，64G DDR5 RDIMM 预期**破 1 万元**、DDR4 32G RECC 2026-01 成交
1000~1500 元（[Chiphell 实拍贴](https://www.chiphell.com/thread-2764432-1-90.html)），
2026-08 服务器 DDR5 单月又涨 15~23%（[财联社](https://www.chinastarmarket.cn/detail/2451920)）。

模型：**元/GB 基准 × 各代容量系数 × 频率系数 × ECC 系数（按代 × 容量）**；
< 100 元取整到 1 元，≥ 100 元取整到 10 元（不然 DDR3 2G 和它的 ECC 版会四舍五入成同一个数）。
以各代**主流频率**（DDR3 1600 / DDR4 2666 / DDR5 5600）为例，每格「非ECC / ECC」：

| 元 | 2G | 4G | 8G | 16G | 32G | 64G |
|---|---|---|---|---|---|---|
| **DDR3 1600** | 8 / 13 | 20 / 32 | **70** / 110 | 140 / 180 | 300 / 360 | 620 / 680 |
| **DDR4 2666** | 44 / 66 | 104 / 146 | 218 / 283 | **640** / 770 | 1380 / 1730 | 2940 / 4120 |
| **DDR5 5600** | 110 / 165 | 280 / 420 | 640 / 960 | 1600 / 2560 | 3500 / 6310 | **8000** / **18800** |

频率系数（× 本代主流档）：DDR3 **0.92 / 1.00 / 1.08**、DDR4 **0.90 / 0.95 / 1.00 / 1.10**、
DDR5 **0.92 / 1.00 / 1.10 / 1.22**。
跨度 **¥7（DDR3 1333 2G 台式条） ~ ¥22,940（DDR5 7200 64G 服务器条）**。

> **2026-10-20 第三轮校正**（用户拿实际成交价逐项核对，本喵照改）：
> - **DDR3 原来高估 2~5 倍**：1600 8G 现在 **¥70**、4G **¥20**（「网上经常有人组 4×4
>   代替 8×2」），16G 约 137、服务器 ECC REG 16G 178~188。
> - DDR4 基本可用：8G 219~409、16G 389~759、32G 1300 起步 → 表里 640 / 1380 落在中间。
> - **DDR5 64G 必须分 ECC**：消费级 64G-5600 实付 **7994**（威刚 10-18）；服务器
>   **64G ECC RDIMM 18,595~18,999** —— 上一版上限 11480 连 ECC 下限的 62% 都不到，
>   现在 ECC 系数**按代 × 容量**给（DDR5 16G 是 1.6，64G 是 2.35）。
> - 自检 §5h 把「DDR3 8G=70 / 4G=20」「DDR5 64G 消费级≈8000」「64G ECC 18500~19200」
>   钉成了**行情锚点**，谁再乱调表这几条会先红。

> 价格全部集中在 `ram_spec.gd` 的四张常量表里（`BASE_PER_GB` / `SIZE_FACTOR` /
> `FREQ_FACTOR` / `ECC_FACTOR`）。哪一格你觉得不对，说个数，改一行就行。

**③ 看见的都能捡。** 三批，**全部只减不增**（没有补货）：
- `_ground`：每块台上平躺一根（y = 台面 + 3 cm，金色呼吸圈），共 **16 根**；
- 平台东西两侧**插在边上**的，**32 根**；
- 螺旋塔每层的**鳍片**，**24 根**。
合计 **72 根**。人走到 **1.25 m** 内自动捡；插着的那根捡走后直接在 MultiMesh 里缩到 0
（不重建 buffer、不多一个节点）。头顶吊架那 65 根挂在 10 m 高，够不着，仍是纯装饰。
天降的 `_drops` 是**另一套数组**，砸到人只掉血、**绝不进资产**
（自检 §5h 专门盯着：砸一根下来，`assets_yuan` 一分不涨）。

**④ 三本账。** `parkour_futures.gd` 新增 `assets_yuan` / `ram_count` / `ram_inventory`，
右上角 HUD 一行显示：

```
保证金 ¥9.50 万　负债 ¥0 万　资产 ¥1,520 元（1 根）　强平 0 次
```

⚠️ **强平只归零保证金**：内存条是兜里的实物，爆仓不清算、不抵债，也不被「重新开仓」那
0.9 s 的补钱覆盖。捡到时会弹横幅（`拾到 DDR5 5600 32G ECC 服务器条 → 资产 +¥5,250`），
第二行写「刚捡到」明细。

**⑤ 不刷新。** 72 根捡完就没了（2026-10-20 用户：「不要刷新了」）。以前那套
「7 s 补一根、上限 16 根」已删；自检会**等 8 s** 核对根数一根都不多。

**⑥ 自检 §5h（30 条 + 2026-10-20 晚追加 13 条）**：132 种规格空间 / 20000 次抽样覆盖 132 / 容量单调 / 频率单调 /
价格跨度 ¥7~22,940 / **DDR3 8G=70、4G=20** / 行情锚点 / **DDR5 64G 消费级 8000、ECC 18800** / 第 9 段提示牌有「地上」「天上掉的不算」「频率」/
第 10 段牌子在 / 可捡 ≥50 根且都贴台面 / 捡地上的一根加钱 / **插在台边的也能捡** /
HUD 五列（含银行卡）/ **天降不进资产** / **8 s 后不补货** / 房顶 5090 在且价 59999 /
**屋檐下收不到** / **屋顶有碰撞盒 + 三级台阶** / **站屋顶上才提示** / **两次 F 确认 → +59999** /
**牢笼 66 根钢条** / **镜头锁定倭瓜优香 1 秒** / **天降红圈 + 40 伤害 + 击退** /
**倒下后牢笼解除、不复活** / **爱丽丝 250 血** /
**结算台：资产+保证金进银行卡、自动还债**。
顺带修了 §5g 的一条老 flake：离开市场时**已经亮起的落点圈**还会砸一根下来，原来立刻采样
会误判「范围外还在下雨」，现在先等 1.2 s 让在飞的圈落地再采样。

**同名但无关**：`README` 里「资产」这个词别和 §1.17 的「手里拿什么（道具挂 bone scale）」
混了，那个是模型层。

### 1.16.4b 房顶的 RTX 5090：**¥59,999 的资产**（2026-10-20）

用户原话：「房子上面放一个 5090……5090 也是加入资产的，全新正版现价 59999」。

- 模型：`models/rtx5090/RTX5090.obj`（爱给网的高模，4.5 MB / **29,480 面**；
  2026-10-20 晚用户换掉了原来 945 KB 的 `RTX5090simplified.obj`——「5090 换这个好看些
  虽然更加消耗性能，但是反正我们都上高斯泼溅了，不管了」）。
  ⚠️ 许可只到「学习交流」，`.gitignore` **排除了整个目录**（见 `CREDITS.md`）；
  克隆者没有它时屋顶回退成程序化占位卡，游戏照常跑。
- 摆位：最后平台的**掩体屋顶**（`Island/Props/Shed` 局部 `y = 2.5`，屋顶顶面）。
  运行时由 `parkour.gd::_spawn_roof_gpu()` 生成，不写死绝对坐标（房子一改它跟着走）。
- **尺寸 1.02 m**（真卡 0.34 m × **3**，2026-10-20 用户「5090 也太小了，加大 3 倍」）；
  屋顶底下那个金色呼吸圈同一天被要求删掉（「黄色圆圈去掉」）。
- 收走：**必须站在屋顶、卡的正上方**才出现「按 F 拾取」——
  水平 **1.5 m**、脚高 **−0.25…+1.20 m**、并且 `is_on_floor()` 为真。
  站在屋檐下（比屋顶低 2.5 m）**收不到**（用户：「为什么站这里都能捡到 5090，
  必须站房顶 5090 正上方才行」）。
  **第一次 F 弹「真的要拾取吗？」、第二次 F 才确认**（走开就取消）。
- 记账：`ParkourFutures.add_asset("RTX 5090 24G", 59999)`，和内存条同一本资产账，
  HUD 变成「资产 ¥109,857 元（72 根 + 1 件）」。
- 价格 **59999** 是用户给的全新正版现价；自检 §5h 钉着「房顶有 5090 / 价 59999 /
  屋檐下收不到 / 屋顶上才提示 / 两次 F 资产 +59999」。



### 1.16.4c 结算区与银行卡（2026-10-20）

用户：「这个房子是结算区，可以将资产转银行卡里面，玩完了市场，保证金可以退回银行卡了，
转化完毕后，负债可以用银行卡里面扣钱抵押」。

- 小屋里多一个 `Settlement`（`SettlementPad`）：站上去（水平 1.5 m）**自动结算**，
  3 s 冷却，不用按键 —— 免得和 5090 的 F 抢。
- `ParkourFutures.settle_all()` 顺序固定：
  1. **资产 → 银行卡**（内存条 + 5090 全部按面值卖光，`assets_yuan` 归零）；
  2. **保证金退回银行卡**（`margin` 归零，要跑下一轮得重新开仓）；
  3. **银行卡还债**（能还多少还多少，剩下的债继续挂着）。
- HUD 变成五列：`保证金 … 负债 … 资产 … 银行卡 … 强平 …`。
- **每次启动游戏，银行卡从 0 开始**（2026-11 用户：「现在一轮够 67 万了，每次新开一局时
  把银行卡清零」）：`BankCard._ensure()` 不再读旧存档，直接把 `user://bank_card.cfg` 写成 0；
  同一进程里（跑酷多轮 / 场景切换）余额照常累计，关掉重开才清零。
- 自检 §5h：站上结算台 → `assets` 清零、`margin` 清零、银行增加、负债清零。

### 1.16.4d 两次 F 之后：牢笼 + 倭瓜优香（2026-10-20）

用户：「5090 两次 F 确认后，信号塔上方会突然滑下来牢笼让我们回不去，然后出现神秘 boss
倭瓜优香，boss 出场提示是：爱丽丝还我十万美刀!!!」

- **信号塔已挪到传送台上**（`Island/Props/Tower` 局部 `(-4, 0, 5)`，和 `ReturnPad`
  同一个位置）—— 牢笼就是从塔顶平台下沿滑下来的，起点 `y + 7.6`、0.45 s 落到底。
- 牢笼 `TrapCage`：3.0 × 2.6 × 3.0、**66 根钢条**（每面 11 根、顶盖 22 根，间距 **0.3 m**；
  2026-10-20 用户「牢笼密集一点」，之前是每面 5 根、共 30 根），四面有薄墙碰撞，
  正好罩住传送台 —— **唯一的退路被堵死**。
- 落地后 0.2 s，`BossSquash`（`bosses_standby.tscn` 里那位）出现在传送台旁，
  大字台词（`Futures.boss_line()`，2.8 s 后淡出）。2026-10-21 用户改词，现在是**两行**：
  「**敢动我5090？！**」↵「**爱丽丝还我十万美刀！！！**」——
  文本在 `parkour.gd` 的 `BOSS_LINE` 常量里，`\n` 是硬换行；`BossLine` 那个 Label
  因此从 100 px 高、顶对齐改成 **160 px 高、竖直居中**（一行/两行都居中，不会往下压血条）。
- **拾取那一瞬间镜头强制锁定倭瓜优香 1 秒**（`Player.look_at_node(boss, 1.0)`，
  16 /s 指数逼近；锁定期间鼠标转不动、人也转过去）。
- **放倒它 → 牢笼解除**：`respawn_on_death = false`（不复活），`died` 信号里牢笼
  升 9 m 后 `queue_free`。
- 自检 §5h：屋檐下收不到 → 站上屋顶 → 「按 F 拾取」→ 第一次 F → 「真的要拾取吗？」→
  第二次 F → 资产 +59,999、`TrapCage` 出现且 66 根、`BossSquash` 上场、镜头点积 > 0.7。

### 1.16.4e 倭瓜优香：两套技能 + 爱丽丝 250 血（2026-10-20）

用户那一段话拆成六条，全在 `scripts/squash_boss.gd`：

1. **技能一「压扁天降」**：
   压扁 **0.45 s**（高度 ×0.28、横向 ×1/sqrt，脚底不离开地面 —— `_set_squash()` 用
   `_rest_bottom` 补偿位置）→ **0.13 s 弹回原形**并离地 0.8 m（「弹起时变回去」）→
   0.5 s 升到 **+7 m**，落点 = **爱丽丝附近随机 0.4~3.0 m** → 地面 `SlamMark` 红圈
   涨到半径 **3.0 m** → 滞空 **0.18 s** → 0.10 s 砸下 → 圈内 **40 伤害 + 16 m/s 击退**。
   红圈 `top_level = true`，钉在世界坐标（Boss 飞起来时圈不跟着跑）。
2. **技能二「原地重砸」**：就是 `BossAttacker` 原来那套 —— 起手整只抬起
   （+0.66 m）、正面地面圈涨大、**26 伤害 / 8 击退**。用户：「第二个普通攻击，
   就是你刚刚默认做的」。
   > **2026-10-21 用户：「倭瓜优香普通攻击范围太大了」** —— 单独给它一套圈
   > `heavy_radius = 1.9` / `heavy_reach = 2.2`（在 `_attack()` 里临时把基类的
   > `attack_radius` / `attack_reach` 换掉，`await` 完再换回来，**天降那个 3.0 m 的大红圈
   > 一点没动**）。量过模型：`倭瓜优香.obj` 的 AABB 3.560 × 3.920 × 3.364，按
   > `height = 3.0` 归一化后身体 **宽 2.72 m / 深 2.57 m（半宽 1.36 m）**；
   > 原来 reach 3.2 + radius 3.0 ⇒ **正面能打到 6.2 m 外**、面积 π·3.0² ≈ 28.3 m²，
   > 比它自己身体宽出一倍多。现在正面最远 **4.1 m**、面积 11.3 m²（**−60 %**），
   > 圈仍比半宽 1.36 m 大一圈，画在脚前不会缩进身体里。
3. **两招交替**：第一下天降、第二下重砸，冷却 4.2 s；不打人时以 2.4 rad/s
   慢慢转向爱丽丝（否则天降落到她背后就再也放不出第二招）。
4. **爱丽丝血量 250**（原来 100；`player.gd::max_health`）。
5. **死了不复活 + 牢笼解除**（见 §1.16.4d）。
6. 自检 §5h 的 6 条：红圈亮、40 伤害、击退峰值 > 6 m/s、`respawn_on_death == false`、
   倒下后 `TrapCage` 消失、1.5 s 后血量仍为 0。

### 1.16.4f 屋顶的 **BANK 招牌**：小屋正式变成「银行」（2026-10-20）

用户：「`BANK.obj` 在这个房顶上面放一个 BANK 的牌子，我已经做好模型放桌面了，
你来缩放一下适配大小，这样子一个简单的银行就做好了」。

- 模型：`models/bank/BANK.obj`（使用者自制的 Rhino 导出，1765 面，**随仓库分发**，
  见 `CREDITS.md`）。脚本 `scripts/bank_sign.gd`，由
  `parkour.gd::_spawn_bank_sign()` 运行时挂到 `Island/Props/Shed` 屋顶。
- 尺寸：宽 **2.6 m**、高 0.73 m、厚 3 cm（宽度写死，字高按模型的宽高比自动推）。
  再宽就从屋顶北沿探出去了（3.0 m 时实测 z 跨到 −1.9，屋顶只到 −1.7）。
- 位置：屋顶**西半边**（局部 `(-0.9, 2.5, 0.1)`），正面朝**第 12 段下降链的落点**
  `(-583.5, 8.0, -9.5)` —— 玩家从跑酷链走过来第一眼就看见；5090 同日挪到东侧
  `(1.1, 2.5, 0.2)`，屋顶上左招牌、右显卡，互不遮挡
  （用户 2026-10-20 在原截图上画红框标「放这里」，第一版放在东北角偏右）。
- 加了块**深色底板**（比字大一圈、贴在字后 5 cm）：第一版只有白字，渲出来
  「BANK」直接淹在亮天空里，几乎读不清。
- ⚠️ 三个坑（Rhino 文件自带，改模型前先看 `bank_sign.gd` 文件头）：
  1. 模型是**平躺**的（字的平面在 X-Z、厚度在 Y），要转 `Vector3(-90°, 180°, 0)`
     （= `Ry(180) × Rx(-90)`）才立起来且正面朝 +Z；
  2. 文件里带一圈 **`Default` 包围盒**（6 个面，比字还大），不剔掉屋顶上会多个大白盒子；
  3. 原 `mtllib BANK.mtl` **没给出来**，缺了它 Godot 会给所有面一份匿名材质
     （`resource_name` 为空），第 2 条就没法按名字剔 —— 所以仓库补了一份最小 `BANK.mtl`。
- 自检 §5h 新增两条：招牌在屋顶且宽 2.6 m、只剩字面 < 5000 面（包围盒确实剔掉了）。

**⚠️ 2026-10-20 晚第三轮：全部搬进场景文件，编辑器里能看见也能拖。**

用户：「为什么我在这里看不见，我自己调吧」——因为这些东西原来是 `_ready()` 里
**运行时生成**的，编辑器视口当然什么都没有。现在：

- `scenes/parkour.tscn` 的 `Island/Props/Shed` 下**实打实摆着**三个节点：
  `RoofSolid`（屋顶碰撞）、`RTX5090`（脚本 `rtx5090.gd`）、
  `BankSign`（脚本 `bank_sign.gd`，基里已带 71° 朝向）。
  想挪位置直接在编辑器里拖，运行时那两段 `_spawn_*()` 看到节点已存在就跳过。
- `rtx5090.gd` / `bank_sign.gd` 加上了 `@tool`：编辑器里 `_ready()` 也会跑，
  模型直接在视口里显示出来（子节点不带 owner，所以不会写回场景文件）；
  `_built` 标记防止「重新打开场景」时把模型叠两遍。
- 顺带一个坑：`rotate_y(0.6)`（让卡斜一点）从**节点自己**挪到了子节点 `_holder` 上 ——
  转节点本身会让编辑器把场景标脏，而且每开一次就多转 34°。
- `_physics_process` / `_input` 里加了 `Engine.is_editor_hint()` 早退，
  免得编辑器里也去跑拾取逻辑。

**⚠️ 2026-10-21：岛上那 5 个白方块删了（用户：「这五个方块要删掉」）。**
用户截图里那 5 个白盒子 = **`RoofSteps` 的 3 级台阶** + **掩体旁 `Crates` 的 2 只木箱**
（它们共用掩体的 `Mat_shed` 材质，所以是白的），5 个都从 `parkour.tscn` 删掉了，
`parkour.gd::_ensure_roof_solid()` 也不再生成台阶（只留 `RoofSolid` 碰撞盒）。
⚠️ **代价**：屋顶 **2.5 m**、玩家跳跃 **1.26 m**，没有台阶就**上不去屋顶**；
而 5090 要求「站在屋顶正上方」才能捡（`rtx5090.gd::PICK_*`），所以现在这条流程走不通 ——
上去的方式待定（送风柱 / 背面斜坡 / 从信号塔跳，用户定）。自检 §5h 那一条改成
「`RoofSteps` 已删除、`RoofSolid` 还在」，屋顶本身仍然站得住（`_put` 传送上去验过）。


---

### 岛上有什么（「下一个区域」的毛坯）

16 × 16 m 混凝土板（中心 `(−321.90, −9.10)`，台面 `y = +8.00`）、**四角警示柱**、
**信号塔**（4 腿 + 顶台 + 桅杆 + 信标灯；2026-10-20 **挪到传送台上**，牢笼从它顶上滑下来）、
**掩体**（三面墙 + 顶，
朝南开口，人能走进去；2026-10-20 墙降到 **2.3 m**、屋顶 **2.4 m**、**房顶放着 RTX 5090**，
屋顶补了 `RoofSolid` 碰撞、西侧加**三级台阶** 0.5 / 1.0 / 1.5 m 才上得去）、
两只货箱、**传送台**、两块 Label3D 指路牌，外加 6 根
**段终点桅杆**（信标用**自发光材质**，不占灯）。
灯只加了 2 盏（塔顶 + 掩体），都关阴影 —— 这条线本来就在大太阳底下，
本项目对功耗敏感（§6.6）。

---

### 1.16.4g 新区域「商店」：小屋右边、跨出平台铺一块地板（2026-10-21）

用户：「现在要做新的区域，商店，…但是不要在这个场景加载，否则会爆炸显存，你先建一个商店房子，
这个房子是 2 个初始房间这么长，可能放不下，你往初始房子右边虚空扩建地板面就行了」

- **尺寸从小屋上量**，不写死：`scenes/mesh_hut.tscn` 的 `Hut/Walls` 是 6.60 × 2.50 × 5.60，
  `Hut/Roof` 7.40 × 6.40（挑檐 0.40）⇒ 商店 **长 13.20（= 2 × 6.60）、进深 5.60、墙高 2.50**。
  以后改小屋，商店跟着变。
- **位置**：小屋在 `(14, 0, −15.5)`、屋顶外沿 x = 17.70，留 3.0 m 走道 ⇒ 商店西墙
  x = **20.70**、东墙 **33.90**、中心 **27.30**。平台只到 ±20，所以整间店都在平台外面。
- **地板**：`Shop/Deck` 从 x **20.01** 铺到 **40.00**、z **−20.00 ~ +20.00**（20 × 40 m，
  厚 0.5、顶面 y = 0，和平台同高）。2026-10-21 用户圈红框「是这里地板补齐」之后，
  从原来只铺商店脚下那条 14.4 × 8.2 m 的窄带，改成**平台东侧整面带**
  （原来平台东边沿一刀切、伸出一条舌头；现在边缘与平台齐平，`deck_east_x` 可调）。
  ⚠️ 从 20.01 起、**留 1 cm 缝**：平台网格在 x 上偏了 5.6 mm（`Floor/Mesh` 的 0.005619049），
  两块同高面一重叠就 z-fighting；胶囊半径 0.30，跨得过去。
- **材质**：地板克隆平台那块已经铺好的地砖（`game.gd::_dress_empty_lot()` 的成品），
  再改成**世界三平面**（`uv1_triplanar` + `uv1_world_triplanar`，密度 0.4 循环/米，跟平台对齐），
  否则 15 m 长的盒子会被一张图拉花。
- **做法**：`scripts/shop.gd` 全程序化建，一律走 `_box()` —— 网格与 `BoxShape3D` 用**同一份**
  size/位置，不再碰 CSG，也就不会出现「删了网格还在挡人」（§1.13 ⑦）。
  带碰撞 **27 个**、纯装饰 **23 个**（门框、招牌、玻璃罩、灯管、商品、顶板）。
  `game.gd::_build_shop()` 在 `_dress_empty_lot()` **之后**建（地板材质要克隆铺好的那块），
  并且是在代码里 instance `scenes/shop.tscn`、不写进 `game.tscn`：位置和长度都得先量小屋。
- **⚠️ 高斯泼溅故意没加载**：用户给的是 70.8 MB 的 `.sog`，按用户的话
  「不要在这个场景加载，否则会爆炸显存」。它**放在工程外面**
  （`C:\Users\WY157\Desktop\GODOT\_arisu_assets\shop_raw.sog`）——
  放进 `res://` 会被 `gdgs` 导入插件烘焙成 2.47 GB 的 `.res`（§1.13 坑⑧，血泪）。
  `Shop/SplatSlot` 是个空节点，以后单独做**按需流式加载**再往里塞。
- 自检：`_probe_shop.gd` **16 项全过** —— 长 = 2 × 小屋长、整间在平台外、
  7 条地板射线都命中 y = 0（含 z = ±19 两条，验证铺满平台同深）、
  地板尽头之外仍是虚空、1.2 m 门洞通、西墙挡人、玻璃挡人、
  26 对网格/碰撞盒尺寸与位置一致、招牌字 =「柴关电脑城」（2026-10-26 从「天使24」改名）。
  出图 `_arisu_captures/_shop/90_front.png`…`93_door.png`。
- **2026-10-21 第二轮（用户：z-fighting / 好点的收银台 / 小空进店 / 署名）**：
  - **z-fighting** 的根因是**面贴面**：墙顶 2.50 与屋顶底面 2.50 同面、墙底 0.00 与地板顶面
    0.00 同面、门柱顶 2.30 与横梁底 2.30 同面。治法：`TUCK = 0.02` —— 凡是贴在一起的两个
    箱子一律**互相插进去 2 cm**（墙上下各伸 2 cm、门柱/玻璃插进横梁、家具沉进地板）。
    墙架原本还**捅穿了东墙内表面**（外沿 6.55 > 6.40），从店里看是一排锯齿，已退到离墙 2 cm。
  - **收银台**重做成六件：踢脚（内缩）→ 橡木柜体 → 浅色前脸嵌板 + 两道钢压条 →
    1.04 m 台面（前后各出檐 7 cm）→ 前台不锈钢压条 → 收银机（底座/屏幕/键盘）+ 刷卡机 +
    铜铃 + 墙架。柜体从「贴东墙」挪到 x = 4.90，给店员留出站位。
  - **店员小空**（Sora）：`小空1donzuo.blend`（作者 **薛定谔的小问号**）用 Blender 5.0
    无头导出 `models/npc/sora/sora.glb`（脚本 `tools/export_sora_glb.py`）。338 骨、1.55 m、
    站在柜台后 x = 5.86 朝 −X。待机是程序化的（`scripts/shop_clerk.gd` 整只模型轻晃 ±1.1°）。
  - ⚠️ 她那套 Maya rig 导成 glTF 后**变形骨不是链式父子**（`hand.l → forearm.l → c_traj`），
    在 Godot 里掰不动骨头，所以保持 A-pose；**好在双手 0.89 / 0.69 m 低于台面 1.04 m**，
    被柜台整整齐齐挡住。要别的姿势得回 Blender 做。
  - 自检：`_probe_shop.gd` **19 项全过**（新增 3 条：模型加载、身高 1.55 m、双手在台面以下）。
  - 署名：`CREDITS.md` 与 `scripts/credits.gd` 都登记了「薛定谔的小问号」；
    `models/npc/**` 在 `.gitignore` 里，模型不随仓库分发。

---

## 1.17 ⚠️ 手里拿什么：BA 素材是**用「骨的 scale」藏道具**的

用户报：「为什么小桃小绿**行走动作是拿游戏机的**，还有好多角色**行走也没有拿枪了**」。

> **后话（第二次翻）**：全用 `Move_Ing` 的代价是「走路 = 跑步的**姿势**放慢到 0.46 倍」，
> 上身前倾是跑步那一下，用户觉得别扭，要求**改回真正的走路动作**：
> 「走路动作还是改回来吧」。所以现在 `anim_driver.gd` 又回到了三分支
> `Normal_Idle` / `Cafe_Walk`（低于 `WALK_THRESHOLD = 2.8`）/ `Move_Ing`，
> **已知代价重现：走路时武器被素材缩没了**。下面这一整节仍然成立 ——
> 它解释的是「为什么换个 clip 就看不见枪了」，不是「该怎么选 clip」。
> 要再翻回「全用战斗动画」，改 `CYCLE_SPEED` + `_update_locomotion()` 两处即可。

### 先量，再猜

`scripts/_probe_companion_anim.gd` 把 8 个模型（主角 + 七名同伴）的 clip 清单、
以及**每条循环动画对「道具骨」做了什么**全打出来。结论很清楚：

1. **clip 一条都不缺** —— 8 个模型都自带 `Normal_Idle` / `Cafe_Walk` / `Move_Ing` /
   `Normal_Attack_Ing` / `Normal_Reload`（个别 30~38 条，只是多了跪姿/胜利那些）。
   所以**不是挑错了 clip、也不是枪没挂上**。
2. **道具是「把骨的 scale 缩到 ≈0」藏起来的**（不是 `visible`、不是 blend shape）。
3. `Cafe_Walk`（咖啡厅漫步）在**每一个**模型里都把武器骨缩到 ≈0：

| | `Cafe_Walk` 里武器骨 scale.x 最小 | `Move_Ing` 里同一根骨 |
|---|---|---|
| 爱丽丝（主角） | **0.038** | 1.000 |
| 未花 | **0.020** | 0.900 |
| 优香 | **0.143 + 0.107**（左右各一把） | 1.000 |
| 诺亚 | **0.001** | 1.100 |
| 小桃 | **0.000** | 1.000 |
| 小绿 | **0.000** | 1.000 |
| 柚子 | **0.020** | 1.000 |
| 凯伊 | **0.001** | 0.900 |

⇒ **「走路不拿枪」是素材本身的设计**：BA 的 `Cafe_*` 是**咖啡厅模式**的动画，
在咖啡厅里当然不拿枪；小桃/小绿在那个姿势里手里那个「游戏机」就是她们的招牌道具。
这也解释了为什么只有她们俩「拿游戏机」—— 那是角色道具，不是动画挑错了。

### 试过并否掉的修法（有对照图）

把 `Cafe_Walk` 复制一份、把「`Move_Ing` 里显示、`Cafe_Walk` 里藏起来」的骨 scale
改回 1.0（想保住漫步步态、只把枪补回身上）。**枪确实回来了，但是挂在身侧的**，
两只手还在胸前捧着游戏机 —— 那件道具**不在武器骨下**，改 scale 抠不掉它。
四种候选（A 原样 / B 补武器 / C 用 `Move_Ing` 降速 / D 战斗待机）的对照渲染见
`scripts/_probe_armed_walk_shot.gd`，输出在 `_arisu_captures/_armedwalk/`
（上排正面、下排转 40°，一眼看出 B 不行、C 两只手都在枪上）。

> 顺便踩到一个**浮点门槛**的坑：判「这根骨在 `Move_Ing` 里是显示的」原本写
> `>= 0.9`，而未花的武器骨正好是 **0.900**，存下来略小于 0.9 ⇒ 整根骨被跳过、
> B 列看起来和 A 列一模一样，白看一轮。门槛放到 0.5 才对。

### 采用的修法：**整局都只用战斗动画**

```gdscript
const CYCLE_SPEED := { "Normal_Idle": 0.0, "Move_Ing": 5.2 }   # Cafe_Walk 删掉
const IDLE_SPEED := 0.15
# speed_scale = clamp(速度 / 5.2, 0.25, 2.0)   ← 走 / 跑 / 蹲 / 开镜 全靠它区分
```

- **主角和七名同伴一起改**（同一个 `AnimDriver`），所以「好多角色」一次修完；
- **步幅仍然吻合**（这是 `speed_scale` 的本职）：`Move_Ing` 标称 5.2 m/s、
  一个循环 3.47 m；走 2.4 m/s 播 0.46 倍 ⇒ 一个循环仍是 3.48 m，脚不打滑。
  代价只是「走路用的是跑步的**姿势**」——上身前倾是跑步那一下；
- `SPEED_SCALE_MIN` 从 0.35 放到 **0.25**：蹲行 1.3 m/s 现在也走 `Move_Ing`，
  1.3/5.2 = 0.25，卡在 0.35 会让脚比地面快 40%；
- 这也正是 BA 自己的做法：战斗里只有 `Move_Ing`，`Cafe_*` 只在咖啡厅界面出现。

> **⚠️ 这一条后来被推翻了两次，当前状态看这里（2026-10-18）：**
> 用户看过「走路 = 跑步姿势放慢 0.46 倍」之后要求换回真正的走路动作，于是
> `_update_locomotion()` 现在是 `Normal_Idle` / `Cafe_Walk`（< `WALK_THRESHOLD` 2.8）/
> `Move_Ing` 三档，代价是**只走时看不到枪**（`Cafe_Walk` 把武器骨缩到 0，上表）。
> 但 **走打开火**在第三轮又改回「慢速跑打整身动作」（`RunFire_Ing`，0.46 倍）——
> 因为走打要有枪。两条要求并不冲突：**只走不变，走打有枪**。
> 详见 §1.20「第四轮 / 第五轮」与下面「门槛」那条注。

### 守着它的断言

- `_verify_move_feel.gd` 第 1 节：**「走路 2.40 m/s 播的是 `Move_Ing`、播放速率
  0.46（≈ 2.4 / 5.2）」** —— 这条原来写的是「走路速度必须低于动画阈值」（正好反了）。
  ⚠️ 读法上有个坑：必须**注入速度后当场读**，一旦让过一个物理帧，
  `player.gd` 会用**真实速度**再调一次 `set_locomotion()`，注入值被冲掉
  （第一版量到 0.25 —— 那是人已经停下、速度掉到 1.3 时的速率）。
- `_verify_companion.gd` 第 1 节：七只都**必须**有 `Normal_Idle` + `Move_Ing`
  （以前查的是 `Cafe_Walk`，那正是「查了个不用的动画」）。
- `scripts/_probe_companion_anim.gd`（量 clip 与道具骨）与
  `scripts/_probe_armed_walk_shot.gd`（四种候选的对照图）都留在仓库里，
  换模型（再加同伴）时先跑前者。

---

## 1.18 ⚠️ 开火 / 换弹只叠**上半身**（跑打时腿要还在跑）

用户报：「开枪跑打时为什么角色脚不动，需要**静止开枪不动**，但是**跑步开枪脚还是要动**」。

### 病根：一次性动作是**整身**切的

`request_fire()` 原来把**整个** `AnimationPlayer` 切到 `Normal_Attack_Ing`，而这条动作是
**全骨架**的 —— 实测（`scripts/_probe_attack_clip.gd`）：

| 模型 | `Normal_Attack_Ing` 轨道 | 其中下半身（thigh/calf/foot/toe/pelvis/skirt…） | 「移动有、攻击没有」的骨 |
|---|---|---|---|
| 爱丽丝（主角） | 228 | **48 根** | 0 根 |
| 小桃 | 220 | **46 根** | 0 根 |
| 优香 | 155 | **26 根** | 0 根 |

⇒ 开火那一秒腿也被它按住，人在地上滑。**两条动作覆盖的骨完全一样**，所以也不能靠
「谁的轨道少」来偷懒。

### 修法：叠加层分**两层**（静止 / 移动）

```
基础层 player      ：Normal_Idle / Move_Ing          —— 每帧写**全部**骨（包括腿）
叠加层 UpperBody   ：开火 / 换弹的副本，只删**下半身**轨道 —— 站定开火用（站桩姿势完整保留）
叠加层 UpperBodyMove：再删**躯干**（spine / chest）轨道   —— 跑打开火用（躯干保持跑步前倾）
                     两层 process_priority 都是 1 ⇒ **后写、赢**；同一时刻只播一层
                     （选哪层见 §1.20 的 active_upper_layer()）
```

三条都是量出来的：

1. **不能用 `AnimationTree`** —— 它在这份骨架上根本不驱动骨骼（§1.7，逐帧截图 0 像素差异），
   所以官方那条「Blend2 + 骨骼遮罩」的路走不通；
2. `AnimationPlayer` **没有逐轨道遮罩**，但**两个播放器写同一具骨架时后写的赢** ——
   于是「下半身只有基础层写、上半身两层都写，叠加层后处理」正好拼出想要的叠加；
3. 因为动作是全骨架的，**必须先滤掉下半身**（实测爱丽丝一条动作滤掉 57 条轨道：
   228 → 171，滤完下半身轨道 **0 条**）。

`set_locomotion()` 里那句 `or state != State.LOCOMOTION` 也一并删了 —— 就是它让
「开火期间基础层停止更新」的（兜底路径仍然保留互斥，否则会把正在播的一次性动作顶掉）。

### 实测（`_verify_attack_move.gd`，量的是一只脚在**骨架局部空间**里的往返，米）

| | 脚往返 | 说明 |
|---|---|---|
| 站定（对照） | 0.014 | 本来就不动 |
| **站定 + 开火** | **0.013** | 用户要的那一半：**不动** ✓ |
| 跑（对照） | 0.228 | |
| **跑 + 开火** | **0.418** | 用户要的另一半：**还在跑** ✓ |
| 跑 + 换弹 | 0.402 | 同一个毛病，同一套修法 ✓ |

同一窗口里右手挪了 **0.094 m**（≥ 0.08）—— 证明站定开火时叠加层**真的在写上半身**，
不是「什么都没播」。另外：跑动开火时基础层仍是 `Move_Ing`、跑速仍是 6.80 m/s。

### 两个坑

1. **`_ready()` 里 `add_child()` 会失败，而且是静默的。**
   父节点那一刻「正忙」（`Parent node is busy setting up children`）⇒ 叠加层**没进树**
   ⇒ 它一帧都不更新 ⇒ 上半身根本没叠上去，而且 `animation_finished` 永远不来
   （状态卡在 `Fire`，**再也开不了下一枪**）。本喵第一版就是这样：7 条结构断言全绿，
   只有「站定开火时右手在不在动」那条红了才露馅。
   修法：库先装好、`host.add_child.call_deferred(upper)`；`_play_once()` 再要求
   `upper.is_inside_tree()`，没进树就走兜底（整体播），**状态机永远能往前走**。
   > 同一个坑 `companion_gun.gd` 的文件头也记着（特效根节点那一段），是这个工程的常客。
2. **别用 `get_animation_library("")` 去拿「默认库」**：新建的 `AnimationPlayer`
   **没有**默认库，那句会返回 null 并连报 9 条 ERROR。直接
   `AnimationLibrary.new()` + `add_animation_library(&"", lib)` 才对。

---

## 1.19 ⚠️ Boss 血条的像素圆角**不随血量缩水**（`ProgressBar` 会把贴图拉伸）

用户报：「血条有时候会回退到长方形没有圆边」。

### 先量那张截图

`_godot_editor_data/_inspect_bar_bug.py` 把用户给的图逐像素打出来，两根条一对比就清楚了：

| | 左端帽的形状 |
|---|---|
| 满血那条 | **4 列**由暗到亮的过渡（每列 2 物理 px），再往右是平色 |
| 掉血那条 | **只剩 1 列**，右端是平头 |

（顺带解出那张图是 2.22 倍下采样：`546 逻辑 px` 的条、每源列 2 px ⇒ 原图 1 物理 px
≈ 1.4822 逻辑 px，也就是 1440p 那档的 `canvas_items` 缩放。）

### 病根：帽是**烤在贴图两端**的，而贴图会被拉伸

`ProgressBar` 把 `fill` 样式盒**整张拉伸**进「按血量缩短后的矩形」——既不裁剪、
也不给帽保留最小宽度。`mc_bar_texture()` 的像素圆角正好烤在贴图两端，于是
**帽宽 ∝ 血量比例**。`_probe_boss_bar_caps.gd` 画了老写法四档血量，逐像素量帽宽：

| 血量 | 100% | 50% | 25% | 6% |
|---|---|---|---|---|
| 帽宽（老写法） | 9 px | **5 px** | **2 px** | **1 px** ← 就是「长方形」 |

### 修法：九宫格 + 把贴图**横向烘大**

给 `StyleBoxTexture` 设 `texture_margin_left/right` 让帽不参与拉伸。**但有个坑**：

> ⚠️ 实测九宫格的边距是**按源像素 1:1** 画的。给 182 px 宽的贴图设 12，
> 屏幕上只有 **4 px**（真正有色的源列数）—— 帽反而更小。

所以 `UiSkin.mc_bar_style(bright, progress, cap_px)` 先按 `cap_px / 4` **横向烘焙**
（本工程 3 倍 ⇒ 贴图 182×5 → 546×5），再设边距 `= 4 * hscale = 12`。
帽宽这时恰好等于满血时的大小，且**与血量无关**。调用方只有
`hud.gd::_add_boss_row()`，传 `UiSkin.mc_bar_cap_px(BOSS_BAR_WIDTH)`。
槽（background）用同一套参数，于是满血时两者的圆角**完全重合**。

**竖向不能开九宫格**：`mc_bar_texture` 是 5 行的，竖向开九宫格就变成
「上下各 1 行占 1 逻辑 px、中间 3 行挤在剩下的高度里」，五行比例直接散掉。

### 实测（`_verify_bar_caps.gd`，SubViewport 真渲染后逐像素量）

| 血量 | 100% | 50% | 25% | 6% |
|---|---|---|---|---|
| 老写法 | 9 | 5 | 2 | 1 |
| **新写法** | **9** | **9** | **9** | **9** |

顶行（有像素圆角缺口的那行）的透明缺口也恒为 3 px。**满血的像素行与改前逐位相同**
—— 也就是「只修了坏掉的那些帧，好的一帧没动」。反向对照写进了自检：
老写法半血时必须量得到缩水，否则说明这条断言根本没在测东西。

### ⚠️ 顺带发现：条其实有 **27** 逻辑 px 高

`hud.gd` 的 `BOSS_BAR_HEIGHT = 12` 是**死代码** —— `Control.size` 会被
`get_combined_minimum_size()` 顶回去，`ProgressBar`（`show_percentage = false` 也一样）
的最小高度约 27 px，所以条一直是 27 高、每行 5.4 px。
用户那张截图的「18 物理 px」正是 27 × 1.4822 ÷ 2.22 的结果，两边对得上。
这次**没动它**（用户报的是圆角，不是粗细）；要压到 12 得给
`bar.add_theme_font_size_override("font_size", …)` 之类把最小高度打下去，届时再单独量。

### 自检与探针

- `scripts/_verify_bar_caps.gd`（19 项，已进全量回归）：
  样式盒结构（贴图 546×5、边距 12 / 竖向 0、两轴 STRETCH）、四档血量的帽宽与缺口、
  满血逐位不变、反向对照、真 HUD 的 `BossBar0/1` 确实挂着这套样式盒。
- `scripts/_probe_boss_bar_caps.gd`：机制 + 四档血量的**像素块**（哪一列是什么色都打出来）。

---

## 1.20 ⚠️ 跑打开火不许把躯干**掰成站桩**（叠加层要分两层）

用户报：「跑打确实腿动了但是感觉身体倾斜了好多」。

### 先量「倾斜」到底在哪根骨上

`scripts/_probe_fire_lean.gd` 逐骨量「骨的上轴与骨架上轴的夹角」，四种情况各采样：

| 骨 | 站定 | 跑 | 跑 + 开火 | 站定 + 开火 |
|---|---|---|---|---|
| `Bip001 Spine1`（胸椎） | 12.8° | **45.5°** | **71.7°** | 12.9° |

换成**上轴向量**看得更直白：

```
Bip001 Spine1  只跑（Move_Ing）        (0.62, −0.76, −0.20)
               跑 + 开火（只滤下半身）  (0.97, +0.25, −0.03)   ← 两者差 65°
```

**病根**：`Normal_Attack_Ing` 是**站桩**开火的动作，它的脊椎 / 胸是按「站着」摆的。
§1.18 只滤了下半身，于是开火那一瞬间，上半身会从「跑步的前倾」**弹成**「站桩的坐姿」
——腿还在跑，上身却站直了，看着就是被掰了一下。

### 修法：两层叠加，按当时速度选一层

```
UpperBody      只滤下半身        → **站定开火**用：素材里的站桩姿势（上一轮明确要的）完整保留
UpperBodyMove  再滤 spine/chest  → **跑打开火**用：躯干保持 Move_Ing 的前倾
```

`active_upper_layer()` 按 `_speed > IDLE_SPEED` 选层。**原来只在 `_play_once()` 那一帧
选一次、这一发播完都不换层 —— 这是个坑，见下面「中途换层」那一节。** 现在由
`_migrate_upper_layer()` 每帧跟着 `_speed` 走。两层都挂在同一个 `root_node` 上、
`process_priority` 都是 1。

开火动作 **228 → 171 条**（静止层）/ **167 条**（移动层），两层下半身轨道都是 0。

### 实测（`_verify_attack_move.gd` 第 7 节）

判据是**自校准**的：先把「只跑」一个周期的胸椎上轴收成一个**姿势集**，
再量「跑打开火」每个采样到那个集合的最小夹角（最大的那个）。

| | 胸椎离「只跑」姿势集的最大偏离 |
|---|---|
| **改后**（移动层滤掉躯干） | **1.3°** |
| 改前（只滤下半身） | **39.6°** ← 用户看到的「身体倾斜了好多」 |
| 站定开火 vs 待机 | 21.2° ← 站桩姿势**照样**在演，没被吃掉 |

改前那一行是**反向对照**：把 `upper_move` 摘掉再量一次，必须能红。
腿的两半完全没受影响：站定开火脚 0.013 m（不动）、跑打开火脚 0.393 m（还在跑）。

### ⚠️ 「选一次」是个坑：站着扣扳机再起跑，整段连射都锁在站桩层

用户报「跑打的身体后仰**还没改完**」。把速度扫描（`_probe_fire_speed_sweep.gd`）
和「先开火、再起跑」的时序探针（`_probe_fire_then_run.gd`）摆在一起，病灶才露出来：

层是**开火那一帧**按 `_speed` 选的，选完这一发（1.07 s）就定死了。而最典型的跑打起手
恰恰是「**站着扣扳机 → 立刻按 Shift**」：第一枪响起时速度还是 0，于是选中站桩层
`UpperBody`（含脊椎 / 颈 / 头），接下来人已经 6.8 m/s 在跑了，躯干却**整段**还被
站桩姿势按着。

实测躯干 up（`head − pelvis` 与世界上方向夹角余弦，1.0 = 完全直立）：

| 时刻（先开火、第 10 帧起跑） | 改前 | 改后 |
|---|---|---|
| 开火前（站着） | 0.984 | 0.984 |
| 开火中（还没跑） | 0.973 | 0.973 |
| 跑起来 +15 帧 | **0.970** ← 锁住 | **0.899** |
| 跑起来 +30 帧 | **0.958** | **0.892** |
| 跑起来 +45 帧 | **0.964** | **0.894** |
| 对照：跑着 + 开火 | 0.887 ~ 0.907 | 同左 |

改前那三行和「只跑」（0.904）差 0.06~0.07 —— 就是用户看到的「跑起来身体还后仰着」。
到 +60 帧才掉回 0.919，是因为那一发**播完了**、叠加层被收掉，不是换层换对了。

修法：`_migrate_upper_layer()`。`set_locomotion()` 每帧先看「正在播的这一发该用哪一层」，
不对就**无缝搬过去** —— 同一条 clip、同一个 `current_animation_position`、同一个
`speed_scale`，`play(..., 0.0)` 淡入给 0，中间不留帧。搬完 `migrations += 1`（自检用）。
`stop()` 不会发 `animation_finished`，所以搬层不会误触发收招。

> ⚠️ 走路速度（0.8~2.4 m/s）下还有一个 **+16~18°** 的读数（`_probe_fire_speed_sweep.gd`），
> 但 `_probe_fire_layer_who.gd` 在同一速度同一时序下量到的骨头高度是**直立**的
> （head y 0.550 / pelvis 0.256），两者矛盾，**尚未定论**；叠加层里确实一条躯干轨道都没有，
> 而基础层 `Cafe_Walk` 在开火期间没换过，所以更可能是扫描探针的读数时序问题。
> 真要动之前先把这个矛盾量清楚。

### 第二轮：不是脊椎，是**剪影** —— 移动层连手臂和武器一起滤

「中途换层」修完，躯干数据已经是 0.902 vs 0.899（改前 0.970 锁住），可用户还是说
「还是没变呢」。把**冻结相位**下的逐骨夹角按组摊开，才看清第二层原因：

| 组 | 改手臂/武器前 | 现在 |
|---|---|---|
| 躯干 | 0.0° | 0.0° |
| 手臂 | 0.0°（已滤） | 0.0° |
| **武器** | **140.8°** ← 枪被再拧一大角度 | **0.0°** |
| 头发 | 116.4° | 116.4° |
| 脸 | 15.2° | 15.2° |

武器骨是**挂在右手指下**的：手臂已经由 `Move_Ing` 提供，若还让站桩层把武器骨再转一遍，
枪就相对新的手姿再拧一个大角度（`bone_magazine` 140.8°、`bone_Railgunup_part_04` 93.1°）。
那一大块白枪斜在身后，就是「后仰」剪影最显眼的一笔 —— **变的是轮廓，不是脊椎**。

所以移动层（`UpperBodyMove`）现在滤 **躯干 + 手臂 + 武器** 三组
（`TRUNK_KEYWORDS` / `ARM_KEYWORDS` / `WEAPON_KEYWORDS`，实测 20 + 104 条），
只剩头发 / 眼 / 领子 / 领带 / 挂饰在动。

**跑打开火 = 跑步姿势 + 枪口火光 + 头发飘**，逐骨保证：躯干 / 手臂 / 武器全 0.0°。
代价：跑打时**没有开火手臂动作**了（这是刻意的取舍）。站定开火不受影响 ——
反向对照「站定待机 vs 站定开火」仍然是躯干 18.9° / 手臂 40.0° / 武器 133.4°，
说明站桩姿势一点没被吃掉。

判据探针：`scripts/_probe_upper_freeze.gd`（冻结 `Move_Ing` 在同一帧，只接叠加层，
按 躯干/手臂/武器/头发/脸/其它 六组各自报最大夹角）。

### 第三轮：**别叠了，做一条整身动作**（2026-10-17 定案）

两轮都修完，用户还是「跑打只能这样子了」——于是改成：

> **「单独做一个跑步加开火的动画，而不是叠加动画」**

生成脚本 `..\_blender_arisu\seed_runfire.py`（Blender 5.0，无头跑）把两条现成动作
拼成一条 `RunFire_Ing`：

| 部分 | 来自 | 帧映射 |
|---|---|---|
| 骨盆 / 腿 / 裙摆 / 头发 / 眼 / **脊椎 / 颈 / 头** | `Move_Ing` | `f % 16` |
| 锁骨 / 上臂 / 前臂 / 手 / 手指 / 领带 / **整把枪** | `Normal_Attack_Ing` | `f` |

> ⚠️ 上面第二行是**第一版**的拼法。2026-10-18 之后默认改成**也取 `Move_Ing`**
> （`--arms=run`），因为素材那套开火姿势的枪是斜的 —— 见下面「第四轮」。

`Move_Ing` 16 帧、`Normal_Attack_Ing` 64 帧，**64 = 4 × 16**，所以 0~64 帧的新动作
正好是「四个跑步周期里开完一枪」，长度 2.667 s。

三个坑，都是量出来的：

1. **脊椎不能跟开火走**。开火是站桩的，脊椎带上身后仰；跑步本身前倾，两个一叠就是
   第一轮那个「后仰」。所以脊椎/颈/头留在跑步那边 —— 拼完躯干与 `Move_Ing` 同向。
2. **手臂只搬局部旋转会让枪口往下扎**。手臂是锁骨的子骨，躯干前倾之后局部旋转照抄
   → 枪跟着低头。修法：只把**两根锁骨**的世界朝向锁回开火那一帧（`--aim=lock`，默认开），
   整条手臂靠父子关系一起回到「枪指前方」。
3. **`Bip001_Weapon` 是根级骨**（世界坐标动画）。直接把开火那几帧的世界矩阵搬过来，
   人一前倾枪就留在原地跟手脱开（第一版渲染：枪飘在镜头前面 1 m）。改成
   「跟着持枪手走、保留开火时的相对位姿」——持枪手由此判定：握把骨
   `bone_Railgunup_Hand` 到左手 **0.074 m** / 到右手 **0.439 m** → 左手。

另外这条动作是用**未修正的** `Move_Ing` 拼的（前倾修正在 Godot 加载时才做），
所以并进动作库之后要补同一批 delta（`PoseFix.fix_extra_run_clip()`，5 根骨 380 帧）——
不补的话跑打开火时胸椎离「只跑」的姿势集 **15.6°**，补完 **1.7°**。

#### 第四轮：枪**不能朝前**——因为素材里的「开火」姿势本来就不朝前

用户 2026-10-18：「跑打时怎枪不是朝前的」。

先把「枪管朝向」定义成两个点的连线（`bone_Railgun_Muzzle_01` − `bone_magazine`），
再和**角色前方**比。角色前方在骨架空间是 `+X`（`build_anim.py` 里 `FWD = (1,0,0)`）。
用 `..\_blender_arisu\probe_gun_aim.py` 逐帧打表：

| 动作 | 枪管离正前方 |
|---|---|
| `Move_Ing`（跑） | **3.0° ~ 13°**，俯仰 ≈ 0° |
| `Normal_Attack_Ing`（开火） | **67° ~ 98°** —— 斜抱在胸前，枪口指向她的左前方 |
| `Normal_Idle`（待机） | 85° ~ 87°（就是横抱在身前） |

也就是说：**拼错不是原因，素材里根本没有「举枪朝前」的姿势**。前一轮按「手臂取开火」
拼出来的跑打，自然把那个斜抱姿势一起搬过去了。

修法：`seed_runfire.py` 加 `--arms=run`，**手臂 / 手 / 枪全部取 `Move_Ing`**（默认为此）。
量到的结果（`_probe_gun_clip_angle.gd`，同一个 `AnimationPlayer` 里逐帧 seek）：

| | 枪管离正前方 |
|---|---|
| 跑打 `RunFire_Ing` | **3.5° ~ 10.3°** ✓ |
| 对照：开火动作本身 | 70° ~ 79°（素材如此） |

代价说清楚：这条动作的**上半身就是跑步姿势**（端枪跑），没有「扣扳机的开火动作」——
因为素材里没有一套朝前开枪的手臂。想要更帅的话，得在 Blender 里手 K 一段。

管线（glb 不进 git，`.gitignore` 里本来就有 `/models/*.glb`）：

```
blender -b --factory-startup --python _blender_arisu/seed_runfire.py -- --export
    → models/RunFire.glb      只有骨架 + 一条动作（0 网格，1 MB）
godot --headless --path _arisu_learn --import        # 生成 .import
```

参数（都放在 `--` 之后）：

| 参数 | 作用 |
|---|---|
| `--export` | 导出 `models/RunFire.glb` |
| `--arms=attack` | 手臂/枪改回「取开火动作」（= 斜抱枪，仅作 A/B） |
| `--arms=run`（默认） | 手臂/枪取跑步动作（**枪朝前**） |
| `--trunk=attack` | 脊椎/颈/头也取开火（A/B） |
| `--aim=free` | 不锁锁骨世界朝向 |
| `--lock=head` | 头也锁世界朝向 |

脚本跑完会打印自检：「枪管离正前方最远 X°（判据 < 20°）」。

#### 第五轮：**在游戏里**把枪管掰到准星（2026-10-18）

第四轮之后仍然不对，用户：「跑打攻击时武器还是歪着的，没对齐准星」。
用 `_probe_aim_cross.gd` 在**游戏里**量（枪管 = `muzzle − magazine`，比的是
**相机前向** = 准星；角色前向 `model_root.basis.z` 与准星实测 **0°**）：

| 状态 | 基础层 | 枪管偏航 | 枪管俯仰 |
|---|---|---|---|
| 只跑 | `Move_Ing` | 30° | −11° |
| 跑打 | `RunFire_Ing` | **42°** | −20° |
| 只走 | `Cafe_Walk` | 127°（**枪被缩到 0**，数字没意义） | −29° |
| 走打（改前） | `Cafe_Walk` + 叠加层 | 31°（**枪被缩到 0.04 = 看不见**） | −29° |

Blender 那边量的是「离骨架 `+X` 5.1°」，在游戏里却是 42° —— 因为
**骨架 `+X` 本身就不是角色的视觉前向**（实测它离准星 35~41°，每个动作还不一样：
根骨 `Bip001` 是**世界空间动画**，它把骨架节点那 180° 反过来写了一遍，武器骨是
根级骨、不跟着这条链走）。所以**只在 Blender 里对准是不够的，必须在游戏里量、在
游戏里掰**。

修法：`AnimDriver._aim_gun()` —— 每帧把 `Bip001_Weapon` **绕它自己的原点（握把）**
转一个最小旋转，让枪管指向相机前向；`process_priority = 100`（比两个叠加层还大，
等动画写完再掰），权重用 `gun_aim_speed = 14`（≈0.07 s）平滑。
**只在整身跑打那条动作在播时掰**（跑打 / 走打）：站定开火是叠加层，素材那套姿势
把枪抱在胸前 70~98°，硬掰会让两只手整个离开枪，所以不动它。

改后（`_verify_attack_move.gd` §3 / §3b，全 PASS）：

| | 枪管离准星 |
|---|---|
| 跑打 | **0.0°**（改前 42°） |
| 走打 | **0.0°**（改前没枪） |

出图：`_arisu_captures/_aimcross/`（四种状态的用户视角 + 三个侧面机位）。

#### 第六轮：弹道起点偏右 + 走打「右倾」（2026-10-18）

用户：「走打还是很奇怪，右倾了一点，跑打子弹发射的点不在枪口上，偏右了」。

**① 弹道起点偏右：一帧的滞后。**
`Weapon._process()` 每帧把 `Muzzle` 标记摆到 `bone_Railgun_Muzzle_03` 的姿势上，
而它的默认 `process_priority` 是 0 —— **早于** `AnimDriver`（100）掰枪骨。
于是标记永远停在「掰之前」的枪口上：枪管被掰 42° 时，枪口离握把约 0.5 m，
一甩就是 **0.3 m 以上**，看起来就是「子弹从枪右边冒出来」。
修法：`weapon.gd` 的 `process_priority = 110`（比掰枪更晚），并且
`_fire_raycast()` 开头**当场**再同步一次 —— 开枪那一帧一定是准的。

**② 走打「右倾」：枪在手里自转 = 视觉上歪出身子。**
第五轮只转枪骨，等于让枪**在手里自转**：手还停在素材的抱枪位，枪管却已经甩到
身前 —— 整把枪看着挂在身子右边。现在改成**手臂 + 枪作为一个刚体绕肩转**：
先把两只锁骨按同一个世界旋转 `q` 转过去（整条臂链跟着摆，肘/腕/指保持素材姿势），
再把枪「按转完之后那只手」重新挂上（`hand⁻¹ · gun` 的相对位姿原样保留）、
朝向另外用 `q` 转一次。枪管仍对准准星，而枪与手的相对位姿和素材一模一样。

| 判据（`_verify_attack_move` §3 / §3b，41 项全 PASS） | 结果 |
|---|---|
| 跑打 枪管离准星 | 0.0° |
| 跑打 弹道起点离视觉枪口 | **0.000 m**（改前 0.3+ m） |
| 走打 枪管离准星 / speed_scale / 脚 | 0.0° / 0.46 / 0.336 m |

出图：`_arisu_captures/_walklook/`（白天平台上，走打 / 跑打 × 用户视角 / 侧面 / 背后俯视）。

#### 第七轮：**松开扳机不许再演 5.8 秒**、掰枪的中心要放在**手上**（2026-10-18）

用户三条一起报：

> 「右倾」还在
> 仍然有很多问题，攻击一下后再开始走路会变成爱丽丝右转螃蟹平移
> 走路时攻击一次保持走路会触发右倾
> 最后为什么眼皮还在动，之前不是都删眼睛那儿的动画了吗

先量，再改。三条里**两条其实是同一个病**，第三条完全是另一回事。

**① 「右转螃蟹平移」= 时长，不是姿势。**

`RunFire_Ing` 是 4 个跑步周期拼的整身动作，长 **2.667 s**；走路时
`speed_scale = 2.4 / 5.2 = 0.46` ⇒ **点一下鼠标，攻击姿势要演 5.8 秒**。
`_on_finished()` 要等片子放完才收招，于是松手之后人还在「慢动作攻击」里往前走。

实测（`_probe_crab.gd`，走 → 走打 → 松手继续走，每 10 帧采一次）：

| 松手后第 N 帧 | clip | state | 两只脚的轴（相对角色右方向） |
|---|---|---|---|
| 50 / 100 / 150 / 200 / 250 | **仍是 `RunFire_Ing`** | **Fire** | **48°~115°** 来回摆 |
| 300（≈5 s） | `Cafe_Walk` | Locomotion | 70°~88° |
| 对照：只走 | `Cafe_Walk` | Locomotion | 70°~87° |

脚轴在正常走路里只在 70°~87° 之间小幅摆，而 5.8 秒的攻击姿势把它甩到 48°~115° ——
**腿在横着迈**，这就是「螃蟹平移」；身体又是慢动作的攻击姿势，就是「右转」。

修法：`Weapon.trigger_up()` → `AnimDriver.cancel_fire()`，只给
`FIRE_RELEASE_GRACE = 0.25 s` 的收招余韵，到点立刻 `_return_from_runfire()`。
**只对整身跑打生效**：站定开火走叠加层、本来就只有 1.07 s，砍到 0.25 s 会变成「抖一下」。
改后实测：松手 **< 20 帧**就回到 `Cafe_Walk`（改前要等 300 帧）。

**② 「右倾」= 掰枪的**旋转中心**放错了。**

三轮里试过三种掰法，前两种都被用户当场否掉：

| 做法 | 后果（用户原话） |
|---|---|
| 绕**枪骨自己的原点**转 | 「枪歪到身子右边」「子弹发射点偏右」 |
| 转**锁骨**，手臂 + 枪当刚体 | 「右倾了一点」「右倾还在」 |
| **只转枪，中心放在握枪的手上** ← 现在 | 待用户确认 |

根因：`Bip001_Weapon` 是**根级骨**（实测 `index 147`、`get_bone_parent = -1`），
它的原点是美术在骨架空间里摆的，离手 **0.223 m**（`_verify_attack_move` 量的）。
绕它转 42°，枪就被**平移** `2 · 0.223 · sin(21°) ≈ 0.16 m`，看着就是「歪到身子右边」；
而转锁骨是另一个极端：肩膀被拧走 42°，剪影整个右倾（枪还被抬到肩高）。

现在是 `_gun_pivot()`：取**两手连线上离枪骨原点最近的那个点**（双手持枪时握把就在
两手之间），绕它转 —— 握把点不动、肩膀不动，枪只是「在手里转向」。

| 判据（`_verify_attack_move.gd`，44 项全 PASS） | 结果 |
|---|---|
| 跑打 / 走打 枪管离准星 | 0.0° / 0.0° |
| 弹道起点离视觉枪口 | 0.000 m |
| 掰枪的旋转半径（枪骨 → 握枪的手） | **0.223 m**（≤ 0.25） |
| 松手 0.35 s 后 state / clip | `Locomotion` / `Cafe_Walk` |

**③ 「眼皮还在动」= 冻结表挑错了骨，而且后并进来的动作没被冻到。**

上一版 `PoseFix.freeze_eyelids()` 只删了四根（`eye_L/R_1/2`），`_verify_blink` 也确认
那四根一动不动 —— 但用户还是看见眼皮在动。逐骨量「相对头骨的最大旋转」
（`_probe_face_motion.gd`，播 150 帧）才知道：

| 骨 | Normal_Idle | 状态 |
|---|---|---|
| `Xtra_eyeblowL1` / `R1` | **19.71° / 19.70°** | ← 还在动的那一下 |
| `Xtra_eyeblowL2` / `R2` | 4.14° / 4.16° | |
| `bone_eye_D_*` | ≤ 3.14° | |
| `bone_Eyering_*` / `Xtra_eye*` | ≤ 0.81° | |
| `eye_L_1 / eye_R_1`（上一版删的） | 0.87° | ✓ 已经不动了 |

也就是**眨眼的主轨道挂在 `Xtra_eyeblow*` 上**（名字像眉毛，实际带着上睑那一圈），
删那四根等于没删到点上。第二处漏网：`RunFire_Ing` 是 `merge_glb()` **在冻结之后**
才并进来的，它自带 **7 条**眼睑轨道（`_verify_blink` 里「基础层残留 7 条」就是它）。

修法：冻结表扩到 **22 根**（眼睑 + 眉/上睑圈 + 眼周装饰；
`bone_Eyering_*` 六根**没有 `Bip001 ` 前缀**，写成带前缀会 `missing` 报出来），
并在 `merge_glb()` 之后**补冻一次**。实测 `_verify_blink`：

| 判据 | 结果 |
|---|---|
| 删掉的眼睑轨道 | **1222 条 / 27 个动作**（改前 216 条 / 27 个） |
| 三层播放器里的残留 | 0 条 |
| 22 根骨播 2 秒的最大变化 | **0.0000°**（判据 < 0.01°） |
| 三处骨名全找得到 | 22 / 22 |

> ⚠️ 顺带记一条**探针的坑**：`AnimDriver._process` 是 `INHERIT`，开场剧情一暂停
> 它就不跑 —— `_aim_gun()` 等于没生效。`_probe_walkfire_look.gd` 第一版没解除暂停，
> 拍出来的「走打」其实**没有瞄准修正**，白看了一轮。现在探针里都写了 `paused = false`。

#### 第八轮：走打**不套**整身跑打动作了（右倾/螃蟹的真凶在 0.46 倍）（2026-10-18）

第七轮改完用户仍然报同样三条：「走打还是右倾，攻击一下后再开始走路会变成
爱丽丝右转螃蟹平移仍然没有修复，为什么爱丽丝还在眨眼」。

前两轮的量法都有盲区，这一轮**换量法**：`_probe_live_fire.gd` 走**真输入**
（`Input.action_press`）＋**真武器链**（`Weapon.trigger_down()/trigger_up()`），
量和相机无关的**模型空间**量：

| 状态 | clip | 肩线 | 髋线 | 头相对骨盆 | 脚的横/纵位移比 |
|---|---|---|---|---|---|
| 只走 | `Cafe_Walk` | −0.6° | +0.2° | +0.2° | 0.05 |
| **走打（旧）** | `RunFire_Ing` @0.46 | **+14.1°** | +6.6° | **−22.5°** | **0.40** |
| 只跑 | `Move_Ing` | −7.8° | −18.4° | −8.6° | 0.19 |
| 跑打 | `RunFire_Ing` @1.31 | −10.5° | −19.8° | −7.1° | 0.21 |

（肩线 = 左右上臂骨连线在模型空间里相对水平面的仰角，正 = 左肩高。
 脚横/纵 = 脚在模型空间里每帧位移 `Σ|lateral| / Σ|forward|`，螃蟹时 → 1。）

**结论：跑打是正的（和只跑只差 2.7°），只有 0.46 倍下的走打歪。**
`RunFire_Ing` 的上半身来自**站桩开火**（侧身持枪），放慢到 46% 之后那个侧身
被拉成一个「一直往右拧着走」的定格 —— 用户说的「右倾」和「螃蟹」是同一个东西。

修法：**慢速开火不套那条整身动作**（`request_fire()` 的门槛重新分档）：

| 速度 | 开火时用什么 | 理由 |
|---|---|---|
| ≥ `WALK_THRESHOLD`(2.8) 跑 | 整身 `RunFire_Ing` | 实测姿势是正的，用户也没报过跑打 |
| `IDLE_SPEED`(0.15)~2.8 走 / 蹲 | **`Move_Ing`**（素材的持枪跑姿）＋ 只掰枪 | 肩线 −12.3°，和只跑差 3.3° |
| ≤ 0.15 站定 | 叠加层 `Normal_Attack_Ing` | 素材的站桩开火姿势 |

走路**不开火**仍然是 `Cafe_Walk`（用户从一开始就要「正常走路不变」）。
枪在走打里照样可见（`Move_Ing` 里武器骨 scale = 1.0，`Cafe_Walk` 才是 0.04）。

「攻击一下后再走路变螃蟹」这一条，除了上面那条主因，还有一层：
走打现在**没有「攻击动作要播完」这回事**了（`Move_Ing` 是循环的），
松扳机就是 `cancel_fire()` → 立刻回 `Cafe_Walk`，实测**第 15 帧**已经是走路
（第七轮那版要 30 帧，再往前是 **300 帧**）。

判据（`_verify_attack_move.gd` 新增 §3c，**50 项全 PASS**）：

| 判据 | 结果 |
|---|---|
| 走打开火时的 clip | `Move_Ing`（不是 `RunFire_Ing`） |
| 走打的肩线 vs 只跑 | **差 3.3°**（判据 < 6°；旧版 `RunFire@0.46` 是 23.1°） |
| 走打 枪管离准星 / 枪骨缩放 | 0.0° / 1.00 |
| 松手 0.35 s 后 | `Cafe_Walk` / `Locomotion` |

**眨眼：最后一个漏网是「眼球骨的平移」。**

上一轮把 22 根「眼 + 眉 + 眼周」骨的**旋转**都冻了、也确认 0.0000°，用户却还看见
眼睛在动。这一轮把 `get_bone_pose_scale()` / `get_bone_pose_position()` 也一起量
（`_probe_face_motion.gd`），才看见：

| 骨 | 旋转 | 缩放 | **平移（相对头骨）** |
|---|---|---|---|
| `Bip001 eye_R` | 0.04° | 0.000 | **0.0472 m** |
| `Bip001 eye_L` | 0.04° | 0.000 | **0.0371 m** |

眼睛在头里**平移了 4.7 cm** —— 那是眼球整体在动（眨眼/扫视），只量旋转永远看不出来。
把 `eye_L` / `eye_R` 也加进冻结表（共 **24 根**）之后：轨道 1331 条 / 27 个动作，
`worst` 从 19.71° 掉到 **0.0396°**（那 0.04° 是 `AnimationPlayer` 换片时把无轨道骨
恢复成缓存初始姿势的一下，肉眼无感，见 `_verify_blink.gd` 里 `STILL_TOL_DEG` 的注释）。

> 教训（已经写进 §9.5 坑 11）：判「这根骨到底动没动」，**旋转 / 平移 / 缩放三类轨道
> 都要量**。只在旋转上找，会漏掉整整一类「滑动式眨眼」，而且量表会给你一个
> 非常干净的 0.0000°。

#### 第九~十一轮：**「先开火一次，再走路就变成右侧身子螃蟹平移」**（2026-10-18）

用户这三轮只盯一件事：「先开火一次，在走路就变成这样子右侧身子螃蟹平移」。
前两轮改了「走打开火用什么动作」，但**一直在改错的那条路**。

**先按用户的操作顺序复现**（`_probe_fire_then_walk.gd`：站 → 点一下 → 再按 W）。
之前的探针都是「先走再开火」，而站着开火走的是**另一条代码路**：
`_play_once("Normal_Attack_Ing")` → 叠加层 `UpperBody`（含脊椎 / 颈 / 头）。

量出来（每 15 帧一行）：

| 时序 | state | 基础层 | 叠加层 | 肩线 |
|---|---|---|---|---|
| 站立点一下 | Fire | `Normal_Idle` | `Normal_Attack_Ing` @UpperBody | +1.0° |
| 松手后第 22 帧（已在走） | Fire | `Cafe_Walk` | 同上，已迁到 `UpperBodyMove` | +9.4° |
| 松手后第 37 帧 | Fire | `Cafe_Walk` | 同上 | **+13.5°** |
| 松手后第 67 帧（攻击演完） | Locomotion | `Cafe_Walk` | — | +1.0° |

即：**点一下之后那 1.07 s 里，腿已经在走，上半身还在演站桩开火**。
（同相位逐骨对比 `_probe_walk_attack_diff.gd`：躯干差异其实很小，最大的差异在
**头发** 27~60° —— 攻击动作的头发是另一套摆动，配上 1.07 s 的侧身手臂，
整体剪影就是「拧着走」。）

**修法一：走起来就收招。** `set_locomotion()` 里新增一条规则 ——
只要 `state == FIRE` 且速度 ≥ `IDLE_SPEED`（且这个角色有整身跑打动作）：
`_return_to_locomotion()`；扳机还按着就**接着**进走打 / 跑打。
所以「站着打一枪 → 立刻走」现在第 22 帧就是纯走路，没有那 1 秒的拧身。

**修法二：走打开火最终形态 = 走路腿 + 手臂层。**

| 试过的 | 问题 |
|---|---|
| `Cafe_Walk` + 站桩开火上半身 | 躯干被掰成侧身（「右倾」） |
| 整身 `RunFire_Ing` / `Move_Ing` 放慢到 0.46 | 腿变成 **0.69 Hz** 慢动作滑行（「螃蟹」） |
| **腿 `Cafe_Walk` + 手臂层**（现在） | — |

0.46 那条的病根是**节奏**：跑 `Move_Ing` 0.667 s 一个循环 ÷ 0.46 = **1.45 s（0.69 Hz）**，
而走 `Cafe_Walk` 1.25 s ÷ 1.5 = **0.83 s（1.2 Hz）**。用跑的腿去走 2.4 m/s，
脚在地上滑。所以：**腿用走路节奏，手臂和枪单独叠一层**（`ArmsCarry`：
`Move_Ing` 只留手臂 + 武器的轨道，倍速 0.8）。

⚠️ 手臂层**必须剔掉锁骨**：带着锁骨把 `Move_Ing` 的手臂叠到 `Cafe_Walk` 的脊椎上，
肩线会被抬到 **+10.7°**（只走 −1.0°）—— 锁骨一根就把整条手臂的**起点**搬了位置。
剔掉之后肩线 **−1.2°**，和只走一模一样。

实测（`_probe_live_fire.gd` + `_verify_attack_move.gd` §3b/§3c，**52 项全 PASS**）：

| 判据 | 只走 | 走打（新） |
|---|---|---|
| 肩线 | −1.1° | **−1.2°** |
| 头相对骨盆 | +0.2° | +0.1° |
| 脚横/纵位移比 | 0.05 | 0.06 |
| 腿的 `speed_scale` | 1.50 | 1.50（走路节奏） |
| 枪骨世界缩放 | 0.04（看不见） | **1.00（看得见）** |
| 枪骨离最近的手 | 0.110 m | 0.088 m（枪还在手里） |
| 枪管离准星 | — | 0.0° |

出图：`_arisu_captures/_walklook/1_walk_fire_front.png`（正面：**走路姿态 + 双手端枪在腰前**）、
`_afterfire/`（玩家视角：只走 / 开火后走 / 走稳）。

### 判「人有没有拧着走」要量三个角，少一个就会漏

这一轮把测量补齐了（都在**模型空间**里量，和相机无关）：

| 量 | 定义 | 正常走路 | 走打（新） |
|---|---|---|---|
| **侧倾** | 肩线（左右锁骨连线）相对水平面的仰角 | −0.3° | +0.3° |
| **扭转** | 肩线相对髋线在水平面里转了多少度 | −3.7° | +0.3° |
| **根骨偏航** | 根骨 `Bip001` 的局部欧拉 Y | 0.0° | 0.0° |

三个都是必须的：**侧倾**（roll）看得出「往右歪」，**扭转**（yaw）看得出「上身朝右、胯朝前」，
**根骨偏航**看得出「整个骨架被动作转了」——最后这一种最阴，因为
`_model_pos()` 之类的模型空间量**全都跟着骨架一起转**，在它们眼里永远是 0°。
（实测这具骨架的 `Bip001` 在所有动作里都是 0° —— 顺带也解释了
`root_tracks_removed` 为什么是 0：开火动作确实没有根骨轨道。）

⚠️ 肩线基准用**锁骨**，不能用上臂：上臂原点会跟着摆臂前后挪，
同一条走路量 30 帧能给出 −2.3° 和 +8.3° 两个值（摆臂污染）。
锁骨根部固定在胸上，才是干净的基准。

现在 `_verify_attack_move.gd` 多了一节 **§3d：完全按用户的原话复现**
（站着点一下真武器链 → 立刻按 W → 按住扳机走 → 松开），六条判据：
0.35 s 内回 `Locomotion`/`Cafe_Walk`、肩线差 < 6°、扭转差 < 6°、
按住时腿是 `Cafe_Walk` 且手臂层在播、枪骨缩放 > 0.5、枪离手 < 0.16 m。
**59 项全 PASS。**

> ⚠️ 顺带修了一条**假红**：`_verify_turnfire.gd` 原来用 `process_frame` 数「2 帧」，
> 而转身逻辑在 `_physics_process` 里 —— headless 渲染帧慢到 6 fps 时，一帧渲染能塞
> 10 个物理步，「2 帧」足够转完 180°，三条断言整片假红（同一份代码时红时绿）。
> 改成 `await physics_frame` 之后稳定：2 物理帧后 align_error = 108°，第 4 帧才开第一枪。

游戏侧：`player.tscn` 的 `AnimDriver` 填 `extra_glb = "res://models/RunFire.glb"`，
`AnimDriver._ready()` 用 `AnimExtra.merge_glb()` 把这条动作搬进角色自己的
`AnimationPlayer`（**轨道路径前缀要改**：`Bip001/Skeleton3D` →
`Aris_Original_Mesh/bone_root/Bip001/Skeleton3D`，不改就「加载成功但一根骨都不动」）。
跑起来扣扳机时 `request_fire()` 走 `_start_runfire()`：整身播这一条、两个叠加层让开，
`_runfire_playing` 期间 `_update_locomotion()` 不许插手；进出都按
`seek(当前位置 % 0.667)` 对齐跑步相位。同伴留空 `extra_glb`，不并。

验证（`_verify_attack_move.gd`，已改成两条路都认）：

| 判据 | 结果 |
|---|---|
| 跑打开火时基础层换成 `RunFire_Ing` | PASS |
| 叠加层不参与这一发 | PASS（无） |
| 跑动开火时脚还在跑 | **0.411 m**（≥ 0.15） |
| 胸椎离「只跑」姿势集 | **1.7°**（< 8°，反向对照 40.1°） |
| 跑速没被开火打断 | 6.80 m/s（期望 6.80） |

对照图：`_arisu_captures/_runfireclip/`（`run_*` 只跑 / `clip_*` 单条跑打 / `stand_*` 站桩）。

> ⚠️ **门槛在第三轮又降回 `IDLE_SPEED`**（2026-10-18，用户：「走路攻击时改一下，
> 把走路改成慢速的跑动画，这样子走打就有枪了」）。第二轮抬到 `WALK_THRESHOLD`(2.8)
> 之后，走打走的是老路（`Cafe_Walk` + 叠加层），代价是**没枪** —— `Cafe_Walk` 素材把
> `Bip001_Weapon` 的世界缩放写成 ≈0.04（`_verify_attack_move.gd` 量的），枪直接看不见。
> 用户在这两条之间选了「走打要有枪」。现在只要 `_speed ≥ IDLE_SPEED`（0.15）就整身播
> `RunFire_Ing`，慢速靠 `speed_scale` 放慢（走 2.4 m/s → **0.46 倍**，步幅对得上地面，
> 不走样成「滑步」）；速度掉回 0.15 以下才 `_return_from_runfire()`。
> **只走（不开火）仍然是 `Cafe_Walk`** —— 用户同一句里说了「正常走路不变」。
> 判据（`_verify_attack_move.gd` §3b，全 PASS）：
> 只走仍是 `Cafe_Walk` / 走打整身切 `RunFire_Ing` / `speed_scale` 0.46 /
> 枪骨世界缩放 1.00（只走时 0.04）/ 枪管离准星 0.0° / 脚还在走 0.336 m（基线 0.206）。
> 复现探针：`_probe_walkfire.gd`（站 / 走 / 跑三档各拍一张并打实际 clip）、
> `_probe_aim_cross.gd`（四种状态量枪管与准星的夹角 + 出图）。

### ⚠️ 量这个必须**冻结相位**

第一版探针是「真跑起来再抓拍」，四档的**跑步相位各不相同**（`Move_Ing` 一个循环
0.667 s，抓拍差 0.1 s 就是半个姿势），图看着像四档姿势不一样，其实是在比四个不同相位。
现在 `scripts/_probe_run_fire_pose_shot.gd` 的做法是：

```gdscript
_p.set_physics_process(false)          # 冻住玩家脚本
_anim.player.speed_scale = 0.0         # 不推进，但**每帧照写姿态**（正是运行时那套写法）
_anim.player.play("Move_Ing"); _anim.player.seek(0.30, true)
_anim.upper.play("Normal_Attack_Ing"); _anim.upper.seek(0.40, true)
```

四档看的是同一帧，左脚位置逐位相同（可以拿来当「对照组确实是同一帧」的证据）。

### 探针

- `scripts/_probe_fire_lean.gd`：逐骨倾角 + 躯干上轴 + 叠加层里剩下的躯干轨道。
- `scripts/_probe_run_fire_pose_shot.gd`：冻结相位下四档叠法的侧视 / 背后视图。

---

# 二、导入验证：Arisu.glb 到底导进来了什么

## 2.1 骨骼

| 项 | GLB 源文件 | Godot 导入后 |
|---|---|---|
| skin 数量 | **3** | **1 个 Skeleton3D**（Godot 自动合并） |
| 关节数 | 139 + 19 + 1 | **170 根骨** |
| 蒙皮网格节点 | 13 | 14（含 1 个无蒙皮） |
| 骨架根 | `Bip001 Pelvis` + 8 个独立裙骨根 + `Bip001_Weapon` | 统一挂在 `bone_root/Bip001` 下 |

Godot 自动把 3 个 skin 合成一套 Skeleton3D，不用像 UE 那样手动合并。
骨骼名（`Bip001 L Finger01`、`bone_skirtF_L_01` 这类带空格和大小写的名字）**原样保留**。

节点层级：

```
Arisu                       Node3D      ← 180° 旋转节点
└─ Model                    (Arisu.glb 实例根)
   ├─ Aris_Original_Mesh    Node3D
   │  ├─ Aris_Original_Body MeshInstance3D
   │  ├─ bone_root/Bip001
   │  │  └─ Skeleton3D                    ← 170 根骨都在这
   │  │     ├─ Mouth_401 … Mouth_705      ← 10 个口型网格挂骨骼下
   │  │     └─ Aris_Original_Body2 / Weapon2 / FX_… / Halo2
   ├─ Aris_Original          Node3D
   └─ AnimationPlayer                    ← 25 条动画都在默认库 ""
```

## 2.2 动画

默认库 `""` 里 **25 条**：24 条来自源文件 + 1 条自动生成的 `RESET`（T-pose 复位）。
每条 **385 条轨道**。源文件混用 `CUBICSPLINE` / `LINEAR` / `STEP` 三种插值，全部按原样转换。

| # | 动作 | 时长 | # | 动作 | 时长 |
|---|---|---|---|---|---|
| 0 | Cafe_Idle | 3.20 s | 12 | Normal_Attack_Ing | 2.67 s |
| 1 | Cafe_Reaction | 3.67 s | 13 | Normal_Attack_Start | 0.67 s |
| 2 | Cafe_Walk | 1.27 s | 14 | Normal_Callsign | 1.50 s |
| 3 | Exs | 4.00 s | 15 | Normal_Idle | 2.80 s |
| 4 | Exs_Cutin | 4.00 s | 16 | Normal_Reload | 2.00 s |
| 5 | Exs_Root | 4.00 s | 17 | Public01 | 2.00 s |
| 6 | Formation_Idle | 3.20 s | 18 | Victory_End | 3.20 s |
| 7 | Formation_Pickup | 5.07 s | 19 | Victory_Start | 3.00 s |
| 8 | Move_End_Normal | 2.00 s | 20 | Vital_Death | 1.80 s |
| 9 | Move_Ing | 0.67 s | 21 | Vital_Dying_Ing | 1.00 s |
| 10 | Normal_Attack_Delay | 1.00 s | 22 | Vital_Panic | 1.00 s |
| 11 | Normal_Attack_End | 0.67 s | 23 | Vital_Retreat | 1.67 s |

## 2.3 口型 / 表情切换

10 个 `Mouth_*` 网格各带 **1 个 blend shape**（Godot 命名为 `morph_0`），
每条动画都有 **10 条 `weights` 通道**打在这些网格上，**口型切换烘进每条动作里**。

⚠️ **这个 morph 不是「张嘴 / 闭嘴」，而是「把这一块口型缩没」**。直接读 GLB 的形态键增量
（`..\_blender_arisu\glb_morph_collapse.py`）实测：每块 25 个顶点，权重 = 1 时所有顶点被拉到
基准包围盒中心、残余半径只剩原来的 **11.3%**（凯伊是 8.4%）—— 等同于隐藏。

所以切换口型的机制是：**每条动画把 10 块里的 9 块压到 1（藏起来），只留 1 块为 0（显示）**；
要换表情就把「留 0 的那块」换成另一块。实测（`scripts/_probe_mouth_state.gd`，凯伊 14 块）：

| 动画 | 时刻 | 留 0（= 可见）的是 |
|---|---|---|
| `Normal_Idle` | 全程 | `Mouth_401` |
| `Normal_Callsign` | 0.00 s | `Mouth_402` |
| `Normal_Callsign` | 1.25 s | `Mouth_602` ← 动画中途换了表情 |

值在 0/1 之间跳变 → 源文件是 **STEP 插值**的口型切换，Godot 原样保留。
嘴网格挂在骨骼节点下：`Arisu/Model/Aris_Original_Mesh/bone_root/Bip001/Skeleton3D/Mouth_401`

> 这里早先把 `morph_0=1` 记成「张嘴」、`0` 记成「闭嘴」，方向是反的：**1 是藏起来**。
> `Normal_Callsign` 里 `Mouth_401` 从 1 变 0，意思是「换成了 401 这个表情」，不是「张开嘴」。

### 2.3.1 想要的话，口型是可以自由换的

- **换口型（不改模型）**：直接改这 10（凯伊 14）条 `morph_0` 权重，或干脆用 `visible` 显隐 ——
  两条路等价（morph 就是「缩没」）。和骨骼动作完全解耦，不会打架。
- **加新口型**：复制任意一块 `Mouth_*` 网格 + 换一张贴图 + 保留那个「缩没」形态键即可，
  结构和其他块一模一样（25 顶点、1 个 morph）。凯伊那 14 张 `Character_Mouth_X_Y.png`
  每张就是**一个完整口型**画在透明底上，自己做一张同规格的就能加。
- **注意顺序**：14 块是**共面叠在同一处**的，靠 morph 藏掉 13 块。所以任何时候都必须保证
  「只有一块权重为 0」，否则会叠出多张嘴。
- **⚠️ 别重建这些网格**（2026-10-17 踩过，用户报「多个嘴巴网格重叠」）：
  `add_surface_from_arrays()` 只搬顶点 / 法线 / UV，**不搬 blend shape**。
  `FaceFix.separate_face_layers()` 当初为了修「双眼皮打架」把 `EyeMouth` 材质的网格整体重建，
  而嘴的材质名是 `Aris_Original_EyeMouth_Mouth_70x` —— **命中同一个关键字**，于是 10 块嘴
  的形态键一起被丢掉（`graph` 探针：FaceFix 之后 `blend_shapes` 全变 0）→ 权重形同虚设 →
  **10 张嘴同时贴回脸上**。现在 `FaceFix` 跳过一切 `get_blend_shape_count() > 0` 的网格
  （实测跳过 10 块、只推身体的 2 个面 / 569 顶点），`anim_driver.gd` 里还钉了
  `_check_face_morphs()`：一旦有嘴丢了形态键就 `push_error`。
  以后要做类似的「沿法线推开」，必须把形态键一起搬（`surface_get_blend_shape_arrays()`），
  或者干脆别碰这类网格。对照图见 `_arisu_captures/_face/`（`raw` / `facefix` / `mouth`）。
- **眉毛 / 眼型不是贴图切换，是骨骼**：凯伊有 25 根 `bone_eye_*` / `eye_L/R(_1/_2)` /
  `Xtra_eyebrowL1/L2` / `Xtra_eyebrowR1/R2` / `Xtra_eyeL/R` / `bone_Eyering_L/R_01..03` /
  `bone_Mouth`。几何长在身体网格里（`Mouth_*` 之外没有单独的眼/眉网格），
  **形状画在 `CH0335_Face` / `Aris_Original_Face` 贴图上** —— 所以能抬眉、皱眉、眯眼、转眼，
  但想换「眉形」得换那张脸贴图。
- **瞳色 / 眼白**：`CH0335_EyeMouth` / `Aris_Original_EyeMouth`（一张 128×128 的单眼图，
  两只眼共用、其中一只镜像）。换瞳色就是换这张图。

## 2.4 网格与材质

> ⚠️ **已知缺陷：右眼看起来「上眼睑半遮瞳孔」**（用户报）。量到最后不是骨骼/动画的问题：
> 眼睑骨的旋转幅度左右一样（`eye_L_1` 20.88° vs `eye_R_1` 19.13°），三种镜像公式抄过去
> 渲图完全一样；问题是**眼图在图集里的 UV**：`eye_L` 质心 (0.7222, 0.3507)、
> `eye_R` (0.6662, 0.3507) —— v 相同、u 差 0.056，等于右眼采样的是**另一张眼图**
> （半睁的那种）。想用「质心反射」把右眼翻到左眼那张上也不行：各子区偏移量不一致
> （0.056 / 0.067 / 0.073 / 0.10 / 0.12 / 0.22），单一规则会弄花贴图（`eye_uv_fix.gd`
> 里留着那次实验和结论）。要根治得回 **Blender 重做右眼 UV**，或者做逐顶点配对抄 UV。

> **2026-10-17 决定：右眼不修了，眨眼整条停掉。** 用户原话「眼睛那里停止算了，不要眨眼的
> 动画了」。做法是把 `Bip001 eye_L_1` / `eye_L_2` / `eye_R_1` / `eye_R_2` 四根骨上的
> **所有轨道**从每个动作里删掉（`PoseFix.freeze_eyelids()`）—— 没有轨道就没人写它们，
> 骨永远停在 rest（= 眼睛全开）。实测：**27 个动作、216 条轨道**全删；基础层 + `UpperBody`
> + `UpperBodyMove` 三层残留 **0** 条；播 `Normal_Idle` 两秒（121 帧）四根骨最大变化
> **0.0000°**（`_verify_blink.gd`，失败 0 项）。
>
> - 只有这 4 根在动：`_probe_eyelid_freeze.gd` 把脸上 24 根带 `eye/lid/brow` 的骨全扫了
>   一遍，`bone_eye_D_*`、`bone_Eyering_*`、`Xtra_eyeL/R` 的转角全程 Δ0.00°，
>   唯一还在动的是 `Xtra_eyeblowL1/R1`（0.84°，眉毛）。所以不用「挑骨头」，删这 4 根就干净了。
> - ⚠️ **删轨道不会把骨摆回 rest**：骨会停在删之前那一帧的姿势。`_probe_eyelid_freeze.gd`
>   第一版就栽在这（拍出来的「冻结后」还是闭眼），必须 `stop()` + `reset_bone_poses()`
>   模拟「刚进游戏」再看。游戏里启动时骨架本来就是 rest，所以线上没有这个问题。
> - 左右眼都停在 rest 的全开姿势，同一动作同一帧的对照图：`_arisu_captures/_eyelid/`
>   下 `closed.png`（冻结前，眨眼中间）、`frozen_open.png`（冻结后）、`rest.png`。
> - 旧函数 `fix_eyelid_sync()`（左右镜像）**留着没删**，`_probe_face_shot.gd` /
>   `_probe_anim_face.gd` / `_probe_head_roll.gd` 还在拿它做 A/B。

- 14 个 MeshInstance3D：`Aris_Original_Body`(5 面)、`Weapon`(1)、`FX_Weapon`(1)、
  `Halo`(1，**无蒙皮**)、10 个 Mouth
- 18 个材质，全部 `StandardMaterial3D`、`PER_PIXEL`、`albedo_color` 纯白（靠贴图出颜色）
- `Aris_Original_EyeMouth` 的 `transparency=2`(ALPHA)，眼嘴靠 alpha 抠
- 16 张贴图已解包到 `models/` 下的独立 PNG

**注意**：源文件的卡通材质被导成普通 `StandardMaterial3D`，所以现在是**受光的塑料感**，
不是原片的赛璐璐描边。想要原作画风得自己写 toon `ShaderMaterial`。

## 2.5 导入参数（`models/Arisu.glb.import`）

| 参数 | 改成 | 为什么 |
|---|---|---|
| `animation/import_rest_as_RESET` | `true` | 生成 RESET 姿态，方便复位 |
| `animation/remove_immutable_tracks` | `false` | 别删「不变」的轨道——口型有些帧不变，删了就丢 |
| `meshes/generate_lods` | `false` | 170 骨的蒙皮网格自动 LOD 容易出问题 |

改完参数要重新导入：`& $g --headless --path $p --import`

---

# 三、目录结构

```
_arisu_learn/
├─ project.godot            主场景=game.tscn；输入映射；autoload 挂工具；[gdgs] 后端=Compute（§6.11）
├─ LICENSE                  MIT（除模型与美术素材外的全部内容）
├─ THIRD_PARTY.md           第三方组件与素材许可说明（哪些不随仓库分发）
├─ .gitignore               排除私有素材（模型 / 泼溅数据）与 Godot 缓存
├─ addons/
│  └─ gdgs/                 GDGS 3.3.0 高斯泼溅插件（**纯 GDScript，无 DLL**，MIT，第六节）
├─ assets/
│  ├─ ui/                   界面**内置**皮肤：Kenney 九宫格（CC0）+ FusionPixel 中文字体（OFL，§1.12）
│  ├─ ui_font/              **界面显示字体投放目录**：放进来就整套 UI 换字
│  │  └─ README.md          说明（字体本身被 .gitignore 排除，只留这份说明）
│  ├─ ui_sprout/            Sprout Lands 皮肤 ※不随仓库分发（授权禁止再分发，§1.12）
│  └─ sfx/                  **音效**：13 个 Kenney .ogg（**CC0，随仓库分发**，§1.14）
│     ├─ README.md          逻辑名 ↔ 文件对照 + 怎么加新音效
│     └─ LICENSE_Kenney_CC0.md  来源与许可（为什么这批能进仓库而模型不行）
├─ models/
│  ├─ README.md             说明：要放什么模型、版权与换模型的三个注意点
│  ├─ Arisu.glb             原模型（24 条动作）※不随仓库分发
│  ├─ Arisu_ext.glb         **实际使用**的模型（27 条动作，见第五节）※不随仓库分发
│  ├─ school.collision.glb  校园碰撞网格（默认不挂，见 §6.5）※不随仓库分发
│  ├─ Arisu*_*.png          自动解包的贴图 ※不随仓库分发
│  ├─ companions/           七名同伴（第八节）※不随仓库分发
│  │  ├─ Koyuki.glb         小雪（115 骨、24 动作）
│  │  ├─ Yuuka.glb          优香（108 骨、38 动作）
│  │  ├─ Noa.glb            诺亚（135 骨、31 动作）
│  │  ├─ Momoi.glb          小桃（105 骨、37 动作）
│  │  ├─ Midori.glb         小绿（105 骨、31 动作）
│  │  ├─ Yuzu.glb           柚子（122 骨、30 动作）
│  │  ├─ Kei.glb            凯伊原模型（166 骨、32 动作，另有 3 个附属 skin）
│  │  └─ Kei_ext.glb        凯伊**实际使用**的模型（同上，跑动前折已修，见 §8.8）
│  ├─ boss/                 霸王龙优香 FBX + 贴图（第七节）※不随仓库分发
│  └─ boss_pig/             飞猪优香 FBX + 贴图 + 作者的对照渲染图（§7.6）※不随仓库分发
├─ splatdata/
│  ├─ README.md             说明：泼溅数据要求与摆放参数
│  ├─ school_playable.sogdata  **实际加载**的校园泼溅（清理版，86.6 MB）※不随仓库分发
│  ├─ school_raw.sogdata       原始未清理扫描（仅存档）※不随仓库分发
│  └─ room609.sogdata          「画室 609」扫描（40.7 MB / 2,774,116 点，裁后 2,769,851）※不随仓库分发
├─ story/
│  ├─ 开场.txt              **剧情剧本**（UTF-8 纯文本，改这个文件就能改剧情，第九节）
│  └─ 设定.md               **角色表 / 场景表**（人看着写 + `story_script.gd` 解析来校验说话人，§9.8）
├─ scenes/
│  ├─ game.tscn             玩法场景（40×40 悬浮平台 + 平台上的画室609（§6.8，有墙碰撞和门洞）
│  │                        + 手工搭的**网格小屋**（§1.13）+ 2 位 Boss + 7 名同伴 + 对话框；
│  │                        **无护栏**；校园**不在**这里）
│  ├─ next_level.tscn       **第二关**：蒙德里安大楼 + 校园泼溅 + 三只霸王龙优香（§12.1）
│  ├─ esports_room.tscn     电竞房（已实例化进 game.tscn，`(52, 0.01, 13)`，§12.7）
│  ├─ gamedev_room.tscn     开发部（凹面三角网格碰撞，§12.7）
│  ├─ shop_baked.tscn       「柴关电脑城」烘焙后的几何（§12.6；空壳 shop.tscn 只挂 shop.gd）
│  ├─ mondrian_house_baked.tscn / mondrian_hall*.tscn / constructivist_hall_baked.tscn
│  │                        同类「空壳 + 烘焙」配对，来历见 §12.10
│  ├─ mesh_hut.tscn         手工网格场景：基元 + CSG 的小屋子（§1.13，不依赖任何外部素材）
│  ├─ campus_venue.tscn     校园泼溅的**独立场地**（已从 game.tscn 搬出，按需实例化，§6.5）
│  ├─ campus_collision*.tscn / campus_deconstruct.tscn / lot_east.tscn   校园侧布景与碰撞
│  ├─ bosses_standby.tscn   6 位备用 Boss 的待命库（§7.7）
│  ├─ player.tscn           玩家（模型 + 动画 + 武器 + 相机）
│  ├─ companion.tscn        同伴（模型由 companion.gd 按 model_path 运行时实例化）
│  └─ main.tscn             动画查看器
├─ scripts/
│  ├─ player.gd             移动 / 相机 / 朝向 / 开火转身门控
│  ├─ companion.gd          同伴跟随：站位 / 走近跑近 / 朋友层（第八节）
│  ├─ anim_driver.gd        动画驱动（直接 AnimationPlayer）
│  ├─ weapon.gd             开火 / 弹药 / 换弹 / 弹丸 / 特效 / 子弹穿透朋友层
│  ├─ boss.gd               Boss 基类：骨架盒 or 网格盒定尺寸、贴图表、血条信号（第七节）
│  ├─ boss_attacker.gd      Boss 攻击机制：预警圈 = 伤害区 + 冷却 + 击退（§7.5）
│  ├─ trex_boss.gd          霸王龙优香（重击型）的参数与表现（§7.5）
│  ├─ pig_boss.gd           飞猪优香（骚扰型）的参数与表现（§7.5）
│  ├─ companion_gun.gd      同伴的枪：自己选目标开火，不误伤 / 不隔墙（§8.7）
│  ├─ game_settings.gd      全局设置：存值 / 落盘 / 广播（**静态类**，§1.12）
│  ├─ settings_menu.gd      Esc 设置界面：代码构建 UI + 暂停 + 像素皮肤（§1.12）
│  ├─ story_script.gd       剧情剧本的**解析 + 校验**（含角色表/场景表，纯静态类，逐行报错，第九节）
│  ├─ dialogue_box.gd       剧情对话框：打字机 / 翻页 / 播放时暂停世界（第九节）
│  ├─ ui_skin.gd            界面皮肤（两套）+ 血条样式 + MC 风格 Boss 条 + **中文字体**（§1.12）
│  ├─ sfx.gd                **音效库**：逻辑名 → 候选文件 + 音量/音高/节流 + 播放池（静态类，§1.14）
│  ├─ splat_scene.gd        高斯泼溅接入器：后台线程解码 + 自动摆放 + 锚点摆放 + 裁剪（第六节）
│  ├─ sog_runtime.gd        运行时 SOG 解码器（绕开编辑器导入器，第六节）
│  ├─ target.gd / hud.gd / game.gd / main.gd
│  │                        （hud.gd 的泼溅状态、Boss 血条都是**一份场地/一位 Boss 一行**）
│  ├─ _verify_*.gd          [工具] 自检（见 §1.11、§7.6、§8.4、§6.8、§9.4）
│  ├─ _capture.gd           [工具] 24 条动作取样帧
│  ├─ _pose_shots.gd        [工具] 多机位姿势检查
│  ├─ _play_shots.gd        [工具] 玩法全流程截图
│  ├─ _probe_ext_glb.gd     [工具] 两个 glb 的动作/时长/前倾对比
│  ├─ _probe_companion.gd   [工具] 七名同伴的骨架/动画/**朝向**（含「骨骼空间 vs 模型空间」的对照）
│  ├─ _probe_companion_row.gd [工具] 七人合影：一次看清朝向 + 接地 + 动画是否真在动
│  ├─ _probe_slot.gd        [工具] 扫同伴站位候选（投影到屏幕，含与已在场者的间距）
│  ├─ _probe_boss_pig.gd    [工具] 飞猪 FBX 导入后拿到了什么（材质/贴图/尺寸）
│  ├─ _probe_room_layout.gd [工具] 把任意 .sog 当点云渲结构（地面/主轴/高度图/离群点）
│  ├─ _probe_room_on_platform.gd [工具] 在真实游戏相机下扫泼溅场景的缩放与朝向
│  ├─ _probe_lean_side.gd   [工具] 跑动侧视渲图（做前倾对照）
│  ├─ _probe_platform.gd    [工具] 扫缩放×下沉量（泼溅摆放调参）
│  ├─ _probe_splat.gd       [工具] 探测引擎有没有原生 3DGS
│  ├─ _probe_collapse.gd    [工具] 动态 3DGS 三效果（坍缩/布朗/上升）验证 + 出图，§6.9
│  ├─ _probe_sort_cost.gd   [工具] Raster 排序耗时 + **源顺序空间局部性**（纯 CPU），§6.10
│  ├─ _probe_stale_order.gd [工具] 量「快速转身后排序表多久才更新」+ 组顺序精度质检，§6.10
│  ├─ _probe_room_collision.gd [工具] 把画室609 的**生成式房间碰撞**导成可粘的 .tscn 文本，§6.8
│  ├─ _probe_platform_free.gd [工具] 量平台上还剩哪块空地（ASCII 地图 + 分离轴判交 + 候选落点表），§1.13
│  ├─ _probe_hut_shot.gd    [工具] 给网格小屋出 5 个机位的图，§1.13
│  ├─ _probe_hut_view.gd    [工具] 小屋门/屋顶 5 张图 + 列出每个 CollisionShape3D + 门洞射线剖面（查「删了网格还有碰撞」），§1.13 坑⑦
│  ├─ _probe_roomdoor.gd    [工具] 609 代理门 5 张图（含用户那个仰角），验证门楣与墙面齐平、门框四角没有台阶，§6.x
│  ├─ _probe_skies.gd       [工具] 10 个天空盒逐个 `load()` + 打印尺寸/雾色，§1.16
│  ├─ _probe_splat_quality.gd [工具] 同一视角拍「当前 / 原生 / 关后处理 / 关 MSAA」四档对照图，§6.6
│  ├─ _probe_splat_perf.gd   [工具] **可信的**帧率表（关垂直同步 + 预热 + 交错重复 3 轮），§6.6/§6.11
│  ├─ _probe_splat_backend.gd [工具] Raster vs Compute 后端同视角出图 + 深度剔除偏置扫描，§6.11
│  ├─ _probe_startup.gd     [工具] 开局四症状（站桩 / 泼溅没出来 / 配音太早 / 地板中间空），§9.5 坑 7-8
│  ├─ _probe_aim_cross.gd   [工具] 四种状态量「枪管 vs 准星」+ 出图（跑打 / 走打 / 只跑 / 只走），§1.20
│  ├─ _probe_walkfire_look.gd [工具] 白天平台上拍走打 / 跑打（用户视角 + 侧面 + 背后），量弹道起点与枪口偏差，§1.20
│  ├─ _probe_crab.gd        [工具] 「右转螃蟹平移」量化：脚轴 / 松手后多久回走路动画，§1.20 第七轮
│  ├─ _probe_face_motion.gd [工具] 逐骨量「相对头骨的最大旋转」—— 找出「眼皮还在动」的真凶，§9.5 坑 11
│  ├─ _probe_blink_src.gd   [工具] 每个动作的轨道类型清单 + 所有「眼 / 脸」骨的轨道数，§9.5 坑 11
│  ├─ splat_compositor.gd    autoload：给当前相机自动挂 CompositorEffect（Compute 后端必需），§6.11
│  └─ _probe_*.gd           [工具] 一次性探针（口型/枪口/时间线/泼溅渲染/FPS）
├─ tools/
│  ├─ aholo/                [工具] Aholo 3DGS 重建/生成 CLI：实拍照片 → PLY/SPZ → `.sogdata`，见 `tools/aholo/README.md`
│  ├─ make_flush_section.py [工具] 生成跑酷第 3 段「同花顺 K 线区」（12 根红绿蜡烛）+ 后 4 段西移，§1.16
│  ├─ make_lot_paver.py     [工具] 程序生成空地地砖贴图 + 法线图（§1.14）
│  └─ font/                 [工具] 查字体有没有你要的那些字（纯标准库 Python，§9.5 坑 1）
│     ├─ font_needed.py       把「游戏里实际会显示的每个字」对着 cmap 查一遍
│     └─ font_cmap_check.py   底层 cmap 解析 + 覆盖率区块统计
└─ .godot/                  导入缓存（已被 .gitignore 排除）

…\GODOT\
├─ _arisu_captures\         所有产出图（故意放工程外，免得被当素材导入）
├─ _godot_editor_data\      Godot 编辑器缓存重定向目录（沙箱用）
├─ _godot\                  辅助脚本（glb 包围盒、SOG 尺度、剪影拼图等 Python 工具）
└─ _blender_arisu\          Blender 生成脚本（第五节，不在本仓库内）
```

---

# 四、跑命令行 Godot 的注意事项

## 4.1 必须重定向 APPDATA

Godot 启动时往 `user://`（默认 `%APPDATA%\Godot`）写日志与缓存。
在 DSH 沙箱下这个路径不可写，Godot 4.7.1 会**直接段错误崩溃**
（`Could not create directory: 'user://logs'` → `signal 11`）。

```powershell
$env:APPDATA      = "C:\Users\WY157\Desktop\GODOT\_godot_editor_data\Roaming"
$env:LOCALAPPDATA = "C:\Users\WY157\Desktop\GODOT\_godot_editor_data\Local"
```

`_godot_editor_data` 约 10 MB，纯缓存，随时可整个删掉。

## 4.2 ⚠️ 绝对不要用 PowerShell 改本工程里的文本文件

本喵在这上面栽了**五次**。`Get-Content`（含 `-Raw`）会把 UTF-8 中文按 ANSI 解码，
再用 `Set-Content` 写回去就全是乱码：

- GDScript 文件 → Godot 报 `invalid unicode (UTF-8)` 拒绝加载，整个类都解析不了
- Markdown 文档 → 163 行注释变乱码，只能整份重写

**第五次是 BOM**：用 `Set-Content -Encoding UTF8` 写回 `scenes/game.tscn` 之后，
文件头多了 `EF BB BF`，于是编辑器扫描时报

```
ERROR: res://scenes/game.tscn:1 - Parse Error: Expected '['.
```

（`.tscn` 解析器不跳 BOM，第 1 行就不是 `[gd_scene` 了。运行时加载反而能过，
所以自检全绿、只有编辑器报错 —— 更阴。）

**改脚本/文档一律用编辑器工具**（读全文 → 写全文），不要用 PowerShell 的
文本替换或 `Set-Content`。

万一已经中招，查/清 BOM 用纯字节操作（不解码就不会二次损坏）：

```powershell
$f="…\game.tscn"
$b=[System.IO.File]::ReadAllBytes($f)
if($b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF){
  [System.IO.File]::WriteAllBytes($f, $b[3..($b.Length-1)])   # 剥掉 3 字节 BOM
}
```

全工程扫一遍（排除 `.godot`）：凡是 `.tscn/.gd/.md` 首三字节是 `EF BB BF` 的都要剥。

---

# 五、新增动作：跳跃 / 落地 / 翻滚闪避

`models/Arisu_ext.glb` 是扩展版：**27 条动作，1 个 skin（170 骨已合并）**，
比原版多三条 —— `Jump_Start`、`Jump_Land`、`Dodge_Roll`。

## 5.1 已经启用

`scenes/player.tscn` 的 `Model` 现在**直接引用 `Arisu_ext.glb`**（不再是 `Arisu.glb`）。
其余文件一行没动：**骨骼名完全一致**（都是 170 骨、同名），所以 `AnimDriver` 与 `Weapon`
上那两个 `@export` 的 `NodePath` 依然有效。

切换前用 `scripts/_probe_ext_glb.gd` 逐条比对过（`--headless` 就能跑）：

| 检查项 | 结果 |
|---|---|
| 驱动器引用的 4 条动作 | `Normal_Idle` / `Move_Ing` / `Normal_Attack_Ing` / `Normal_Reload` **两边全在**（`Cafe_Walk` 也在模型里，但本工程不播它，§1.17） |
| `Move_Ing` / `Normal_Attack_Ing` / `Normal_Reload` 时长 | **完全一致**（0.6667 / 2.6667 / 2.0000 s）→ `CYCLE_SPEED` 表不用改 |
| `Normal_Idle` / `Cafe_Walk` | 只差 0.5 / 1.0 帧（≤1.3%，无感） |
| `RESET` | 只有原版有；它是 glTF 的 rest pose，驱动器从不引用 |
| 骨骼数 | 都是 170 |
| 动画总数 | 25（24 + RESET）→ 27（24 + 三条新动作） |

切完 5 套玩法自检（**当时** 58 项）与泼溅自检（**当时** 15 项）全绿，见 §1.11。

> ⚠️ 上面这两个数字是**那次替换时**的，套件后来扩过好几轮。
> **当前**每套各多少项、合计多少，以 §1.11 的清单为准（现在合计 305 项）。

## 5.2 生成脚本（`..\_blender_arisu\`）

| 脚本 | 作用 |
|---|---|
| `probe_rig.py` / `probe_axes3.py` | 标定骨架：骨名、父子、局部轴、位移幅值 |
| `build_anim.py` | **主脚本**：定义姿势 → 打关键帧 → 贴地求解 → 导出 glb |
| `verify_anim3.py` | 逐帧（含插值帧）检查本体穿地量 |
| `shots.py` | 侧视渲染关键帧，用于肉眼复核 |
| `restore_scene.py` | 还原 Blender 现场（NLA 开关 / 活动动作 / 当前帧） |

三个关键技术点：

1. **轴选择不写死**。这套 Biped 骨架的 `bone.tail` 是退化值（`Bip001 L Thigh` 的 tail
   指向正前方，并不是膝盖位置），所以「绕哪个局部轴转等于抬腿」必须用**子骨 head
   当力臂**反推。姿势因此可以用解剖学方向描述（向前/向上/向左），代码自动挑轴与符号。
2. **两骨平面 IK**。给定骨盆下沉量与脚踝目标反解大腿/小腿角度，并让脚底保持水平；
   蹲下与落地过程中脚**一步都不滑**（实测脚踝高度全程稳定在 0.299–0.301）。
3. **贴地求解**。只对「实体顶点」求最低点（排除头发/裙摆/领带/头颈组，另加头颈球体约束），
   逐关键帧把骨盆抬到刚好贴地，再补一遍插值帧消除贝塞尔过冲；
   最终**全帧最大下陷 ≤ 4 mm**（角色总高约 0.45，即 < 1%）。

另外：`Bip001_Weapon`（枪）在原文件里是世界坐标动画；这两条新动作里改成
**跟随骨盆的固定偏移**（偏移量取自 `Normal_Idle` 第 0 帧），因此跳跃、翻滚时枪跟着身体走。

## 5.3 已知取舍

- **翻滚是「原地」转 360°**，前进位移留给游戏代码，避免与 `player.gd` 的速度积分打架。

## 5.4 修正 `Move_Ing` 的躯干前倾

源文件的 `Move_Ing`（跑动）**胸腔**平均前倾 **+13.5°**（峰值 +19.4°），而待机是 −3.3°、
走动是 −11.3°，也就是跑起来比站着多趴 17~25°。已用
[`..\_blender_arisu\fix_lean.py`](../_blender_arisu/fix_lean.py) 修正并重新导出：

| 指标 | 修正前 | 修正后 |
|---|---|---|
| 躯干前倾（骨盆→颈，平均 / 峰值） | +6.2° / +13.0° | **+1.8° / +8.6°** |
| 胸腔前倾（Spine1 朝向，平均 / 峰值） | +13.5° / +19.4° | **+5.2° / +11.0°** |
| 头部俯仰 | +7.6° ~ +21.8° | +9.5° ~ +23.3°（基本不变） |

做法：`Bip001 Spine` 与 `Bip001 Spine1` 各**向后再转 4.25°**，同时 `Bip001 Neck`
**向前转 8.5°** 做补偿——于是胸腔变直、头的世界朝向不变。
关键帧的插值句柄一起平移，曲线形状完全不变（不是重打关键帧）。

脚本是**幂等**的：原始四元数关键帧（含句柄）存在 `move_ing_backup.json`，
每次运行先还原再施加新修正量，所以反复调参不会越修越歪。
想改修正幅度就改脚本顶部的 `TOTAL_DEG` 再跑一次。

### 5.4.1 在 Godot 里复测（确认修正真的进了导出文件）

Blender 的数字不能直接当证据 —— 得确认导出的 glb 里就是改过的数据。
`scripts/_probe_ext_glb.gd`（`--headless` 可跑）逐帧 seek 采样，量
「骨盆→颈」与「Spine1→颈」两个方向相对竖直的偏角（模型脸朝 +Z，向前为正）：

| 指标（`Move_Ing` 24 帧采样） | `Arisu.glb` | `Arisu_ext.glb` |
|---|---|---|
| 躯干 骨盆→颈（均值 / 峰值） | +36.8° / +38.2° | **+33.1° / +34.3°** |
| 胸腔 Spine1→颈（均值 / 峰值） | +36.5° / +40.1° | **+29.6° / +32.5°** |
| 基线：`Cafe_Walk` 胸腔 | −11.7° | −11.8°（应基本不变 ✓） |
| 基线：`Normal_Idle` 胸腔 | +0.6° | +0.7°（应基本不变 ✓） |

绝对值比 Blender 那份大，是因为这里量的是「Spine1 骨头 → 颈骨头」这条弦、
参考系也不同；**看差值与基线稳定性**：跑动改善 7~8°，两条基线纹丝不动 ✓。
（`Cafe_Walk` 的 −11.7° 与 Blender 的 −11.3° 很接近，可作口径核对。）

侧视剪影对照：`scripts/_probe_lean_side.gd` 渲图（固定机位、4 个相位），
再用 `..\_godot\make_lean_overlay.py` 叠成
`_arisu_captures/_lean_side/overlay.png`。

> 注意：这条修正是**动作数据级**的，所以 §1.10 里「运行时给骨骼加反向旋转」被
> `AnimationPlayer` 每帧覆盖的问题不存在。
> 另外 `Cafe_Walk` 的胸腔是 **−11.3°（后仰）**，走动时略显后倾，需要的话可以用同一脚本调。

---

# 六、高斯泼溅校园（GDGS 3.3.0）

## 6.1 结论速查

| 项 | 值 |
|---|---|
| 插件 | GDGS 3.3.0（`ReconWorldLab/godot-gaussian-splatting`，MIT），**纯 GDScript**：55 个 `.gd` + 8 个 `.glsl` + 2 个 `.gdshader`，**没有 DLL / GDExtension** |
| 引擎侧 | Godot 4.7.1 **没有原生 3DGS**：ClassDB 1057 个类里没有一个 splat/gauss 类，也没有对应导入器（`_probe_splat.gd` 实测） |
| 后端 | 项目设置 `[gdgs] rendering/backend="Compute"` + autoload `SplatCompositor` 自动给当前相机挂 `CompositorEffect`。**为什么必须选 Compute（而不是插件的另一套 Raster），见 §6.11** |
| 数据 | `splatdata/school_playable.sogdata`：6,150,154 点，86.6 MB（SOG v2 = zip + webp 贴图） |
| 首次解码 | **50 s**，内存约 1.5 GB（`point_data_byte` = 点数 × 240 B） |
| 缓存命中 | **1.0 s** |
| 摆放 | ×25（内容世界尺寸 211 × 160 m）；水平居中；顶面沉到平台下方 **12 m** |

## 6.2 ⚠️ 为什么把文件叫 `.sogdata` 而不是 `.sog`

GDGS 的 EditorImportPlugin 会把 `.sog` 展开成 GaussianResource 写进
`res://.godot/imported/*.res`：6,150,154 点 × 60 float × 4 B ≈ **2.89 GB**，
导出时整份塞进 PCK，exe 直接膨胀到 3 GB。

所以数据统一命名成 **`.sogdata`**：Godot 不认识这个后缀 → 不触发导入器 →
只当普通文件随包携带 → 运行时由 `scripts/sog_runtime.gd` 现场解码。

`SOG_NAMES` 的查找顺序是 `school_playable.sogdata` → `school.sogdata`
（`SogRuntime.find_source()`），所以**清理版优先**；想切回原始版改文件名即可。

`sog_runtime.gd` 与导入器的差异（有意为之，数学逐式对齐、有自检比对）：

1. 只产出渲染真正需要的字段（`point_count` / `point_data_byte` / `xyz` / `aabb`）；
   编辑器碰撞管线用的 `point_data_float` 不生成，省掉 6.15M × 240 B ≈ 1.48 GB 重复副本
2. 解码与打包融合成同一遍循环，不保留 canonical 中间数组（导入器那份 SH 系数单独就 1.18 GB）
3. 缓存默认 `off`，每次启动重新展开

## 6.3 点数据布局（要抽样或自己写解析时看这段）

每个高斯 **60 个 float = 240 B**（`addons/gdgs/importers/builders/gaussian_resource_builder.gd:82`）：

| 偏移(float) | 含义 |
|---|---|
| 0..2 | 位置 xyz，**已经减掉中心** |
| 3 | 恒 0 |
| 4..9 | 3D 协方差（6 个） |
| 10 | 不透明度（0..1） |
| 11 | 恒 0 |
| 12..59 | 48 个 SH 系数 |

`SplatScene.content_bounds()` 就是抽样这个数组算分位数包围盒的
（原始 `aabb` 会被离群 floaters 撑到 15.8 × 3.0 × 12.0，内容实际只有 8.5 × 0.7 × 6.4）。

## 6.4 ⚠️ 这份扫描是「俯拍航拍」，只有从上方看才干净

| 视角 | 结果 |
|---|---|
| 上方 30° 俯瞰 | 干净清晰 |
| 贴地平视（相机 1.6 m 高） | 高斯被拉成长条，严重拖影 |

原因是航拍重建出来的高斯都是朝向天空的扁椭球，从侧面看就被拉长。
**这跟缩放无关，是角度问题** —— 所以「Arisu 站在校园里、越肩相机平视」
这种接法必然糊（本喵渲过四方位对照图，见 `_arisu_captures/_splat/`）。

## 6.5 采用的方案：悬浮记忆平台 + 下沉校园

```
        竞技场 40×40 悬浮平台（y = 0，**无护栏**：走出去就掉下去）
   ──────────────────────────────────────────
                    ↓ 12 m
        校园泼溅 ×25（211 × 160 m，水平居中）
```

- `game.tscn` 的 `Floor` 从 80×80 缩到 40×40 —— 靶子/柱子坐标全在 ±20 内，**一个都没动**
- ⚠️ **原来那四面隐形护栏（`WallPX / WallNX / WallPZ / WallNZ`，高 0.7 m）已经删除**
  （2026-10-14 用户要求）。现在平台没有边界：走出 40 × 40 就往下掉，掉到 y < −60
  由 `game.gd` 的 `FALL_LIMIT` 保险送回出生点。`_verify_splat.gd` 现在验的是
  「护栏确实不在了」+「走出边缘真的会掉」+「掉太深会被送回来」
  - 历史：那圈护栏刻意只做 0.7 m（当时的跳跃顶点 0.87 m），好让助跑起跳能翻出去看校园；
    （跳跃手感在 §1.15 调过一轮，现在是 **1.32 m** —— 护栏早就删了，这条只作历史记录）
    再早还做过 4 m 高，结果「怎么跳都出不去」
- 新增 `SplatScene` 节点：`world_scale = 25`、`auto_place = true`、`top_gap = 12`、`cache_mode = "auto"`
- 新增 `Room609` 节点：真人尺度（×1.8）的画室，**带墙碰撞和门洞**（§6.8）
- 相机与跑打手感**一点没改**
- `game.gd` 加了保险：掉到 y < −60 就送回出生点
- HUD 左上角状态行显示解码进度（一场一行）；底部提示加了「屋内是画室609，平台下是校园」

### 几何上的取舍（本喵量过的）

从平台上平视时，校园被**平台自己的边缘**挡住，只有「地平线 ~ 平台远边」这条带可见。
可见性判据：

```
校园远边到相机距离  >  平台远边到相机距离 × (1 + 下沉量 / 眼高)
```

眼高 1.79 m、走到平台边缘（平台远边距相机约 8 m）时：

- 下沉 **12 m** → 需要校园延伸 > 63 m ✓（×25 的校园半深 80 m，够）
- 下沉 **40 m** → 需要 > 190 m ✗（那时低头也看不到校园了）

**所以 12 m 差不多是 ×25 下的最大下沉量。** 本喵扫过 ×8 / ×12 / ×15 / ×25 四组
（工具 `_probe_platform.gd`），×8 虽然能把 floaters 全压到平台下方，但校园太小，
从边缘也看不到；×25/12 m 是甜点。

## 6.6 性能实测（RTX 4060 Laptop，1600 × 900）

| 配置 | 平均 fps | 最低 | 静态内存 |
|---|---|---|---|
| 显示泼溅（615 万点） | **108.9** | 18 | 1665 MB |
| 隐藏泼溅 | 128.8 | 101 | — |

即插 615 万点大约吃 **20 fps**，日常完全够用（工具 `_probe_fps.gd`）。

### ⚠️ 分辨率、MSAA 与「物理时间稀释」：全屏会让 WASD 看起来失灵

> **病根订正**：本节原先把下面的 2.0 fps 归咎于**渲染面积**，是错的。那组测量本身
> 没问题，但**真凶是 `msaa_3d = MSAA_4X`**。当时据此加的「按面积开方缩小 3D 分辨率」
> 补丁等于把开销从错的地方挪到另一个错的地方 —— 画面被降了 4 倍高频细节，MSAA 的
> 开销却一点没省。订正后的数字见下面「真凶是 MSAA 4×」那一节。

`project.godot` 现在默认**最大化窗口**（`window/size/mode = 2`）。刚打开全屏时，
本喵在画室609（277 万高斯）上量到一组极具误导性的数字：

| 渲染尺寸 | 渲染 fps | **物理帧/秒** | 按 1.5 s 的位移 | 实际速度 |
|---|---|---|---|---|
| **2560 × 1440（全屏）** | **2.0** | **16**（额定 60） | 0.17 m | **0.11 m/s** ⚠️ |
| 1600 × 900 | 20.0 | 64 | 3.0 m | 1.98 m/s ✅ |

**关键在物理那一列**：Godot 每帧最多只跑 `max_physics_steps_per_frame`（默认 **8**）
步物理，所以渲染掉到 2 fps 时 1 秒只推进 2 × 8 = 16 步 —— 只有额定 60 步的 1/3.75，
**物理时间被稀释**，玩家真实速度被打成 **1/18**。症状是「WASD 按了几乎不动」，
和「输入坏了」一模一样。本喵因此**误判过一整轮**：先用 `Input.action_press()`
测出能走 1.93 m，就断定「输入没问题」—— 可那次是**窗口化**跑的，换成全屏才暴露。

> ⚠️ **诊断办法**：位移必须和**帧率、物理帧数**一起报，否则分不清
> 「物理被稀释」和「被碰撞卡住」这两种病。`scripts/_probe_gameplay_input.gd`
> 就是干这个的。另外 `Input.action_press()` **绕过了键盘**，只证明移动逻辑没问题，
> 证明不了「按键能到游戏」—— 要验那条链路得用 `Input.parse_input_event(InputEventKey)`。

#### 真凶是 MSAA 4×，修法是关掉它

用 `scripts/_probe_splat_perf.gd`（**关垂直同步**、每档**预热 15 帧再连测 40 帧**、
三档**交错重复 3 轮**）重测同一台机器、2560×1334：

| 配置 | 三轮 fps | 中位 |
|---|---|---|
| `scale 0.649` + **MSAA 4×** + ACES/辉光/SSAO/雾/调色 | 58.9 / 53.9 / 54.0 | **54.0** |
| `scale 1.000` + **无 MSAA** + 同上后处理 | 43.2 / 42.0 / 44.2 | **43.2** |
| `scale 1.000` + **无 MSAA** + 只留 ACES | 44.0 / 44.4 / 40.4 | **44.0** |

> ℹ️ 这张表是在**后端 = Raster** 时测的（那时它是默认）。切到 Compute 之后
> C1 那一档（0.649 + MSAA 4×）会崩到 **12 fps** —— 见 §6.11 的雷区警告；
> 本工程实际用的 C2/C3 在 Compute 下反而更快。
>
> ⚠️ 量法本身也很关键：第一版探针（`_probe_splat_quality.gd`）开着垂直同步、只测
> 一轮，同一档三次跑差了 **2~30 倍**。那列 fps 是噪声，别引用。

三条结论：

1. **MSAA 4× 即使缩到 0.649 也要生成 1662×866×4 = 576 万采样**，比原生无 MSAA 的
   2560×1334 = 341 万还多 —— 分辨率一直是被 MSAA 挤掉的，不是它自己太贵。
2. **MSAA 对泼溅几乎不涨锐度**：它的作用范围只有 quad 的几何边缘，而高斯的柔边
   来自 fragment 里的 alpha 衰减（`alpha_to_coverage` 也没开）。
3. 辉光 / SSAO / 雾 / 调色在**原生分辨率**下测不出代价（43.2 vs 44.0），可以留着。

所以现在改成：`project.godot` 的 `rendering/anti_aliasing/quality/msaa_3d = 0`，
`game.gd::_fit_render_scale()` 的触发阈值从「面积比 < 0.8」放宽到
`RENDER_SCALE_AREA_RATIO_MIN = 0.16`（≈6 倍设计面积，只有 4K 以上才会碰到）。
净效果：**同一取景下黑板那块的高频能量涨 4.06 倍**（右墙海报 2.14 倍），
只付 −20% 帧率，物理仍有 43 / 7.5 ≈ **5.7 倍余量**。

| 取景区域（同一视角、同一裁切） | 订正前（0.649 + MSAA 4×） | 订正后（原生 + 无 MSAA） |
|---|---|---|
| 黑板（约 12 m 外） | 99.8 | **405.2（4.06×）** |
| 右墙海报（约 8 m 外） | 22.9 | **49.1（2.14×）** |
| 吊扇（约 9 m 外） | 1.4 | 1.9（1.37×） |

读数是「拉普拉斯方差」（裁同一块区域算高频能量，越大越锐）；对照图与逐项读数在
`_arisu_captures/_quality/_compare.png` 与 `_perf.txt`，工具是
`scripts/_probe_splat_quality.gd`（只出图）与 `scripts/_probe_splat_perf.gd`（只出帧率）。

> ⚠️ 这只解决了「像素不够」那一半。同一批图还暴露出另一半是**后端管线**问题 ——
> Raster 后端在 Forward+ 下是在**错误的颜色空间**里合成泼溅的，那一半的差距比
> 分辨率还大（右墙海报锐度 +89%）。见 **§6.11**。

护栏本身仍然保留 —— 物理稀释是真实机制，8K 屏上照样会撞。另外这里踩过两个坑，
都是「量法/API 用错」而不是逻辑错：

1. **不能用 `get_visible_rect().size`** —— `canvas_items` 拉伸模式下它返回的是
   **画布矩形**（= 设计分辨率 1600×900），跟真实渲染尺寸无关。要用 `Viewport.size`
   （= `Window.size` = 渲染目标的像素数）。第一版用错了，于是在 2560×1440 下算出
   「不用缩放」，白改一轮。
2. **不能只在 `_ready()` 里算一次** —— 那一刻窗口还没变成全屏尺寸；回到设计分辨率时
   也必须**显式设回 1.0**，不能「提前 return 什么都不做」。所以挂在 `Viewport.size_changed` 上。

⚠️ 但**渲染相关的自检用例会明显变慢**（每帧都要光栅化 615 万点 + 回读截图；
`_verify_final.gd` 第 5 节的逐帧像素比对实测卡住不动）。所以玩法自检统一加
`-- --splat=off` 跳过泼溅加载：

```powershell
& $g --path $p --script res://scripts/_verify_final.gd -- --splat=off
```

`SplatScene` 支持三个命令行覆盖：`-- --splat=off`（完全不加载）、
`-- --splat-cache=auto|off|refresh`（展开缓存策略）、
`-- --venue=room|campus|all`（只加载指定场地，见 §6.8）。

## 6.7 运行

```powershell
& $g --path $p
```

- 首次启动解码 615 万点约 **50 s**（窗口不冻，左上角有进度条式的状态行）；
  之后 `cache_mode = "auto"` 命中 `user://splat_cache`，**1.0 s** 就位
- 想每次都从压缩包现场展开（发行设置），把 `SplatScene.cache_mode` 改成 `"off"`
- 走到平台边缘低头看，就是整片校园

### 已知瑕疵

数据里 >99.9‰ 的 floaters 被 ×25 放大后高到 y ≈ +24 m，在平台上方表现为
几团白色光斑（像云）。想根治需要用 `splat-transform` 重新过滤数据；
把下沉量拉到 37 m 以上也能压住，但那样校园就看不见了。

## 6.8 「画室609」：平台上的第二块场地

第二份扫描 `splatdata/room609.sogdata` 是**教室内部**（不是航拍），所以它跟校园那份
的接法完全不同：校园只能从上方俯瞰，画室是**站在里面**玩的。它是**真人尺度**、
带**墙碰撞和一个门洞**，并且**罩着出生点**摆（原因见下）。

| 项 | 值 |
|---|---|
| 数据 | `splatdata/room609.sogdata`：2,774,116 点 / 40.7 MB（SOG v2） |
| 裁后点数 | **2,769,851**（丢 4,265，其中椭球过大的 4 个） |
| 首次解码 / 缓存命中 | ≈ 21 s / ≈ 1.5 s |
| `world_scale` | **4.25** → 世界约 **23.9 × 8.3 × 27.2 m**（包围盒，按源测量比例换算） |
| `yaw_degrees` | **248.6**（把房间矩形转成轴对齐，见下） |
| 摆放 | `auto_place = false` + `use_anchor = true`，把源坐标的地板中心 (0.022, −0.333, −0.121) 对到 **(0, 0.03, 4.25)** |
| 地板平面（实测） | y = **0.062** |
| 房间范围（实测） | x ∈ [−12.31, 11.59]，z ∈ [−9.57, 17.64] —— 正好**不探出** 40 × 40 平台 |
| 顶面 / 相机 | 顶面 y = 6.38，玩家相机 y = 1.79 → **头顶余量 4.59 m** |
| 碰撞 | **手摆在 `game.tscn` 里的 5 个盒**：4 面墙（厚 0.3 m），z− 那面被 **1.6 m 门洞**切成 2 段（见下「房间碰撞」） |
| 帧率 | 现在场上**只有这一份**泼溅（校园已搬走），独占那 ≈ 2.9 GiB 的显存预算 |

### 为什么采用 ×4.25

* ×6.4：房间约 36 × 41 m，桌椅相对 Arisu 显得过大
* ×1.8~2.0：接近扫描源文件的真人比例，但净高过低、相机余量不足
* **×4.25（当前）**：在保留较宽敞室内空间的同时，缩小霸王龙与 +X 墙的碰撞冲突；边界、门洞和相机净空以 `_verify_room.gd` 实测断言为准

⚠️ 缩放调整后仍需复跑以下硬约束（均由 `_verify_room.gd` 验证）：

1. **相机到天花板 > 0.6 m**，避免上半屏紧贴天花板
2. **出生点必须在房间的 xz 范围内**，保证第三人称相机位于室内

### 当前场景几何（×4.25 实测）

| 项 | 实测值 |
|---|---|
| 房间包围盒 | **23.9 × 8.3 × 27.2 m**（= 源 5.63 × 1.95 × 6.41 × 4.25） |
| 房间 xz 范围 | x ∈ [−12.31, 11.59]、z ∈ [−9.57, 17.64] |
| 顶面 / 相机 | 顶面 y = 5.43、相机 y = 1.79 → **头顶余量 3.64 m** ✅（> 0.6） |
| 出生点 | (0, 6) —— 在房间内 ✅ |
| 门洞 | z− 面，宽 1.6 m，居中 |
| 碰撞盒 | 5 个，墙厚 0.30 m（**手摆**在 `game.tscn` 里，见下） |

⚠️ 缩放从 ×5 降到 ×4.25 之后，**两位 Boss 都落到墙外了**：霸王龙在 x = 13、
飞猪在 x = −13，而房间只到 ±12.3 左右。这和 ×5 时刚好相反（那时霸王龙的碰撞盒
有 0.72 m 卡进 +X 墙里）。现在想打 Boss 得先从 **z− 的门洞走出去** ——
门正对着靶场，出生时面朝 −Z 就是朝门。

### 为什么房间要「罩着出生点」而不是摆在平台正中央

这一条是缩放改小时才暴露的：出生点在 (0, 0.05, 6)，而第三人称相机在玩家
**背后 3.5 m**（z ≈ 9.5）。如果房间只有 13 m 深却摆在平台正中央（z ∈ [−5.9, 5.6]），
出生点就正好贴在 z+ 的墙上，**相机（z ≈ 9.5）会落到房间外面**，开局看到的是
房间的**外墙** —— 而这份扫描只扫了室内，从外面看是一片糊（`73_door_from_outside.png`
就是这个观感）。

所以 `anchor_world` 用 (0, 0.03, **4.25**)，房间罩住出生点：×4.25 实测房间
z ∈ [−9.6, 17.6]，相机 z ≈ 9.5 稳稳在室内。门开在 **z−**（朝靶场那一面），
出生时面朝 −Z 就正对着门，走出去再走几米就是靶子和 Boss。

`_verify_room.gd` 把这条当成断言验：**出生点必须在房间的 xz 范围内**。

### 房间碰撞：手摆在场景里的 5 个盒（4 面墙 + 1 个门洞）

碰撞**不再由脚本生成**，而是作为普通节点摆在 `game.tscn` 里：

```
Room609
└─ RoomCollision (StaticBody3D)
   ├─ WallXNeg    ┐
   ├─ WallXPos    │ 厚 0.3 m，高 8.2994，盒中心 y = 1.2768
   ├─ WallZNegA   │ z− 那面被 1.6 m 门洞切成两段
   ├─ WallZNegB   ┘
   └─ WallZPos
```

| 墙 | 盒中心 (x, y, z) | shape.size |
|---|---|---|
| `WallXNeg` | (−12.1596, 1.2768, 4.0346) | (0.3, 8.2994, 27.2121) |
| `WallXPos` | (11.4437, 1.2768, 4.0346) | (0.3, 8.2994, 27.2121) |
| `WallZNegA` | (−6.5548, 1.2768, −9.4215) | (11.5096, 8.2994, 0.3) |
| `WallZNegB` | (6.1968, 1.2768, −9.4215) | (10.7937, 8.2994, 0.3) |
| `WallZPos` | (−0.358, 1.2768, 17.4907) | (23.9033, 8.2994, 0.3) |

门洞实测 **x ∈ [−0.8, 0.8]、宽 1.6 m、中心 0**。

**为什么从「脚本生成」改成「手摆」**：生成式碰撞在编辑器里**根本不存在** ——
`build_box_collision` 是在运行时 `_finish()` 里建的（`splat_scene.gd::_build_box_collision`），
所以编辑器树里找不到、看不见、也拖不动。改成节点之后就能直接选中拖手柄、
或在检查器里改 `shape.size`。

⚠️ **`build_box_collision` 现在必须保持 `false`**，否则脚本会再生成一个同名
`RoomCollision`，两套碰撞叠在一起（而 `_verify_room.gd` §5 要求**恰好 5 个盒**）。

⚠️ **盒的数值是静态的**，和 `world_scale` / `yaw_degrees` / `anchor_*` / `crop_*`
绑死 —— 那串数字是把生成算法的输出**抄**进来的。所以房间参数一改就要重新导出并覆盖：

```powershell
& $g --headless --path $p --script res://scripts/_probe_room_collision.gd
# 把 stdout 里「粘进 game.tscn 的文本」那段贴回去（同时也写到
# ..\_arisu_captures\_collision\room609_room_collision.txt）
```

`box_wall_thickness` / `box_door_side` / `box_door_width` / `box_door_center`
**只是参考值**（`build_box_collision` 关着，它们不影响场上的碰撞）。⚠️ 而且这四个数
**已经和手摆的盒对不上了**：`box_door_side = "z-"` 说的是 z− 那面开口，可实际的
`WallZNegA` 把 z− 整面封死，真正的缺口在 **x+ 面**（见下一节）。
`_verify_room.gd` §5 原来拿它们校验，于是那 3 条一直红着（`z− 被切成 2 段` /
`确实顶到了墙` / `从门洞走出了房间`）—— 病根是**拿 `content_world_aabb()` 的
23.9 × 27.2 当房间**，而房间只有 10.7 × 20.6，墙和门的位置整段偏出去 2.8 m。
2026-10-18 把 §5 重写成「房间矩形量 5 个碰撞盒 + 扫缺口找门」，现在
**56 项全绿**：`z− 那面是一整条（没开洞）`、`门洞在 x+ 面、宽 2.10 m、中心 −2.68`、
`顶墙 x = 4.26`、`从门洞跑出去 x = 6.19`。

#### 门板：把**真正的门洞**（= 没有碰撞箱的那一段）糊上一块淡黄色的板

用户原话：「这里可以做个淡黄色的门吗，把门填满，不要漏出破绽，当然这个门没有碰撞
正常穿过，只是视觉上遮住房内」。

**门洞在 x+ 面**：`z = −3.73 ~ −1.63`（宽 2.10 m，全高）。也就是 `WallZNegB`
（x+ 一侧那截返墙，`z` 到 −3.76）与 `WallXPos`（`z` 从 −1.65 起）之间那道
**没有碰撞盒**的缝。从屋里往 x+ 看，扫描出来的真门洞就在这儿 ——
一扇**淡黄的双开门**，位置分毫不差。

> ⚠️ 第一版按 `Room609.box_door_side = "z-"` 建，门板贴到了 **z−** 那面墙上。
> 可那面被 `WallZNegA` 一整条（10.5 m）封死，根本没有洞 ——
> 于是门板悬在实心墙面上，从门外看就是「墙上一块小黄板子」。
> 用户原话：「做错地方了，是放在没有碰撞箱的地方不是放在墙那里」。
> `box_door_*` 那组 export 是给**自动生成**碰撞用的参考值（`build_box_collision` 现在
> 关着），手摆碰撞以后它已经不作数了 —— **别再拿它定位**。

挂在 **`RoomProxy`** 下面（不是 `Room609`），所以它跟着「门内外切换」一起显隐：
站在门外 → 代理墙亮着，门板也在；走回屋里 → 代理墙隐藏，门板跟着消失，看到的是
真的门洞与泼溅。

| 项 | 值 |
|---|---|
| 门洞 | **x+ 面，`z` −3.761 ~ −1.652（2.109 m 宽，全高）** —— 扫出来的「没有碰撞盒」那一段，再用墙盒边界订正到毫米 |
| 门扇 | **2.35 × 2.60 × 0.08 m**（洞口每边多 **0.12** 搭在墙上），缩在墙厚中间（离外表面 0.15 m） |
| 颜色 | **`Color(0.96, 0.90, 0.62)`** 淡黄 + 自发光 0.45（朝外那一面常常背光，纯 PBR 会黑成一坨） |
| 门楣 | 门顶 2.6 m 到墙顶那一段拿**墙的材质**补平：**厚度 = 墙厚（0.30）、法向位置 = 墙心线、宽度 = 精确洞口宽（2.109）、上下顶死** —— 它就是墙的一部分，左右两条边是齐平的对接缝（同平面、同材质、不重叠 ⇒ 不凸出也不 z-fighting） |
| 门框 / 把手 | 四根比墙厚的条（0.14 × 0.12）+ 一颗 0.045 m 的圆柱把手；竖框顶到横条顶面、横条端头与竖框外沿齐平（四角是干净直角） |
| 碰撞 | **没有**：全是 `MeshInstance3D`，人照常穿过去 |

> **2026-10-21 用户「门这里上面有破绽要去除」→「门那里还是不对」（两轮）**：
> 让人看见的「缝」一共四个来源，逐个掐掉：
> ① 门楣比墙面缩进 **4 cm**（第一版为躲 z-fighting）→ 外凸 3 mm（第二版，缝小了但还在）
> → 最终 **厚度=墙厚、贴墙心线、宽度=精确洞口宽**，彻底同平面；
> ② 竖框只顶到 `door_top + 0.07`，横条比它高 7 cm，两个上角各留一个小台阶 → 竖框顶到 `door_top + 0.14`；
> ③ 横条比竖框外沿多探出 2 cm → 宽度改成 `gap + bar`；
> ④ **代理墙自己不平**（最主要的一个）：609 的碰撞盒是手摆的，x+ 那面其实是两段墙，
>    外表面一个在 **x = 4.856**、一个在 **4.808，差 4.8 cm**。代理墙照着碰撞盒建，于是同一面墙
>    上多出一道 4.8 cm 的台阶，正好在门框上方 —— 斜看就是一条竖线，屋顶边缘也跟着缺一块
>    （屋顶按 4.856 建、挑在 4.808 的墙外面）。
>    现在 `_build_room_proxy()` 把四面墙的**外表面**对齐到房间矩形（只动「厚度 ≤ 0.35 m、
>    离矩形 ≤ 10 cm」的墙板，**碰撞体一律不动**，日志：`609 代理墙：1 面墙的外表面被对齐到房间矩形`）；
>    门洞两条边用 `_snap_door_edges()` 订正到墙盒真实边界（−3.761 / −1.652），门楣正好嵌进去。
> 复验：`_probe_roomdoor.gd`（正视 + 顶角特写）+ `_probe_shed_door.gd`（斜仰视，复现用户截图那张）。

**门洞是扫出来的**（`_room_doorway()`）：沿四面墙的**墙心线**（离外表面 0.15 m）每
5 cm 打一个点，落在任何一个碰撞盒里就算「有墙」；取最长的一段「连续没墙、**且两端
都有墙**」的区间（`≥ 0.8 m` 才算门，免得把房间四角的开口也当成门）。这样以后墙上再
开洞、或者碰撞盒挪了位置，门板自己会跟着走，不用再改常量。

⚠️ 四条踩过的：
1. **别用 `box_door_*` 定位**（见上面那段）：它说的是 z−，真的洞在 x+。
2. **别用「内容」盒当房间**：609 的扫描内容盒 23.9 × 27.2（把屋外的东西也框进来了），
   房间（5 个碰撞盒的并集）只有 10.7 × 20.6 —— 按内容盒建，门板会飘到门洞外 2.8 m。
3. **材质要自发光**：朝向门外的那一面正好背光，纯 PBR 在截图里就是一块黑。
4. **验图时人得站在门外**：门内外切换按**玩家位置**判，只挪相机的话泼溅还亮着，
   看到的是糊成一团的点云（第一版就栽在这儿）。

验图：`& $g --path $p --script res://scripts/_probe_door_shot.gd`（**不要** `--splat=off`）
→ `..\_arisu_captures\_door\`：正面 / 近景 / 斜角 / 远景 / 屋里往外看，共 5 张。

#### ⚠️ 手摆的碰撞是「无条件存在」的 —— 跳过加载时必须关掉

这是把碰撞从生成改成手摆后**唯一的语义变化**，而且它真的咬过人：

生成式碰撞挂在 `_finish()` 里，所以 `--splat=off`（或 `--venue=` 不匹配）时
**根本不会生成**，那 11 套带 `--splat=off` 的自检里场上是一间**没有墙的**房间，
子弹想怎么飞怎么飞。改成场景里的静态节点之后，墙**不受加载与否影响** ——
一进场景就在那儿，于是那批自检里凭空多出四面**看不见但打得中**的墙。

实测后果（一次跑出 7 套红，全指向同一件事）：

| 套件 | 红项 |
|---|---|
| `_verify_final` §6 | 靶子掉血 100 → 100（准星压着也打不掉） |
| `_verify_mag` | 靶子掉血 100 → 100 |
| `_verify_turnfire` | 连发期间弹道正确命中靶子 |
| `_verify_boss` / `_verify_boss_pig` | 子弹射线打不到本体；没挡住自检弹道 |
| `_verify_companion_attack` | 同伴开了 0 次火、靶子 5000 → 5000 |
| `_verify_companion` | 七人没跟上/没走回站位、屏幕位置互相挤在一起 |

全都因为那条自检弹道「玩家(6,−4) → Target1(6,−10)」在 z = −9.3 处撞上了
z− 墙（门洞只有 x ∈ [−0.8, 0.8]，而弹道在 x = 6）。

**修法**：`splat_scene.gd` 的两条「跳过」路径都会调 `_disable_placed_collision()`，
把自己名下**预先摆好的** `CollisionObject3D` 全部 `collision_layer = 0`
（不是 `queue_free()` —— 不改场景树、可逆、也不影响自检去数节点）。
语义回到改之前：**没加载的场地不留碰撞**。

⚠️ 以后再加手摆的碰撞节点，记得它是挂在 `SplatScene` 下、会被这条规则一起关掉；
如果你**希望**某块碰撞在 `--splat=off` 时仍然生效，它就不能挂在这个节点下面。

**为什么不用 GDGS 自带那条「从点云生成碰撞网格」的管线**：那要给 277 万点建体素索引
再 marching cubes，慢且结果不可控；这间房**已经轴对齐**、形状就是个矩形，
四面盒子又稳又快，而且哪面是门可以明确指定。

⚠️ 关于「门开在哪一面」本喵量过、量不出来，最后是**按玩法定的**：先试着在
「地板面 ~ +1.2 m」这条带里找墙上的空缺，结果发现这条带里**全是桌椅**（打出来的
XZ 占用图里能看到两排桌椅和中间的走道），墙在 1.2 m 以下几乎没有点；改用包围盒面
去找更糟 —— 包围盒两端那 0.1% 的离群点把面推到了墙外面（x− 面附近 0.35 m 内
**一个点都没有**）。所以门的位置是**设计选择**（朝靶场、正对出生点），不是量出来的，
换数据别指望生成算法能自动找到门 —— 这也是把碰撞改成手摆的一个附带好处：
门的位置现在就是场景里两个盒之间的缝，肉眼可见、随手可挪。

生成算法本身（`splat_scene.gd::_build_box_collision`）**保留着**，`build_box_collision`
默认 `false`；换新数据时先把它打开跑一遍，用 `_probe_room_collision.gd` 导出结果再手摆。

`_verify_room.gd` §5 会真跑物理验证（×4.25 下的实测值）：撞 x+ 墙被挡在墙内面
（停在 **x = 10.99** = 墙内面 11.29 − 胶囊半径 0.3），以及从门洞走出去
（z 从 4.25 跑到 **−10.65**，门在 z = −9.57）。

### ⚠️ 裁剪：这份数据的 floaters 必须裁，不能靠下沉

俯拍重建里总有少量又大又远的离群椭球（本份实测 0.2% 的点，单个椭球尺度可达
15.13 源单位）。校园那份靠 `top_gap = 12` 把它们顶到平台上方就看不见了，
但**摆在平台上的房间没有这个余量**，放大后它们就是糊满屏的大白团。

所以 `splat_scene.gd` 加了 `crop_enabled / crop_margin / crop_max_scale`：
按内容 1‰~99.9‰ 分位盒外扩 0.5 源单位、再丢掉椭球标准差 > 0.5 的点。
实现按**连续段**整段复制（`slice` + `append_array`），277 万点只花约 0.3 s。
⚠️ 这两个阈值是**源坐标单位**，所以和 `world_scale` 无关 —— 改缩放不用重调裁剪。

### ⚠️ 轴对齐：上一版把 288.1 当成对齐角，其实歪了 39.5°

这是本项目第二个「量法本身错了」的坑，值得单独记：

`_probe_room_layout.gd` 打印的「主轴偏角 −18.10°」是 XZ 协方差主轴 **相对 +X**
的角度，却被当成「相对 +Z」用了；而且地板只有 4.87 × 5.40 源单位，**接近正方形**，
主轴本身就不稳定。结果上一版挑的四个候选角（18.1 / 108.1 / 198.1 / 288.1）
**全都歪了 39.5°** —— 房间里所有桌椅都是斜的，出生点还正好卡在一张桌子里面。

换的量法：**墙直方图的峰值集中度** `Σn²/N²`。把点云绕 Y 转一个角度后按 x（和 z）
打 0.25 m 直方图，轴对齐时两面墙会叠进同一格形成尖峰，歪了峰就摊平。
实测：

```
墙直方图集中度（x 峰 + z 峰）
  转 0°（288.1）: 0.0188      转 −39.5°（248.6）: 0.0307
  x 轴 0.00994 → 0.02106      z 轴 0.00889 → 0.00967
```

（这组绝对值是在 ×6.4 下量的，换个缩放就变 —— ×1.8 下是 0.0925；但**要转多少度与
缩放无关**，所以角度结论照用。）

矫正后角谱在 **mod 90° 上严格重复**（矩形特征），峰正落在 0°。

这个判据自带一个**合成自检**：把点云人为转 +23°，扫描必须正好少给 23°
（实测差 0.00°），这样才不会又把符号搞反 —— 本喵在同伴朝向那轮已经栽过一次。
自检在 `_verify_room.gd` §3，换数据或换角度后重跑它，**别凭眼睛调 yaw**。

### ⚠️ 显存：两份泼溅同时加载是按「点数之和」算的

GDGS 把场上所有 `GaussianSplatNode` 的点**合并成一个 GPU 缓冲**
（`addons/gdgs/runtime/render/compute/gaussian_scene_registry.gd` 的
`merged_point_data`），而且 Compute 后端还会按总点数分配裁剪 / 排序 / 实例索引
缓冲。也就是说：

```
校园 6,150,154 + 画室 2,769,851 ≈ 892 万点
点数据        892 万 × 240 B ≈ 2.04 GiB
裁剪缓冲      892 万 × 64 B  ≈ 0.53 GiB
排序键 + 值   892 万 × 10 × 4 × 2 × 2 ≈ 1.36 GiB
                        ─────────────────
                        合计 ≈ 4 GiB（还没算渲染贴图与驱动开销）
```

本机是 RTX 4060 Laptop（8 GB），这个量级要小心。所以 `SplatScene` 加了
**场地标签** `venue` 和命令行开关：

```powershell
& $g --path $p                                            # 两份都加载（默认）
& $g --path $p -- --venue=room                            # 只加载画室609
& $g --path $p -- --venue=campus                          # 只加载校园
& $g --path $p -- --venue=all                             # 等同默认
```

⚠️ `visible = false` **不等于**释放显存：节点还在场、还在注册表里，
GPU 缓冲照样占着。要省显存就得真的按 `--venue` 只加载一份。

### 门内看泼溅、门外看网格（`RoomProxy`）

用户的要求（原话）：「走出 609 门就隐藏高斯泼溅，外部看起来从高斯泼溅变成普通网格，
走回去又隐藏普通网格、显示高斯泼溅」——**位置就是碰撞网格**。

所以 `game.gd` 里加了一层**代理网格**，规则只有两条：

| 玩家在哪 | 泼溅 | 代理网格 |
|---|---|---|
| 房间矩形内 | 显示（扫描的真实画室） | 隐藏 |
| 房间矩形外 | 隐藏 | 显示（干净的方盒房间） |

- **代理盒子照着碰撞盒一个一个复制**：遍历 `Room609/RoomCollision` 的
  `CollisionShape3D`，尺寸取 `BoxShape3D.size`、位置直接抄它的 `global_transform`。
  碰撞在哪儿，墙就在哪儿 —— 不估、不缩放、不对齐到别的什么东西上。
- 再补一块 **0.3 m 厚的顶板**盖在墙顶：碰撞里没有顶，但站在外面从高处看，
  没有顶就一眼看进空房间。配色照 `scenes/mesh_hut.tscn` 那间手工小屋。
- **判定**：墙体的世界包围盒（实测 **10.7 × 8.3 × 20.6 m**）收缩 0.25 m 之后
  `has_point(player)`；进/出各用一条边界（滞回），贴着门框走不会每帧闪。
- 泼溅**没就位之前**代理一直显示：宁可先看到一个实心房间，也别看到一个黑洞。
  `--splat=off` 时同理（那份泼溅永远不加载，房间就一直是实心的）。

对照图（`_probe_room_swap_shot.gd` 一次出两张）：

```powershell
& $g --path $p --script res://scripts/_probe_room_swap_shot.gd
# 门外 → _arisu_captures/_roomswap/outside.png   代理可见 / 泼溅隐藏
# 门内 → _arisu_captures/_roomswap/inside.png    泼溅可见 / 代理隐藏
```

⚠️ 代理**没有窗**：碰撞盒里没有窗，所以外面看是一整面墙。要做窗就得在
`_build_room_proxy()` 里加 CSG 减法（或者摆几个窗洞的盒），属于「要不要更精细」的选择。

### 已知取舍

- **房间有碰撞、但只有四面墙**：地板靠平台自己的 `Floor`（房间地板泼溅不参与物理），
  桌椅、画架**都没有碰撞**（点云不生成碰撞网格），所以你会穿过桌子 —— 只有墙挡得住
- **天花板离相机只有 0.78 m**：真人尺度下天花板不可避免会占掉画面上部，而高斯
  在掠射角会糊（`70_spawn.png` 上半屏那片灰就是这个）。要缓解只能加大 `world_scale`
  （×2.6 → 3.3 m 天花板）或降低相机高度
- ~~**从房间外面看是糊的**：这份扫描只扫了室内，外墙背面没有重建~~ → 现在门外
  显示**代理网格**（见上面那节），只有站在房间里才看泼溅。门仍然朝靶场开、
  房间仍然罩着出生点（那条是为了别的理由：少走两步就进屋）
- **墙是「内容包围盒」做的盒子**，比可视墙面可能差十几厘米：包围盒是 1‰~99.9‰
  分位盒，两端那 0.1% 的离群点会把面往外推一点。要更贴就调 `box_wall_thickness`
  或者以后接 GDGS 的碰撞管线
- **门是设计出来的，不是量出来的**（见上面那节）。门在 z−、宽 1.6 m、正对出生点
- **出生点在房间里、面朝门**：出生点 (0, 0.05, 6) 在房间中段，正前方是过道、再往前
  是门；想换个开场位置就改 `game.tscn` 里 Player 的 transform —— 但那会影响
  §1.11 里几条射击自检的弹道，改之前先看 §1.4 和 §7.2 的注释
- **平台没有护栏**（用户要求删掉）：走出 40 × 40 就掉下去，y < −60 由保险送回出生点
- HUD 左上角是**一场一行**（`hud.gd` 的 `bind_splats()`），两份同时解码时
  能分清是哪一份在等

### 自检

```powershell
& $g --path $p --script res://scripts/_verify_room.gd      # 54 项
```

它会在**入树前**把校园那份摘掉（`_ready()` 是 `add_child` 时才跑的，此刻摘掉就不会
开始解码），然后验：场景结构 / 点数与裁剪统计 / 地板 y 与质心 / **出生点在房间里** /
**相机到天花板的余量** / 世界尺寸 / 轴对齐（含合成自检）/ floaters 是否真裁干净 /
**墙碰撞与门洞（真跑物理）** / HUD 多行是否按行号路由 / Arisu 的朝向 / 7 张渲图。

---

## 6.9 动态 3DGS：坍缩 / 布朗抖动 / 粒子上升

给泼溅加了三个随时间运动的逐高斯效果。**两条实现路线**，选哪条取决于要不要
「每个高斯各自行动」：

| 路线 | 何时用 | 原理 | 后端 |
|---|---|---|---|
| 节点缩放 | `collapse_mode = "uniform"` | 把系数乘进 `_local_basis()` | Compute + Raster |
| 着色器逐高斯 | `staggered` / 布朗 / 上升 | 在 `gaussian_raster.gdshader` 里按 `sidx` 逐高斯求值 | **仅 Raster** |

### 路线一：节点缩放（`uniform`）

白捡的一条路 —— 两套后端本来就共用了这两行：

```glsl
vec4 world_pos = MODEL_MATRIX * vec4(splat_pos, 1.0);              // 位置吃 basis
mat3 world_cov = object_linear * cov3d * transpose(object_linear);  // 尺度吃 basis²
```

`MODEL_MATRIX` 就是 `GaussianSplatNode` 的变换：后端把 MultiMeshInstance3D 作为
**INTERNAL 子节点**挂上去（`raster_render_backend.gd` 原注释写着 *"inherits the
node's transform"*）。所以把系数乘进 `_local_basis()`，所有高斯会**同步**等比变小
并向 `offset` 收敛，**插件一行都不用改**。

`use_anchor` 时 `offset = anchor_world − basis·anchor_source`，basis→0 时
`offset→anchor_world` —— 于是**坍缩点精确可控**。测试场景钉在原点，实测
`坍缩点 = (0.000, 0.000, 0.000)`。

判据：包围盒尺寸必须**精确**等于 `k × 原尺寸`。

| t | 系数 k | 实测尺寸 | 判定 |
|---|---|---|---|
| 0.000 | 1.00000 | 16.89 | OK |
| 0.500 | 0.87500 | 14.78 | OK |
| 0.850 | 0.38587 | 6.52 | OK |
| 1.000 | 0.00040 | 0.01 | OK |

9 档 0 档不符，小数点后 4 位吻合。**不取 0**：全 0 的基矩阵是奇异的，Godot 会报错。

### 路线二：着色器逐高斯（错峰 + 布朗 + 上升）

节点缩放做不到「每个高斯各自行动」，所以另开一条：

| 文件 | 职责 |
|---|---|
| `addons/gdgs/.../materials/gaussian_raster.gdshader` | 按 `sidx` 逐高斯求值 |
| `addons/gdgs/.../raster/raster_render_backend.gd` | `_drive_collapse()` 每帧轮询节点属性 → 推入材质 |
| `addons/gdgs/runtime/nodes/gaussian_splat_node.gd` | `Dynamic` 组导出，**只是数据，不含逻辑** |
| `scripts/splat_scene.gd` | 对外参数 + 每帧刷新 |

**每个高斯的随机数不占一点显存。** 光栅路径里 `sidx` 在 `use_order` 打开后就是
**源索引**，直接拿它做哈希当种子：

```glsl
float r = anim_hash01(float(sidx) + float(anim_seed));
```

277 万点若各存一个随机数要十几 MB，哈希是零成本；而且**种子稳定** ⇒ 每个高斯的
错峰时刻与漂移方向在整个动画里不会逐帧乱跳。

#### 三个效果

| 效果 | 主要参数 | 数学 |
|---|---|---|
| 错峰坍缩 | `collapse_stagger` | `lt = clamp((t − r·stagger)/(1−stagger), 0, 1)`；位置 `mix` 向 `anim_center`，协方差乘 `(1−e)²` |
| 布朗抖动 | `brownian_amp` / `brownian_freq` | 两段八度正弦叠加，以**原位置为中心**，硬上界 `1.5 × amp` |
| 粒子上升 | `rise_speed` / `rise_jitter` / `rise_span` / `rise_side` / `rise_loop` | 每高斯随机速度倍率 `[1−j, 1+j]`，`splat_pos.y += speed·sp·t` |

⚠️ **错峰公式里的 `/(1−stagger)` 是必需的** —— 它同时做归一化，保证所有高斯仍在
`t = 1` 处收齐，否则错峰越大尾巴拖越长。

⚠️ **`rise_fade` 必须 > 0。** 循环模式靠 `fract(risen/span)` 把粒子送回底部，各高斯
速度不同 ⇒ 回绕时刻也不同（所以不会整场同时跳一下）；但**单个**粒子的回绕仍会
瞬移，必须靠两端淡出遮住。侧向偏移乘 `ph` 是同一个道理：从底部出发时偏移恰为 0，
而那一刻正被淡出遮住。

⚠️ **`min_pixel_size` 后端没设**（保持 shader 默认 `0.0`），所以次像素剔除是关的。
收缩过程中高斯不会突然消失，会一路平滑缩到重叠、中心越来越亮 —— 这是「坍缩成
奇点」该有的观感，不是 bug。

#### 验证：三种判据，各有各的适用范围

| 效果 | 判据 | 为什么必须换 |
|---|---|---|
| `uniform` | 包围盒 = `k × 原尺寸` | 节点缩放确实改变包围盒 |
| `staggered` | **画面覆盖率** | 逐高斯坍缩**不缩放节点**，包围盒纹丝不动，原判据失效 |
| 上升 | **亮度重心上移** | 对整体缩放免疫（等比放大会把所有像素一起放大，重心不动）⇒ 重心上移只可能来自粒子真的位移 |
| 布朗 | **同一 t 连拍两帧做像素差** | 单帧看不出抖动；两帧的 `collapse_t` 与节点变换完全相同，**唯一变量是时间** |

实测（`--mode=staggered --stagger=0.6 --brown=0.02 --rise=0.6`）：

- 覆盖率 `0.2169 → 0.0000`
- 同 t 两帧像素差：均值 `1.309` / 峰值 `164` / **4.88%** 像素明显变化
- 上升：亮度重心 `0.5943 → 0.5523`（上移 **4.20%** 屏高）
  手算校验：`0.6 源单位/秒 × 0.9 s × 2.5 = 1.35 m`，相机距原点 27.8 m、
  fov 60° ⇒ 屏高 32.1 m ⇒ `1.35 / 32.1 = 4.2%` —— **实测与预测吻合到小数点后一位**

⚠️ **上升与世界无关的判据要用「手动时钟」跑**（`dynamic_auto_time = false`），
否则两次拍摄之间到底过了多少真实时间取决于渲染帧率，位移量会飘。本工程在帧率上
栽过两轮（headless 约 6 fps / 真窗口实测约 2000 fps，见 §1.11）。

⚠️ **改着色器时最容易犯的错是「声明了 uniform 却没在 `vertex()` 里用」。**
本喵就这么栽过：uniform 与噪声函数都加好了，`vertex()` 里忘了调用，覆盖率五档
纹丝不动（`0.2167`）才暴露出来 —— 着色器**不报错**，只是什么都不做。所以判据
必须能测出「有没有真的生效」，不能只看有没有编译错误。

### 探针

```powershell
# 逐高斯错峰 + 布朗：覆盖率 + 同 t 像素差
& $g --path $p --script res://scripts/_probe_collapse.gd -- `
      --sog=res://splatdata/collapse_test.sogdata --scale=2.5 `
      --mode=staggered --stagger=0.6 --brown=0.02 --brownfreq=1.5 `
      --t=0,0,0.4,0.7,0.9,1.0

# 粒子上升：亮度重心上移（手动时钟，每档 +0.3 s）
& $g --path $p --script res://scripts/_probe_collapse.gd -- `
      --rise=0.6 --risejitter=0.8 --risespan=1.5 --riseloop=0 --risestep=0.3 `
      --t=0,0,0,0
```

输出到 `..\_arisu_captures\_collapse\`（帧名带全局拍摄序号 `_iN`）。
拼图与像素差用同目录的 `check.py`，**必须用自带的 Python** —— 系统那个没有 Pillow：

```powershell
& "C:\Users\WY157\.dsh\dsh-runtimes\dsh-primary-runtime\dependencies\python\python.exe" `
      check.py C:\Users\WY157\Desktop\GODOT\_arisu_captures\_collapse
```

### 对外接口

```gdscript
$Room609.collapse_enabled = true
$Room609.collapse_mode = "staggered"   # uniform = 节点缩放，两后端通用
$Room609.collapse_stagger = 0.6
$Room609.collapse_shader_fade = 1.0
$Room609.brownian_amp = 0.02           # 源坐标单位；这份扫描 6.8 单位宽
$Room609.brownian_freq = 1.5
$Room609.rise_speed = 0.6              # 源坐标/秒
$Room609.rise_loop = true
$Room609.rise_span = 1.5
$Room609.play_collapse()               # 或 set_collapse(0.5) 手动驱动
```

⚠️ **这三个效果只有 Raster 后端实现了**。Compute 侧的 `gsplat_projection.glsl`
有它自己的一套 `time_factor` 入场动画，但**没有**错峰坍缩、布朗漂移与上升，所以
本项**不保持两后端 parity** —— 这与那两个文件顶部声明的「协方差 / 重光照 parity」
是两码事，后者没动。

⚠️ 三个效果**可以叠加**：它们是相互独立的偏移量。`_advance_dynamic` 只在
「错峰模式 **或** 布朗 **或** 上升」任一开启时才每帧推参数，三者全关时零开销。

⚠️⚠️ **而本工程现在的默认后端是 Compute（§6.11）**，因为 Raster 在 Forward+ 下
的颜色合成空间是错的（会把画面拖灰拖糊）。要看这三个效果就得**
临时把 `gdgs/rendering/backend` 改回 `"Raster"` 重启**——`_probe_collapse.gd`
那套演示只在 Raster 下有效。

---

## 6.11 ⚠️ 必须用 Compute 后端：Raster 在 Forward+ 下会在错误的颜色空间合成

### 现象

画室609 在游戏里**发灰、发糊、对比度低**，同一份数据在网页查看器（SuperSplat /
知天下）里却通透锐利。**在同样的分辨率、同样的 MSAA、同样的色调映射下**都差一截 ——
所以这不是分辨率问题。

### 根因：两套后端在**不同的颜色空间**里累加泼溅

| | Raster | Compute |
|---|---|---|
| 合成空间 | **线性** —— `fragment()` 里**逐高斯**先 `srgb_to_linear(albedo)`，再走 Godot 标准透明混合 | **sRGB(γ)** —— 在离屏 `rgba32f` 缓冲里按 γ 空间累加，**最后一次性**转线性再叠回场景 |
| 排序 | CPU 计数排序 + **组宽 32 近似**（§6.10） | **GPU 基数排序，逐高斯精确** |
| 光栅化 | 每高斯一个 instanced quad，走硬件透明通道 | 16×16 瓦片 → 独立缓冲 → Compositor 合成 |
| 与场景网格的遮挡 | 硬件深度测试，**几何精确** | 深度剔除 + `depth_bias`，**要调**（见下） |

Compute 侧的 `runtime/compositor/shaders/gaussian_composite.glsl`：

```glsl
vec3 gsplat_straight = unpremultiply_color(gsplat_color.rgb, gsplat_alpha);
vec3 gsplat_linear   = srgb_to_linear(gsplat_straight) * gsplat_alpha;  // ← 先累加，后转
vec3 composited_color = gsplat_linear + scene_color.rgb * (1.0 - gsplat_alpha);
```

3DGS 的 SH 与 alpha 是在 **γ 空间**训练的，参考实现也在 γ 空间累加。γ→线性是凸函数，
`mean(linear(c)) ≥ linear(mean(c))`，所以线性空间累加会**抬亮暗部、压平对比**。
一个像素上叠 10~50 层高斯时这个偏差会累积成肉眼可见的"灰雾"。

插件作者自己知道这件事，`raster/materials/gaussian_raster.gdshader` 第 143-152 行的
原注释就写着 *"the **blend-space difference is inherent to the standard pipeline**"*。
而且 `OUTPUT_IS_SRGB` 只在 **Compatibility** 渲染器下为真 —— 也就是说
**Raster 后端只有在 Compatibility 上才是对的**，Forward+ 上必然走错空间。

> 这条对别的引擎同样成立：任何"线性 HDR 管线 + 不做特殊处理的泼溅材质"都会踩，
> UE 的延迟管线就是典型。

### 实测（同一相机、2560×1334、同 ACES、同关 MSAA，**只换后端**）

| 取景区域 | 指标 | Raster | Compute | 变化 |
|---|---|---|---|---|
| 右墙海报 | 锐度（拉普拉斯方差） | 49.2 | **92.8** | **+89%** |
| | 平均饱和度 | 0.052 | **0.070** | +35% |
| | 对比度（亮度 σ） | 0.121 | **0.157** | +30% |
| 黑板 | 锐度 | 404.8 | **439.7** | +9% |
| | 饱和度 | 0.158 | **0.200** | +27% |
| 地板斑驳 | 锐度 | 920.4 | **1050.6** | +14% |

### 帧率：Compute 更快，**但和 MSAA 4× / 降分辨率放在一起会崩**

用 `scripts/_probe_splat_perf.gd`（关垂直同步、每档预热 15 帧再连测 40 帧、
三档**交错重复 3 轮**，所以同一行里的三个数才可比）分别强制两个后端各跑一遍：

| 配置 | Raster 三轮 / 中位 | Compute 三轮 / 中位 |
|---|---|---|
| C1 `scale 0.649` + **MSAA 4×** + 全套后处理 | 52.1 / 52.1 / 52.2 → **52.1** | 11.3 / 12.2 / 12.1 → **12.1** ⚠️ |
| C2 `scale 1.000` + **无 MSAA** + 全套后处理 | 37.7 / 38.0 / 37.4 → **37.7** | 44.0 / 61.8 / 61.6 → **61.6** |
| C3 `scale 1.000` + **无 MSAA** + 只留 ACES | 39.3 / 38.9 / 38.9 → **38.9** | 48.6 / 65.3 / 65.3 → **65.3** |

两条结论：

1. **本工程实际用的那一档（C2/C3）Compute 快约 1.6 倍**（61.6~65.3 vs 37.7~38.9）。
2. ⚠️ **Compute 千万不要和「MSAA 4× + 降分辨率」一起用** —— 那一档只有 **12 fps**，
   比 Raster 的 52 还慢 4 倍。Compute 把泼溅渲进离屏缓冲，分辨率与 MSAA 会同时
   乘到那个缓冲上，而它不像标准网格管线那样能省。好在 §6.6 已经把 MSAA 关掉、
   分辨率放开到原生，正好避开了这颗雷 —— **但切回 Raster 时别忘了这条**。

> ⚠️ 跨进程的绝对帧率在这台笔记本上抖得很厉害（同一档三次跑差过 2~30 倍，见 §6.6），
> 所以只有**同一进程内交错重复出来的中位**才可信。单跑一次得到的 37~38 fps
> 就是这种噪声，别当结论。

对照图与逐项读数：`_arisu_captures/_backend_ab/_compare_backend.png`。
工具：`scripts/_probe_splat_backend.gd`（`--backend=` / `--bias=` / `--tag=` / `--hide-floor`）
+ `_arisu_captures/_backend_ab/_compare_backend.py`。

### 接线：为什么用 autoload 而不是改场景

Compute 后端不在标准网格管线里画泼溅，它渲染到离屏缓冲、再由
`GaussianCompositorEffect`（一个 `CompositorEffect`）合成回场景缓冲。而 `Compositor`
在 Godot 4 里**只能挂在 `Camera3D` 上** —— 没有它就一张泼溅都看不到，而且失败得很安静。

自检与探针会**自己 `new` 一台相机再 `make_current()`**（例如 `_verify_room.gd`），
那种相机上不会有 Compositor。所以做成 autoload `scripts/splat_compositor.gd`：
逐帧盯着根视口的「当前相机」，没挂就挂上（按实例 id 缓存，不重复重建）。
正常会话只会看到 1~2 行 `[SplatCompositor] 已为相机…`，刷屏就说明缓存判据失效了。

### ⚠️ 共面地板：Compute 的深度剔除会和场景方盒地板打架

`depth_rejected = gsplat_depth > scene_depth + depth_bias`。而 `game.tscn` 那块
兜底方盒地板 `Floor/Mesh` 的顶面**正好在 y = 0**，扫描出来的地面在 **y ≈ 0.03**
—— 两者共面，于是扫描地面被判成"在场景几何后面"而**整片剔掉**，露出深色方盒：
地板上是一片黑洞。五条路都试过：

| 做法 | 地板 | 角色 / 房间外 | 结论 |
|---|---|---|---|
| `depth_bias` 0.05（默认） | ❌ 成片黑洞 | ✅ 完好 | |
| `depth_bias` 0.5 | ✅ 干净 | ⚠️ 0.5 m 内的泼溅盖住腿脚 | ✗ 偏置是**全局一个数**，地板和角色差一个数量级，调不拢 |
| 关掉深度剔除 | ✅ 干净 | ❌ 角色被泼溅整个盖住 | ✗ |
| `Floor/Mesh` 改 `DEPTH_DRAW_DISABLED` | ❌ **更糟** | — | ✗ Godot 的不透明深度**预通道**照样把它写进深度缓冲，`scene_depth` 里仍有它；彩色通道还糊住下半屏 |
| 方盒地板整体下压 | — | — | ✗ 要让 20 m 外的掠射角也不冲突得压到接近 1 m，走出门就是悬空平台 |
| 整块**藏掉** `Floor/Mesh` | ✅ 干净 | ❌ **房间外没地面** | ✗ 见「坑一」 |
| 按世界包围盒挖 4 块轴对齐盒子 | ✅ 干净 | ❌ **四角真空** | ✗ 见「坑二」（房间是斜的） |
| **用 CSG 挖掉房间那一块** | ✅ **干净** | ✅ **完好** | ✅ **采用** |

#### ✅ 采用：用 CSG 把方盒地板挖掉房间那一块

保留整块方盒地板，只把房间占位的那一块切掉 —— 房间里靠扫描地面，房间外照旧是
方盒平台。位置、碰撞体、`--splat=off` 行为**全都不动**。

实现：`game.gd::_on_splat_loaded` → `_carve_fallback_floor()`。用
`CSGCombiner3D` + `CSGBox3D`（`OPERATION_SUBTRACTION`）做布尔减法，洞的变换
取 `Room609.global_transform * splat_node.transform`，尺寸取房间的
`content_min/content_max` —— 所以**洞就是房间自己那个旋转矩形**，和扫描地面严丝合缝。
生成节点名 `FloorCarved`（`Slab` = 板子，`RoomHole` = 挖掉那块），原来那块
`Floor/Mesh` 藏掉。`Floor/Collision` 始终是完整的 40 × 40 m，玩家站在 y = 0。

`FLOOR_HOLE_MARGIN`（默认 **−0.15 m**）是洞相对房间 footprint 的外扩量。
**故意取负数**：让平台和扫描地面重叠一条 15 cm 的窄边（在墙根，基本看不见），
而不是留一条头发丝宽的缝 —— 缝下面就是几百米高的天空。

想回到一整块方盒地板（排查别的问题时）：`-- --solid-floor`，或把
`CARVE_FALLBACK_FLOOR` 改成 `false`。

#### ⚠️ 坑一：不要「整块藏掉」

第二版是整块藏掉 —— 房间里确实完美，**但房间外那片平台没影了**。
`Floor/Collision` 还在，于是玩家走出那扇 3.88 m 的门之后：

- **站在看不见的地板上**（症状："地板不见了"）
- 人已经钻进扫描墙壁的**背面**。扫描只拍了房间**内部**，从外面看整间房就是
  一团糊 —— 于是画面变成「背景一坨糊 + 网格角色很清楚」的诡异状态
  （复现图：`_arisu_captures/_gameplay/carved_outside.png`）

**这是本工程最像"渲染坏了"的一个假象**，实际只是"走到了一堵单向墙的外面"。

#### ⚠️ 坑二：洞不能按「世界轴对齐包围盒」挖

第三版用房间的**世界包围盒**切四块轴对齐的盒子，结果**平台中间破出一大片真空**
（症状："中间这段怎么空了"）。原因是房间是**斜的**：

| | 尺寸 |
|---|---|
| 房间世界**包围盒**（`content_world_aabb()`） | 23.9 × 27.2 m |
| 房间**实际** footprint（`yaw_degrees = 248.6`） | 22.6 × 16.8 m |

包围盒比房间大了 **270 m²**，那四个角落在房间外面 —— 既没有扫描地面、也没有
方盒地板。所以必须让洞跟着房间的**真实朝向**走，这也是这里改用 CSG 的原因
（手摆的盒子只能轴对齐）。

诊断手段：`scripts/_probe_gameplay_shot.gd -- --outside`（把相机架到平台上看房间）
和 `-- --tag=` 出图。

> 顺带确认：这两个坑**和 Compute 后端无关**，Raster 下叠加同一套地形也会一样 ——
> 差别只是共面黑洞只在 Compute 上出现。

#### ⚠️ 坑三：洞也不能按「泼溅的内容盒」挖（2026-10-18 修）

第四版把洞改成跟着房间的**真实朝向**走（CSG 减法），方向对了，但尺寸用的是
`content_min/max` —— 那是**源坐标系的内容盒**，经过 `yaw = 248.6°` 之后在世界里
是一个 22.34 × 16.50 m 的斜矩形。问题在于这个盒子里**装的不只是房间**：

| | 尺寸 |
|---|---|
| 泼溅内容盒（旋转后，实际挖出来的洞） | 22.34 × 16.50 m |
| 房间墙体矩形（`Room609/RoomCollision` 的世界 AABB） | 10.70 × 20.64 m |

窗外的校园、拍摄时的离群点都在内容盒里，于是平台中间被挖掉一大圈
**既没有方盒地板、也没有扫描地面**的真空 —— 从高处往下看就是「地板中间没填满」，
角色还踩在看不见的 `Floor/Collision` 上。

现在洞直接量**房间墙体**的世界 AABB（各收 15 cm，墙根重叠，见
`FLOOR_HOLE_MARGIN`）：洞里只剩房间本身（扫描地面铺满它），洞外一直到平台边沿
全是地砖。实测日志：

```
[Game] 房间泼溅就位：方盒地板挖掉房间那一块（CSG 减法，洞 = 房间墙体矩形）
[Game]   洞 世界尺寸 10.40 × 20.34 m（房间 10.70 × 20.64 m，外扩 -0.15 m），中心 (-0.5, 0.0, 3.54)
```

`--splat=off`、或房间泼溅加载失败时**挖洞不执行**，方盒地板保持整块，
所以 11 套玩法自检完全不受影响。

### 切回 Raster
```powershell
# 只有为了看 §6.9 那三个逐高斯动态效果才需要
# 把 project.godot 的 [gdgs] rendering/backend 改成 "Raster" 再重启
```

Raster 的排序延迟问题（§6.10）在 Compute 上**不存在** —— Compute 走 GPU 基数排序。

---

## 6.10 ⚠️ 快速转身时画面糊掉 0.8 秒（Raster 排序延迟，已修）

**现象**：猛地回头，转身方向那一整片高斯**不是缺一块，而是糊成一团白**，
大约一秒后「浮现」出完整画面。

**这不是「没加载」**，是 Raster 后端的排序表比相机落后了整整一次排序的时间。

### 成因（三处源码合起来）

| 文件 | 干了什么 |
|---|---|
| `raster_sorter.gd` | 16 位计数排序，**逐高斯**排序。2,774,116 点实测 **812 ms**（`_probe_sort_cost.gd`） |
| `raster_sort_job.gd` | 双缓冲：排序在工作线程跑，主线程继续用**上一张**排序表渲染 |
| `raster_render_backend.gd` | `_drive_entry` 里 `not entry.job.is_running()` 挡住重踢 —— 飞行中的 812 ms 内不会再排，落地才 `_upload_order` |

排序表的含义是「离相机由远到近的绘制顺序」。方向反 180° 就变成**由近到远**：
远端几何最后画、把近端整个盖住。所以看到的是「远处的东西糊了一大片」，
而不是「空的」。812 ms 后新表落地，画面才「浮现完整」。

### 量出来的

`--splat=off` 的那 11 套自检碰不到这条路径，所以专门写了两个探针
（`_probe_sort_cost.gd` 纯 CPU；`_probe_stale_order.gd` 真渲染、盯排序表内容摘要）。
实测（RTX 4060 Laptop，room609 ×4.25，2,769,851 点，960×540）：

| 量 | 修前 | 修后 |
|---|---|---|
| 逐高斯排序单次 | **812 ms** | —— |
| **转身 → 新排序表落地** | **789 / 810 ms** | **49 ms** |
| 首次排序表落地 | 1,213 ms | 1,253 ms（多出的是一次性建质心） |
| 排序表尺寸 | 1665 × 1664（逐高斯） | **295 × 294（逐组）** |

### 修法：只排「每 32 个高斯一组」的质心

关键发现：**这份数据的源顺序本身就有很强的空间局部性** ——

```
相邻点平均距离    0.022071
随机点对平均距离  2.162575
相邻 / 随机 = 0.01021          ← 比随机近 100 倍
```

（`splat-transform` 之类的导出器会按空间曲线重排点。）既然相邻的高斯本来就挨着，
就没必要逐高斯排序：**每组求一个质心、只排组**，组内直接按源顺序连排。
排序量少 group 倍，着色器侧只多一次除法与取模（`gaussian_raster.gdshader`）：

```glsl
int og = sorted_pos / order_group;
sidx = order_tex[og] * order_group + (sorted_pos % order_group);
```

| 组宽 | 组数 | 建质心（一次性） | 排序（每次重排） | 相对逐高斯 |
|---|---|---|---|---|
| 1（修前） | 2,774,116 | —— | 748 ms | 1× |
| **32（现在）** | **86,692** | 81 ms | **25.6 ms** | **29×** |
| 128 | 21,673 | 71 ms | 8.1 ms | 93× |

建质心那 81 ms 是 O(n) 的 GDScript 累加，**放在工作线程里做且只做一次**
（`raster_sort_job.gd::_run`）—— 放主线程就是加载完成那一帧的卡顿。

### 为什么组宽取 32 而不是 128

组内是源顺序连排，所以**组内深度乱序的量级 = 组内空间离散度**，实测随组宽按 √group 增长：

| 组宽 | 组内平均离散度（源单位） |
|---|---|
| 128 | 0.0468（≈ 两个高斯间距） |
| **32** | **约 0.023 ≈ 相邻高斯平均间距 0.0221** |

取 32 时「组内乱序不到一个高斯间距」，而它的 25.6 ms 已经只相当于一帧半（60 fps），
128 省下的 17 ms 换不到什么。要更快就调 `raster_render_backend.gd` 的 `ORDER_GROUP`。

**质检办法是拿逐高斯精确排序当参照物**：探针自己硬算一份精确排序（708 ms，
只在探针里付这个代价）替换材质的排序表再拍一张，两张图对比 ——

```
组顺序（线上走的那条路） vs 逐高斯精确排序   平均差 0.0315
```

参照物：资源顺序 vs 正确 = 0.0757，陈旧排序表 vs 正确 = 0.1090，
**完全另一个朝向** vs 正确 = 0.19。所以 0.0315 只是逐像素 alpha 混合的细微抖动，
并排看分不出来（`..\_arisu_captures\_stale_order\montage.png` 第 3、4 格）。
另外「转一圈转回来」重拍的图与基准差 **0.0000** —— 排序结果是确定的，不抖。

### ⚠️ 两个量法上的坑（本喵都栽过）

1. **判据不能看「相邻帧是否变化」。** 陈旧排序表期间画面本来就是**冻结**的，
   「不变」恰好是最不可靠的信号 —— 第一版探针因此把一个假的「收敛」当成落地了。
   要盯**排序表字节摘要**（`ImageTexture.get_image()` + `HashingContext`）。
2. **量延迟时不能回读画面。** `root.get_texture().get_image()` 在 960×540 上要
   **~190 ms**，会把主线程整个卡住，而主线程的 `_drive_entry` 才是 `poll()` +
   上传排序表的地方。一抓图，量到的就不是「排序多久」而是「回读多久」
   —— 本喵因此先量出个假的 215 ms。排序表的 `get_image()` 只有 347 KB
   （表项是组不是点），几乎不要钱，可以放心轮询。

### 还会退化的情形

`_choose_order_group()` 在装配时验一次局部性（固定种子、采样 3000 对、主线程 1~3 ms）：
比值 > 0.25 就退回逐高斯排序并打一条提示。**源顺序没有局部性时，组内连排会退化成
全随机**，那比逐高斯排序还差，所以这道闸不能省。种子固定是为了让同一个资源每次
判出来的组宽一致 —— 否则会出现「这次启动用了分组、下次没用」的随机画面差异。

### 探针

```powershell
# 排序成本 + 源顺序局部性（纯 CPU，几秒）
& $g --headless --path $p --script res://scripts/_probe_sort_cost.gd

# 转身延迟（真渲染，盯排序表，**不回读画面**）
& $g --path $p --script res://scripts/_probe_stale_order.gd
# 出图 → ..\_arisu_captures\_stale_order\，拼图用同目录 montage.py（必须自带 Python）
```

### 已知取舍

- 这是**近似**排序（组内按源顺序），不是精确排序。旋钮见上表。
- 只改了 Raster 后端；Compute 后端走 GPU 基数排序，没有这个问题。

---

# 七、Boss：霸王龙优香 + 飞猪优香

两位 Boss **现在都会主动攻击玩家了**（§7.5）：站在平台上、吃得下子弹、受击闪白、
打光后扑倒并在数秒后站起来，同时会在地面画预警圈打人 ——
霸王龙是「**重击型**」（圈大、伤害高、击退远），飞猪是「**骚扰型**」（圈小、冷却短）。
两者在「怎么量尺寸」上是两条路（见 §7.6），但在「怎么攻击」上**共用
`scripts/boss_attacker.gd`**，各自只配一套参数。

|  | 霸王龙优香 | 飞猪优香 |
|---|---|---|
| 来源 | `压缩文件_by_一个睿智_….rar` → `优香霸王龙.fbx` | `飞猪优香 (2)_by_一个睿智_….zip` → `猪猪优香.fbx` |
| 有骨骼吗 | ✅ 73 根（名字全是 `Bone`/`Bone.001`… 未命名） | ❌ 纯静态网格 |
| 有动画吗 | ❌ 空动画栈 | ❌ 没有 |
| 定尺寸靠 | **骨架**包围盒 `_bone_box()` | **网格**包围盒 `_mesh_box()` |
| 本体朝向 | +Z | +Z（鼻子 z=+2.17、尾巴 z=−1.95） |
| 场上位置 | `(13, 0, −8)`，绕 Y −90° 朝 −X | `(−13, 0, −8)`，绕 Y +90° 朝 +X |
| 身高 / 血量 | 4.5 m / 3000 | 2.6 m（含光环）/ 1800 |

## 7.1 这个 FBX 里有什么

| 你可能会问 | 答案 |
|---|---|
| 有 glb 吗 | ❌ 没有，是 **FBX**（版本 7400，12.1 MB）+ 3 张 PNG 贴图 |
| 有动画吗 | ❌ **没有**。Godot 导入后连 `AnimationPlayer` 都没有；二进制里 `AnimStack = 1` 但 `KeyTime`/`KeyValueFloat` **全是 0**，也没有 `AnimCurveNode`/`AnimLayer` —— 是 Blender 导出时留下的**空动画栈** |
| 有什么 | 73 根骨骼（名字全是 `Bone`/`Bone.001`… 未命名）、9 个网格、约 **31 万三角形**、5 个材质、4 个 `BoneAttachment3D` 挂件 |

诊断工具：`scripts/_probe_boss.gd`（节点树/骨骼/动画/材质）、
`..\_godot\probe_fbx.py`（不导入直接扫二进制）。

## 7.2 ⚠️ 两个坑（都踩过，改参数前务必看）

**① 网格顶点在「绑定空间」，跨度是骨架的约 298 倍 —— 必须保留蒙皮。**

- 网格顶点算出来的世界包围盒是 **8732** 单位，而**蒙皮后**的模型只有 **29.3 高 / 82 长**
- 本喵按 8732 取景 → 渲出来是「一个像素点」，一度以为模型塌了
- 反过来把 `skin = null` 想当刚性网格用 → 形状散成一片「刀刃」（顶点靠蒙皮才成型）
- **正确做法**：用 **骨架的世界包围盒**（`get_bone_global_pose`）归一化

**② 材质里没有 albedo 贴图 → 整只白模，而且必须「按材质分别绑」。**

3 张贴图跟 3 个材质名是一一对应的（认名字 + 看内容都能对上）：

| 材质 | 贴图 | 内容 |
|---|---|---|
| `材质`（4 个身体部件共用） | `tex/boss_body.png`（原 `身1.png`，71 KB） | 紫皮躯体展开图（UV 岛形状就是一条龙），带优香的白衬衫/黑马甲/蓝领带 |
| `2501_other`（胸牌） | `tex/boss_props_atlas.png`（原 `other_BaseColor.png`，1.9 MB） | MILLENNIUM 校徽 + 工牌条码 + 皮带扣图集 |
| `材质.001`（球/嘴） | `tex/boss_mouth.png`（原 `材质.001 Base Color.png`，53 KB） | 淡紫底 + 锯齿牙齿 |

❌ 本喵第一版把 1.9 MB 的 `props_atlas` 糊到**身体**上 → 整只变成"一件校服"。
排 3! = 6 种组合渲图对比后（`scripts/_probe_boss_texperm.gd`，
对照图 `_arisu_captures/_boss/90_texperm_sheet.png`），正确的就是**组合 5**：
身体=`身1`、胸牌=`other`、球=`材质.001`。

**③ 挂件不用隐藏（本喵之前判断错了）。** 光环/胸牌/球/方块按**真实渲染尺度**都是合理的：

- 光环 1.31 × 0.64 × 1.36 m，飘在头顶 `y = 5.59`（身体高 4.5）
- 胸牌 0.13 m 在胸前，球 0.68 m 在头侧，方块 0.6~0.8 m

之前判成「缩放差 1~2 个数量级」是拿**蒙皮前的 8732** 当参照算的，参照系就是错的。
`boss.gd` 的 `hide_accessories` 现在默认 `false`（想只留身体再打开）。

还有一个更隐蔽的坑：归一化的偏移量必须在 **Boss 节点自己的局部空间**里算。
`game.tscn` 里 Boss 绕 Y 转了 −90°，本喵第一版在世界空间量框、却当局部坐标用，
结果水平居中歪 1.8 m、长短轴被转错（12.6 m 长轴记到 x 上）、碰撞盒跟着变形。

## 7.3 现在的接法

`scripts/boss.gd`（`class_name Boss`，`extends StaticBody3D`）：

| 参数 | 默认 | 说明 |
|---|---|---|
| `display_name` | `霸王龙优香` | HUD 血条上显示的名字 |
| `model_path` | `res://models/boss/优香霸王龙.fbx` | |
| `TEXTURES`（常量表） | 见 §7.2 ② | **霸王龙的默认**材质名 → 贴图路径表 |
| `texture_map` | `{}`（空 = 用上面的表） | 逐实例覆盖；飞猪就是靠它绑自己那 4 个材质（§7.6） |
| `height` | **4.5 m** | 目标身高，脚本按包围盒自动缩放（约 2.6 个 Arisu） |
| `max_health` | 3000 | 顶部血条显示 |
| `respawn_time` | 6.0 s | 扑倒后多久站起来 |
| `hide_accessories` | **false** | 想只留身体（隐藏光环/胸牌/球/方块）就打开 |
| `body_name_prefix` | `Tyrannosaurus` | 上面那个开关**只保留**名字带这个前缀的网格 |
| `collision_factors` | `(0.55, 0.85, 0.62)` | 碰撞盒 = 归一化尺寸 × 这三个系数 |

- 位置：`game.tscn` 里 `(13, 0, -8)`，绕 Y −90° 朝 **−X**（正对场地中心；模型自身脸朝 +Z）
  - ⚠️ **x 不能小于 13**：放在 x=9 时它的碰撞盒（约 7.8 m 长）会横在
    「玩家 (6,−4) → Target1 (6,−10)」的弹道上，把每一发都吃掉。
    本喵就是这么踩的 —— 加完 Boss 后 3 套自检同时红，弹道日志里每发都写着「命中 Boss」
- 碰撞：**四种形态可选**（默认自动凹包分解）；蒙皮模型走「骨骼切片」并且**每帧跟着骨骼重算**，
  见下面 §7.3.1
- 受击：即时闪白 + 渐退；`take_damage(amount, pos, dir)` 与 `Target` **同一套契约**，
  所以 `weapon.gd` 不用改一行就能打它
- 血条：HUD 顶部**一位 Boss 一条**（`hud.gd` 的 `bind_bosses`，按场景里 Boss 子节点的顺序排行；
  旧的单条 `bind_boss` 保留着）。加第二位 Boss 时就是把单条改成了一组

自检 `scripts/_verify_boss.gd`（19 项，含「从玩家位置打射线必须命中 Boss 本体」）：

```powershell
& $g --path $p --script res://scripts/_verify_boss.gd -- --splat=off
```

## 7.3.1 碰撞盒：四种形态，蒙皮模型按**蒙皮顶点**量盒并跟着骨骼走

`boss.gd::collision_mode`（枚举 `Boss.CollisionMode`）：

| 值 | 名字 | 做法 | 用在哪 |
|---|---|---|---|
| 0 | `BOX` | 一个方盒把整只框住 | 兜底，其它形态建不出来才走 |
| 1 | `BOX_PARTS` | **蒙皮盒**：每根骨拿它主导的蒙皮顶点量一个盒子，挂在那根骨上跟随动画 | 第二关三只霸王龙（`trex_yuuka_boss.tscn` 里写死 `collision_mode = 1`） |
| 2 | `CONVEX_HULLS` | 引擎自带 V-HACD（`create_multiple_convex_collisions`） | **默认**。飞猪等大多数 Boss |
| 3 | `TRIMESH` | 原始网格全量三角面 | 最准也最费，用户报过「有点卡」 |

### ⚠️ 蒙皮模型不能量网格包围盒（2026-11-08）

用户：「瞄准中间那只龙，打到的是右下角那只」「打得到但人飞不过去」。
量出来三只龙的碰撞盒是 **218 × 96 × 99 m** 的隐形大盒子，中心离身体 39~54 m ——
玩家从出生点就被挡在外面，射线在离相机几米处就撞上。

根因：这个 FBX 的网格顶点在**绑定空间**，跨度是骨架的 ~298 倍，而每块网格的节点缩放
又各是 3.01 / 0.307 / 0.024，`size × scale` 出来什么都不是。
`visual_size` 之所以一直是对的，正是因为它走 `_bone_box()`（骨架包围盒）。
⇒ **量蒙皮模型只许用骨骼。**

### ⚠️ 盒子必须跟着动作走、而且得长得像模型（2026-11-11）

用户第一轮：「霸王龙优香碰撞错了，而且**碰撞没有随着霸王龙放技能改变**」。
第二轮看图又说：「**这跟模型对不上 —— 脚怎么这么粗？尾巴这么大，身体却这么小**」。

原来的 `_build_bone_cluster_collision()` 只在 `_boot()` 那一刻按**当时一个姿态**切一次骨骼、
建成几个静态 `CollisionShape3D`，之后永不更新。技能一播网格甩出去十几米，盒子还钉在原地。
实测（`_probe_trex_boxes.gd`）：五段技能各播到 impact 时刻，**盒子位移全是 0.00 m**。

这一轮一共试了**四版**，前两版数字全绿、出图一看就不对，记下来免得后人重走：

| 版本 | 做法 | 结果 |
|---|---|---|
| ① 骨骼切片 + 静态 | 按骨头根数切 6 片，建好就不动 | 盒子位移 **0.00 m**（完全不跟） |
| ② 切片 + 每帧重算 AABB | 按坐标等分，每帧按骨点重算包围盒 | 跟上了，但**腿和躯干被切进同一片**（腿从髋垂到地，那格 AABB 从 y=0 罩到 y=10，中间全是空气） |
| ③ 再按根骨链分组 | 尾巴/左腿/右腿各是独立根骨，分链后各自沿长轴切 → 12 个盒子 | 肢体分开了，但**盒子比身体胖/瘦不对**：骨点是稀疏中心线，躯干骨少 → 身体那格小得可怜；腿是一根斜长骨 → 套轴对齐盒必然又粗又方；尾巴一刀切余量 → 尾尖鼓成一坨 |
| ④ **每根骨用它主导的蒙皮顶点量盒**（现行） | 顶点在哪，盒子就长在哪儿 | 出图终于和模型对得上 |

#### 现行的做法（`boss.gd::_build_bone_cluster_collision()`）

1. **采样蒙皮顶点**：遍历带 `skin` 的 `MeshInstance3D`，每个顶点归给「权重最大的那根骨」，
   位置按蒙皮三段乘积算到身体空间 —— `bone_pose × bind_pose × v`。
   每 `SKIN_VERTEX_STEP = 16` 个取一个（这具模型 16 万顶点，全量在 GDScript 里太慢；
   每根骨仍有几百个样本）。
2. **每根骨在自己的骨头空间量 AABB** —— 所以盒子天然「顺着这根骨」，随骨旋转。
3. **小骨并进祖先**（`MERGE_SIZE_RATIO = 0.30`），总数压到 `MAX_SKIN_BOXES = 24`。
   实测这只龙 46 根骨有几何 → 24 个盒子。
4. **每帧只写变换**：`cs.transform = 骨当前姿态 × 盒中心`，盒子形状一次建好不再改。

实测的真实粗细（`_probe_trex_skin.gd`，骨头空间 AABB）：躯干 `Bone` 4.85×3.16×3.19、
大腿 `Bone.014` 3.25×3.79×1.87、尾巴 `Bone.006→.012` 从 4.43 收到 0.41（自然变细）、
脚趾 0.9×0.9×0.86。

#### 四个把本喵坑过的实现细节（别改回去）

- **`BoxShape3D.size` 里烘尺寸，`cs.transform` 的基保持正交归一**。引擎对「带缩放的碰撞体」
  支持很差 —— 第一版就是这么把玩家卡死在场上的。
- **「骨空间 → 身体空间」的比例逐骨不同**（骨上带缩放，这只龙是 3.01 倍）。
  拿 `model.scale` 一把梭 → 盒子只有半米、全挤在骨头原地。
- **Packed 数组是值类型**（写时复制）：在子函数里 `append` 改不到调用方的数组，
  必须把结果**返回**再 `append_array`。第一版采样永远是 0 个点。
- **蒙皮三段乘积缺一不可**：只乘 `bind_pose` 的话点会缩在原点附近
  （包围盒 3×4×4.5，而龙有 25 m 长）。另外这份 GLB 的 skin **没填绑定骨映射**
  （`get_bind_bone()` 全返回 -1），所以「绑定槽号就是骨索引」。

#### 实测（`_verify_trex_hitbox.gd`，62 项全过）

| 指标 | 结果 |
|---|---|
| 每只霸王龙的盒子数 | **24 个**（73 根骨 → 24 组，抽样 9604 顶点） |
| 五段技能里盒子最大位移 | 1.70 ~ 9.26 m（改之前全是 0.00 m） |
| **网格被碰撞体积盖住** | **99 ~ 100%** |
| **盒子并集 vs 网格并集**（胖不胖） | **1.03 ~ 1.08 倍**（只比龙本身大 3~8%） |
| 每帧开销 | 单只 21~26 μs，三只合计 **65 μs ≈ 一帧的 0.39%** |

#### 吃多少性能（用户问：「这样子会吃性能吗，ue 里地鸣那个超大巨碰撞每时每刻都变，卡死带不动」）

**先说区别**：这里**不改碰撞体的形状**。`BoxShape3D.size` 一次建好，之后每帧只写
`CollisionShape3D.transform` —— 只是「搬已有的形状」。UE 那种「碰撞每时每刻都变」
如果指的是每帧重建/烘焙碰撞体，代价差着数量级。

三段分开量（工具见文末）：

| 开销 | 实测 | 说明 |
|---|---|---|
| ① **一次性建盒** | **17~20 ms / 只**（其中抽样 13~15 ms） | 在 `_boot()` 里，玩家走近 60 m 才触发；三只各一次 |
| ② **每帧脚本**（三只，门关掉＝上界） | **47~54 μs ≈ 一帧 0.3%** | 单只 15~19 μs，每盒一次 `get_bone_global_pose` + 一次赋值 |
| ③ **物理侧**（搬 72 个静止盒） | **≈ 0.22~0.25 ms ≈ 一帧 1.3~1.5%** | 隔离微基准 `_probe_static_shape_cost.gd`；144 个 ≈ 0.33 ms |

**外加一道距离门**（`collision_follow_distance = 45 m`）：玩家在 45 m 外盒子就冻结，
既不写变换也不让物理服务器动。实测玩家在出生点（离龙 130 多米）时，
每只的 `_sync_bone_collisions()` 只要 **0.9 μs**（早退），而不是 18 μs。
第二关三只龙通常只有一只在你眼前，所以实战通常只付「一只」的钱。

> ⚠️ 在**这个关卡里**量物理侧会被噪声淹掉（`next_level.tscn` 自己有上千个碰撞形状，
> `TIME_PHYSICS_PROCESS` 在 0.8~4.2 ms 之间乱跳，开/关差值正负号都出现过）。
> 所以物理那一条是用干净的小场景单独测的，别拿大关卡的数当结论。



盒子是拿**蒙皮顶点**量的，而 `_end` / `_end_end` 那种瞄准骨本来就长在网格外面、永远盖不到。
第一版判据写「每根骨必须被某个盒子盖住」，结果恒定假红（实测恒定出格 2.9 m）。
现在的判据是「**网格顶点被盖住的比例**」——那也正好是用户真正在意的「碰撞跟模型对不对」。

#### ⚠️ 以后加 Boss 子类时的一个陷阱

`Boss` 现在有 `_physics_process()`（负责上面这个跟随）。
**任何 `extends Boss` / `extends BossAttacker` 的类，若自己写 `_physics_process`，
必须在第一行 `super._physics_process(delta)`**，否则那个 Boss 的盒子会重新冻住。
目前只有 `dark_boss.gd` 覆盖了它，已经补上。

诊断 / 自检：

```powershell
# 量每个盒子的尺寸与位移
bash _tools/run_probe.sh res://scripts/_probe_trex_boxes.gd -- --no-capture --splat=off
# 73 根骨的位置 / 归属哪条链（查「盒子为什么胖」用）
bash _tools/run_probe.sh res://scripts/_probe_trex_bones.gd -- --no-capture --splat=off
# 每根骨的真实粗细（蒙皮顶点在骨头空间里的 AABB）
bash _tools/run_probe.sh res://scripts/_probe_trex_skin.gd -- --no-capture --splat=off
# 62 项：静止贴合 + 五段技能跟随/覆盖 + 距离门 + 每帧开销
bash _tools/run_probe.sh res://scripts/_verify_trex_hitbox.gd -- --no-capture --splat=off
# 开销：一次性建盒 + 每帧脚本（物理侧请看下一条）
bash _tools/run_probe.sh res://scripts/_probe_trex_collision_cost.gd -- --no-capture --splat=off
# 物理侧隔离微基准：每帧搬 N 个静止盒子多少钱（0/72/144 对比）
bash _tools/run_probe.sh res://scripts/_probe_static_shape_cost.gd -- --no-capture
# 出图（真窗口，屏幕外）：idle / 冲锋 / 摆尾 三张，半透明绿盒 = 碰撞体积
bash _tools/run_shot.sh res://scripts/_probe_trex_boxes_shot.gd -- --splat=off
#   → _arisu_captures/_trex_boxes/01_idle.png、02_charge.png、03_tail_sweep.png
```

## 7.4 想调大小 / 位置

- **大小**：改 `game.tscn` 里 Boss 节点的 `height`（2.5 就差不多一辆车那么大，
  6.0 会把平台压得很满；实测 4.5 时占 3.85 × 4.5 × 12.6 m）
- **位置/朝向**：改 Boss 节点的 `transform`。模型脸朝 +Z，所以绕 Y −90° 就是朝 −X
- **血量**：`max_health`；血条会自动跟着变（低于 25% 变红）

## 7.5 Boss 的攻击（**七只都会打人了**）

这一节原来写的是「下一步想做行为」。现在七位 Boss 都会主动攻击：

- **霸王龙优香**（`trex_boss.gd`）—— **重击型**：圈大、伤害高、击退远
- **飞猪优香**（`pig_boss.gd`）—— **骚扰型**：圈小、冷却短、伤害低，但逼你一直挪位置
- **倭瓜优香**（`squash_boss.gd`）—— **重锤型**：起手最慢、单下最疼，整只抬起来砸
- **霍德**（`hod_boss.gd`）—— **全向压制型**：圈套在自己脚下、覆盖 7 m，只能跑出去
- **佩洛洛斯拉**（`peroro_boss.gd`）—— **突进型**：起手 0.55 s、圈只有 2.6 m，横挪一步就能躲

机制**完全共用** `boss_attacker.gd`（`class_name BossAttacker extends Boss`）：
子类只改参数 + 两个钩子（`_on_windup_start` / `_on_resolved`，用来做模型表现 ——
霸王龙蓄力时低头、飞猪整只向上一蹦、倭瓜抬头、霍德升起、佩洛洛斯拉后仰）。
想再加一位会攻击的 Boss，就 `extends BossAttacker` 然后配一套参数，不用碰机制。

| 参数 | 霸王龙（重击） | 飞猪（骚扰） | 倭瓜（重锤） | 霍德（全向） | 佩洛洛斯拉（突进） |
|---|---|---|---|---|---|
| `attack_interval` | 4.5 s | **3.0 s** | 4.2 s | 6.0 s | **3.0 s** |
| `attack_start_delay` | 2.0 s | 3.5 s | 4.5 s | 6.0 s | 5.0 s |
| `windup_time` | 0.9 s | 0.7 s | 1.0 s | **1.6 s** | **0.55 s** |
| `attack_range` | 18 m | 14 m | 10 m | 24 m | 16 m |
| `attack_half_angle_degrees` | 32° | 45° | 32° | **180°** | **26°** |
| `attack_reach` | 5.0 m | 3.6 m | 3.2 m | **0.0 m** | 4.5 m |
| `attack_radius` | 4.8 m | 3.4 m | 3.0 m | **7.0 m** | **2.6 m** |
| `attack_damage` | 24 | 14 | 26 | 24 | **30** |
| `knockback_force` | 8.0 | 5.0 | 8.0 | 11.0 | **13.0** |
| `telegraph_color` | 红 | 紫 | 倭瓜绿 | 冷蓝 | 佩洛洛黄 |
| 血量 | 3000 | 1800 | 2200 | **3000** | 2400 |

⚠️ **`attack_radius` 必须同时是「预警圈半径」和「伤害半径」** —— 这是写这一版时踩的坑：
第一版判定沿用了 `attack_range`（18 m），于是玩家站在**看得见的圈外面**照样被扣血，
预警圈等于在骗人。现在判定就是「玩家到圈心的水平距离 ≤ `attack_radius`」，
和画出来的那个圈一一对应，站在圈外一定安全。

流程：`_process` 里冷却到点 → 检查玩家在 `attack_range` 内**且在正面半角内** →
起手 → 地面画出预警圈并涨大 → `windup_time` 后结算 → 圈内扣血 + 击退 → 收圈。

玩家侧配套（`player.gd`）：`max_health = 100`、`take_damage()` / `heal()`，
HUD 状态行显示 `HP xx/100`；血被打空不做死亡画面，1 秒后原地回满（教学沙盒）。
Player 加入了 `"player"` 组，Boss 靠它找人。

自检：
- `_verify_trex_attack.gd`（9 项）—— 预警圈可见 / 圈内必中 / 有击退 / 收圈 /
  **圈外（但在 18 m 内）不掉血** / 背后不掉血
- `_verify_boss_pig.gd` §6（8 项）—— 飞猪确实挂了攻击脚本、**三组参数都与霸王龙不同**
  （专门防止「两只被做成一模一样」）、圈内扣血 + 击退 + 收圈
- `_verify_boss_pig.gd` §8（23 项）—— 第四、第五位（霍德 / 佩洛洛斯拉），见 §7.7

### 7.5.1 霸王龙会跑过来追你（2026-11-11）

用户：「霸王龙要能跑动，追人那种？」

#### ⚠️ 这份 GLB 里**没有走路动作**

动画只有 6 段：`bite / charge / idle / roar / stomp / tail_sweep`。
`charge` 那段是「前冲顶撞」——腿是钉在原地的，循环起来像抽筋（出图否掉了）。
所以**腿是程序化摆的**（`trex_yuuka_boss.gd::_tick_legs()`）：

- 左右腿各取「大腿 + 小腿」：左 `Bone.014` / `.015`，右 `Bone.038` / `.039`
- 绕**模型的左右轴**加正弦摆动，左右相位差 π（一前一后），小腿再反相弯一点
- 关键：`axis_local = 骨静置基⁻¹ × Vector3.RIGHT` —— 骨头的局部坐标系和模型轴是错开的，
  不换一次就会绕着奇怪的轴扭（本喵先用 `_probe_trex_legs.gd` 把 10 根腿骨的轴都打出来才动手）
- 是**在当前姿态上叠加**（`set_bone_pose_rotation(q * delta)`），不是拿 rest 覆盖 ——
  这样 idle 里的呼吸、摆尾都还在
- ⚠️ `process_priority = 100`：必须排在 `AnimationPlayer` **之后**写骨骼，
  否则每帧被动画覆盖回去（表现就是「腿一动不动」）

#### 走位本身很简单

它只是一只 `StaticBody3D`，直接改 `global_position` 就能动。配套三件事一起做了：

| 参数 | 默认 | 作用 |
|---|---|---|
| `chase_speed` | **12 m/s** | 比玩家（6 m/s）快，必须靠闪避 / 机甲起飞躲 |
| `chase_turn_speed` | 80°/s | 25 m 的大块头，转太快像陀螺 |
| `chase_stop_distance` | 7 m | 走到这么近就停下开打 |
| `chase_notice_range` | 60 m | 多远开始追 |
| `chase_leash` | **45 m** | 离出生点超过它就往回走，不会一路追出校园 |
| `leg_swing_deg` / `leg_knee_deg` | 20° / 18° | 大腿摆幅 / 小腿反弯 |
| `leg_cycle_hz` | 1.15 | 每秒几步 |

三个细节：

- **朝当前朝向走**，不是直接朝目标走 —— 先转身再迈步，否则大块头会横着滑过去
- **向下打射线贴地**（起点在头顶 +8 m，因为龙有 9~10.5 m 高，从原点往下会先撞到自己），
  `lerp` 平滑，走坡不浮空也不陷进去
- **`_busy` 期间不挪窝**：正在放技能就站着，免得一边滑一边咬

#### ⚠️ 子类覆盖 `_process` 必须调 super

`trex_yuuka_boss.gd` 新写了 `_process()`，**第一行必须 `super._process(delta)`** ——
`BossAttacker._process()` 里是攻击冷却和起手判定，漏掉这一行整只 Boss 就再也不会攻击，
而且**不报错**。

#### 自检 `_verify_trex_chase.gd`（9 项）

玩家放 30 m 外跑 1.5 s：本体真的移动 18 m、拉近 18 m；朝向点积 **1.00**；
玩家贴到 2 m 时不顶着碾；大腿骨相邻帧转动 **2.41°**（证明腿真在摆不是滑步）；
y 偏差 < 3 m；玩家丢到 200 m 外时本体停在离出生点 34.6 m（拴绳 45 m 内）。

出图：`bash _tools/run_shot.sh res://scripts/_probe_trex_run_shot.gd -- --splat=off`
→ `_arisu_captures/_trex_run/01_stride.png`、`02_stride.png`

### 还没做的

- **骨骼动作**：霸王龙那 73 根骨、霍德 164 根、佩洛洛斯拉 47 根都还在，
  「张嘴 + 摆尾 / 挥塔 / 啄」是有戏的 —— 现在蓄力只有程序化的整体位移，还没有真正的骨骼动画
- **飞猪 / 倭瓜的冲撞**：它俩没有骨，只能在节点层级上做（现在是「向上一蹦」「抬头砸」）

## 7.6 第二位 Boss：飞猪优香（纯静态网格）

来源：`飞猪优香 (2)_by_一个睿智_….zip`（作者：**一个睿智**）→ `猪猪优香.fbx` + `uv/` 6 张图。
`uv/1.png` 与 `uv/2.png` 是**作者的成品渲染图**（1920×1080，FBX 并没引用它们），
已挪到 `models/boss_pig/ref/author_render_1.png` 当作贴图分配的对照基准。

**为什么它不用改玩法代码就能当第二个 Boss** —— 三条实测结论：

1. **没有骨骼、没有动画。** 二进制里 `Deformer = 0`、`KeyTime = 0`；Godot 导入后是
   4 个网格 / 1.27 万三角形 / 没有 `Skeleton3D` / 没有 `AnimationPlayer`。
   所以尺寸只能靠**网格包围盒**量 —— `boss.gd` 现在分两条路：
   有 `Skeleton3D` 走 `_bone_box()`，没有走 `_mesh_box()`。
   ⚠️ 两条路**别用混**：拿网格盒去量霸王龙会得到 8732 单位的荒唐大盒子（见 §7.2 ①）。
2. **Godot 的 ufbx 其实已经把 4 个材质的贴图各自绑好了**（`uv\xxx.png` 这种相对路径也解析
   成功了），但工程里仍然用 `texture_map` **显式再绑一次**，免得依赖 FBX 里的路径能不能解析：

   | 网格 | 材质名 | 贴图 |
   |---|---|---|
   | `立方体`（身体） | `材质` | `tex/pig_untitled1.png`（原 `未标题-1.png`，5670×4251） |
   | `立方体_001`（鼻子） | `材质.001` | `tex/pig_nose.png`（原 `鼻子.png`） |
   | `贝塞尔曲线`（尾巴） | `材质.002` | `tex/pig_tail.png`（原 `尾巴.png`） |
   | `Yuuka_Original_Halo_0`（光环） | `Yuuka_Original_Halo_0Mat` | `tex/pig_halo.png`（512×512） |

   材质名的命名习惯（`材质` / `材质.001`）跟霸王龙**一模一样，含义却完全不同** ——
   照抄霸王龙那张表会把猪贴成一团。这就是 `texture_map` 做成逐实例覆盖的原因。
3. **本体朝 +Z**，与霸王龙同一套约定，不需要补 180°。判据是网格中心而不是肉眼：
   鼻子 `立方体_001` 在 z = +2.17、尾巴 `贝塞尔曲线` 在 z = −1.95、光环在 y = 1.44。
   所以节点绕 Y 转 +90° 就朝 +X（面向场地中心）。

**位置为什么是 x = −13。** 霸王龙当初放在 x=9 时吃掉了「玩家(6,−4) → Target1(6,−10)」那条
自检弹道（§7.3 里那条教训），所以这次先算再摆：猪长轴沿世界 X、占 x ∈ [−15.0, −11.0]、
z ∈ [−9.2, −6.8]，离 x = 6 有 5 m 余量。`_verify_boss_pig.gd` 现在**常驻**这条回归断言。

归一化结果：**2.33 × 2.6 × 4.11 m**（目标身高 2.6 m 含光环，约 1.5 个 Arisu 高），
碰撞盒 **1.98 × 2.08 × 3.08 m** —— `collision_factors = (0.85, 0.8, 0.75)`，
比霸王龙那套（0.55/0.85/0.62）宽：猪的身体占自身包围盒的比例大得多（没有长尾巴和长脖子）。

自检 `scripts/_verify_boss_pig.gd`（33 项，含贴图逐条核对、朝向、双血条互不串台）：

```powershell
& $g --path $p --script res://scripts/_verify_boss_pig.gd -- --splat=off
```

⚠️ 写这个自检时踩的一个坑：**别靠遍历顺序认血条。**
`_all()` 是拿栈做的深度遍历，弹出来是**倒序**，所以 `bars[0]` 其实是 `BossBar1`。
本喵先试了 `bars.sort_custom(func(a, b): return a.name < b.name)`，**实测没生效**（顺序照旧），
于是连着两轮把「打霸王龙掉的是飞猪那条」误判成游戏的 bug —— 其实 `hud.gd` 一直是对的
（日志里写着「打霸王龙 300 后：第 1 条 1.000，第 2 条 0.900」，掉血的是霸王龙那条）。
最后改成 `hud.get_node("BossBar0")` **按名字取**，既明确又顺便验了命名约定。

对照图：`_arisu_captures/_boss/94_pig_front.png`（正面）、`95_pig_three_quarter.png`
（3/4，与作者的 `author_render_1.png` 同角度）、`93_pig_from_spawn.png`（出生点视角，两位 Boss 同框）。

## 7.7 第三～第七位 Boss：倭瓜优香 / 霍德 / 佩洛洛斯拉 / 比纳 / 哥利亚

五位都是**同一个作者「一个睿智」**做的二创模型（署名见 [CREDITS.md](CREDITS.md)），
分别用不同的素材形态进来 —— 也正是这一轮被迫把 `Boss._build_model()` 写得更通用的原因：

> ⚠️ **场上默认只有飞猪优香一位**（用户要求：全摆上去太挤）。
> 下面这五位 + 霸王龙一起躺在 `scenes/bosses_standby.tscn` 里**备用**，
> 用 `-- --bosses=all` 才上场（点名也行：`-- --bosses=hod,peroro`）。

| Boss | 文件 | 形态 | 骨架 | 尺寸归一化 | 攻击型 |
|---|---|---|---|---|---|
| 倭瓜优香 | `models/boss_squash/倭瓜优香.obj` | **OBJ → `Mesh`** | 无（纯静态） | 网格盒 | 重锤型 |
| 霍德 | `models/boss_hod/HOD_Original.fbx` | FBX → `PackedScene` | 164 骨 | 骨架盒 | 全向压制型 |
| 佩洛洛斯拉 | `models/boss_perorozilla/Perorozilla_Original.fbx` | FBX → `PackedScene` | 47 骨 | 骨架盒 | 突进型 |
| 比纳（备用） | `models/boss_binah/Binah_Original.fbx` | FBX → `PackedScene` | 44 骨 | 骨架盒 | 横扫型（半角 75°、击退 14） |
| 哥利亚（备用） | `models/boss_goliath/Goliath_Decagram_Vulcan.fbx` | FBX → `PackedScene` | 34 骨 | 骨架盒 | 炮击型（圈落在 10 m 外） |

### ⚠️ 坑 1：`.obj` 导入成的是 `Mesh`，不是 `PackedScene`

`load("…倭瓜优香.obj")` 拿到的是 `ArrayMesh`（`wavefront_obj` 导入器的 `type="Mesh"`）。
原来的 `_build_model()` 只写了 `(res as PackedScene).instantiate()`，于是 `as` 直接给
`null` —— **模型一声不响地不出现，血条照常显示**。现在两种都接（见 `boss.gd` 第 117 行起）。

### ⚠️ 坑 2：贴图必须**按材质名**绑，且每只的表都不同

FBX/OBJ 里没有 albedo 贴图，材质只剩一个名字。五个新 Boss 的材质名分别是：

- 倭瓜优香：`材质`（倭瓜皮）、`Yuuka_Original_Body.001` / `_Hair.001` / `_Halo.001`
- 霍德：`HOD_Original`（本体）、`HOD_Original_Halo`（光环）、`HOD_TemporaryTower`（随身高塔）
- 佩洛洛斯拉：`Perorozilla_Original_Body`（6 个网格**共用**同一个材质，一张图就够）
- 比纳：`Binah_Original`（本体 + 4 个环共用）、`Binah_Original_Weapon`（武器面）、
  `Binah_Halo`（头顶光环）。⚠️ 素材包里**没有单独的武器贴图**，武器面先复用本体那张
- 哥利亚：`Goliath_Decagram_Vulcan`（单网格单材质）

两张 `*_Mask.png` 是原作者渲染用的遮罩（`HOD_Original_Mask` / `HOD_TemporaryTower_Mask` /
`Perorozilla_Original_Mask`），**游戏里用不到，所以不绑**。

### ⚠️ 坑 3：佩洛洛斯拉把**五张脸叠在同一个位置**

`Perorozilla_Emotion_01..05` 是五种表情（原作靠开关切换），同时显示会糊成一团。
`peroro_boss.gd` 只留一张（`EMOTION_KEEP`）。逐张出图对比过：
`_arisu_captures/_boss/90_emotion_0.png` ~ `95_emotion_5.png`。现在留 **1 = 额角红色「青筋」**，
其余分别是「全藏 / 汗珠 / 竖眉（渲染出来像五根黑条）/ 与全藏相同 / 眼里加高光」。

### 三个新攻击型：参数怎么分开

| 参数 | 倭瓜（重锤） | 霍德（全向压制） | 佩洛洛斯拉（突进） |
|---|---|---|---|
| `attack_interval` | 4.2 s | **6.0 s** | **3.0 s** |
| `windup_time` | 1.0 s | **1.6 s** | **0.55 s** |
| `attack_reach` | 3.2 m | **0.0 m（圈套在自己脚下）** | 4.5 m |
| `attack_radius` | 3.0 m | **7.0 m** | **2.6 m** |
| `attack_half_angle_degrees` | 32° | **180°（全向）** | 26° |
| `attack_damage` | 26 | 24 | **30** |
| `knockback_force` | 8.0 | 11.0 | **13.0** |
| 蓄力表现（无动画，只能整只动） | 整只抬头再砸下 | 整座升起 + 光环发光 | 后仰 → 猛地前啄 |
| 躲法 | 出圈 | **跑出 7 m** | 横着挪一步 |

> 霍德那套 `attack_reach = 0` 是有意的：圈心落在**自己脚下**，加上 180° 半角，
> 就是「以自己为圆心的冲击波」。判定仍然是「到圈心的水平距离 ≤ `attack_radius`」，
> 所以「预警圈 = 伤害区」这条铁律一点都不松 —— `_verify_boss_pig.gd` §8 里专门有
> 「站圈里掉血 / 退到圈外不掉血」两条对着它。

霍德的光环是**网格给的环形**（那张 64×64 的贴图只是橙红径向渐变，不是 alpha 遮罩），
所以不用开透明；蓄力时把同一张贴图当 `emission_texture`、把能量从 0 点到 3.0。

### 备用库：默认只留一位 Boss

`scenes/game.tscn` 里**只有 `BossPig`（飞猪优香）**。其余六位（霸王龙 / 倭瓜 / 霍德 /
佩洛洛斯拉 / 比纳 / 哥利亚）住在 `scenes/bosses_standby.tscn`，靠命令行拉上场：

```powershell
& <godot> --path . -- --bosses=all          # 七位全上
& <godot> --path . -- --bosses=hod,peroro   # 只上点名的那几位（按节点名包含匹配）
```

节点名与以前完全一致（`Boss` / `BossSquash` / …），所以**所有自检脚本一行都不用改**，
只要在命令行带上 `--bosses=all`（`_run_verify_all.ps1` 已经按套件配好了）。
备用场景整份加不进来（比如克隆者没有素材）时只打一行日志，不会让游戏启动失败。

### HUD：Boss 血条行数**跟着实际数量走**

`hud.gd` 的 Boss 条组按 `BOSS_TOP + i × BOSS_ROW_HEIGHT` 往下排；左上角的泼溅状态行
不再是写死的 `240`，而是 `splat_row_top()` 现算：

```
max(SPLAT_ROW_TOP(128，血量面板下沿的下限),
    BOSS_TOP + (Boss 数 − 1) × BOSS_ROW_HEIGHT + BOSS_BAR_HEIGHT + 间距)
```

所以默认 1 位时状态行在 128（紧贴血量面板），`--bosses=all` 七位时自动挪到 326。
`_verify_credits.gd` §7 两条断言锁着「不许压住」和「不许高过血量面板」。

### 自检与对照图

- `_verify_boss_pig.gd` §8（23 项）+ §9（12 项）—— 新 Boss 的模型/骨架/尺寸、
  **每个材质面都绑了贴图**、霍德「reach = 0 + 全向 + 最慢 + 最大圈」、
  佩洛洛斯拉「最快 + 最小圈 + 只留 1 张表情」、比纳「最宽扇形」、哥利亚「最远落点」，
  以及打一下的「圈内掉血 / 圈外不掉血」
- `_probe_boss_pair.gd` —— 摸 FBX 结构（材质名 / 骨数 / 动画 clip），加新 Boss 时先跑它
- `_probe_boss_pair_shot.gd` —— 出图 + 打印绑定情况：
  `_arisu_captures/_boss/80_hod_front.png`、`81_hod_quarter.png`、
  `82_peroro_front.png`、`83_peroro_quarter.png`、
  `84_bina_front.png`、`85_bina_quarter.png`、`86_goliath_front.png`、`87_goliath_quarter.png`
- `_probe_peroro_emotion.gd` —— 五张表情逐张出图

---

# 八、同伴（跟随 NPC）：小雪 / 优香 / 诺亚 / 小桃 / 小绿 / 柚子 / 凯伊

**七名同伴会跟着玩家走位，并自己选目标开火帮忙**（打靶子 / Boss，见 §8.7）。
不需要玩家下指令，也不会误伤玩家和自己人。模型用 `tools\Find-BlueArchiveModel.cmd`
从 BlueArchiveModels 里取的**初始形态**（不带 `(Swimsuit)` / `(Battle)` / `(Cut-in)` /
`(Maid)` / `(Pajama)` / `(Prototype)` 那些变体）：

| 同伴 | 模型 | 骨架 | 动画数 | 站位（玩家局部坐标） |
|---|---|---|---|---|
| 小雪 Koyuki | `Koyuki.glb` | 115 骨 | 24 | `(−2.0, 0, +0.9)` 左后 |
| 优香 Yuuka | `Yuuka.glb` | 108 骨 | 38 | `(+2.0, 0, +0.9)` 右后 |
| 诺亚 Noa | `Noa.glb` | 135 骨 | 31 | `(−3.0, 0, −3.2)` 左前 |
| 小桃 Momoi | `Momoi.glb` | 105 骨 | 37 | `(+3.0, 0, −3.2)` 右前 |
| 小绿 Midori | `Midori.glb` | 105 骨 | 31 | `(+2.4, 0, −4.6)` 右侧更远 |
| 柚子 Yuzu | `Yuzu.glb` | 122 骨 | 30 | `(−2.4, 0, −4.6)` 左侧更远 |
| 凯伊 Kei | `Kei_ext.glb` | 166 骨 | 32 | `(−5.2, 0, −1.4)` 最左 |

七只都自带 `Normal_Idle` / `Cafe_Walk` / `Move_Ing`，所以直接复用了主角那套 `AnimDriver`。
（`Move_Jump` 只有前四只有，但跟随逻辑没用到它。）

> 这批 GLB 的**贴图是内嵌的**（`glb_info.py` 实测：Momoi 13 张、Kei 22 张 image 全部走
> bufferView），所以只要拷 `.glb`，不用像早期那样连 PNG 一起搬。

`Find-BlueArchiveModel.cmd` 的匹配规则是 `^Mika(?:\s|$)` 这种前缀，
所以 `未花` 会同时命中 `Mika.glb`、`Mika (Swimsuit).glb`、`Mika (Cut-in).glb` ——
`-CopyTo` 会把三个都复制过去，只要初始形态的话得自己挑（两次都是这么挑的：
`Mika.glb` / `Momoi.glb` / `Midori.glb` / `Yuzu.glb` / `Kei.glb`）。

> 七只里只有凯伊实际用的是 `Kei_ext.glb`（重导过的版本，见 §8.8），其余六只直接用原始 glb。
>
> 凯伊的 `Kei.glb` 有 **4 个 skin / 2 个 Skeleton3D**（166 + 21 + 6 + 1 骨）；
> 重导的 `Kei_ext.glb` 合并成 **2 个 skin**（166 + 6 骨）。
> `AnimDriver` 找的是「树里第一个」而不是「骨头最多的那个」，所以别只看骨头数 ——
> 用 `_probe_companion_row.gd` 量**骨骼姿态随时间的变化**（实测 166 骨那个在动，30.2°）。

## 8.1 ⚠️ 同伴必须待在单独的「朋友层」（`collision_layer = 2`）

这是加同伴最容易踩的地方，两个理由：

1. **子弹要穿透同伴。** `weapon.gd` 的射线是 `PhysicsRayQueryParameters3D.create(origin, end)`，
   它的 `collision_mask` 默认是**全部层**。同伴贴着玩家走，不屏蔽的话玩家会一直打在
   自己人背上（表现是「明明瞄着靶子，却一发都打不中」）。所以：
   ```gdscript
   q.collision_mask = 0xFFFFFFFF & ~Companion.LAYER   # 除朋友层之外全都要
   ```
   自检里有一条**反向对照**：不屏蔽时射线确实命中同伴 —— 证明这条屏蔽不是多余的。
2. **玩家和相机不该被同伴顶住。** 玩家的 `collision_mask` 是默认的 1，相机的
   `SpringArm3D.collision_mask` 也是 1，都碰不到第 2 层。于是同伴只跟世界层
   （地板 / 画室609 的墙 / 靶子 / Boss）碰撞，彼此之间也不挤。

## 8.2 ⚠️ 站位不能落在「相机 ↔ 玩家」之间

相机挂在玩家背后 3.4~4.2 m，`fov = 62°`（垂直；16:9 换算成水平半视角约 47°）。
本喵第一版把第三名同伴放在**正后方 2.4 m** —— 它距相机只剩 1.8 m，一块 1.6 m 高的人形
在画面里能占掉近一半高度，视野直接被自己人糊住。

所以七只都在**侧前方/侧后方**：横向 2.0~5.2 m、纵向 −4.6~+0.9 m。
`_verify_companion.gd` 第六节守这条约束，量的是四件事：

- **离相机 > 2.5 m**（不许糊脸）
- **屏幕高度 < 视口高的 60%**
- **不在画面正中央 20% 宽度内**（不挡准星）
- **两两屏幕间距 > 60 px**（七个人互相不重叠）

> **还有一条是加完之后才发现的**：站位是跟着**相机绕角**转的，所以两个人的
> 「侧向 ÷ 纵深」比例只要相同，在屏幕上就会**永远重叠** —— 相机怎么转都分不开。
> 诺亚原来在 `(−2.9, +0.9)`，与未花的 `(−2.0, +0.9)` 几乎同一条视线，
> 屏幕 x 分别是 451 / 463（白加一个人）；加到七个人时更要小心，因为可用的
> 屏幕宽度要分给七条视线。
>
> 站位别手算三角函数 —— 本喵算了两次都错（相机实际在玩家背后 **4.20 m**、
> 横向 **−0.42 m**、高 **1.79 m**，FOV 的换算也不是「垂直 62° 直接除」）。
> 用 `scripts/_probe_slot.gd` **扫一遍候选**最省事，它把每个 slot 投到屏幕上，
> 并给出「与**已在场那几位**的最小屏幕间距」这一列：

| slot (x, z) | 屏幕 x | 与已有最小间距 | 离相机 | 离玩家 |
|---|---|---|---|---|
| `(−2.0, +0.9)` 小雪（已有） | 442 | — | 4.23 m | 2.19 m |
| `(+2.0, +0.9)` 优香（已有） | 1348 | — | 4.62 m | 2.19 m |
| `(−3.0, −3.2)` 诺亚（已有） | 539 | — | 8.24 m | 4.39 m |
| **`(−5.2, −1.4)` 凯伊（采用）** | **161** | **281 ✓** | 7.57 m | 5.39 m |
| **`(−2.4, −4.6)` 柚子（采用）** | **632** | **93 ✓** | 9.19 m | 5.19 m |
| **`(+2.4, −4.6)` 小绿（采用）** | **1040** | **308 ✓** | 9.41 m | 5.19 m |
| **`(+3.0, −3.2)` 小桃（采用）** | **1146** | **202 ✓** | 8.34 m | 4.39 m |
| `(+5.2, −1.4)` ❌ 太靠边 | 1551 | 203 ✓ | 8.13 m | 5.39 m（离右边缘只剩 49 px） |
| `(−4.4, −3.0)` ❌ 撞诺亚 | 386 | 56 ✗ | 8.42 m | 5.33 m |
| `(−1.4, −4.6)` ❌ 挡准星 | 717 | 178 ✓ | 9.03 m | 4.81 m（偏离中心只有 83 px） |

> 判据：**偏离画面中心 > 160 px**（不挡准星）、**两两间距 > 60 px**（都看得见）、
> **离相机 > 2.5 m**。这三条现在都写进 `_verify_companion.gd` 第六节了。
> 最终七人的屏幕 x = **[161, 442, 539, 632, 1040, 1146, 1348]**，两两最小间距 **93 px**。

> 判据为什么不是「不许进画面中心 50% 区域」：水平 FOV 有 94°，中心 50% 宽对应 ±28°，
> 而侧后方站位本来就在 20~25°，用固定矩形会把**正常站位**判红 —— 本喵第一版就这么
> 假红了三条。

## 8.3 跟随逻辑（`scripts/companion.gd`）

- 目标点 = 玩家位置 + `slot` 按**玩家相机绕角**旋转。用相机绕角而不是角色朝向，
  是为了甩视角时同伴绕到新的侧后方，而不是绕进画面正中央
- `walk_speed = 2.2`、`run_speed = 6.4`
  - 两者**播同一条 `Move_Ing`**，只靠 `speed_scale` 区分（0.42 倍 vs 1.23 倍）——
    以前这里写的是「`walk_speed` 要压在走路动画阈值以下」，那套阈值已经删了
    （`Cafe_Walk` 不拿武器，§1.17）
- 站住不动时**跟玩家看同一个方向**（像一队人），走动时朝行进方向
- 两条保险：离站位 > 26 m、或掉到 y < −60（跟 `game.gd` 的 `FALL_LIMIT` 同源）→ 直接拉回
- 动画驱动：`player.tscn` 里 `AnimDriver` 是写死 NodePath 的，但三只 GLB 的内部节点名
  互不相同。所以给它加了兜底：**两个 NodePath 都留空时，先在自己所在的模型子树里找**
  `AnimationPlayer` / `Skeleton3D`（见 `anim_driver.gd::_ready`）

## 8.4 自检

```powershell
& $g --path $p --script res://scripts/_verify_companion.gd -- --splat=off
```

**100 项**：模型/骨架/动画绑定、朋友层、子弹穿透（含反向对照）、跟随（玩家瞬移 14 m 后
七名都跟到位）、站定回 Idle、掉出平台被拉回、不挡镜头（离相机远近 / 屏占比 / 偏离中心 /
两两屏幕间距）、**朝向 + 接地**（见 §8.5）、两张渲图
（`_arisu_captures/_companion/80_spawn_with_companions.png` / `81_companions_group.png`）。

> 「身高在合理区间」那一项的度量口径，以及凯伊圆整导出后为什么会误报，见 §8.8.6。

⚠️ 写这类「移动类」断言时的两个坑（都踩过）：

1. **瞬移完玩家必须等同伴走回来再量。** 第一版量到的是还在 14 m 外往回赶的三个小点，
   屏幕坐标全挤在画面中心，白红三条。
2. **等物理要用 `await physics_frame`，不要用 `await process_frame` 数帧。**
   渲染帧率一高，「等 200 帧」可能只过了几十毫秒；补间动画同理，要按**真实时间**等
   （`_verify_boss_pig.gd` 里等重生那段就是按 `Time.get_ticks_msec()` 等的）。

## 8.5 ⚠️ 同伴曾经「倒着走」——判朝向时漏了一层坐标变换

**现象**：七只同伴跟着你走的时候，是**背朝行进方向**的（脸看着镜头往前走）。

**根因**：`companion.gd` 给 `Rig` 补了 180°，依据是上一轮 `_probe_companion.gd`
量出来的「这批 GLB 本体朝 −Z」。而那条结论是**错的**，错在量 `(Toe − Foot)` 时
只用了骨骼空间：

```gdscript
# ❌ 错的：bone_global_pose 是**骨骼空间**的
var d := skel.get_bone_global_pose(toe).origin - skel.get_bone_global_pose(foot).origin
# ✅ 对的：要乘 skeleton 的 global_transform 才是模型/世界方向
var xf := skel.global_transform
var d := xf * skel.get_bone_global_pose(toe).origin - xf * skel.get_bone_global_pose(foot).origin
```

这批 GLB 的 **`Skeleton3D` 节点自带 180°**，所以骨骼空间与模型空间正好差一个符号 ——
量出来是 −Z，实际是 **+Z**。于是 Rig 被多翻了 180°，而 `_physics_process` 又把
「节点 +Z」设成移动方向 → 脸朝的就是移动方向的**反面**。

**三条独立判据都指向 +Z**（改的时候一条就够，但三条一起才敢下结论）：

1. **单独实例化 GLB**（不套 `companion.tscn`、Rig 不参与）：世界坐标下
   「两眼中点 − 头骨」= `(0, 0, 0.056)`，**正好 +Z 且几乎没有横向偏移** —— 七只全一样
   （`_probe_companion.gd` 的「眼骨判据」行）
2. **躯干朝向**：绑定姿态下「右腿 − 左腿」× 上方向（`_verify_companion.gd::_rest_torso_forward`）
3. **渲图**：同一排人，相机在 **+Z** 侧看到的是**正脸**、在 −Z 侧是后脑勺
   （`scripts/_probe_companion_row.gd` 的 `row_front.png` / `row_back.png`，
   一次渲七个，一眼就能比出来）

**修法**：`rig.rotation.y = PI` → `0.0`（`companion.gd::_build_model`）。
玩家 Arisu 不受影响：`player.gd` 每帧直接写 `model_root.rotation.y`，
`player.tscn` 里那个历史遗留的 180° 会被覆盖掉，`_verify_facing.gd`（世界坐标、眼骨）
也一直是过的。

### 判朝向的量法：三个坑

| 坑 | 症状 | 正确做法 |
|---|---|---|
| 漏乘 `skeleton.global_transform` | 符号整个反（就是上面这个 bug） | 一律换成世界坐标再比 |
| 用**当前姿态**量 | 动画把脑袋转过去，点积被带偏 60°（未花/诺亚量到 +0.49/+0.38） | 用绑定姿态 `get_bone_global_rest`，或至少只判半轴 |
| **叉乘写反** | `右 × 上 = −前`，七只集体判成「反了」 | 面朝 +Z 的人右手在 −X 侧 → **前 = 上 × 右** |

**回归锁**：`_verify_companion.gd` 第七节，每只同伴断言
「躯干朝向 · 节点+Z > 0.2」+「眼骨方向 > 0.2」+「脚骨世界 y 在 ±0.15 内」。
阈值取 0.2 而不是 0.5：这批骨骼判据有固有残差（眼骨横向偏移、绑定姿态不是 T-pose），
实测在 **+0.35 ~ +1.00** 之间浮动；而判反的那一版是 **−0.35 ~ −1.00**，
符号完全分开，0.2 这条线抓得住。

> 顺便修正了一个**旧文档结论**：`companion.gd` 文件头和 README §8.1 原来都写着
> 「三只 GLB 的本体都朝 −Z（跟 Arisu 同一套导出）」—— 现在是「本体朝 +Z，Rig 不要动」。

## 8.6 想再加一名同伴

1. 把 glb 放进 `models/companions/`（已在 `.gitignore` 里，不会进仓库）
2. 在 `game.tscn` 里复制一个 `CompanionMika` 节点，改 `display_name` / `model_path` / `slot`
3. 跑一次 `--import` 刷新类缓存（新 `class_name` 必须先导入才认），再跑 `_verify_companion.gd`

`game.gd` 是**按类型**收同伴与 Boss 的（不遍历写死的节点名），所以加人不用改代码。

## 8.7 同伴会开火（`scripts/companion_gun.gd`）

同伴原来是「只跟随、不开火」。现在**自己选目标开火帮玩家打**（靶子 / Boss），
不需要玩家下指令。它挂在 `companion.tscn` 的 `Gun` 节点上，所以 7 名同伴**各有一把**。

三条硬约束（都写在脚本文件头）：

1. **不打自己人。** 射线 mask 去掉朋友层（`Companion.LAYER` = 2），再把玩家 RID
   加进 `exclude` —— ⚠️ 玩家在**层 1**，光靠 mask 屏蔽不掉。§8.1 解决的是
   「同伴**挨打**」，这里是反过来的那一侧，要单独处理。
2. **不隔墙打。** 扣血以**射线真正命中的那个目标**为准，不是「预测命中」：
   预测和开火之间隔了一帧、目标还会动，靠预测就会出现「隔着墙掉血」。
3. **不为开火而乱转身。** 只有目标已经在同伴**正前方 ±25°** 内才开火。
   否则同伴会为了瞄准而东倒西歪，把 §8.3 那套「一队人朝同一个方向」的观感毁掉。

| 参数 | 默认 | 说明 |
|---|---|---|
| `attack_interval` | 1.8 s | 每名同伴的射击间隔（7 把枪各自独立） |
| `attack_range` | 24 m | 超过就不打 |
| `attack_damage` | 12 | 7 人齐射约 47 dps |
| `aim_half_angle_degrees` | 25° | 见约束 3 |
| `enabled` | `true` | 关掉就完全不开火（自检里用得到） |

目标来源：靶子看 `targets` 组，Boss 看 `bosses` 组。

⚠️ 为此修了一个**一直存在、但谁都没发现**的问题：`targets` 组**以前根本是空的** ——
`game.tscn` 里 5 个 `Target` 节点都没写 `groups=`，代码里也没有 `add_to_group`。
于是 `game.gd` 那句「按 `targets` 组连 `died`」一直在空转，全靠它下面那段
「没进组也接一下」的兜底在干活 —— **计分一直是对的，所以没人察觉**。
现在由 `target.gd` 的 `_ready()` 自己 `add_to_group("targets")`，以后新加的靶子
不用再手动配组。Boss 那边特意用**另一个**组名（`bosses`）：`game.gd` 对 `targets` 组
和 Boss 是**分别**连 `died` 的，Boss 若也进 `targets` 会被连两次、一次击杀加两分。

自检 `_verify_companion_attack.gd`（10 项）：

```powershell
& $g --path $p --script res://scripts/_verify_companion_attack.gd -- --splat=off
```

⚠️ 这个套件每条都会**先把同伴排队 + 冻住跟随**（`set_physics_process(false)`）再测：
同伴平时一直在走位和转身，不冻住的话「有没有开火」就混进了「有没有走到位 /
转过身」，断言会变成看运气。它覆盖：挂了枪 / 默认开启 / 面朝靶子会开火且打掉血 /
**玩家不被误伤** / **背后停火** / **隔墙停火** / 会打霸王龙 / 关掉 `enabled` 停火。

---

## 8.8 修正凯伊（Kei）跑动的整体前折

凯伊的 `Move_Ing` 比爱丽丝夸张得多：不是「胸腔多趴一点」，而是**整个人绕髋部前折约 45°**，
跑起来像一直弓着身子冲刺。已用 [`..\_blender_kei\fix_lean_kei.py`](../_blender_kei/fix_lean_kei.py)
修正并导出 `models/companions/Kei_ext.glb`（`game.tscn` 的 `CompanionKei.model_path` 已切过去，
`Kei.glb` 原文件未改动）。

### 8.8.1 先看清楚「前折」写在哪根骨上

逐骨量「rest 时最接近角色上方的局部轴」被摆到哪，相邻两骨之差就是该骨的局部贡献：

| `Move_Ing` 帧 0 | 世界绝对倾角 |
|---|---|
| `Bip001`（根骨） | **+45.0°** |
| `Bip001 Pelvis` | +45.0°（相对根骨 0°） |
| `Bip001 Spine` | +50.3°（+5.3°） |
| `Bip001 Spine1` | +36.3°（−14.0°） |
| `Bip001 Neck` | +44.0°（+7.7°） |
| `Bip001 Head` | +31.5°（−12.5°） |

**45° 全部写在根骨 `Bip001` 上**，脊柱各段自己的贡献都在 ±15° 以内 —— 这是**整体刚性前折**，
不是脊柱弯。所以只拧脊柱是没用的，必须动根骨。

> ⚠️ **量这套模型的朝向时别信「rest 前向」。** rest 姿态下角色朝 −Z（脚趾指向 −Z），
> 但动画里 **`Normal_*` / `Move_*` 朝 −X，`Cafe_*` 朝 −Z**，同一个文件里就差 90°。
> 第一次量的时候就是踩了这个坑，把「前后」搞反了。判断办法：直接渲
> 「按 `Spine1` 骨局部 Y 轴取景」的正视/侧视图（`..\_blender_kei\shots_body_kei.py`）。

### 8.8.2 为什么可以「转根骨但腿一动不动」

这套 Biped 里有两个巧合，正好让修改变成纯解析操作：

- 根骨 `Bip001` 的 **bone head 与 `Bip001 Pelvis` 的 head 重合**（都在髋点），
  姿态旋转绕骨头发生 → 转根骨**不会移动髋点**；
- 两根大腿骨的 head 相对髋点只差一个 **X 方向偏移**（`(±0.073, 0, 0)`），
  正好落在旋转轴上。

于是给根骨叠一个「向后 θ」的旋转后：**骨盆及以上整体立起来 θ**，髋点纹丝不动；
再给两根大腿骨各叠一个反向旋转、使其**世界朝向完全不变**，腿（含膝/踝/脚/脚趾）就一个像素都不动。
反向旋转不能取常数——大腿骨的世界朝向还受骨盆摆姿影响，所以按每个关键帧解
`u = B⁻¹ · Δ⁻¹ · B`（`B` = 该骨世界朝向中不含自身 basis 的部分）。

### 8.8.3 接地：髋点在偏航的骨盆里还是会被带跑

骨盆在 `Move_Ing` 里带着明显偏航（髋线偏离左右轴 23°~48°），所以绕全局左右轴转时，
左右髋会**反向**跑掉最多 ~2 cm（左髋上移+后移，右髋下移+前移）。腿跟着刚性平移，
脚就会浮起/陷入地面。

补偿办法：给根骨的**位置通道**加一条逐帧纯竖直修正，把角色最低点拉回原高度
（0.5 帧一格、重建为 33 个关键帧）。落地脚因此完全复原，腾空脚本来就在空中，
**腾空/落地的节奏一点没变**。

### 8.8.4 结果

Blender 侧（`Move_Ing` 帧 0..16）：

| 指标 | 修正前 | 修正后 |
|---|---|---|
| 根骨前倾（均值） | +44.9° | **+14.9°** |
| 躯干前倾 骨盆→颈（均值） | +43.1° | **+13.1°** |
| 角色本体最低点（相对原版） | — | 逐帧偏差 **0.00000** |

Godot 侧复测（`scripts/_probe_kei_lean.gd`，`--headless` 可跑，直接量
「骨盆→颈」与世界上方向 `+Y` 的夹角，不依赖任何朝向约定）：

| 指标（9 个相位采样） | `Kei.glb` | `Kei_ext.glb` |
|---|---|---|
| 躯干倾角 平均 / 最大 | +43.6° / +46.5° | **+15.0° / +18.1°** |
| 踝点高度范围 | 0.0419 ~ 0.0881 | 0.0389 ~ 0.0889（接地节奏不变 ✓） |

`scripts/_probe_kei_godot.gd` 逐轨道比对确认：`Bip001 Spine` / `Spine1` / `Neck` / `L Calf`
的关键帧值**一字未变**，只有根骨与两根大腿骨变了 —— 正是设计意图。

侧视/正面对照图（固定机位、原版 vs 修正版）：`..\_blender_kei\凯伊跑姿对照.png`。

### 8.8.5 这两个导出参数必须改

`..\_blender_kei\export_kei.py` 里有两个参数和爱丽丝那次不同，踩过才知道：

- **`export_anim_single_armature = False`** —— 凯伊有**两套骨架**（`bone_root` 166 骨 +
  `bone_prop_root` 6 骨）共用同一批动作，开着的话只会导出其中一套。
- **`export_optimize_animation_size = True`** —— 关着的话 Blender 会把动画**逐帧全量烘焙**，
  通道数从 6132 涨到 17172、文件 9.18 MB → 20.91 MB。打开后是 **7.63 MB**，
  通道数 6165 ≈ 原版，`Move_Ing` 轨道数与原版一致（138）。

> 脚本同样是**幂等**的：原始四元数关键帧存在 `move_ing_lean_backup.json`、
> 根骨位置关键帧存在 `move_ing_lean_loc_backup.json`，每次运行先还原再施加。
> 想改幅度就改脚本顶部的 `THETA_DEG`（当前 30.0°）重跑。

> Blender 侧工具在 `..\_blender_kei\`：`keirig.py`（坐标系断言 + 轴向标定 + 关键帧读写）、
> `probe_rig_kei.py` / `probe_lean_kei.py` / `probe_chain_kei.py` / `probe_root_all_kei.py`
> / `probe_yaw_kei.py` / `probe_facing_kei.py`（诊断）、`fix_lean_kei.py`（修正）、
> `export_kei.py`（导出）、`shots_*.py` / `compare_kei.py` / `make_sheet_*.py`（出图）。

> 顺带一个数据事实：`Move_End_Normal`（停下过渡）根骨前倾是从 +19.8° 收到 −2.3°。
> 改之前 `Move_Ing` 是 45°、切过去会跳 25°；改完是 15°，**跳变反而从 25° 缩到 5°**。

### 8.8.6 重导带来的结构变化（和 §8.4 的「身高」检查）

圆整导出会把节点层级规整一遍，`Kei_ext.glb` 与 `Kei.glb` 的结构差异：

| | `Kei.glb` | `Kei_ext.glb` |
|---|---|---|
| 节点数 | 205 | 219 |
| skin 数 | 4（123 / 21 / 6 / 1 骨） | 2（166 / 6 骨） |
| 动画数 | 32 | 32 |
| 动画通道总数 | 6132 | 6165 |
| 文件大小 | 9.18 MB | 7.63 MB |

⚠️ 副作用：`MeshInstance3D.get_aabb()` 是**未蒙皮**的原始包围盒，节点朝向被规整后这一项
从 1.71 m 变成 0.58 m —— 但屏幕上像素高度只从 185 变 179，**外观没有回归**。
`_verify_companion.gd` 原来的「身高在合理区间」就是拿这一项判的，于是误报 FAIL。

已把 `_local_height()` 改成对三个口径**取最大值**：网格原始盒 / 骨架 rest 在骨架局部空间的
Y 跨度 / 骨架当前姿态在世界空间的 Y 跨度。单用任何一个都会误报 ——

| 模型 | 网格原始盒 | 骨架rest局部 | 骨架世界 | 实际 |
|---|---|---|---|---|
| `Kei.glb` | 1.705 | 0.682 | 1.147 | ~1.4 |
| `Kei_ext.glb` | **0.578** | 1.089 | 1.204 | ~1.4 |
| `Mika.glb` | 1.380 | 0.842 | 0.926 | 1.39 |
| `Momoi.glb` | 1.245 | 0.794 | 0.833 | 1.28 |

真实尺寸不会小于其中任何一个，而「哪个口径在哪个文件上失灵」不可预知（米卡的骨架跨度
只有 0.83~0.93 m，实际身高却是 1.39 m），所以取最大。三条口径的来历都写在函数注释里。
改完重跑 `_verify_companion.gd`：**100 PASS / 0 FAIL**（凯伊 1.20 m ✓）。

## 8.9 老师（sensei）NPC

站在学生身后、不参战、不说话。节点 `Sensei`（`scenes/game.tscn`，位置 `(1.8, 0, 2.6)`），
脚本 `scripts/sensei_npc.gd`，模型 `models/npc/sensei.glb`（**不随仓库分发**）。

### 8.9.1 现在的素材是「卡通版」

| 项 | 值 |
|---|---|
| 原始素材 | `Sensei.blend`（作者 **张伟事务所**，Rigify 绑定） |
| 骨架 | **338 根骨**（`arm.l` / `forearm.l` / `head.x` / `spine_02.x`…）＋ **55 个 `cs_*` 控制器网格** |
| 动作 | **0 条**，`bpy.data.actions` 是空的 |
| 贴图 | **0 张**。顶点色 `COLOR_0 / COLOR_1` 全是纯白（解出来一个不差），颜色只剩两个被压扁的 `baseColorFactor`：橄榄绿 + 黑；**头发真色藏在 `emission`**，见下面第 4 条 |
| 成品 | `sensei.glb` 2.5 MB、8 材质、2.89 万顶点（角色本体只占 2 个材质） |
| 自带身高 | **0.985 m**（学生小雪 1.39 m）→ 由 `target_height = 1.62` 自动缩放 1.645 倍 |

看着像「绿皮肤 + 黑头发 + 马克笔画的五官」，这就是预期的卡通版，别当贴图丢了处理。

### 8.9.2 四个坑（全部量出来的）

1. **`cs_*` 控制器网格必须删掉**。Rigify 的控制骨骼形状（方块 / 圆圈 / 箭头）会
   作为 55 个普通网格一起导出，**没有蒙皮**、按 rest 位置摆着，合起来 **11.18 × 3.25 × 4.44 m**，
   不删就把整个画室糊成一片白（渲图实测）。`_strip_control_shapes()` 按名字前缀清掉。
2. **网格几乎整块绑在 `head.x` 上**。`.blend` 里的顶点组权重：

   | 顶点组 | 权重合计 |
   |---|---|
   | `head.x` | 25675 |
   | `c_head.x` | 25374 |
   | 其余 66 组（四肢、手指…） | 每组 2 ~ 46 |

   26630 个顶点，光这两根骨就占满了。后果：**转手臂骨一格都不动**，T-pose 是焊死在顶点里的。
   `_relax_arms()` 会先量「手臂四根骨占全部蒙皮权重的比例」，低于 5% 就走
   `_bend_arms_mesh()` —— 直接掰顶点（绕 Z 轴、以肩膀为轴心、smoothstep 渐变防撕裂）。
   旧 MMD 素材的手臂骨真吃权重，那时走的是转骨那条路，两条都留着。
3. **掰顶点只用 `|x| > 肩宽` 当掩码会把脑袋一起掰了** —— 这是大头娃娃，头比肩还宽。
   第一版渲出来整个头被拉成扁椭圆。必须再加一条**高度带**：只有贴着肩线
   （±0.05~0.14 身高）的顶点才算手臂。
4. **导出的颜色和源文件对不上**（「绿皮肤 + 黑头发」vs 源文件的「白皮肤 + 棕头发」）。
   根因是三层叠在一起：
   * **顶点色全是纯白** —— 把 `COLOR_0`（byte）和 `COLOR_1`（ushort）两个 accessor 全解出来，
     1394 + 27552 个顶点**一个不差都是 (1,1,1) / (65535,65535,65535)**，顶点色里根本没有信息；
   * 真正的颜色本来是 Blender 那套 toon 节点（`Shader to RGB` + `Color Ramp`）算出来的，
     导出成 glTF 后只剩两个被压扁的 `baseColorFactor`：皮肤那块 `(0.3811, 0.4457, 0.2728)`
     橄榄绿、头发那块 `(0,0,0)` 纯黑；
   * **头发真正的颜色藏在 `emission` 里**：`Material.002` 的 `emission = (1.00, 0.4407, 0.3797)`
     珊瑚色（导出器把 toon 的颜色塞进了 emission）。
   → `_recolor()` 按「哪块有 emission 哪块就是头发」重新上色：
   皮肤 `skin_color`（白）、头发 `hair_color`（珊瑚棕），并关掉原本那个 emission，
   换成一发自己颜色的弱自发光（`self_lit = 0.55`）—— 画室环境光是偏蓝的，
   纯白皮肤会被照成蓝灰，补一点自发白才能真的「白」。
   ⚠️ 用 `surface_override_material` 复制材质，不要去改 glb 里共享的原材质。

`ARRAY_BONES` 存的是 **skin 的 bind 索引**，不是 `Skeleton3D` 的骨索引。
统计权重前必须过 `Skin.get_bind_bone()` 换算，否则权重会全算到 `head.x` 上去
（这个坑第一次量的时候踩了，数字看起来「很像真的」）。

### 8.9.3 朝向与待机

* **朝向**：这份素材在 Godot 里**脸朝节点的 +Z**（`_probe_glb_shot.gd` az=0° 从 +Z 侧拍到正脸），
  所以 `facing_yaw_deg = 180` 才和学生一样朝 −Z。
* **待机**是程序化的：`_process` 里给 `spine_02.x` 叠 ±1.5°、`head.x` 叠 ±0.45° 的正弦
  （5 秒一周期，相位错开 25%）。没有 `AnimationPlayer` 抢骨骼，直接 `set_bone_pose_rotation()` 就够。
  ⚠️ 因为整个身体都跟着 `head.x`，头那一路幅度压到 0.3 倍，看起来才是「整个人在轻轻呼吸」。

### 8.9.4 旧素材（MMD 版，留档）

`_sensei_out/sensei_tex.glb`（48 MB）是换版之前的老师：**食小派蒙辣** 的 MMD/PMX 模型，
313 根日文骨、贴图齐全、身高 1.57 m。想换回去把 `model_path` 指过去即可 ——
它的 `左腕 / 右腕` 是真吃权重的，走的是转骨那条路。

当年那个坑还在文档里留着：**MMD 的材质树 glTF 导出器认不出**（`Shader to RGB` / `Color Ramp`
那一套），直接导出 `images = 0`，模型变纯色块，必须重建「Principled + Image Texture → Base Color」的最小树。

---

# 九、剧情系统（纯文本剧本 + 对话框）

## 9.1 一句话：**剧本是数据，代码只是播放器**

剧情**不写在 `.gd` 里**。加一句台词 = 往 `story/开场.txt` 里加一行，代码零改动。
代码那边只有两件事：把文本读成一串「步骤」，再把步骤画到屏幕上。

```
story/开场.txt          ← 你写的东西（UTF-8 纯文本）
story/设定.md           ← 角色表 / 场景表（人看着写剧本，代码拿去校验说话人）
        │
        ├─ scripts/story_script.gd   解析 + 校验（**纯静态类**，不碰节点、不读场景）
        └─ scripts/dialogue_box.gd   屏幕下方的对话框：打字机、翻页、暂停世界
                │
                └─ scripts/game.gd `_play_opening()`   进关卡时自动开播
```

| 文件 | 干什么 | 什么时候要动它 |
|---|---|---|
| `story/开场.txt` | **剧本正文** | 每次写剧情 |
| `story/设定.md` | **角色表 / 场景表**（人看 + 机器校验） | 加角色、加场地、改场地接线时 |
| `scripts/story_script.gd` | 解析 / 报错 / 校验 | 想加新指令时 |
| `scripts/dialogue_box.gd` | 对话框外观与播放 | 想改样式 / 版式时 |
| `scripts/_verify_story.gd` | 自检（含**排版检查**与**设定表校验**） | 改完剧本跑一次 |

## 9.2 剧本格式

文件放 `res://story/`，后缀 `.txt`，**必须是 UTF-8**。只认五种写法：

| 写法 | 意思 |
|---|---|
| `# 任意文字` | 注释（**整行**以 `#` 开头才算） |
| `名字: 台词` | 有名字的对话（半角 `:` 和全角 `：` 都行） |
| `* 任意文字` | 没有名字的旁白（`*` 后面要有内容） |
| `@wait 1.2` | 停一拍（秒，> 0） |
| `@clear` | 清空对话框，停 `StoryScript.CLEAR_SECONDS`（0.6 s） |
| `@speed 45` | 之后每句的打字速度（字/秒，> 0） |
| `@voice 名字` | 给**下一句**配语音（`story/voice/` 里的文件，后缀可省，见 §9.9） |
| `@end` | 到此为止，后面的不播 |

认不出来的行**不会静默跳过**——启动时在控制台报错，并给出**第几行 + 原行原文 +
怎么改**。剧本有任何一处错误就**整段不播**（宁可不出，也别演半截）：

```
第 2 行：不认识的指令 `@bgm`。现在只有这 5 个：
        @wait <秒>            停一拍，例如 @wait 1.2
        @clear                清空对话框，停一个空档（CLEAR_SECONDS）
        @speed <字/秒>        改打字速度，例如 @speed 45
        @voice <文件名>       给下一句配语音（story/voice/ 里，后缀可省）
        @end                  到此为止，后面的内容不播 ｜ 原行「@bgm 天台」
```

四个刻意的取舍（都是「写剧本的人不该操心的事」）：

1. **一行 = 一句**，不做 `\n` 转义 —— 要换行就多写一行。
2. **不支持行尾注释**：`优香: 你好 # 备注` 里的 `#` 是正文。否则正文里的 `#`
   会被悄悄吃掉，那种 bug 最难查。
3. **台词只在第一个冒号处切**：`优香: 他说：好` → 说话人「优香」、正文「他说：好」。
4. 正文不能以 `*` 或 `@` 开头（那是语法）。真要用就前面加个全角空格。

## 9.3 播放时的行为

| 键 | 效果 |
|---|---|
| **F** / 鼠标左键 | 第一次把**当前这句打完**，第二次翻到下一句（照《鸣潮》那套，2026-11 从空格改的） |
| `@wait` | 画面**保持不动**等 N 秒，自己往下走（按键可以跳过） |
| `@clear` | 清空 + 停 0.6 秒 |
| `@voice` | 显示这句时放它的配音；**翻页立刻停**（不叠音） |
| `Esc` | 照常开设置界面；设置界面**优先**，剧情会等着 |

**播放期间整个世界是暂停的**（`get_tree().paused = true`）。这样做有两个好处：
开场剧情不会被同伴的枪声和 Boss 的预警圈打断；而且**顺带关掉了开火**（见 9.5 坑 4）。
播完自动恢复。

想「进关卡直接开打、不看剧情」，或者想直接跳到某一段剧情：

```powershell
& <godot> --path . -- --story=off                     # 不播开场
& <godot> --path . -- --story=res://story/开场.txt     # 改播指定的那一份
```

## 9.4 改完剧本怎么知道改对了

```powershell
# 只跑剧情这一套（几秒）
& <godot> --path . --script res://scripts/_verify_story.gd -- --splat=off
```

它会做六件你最关心的事：

1. **解析真剧本**，把每一条错误、每一条提醒打出来（带行号）；
2. **排版检查**：按**真实字体**量每一句在对话框里占几行，太长就点名
   （`[太长] 第 12 行要 3 行 →「…」`）。对话框只放得下 **2 行**，
   一行约 **44 个汉字**（正文区 1060 逻辑 px ÷ 24 px 字宽）；
3. 解析器 / 报错 / 编码的边界用例；
4. 播放：打字机、翻页、`@wait` 自己走、`@end` 收尾并恢复运行；
5. **设定表**（第 7 节）：角色表 / 场景表能不能解析、剧本里的说话人在不在表里
   （故意打错一个字，验证它会不会给出正确建议）、表里写的节点在不在
   `game.tscn` 里 —— 见 §9.8；
6. **语音**（第 8 节）：造一段真 wav、真播一遍，验「开播响 / 翻页停 / 缺文件静音 /
   播完停」，顺带验「**没有 `.import` 的文件也能解码**」—— 见 §9.9。

## 9.5 ⚠️ 十个坑（都踩过）

### 坑 1：皮肤字体**没有汉字**，中文必须另找一套（现在整套 UI 都换了）

两套皮肤的 `font.ttf` 都不够用。把「游戏里**实际会显示**的 189 个字」对着
`cmap` 表逐个查过（`tools\font\font_needed.py`，按界面分组报缺字；
剧情那一组直接读 `story/*.txt`，且按解析器语法剥掉了注释与 `@指令`）：

| 字体 | 大小 | 剧情 97 字 | 名字 18 字 | HUD 30 字 | 设置 96 字 | 结论 |
|---|---|---|---|---|---|---|
| `assets/ui_font/Aa暗夜深渊.ttf` | 3.86 MB | ✅ | ✅ | ✅ | ✅ | 整套可用（**不在仓库里**） |
| `assets/ui/font.ttf`（Fusion Pixel 12px，OFL） | 6.68 MB | ✅ | ✅ | ✅ | ✅ | 整套可用（兜底） |
| `assets/ui_sprout/font.ttf` | 0.11 MB | ❌ | ❌ | ❌ | ❌ | 缺 **213** 个字，只够画数字 |

Sprout 那套只有 80 个拉丁字形（设置界面全是数字/拉丁，所以一直没暴露）。

**现在是整套 UI 一套字**，走 `UiSkin.ui_font()`：

```
assets/ui_font/Aa暗夜深渊.ttf      ← 本地放进去就自动启用（不在版本库里）
        ↓ 没有它时回退
assets/ui/font.ttf                 ← Fusion Pixel 12px，OFL，随仓库分发
        ↓ 连它也没有时
皮肤自带的 font.ttf                ← 只够画数字，中文交给系统字体回退
```

`UI_FONT_CANDIDATES` 就是这张优先级表。**丢新字体进去要导入一次**
（`--headless --path . --import`），否则 `ResourceLoader.exists()` 认不出来。
挑字体前先跑 `font_needed.py` 查缺字 —— 显示字体经常只有 GB2312 那 6763 字。

> ⚠️ 换字体**不需要动版式**：实测两套字体的字宽几乎完全一致
> （16 px 下「鼠标灵敏度」都是 80 px；24 px 下 28 个汉字是 611 / 612 px），
> 所以对话框的「一行 44 个汉字」、行高 32.0 px、设置面板 620 宽全都照旧。
>
> ⚠️ **Aa暗夜深渊商用需授权**，所以它被 `.gitignore` 排除、不随仓库分发，
> 克隆者会自动回退到 OFL 的 Fusion Pixel。见 §11.1 与 `THIRD_PARTY.md`。
>
> HUD 上的数字（HP / 弹药）原来走像素字体是为了「醒目」（HUD 那一轮的明确要求）。
> 现在跟整套 UI 统一了；想改回「HUD 数字保持像素字体」就把
> `ui_skin.gd` 的 `HUD_FOLLOWS_UI_FONT` 改成 `false`。
> 想反过来「用这套字但加粗」可以用 `FontVariation.variation_embolden`。

### 坑 2：两个节点都会 `paused = true`，必须定交接规则

`SettingsMenu` 和 `DialogueBox` 都会暂停世界。不定规则就有两个真 bug：

- 剧情播完时**无条件** `paused = false` → 会把用户正在看的设置界面解除暂停；
- `DialogueBox` 的 `_input` 在设置界面开着时吞鼠标 → 设置界面的**按钮点不动**。

现在的规则写在 `dialogue_box.gd` 的 `_menu_open()` 里：设置界面开着时
**什么都不吞**，剧情结束时**也不解除暂停**（把恢复交给菜单）。
`_verify_story` 第 6 节专门验这两条。

### 坑 3：`_input` 比 GUI 事件**先跑**

Godot 的顺序是 `_input` → `_gui_input` → `_unhandled_input`。
所以在 `_input` 里无脑吞鼠标 = 全屏所有按钮失灵。见坑 2 的规则。

### 坑 4：开火是**轮询**的，`set_input_as_handled()` 拦不住

`player.gd` 用 `Input.is_mouse_button_pressed()` 在 `_process` 里判开火
（不是收事件）。吞事件只能拦住事件那一路，**拦不住 poll**。
真正让「过场里点鼠标不会开枪」的是**暂停**——`_process` 不跑了。
这也是为什么对话框必须是 `PROCESS_MODE_ALWAYS`（否则自己也停了，打字机和
翻页全死，和 `settings_menu.gd` 遇到的是同一个问题）。

### 坑 5：暂停会**卡住泼溅的收尾**，舞台要等剧情完才出现

`splat_scene.gd` 的 `_process()` 干两件性质不同的事：**后台解码线程的 join**
（`_finish()`）和两个纯观赏用的动态效果（坍缩 / 粒子上升）。默认的
`process_mode` 是「跟着暂停走」，于是剧情一播：

- 后台线程照常把点数解码完（`Thread` 不受暂停影响）；
- 但 `_process()` 不跑 ⇒ **join 不执行 ⇒ `_finish()` 不执行** ⇒ 泼溅**不出现**。

实测（正常启动、停在开场第一句、跑 70 秒）：日志里只有画室609 的
`[SplatScene] 裁剪：留 2769851 点…`，**没有**任何 `[SplatScene] 完成：…`
（那句在 `_finish()` 里）——舞台会等剧情读完才**突然**冒出来，
而开场旁白第一句就在讲「脚下的校园」。

修法：`splat_scene.gd` 的 `_ready()` 里 `process_mode = PROCESS_MODE_ALWAYS`。
**资源加载不该被游戏暂停卡住。** 代价是 `play_collapse()` / 粒子上升这类效果
在暂停期间也会继续走 —— 目前只有 `_probe_collapse.gd` 用它们，而它不暂停。

改完复测（同一次正常运行）：剧情**还停在第一句**（`paused=true`）的时候，
`[SplatScene] 完成：2769851 点，耗时 1.6 s（缓存 true）` 已经打出来了。

### 坑 6：`--script` 下**不能**自动播开场

13 套自检各自 instantiate `game.tscn`。`_play_opening()` 里第一件事就是
「`--script` 在命令行里吗」，是就退。不这么写，一进场景整棵树就被暂停，
`_verify_settings` 的「初始没有暂停」当场就红。

### 坑 7：暂停把**动画**一起冻住了（角色光站着）

开场剧情一开就 `get_tree().paused = true`，而 `AnimationPlayer` 默认
`PROCESS_MODE_INHERIT` —— 整棵树的动画当场冻在**第 0 帧**：

- 主角和七名同伴全变成站桩（用户：「一开始为什么他们没有待机动画就是光站着」）；
- 房间里看到的还是**代理网格**（米色墙 + 深色顶板），不像扫描；
- 挖洞 / 代理切换都在 `_process` 里，暂停后一律不跑。

修法两处：

1. `anim_driver.gd::_keep_alive_when_paused()` —— 只把**播放器**（基础层 +
   两个叠加层）改成 `PROCESS_MODE_ALWAYS`。`AnimDriver` 自己仍是继承：
   暂停期间没人调 `set_locomotion()`，状态机不会切动作，但已播上的循环动作继续播。
2. `game.gd::_on_splat_loaded()` 里补一次 `_update_room_swap()` —— 房间泼溅解码完
   （实测 2.0 s，正好落在剧情里）就立刻把代理换掉，不用等暂停结束。

实测（`_probe_startup.gd`，`paused = true` 下量 `current_animation_position`）：

| 角色 | 动作 | 30 帧内推进 |
|---|---|---|
| 小雪 / 优香 | `Normal_Idle` | +0.496 s |
| 诺亚 / 小桃 / 小绿 / 柚子 / 凯伊 | `Cafe_Walk` | +0.682 s |
| 主角 Arisu | `Normal_Idle` | +0.500 s |

### 坑 8：配音在**看见画面之前**就开播了

`_play_opening()` 原来是在 `_ready()` 里直接 `play_file()`。那一帧屏幕上什么都还
没有：房间泼溅要解码 2.0 s，着色器还在编译，实测**第一帧要 4.9 s 才出来**
（3 帧 / 4.9 s，每帧 1.6 s）。配音却从第 0 秒开始放，等画面出现时第一句已经过半
（用户：「语音在刚开游戏就开始播放了，应该等到看见游戏画面才播放」）。

修法：`game.gd::_wait_world_then_play()` —— 等满 3 帧、且泼溅解码完
（`_splats_ready()` 看 `loading`，`--splat=off` 时直接算就绪），再等一帧
`RenderingServer.frame_post_draw`（这一帧真的上屏），才 `play_file()`。
上限 `OPENING_WAIT_MAX = 10 s`：冷缓存解 615 万点要 50 s，不能让开场一直等下去。

实测正常启动：`[Game] 开场剧情：等画面 4.9 s / 3 帧（泼溅 就绪）→ 开演`，
紧跟着才是 `[Dialogue] 开始播放（res://story/开场.txt）：已暂停游戏`。

### 坑 9：编码 —— **GBK** 与 **BOM**

两个都栽在「中文 Windows 的编辑器」上，都已在解析器里堵上：

- **GBK**：记事本「另存为」的默认编码是 ANSI = GBK。Godot 的
  `get_file_as_string()` **假定 UTF-8**、不认 GBK，中文会变成一串 `�`。
  解析器检测到 `U+FFFD` 就报「文件不是 UTF-8」，并给出记事本/VS Code 的救法。
  `_verify_story` 第 3 节是**真写两个 GBK 字节**（`0xBA 0xC3` =「好」）验的，
  不是模拟。
- **BOM**：某些编辑器存 UTF-8 会带 `\uFEFF`，不去掉的话**第一行头一个字符
  就是 BOM**，注释和台词都认不出来，而那行**看着完全正常**。解析器会剥掉它。

### 坑 10：`speed_scale` 放慢一条动作，**时长**也一起被拉长

`RunFire_Ing` 2.667 s，走路时为了「步幅对得上地面」按 `2.4 / 5.2 = 0.46` 倍播 ——
于是**一次点击要演 5.8 秒**。用户看到的是「攻击一下之后再走路，人侧着身子横着平移」
（实测脚轴 48°~115°，正常走路只有 70°~87°）。

两条教训：

1. **凡是「按速度缩放」的循环动作，退出时不能等它播完** —— 缩放倍率越小，等你越久。
   收招必须挂在**扳机松开**上（`Weapon.trigger_up()` → `cancel_fire()` + 0.25 s 余韵）。
2. 反过来，**一次性动作**（站定开火 1.07 s）不要跟着砍，那是另一个尺度。

### 坑 11：冻结动画要冻**真正在动的那根骨**，而且旋转 / 平移 / 缩放都要量

「不要眨眼了」这条需求，第一版按名字删了 `eye_L_1 / eye_L_2 / eye_R_1 / eye_R_2`
四根骨的轨道，`_verify_blink` 全绿（那四根确实 0.0000°），**可眼皮还在动**。

逐骨量「相对头骨的最大旋转」才发现主轨道在 **`Xtra_eyeblowL1/R1`（19.71°）**——
名字像「眉毛」，实际带着上睑那一圈。另外这批「眼周装饰骨」里
`bone_Eyering_L/R_01..03` **没有 `Bip001 ` 前缀**，照前缀写会查不到、但不会报错
（只是 `missing` 里多几项）。

还有第二处漏网：`RunFire_Ing` 是运行时 `merge_glb()` **在冻结之后**才并进动作库的，
它自带 7 条眼睑轨道 —— **「冻结一次」不等于「永远冻结」**，凡是后来新增的动作都要补冻。

**第二次漏网是「眼球骨的平移」**（2026-10-18 第三轮）。把 22 根骨的旋转都冻住、
量表打出一片干净的 0.0000° 之后，用户还在说「眼皮在动」。再量 `get_bone_pose_position()`
才看到 `Bip001 eye_R` 在头里**平移了 0.0472 m**、`eye_L` 0.0371 m —— 旋转 0.04°、
缩放 0.000，只在**位置**轨道上。眼睛整体在头里滑动，看着就是眨眼。

> **判「有没有动」要量 R / P / S 三类**。只看旋转会漏掉整类「滑动式眨眼」，
> 而且量表会给你一个非常干净的 0.0000° —— 那种「全绿但用户还在报」的局面最费时间。

现在的判据是「**整张脸（24 根骨，含眼球）播 2 秒的旋转变化 < 0.1°**」，
比「四根指定的骨不动」可靠：换模型 / 换素材时它一样会红。

### 坑 12：暂停会让 `_process` 里的修正**整个失效**

`AnimDriver` 自己是 `PROCESS_MODE_INHERIT`（故意如此：暂停时状态机不该推进），
而掰枪、跟枪口这些修正写在 `_process()` 里 —— **开场剧情一暂停，它们就全不跑**。
探针 `_probe_walkfire_look.gd` 第一版没解除暂停，拍出来的「走打」其实是
**没有瞄准修正**的素材姿势，据此下的判断全是错的。

写探针时要么 `paused = false`，要么把修正挪到 `PROCESS_MODE_ALWAYS` 的节点上 ——
先确认「我以为在跑的逻辑，到底跑没跑」。

## 9.6 ⚠️ 导出成 exe 之后要放行 `.txt` **和 `.md`**

Godot 只把「导入过的资源」和 `export_presets.cfg` 里 `include_filter` 列出的
后缀打进包，`.txt` 与 `.md` 两者都不是 —— 不写的话，编辑器里跑得好好的，
导出后：

- 剧本**读不到**（`FileAccess.file_exists()` 返回 false）→ 开场剧情**静默**变成
  「没有剧情」；
- 设定表也读不到 → 说话人校验**静默**失效（剧情照演，只是不再提示打错的名字）。

两种都「不崩、只是少了个功能」，所以特别容易到发布之后才发现。

本仓库现在还没有 `export_presets.cfg`（只能编辑器 / 源码跑），所以这条先记在
§11.3 的发布检查表里。

## 9.7 想加新指令要动哪两处

1. `story_script.gd` 的 `COMMANDS`（**报错时列给用户看的就是这张表**，
   也是「剧本语义」的唯一真相来源）；
2. 同一个文件的 `_parse_command()` 里的 `match`。

播放侧再按需要在 `dialogue_box.gd` 的 `_run_current()` 里加一个 `match` 分支。

**想往「过场动画」走的时候**：现在这一版刻意不碰相机、不摆人物走位
（用户选的是「原地式」）。加一个 `@camera` / `@cast` 指令即可 ——
播放器的结构不用改，只是多一个步骤分支，这就是当初先做「原地式」的原因。

## 9.8 角色表 / 场景表（`story/设定.md`）

写剧情真正缺的不是语法，是**「谁在场、站在哪、名字怎么写」**。这些事实原本散在
`game.tscn` 的节点、`companion.gd` 的导出、README 第七/八节里 —— 写台词时要翻三处，
而且**翻错了不会报错**（写 `凯依` 也能播，只是名字牌上多一个不存在的人）。

所以有了 `story/设定.md`：**一份文件，人看着写、代码拿去校验**。

### 格式：Markdown 表格 + 两个标记

```markdown
<!-- CAST:BEGIN -->
| 名字 | 身份 | 节点 | 模型 | 备注 |
|---|---|---|---|---|
| 优香 | 同伴 | `CompanionYuuka` | `models/companions/Yuuka.glb` | 站位：右后 |
<!-- CAST:END -->
```

- 两张表（`CAST` / `SCENES`），各由一对 HTML 注释标记夹住；标记只认前缀，
  所以 `<!-- CAST:BEGIN -->` 和 `<!-- CAST:BEGIN 说明 -->` 都行。
- **第一列就是剧本里能写的名字**，逐字照抄。角色表第一列的列名必须是 `名字`、
  场景表必须是 `代号`，否则报错。
- 数据行的每一格按**列名**存成字典（`read_bible()`），所以**加一列不用改代码**。
- 整格被反引号包起来时反引号会被剥掉（`` `Player` `` → `Player`）：表格是给人看的，
  代码要的是原值。

### 机器读它来干什么

| 在哪 | 干什么 |
|---|---|
| 进游戏时（`dialogue_box.gd::play_file`） | 剧本里的说话人不在角色表里 → 控制台 warning + **猜你想写谁** |
| `_verify_story.gd` 第 7 节 | 表能不能解析 / 说话人全不全 / 表里的节点在不在 `game.tscn` 里 |

进游戏时的样子（**只是提醒，不拦播放**）：

```text
[Dialogue] 第 12 行：说话人「凯依」不在角色表里 —— 是不是想写「凯伊」？（表在 res://story/设定.md）
```

「猜你想写谁」是**编辑距离 ≤ 2** 才会给的（`凯依 → 凯伊` 距离 1）。差太远就闭嘴 ——
随便猜一个比不猜更烦人。

### ⚠️ 为什么让一份「给人看的文档」同时能被解析

这是这一节唯一的设计取舍，值得写下来：角色表要是拆成「文档一份 + 代码里再列一遍」，
**两边迟早对不上**；而对不上的时候，校验会走向两种最糟的结局 —— 要么静默失效
（表改了、校验还在查旧的），要么开始**冤枉人**（表是对的，代码里的旧名单说不认识）。
**只有一处真相**就没有这个缝。同理，README 这一节只讲**怎么用**，不再抄一份名单。

### ⚠️ 设定表最容易「写了但早就过期」

文档类的坑不是写错，是**过期**。所以第 7 节把两件最会漂移的事钉成了断言：

1. **表里写的节点必须真的在 `game.tscn` 里** —— 有人改了节点名，表就红。
2. **「校园在不在场景里」表里怎么写、场景就得怎么是。** 校园那份泼溅是按用户要求
   从 `game.tscn` 搬去 `scenes/campus_venue.tscn` 的（`_verify_room` 也有常驻断言），
   而**开场旁白第一句就在讲「脚下的校园」** —— 这就是「文案里有的东西、画面里没有」
   最容易复发的地方。表里那一行写着「不在」，真把校园加回来时这条会红，
   提醒你去改表（而不是让一句过期的台词一直演下去）。

## 9.9 语音（`@voice`）

配音是**外部素材**：文件放 `res://story/voice/`，剧本里用一行 `@voice 名字` 点它。

```
@voice 开场_01
* 2067 年。世界陷入一场前无古人、后无来者的毁灭性灾难。
```

| 你写 | 找的文件 |
|---|---|
| `@voice 开场_01` | `开场_01.ogg` → `开场_01.wav` → `开场_01.mp3`（按这个顺序，先找到哪个用哪个） |
| `@voice 开场_01.wav` | 只认 `.wav`，**不**回退 |
| `@voice 优香/02` | `优香/02.ogg`（可以分目录） |
| `@voice ../外面` | ❌ 报错（名字只认 `story/voice/` 里面） |

`@voice` 是**折叠进下一句**的：解析完它自己不是一步，那一句的 step 多出一个
`"voice"` 字段（`story_script.gd::parse()` 末尾那段）。这样播放器**不需要游标** ——
它显示一句话时顺手看一眼这句有没有配音，不用维护「上一条 @voice 用掉了没有」，
而那正是最容易写错、又最难在演出里看出来的状态。

### 三条行为（都是刻意的）

1. **缺文件 = 静音**，只在控制台 warning 一次，绝不中断演出。配音是锦上添花，
   少一个文件不该让整段剧情放不出来。
2. **翻页立刻停**上一条，不会两句话叠在一起响。用的是一个**专属**
   `AudioStreamPlayer`，不走 `Sfx` 的池子（池子会按「最早的那个」抢占，
   配音被抢掉是最不能忍的一种失败）。
3. 走 `Master` 总线 —— 设置界面的主音量管得到它。

### ⚠️ 刚丢进目录、还没导入的文件也要能放

用户往 `story/voice/` 里丢一个 `.wav`、没打开过编辑器时，**没有 `.import`**，
这时 `ResourceLoader.load()` 直接失败（实测 `ResourceLoader.exists()` 返回 false，
然后 `No loader found for resource`）。所以 `story_voice.gd::load_stream()` 有第二条路：

```gdscript
match path.get_extension().to_lower():
    "wav": return AudioStreamWAV.load_from_file(path)          # 从原始文件解码
    "ogg": return AudioStreamOggVorbis.load_from_file(path)
    "mp3": return AudioStreamMP3.load_from_file(path)
```

这三条静态方法**不看导入系统**，正好补上「刚丢进来」那一刻。导出成 exe 之后
走的是正常导入路径（音频是资源，会被打进包，**不用**改 `include_filter` ——
和剧本 `.txt` / 设定表 `.md` 不同，见 §9.6）。

### 自检

`_verify_story.gd` 第 8 节**造一段 0.2 秒的 wav 真播一遍**（故意不导入），
断言：不写后缀能找到 / 写了后缀不兜底 / 名字规则 / 没 `.import` 也能解码 /
开播就响 / 翻页停 / 缺文件静音 / 播完停 / 新剧本开播先停上一条。跑完自己删掉测试文件。

### 还没做的

- **BGM / 环境音**：加一条 `@bgm` 就是照 `@voice` 抄一遍（§9.7 那两处 + 一个分支）；
- **自动播下一句**（配音放完自动翻页）：现在一律要按键，宁可慢一点也不要抢输入；
- **语音和打字速度的联动**（按配音长度自动调 cps）：等真有一批录音再说。

---

# 十、下一步

> 2026-10-19 之后新开的条目在最后（10~13），前面的编号保持原样不动。

1. ~~**重做 `Move_Ing`** —— 跑动前倾偏大（见 §1.10），走 Blender 管线改躯干角度~~
   **已完成并启用**：`Move_Ing` 胸腔前倾 Blender 侧 +13.5° → +5.2°、
   Godot 侧复测 +36.5° → +29.6°；`player.tscn` 已切到 `Arisu_ext.glb`（§5.1 / §5.4.1）
2. **接跳跃/翻滚动画** —— `Jump_Start` / `Jump_Land` / `Dodge_Roll` 就在现在引用的
   `Arisu_ext.glb` 里（`anim_driver.gd` 加两个 `_play_once` 状态即可），
   但 `player.gd` 的跳跃目前是纯物理、没有动画；翻滚还没实现
3. **把枪修到手上** —— 见 §1.9 三种方案，观感提升最明显
4. **写 toon 着色器** —— 18 个材质换 `ShaderMaterial`，加描边和硬边明暗
5. **动画分层** —— 现在开火会整体覆盖跑动；想「边跑边射」需要 upper/lower body 分层
6. **清掉泼溅的 floaters** —— 见 §6.5 已知瑕疵，用 `splat-transform` 重新过滤数据
7. **换原创素材** —— 换掉模型与泼溅数据后本工程才能真正对外发布（见第十一节）
8. **剧情的下一步**（第一版已能跑，见第九节）——
   现在的形态是「原地式 + 纯线性 + 进关卡自动播」。按价值排，接下来可以加：
   - **触发方式**：走到某个区域自动播（推门进画室609 就演一段）、打完 Boss 播、
     按 `E` 和同伴搭话。**都不需要动播放器**，只要在 `game.gd` 里再调一次
     `play_file()`，配一个「播过没有」的标记。场地代号已经在
     `story/设定.md` 的场景表里（§9.8），可以直接拿它当剧本的挂载点
   - **进度存档**：现在同一段剧情每次进关卡都会重播；要「看过就不再播」得写
     `user://story.cfg`（照 `game_settings.gd` 的 `_load/_save` 抄一份即可）
   - **选项分支**：解析器加 `@choice` + `@label`（`story_script.gd` 的 `steps`
     已经是「带行号的步骤表」，加跳转不影响现有结构）
   - **运镜 / 人物走位**：加 `@camera` / `@cast`。这是当初先做「原地式」的原因 ——
     它是加运镜的**地基**，不是要被替换掉的临时方案
9. **手工场地（`MeshHut`）的下一步**（§1.13）——
   - **补室内地板的正解**：现在那块混凝土地面是「没碰撞的薄板」（坑 ① 的取舍）。
     正经做法是把小屋 footprint 里的平台地板也挖掉（照 `game.gd` 给画室609 那份
     挖洞的写法），然后地板就能带碰撞、顶面正好在 y = 0
   - **扩成一条走廊 / 一间二楼**：整份场景只有一个 `BoxMesh` + CSG，加体量就是复制
     节点改 `scale`/`position`，只要守住 0.05 m 网格（自检会核对）
   - **让它参与玩法**：现在它纯粹是块布景（`game.gd` 按类型收 `SplatScene` /
     `Boss` / `Companion`，`MeshHut` 是普通 `Node3D`，谁也看不见它）。想让它当
     掩体 / 触发剧情的区域，就照 §9.8 场景表里那个 `hut` 代号接线

**2026-10-19 之后新增：**

10. **眉毛多重表情叠加** —— 三版图层判据（z 分层、连通块计数、左右对称）**全部误判**，
    已全部回退，`FaceFix.simplify_brows()` 保留但**不调用**。
    下一个人别再照着这三条重写第四遍；换判据方向（UV 比对 / 逐角色白名单 / 表情索引）
    才有戏。详见 §12.8
11. **准星右下多像素** —— 只查了一半。怀疑 `dot_px` 取奇数导致 Dot 矩形偏半像素
    （`dh = dot_px / 2` 整除截断），未证实。探针 `_probe_crosshair_pixels.gd` 卡在
    一处 `(c as Window)` 为 `Nil` 的赋值上，得先修探针
12. **编辑期预览** —— 商店 / 蒙德里安小屋这类「代码建起来再烘焙」的建筑，
    在编辑器里只能看到 `_baked` 结果，看不到生成过程。
    要做就给生成脚本加 `@tool` + `auto_build`，或写一个专门的 bake 工具按钮
13. **导出瘦身** —— 给 `exclude_filter` 加 `scripts/_*`（§12.9），
    顺便复查 `*.txt` / `*.md` 的 `include_filter`（§11.3）

---

# 十一、开源与许可

## 11.1 结论

**本项目自有代码以 [MIT](LICENSE) 授权；接入的坦克小游戏原工程自有代码附 CC0，第三方组件和素材分别适用原许可。**
**逐项署名在 [CREDITS.md](CREDITS.md)**（谁做了什么）与 [THIRD_PARTY.md](THIRD_PARTY.md)（许可合规）。
这两份 + 游戏内 Esc → 设置 →「致谢与素材署名」面板，数据都来自 `scripts/credits.gd` 的同一张表。

致谢顺序为 **Kenney 第一、Cup Nooble 第二**。完整清单逐项写作者与平台：模之屋、Sketchfab、哔哩哔哩、itch.io、GitHub 等；爱给网整理但原作者未查明的素材如实保留待查。Git 跟踪状态与游戏导出包含配置分开，当前开场 `_arisu_captures/_shots` 的 PNG 已纳入导出。

参考与社区致谢另含同花顺、币安等交易软件，以及 Linux、Arch Linux、ArchWiki、蔚蓝档案 Wiki。蔚蓝档案音乐合集整理者为 **雷月夜 / 哔哩哔哩（UID 76847448）**；原曲作者与权利人分别署名。

**免责声明：** 本项目仅供学习交流，无意分发。第三方名称、商标、角色、模型、图像、音乐及语音等权利归原作者或相应权利人所有。署名、致谢及本声明不替代原始授权，也不变更既有开源许可。如有侵权或署名遗漏，请联系项目作者核实、补正或删除。

| 内容 | 许可 | 在仓库里？ |
|---|---|---|
| 本项目作者编写的全部代码与文档（`scripts/`、`scenes/`、`project.godot`、README…） | **MIT** | ✅ |
| `addons/gdgs/`（ReconWorldLab、4321ba、beiller、sodih3iw；AssassinHLQ 为本项目分支开发者，GitHub） | MIT（作者原许可保留在 `addons/gdgs/LICENSE`）；算法上游另见完整清单 | ✅ |
| `assets/ui/`（UI Pack 切片，作者 Kenney） | **CC0 1.0** | ✅ |
| `assets/ui/font.ttf`（Fusion Pixel 12px，作者 TakWolf） | **SIL OFL 1.1** | ✅ |
| `assets/ui/mono.ttf`（JetBrains Mono 等宽字体；JetBrains 官网 / GitHub） | **SIL OFL 1.1** | ✅ |
| `assets/ui_font/Aa暗夜深渊.ttf`（Aa / 翰美互通；内嵌官网为字体管家，实际下载页待查） | 内嵌字体名注明“非商业使用”；完整发行条款待核 | ❌ 被 `.gitignore` 排除 |
| `assets/ui_sprout/` | Sprout Lands 皮肤（Cup Nooble / itch.io，原条款见完整清单） | ❌ 被 `.gitignore` 排除 |
| `assets/sfx/*.ogg`（13 个，Kenney Interface/Sci-fi/RPG Audio） | **CC0** | ✅ **随仓库分发**（§1.14） |
| `assets/sfx/gunshot_000..004.wav`（本项目合成） | **MIT** | ✅ |
| `models/Arisu*.glb` + 解包贴图 | © NEXON Games / Yostar，**专有** | ❌ 被 `.gitignore` 排除 |
| `models/companions/*.glb`（小雪 / 优香 / 诺亚 / 小桃 / 小绿 / 柚子 / 凯伊） | 同上，**专有** | ❌ 被 `.gitignore` 排除 |
| `models/boss/优香霸王龙.fbx` + 贴图（一个睿智 / 模之屋，与飞猪同作者） | 派生自 Blue Archive，**专有** | ❌ 被 `.gitignore` 排除 |
| `models/boss_pig/`（飞猪优香，作者：一个睿智） | 派生自 Blue Archive，**专有** | ❌ 被 `.gitignore` 排除 |
| `models/boss_squash/`（倭瓜优香，作者：一个睿智） | 同上 | ❌ 被 `.gitignore` 排除 |
| `models/boss_hod/`（霍德，作者：一个睿智） | 同上 | ❌ 被 `.gitignore` 排除 |
| `models/boss_perorozilla/`（佩洛洛斯拉，作者：一个睿智） | 同上 | ❌ 被 `.gitignore` 排除 |
| `models/boss_binah/`（比纳，作者：一个睿智，备用） | 同上 | ❌ 被 `.gitignore` 排除 |
| `models/boss_goliath/`（哥利亚，作者：一个睿智，备用） | 同上 | ❌ 被 `.gitignore` 排除 |
| `story/`（剧情文本，本项目作者） | **MIT** | ✅ |
| `assets/tank_turmoil/` / `scripts/tank_turmoil/`（AssassinHLQ 的旧小游戏，百度网盘恢复） | 自有代码原工程附 CC0；内部素材与 GitHub 算法参考分别保留原许可 | 部分代码与许可记录已纳入 |
| `splatdata/*.sogdata`、`models/school.collision.glb` | 权利状态未核实 | ❌ 被 `.gitignore` 排除 |
| `icon.png` | 待仓库作者确认 | ✅（如非原创请替换） |

## 11.2 克隆者怎么跑起来

```powershell
git clone <你的仓库>
cd <仓库目录>
# ① 放入你自己合法获得的角色模型（必需）
#    models/Arisu_ext.glb     见 models/README.md
# ② 可选：七名同伴（没有就删掉 game.tscn 里那七个 Companion 节点）
#    models/companions/{Mika,Yuuka,Noa,Momoi,Midori,Yuzu,Kei}.glb
# ③ 可选：七位 Boss（默认只摆飞猪优香；其余六位在 scenes/bosses_standby.tscn 里备用）
#    models/boss_pig/猪猪优香.fbx、models/boss/优香霸王龙.fbx、
#    models/boss_squash/倭瓜优香.obj、models/boss_hod/HOD_Original.fbx、
#    models/boss_perorozilla/Perorozilla_Original.fbx、
#    models/boss_binah/Binah_Original.fbx、models/boss_goliath/Goliath_Decagram_Vulcan.fbx
#    想全部上场：& <godot> --path . -- --bosses=all（见 §7.7「备用库」）
# ④ 可选：放入泼溅数据（没有就用 --splat=off；只想留一份就用 --venue=，见 §6.8）
#    splatdata/school_playable.sogdata、splatdata/room609.sogdata   见 splatdata/README.md

& <godot 4.7 mono 版> --path .              # 有泼溅数据
& <godot 4.7 mono 版> --path . -- --splat=off   # 没有泼溅数据
```

第一次打开时 Godot 会自动导入 glb / fbx / obj 并解包贴图，然后就能 F5。

## 11.3 发布自己的版本前的检查表

- [ ] `models/` 换成**你有权分发**的模型（或明确许可允许再分发的模型），
      含 `models/companions/` 与五个 `models/boss*` 目录
- [ ] `splatdata/` 换成你有权分发的场景数据，或删掉该目录并只用 `--splat=off`
- [ ] 确认 `models/README.md` 里那三个换模型注意点（骨名 / 动作名 / 朝向约定）都过了
- [ ] `LICENSE` 里的版权行改成你的名字与年份
- [ ] **`CREDITS.md` 与 `scripts/credits.gd` 一起改**（换掉别人的素材就要把那条署名删掉 / 换成你的），
      再跑一遍 `_verify_credits.gd`：漏登记一套素材、或把标了「不随仓库分发」的东西
      真留在仓库里，它都会红
- [ ] `THIRD_PARTY.md` 删掉已不适用的条目，补上你新引入的第三方资源
- [ ] `icon.png` 换成你自己的图标
- [ ] 检查 `.gitignore`：`git status` 里**不该**出现任何 `.glb` / `.fbx` / `.obj` / `.sogdata` / 大体积贴图
- [ ] 顺手确认没把 `..\_blender_arisu\`（专有模型的派生数据）一起推上去
- [ ] **建 `export_presets.cfg` 时，把 `*.txt` 和 `*.md` 都加进 `include_filter`** ——
      否则导出后 `story/` 里的剧本读不到（静默变成「没有剧情」）、设定表也读不到
      （说话人校验静默失效），见 §9.6
- [ ] 顺手给 `exclude_filter` 加上 `scripts/_*`：现在用的是
      `export_filter="all_resources"` + `exclude_filter=""`，**414 个探针脚本会一起打进 pck**。
      运行时零成本（§12.9 有证据），但白占体积

## 11.4 关于截图

`_arisu_captures/` 里的截图是在本机渲染的、含专有角色形象，
**不建议**放进公开仓库的 README（截图是模型形象的派生作品）。
想放演示图，请先用**你有权分发的素材**重新渲一遍。

---

# 十二、2026-10-19 → 11-03 的变更记录

> 这一节补的是首版 README 写完（2026-10-19）之后新增的东西。
> 数字全部来自实测或 `MEMORY.md` 的复测记录；口述未复测的会标注。

## 12.1 第二关：蒙德里安大楼

- `scenes/next_level.tscn`：外壳沿用 Blender 里那栋蒙德里安大楼，**室内三层重做**
  （commit `5427377`）。
- **三只霸王龙优香** `TrexBossA/B/C`（`scenes/trex_yuuka_boss.tscn`），
  补了骨骼动画 + **五段攻击**（`e760ae4`）。
- 楼板开井口 + 招牌蓝调亮（`ed0299d`）；清闪面、坡道接顺、终点加台阶（`938fbc4`）。
- 东门 4 栋解构小楼与蒙德里安厅室内陈设已撤（`50ee31a`）；
  解构街区收拢到东门口 **43 × 41 m** 内（`0fc8b09`）。

## 12.2 校园 GGS：进大厅真释放

- 数据：`campus_ggs.bin` **1,475,478,480 B（≈1406 MB）/ 6,144,827 点**。
- 大厅 AABB（`hide_inside_aabb`）`P(-17,-3,-11) S(33,19,25)`，即 `z > 14` 属室外。
- **进**：在 AABB 内累计 **0.3 s** → 停光栅器、`quad.queue_free()`、
  `RenderingServer.call_on_render_thread(ctx.free)` 真释放 RID。
- **出**：门外累计 **0.25 s** → 重建 bundle，bin **分帧** `pump_load` 上传（不卡黑屏）。
- 实测（1280 × 720 离屏，`--splat=off` 起跑）：

  ```
  室内 释放后 rasterizer=<null> quad=<null>  VRAM=190.4 MiB  FPS=165.0
  出门重建完成 6,144,827 点            VRAM=4975.5 MiB  FPS=67.0
  ```

- ⚠️ `SplatScene` 自带的 `hide_inside_aabb` **只隐藏节点、不释放显存**；
  真释放只有上面这条路径（commit `a7ec536`）。

## 12.3 F3 性能浮层

- `scripts/game.gd`，`PERF_KEY := KEY_F3`，默认关闭（commit `140f966`）。
- 显示：FPS、最近 **120 帧**的 p50 / p99 / max 帧间隔、draw call、图元、显存、
  物体数、物理耗时、玩家坐标。
- 自身开销：**197.7 → 194.6 fps（−1.6%）**。
- ⚠️ **测量陷阱**：`Performance.TIME_PROCESS` 在本工程和真实帧率对不上
  （浮层报 29 ms，实测 194 fps）。**只信按真实帧间隔量出来的数。**
- ⚠️ 另两个坑：离屏窗口放在 `-4000,-4000` 会被系统当「遮挡」节流
  （同机位复跑能得 7 fps 和 145 fps 两个数）；把玩家瞬移进几何体会让物理耗时
  飙到 100 ms（穿透解算是假象）。

## 12.4 部室「窗 + 储物柜」那一角掉帧

- 根因不是那一角本身，是**门口把整片室外场地框进了视野**。
- 真凶：609 屋顶 **149 颗 9950X3D**，单颗 12,386 面 × 149 = **1,845,514 面**，
  每帧全过一遍顶点。
- 修法（`fb6abf8`）：加 **22 m 可见距离** + **关投影**。同机位 A/B 两轮一致：

  | 版本 | fps | 图元 |
  |---|---|---|
  | 修前 | 131.4 | 214.4 万 |
  | 修后 | **144.1** | **35.5 万** |

  5 m 近处图元数不变（拾取范围 3.2 m 不受影响）。
- 已排除：部室本体只有 **31 个材质面 / 21,892 面**（一个 MeshInstance，不是 draw call 爆炸）；
  阴影级联 60 → 30 m 只换回 1.1 帧（噪声内）。
- 遗留：阴影 pass 仍占该机位约 **46% 的 draw call**（1517 → 关阴影 817）；全关值 +19%
  （163.7 → 194.8 fps），代价是画面，**未做**。

## 12.5 贴脸补光只照角色

- `FaceFill`（`3b9ffb4`）：Player 下一盏 **0.32 能量 / 2.2 m / 无阴影**的 OmniLight。
- 问题：它把墙也照亮，于是**墙上有一团跟着人走的光斑**。
- 修法（`6998d1d`）：玩家 `Arisu` + `Weapon` 子树里所有 `MeshInstance3D` 设为
  **`layers = 1 | 2`**，`FaceFill.light_cull_mask` 只留**第 2 层**。
  太阳和屋内灯默认照所有层，所以**角色受光完全不变**，墙（第 1 层）不再被这盏灯照到。
- 全工程此前**没有任何 `layers` / `cull_mask` 用法**（`addons/` 之外），第 2 层是空着的。
- **不吃帧**：同机位交替开关，开 171.4 / 关 163.0 fps（关掉那轮反而更慢 ⇒ 噪声），
  draw call 1540 vs 1539 完全一样。
- 验证图：`_log/facefill_before.png`（有光斑）／`_log/facefill_after.png`（干净）。

## 12.6 商店、配置单与配音

- 店名 `sign_text := "柴关电脑城"`（`scripts/shop.gd`）；原来的冰箱改成 `PcCase` / `PcCaseGlass`。
- 两张**可悬停**配置单放大到 **1188 × 720**，底板按「图片 + 配文」收紧，
  **九行都有独立零件图**、不再共用或空悬停；两张单子底图不同。
- 配置单弹出时**放开鼠标**，关掉后收回。
- 配音（`583ab14`）：芹香 / 小桃 / 爱丽丝，文件在 `story/voice/shop/`；
  爱丽丝前半句改用视频原声「邦邦咔邦」（`caf99b3`）；芹香配音改用傲娇参考（`4a92710`）。
- 成交同步扣期货 `bank_yuan` 与 HUD（`fa0511a`）。

## 12.7 房间、碰撞与设备展示

- **部室**：27 个盒碰撞、材质改哑光、室内灯不再投影（`7bb5fbb`）；
  招牌换回**真像素字**（Fusion Pixel 12px 五字子集，`e47aa8c`）。
- **开发部**：碰撞换成**凹面三角网格**（`08fabba`）；防卡角 + 手持机屏幕抬 1 mm（`3398055`）。
- **电竞房** `scenes/esports_room.tscn`：东墙 4 个主力位、北墙凯伊 1 桌、
  南墙 8 卡 9995WX 开放架，世界坐标 `(52, 0.01, 13)`。**布局归用户，不要动。**
- **画室 609 桌前家具**：`ArtDesk` / `ArtChairA` / `ArtChairB` 三个 `CollisionShape3D`
  写在 `scenes/game.tscn` 的 `Room609/RoomCollision` 下，由
  `game.gd::_check_room_furniture()` 校验节点存在（**只在编辑器里看得见、好微调**）。
  > ⚠️ 这三个盒子的尺寸/位移是**用户在编辑器里手调过的**，覆盖了早先代码算出的值。
  > 改之前先问，别按代码里的默认值改回去。
- **壁挂主机**：白色机箱 2.6× 挂南墙，内装 8 × 5090；显示器最终是**双屏独立托板**
  （2 × 2 四屏版本已被回滚）。

## 12.8 已知未解决

| 问题 | 现状 |
|---|---|
| **眉毛多重表情叠加** | 三版图层判据全部误判（把左右眉当成上下两层，删掉一半三角形），**已全部回退**。`FaceFix.simplify_brows()` 保留但**不调用**，等新判据 |
| **准星右下多像素** | 只查了一半。怀疑 `dot_px` 取奇数导致 Dot 矩形偏半像素，未证实 |
| `campus_buildings.tscn` | 工作区显示「已删除（−3819 行）」，未提交，删除意图**未确认** |
| 探针脚本进导出包 | `export_presets.cfg` 是 `export_filter="all_resources"` + `exclude_filter=""`，414 个探针脚本会一起打进 pck；运行时零成本，只是白占体积 |

## 12.9 关于 `scripts/_*.gd` 这 414 个探针脚本

**对游玩没有帧率影响**，证据：

- 全部 414 个（1.93 MB / 53,578 行）**没有一个带 `class_name`**，不会被全局注册。
- GDScript 是**加载才编译**；它们没被任何 `scenes/*.tscn` 引用，游戏跑起来就永远不加载。
- 唯一的运行时接触点是 `project.godot` 的 `[autoload]` 里三个：

  | autoload | 脚本 | 不设环境变量时的行为 |
  |---|---|---|
  | `CaptureTool` | `_capture.gd` | `_ready()` 第一行读 `ARISU_CAPTURE`，不是 `1` 就 `return` |
  | `PoseShots` | `_pose_shots.gd` | 同上，看 `ARISU_POSE` |
  | `PlayShots` | `_play_shots.gd` | 同上，看 `ARISU_PLAY` |

  即 3 个空 Node + 3 次字符串比较，其余什么都不做。

**真实代价**在另外两处，都不影响玩家：

1. **导出包体积**：见 §12.8 最后一行，加个 `exclude_filter="scripts/_*"` 就干净了。
2. **编辑器扫描**：Godot 要为全部 488 个 `.gd` 维护 `.uid`（共 546 个 `.uid` 文件）
   和脚本缓存，`--import` 和首次打开会慢一点。

为什么探针是游戏代码的两倍（53,578 行 vs 26,369 行）——因为这个工程的规矩是
**改任何观感/手感/性能问题，先写出能打印数字的探针**，改完再用探针证明。
一条探针通常只用一次，但它是「不靠猜」的唯一手段，所以留着。

## 12.10 场景为什么有 34 个

34 个里**真正独立的内容场景只有 20 个**，多出来的是三条重复来源：

1. **「空壳 + 烘焙」配对（4 对 = 8 个文件）**

   | 空壳（只挂脚本，~200 B） | 烘焙产物（几何，由 `_bake_*.gd` 生成） |
   |---|---|
   | `shop.tscn` (169 B) | `shop_baked.tscn` (37,821 B) |
   | `mondrian_house.tscn` (215 B) | `mondrian_house_baked.tscn` (48,290 B) |
   | `constructivist_hall.tscn` (216 B) | `constructivist_hall_baked.tscn` (22,736 B) |
   | `mondrian_hall_interior.tscn` (194 B) | `mondrian_hall_interior_baked.tscn` (126,700 B) |

   这是「脚本 `build()` 建几何 → 烤成场景 → 编辑器里可见可调」的产物，不是浪费。

2. **没人引用的 4 个**：`campus_chunks.tscn`（3×3 分块原型，**未接线**）、
   `pc_5090_rig.tscn`、`constructivist_hall.tscn`、`mondrian_hall_interior.tscn`
   （后两个是第 1 条里的空壳，实际用的是 `_baked` 版本）。

3. **单件也占一个场景**：`ryzen_9950x3d.tscn` (184 B) 只有一个 CPU 模型，
   被 `room609_cpus.tscn` 复用。

按体积看，34 个 `.tscn` 合计 **1,301,715 B（1.24 MiB）**，其中最大的 5 个
合计 **1,009,080 B（0.96 MiB）**，占 **77.5%**：
`campus_collision_fine` (582,335 B)、`mondrian_hall_interior_baked` (126,700 B)、
`parkour` (120,901 B)、`esports_room` (116,220 B)、`campus_deconstruct` (62,924 B)。
全是**烘焙出来的静态几何**，不是逻辑复杂度——所以「场景多」和「工程重」不是一回事，
真正重的是 `splatdata/`（359 MB）和 `models/`（169 MB）。

# 十三、2026-11-07 → 11-09 的变更记录

> 这两天共 **56 笔提交**（11-07 19:43 → 11-08 19:49），是这个工程最密的一段。
> 体例同 §12：**带提交哈希**；能复测的写实测数字，只凭提交说明的会标「未复测」。

## 13.1 ⚠️ 三个「几何改了、约束没跟着验」的坑

这一段是本轮最该被记住的东西：**三个 bug 是同一个病**，都来自
`6461e02`（11-07 的「快照 scenes：收进场景改动」）—— 那笔提交的说明里自己写着
「本喵未逐项复核，也没有跑这个项目的自测」。

### 13.1.1 画室609「墙没了」（`c0ffeab`）

用户：「为什么墙没了」。

- 病根：`Room609/RoomCollision` 的 **5 面墙**碰撞盒被同时改了高度和中心：

  | | 高度 | 中心 y | 跨度 |
  |---|---|---|---|
  | 该有的 | 8.2994 | 1.5 | **−2.65 ~ +5.65** |
  | 坏掉的 | 3.2494 | −1.0247 | **−2.65 ~ +0.60** |

  底面 −2.649 一动没动，只砍了 5.05 m 的高度 —— 正是编辑器里
  「抓住顶面往下拖、底面保持不动」的效果。于是站在地板上的人**上半身前面没有墙**。

- 为什么「看起来是墙没了」：`RoomProxy`（门外那套代理网格）是**照碰撞盒原样复制**的
  （`game.gd::_build_room_proxy()`，注释就写着「碰撞在哪儿，看起来的墙就在哪儿」）。
  碰撞压扁 → 米色墙只剩一道矮沿。
- 为什么门和屋顶还好好的：它们的 Y 另有来源（门板 0~2.6、门楣 2.6~5.65、
  屋顶板 `ArtChairA` 5.33~5.80），不吃那个被改的数 —— 所以画面是
  「一扇门挂在半空、黑板浮在顶上、墙没了」。
- 修：碰撞盒 + 代理网格各自 5 处回到 `8.2994 / 1.5`。
- 验证：`_probe_room609_walls.gd`（几何对账）、`_probe_room609_rays.gd`
  （四壁 × 5 个高度 = **20 条射线全命中**，门洞 y=1.0 可通行，实墙段 y=4.0 被挡住 5.05 m）、
  `_probe_room_swap_shot.gd`（门内外切换与出图）。

### 13.1.2 电脑城「地板没有碰撞，陷进去了」（`be078e8`）

用户：「电脑城的地板怎么没有碰撞,陷进去了」。**是两个独立的毛病**：

① **后半截地板是空的**（会掉下去）

    屋壳（Sketchfab「Shop」GLB，×2.0763）内部   z −23.70 ~ −12.50
    Deck 地砖                                    z −20.00 ~  20.00
    → 商店后 3.70 m 画着地板、踩上去是空的

  射线实测：z −21.1 / −23.1 两排共 **14 格全部打空**。

② **人比看得见的地板低 19.2 cm**（才是「陷」）

    屋壳地板网格 `Rectangle009__0`（白地台）顶面   y = 0.192
    墙 `PLASTIK_W` 起始高度                      y = 0.192（模型自洽）
    碰撞面（Deck 顶面）                           y = 0.000

- 修：① 新增 `InteriorFloor`（`StaticBody3D`，**无网格**）+
  `BoxShape3D 13.6 × 0.5 × 11.0`，顶面 y=0，比屋壳内沿四周多塞 0.2 m；
  ② `Shell` 节点整体下移 **0.172 m**，让白地台顶面落到 **y = 0.020**。
- ⚠️ 那 0.02 是 `TUCK`：白地台要是正好压在 Deck 地砖顶面（同为 y=0），
  两块同高面会 z-fighting。
- ⚠️ **没有**反过来「把碰撞抬到 0.192」：那样门口是个 19 cm 台阶，
  `CharacterBody3D` 不自动上台阶，**人就进不了店**。
- ⚠️ `InteriorFloor` 故意挂在**独立**的 `StaticBody3D` 下、不进 `Body` ——
  `_probe_shop.gd` 那条「每个箱体网格都有同尺寸同位置的碰撞盒」是按 `Body`
  子节点一一配对的，塞进去会把判据搅乱。
- 验证：`_probe_shop_floor.gd`（42 格射线 **0 洞**，命中 Deck 28 + InteriorFloor 14）。

### 13.1.3 终点红垫「上不去」：**不是台阶，是头顶**（未修，待定方案）

用户：「这里上不去」（蒙德里安三层那块「终点 踩上去通关」的红垫）。

- 五级台阶本身**走得上也跳得上**（`_probe_mondrian_goal_climb.gd`：
  只按前进 600 帧从 9.201 走到 11.200；连跳也到 11.25）。
- 真凶是**净空**（`_probe_mondrian_goal_headroom.gd`，玩家总高 **2.10 m**）：

  | 落脚面 | 站立面 y | 天花板 y | 净空 |
  |---|---|---|---|
  | `GoalLedge`（红垫） | 11.300 | 12.750 | **1.45 m** ✘ |
  | `GoalStep4` | 11.200 | 12.750 | **1.55 m** ✘ |
  | `GoalStep2` | 10.400 | 12.750 | 2.35 m ✔ |
  | `PlatformB` | 10.300 | 12.750 | 2.45 m ✔ |

  人爬到第 4 级**头就顶住三层顶板**（`F5` 在 y=13.0、厚 0.25 → 底面 12.75）。
- ⚠️ 这跟 2026-11-02 那次「红终点卡住了上不去」是**同一个症状**，
  当时只补了台阶、没看天花板，所以其实一直没修好 —— 台阶把人送到了撞头的高度。
- 三条候选（**都还没做，属关卡设计决定**）：局部抬高/开天窗、把红垫+台阶整体降
  0.7 m、或改成「碰到就算」的判定。

### 13.1.4 这一节的教训

三处都是**几何被改了、约束没跟着验**。§12.9 说「改任何问题先写探针」，
这两天补的三课是：

1. **碰撞与外观是两份数据，必须一起验**（13.1.1 / 13.1.2①）；
2. **「看得见的面」和「站得住的面」是两个高度**，差几厘米就是「陷进去」（13.1.2②）；
3. **能站上去 = 台阶够 + 头顶够**，只验台阶会漏（13.1.3）。

## 13.2 坐火箭往返（`7454a40` / `8890b17` / `a016cc3` / `32918a9`）

- **信号塔换成火箭**（`7454a40`）：`Island/Props/Tower` 整个删掉，它站的那一格
  （岛上局部 `(-4,0,5)` = 世界 `(-594.95, 8.0, -4.5)`）归火箭 ——
  也就是传送台**正上方**，所以 `ISLAND_SPOT_OFFSET` 从 `(0,0,−5)` 改成 `(0,0,0)`。
  那段 `−5` 原来是为了让开信号塔（42 m 箭体半径 1.5 m，z 必须退到 −8 以外才不相交）。
  牢笼同步加高加大，罩住火箭。
- **跑道口那枚通关后才显形**（`8890b17`）：跑酷自检 339 通过 / 4 失败，
  与改动前基线完全一致。
- **骑乘时滚轮能缩放**（`a016cc3`）。
- **下机点改成「站在火箭旁边」**（`32918a9`）：

      `_start_ride()` 的 exit 原来是 `shed + (0, 0.1, 0.6)` = 结算屋**里面**
      —— 那是「瞬移时代」的落点（当年传送门直接把人瞬移进屋，好让
      `SettlementPad` 自动结算）。换成火箭后两者分家了：
      箭体停在传送台 z = −4.5，结算屋在 z = −13.5，**差 9 m**，
      于是「人进了屋、火箭在外面」。

  新 `_island_exit_point()` = 停机位 **+X 2.6 m**，四个约束都量过：
  箭体半径 1.5 m + 胶囊 0.3 m 还剩 1.1 m；传送台台面 3×3 和 Trigger 2.8 m
  都在落点外面（**不会一落地就被送回平台**）；岛面 16×16 四面有余量；
  直走结算屋不经过传送台。
- 自检 `_verify_rocket.gd`：**45 通过 / 0 失败**（原 32 项 + 4 条新判据）。
  旧断言「人落在结算屋出舱点 / 人离结算屋 < 2 m」已改成「人离屋子中心 > 3 m」——
  ⚠️ 否则那条断言会**站在 bug 那一边**，下次谁改回去都不报警。
- 兜底：火箭造不出来时仍直接瞬移进屋，那条路径保留原样。

## 13.3 泼溅显存：切场景当帧还、出门就放（`ec8568b` / `b2bab70` / `2a9f0c1` / `02dfe4b`）

- **切场景把上一场景的 GPU 缓冲当帧还掉**（`ec8568b`）：实测缓冲
  **1289 → 25 MiB**，校园重建正常、退出无 ERROR。两条根因：
  ① GDGS Compute 管理器挂在 `root` 下、跨场景常驻，`cleanup_all()` 只丢 `context`
  引用，RID 攒在 `deletion_queue` 里等 GC；② GGS 校园光栅器同理。
  修法是把「还 RID」和「丢引用」拆开（`release_all()` / `release_gpu_now()` /
  `purge_gpu()` / `forget_all()` / `request_rearm()`），只在
  「旧场景已 free、新场景还没 `load()`」的空档调。
- **跨出 609 门框就释放显存，进门自动重载**（`b2bab70`）。
- **609 判据加高度窗口**（`2a9f0c1`）：站屋顶上不再误加载。
- **修房间判据的旋转盒误差**（`02dfe4b`）：真正「跨进门槛才加载」。

## 13.4 ⚠️ 「整屏白」：椭球过大，不是显存不够（`4c6239a`）

用户：「第二场景高斯泼溅,一开始是正常的,突然变成这样子白屏」。

- 白帧实测（本喵量的）：中间区域 190 万像素里 **99.974% 是同一个值
  RGB(255,255,255)**，均值 255.0、标准差 <2、整张图只有 34 种颜色
  —— 是**整帧饱和**，不是「看见天空」，也不是遮罩（切场景那层遮罩是**黑**的、
  `layer=128` 会把 HUD 一起盖住）。
- 真凶（`4c6239a` 查明）：**泼溅的协方差（椭球）尺度过大** —— 1.0 时椭球巨大到
  铺满整屏，于是画面全白。修法是加一个协方差缩放旋钮，**校园默认 0.1**。
  ⚠️ 提交说明里写着「数据侧已排掉，**逐点钳制待做**」—— 还没做完。
- ⚠️ **本喵一度误判成「显存不够 → 缓冲坏数据 → Inf → 白」**：那是猜的。
  之所以复现不了，是因为复测时（15:45~16:35）`4c6239a`（15:57）之前的修复
  已经在树上了。教训：**报「最可能的原因」时要说清楚是推断而不是测量**。
- 顺带留下两条排除记录（`c0fffca` 的探针）：
  `_probe_campus_white.gd` 显示三档 `debug_layer` 平均色 (0.62,0.61,0.70)、
  近白占比 0.3%（校园数据本身正常）；`_probe_campus_toggle.gd` 楼内↔楼外
  来回穿 8 次、16 次采样亮度稳定 196.7（显示开关不是元凶）。
- ⚠️ 有一个坑值得记：`campus_ggs` 只有在玩家 **`z < −74`** 时才把 quad 显示出来，
  同时 `hide_inside_aabb` 在楼内会整块藏掉校园。**探针把玩家放在大厅附近走，
  校园压根没上屏**（显存只有 481 MiB）—— 负结果要能解释「是不是根本没测到」。

## 13.5 机甲 / 巡航者（11-07 → 11-08，共 20 余笔）

按提交说明汇总（**本喵未复测**，只列主干，细节看 `git log`）：

- **武器**：机枪 → **激光大炮**（瞬时青蓝三层光束 + 激光音效）；射速 ×3、
  单发伤害不变（`_probe_carrier_dps` 13/13，DPS 468 → 1321）。
- **能量条**：飞行攒能量（口径从「水平距离」改成**三维空间位移**，贴墙被挡不白算），
  上限 5、按 R 各 5 秒独立计时、攻速 = 1 + 条数；巡航者模式（T 关武器飞更快）。
- **飞行**：机身俯仰接上（悬停 −7.31° 仰头 → +1.91° 平视；加力 +9.63° 前倾）；
  朝向偏航 180 → 0（人不再倒着走）；巡航 11 / 加力 19 m/s；
  「飞行仰视」用闭环把头掰平（实测 `Move_Ing` 把脸抬了 46°，修后悬停脸仰角 +0.11°）。
- **特效**：双肩炮开火（炮口蓝焰 + 后坐 + 曳光）、焰网格改自建喷焰形
  （根粗尾钝）+ 三层亮度分层 + 焰柱摆动。
- **动作**：从本体 glb 借 18 条战斗/受击/必杀动作。
- **解锁**：不再跨启动保留，每次开游戏都是全新一局。

## 13.6 开发者模式与场景（`6a35d61` / `173db37` 等）

- **开发者模式**（`6a35d61`）：`F3` 开关性能浮层、`F4` 下一场景、`F5` 秒杀 bosses、
  `F6` 五倍速（`_verify_dev_keys` 16/16）。
- **商店室外平台拆成独立场景 `ShopDeck`**（`173db37`），电竞房暂时打开。
- **电竞房门控收窄**（`0c347c1`）：开发部与东侧地面常驻，只有电竞房要买。
- **回程门 HUD 提示**（`d426521`）：走近回程门时提示「按 F 返回第一场景」
  —— 门上浮空字是 2026-11-02 要求关掉的，结果玩家找不到门。

## 13.7 电竞房（11-07 换壳 + 演出）

- **换新 GLB + 成交后天降落地演出**（`f8e5770`）：旧的程序化房间
  （4 主力位 + 凯伊桌 + 8 卡 9995WX 开放架 + 5090 工作站）整体下线，
  场景现在**只剩一个 GLB**（`models/esports_room/esports_room.glb`，
  217 MB FBX / 759 万面 → 59 个材质桶 / 105 万面 / 47 MB）。
- **落地演出**（`9e6bdda` / `7fafd25` / `349490e`）：灰尘满屏、落地重震 + 白闪 +
  时间冻结、下落拖尾，压到 5.6 s；修「房子上下反了」（相机不再用 `look_at`，
  手动正交化 `basis`）；落点/朝向一律读场景 transform，方便在编辑器里摆位。
- **减面后重算法线**（`d1fb0e8`）：修好窗帘「碎成一条条」（A/B 对照确认，面数不增）。

## 13.8 这两天新增的探针

按 §12.9 的规矩留档（都只挂 `_` 前缀、无 `class_name`、不进任何场景）：

| 探针 | 管什么 |
|---|---|
| `_probe_which_room.gd` | 用 HUD 上的玩家坐标反查「我到底站在哪间房」 |
| `_probe_room609_walls.gd` | 609 墙体碰撞盒 vs 代理网格的 Y 对账 |
| `_probe_room609_rays.gd` | 609 四壁在各高度是否真的挡人（门洞要通） |
| `_probe_shop_floor.gd` | 电脑城内部网格射线：哪一格没地板、地板顶面多高 |
| `_probe_mondrian_goal_climb.gd` | 终点台阶**走/跳两种走法**能不能上去 |
| `_probe_mondrian_goal_headroom.gd` | 每个落脚面的头顶净空 vs 玩家 2.10 m |
| `_probe_white_screen.gd` | 白屏看门狗：每秒采样帧亮度 + 显存，变白就存图 |
| `_probe_campus_toggle.gd` | 楼内↔楼外来回穿，看会不会白 |

## 13.9 已知未解决（11-08 收盘）

| 问题 | 现状 |
|---|---|
| **终点红垫站不下人** | 头顶净空 1.45 m < 玩家 2.10 m（§13.1.3），三条候选方案待选 |
| **泼溅椭球逐点钳制** | `4c6239a` 只加了全局缩放旋钮（校园 0.1），逐点钳制**待做** |
| **`_verify_room.gd` 7 条陈旧断言** | 该测试最后改动 2026-10-18，而家具碰撞盒 2026-10-26 才进 `game.tscn`（于是 `boxes.size()` 从 5 变 8、并集矩形被 `ArtChairA` 撑大 0.15 m），`crop_max_scale` / `EXPECT_POINTS` 也在 11-03 后再没对齐 |
| **`_probe_shop.gd` 2 条陈旧断言** | 「商店长 = 2 × 小屋长」量不到初始小屋外墙（烘焙路径读到 0.00 m）；「地板尽头之外是虚空」在 x=41.5 命中了后加的 `LotEast` |
| **`IslandSign` 文字过期** | 牌子上还写着「信号塔 / 跑酷终点」，可塔早在 `7454a40` 就删了、那格现在是火箭 |
| **保存 `game.tscn` 报「文件正被使用」** | 不是权限问题：`--scene res://scenes/game.tscn` 那个**运行中的游戏进程**持有文件（允许别人读写但不允许原子替换）。先停止运行再保存 |
| 眉毛多重表情叠加 / 准星右下多像素 / `campus_buildings.tscn` 删除意图 / 探针进导出包 | 见 §12.8，均未动 |

## 13.10 ⚠️ 给多会话协作的两条教训

1. **「快照」提交是这个仓库最大的风险源**。`6461e02` 一笔把多个会话积压的
   `scenes/` 改动一次性收进历史，说明里也诚实写了「未逐项复核」——
   结果 §§13.1.1 / 13.1.2 两个 bug 都出自它。**要么逐项验，要么别合**。
2. **探针要能解释「负结果」**。§13.4 那次「复现不了」如果只看数字会得出
   「没有 bug」的结论，实际是**探针根本没让校园上屏**。
   写探针时顺手打印「被测对象当前可见/加载状态」，比多跑三轮管用。

## 13.11 COST（费用）系统 + BA 风格的费用条（`7471721` / `d9045ce`）

### 13.11.1 规则：上限 10、开局 0、每秒回 1、只有爱丽丝花

数值和规则全在 `scripts/cost_gauge.gd`（`extends RefCounted` + 全静态，走 `preload`
而不是 autoload —— 和 `BankCard` / `MechState` / `SceneFlow` / `GameSettings` 一个口径，
不动 `project.godot`）。走时间的是 `hud.gd::_process()` 每帧调 `tick(delta)`。

| 项 | 值 | 出处 |
|---|---|---|
| 上限 | **10** | 用户 2026-11-09 原话「上限10」 |
| 开局 | **0** | 用户原话「0」 |
| 回复速度 | **每秒 1 点** | 用户原话「固定1秒回一」 |
| 谁能花 | **只有爱丽丝** | 用户原话「只爱丽丝」（同伴不放 EX） |
| 爱丽丝 EX 消耗 | **6** | ⚠️ **wiki 查证值**，见 §13.11.2 |

⚠️ 顺带一个正确行为：HUD 在暂停时也停（`process_mode` 默认继承），
所以对话 / 菜单暂停时 COST 不涨 —— 和原作一致。

### 13.11.2 ⚠️ 「每秒回 1」是**用户指定**的，不是原作实测值

本喵**没查到**原作的 COST 回复速度，所以 `cost_gauge.gd` 里把出处写清了：
查证那次 `bluearchive.wiki/wiki/Cost` 被 Cloudflare 403 挡住、Fandom 连不上。
**将来要改成原作值，只改 `PER_SECOND` 一行**，并同步改 `_verify_cost.gd` 的期望值。

但**爱丽丝 EX = COST 6 是查到的**：

- 出处：ブルアカ攻略wiki（Gamerch）<https://gamerch.com/bluearchive/178155>
- EX スキル「世界の 法則が 崩壊します！」**COST:6**、直線範囲 591% ATK、
  チャージ段階で ×1.5 / ×2（発射後リセット）
- 同页属性表 `コスト回復力 = 700`；**女仆爱丽丝那页也是 700**
  （<https://gamerch.com/bluearchive/750841>，她那边的 EX 是 COST:4）——
  ⇒ 这个属性**每个学生都一样**，是全局基准值。
  **「多带几个人 cost 回得快」是误解**，所以 `cost_gauge.gd` 不接任何「人数」参数。

### 13.11.3 费用条为什么是**自己画的**，不是搬原作贴图

用户问「costui 可以用蔚蓝档案的吗」。答案分两层：

1. **原图不行。**《蔚蓝档案》国服项目组《二创指引》「创作不被允许，禁止的事项」第 1 条：

   > 直接使用、描改、复制、局部改动、剪辑游戏原始素材，进行同人作品的创作或宣传

   同一份指引确实给了「非商业目的个人创作无需申报」的绿灯（本作正好符合），
   但**「不许直接用原始素材」这一条是硬的**；另外「涉及…电子游戏、电子软件」
   属于**需要提前申报**的事项。
2. **「照比例自己画」完全可行** —— 几何比例与配色是**规格**，不是素材。

于是 `scripts/cost_bar.gd` 是纯 `_draw()` 自绘、**一张贴图都不引用**
（`_verify_cost.gd` 里有一条直接读源码断言它没有 `load("res://assets…`）。

### 13.11.4 三层斜切条的比例是哪来的（不是估的）

出处：社区还原项目 **`ywhdzrb/BlueArchiveUI`**（C++/Qt，**代码部分 MIT**）
的 `src/ba_progress_bar.cpp`，它按官方 `Common_Bg_Raius5px` 量出：

| 规格 | 值 |
|---|---|
| 官方基准高 | **31 px**（`k = 实际高 / 31`） |
| 三层 | 外底白 → 内槽深蓝 `(0.19, 0.27, 0.40)` → 彩色填充 |
| 外底→内槽 | 左右各内缩 **4.5k**、上下各 **3.0k** |
| 内槽→填充 | 四边再各内缩 **3.5k** |
| 端部斜切 | **该层自己的高 × 0.42** |
| 转角圆角 | **该层自己的高 × 0.18** |

同项目的 `ba_style.h` 给了色板：`accent() = #4EC3F5`、
`progressFill = #C7F0FF → #96DCFA`、装饰黄 `#FFE433`、数值片底 `#252F41`。

⚠️ **「按各自高度取比例」是关键**：三层高度不同，用同一个**绝对像素值**会让三层斜边
**不平行** —— 出来是「填充是斜的、边框却是正的」。原作者的注释专门记了这个坑。

### 13.11.5 本喵自己加的两处（**不是**原作规格，别混淆）

1. **10 格刻度线**：原版那条是连续条、不分格。但 COST 就是 1~10 的整数，
   画上刻度才看得出「再攒 4 点能放 EX」。`show_ticks` 可关。
   ⚠️ 刻度的横向位置按 **`fore`（填充层）** 算、不按 `back`（内槽）——
   填充是按 `fore.size.x` 映射值域的，用同一个矩形第 i 格边界才和填充边缘严丝合缝；
   用 `back` 会整体偏最多一个 `FORE_PAD`。
2. **攒满换成装饰黄**：满了（≥ 上限）时填充换成 BA 的 `#FFE433`，表示「EX 可以放了」。
   原版没有这个反馈。

### 13.11.6 出图与自检

```bash
_tools/run_shot.sh  res://scripts/_probe_cost_ui.gd    # 出图（真窗口，屏幕外）
_tools/run_probe.sh res://scripts/_verify_cost.gd      # 自检
```

`_probe_cost_ui.gd` 出 6 张到 `_arisu_captures/_cost_ui/`：HUD 里 0 / 3 / 6 / 10 四张、
0~10 竖排一张、2 倍尺寸一张。`_verify_cost.gd` **45/45**
（第 4b 节把上面那张表里的几何常量逐个对上，改了比例就会红）。

## 13.12 全套 UI 换成 **BA（蔚蓝档案）皮肤**（`fe01c26`）

用户 2026-11-09：「把全套ui换 蔚蓝档案的」。

### 13.12.1 做法：**程序化皮肤，一张贴图都不用**

在 `scripts/ui_skin.gd` 的 `SKINS` 最前面加了一套 `"procedural": true` 的皮肤：
面板 / 按钮 / 名牌 / 数值片全部由 `StyleBoxFlat` 现画，**不引用任何图片**。

这么选有三层理由，不是偷懒：

1. **官方《二创指引》禁止直接用游戏原始素材**（§13.11.3），所以砸不进解包图；
2. 它**永远可用** —— 另外两套（Sprout / Kenney）是「素材放进来才启用」，
   克隆仓库的人拿到的是回退皮肤；BA 这套不依赖任何文件，谁拉下来都是长这样；
3. 换色、换圆角、换斜切量都只是改常量，不用重新导图。

配色与形状的出处（**规格，不是素材**）：社区还原项目 `ywhdzrb/BlueArchiveUI`
（代码 MIT）的 `ba_style.h`（BA 官方 UI 取色）与 `ba_progress_bar.cpp`
（官方 `Common_Bg_Raius5px` 量出的比例）。用到的色值都提成了 `BA_*` 常量：

| 常量 | 值 | 用在哪 |
|---|---|---|
| `BA_SKY` | `#77DEFF` | 按钮底色 |
| `BA_ACCENT` | `#4EC3F5` | 按钮描边 / 名牌 / 滑块填充 |
| `BA_DEEP` | `#003153` | 浅色面板上的正文、按钮上的字 |
| `BA_YELLOW` | `#FFE433` | 装饰黄（COST 攒满、标题线） |
| `BA_MUTED` | `#6B7F8D` | 次级文字 |
| `BA_TRACK` | `#DFE6EA` | 滑块槽 |
| `BA_EDGE` | `#A9C6E4` | 面板描边 |
| `BA_CHIP` | `#252F41` | 「数值片」深蓝黑底 |
| `story_bg` | `rgba(5,33,71,.88)` | **剧情对话框**（深藏蓝半透明，不是菜单的白板） |

**斜切**走 `StyleBoxFlat.skew`（实测 4.7 里它是 `Vector2`，数值是**相对高度的比例**，
不是像素）：`BA_BUTTON_SKEW = -0.22`。那个项目自己注释说「-16° 在小高度上算出来的
斜量会被圆角吃掉、看不清，所以按各层高度放大」——本喵照这个思路取的比例。

### 13.12.2 样式入口：一律「程序化给 BA 值、贴图皮肤回退」

这是这套皮肤能**不影响老皮肤**的关键。`ui_skin.gd` 新增（或改签名）的入口：

| 入口 | 程序化（BA） | 贴图皮肤 |
|---|---|---|
| `panel_style` | 白底 + 浅蓝描边 + 圆角 8 + 投影 | 原九宫格 |
| `story_panel_style` | 深藏蓝半透明 | 回退到 `panel_style` |
| `name_tag_style` | 斜切青蓝小牌、白字 | 回退到按钮 normal |
| `chip_style` | `#252F41` 圆角黑片 | 回退到 `panel_style` |
| `button_style` | 亮青斜切、三态 | `_texture_button_style`（原实现，改名保底） |
| `story_text` / `story_subtext` | 白色 / 淡蓝（压在深藏蓝上） | 回退到 `text` / `subtext` |
| `choice_dim` / `choice_dim_disabled` | **冷**灰蓝 | **暖**灰（原值） |
| `knob_texture` | 圆头（圆角 UI） | 直角小方块（像素风） |

`pick()` 改成「程序化皮肤不看文件、直接返回」，所以 BA 永远是默认皮肤。

### 13.12.3 改到了哪几个文件

- **`hud.gd` 一行没改** —— 它的面板本来就走 `panel_style`，自动跟着换。
- `settings_menu.gd`：面板换成新样式；**`_make_style()` 对程序化皮肤回退成平色板**；
  滑块 / 开关拿到 `flat_radius` 圆角与圆头抓手。
- `dialogue_box.gd`：剧情框换深藏蓝、说话人名牌换斜切青牌、正文走 `story_text`、
  选项压暗分冷/暖。

### 13.12.4 ⚠️ 两个踩到的坑（都已修）

1. **设置面板整块透明、字看不见**。`settings_menu.gd` 建面板时调的是
   `_make_style(_tex("panel.png"), …)`，而 BA 皮肤没有 `dir` ⇒ `_tex()` 拼出
   `res://panel.png` ⇒ `load()` 报 `Resource file not found` ⇒ 样式盒拿到空贴图。
   结果：深藏蓝的字压在**深藏蓝的遮罩**上，几乎全隐。
   **教训**：程序化皮肤一旦引入，所有「按贴图路径拿样式」的旧调用点都得挨个看一遍。
2. **BA 里未被选中的选项卡变成一坨「灌铅蓝」**。原因是 `_refresh_choices()` 用
   `modulate = Color(0.80, 0.78, 0.75)` 压暗 —— 那是**暖灰**，压在亮青（`#77DEFF`）上
   会整块偏浑褐。所以压暗色也必须跟着皮肤走（BA 用冷灰蓝 `0.82, 0.87, 0.94`）。

### 13.12.5 出图与验证

```bash
_tools/run_shot.sh res://scripts/_probe_ui_ba.gd    # 四张总览图
```

`_arisu_captures/_ui_ba/`：`01_gallery`（六种样式 + 三态按钮 + 量条）、
`02_dialogue`（对话框 + 选项）、`03_hud`（血量 / 弹药 / COST 条）、
`04_settings`（Esc 菜单）。

回归：`_verify_cost` **45/45**、`_verify_choice` **14/14**。
`_verify_credits` 有 6 项、`_verify_story` 有 1 项失败 —— **都是既有的**
（5 个 `models/_wip_*` 与 `esports_room` 缺署名条目、`--bosses=all`；
`game.tscn` 里没有名为 `Boss` 的节点），与本次无关。
⚠️ `_verify_settings` 第 6 节「渲图」在 `--headless` 下**会卡住**（要真窗口），
要跑它得用 `run_shot.sh`。

### 13.12.6 这版没做的

- **面板渐变**：BA 那块是 `#FFFFFF → #EDF3F9` 竖直微渐变，`StyleBoxFlat` 只吃平色。
  本喵选了平色白（差异肉眼几乎看不出），换来一张不用生成的贴图。
- **说话人分色**：那个项目有六种角色色（`roleColor()`），要分色得先有
  「说话人 → 角色」的表。现在统一用 accent 青蓝。
- **标题装饰**（斜切标题牌 + 黄色底划线）、滚动条、致谢面板的卡片化。

---

# 十四、2026-11-10 → 11-11

## 14.1 普通攻击的弹丸：三次改口径，最后落在「细圆柱激光子弹」

用户连着三天看实机、每次都给更准的一句话。**这不是反复无常，是本喵前两次都只改了
他字面上说的那一半**：

| 轮次 | 用户原话 | 本喵当时改了什么 | 漏了什么 |
|---|---|---|---|
| 11-10 | 「普通爱丽丝普通攻击不要出现那个圆球只要激光线就可以」 | 关掉**枪口**那颗球（`_muzzle_flash_beam()`） | 命中点还有**另一颗**球 |
| 11-11 上午 | （附截图，准星上一个柔和蓝球）「之前说爱丽丝普通攻击不要这个命中特效圆球」 | 关掉**命中点**那颗（`_spawn_beam_impact()`） | 那条**光柱**还在 |
| 11-11 下午 | 「这个光柱还是不好看，改成光点吧，就是发光子弹那种，现在不像激光机枪像激光炮，就是还是用以前的机枪，只不过改成了激光子弹」 | **光柱也不要了**，回到飞行弹丸 | —— |

三颗东西长这样，`weapon.gd` 里是三个不同的函数：

| 东西 | 谁建的 | 长什么样 |
|---|---|---|
| **枪口球** | `_muzzle_flash_beam()` | 半径 0.09 m 的加色球 + 一盏 OmniLight |
| **命中球** | `_spawn_beam_impact()` | 半径 0.18 m → 膨胀到 2.4 倍 + 一盏 range 4.5 / energy 5 的蓝灯 |
| **光柱** | `_spawn_beam()` | 五层同心圆柱 + 两端收尖，0.12 s 淡出 |

**教训**：用户说「不要那个球」时，先把它在代码里**定位到具体哪个函数**再动手。
枪口和命中点是两颗独立的球，只关一颗，画面上看起来就像「球跑到靶子上去了」；
而两颗都关掉之后剩下的那条光柱，又是一个**新的、他没点过名的东西**。

### 14.1.1 现在长这样：`_spawn_laser_bolt()`（定稿版，`3e65c99`）

普通状态的激光机枪**回到老那条飞行弹丸路径**（`_in_flight` + `_advance_tracers()`），
只把弹丸的网格/材质换掉。

**这一小节被改了三次**，因为用户三次看实机、每次把话说得更死：

| 轮次 | 用户原话 | 本喵做成了什么 | 问题 |
|---|---|---|---|
| ① | 「改成光点吧，就是发光子弹那种」 | `QuadMesh` 方片 + **径向**渐变 + **billboard** | 径向渐变天生是圆的、billboard 又永远正对镜头 ⇒ **就是个激光球** |
| ② | （附截图）「这不是球吗,我要子弹,激光子弹,不是激光球也不是激光炮」 | 沿弹道的 `CapsuleMesh` 光条，但只 **0.55 m** | 形状对了，可**几乎看不见** |
| ③ | 「再拉长,细圆柱」 | **`CylinderMesh`，2.40 m × 7 cm，不封盖** | 定稿 |

**定稿参数**（`weapon.gd` 文件头，别随手改）：

| 常量 | 值 | 为什么 |
|---|---|---|
| `BOLT_LEN` | **2.40 m** | 太短就看不见 —— 见下面那条"从背后看"的坑 |
| `BOLT_RADIUS` | **0.035 m**（7 cm 粗） | 高/半径 = 15.7 倍；再细就掉到 1 px 开始闪 |
| 网格 | `CylinderMesh`，12 面，rings 1，**两端不封盖** | 封盖的实心圆盘配加色会糊成两块亮斑 |
| 贴图 | `GradientTexture2D(FILL_LINEAR)` 沿长度 | 两端透明、中段近白；圆柱的硬切口被 alpha 吃掉 |
| billboard | **关闭** | ⚠️ 开了就回到"永远像个圆斑" |
| 混色 | `TRANSPARENCY_ALPHA`（不是加色） | 加色弹丸打在亮墙/天上会直接消失 |

**⭐ 一个反直觉的坑：子弹是"从背后看"的。**
玩家朝前开枪、相机在身后，弹道与视线几乎平行 —— 长条永远被**看成一端**，
再长的胶囊在屏幕上也可能只剩一个小白点。
所以第②轮"形状已经对了"却仍看不见，不是形状错，是**太短太细**。
长度必须按"透视严重压缩之后还能认出是条线"来定，而不是按"俯视看它多长"。

**另一个坑：`BOLT_LEN` 和网格高度是两件事。**
网格高度固定写 `TRACER_LEN`（0.55），世界长度靠 `scale.y` 拉
（`_advance_tracers()` 里 `scale.y = seg / TRACER_LEN`，稳态 seg = `BOLT_LEN`
⇒ 世界长 = 0.55 × (BOLT_LEN / 0.55) = `BOLT_LEN`，正好抵消）。
写成 `mesh.height = BOLT_LEN` 会变成 `BOLT_LEN² / TRACER_LEN`，长度翻倍错。

**机甲那条炮一点没动**：仍是 `use_beam()` → `_spawn_tracer()` → `_spawn_beam()`，
五层光柱 + 炮口闪光 + 命中爆闪全保留。用户否掉的是「普通攻击像炮」，
不是「炮像炮」。`_spawn_beam()` 的两个 `with_*` 开关留着当函数自身的参数
（当前没有调用方传 `false`），函数头注释里写清楚了。

**四条形状断言**（`_verify_laser_muzzle`，光数数量抓不到"又变回球了"这种退化）：

1. `billboard_mode == BILLBOARD_DISABLED`
2. 网格必须是 `CylinderMesh` 且 `height > radius × 4`（实测 15.7 倍）
3. **两端不封盖**（`cap_top`/`cap_bottom` 都 false）
4. 世界张量：沿弹道 > 垂直方向 × 2（实测 **11:1**）

⚠️ 写断言时注意：子弹是按**材质** (`_bolt_mat`) 归类的，**归类在网格类型之前**，
所以「子弹是圆柱」和「没有光柱（0 个圆柱）」**不冲突** —— 它不会同时被算进
机甲那 5 层光柱里。第一版没想清这点，差点把两条断言写成互斥。

### ⚠️ 14.1.2 `_fx_root` 其实是**场景树根**，不是特效容器

`weapon.gd`：`_fx_root = get_tree().root if get_tree() else self`

特效节点直接挂在**根 `Window`** 上（特效走世界坐标、换场景不跟着走）。于是：

1. 「遍历 `_fx_root` 数球」= **遍历整个关卡**。本喵写的 `_verify_laser_muzzle.gd`
   第一版就是这么数的：「光柱 ≥ 3 层」白送（场景里一堆 `CylinderMesh`）、
   「球 0 个」随时可能因为场上别的球翻车。**三条断言全是空壳。**
2. 更糟的是第一版的 `_clear_fx()`：**`queue_free()` 掉 `_fx_root` 的所有子节点 = 拆关卡**。
   它撞上第一个已释放的节点就崩了（`Cannot call method on a previously freed instance`）——
   也正因为它崩得早，才没真把场景清空。

改法是**差分**：开火前拍一次全树快照
（`root.find_children("*", "MeshInstance3D", true, false)`，`owned=false` 才收得到运行时
新建的节点），开火后拍一次，**新增的那些才是这次开火的特效**。
子弹用的是 `CylinderMesh`（和机甲光柱同一个网格类型！），所以**必须按材质**认它（`_bolt_mat`）

⚠️ 差分出来的节点**不要主动 `queue_free()`**：弹丸还挂在武器的 `_in_flight` 队列里，
外部释放它会让 `_advance_tracers()` 每帧刷一屏
`Trying to assign invalid previously freed instance`。
特效自己会过期（飞到头就回收、闪光靠 Tween 收），而下一轮差分只认新增节点，
残留的旧节点不会污染计数。顺手也把 `_advance_tracers()` 里那句
`var mi: MeshInstance3D = item[0]` 改成「**先 `is_instance_valid()` 再转换**」——
类型转换自己就会对已释放实例报错，原来那句 `is_instance_valid()` 根本轮不到。

### ⚠️ 14.1.3 自检要快得起来：`--splat=off`

同一条自检、同一台机器：

| 跑法 | 加载耗时 |
|---|---|
| headless 默认 | **14 分 43 秒** |
| 加 `-- --splat=off` | **4.0 秒** |

`SplatScene` 认这个参数（`splat_scene.gd:304`，本来就是给玩法自检准备的）。
**不看画面的自检一律带上它。** 顺便：headless 慢不等于卡死，
但也没必要白等 —— 本喵第一轮没带，白等十几分钟还一度怀疑是死循环。

### ⚠️ 14.1.4 出图探针：**先把 `window_mode` 改成 windowed**，否则窗口会弹回用户脸上

`OffscreenWindow.apply()`（取消最大化 + 挪到 -4000,-4000）在**关卡载入之前**是有效的，
但 `RenderEnv.apply_window_mode()` 会在关卡载入时照着
`GameSettings` 的 `window_mode`（**默认 `maximized`**，`project.godot` 里
`window/size/mode` 也是 2）**把窗口拉回屏幕内**。

2026-11-11 实测翻车：出图探针把窗口挪到屏幕外 → 载入 60 帧 → 窗口自己回到 `(0, 34)`
**最大化**，之后连试 3 次 `window_set_mode(WINDOWED)` 都压不住（读回来还是 (0,34)）。
那一轮的截图是 2560×1334，也就是说**用户屏幕上真的开了一个全屏窗口**。

修法（两次实测都干净通过，`is_safe()` = true、窗口 `(-4000,-4000)`、1600×900）：

```gdscript
const GameSettingsScript := preload("res://scripts/game_settings.gd")
var old_mode := String(GameSettingsScript.value("window_mode", "maximized"))
GameSettingsScript.set_value("window_mode", "windowed")   # 载入场景**之前**
... 载入、等 60 帧 ...
await _pin_window()                                       # 再钉一次并复查 is_safe()
```

`apply_window_mode()` 里对 "windowed" 只在 `changed` 时才 `_restore_window_rect()`
（它会把窗口摆到屏幕正中），所以设过 windowed 之后再钉位置就能稳住 ——
`_restore_window_rect()` 不会再被调用。

**另一条**：出图探针取数要在**打完那一帧**就取。上一版打完等 8 帧才读 `_in_flight`，
在最大化窗口（帧率更低、每帧飞得更远）下最后一颗弹丸都已经撞墙回收了，画面里一个光点都没有。

**还有一条**：`await RenderingServer.frame_post_draw` 在 `--headless` 下**永远不会来**。
`_verify_mag.gd` 第 1 节末尾就有一句（要存 `spawn_default.png`），所以它 headless 跑到那里
**直接卡死**（实测 213 行日志停在「开局角色面朝靶区」，`timeout 1800` 到点才被杀）。
同一类还有 `_verify_settings.gd` 第 6 节。**这类自检只能走 `run_shot.sh`**，
也就必然要面对上面那条 `window_mode` ——跑之前先把窗口模式改成 windowed。
（`_smoke_build.gd` 曾经也有一条「开火后光束数 > 0」的断言，11-11 改成
「`_in_flight` 有弹丸、`_beams` 为空」，而且**必须在 `shoot()` 当帧读**：260 m/s 的弹丸
等几帧就撞墙回收了，读出来是 0。现在 12/12。）

### 验证

`_verify_laser_muzzle.gd` **20/20**：

- **A0 阳性对照**：直接 `_muzzle_flash()`（自带一盏灯）→ 差分数得到球 1 / 灯 1。
  「数到 0」这种断言最容易假通过，所以先造一次确定有东西的，确认计数器本身是好的。
- **A1**（直接调 `_spawn_laser_bolt()`）：新增**光点 1 / 球 0 / 柱 0 / 灯 0**，
  且光点落在 a→b 这一段中间。
- **B**（真心开一枪走 `laser_gun` 路径）：新增**柱 0**（没有光柱 —— 用户否掉的就是它）、
  球 0、灯 0、**光点 1**，`_in_flight` 非空（确实走的老机枪路径）。
  ⚠️ 这一枪**打空了**（300 m 内没东西），所以「真实命中」那半靠 A1 的对照支撑。
- **C**（机甲）：新增**柱 18**（光柱还在）+ 球 6（炮口闪光保留）+ **光点 0**。

出图（`_probe_bolt_shot.gd`，把 `tracer_speed` 临时压到 6 m/s 才拍得到）：
`_arisu_captures/_bolt/01_bolts_full.png`、`02_bolts_zoom.png` ——
画室609 里三个光点排在弹道上（已飞 10.4 / 7.2 / 4.0 m，全程 12.1 m）。

## 14.2 跨场景记忆：`run_memory.gd`（新）

用户 2026-11-11 报了两件事，**根因是同一个**：

> 「为什么切换场景会重置 9950x3d 啊?火箭飞回来怎么飞不回去了?」

定的口径（用户原话）：

> 「记住，当且仅当重开游戏。全量重置除了高斯泼溅缓存以外的，这是小体量游戏」

### 14.2.1 9950X3D 为什么会"重置"

| 环节 | 事实 |
|---|---|
| 那 149 颗在哪 | 独立场景 `room609_cpus.tscn`，`game.gd::_spawn_room609_cpus()` 每次进 609 都 `instantiate()` 一份**新的** |
| "已捡走"记在哪 | 只记在节点自己的 `_taken`（`ryzen_9950x3d.gd`）—— 不落盘、无跨场景登记 |
| 换场景做了什么 | `SceneFlow.switch_scene()` → `change_scene_to_file()`：旧场景**整棵释放** |
| ⇒ 结果 | 下次进 609 又是满的 149 颗 |

**钱没丢**（`BankCard` 是全静态，进程内只一份），所以实际效果是
「每切一次场景刷 ¥685,251，钱还累加」—— 一条无限刷钱的路子。

修法：`scripts/run_memory.gd`，纯内存 `static`，**不落盘**：

- 换场景后记得（`change_scene_to_file()` 杀不掉 static）；
- 关掉游戏再开 → 全部空白（和 `BankCard` 每次启动清零同一口径）；
- **高斯泼溅缓存不归它管** —— 那是 `_cache/` 里的磁盘缓存，跨启动必须留着。

身份用**量化到 1 cm 的世界坐标**（`RunMemory.cpu_key()`），不是"第几颗"：

- 序号会随「在编辑器里删一颗 / 加一颗」整体错位，玩家会莫名少掉**没捡过的**；
- 坐标只认"这一颗"；在编辑器里挪过的位置算新的一颗（正中下怀：挪过 = 重新可捡）。

`ryzen_9950x3d.gd` 两处改动：

1. `_ready()` **在 `_build()` 之前**查 `RunMemory.cpu_taken(key)` → 直接 `queue_free()`。
   顺序很重要：单颗 12,386 面 × 149 颗，白建一遍既浪费，还会"模型闪一下又没了"。
2. `_take()` **先登记、再发钱**。反过来的话中途报错就会变成
   「钱到手了、下次进 609 它还在」这种最烦人的组合。

### 14.2.2 火箭"飞不回去"的根因

程序里原本**只有两个上箭触发点**：

| 触发点 | 位置 | 作用 |
|---|---|---|
| `FinishPortal` | 跑道口 `Launch + 4.5 m` 那一格 | 去程 |
| `ReturnPad` | 岛上 | 回程（顺便 `reset_run()`）|

两个坑叠在一起：

1. **`FinishPortal` 只在"这一局跑酷通关"那一刻才立起来**（`_on_run_finished()`），
   而跑酷场景一重载就没了 ⇒ 换个场景回来，跑道口只剩一枚**看得见但上不去**的火箭。
   ⇒ 修法：`_on_run_finished()` 里 `RunMemory.set_parkour_done(true)`，
   `_ready()` 里若已通关过就**直接把火箭点亮 + 把门立起来**。
2. 就算门在，回的落点 `return_target` **就在门里那一格**；人一落地已经站在门中，
   `Area3D.body_entered` **不会再响第二次**，而且返程时 `_portal_cooldown = 2.0`
   还没走完 —— 看起来就是「火箭回来了、却上不去」。
   ⇒ 修法：补一条**「按 F 上箭」**（`BOARD_RADIUS = 9 m`，和 9950X3D 拾取同一套说法）。
   门那个"踩上去就走"的触发**保持原样没动**（`_verify_rocket` 还盯着它）。

⚠️ 自检踩到的坑（值得记）：验「上箭提示」时**不能把人放在门里**——
一 `add_child` 就 `body_entered`，整趟直接发走，`_riding = true`，提示当然挂不上
（第一版日志里就打着「传送门 → 坐火箭去结算屋」）。要放到门**旁边**
（`home + (3, 1, 0)`，约 3.1 m），那才是玩家真实的处境。

### 验证

`_verify_run_memory.gd` **13/13**：

- ① 捡一颗 → **重新实例化**一份 `room609_cpus.tscn`（等价换场景）：149 → 148，
  且被收走那颗按坐标查是 0 颗；连捡两颗 → 147。
- ② `wipe()`（等价重开游戏）：整批回到 149，两颗登记都清掉。
- ③ `parkour_done` 跨实例有效：新实例化的 `parkour.tscn` 里
  `_home_rocket_revealed = true`、`FinishPortal` 直接就在；站到火箭旁挂出提示，
  按 F 真的 `_riding = true`。

### 14.2.3 「捡起一个就删掉一个」——本来就是，而且量过
用户追问：「单次游戏149捡起一个就删掉一个可以吗,减轻性能开销」。

**是现行行为**：`_take()` 里 `queue_free()`，那一颗当帧就没了，之后不渲染、
不进物理、不参与遍历。`run_memory` 只是把这条从「只有单次游戏内有效」变成「跨场景也有效」。

`_probe_cpu_pickup_cost.gd`（进 609 那一下的账）：

| 进 609 时 | 实例化+就位 | 活着 | MeshInstance3D |
|---|---|---|---|
| 一颗没捡（149） | **476 ms** | 149 | **596** |
| 只剩 1 颗 | **18 ms** | 1 | 4 |
| 全捡完 | **7 ms** | 0 | **0** |

`_probe_cpu_frame_cost.gd`（持续开销，玩家离 200 m、根本没在捡，差分法扣掉引擎底噪）：

| | 每物理帧 |
|---|---|
| 149 颗在场上 | 16679.1 μs |
| 一颗都没有 | 16658.5 μs |
| **⇒ CPU 脚本本身** | **20.6 μs（149 颗合计）** |

**结论：每帧侧不用改。** 20.6 μs 是 16.7 ms 一帧的 **0.12%**，在噪声里。
（本喵本来怀疑 `_physics_process` 里那句 `_futures()`）
（`get_first_node_in_group` 放在距离判断**之前**、等于 149 颗每帧各查一次场景树）
（——量完发现代价只有 0.14 μs/颗，不值得为此动代码。）

真正花时间的只有**第一次进 609 那 476 ms / 596 个网格**（149 × 12,386 面的建模型）。
要再降只有一条路：**只给 25 m 内的 CPU 建模型**（远处只留坐标等你靠近再建），
能把 476 ms 砍到几十毫秒、596 网格砍到个位数。代价是靠近时要"长出来"一下。
这次没做 —— 先问要不要。

## 14.3 开场标题卡（`d12f7e4`）

用户：「现在 做开始动画,开始动画怎么做合适呢」→ 选了**先只做标题卡** + **任意键可跳过**；
紧接着追加：「开始动画最好覆盖在609高斯泼溅加载上面,遮住我们加载的卡顿」。

### 14.3.1 为什么是 CanvasLayer 而不是新场景

主场景就是 `game.tscn`（`run/main_scene`），一启动直接进第三人称，中间**没有任何
可以挂演出的地方**。要加真过场就得再开一个场景、改 `project.godot` ——
而这份工程的老规矩是**不动 `project.godot`**（连 autoload 都不加）。
所以做成 `game.tscn` 内的一层 `CanvasLayer`：零新场景、零配置改动。

```
黑底 → 斜切白牌「爱丽丝梦游长理」从左侧回弹落位 → #FFE433 亮线刷出
     → 副标题淡入 → 停留 1.15 s → 整体上滑淡出 → 黑幕淡出
```

零贴图：斜切 / 圆角 / 描边全走 `UiSkin.title_tag_style()`，
文字用 `UiSkin.ui_font()`（CJK 字体，`assets/ui/font.ttf` 覆盖 91.5% 汉字）。

### 14.3.2 ⚠️ 「遮住加载卡顿」这条，第一版漏了

黑幕**会一直盖着直到 `_splats_ready()` 为真**，所以它同时就是载入画面。
但第一版有两个洞，正好把用户要遮的那段露了出去：

| 洞 | 后果 |
|---|---|
| `SETTLE_MAX = 12.0`，而 609 冷缓存在干净机器上要解 **50 s** | 12 秒一到标题卡自己撤了，露出半成品 |
| `_hold_until_ready` 里带 `and not _skipped` | **按一下键就提前结束等待**，同样露底 |

修法：

- `SETTLE_MAX` → **180 s**（纯粹的"死等保护"：万一 `loading` 因 bug 永不落 false，
  也不至于把玩家钉死在标题画面一辈子；正常根本走不到）；
- **按键只跳动画、不跳加载**：按了就 `_snap_in()` 让牌子/亮线/副标题瞬间落位，
  黑幕继续盖着，直到世界真的就绪；
- 等超过 `1.2 s` 显一行「载入中…」，免得玩家以为死机了。

### 14.3.3 黑幕期间要把玩家钉住

黑幕盖着时人还在场上：不锁住的话，玩家在看不见的情况下按 WASD / 空格能把自己走到
悬崖边，淡出那一刻画面就是"人已经在别处"。
用现成的 `player.set_ride_lock(true)` —— 它的语义正好是「不落重力、不吃移动输入、
不做 `move_and_slide`」（`player.gd::_physics_process` 里 `_ride_active` 那一支），
和火箭骑乘同一条路，不用新发明一个"锁"。

### 14.3.4 ⚠️ 三个坑（两个是自检写错，一个是真坑）

1. **真坑**：`--headless` 下 `RenderingServer.frame_post_draw` **永不触发**（没有渲染
   后端），自检当场卡死 10 分钟没动静。`_verify_mag.gd` 早就栽过同一个坑，这次
   是 `_hold_until_ready` 末尾那句又撞了一次。已加 `DisplayServer.get_name() != "headless"` 守卫。
2. `queue_free()` 是**延迟**的：`play()` 返回那一刻层还在（只是排队了），
   立刻 `get_node_or_null` 一定拿得到 —— 断言「播完自己清理干净」必须**等两帧**。
3. 断言「跳过后副标题可见」**必须在停留期间采样**：等 `play()` 返回再查，
   淡出动画已经把 `modulate` 归零了，必然读到 `0.00`（假红，代码是对的）。
   所以自检里用 `create_timer(1.05)` 在停留中途抄一份 `_sample()`。

另外：`_initialize()` 里**不能直接跑协程**（`_run()`），那一刻树还没完全可用，
`get_tree()` 会返回 null（实测 `title_intro.gd:_layout_ready` 报
`Invalid access to property 'process_frame' on a null instance`）。
工程里其他自检都写 `_run.call_deferred()`，照抄即可。

### 验证

`_verify_title_intro.gd` **11/11**：

- 正常播（世界 1.2 s 后才就绪）→ 用了 3.11 s，确实**等到了**就绪；
- 播完 `is_playing()` 为假、层已释放；
- **中途按键**：`world_ready` 设成 1.5 s 才真 → 播完仍用了 2.70 s
  （★ 按键没有提前放开加载）；停留期间采样：亮线 509.7 px 满宽、
  副标题 alpha 1.00、牌子 alpha 1.00（跳过没有把三样留在半路）；
- 接进 `game.tscn`：`set_ride_lock(true/false)` 能正确锁 / 解锁玩家。

出图 `_arisu_captures/_title/`（`_probe_title_shot.gd` 按**时间点**取样，
不按帧数）：`00_start` / `01_tag_in` / `02_rule` / `03_hold` / `04_fading` / `05_after`。

⚠️ 这个探针必须先拿 `GameSettings` 的 `window_mode` 改成 `"windowed"` 再载入关卡，
否则 `RenderEnv.apply_window_mode()` 会把窗口从屏幕外拉回 `(0,34)` 最大化
（§14.1.4 那次翻车的同一个原因）。实测窗口全程 `(-4000,-4000)`、`is_safe = true`。

## 14.4 开场改成「你自己的 CG 优先」（`b93a16a`）

用户：「这个不好看,我还是自己做cg吧」，格式答「mp4」。

于是 `title_intro.gd` 从「只有一张程序化标题卡」改成 **三级优先**，本喵那版退成兜底：

| 优先级 | 放什么 | 走哪条路 |
|---|---|---|
| ① | `assets/cg/opening.ogv` | `VideoStreamPlayer` |
| ② | `assets/cg/opening/*.png` | 帧序列，`FRAME_FPS` 24 逐帧推 |
| ③ | 都没有 | 程序化标题卡（兜底） |

三者共用同一套骨架：**黑幕盖到 609 泼溅就绪**、按键只跳动画不跳加载、播完淡出。
换正片不该把这些重新踩一遍 —— 这是分层的意义。

新增 `_tools/mp4_to_ogv.sh`（mp4 → ogv，`libtheora -q:v 8` + `libvorbis -q:a 5`
+ `-pix_fmt yuv420p`）。**mp4 / webm 播不了是引擎限制**，不是本项目的限制，
所以统一在导入这一步转掉：使用者照常导出 mp4，脚本负责转。

### ⚠️ 14.4.1 三条实测结论（两条推翻了我自己的初稿）

1. **`.ogv` 不需要 `.import`**。Godot 4 把它当**原生资源**直接读，
   跑 `--import` 只生 `.uid` 不生 `.import`。
   本喵一开始在 `assets/cg/README.md` 里写了「转完必须再进一次编辑器导入」——**是错的**，已改。
2. **GDScript 里没有 `VideoStream.instantiate_playback()`**。
   `ClassDB` 里那个叫 `_instantiate_playback`（C++ 内部接口，带下划线）。
   所以「有没有音轨」没法直接查；自检改成验 `get_stream_length() > 0`，
   音轨交给转码脚本保证（固定 `libvorbis`）。
3. **`stream_position` 对 Theora 恒为 `0.00`**，不能用它判断"播没播"。
   headless 出图看到 `CG 播到 0.00 / 2.0 s` 一度让本喵以为没播 ——
   真窗口出图（`_arisu_captures/_cg/01_cg.png`）证明画面确实在播
   （测试源是 ffmpeg `testsrc` 彩条，铺满 1280×720）。

### ⚠️ 14.4.2 真问题：视频等待循环必须有上限

第一版 `while vp.is_playing() and not _skipped:` **没有超时**。
解码卡住时（编码不支持 / 文件截断 / 后端推不动时钟）`is_playing()` 恒 true，
**玩家会永远开不了游戏** —— 比"CG 不好看"严重得多。

现在：上限 = `get_stream_length() + 5 s`（拿不到时长退回 60 s），
超时强制收尾 + `push_warning`。headless 自检里正是靠这条才没卡死。

### 验证

`_verify_cg_slot.gd` **7/7**：

- `.ogv` 旁边**没有** `.import`、有 `.uid`；
- `load()` 拿到 `VideoStreamTheora`、`get_stream_length()` = 2.00 s；
- 有 ogv 时 `kind()` 报 `video`；删掉 ogv 后报 `procedural`；
- 兜底路径能播完（2.91 s，不卡死）。

`_verify_title_intro.gd` 仍然 **11/11**（兜底那版没被改坏）。
真窗口出图 `_arisu_captures/_cg/`：`00_black` / `01_cg`（彩条在播）/ `02_after`（世界露出、无残影）。

⚠️ 测试用的 `opening.ogv` 已删掉，`assets/cg/` 只留 `README.md`
（放 CG 的位置 + 格式说明 + 三级优先级）。使用者的 CG 该不该入库由他决定，
本喵没有擅自加 `.gitignore`。

> ⚠️ 2026-11-12 起正片改成 **PV 优先**（`assets/cg/pv/`），CG 降到第二位；
> 完整规矩见下面 §14.5。`assets/cg/README.md` 已同步成四级优先级。

## 14.5 开场 PV + 载入进度条 + 「开始游戏」（`2026-11-12`）

用户原话（要点）：

> 「做 PV，蔚蓝档案做法，图片从左往右缓慢地平移……这是替代开始动画，在高斯泼溅
> 没加载完之前，先用这个掩盖，并且加进度条显示加载进度，加载完下方显示开始游戏，
> 此时点击可以进入游戏了，就是加载完的高斯泼溅。后续硬盘有了缓存就快很多，第一次
> 打开比较久等加载，后续就是加载很快，但是还是显示进度条与加载完的开始游戏，点击
> 开始游戏才进入 609。因为有人会听歌。」

一句话：**PV 当载入画面，进度条说真话，「开始游戏」只在就绪后出现，点它才进游戏。**

### 14.5.1 结构：还是那一层 CanvasLayer

主场景仍是 `game.tscn`，不动 `project.godot`，所以开场依旧做成游戏场景内的一层
`CanvasLayer`（`title_intro.gd`）。分层顺序（**顺序错了界面会被图盖住**）：

```
Black（全黑底，盖住 3D 世界）
  └ Backdrop（PV 图 / CG / 兜底渐变，clip_contents 裁掉平移出画的部分）
      └ Scrim（底部压暗渐变，保证进度条读得清）
          └ TitlePlate / TitleRule / TitleSub（左上角 BA 风标题）
          └ Ui（进度条 / 进度文字 / 开始按钮 / 提示）
```

- 黑底**一直在最下面**：PV 交叉淡化的空隙不会漏出后面的世界；
- 最后整层 `_root.modulate.a → 0` 一次淡出，世界露出来，层再 `queue_free()`。

### 14.5.2 PV 怎么放：宽图横向平移

每张图等比放大到「盖满屏幕」（`max(屏宽/图宽, 屏高/图高)`），宽出来的部分就是行程。
窗口从图**最左边**移到**最右边**（9 s 一张），内容看起来缓慢往左滑；相邻两张在
`9 s − 1 s` 处开始交叉淡化。8 张一轮 72 s，循环播放。

- 只认 `png / jpg / jpeg / webp`，按文件名排序 → 换图不用改代码；
- 16:9 的整帧图行程为 0，退化成「静态淡入淡出」，不会拉伸变形；
- 没导入过（克隆仓库直接丢图）时现场解 JPEG/PNG 字节，不依赖编辑器导入。

#### ⭐ 2026-11-13：第一张图为什么要卡几下 —— 已经消除

用户：「为什么开始时加载第一张图片一定会卡顿几下才正常」。

`_loop_slides()` 原来在**循环里主线程同步**调 `_load_texture()`，也就是
「图要出现的那一帧」现场解码。`_probe_pv_load_cost.gd`（headless 量纯 CPU 侧）实测：

| 测量项 | 结果 |
|---|---|
| `load()` 一张 `pv_hd` 图 | **44 ~ 119 ms** |
| 8 张合计 | **531 ms** |
| 现场解 JPEG 字节（退化路径） | 30 ~ 68 ms/张 |
| 这些图的真实分辨率 | 3978×1440 ~ **5850×1440**（远超需要） |

60 fps 一帧只有 16.7 ms ⇒ **一张图 = 一次肉眼可见的卡**。隔离实测（`_probe_pv_alone.gd`，
只挂 `TitleIntro` 不挂 `game.tscn`）第一张图那一帧确实卡 **91.4 ms**。

**修法（两段，都在黑底还盖着的时候做）**：

1. `_prefetch_slides()`：用 `ResourceLoader.load_threaded_request()` 把 8 张图丢给
   **worker 线程**解码，主线程只在 `load_threaded_get_status()` 变 READY 时取回来。
   实测 8 张 0.14 ~ 0.48 s，主线程零尖峰。
2. `_warm_up_shader()`：挂一张 `modulate.a = 0` 的 `Slide`（全透明看不见，但**会画**），
   让 `PV_SLIDE_SHADER` 的 pipeline 和纹理上传提前在黑屏期完成，两帧后收掉。

隔离 A/B（14 s，1600×900 真窗口）：

| | 第一张图出现 | 图出现后的卡顿帧 | 最慢一帧 |
|---|---|---|---|
| 预热关（旧行为） | 130 ms | **1 次（91.4 ms）** | 91.4 ms |
| 预热开（新行为） | 319 ms | **0 次** | 48.5 ms |

代价是第一张图晚出现约 190 ms（黑屏期间进度条和标题已经在，看得见正在载入）。
`-- --pv-warmup=off` 可关掉这套预载+预热做对照。

**探针怎么才能看到开场 PV**：`game.gd::_play_title_intro()` 原本在 `--script` 模式下
直接 `return`（自检/探针不该被开场按住），于是带 `--script` 的探针**永远看不到 PV**，
这类「开场卡顿」问题根本没法复现。2026-11-13 新增 `-- --intro=on` 强制开关
（`--script` 也播），才能用真窗口量帧时间：

```
_tools/run_shot.sh res://scripts/_probe_pv_alone.gd                    # 只测 PV，最干净
_tools/run_shot.sh res://scripts/_probe_intro_hitch3.gd -- --intro=on  # 带整个场景测
```

⚠️ 顺带纠正一个曾经的误判：带整个 `game.tscn` 测时会看到 1700 ms 级尖峰，
那**不是** PV 造成的，是游戏场景自身初始化（同伴模型 / LOD）——隔离测试已经排除。

### 14.5.3 进度条：把「阶段 + 本阶段点数」折成一条总进度

`SplatScene` 原有 `progress(phase, done, total)` 信号，但那是**阶段内**的进度；
开场要的是一条总进度。新增 `load_ratio`（0..1，单调不减）与 `_on_load_progress()`，
按实测耗时给各阶段权重：

| 阶段 | 权重区间 | 说明 |
|---|---|---|
| `cache`（读） | 0.02 → 0.90 | 暖启动：读 2.1 GB 展开缓存就是等待的大头 |
| `textures` | 0 → 0.06 | 解 SOG 纹理 |
| `center` | 0.06 → 0.12 | 算场景中心 |
| `decode` | 0.12 → 0.92 | 展开高斯点（冷启动约 45 s，大头） |
| `pack` | 0.92 → 0.96 | 打包 GPU 数据 |
| `cache`（写） | 0.96 → 0.97 | 冷启动写完展开缓存 |
| `_finish()` | 1.0 | 工作线程交卷、主线程建完 GDGS 节点 |

显示值再按 **0.9/s** 追目标、**只升不降** —— 缓存进度是 `0/1 → 1/2 → 2/2` 三个大台阶，
直接照抄会「唰」地跳。就绪那一刻强制满格并弹出按钮。

`game.gd` 侧的 `_intro_state()` 每帧返回 `{ratio, ready, names}`：
多份泼溅同时解码时取**最小值**（按最慢那份算），`ready` 用 `_splats_ready()`
（解码失败也算 ready，避免一次失败把玩家永久钉在开场）。

### 14.5.4 「加载完才出现按钮，点了才进游戏」

- 加载期间：进度文字「正在载入 画室609 42%」，按钮 `visible = false`；
  **按 Enter / Space / 鼠标都不跳**（用户要听歌）；
- 就绪后：进度文字「载入完成」，按钮淡入 + 回弹弹出，下方一行「点击开始游戏 · 进入画室 609」；
- 点按钮（或就绪后的 Enter / Space）→ 全层淡出 0.9 s + 音乐淡出 → 解锁玩家 → 进游戏。

原来的「任意键跳过」整段删掉了：它和「有人会听歌」直接冲突。

### 14.5.5 音乐：PV 独占，房间 BGM 先压住

- `title_intro.gd` 自己建一个 `AudioStreamPlayer` 放 `assets/music/pv_theme.mp3`
  （「Constant Moderato（PV1）」），**设循环**（真的有人会听完）；
- 但房间里 `splat_scene.gd::_update_room_bgm()` 每帧都在调 `Music.play("room609")`，
  不压住就会和 PV 音乐叠在一起 → `music.gd` 新增 `Music.hold(true/false)`：
  压制期间 `play()` 直接返回 true 但不出声；点开始淡出 PV 音乐后 `hold(false)`，
  下一帧房间逻辑自己会把 BGM 接上（不需要记「刚才想放哪首」）。

### 14.5.6 让泼溅「现在就开始解」

画室 609 的 `SplatScene` 配了 `start_delay = 10 s / start_distance = 22 m`。
开场 PV 要显示进度，就不能再等：`game.gd::_play_title_intro()` 里对场上每份泼溅
调 `force_start()`（跳过延迟/距离）。`force_start()` 与 `start()` 都加了
`_cli_skipped` 闸门 —— `--splat=off` / `--venue=` 排除的节点不会被硬拉起来。

> 顺带修了一个老 bug：**`--splat=off` 原来会被「出门释放 / 回房间重载」那条每帧逻辑
> 偷偷拉起来**（`_update_room_exit_unload()` 见玩家在屋里、泼溅又不在，就调 `start()`）。
> 本喵的自检就撞上了：`--splat=off` 下 `_intro_state` 报 `loading=true, 0.9`。
> 现在 `start()` 第一行就认 `_cli_skipped`，自检不再白等一整套解码。

### 14.5.7 自检与出图

`_verify_title_intro.gd` **37/37**（headless）：

- 素材：`kind() == "pv"`、8 张图都能载入、MP3 能载入且 `loop == true`；
- 加载中：按钮藏着、`Music.hold` 生效（`Music.play()` 不出声）、进度条在涨、
  文字带百分比与场地名、**按空格不放出按钮**；
- 就绪后：按钮可见、文字「载入完成」、进度条 518 px 满格、**不点按钮不会自己结束**；
- 点击后：总耗时 ≥ 2 s、`is_playing() == false`、`Music.hold(false)`、层已释放；
- 阶段折算：单调不减、`pack` 后停在 0.97（残量留给建节点）；
- `game.gd::_intro_state()` 形状正确；`--splat=off` 下 `ready/ratio` 正确，
  `force_start()` 对排除节点无效。

出图 `_arisu_captures/_title_pv/`（`_probe_title_shot.gd`，真窗口、屏幕外、
`window_mode` 先改 windowed，窗口全程 `(-4000,-4000)`、`is_safe = true`）：
`00_first`（第一张）/ `01_pan_later`（2 s 后，图确实左移了）/ `02_progress` /
`03_start_button` / `04_after_click` / `05_transition`（淡出中，世界正在露出）。

### 14.5.8 素材不入库

8 张图里混有 Blue Archive 游戏内画面（© NEXON / Yostar），音乐是 BA OST ——
和 `assets/music/*.ogg`、`assets/story/gamedev_room.jpg` 同一条规矩：
**只留本地、不随仓库分发**。`.gitignore` 排除图片 / mp3 与它们的 `.import`
（源文件不在时留着 `.import` 会一直报「找不到源文件」）。
缺素材时自动退回「渐变底 + 标题」/ 静音，启动、进度条、开始按钮全部照常。
`assets/cg/README.md` 与 `assets/cg/pv/README.md` 写了怎么换图 / 换音乐。

### 14.5.9 「实机画面太糊了」：AI 超分 + 游戏内锐化（2026-11-12 追加）

使用者看了第一版出图后说：「但是这些实机画面太糊了，怎么办」。
先分清病因：**不是显示端在放大**——图被缩放到屏高 900 px 只放大约 1.07 倍，
糊是**源图本身**（视频截帧 + JPEG 压缩）的信息量不够。所以三层处理：

1. **Real-ESRGAN 4× 超分**（`realesrgan-ncnn-vulkan.exe`，RTX 4060 上约 25 s/张），
   再用 ffmpeg `scale=-2:1440:flags=lanczos` 降采样到高 1440 → `assets/cg/pv_hd/`。
   4× 超分再降采样 = 保留 AI 补出来的边缘，同时把 1:1 的 AI 纹理压回去。
2. **游戏内轻量调色**（`title_intro.gd` 的 `PV_SLIDE_SHADER`）：unsharp（0.22）+
   胶片颗粒（0.018）+ 暗角（0.22）。颗粒把残余压缩块藏进噪点，暗角把注意力收进画面中心。
3. **逐张回退**：`_pv_slides()` 对原图逐张找同名 HD 文件，缺哪张就退回原图 ——
   换图后忘了重跑超分也不会缺帧。

工具与取舍：

| 文件 / 值 | 说明 |
|---|---|
| `_tools/upscale_pv_images.ps1` | 一键重跑：4× 超分 → 高 1440 → `assets/cg/pv_hd/`；`-Force` 强制重做，`-Height` 改目标高度 |
| `_log/pv_upscale/` | 中间 PNG 与日志（`_log/` 已 gitignore），重跑时复用，不重复超分 |
| `pv_hd` 体积 | 8 张合计约 5.8 MB（q=2 JPEG）；显存按 1440 高度算，8 张约 187 MB 未压缩，可接受 |

⚠️ 模型基于通用照片/动画，对**细线（光环、招牌描边）**偶尔会「脑补」出一点锯齿感；
比原图的「糊成一团」还是明显好。想要更保守就调低 `sharpen`，或只保留超分不叠锐化。


## 14.6 拍摄工具：自由摄像头 F7 + 离屏 4K 截图 P / F8（2026-11-12）

用户：「f3 模式新增 f7，切换自由摄像头 wasd qe 方便拍摄」「我的项目怎么开四 k」。

### 键位

| 键 | 作用 |
|---|---|
| `F3` | 开发者模式（先按这个） |
| `F7` / `Esc` | 进 / 出自由摄像头 |
| `WASD` | 沿视线平移（复用项目 InputMap） |
| `Q` / `E` | 世界坐标下降 / 上升 |
| 鼠标 | 转视角（进入时自动捕获） |
| `Shift` / `Ctrl` | 加速 ×4 / 减速 ×0.25 |
| 滚轮 | 调基础速度（1~60 m/s） |
| `P`（或 `F8`） | **离屏 4K 截图**（窗口全程不动）。⚠️ 从编辑器起跑时请用 `P`，见下节 |

### 为什么 4K 是「离屏 SubViewport」而不是把窗口拉大

第一版把窗口临时拉到 4K，用户实测**三次闪退**：日志最后一行都是
`_fit_render_scale 渲染尺寸 (3840, 2000)`。而探针从窗口化 1600×900 起步
一直复现不出来 —— 真正崩的是「**最大化 → 切窗口化 → 瞬间拉 3840×2000**」
（Vulkan swapchain 重建在这台机器上不稳）。

现在：新建 `3840 × 当前宽高比` 的 `SubViewport`，共享同一个 `World3D`，
复制当前相机渲一帧再 `get_image()`。窗口尺寸/模式**全程不变**。
⚠️ 必须把相机的 `compositor` 一并复制给离屏相机，否则 GDGS Compute 后端
一格泼溅都不画（很安静地不画）。

### ⭐ 2026-11-13：「f8 还是闪退」的真相 —— 它根本没崩

用户第五次报 F8 闪退。这次没继续猜，直接把三条独立证据摆在桌上：

| 证据 | 结果 |
|---|---|
| Windows 应用错误事件（`14:40–15:10`） | **一条都没有** |
| `%LOCALAPPDATA%\CrashDumps` | **没有新 dump**（最新仍是 11-12 21:31） |
| WER 报告队列 / 显卡驱动重置（nvlddmkm） | **都没有** |
| 对照：11-11、11-12 那几次**真**崩溃 | 每次都有 `.dmp` + `Application Error` 1000 |

游戏日志 `godot.log` 正好断在 `[FreeCam] 开` 这一行 —— 那是 `start()` 的**最后一行**，
后面既没有 `[FreeCam] 关`，也没有任何报错。真崩 Vulkan 会连 GDScript 报错都留不下，
但**进程是「正常退出」的**（没有任何崩溃痕迹）。

⇒ 真相：**Godot 编辑器里 `F8` = 「停止运行项目」**。用户的编辑器一直开着
（`next_level.tscn - 爱丽丝梦游长理 - Godot Engine`，且
`editor_settings` 里 `run/window_placement/game_embed_mode` 从 `0` 被改成 `-1`，
即游戏**嵌在编辑器窗口里跑**）。嵌入模式下编辑器自己的快捷键优先：
- `F7` 编辑器没绑 → 一路传到游戏 → 自由摄像头正常打开（日志里有 `[FreeCam] 开`）；
- `F8` 编辑器绑了 Stop → 被编辑器吃掉 → 项目当场结束。

用户自己也说对了：「不像闪退，像本来就被写了退出的代码」—— 因为它就是被写了退出的代码。

**修法（`free_camera.gd`）**：

1. 截图键改成 **`P`**（编辑器不占），`F8` 保留兼容导出包；
2. `OS.has_feature("editor")` 为真时，进自由摄像头就多打一行：
   「你现在是从编辑器起跑的：F8 = 停止运行项目，截图请按 P」，帮助条也只写 `P`。

想继续用 `F8` 的话：编辑器 → `编辑器设置 → 运行 → 窗口位置 → 游戏嵌入模式` 改成
**Disabled**（游戏开独立窗口），焦点在游戏窗口上时 `F8` 才会进游戏。

**同时顺手加了崩因定位工具**：`free_camera.gd` 加 `debug_trace` 开关（默认关），
打开后 `capture_4k()` 每个 `await` 前后都打一行 `[FreeCam4K]`。
因为硬崩时只有已经 flush 到 stdout 的行还在日志末尾，这样就能知道死在
「建视口 / 第几帧 / 取图 / 存盘」哪一步。

### 相机只能有一台

`splat_compositor.gd` 会给「当前相机」挂 Compositor。自由摄像头**不新建**相机，
而是把玩家那台 `Camera3D` 从弹簧臂上借下来、挂到自由摄像头节点下飞，
退出时挂回去并还原本地变换 / fov / near。两台相机会同时持有两份 Compositor，
4K 渲染时直接崩 Vulkan —— 这是第一次闪退的真凶。

### F8 崩溃顺带暴露的两个坑

1. `game.gd::_report_input()` 每秒一次的「鼠标没捕获就自动收回」，
   把**开场 PV 故意的 VISIBLE** 当成丢了鼠标 → 用户「一开始有鼠标，加载完不见了」。
   现在三处都认 `_title_intro_playing()`：`player._may_capture()`、
   `game._report_input()`、`title_intro._release_mouse()`。
2. `game.gd::_player_state()` 被误删一行换行，已修。

### 电脑界面的排版（顺手）

- 全屏覆盖层左右各留 90 px → 改成贴满整屏（16 px 边框），
  `TextureRect` 从 `KEEP_ASPECT_CENTERED` 改成 `STRETCH_SCALE`，不再两边黑。
- 底部「Esc 或 Ctrl+Q 退出」改用终端字体。
- 新增 `assets/ui/mono.ttf`（**JetBrains Mono**，OFL 1.1，许可原文
  `assets/ui/LICENSE_JetBrainsMono_OFL.txt`）。`arch_terminal.gd` 和
  `bili_browser.gd` 都优先用它 —— 原来用 Fusion Pixel 中文像素字体，
  西文不等宽，按字符格画就会「有一点点乱 / 没对齐」。中文走系统字体回退。

### 验证

- `_verify_free_camera.gd`：**28/28**（开关、接管/还原、WASD/QE 位移、帮助条）。
- `_probe_f8_offscreen.gd`（真窗口、带泼溅）：连拍 2 次 4K，
  **窗口尺寸/模式全程未变**，`3840×2160`，画面有内容。
- `_probe_f8_crash.gd`（2026-11-13，真窗口、按用户**最大化 2560×1334** 起步）：
  落盘心跳逐步记录；连拍 **4 次** 4K（含一次摘掉 `compositor` 的 A/B 对照）
  **全部成功**，`3840×2160`、画面就是 609 画室，`msaa=0 ssaa=0 taa=false`（不吃显存），
  退出码 0。⇒ 证明 `capture_4k()` 在用户尺寸下不崩，F8 的「闪退」不是代码问题；
  同时验证新键 **`P` 生效**（时间戳 1794554798 → 1794554801，新出 `004.png`）。
- `_probe_intro_mouse_race.gd`：7+ 项全过（含模拟 FOCUS_IN 与每秒自愈周期）。
- `boot_check.sh 900` 无 SCRIPT ERROR。

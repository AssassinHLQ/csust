extends SceneTree
## 验收：终端 `help` 能不能列出**所有**可用命令，以及别名 / 未知命令 / 滚屏。
##
## 用户 2026-11-12：「现在写 help 命令，输入可以弹出所有可以用的命令」。
##
## ⚠️ 独立跑，不加载 game.tscn —— `game.gd:105` preload 的 `title_intro.gd`
##    当时被另一个会话改到一半（缩进语法错），任何加载 game.tscn 的探针都会连带失败。
##    这里直接实例化 `ArchTerminal`（尺寸照抄屏幕 SubViewport 的 1280×720）。
##
##   godot --path . --script res://scripts/_verify_terminal_help.gd -- --no-capture

const OFF := preload("res://scripts/offscreen_window.gd")
const Terminal := preload("res://scripts/arch_terminal.gd")
const VP := Vector2i(1280, 720)

var _pass := 0
var _fail := 0
var _term: Control


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await OFF.apply(self, Vector2i(900, 720))
	for _i in 3:
		await process_frame
	print("═══ 终端 help · 独立验收 ═══\n")

	_term = Terminal.new()
	_term.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(_term)
	await _wait(4)
	_term.size = Vector2(VP)
	await _wait(2)

	# ── ① 敲 help ──
	await _type("help")
	var text := String(_term.call("screen_text"))

	var missing: Array[String] = []
	for c in Terminal.COMMANDS:
		var nm := String(c["name"])
		if not text.contains(nm):
			missing.append(nm)
	_check(missing.is_empty(), "help 列出了全部 %d 个命令%s"
		% [Terminal.COMMANDS.size(),
			"" if missing.is_empty() else "（漏了 %s）" % ", ".join(missing)])

	# ── ② 每条命令右边都要有说明（不能只是干巴巴一列名字）──
	var described := 0
	for c in Terminal.COMMANDS:
		if text.contains(String(c["desc"])):
			described += 1
	_check(described == Terminal.COMMANDS.size(),
		"每个命令都带一句说明（%d/%d）" % [described, Terminal.COMMANDS.size()])

	# ── ③ 别名要露出来 ──
	_check(text.contains("aka: bili"), "help 里标出了别名（bilibili 的 bili/b23/blbl）")

	# ── ④ 行数不超过 ROWS（超了会画到屏幕外）──
	var lines := int(_term.call("line_count"))
	_check(lines <= Terminal.ROWS, "行数 %d ≤ ROWS %d（没有溢出屏幕）"
		% [lines, Terminal.ROWS])

	await _shot("help_list")

	# ── ⑤ help <命令> 只讲一条 ──
	await _type("help arona")
	var t2 := String(_term.call("screen_text"))
	_check(t2.contains("ARONA shows up"), "help arona 给出了那一条的说明")

	# ── ⑥ 用别名也能问 ──
	await _type("help bili")
	var t3 := String(_term.call("screen_text"))
	_check(t3.contains("fake bilibili"), "help bili 走别名也能查到")

	# ── ⑦ 未知命令 ──
	await _type("frobnicate")
	var t4 := String(_term.call("screen_text"))
	_check(t4.contains("command not found: frobnicate"), "未知命令提示 command not found")
	_check(t4.contains("run `help`"), "未知命令顺带提示去看 help")

	# ── ⑧ 别名直接执行：bili 应该发出「开 B 站」信号 ──
	var fired := [false]
	_term.open_bili_requested.connect(func(): fired[0] = true)
	await _type("bili")
	_check(fired[0], "敲别名 bili 触发了 open_bili_requested")

	# ── ⑨ 滚屏：连敲很多次 clear/neofetch 后行数仍受控 ──
	for i in 6:
		await _type("neofetch")
	var lines2 := int(_term.call("line_count"))
	_check(lines2 <= Terminal.ROWS, "连续输出后行数仍 ≤ ROWS（%d）" % lines2)

	await _shot("help_after")

	# ── ⑩ 2026-11-13 补的那批经典命令 ──
	#    用户：「可惜命令太少了，ARCHLINUX 还有什么经典命令」。
	#    这里抽查几条，重点验「输出里有它该有的东西」而不是只验不报错。
	_check(Terminal.COMMANDS.size() >= 30,
		"命令表扩到 %d 条" % Terminal.COMMANDS.size())

	var cases := [
		["htop", ["arona", "PID"], "htop 里能看到 arona 在跑（台词彩蛋）"],
		["cal", ["Mo Tu We Th Fr Sa Su"], "cal 画出了日历（阿洛娜吐槽的那个）"],
		["date", ["CST"], "date 有日期时区"],
		["lsblk", ["nvme0n1"], "lsblk 里有平板的板载闪存"],
		["dmesg", ["A12"], "dmesg 识别到平板芯片"],
		["systemctl", ["arona.service"], "systemctl 认得 arona.service"],
		["which bili", ["/usr/local/bin/bilibili"], "which 把别名解析到真命令"],
		["which frog", ["no frog in"], "which 找不到就明说"],
		["tree", ["Downloads"], "tree 列出家目录"],
		["sl", ["choo choo"], "sl 会开火车（经典 easter egg）"],
		["vim", ["Vim - Vi IMproved"], "vim 出得来（虽然出不去）"],
		["cowsay 你好", ["(oo)"], "cowsay 画了头牛"],
		["ping baidu.com", ["Network is unreachable"], "ping 明说没网"],
		["curl https://example.com", ["Could not resolve host"], "curl 也明说没网"],
		["yay -S firefox", ["offline"], "yay 连不上 AUR（离线 demo）"],
		["fastboot oem unlock", ["already unlocked"], "fastboot 记得爱丽丝解过锁"],
		["rm -rf /", ["refusing"], "rm -rf / 被拒（假的也别真干）"],
		["history", ["help"], "history 记得前面敲过的东西"],
		["alias", ["bili"], "alias 列出别名"],
		["man pacman", ["No manual entry"], "man 大方承认没有文档"],
		["echo $SHELL", ["/bin/zsh"], "echo 认得 $SHELL"],
	]
	for c in cases:
		var cmd := String(c[0])
		await _type(cmd)
		var txt := String(_term.call("screen_text"))
		var miss: Array[String] = []
		for want in c[1]:
			if not txt.contains(String(want)):
				miss.append(String(want))
		_check(miss.is_empty(), "%s —— %s%s" % [cmd, String(c[2]),
			"" if miss.is_empty() else "（没找到 %s）" % ", ".join(miss)])

	# ── ⑪ 回滚：历史要留得住、滚轮要能翻、打字要能跳回最新 ──
	#    用户 2026-11-13：「怎么不能滚轮滑动」—— 之前超出 ROWS 就从顶上删，
	#    等于没有历史。现在 `_text` 留 HISTORY_MAX 行，滚轮 / PgUp / PgDn 翻。
	var hist := int(_term.call("history_count"))
	_check(hist > Terminal.ROWS,
		"历史比一屏长（%d 行 > ROWS %d）—— 有东西可滚" % [hist, Terminal.ROWS])
	var bottom := int(_term.call("_max_view_top"))
	_check(int(_term.call("view_top")) == bottom, "默认贴着最新内容（view_top = %d）" % bottom)

	# 滚轮往上 = 看更旧的
	_wheel(MOUSE_BUTTON_WHEEL_UP, 3)
	var up1 := int(_term.call("view_top"))
	_check(up1 < bottom, "滚轮上翻生效（%d → %d）" % [bottom, up1])

	# 滚轮往下 = 回新
	_wheel(MOUSE_BUTTON_WHEEL_DOWN, 1)
	var down1 := int(_term.call("view_top"))
	_check(down1 > up1, "滚轮下翻生效（%d → %d）" % [up1, down1])

	# 往上翻到底 = 0，且不会变成负数
	_wheel(MOUSE_BUTTON_WHEEL_UP, 120)
	_check(int(_term.call("view_top")) == 0, "一直往上翻停在 0（不越界）")

	# 往下翻到底 = 贴回最新，且不会超出
	# （历史现在能到 400 行，一格 3 行，所以别只滚 60 下 —— 会停在半路假红）
	_wheel(MOUSE_BUTTON_WHEEL_DOWN, 200)
	_check(int(_term.call("view_top")) == int(_term.call("_max_view_top")),
		"一直往下翻回到底（不越界）")

	# 翻上去之后打字 = 自动跳回最新（不然字会写进屏幕外那行）
	_wheel(MOUSE_BUTTON_WHEEL_UP, 5)
	var bottom2 := int(_term.call("_max_view_top"))
	var scrolled := int(_term.call("view_top"))
	_check(scrolled < bottom2, "已上翻（%d < %d）" % [scrolled, bottom2])
	await _type("ls")
	# ⚠️ 提交一行后历史会 +1，所以重新算「贴底」应该是多少，别拿旧值比
	_check(int(_term.call("view_top")) == int(_term.call("_max_view_top")),
		"打字后自动跳回最新")
	# 刚敲的命令要真的落在提示符那行上（不是被吞掉）
	var landed := false
	for line in String(_term.call("screen_text")).split("\n"):
		if line.begins_with("alice@shittim:") and line.contains("ls"):
			landed = true
	_check(landed, "输入确实落在了平板 shell 提示符那行")

	await _type("clear")
	await _type("neofetch")
	var tablet_status: String = String(_term.call("screen_text"))
	_check(tablet_status.contains("Shittim Chest") and tablet_status.contains("Arch Linux ARM")
		and tablet_status.contains("A12 Bionic") and tablet_status.contains("2224 x 1668")
		and tablet_status.contains("2980 / 3072 MiB"),
		"Arch status identifies the rooted A12 tablet")
	await _type("uname -a")
	_check(String(_term.call("screen_text")).contains("aarch64"),
		"uname reports the tablet ARM architecture")
	await _type("cat readme.txt")
	var tablet_readme: String = String(_term.call("screen_text"))
	_check(tablet_readme.contains("iPad Air 3") and tablet_readme.contains("Magisk")
		and not tablet_readme.contains("5090"),
		"tablet notes replace the old desktop build log")

	await _shot("help_scrolled")
	_term.queue_free()
	var ubuntu := preload("res://scripts/ubuntu_terminal.gd").new()
	_term = ubuntu
	root.add_child(ubuntu)
	ubuntu.size = Vector2(VP)
	await _type("hack")
	_check(ubuntu._matrix_active, "Ubuntu accepts hack")
	if ubuntu._matrix_active:
		var head := ubuntu._matrix_heads[0]
		ubuntu._process(0.05)
		_check(ubuntu._matrix_heads[0] != head, "Rain columns move")
		var key := InputEventKey.new()
		key.pressed = true
		key.unicode = 43
		ubuntu.feed(key)
		_check(ubuntu._matrix_speed > 1.0, "Rain speed increases")
		key.keycode = KEY_ESCAPE
		key.unicode = 0
		ubuntu.feed(key)
		_check(not ubuntu._matrix_active, "Escape restores the shell")
		await _type("whoami")
		_check(ubuntu._text[-2].strip_edges() == "arisu", "Shell accepts input after rain")
		await _type("df -h")
		var ubuntu_disk_status: String = String(ubuntu.call("screen_text"))
		_check(ubuntu_disk_status.contains("7.3T")
			and ubuntu_disk_status.contains("10 TB") and ubuntu_disk_status.contains("/mnt/data"),
			"Ubuntu reports both disks in the 10 TB storage configuration")
	_summary()
	quit(1 if _fail else 0)


## 发一个鼠标滚轮事件（`feed()` 认 `InputEventMouseButton`）
func _wheel(button: MouseButton, times: int) -> void:
	for _i in times:
		var e := InputEventMouseButton.new()
		e.button_index = button
		e.pressed = true
		_term.feed(e)


func _type(line: String) -> void:
	for ch in line:
		var e := InputEventKey.new()
		e.pressed = true
		e.keycode = _code(ch)
		e.physical_keycode = e.keycode
		e.unicode = ch.unicode_at(0)
		_term.feed(e)
		await _wait(1)
	var enter := InputEventKey.new()
	enter.pressed = true
	enter.keycode = KEY_ENTER
	enter.physical_keycode = KEY_ENTER
	_term.feed(enter)
	await _wait(2)


func _code(ch: String) -> int:
	var up := ch.to_upper()
	if up.length() == 1 and up.unicode_at(0) >= 65 and up.unicode_at(0) <= 90:
		return KEY_A + (up.unicode_at(0) - 65)
	return KEY_SPACE


func _wait(n: int) -> void:
	for _i in n:
		await process_frame


func _shot(name: String) -> void:
	var out := ProjectSettings.globalize_path("res://").path_join("..").simplify_path() \
		.path_join("_arisu_captures").path_join("_terminal_help")
	DirAccess.make_dir_recursive_absolute(out)
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join("%s.png" % name))
	print("  [img] %s" % out.path_join("%s.png" % name))


func _check(ok: bool, what: String) -> void:
	if ok:
		_pass += 1
		print("  ✓ %s" % what)
	else:
		_fail += 1
		print("  ✗ %s" % what)


func _summary() -> void:
	print("\n═══ 通过 %d / 失败 %d ═══" % [_pass, _fail])

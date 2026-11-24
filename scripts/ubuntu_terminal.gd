extends "res://scripts/arch_terminal.gd"
## Ubuntu-themed command interpreter for the in-game workstation.

const LOGIN: String = "arisu"
const HOME: String = "/home/" + LOGIN
const PROMPT_HOST: String = LOGIN + "@esports"
const DISTRO: String = "Ubuntu 24.04 LTS"
const ORANGE: Color = Color("#ff8b5c")
const UBUNTU_RED: Color = Color("#e95420")
const UBUNTU_LOGO_WIDTH: int = 39
const DISK_CAPACITY: String = "10 TB"
# Pipes delimit the three light-colored heads in the Circle of Friends.
const UBUNTU_LOGO: Array[String] = [
	"",
	"                  |oooo|",
	"                 |oooooo|",
	"               + |oooooo| +",
	"            +ssss      ssss+",
	"          +ssssss      ssssss+",
	"        +ssssss          ssssss+",
	"       +sssss              sssss+",
	"       +ssss                ssss+",
	"       sssss                sssss",
	"       sssss                sssss",
	"       +                        +",
	"      |oooo|                    |oooo|",
	"     |oooooo|   s          s   |oooooo|",
	"     |oooooo| ssssssssssssssss |oooooo|",
	"            +ssssssssssssss+",
	"               ++ssssss++",
]
const UBUNTU_INFO: Dictionary = {
	"OS": DISTRO + " x86_64",
	"Host": "Rack Workstation",
	"Kernel": "6.8.0-generic",
	"Shell": "bash 5.2",
	"DE": "GNOME",
	"WM": "Mutter",
	"Theme": "Yaru",
	"Icons": "Yaru",
	"Terminal": "gnome-terminal",
	"CPU": "AMD Ryzen Threadripper PRO 9995WX",
	"GPU": "8 x NVIDIA GeForce RTX 5090",
	"Memory": "8 GiB / 256 GiB",
	"Disk": "240 GiB used / " + DISK_CAPACITY + " usable",
}
const UBUNTU_SWATCHES: Array[Color] = [
	Color("#716671"), UBUNTU_RED, Color("#26a269"), Color("#e5a50a"),
	Color("#3476c5"), Color("#a347ba"), Color("#28a8bb"), Color("#f6f5f4"),
]
const G_BIBLE_ALIAS: String = "G-Bible.7z"
const G_BIBLE_ARCHIVE: String = HOME + "/G-Bible-拯救世界的密码.7z"
const G_BIBLE_NOTE_NAME: String = "message.txt"
const G_BIBLE_NOTE: String = "如果你看到这个文件,说明压缩包已经被解密了.这个压缩包的密码能够带领我们通往需要被拯救的世界,希望你可以打败魔王,拯救世界!"
const RECOVERY_SECONDS: int = 20
const RECOVERY_BAR_WIDTH: int = 25
const RECOVERY_BAR_PREFIX: String = "Hashcat ["
const CODEX_REPLY: String = "Your account has been disabled after an automatic review of your recent activities."
const CODEX_LOGO: PackedStringArray = [
	"⠀⠀⠀⠀⠀⠀⠀⠀⠀⡀⡀⡀⡉⡉⡉⡀⡀⡀⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀",
	"⠀⠀⠀⠀⠀⠀⠀⡀⡈⡉⡉⡉⠉⠉⠉⠉⡉⡉⡉⡉⡉⡉⡉⡉⡉⡀⡀⠀⠀⠀⠀⠀",
	"⠀⠀⠀⠀⠀⠀⡀⡉⡉⡉⠉⠀⠀⡀⡀⡉⡉⡉⡉⠉⠉⠉⠉⠉⠉⡉⡉⡁⡀⠀⠀⠀",
	"⠀⠀⠀⡀⡀⡀⡉⡉⡉⠀⠀⡀⡉⡉⡉⠉⠉⠁⠀⡀⡀⡀⡀⡀⠀⠉⡉⡉⡉⡀⠀⠀",
	"⠀⠀⡀⡉⡉⡉⡉⡉⡁⠀⠈⡉⡉⠉⠀⡀⡀⡈⡉⡉⡉⡉⡉⡉⡀⡀⡈⡉⡉⡁⠀⠀",
	"⠀⡈⡉⡉⠉⠉⡉⡉⡁⠀⠈⡉⡉⡀⡉⡉⡉⡉⡉⡁⡀⠈⠉⠉⡉⡉⡉⡉⡉⡉⠀⠀",
	"⡈⡉⡉⡁⠀⠈⡉⡉⡁⠀⠈⡉⡉⡉⠉⠉⠉⠉⠉⡉⡉⡁⡀⡀⠀⠉⠉⠉⡉⡉⡀⠀",
	"⠉⡉⡉⡀⠀⠈⡉⡉⡁⡀⠈⡉⡉⠀⠀⠀⠀⠀⠀⠈⡉⡉⡉⡉⡉⡀⡀⠈⠉⡉⡉⡁",
	"⠈⡉⡉⡁⡀⠈⠉⡉⡉⡉⡉⡉⡉⠀⠀⠀⠀⠀⠀⠈⡉⡉⠈⠉⡉⡉⡁⠀⠀⡉⡉⡉",
	"⠀⠉⡉⡉⡉⡀⡀⡀⠉⠉⠉⡉⡉⡁⡀⡀⡀⡀⡈⡉⡉⡉⠀⠀⡉⡉⡁⠀⠀⡉⡉⡉",
	"⠀⠀⠈⡉⡉⡉⡉⡉⡀⡀⡀⠈⠉⡉⡉⡉⡉⡉⡉⠉⡉⡉⠀⠀⡉⡉⡁⠀⡈⡉⡉⡉",
	"⠀⠀⠈⡉⡉⡉⠉⠉⡉⡉⡉⡈⡉⡉⡉⠉⠉⠁⠀⡈⡉⡉⠀⠀⡉⡉⡉⡉⡉⡉⠉⠀",
	"⠀⠀⠀⡉⡉⡉⡀⠀⠀⠉⠉⠉⠉⠉⠀⡀⡀⡈⡉⡉⡉⠉⠀⠀⡉⡉⡉⡉⠉⠁⠀⠀",
	"⠀⠀⠀⠈⠉⡉⡉⡉⡀⡀⡀⡀⡀⡀⡉⡉⡉⡉⠉⠉⠁⠀⠀⡈⡉⡉⠁⠀⠀⠀⠀⠀",
	"⠀⠀⠀⠀⠀⠉⠉⠉⡉⡉⡉⡉⡉⡉⡉⡉⡁⡀⡀⡀⡀⡈⡉⡉⡉⠁⠀⠀⠀⠀⠀⠀",
	"⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠀⠉⠉⠉⡉⡉⡉⡉⡉⡉⠉⠉⠁⠀⠀⠀⠀⠀⠀⠀",
]
const FILES: Dictionary = {
	HOME + "/readme.txt": "Esports workstation\nAMD Threadripper Pro 9995WX | 8 x RTX 5090\nStorage: " + DISK_CAPACITY,
	HOME + "/Documents/build.txt": "Workstation assembly complete.",
}
const DIRECTORIES: Array[String] = ["/", "/home", HOME, HOME + "/Documents", HOME + "/Downloads"]
const HELP: Dictionary = {
	"hack": "Matrix rain (+/- speed, Esc to stop)",
	"help": "Show available commands",
	"pwd": "Print the working directory",
	"ls": "List files and directories",
	"cd [dir]": "Change directory",
	"cat <file>": "Read a file",
	"echo <text>": "Print text",
	"whoami": "Print the current user",
	"uname [-a]": "Show kernel information",
	"lsb_release -a": "Show the Ubuntu release",
	"neofetch / fastfetch": "Show the Ubuntu logo and workstation specs",
	"df -h": "Show disk usage",
	"free -h": "Show memory usage",
	"date": "Print the date and time",
	"history": "Show command history",
	"clear": "Clear the terminal",
	"7z --help": "Use 7-Zip with the virtual files",
	"hashcat --help": "Show the story archive recovery commands",
	"codex": "Open Codex",
	"exit": "Close the terminal",
}

var _cwd: String = HOME
var _files: Dictionary = FILES.duplicate()
var _archives: Dictionary = {
	HOME + "/sample.7z": {"readme.txt": FILES[HOME + "/readme.txt"]},
	G_BIBLE_ARCHIVE: {G_BIBLE_NOTE_NAME: G_BIBLE_NOTE},
}
var _recovery_elapsed: float = -1.0
var _recovery_percent: int = 0
var _g_bible_recovered: bool = false
var _codex_panel: ColorRect
var _codex_input: LineEdit
var _codex_log: RichTextLabel
var _codex_logo: Label
var _codex_previous_gui_disabled: bool = false


func _init() -> void:
	background_color = Color("#251023")


func reset() -> void:
	_recovery_elapsed = -1.0
	_recovery_percent = 0
	_close_codex()
	super.reset()


func _process(delta: float) -> void:
	super._process(delta)
	if _recovery_elapsed < 0.0:
		return
	_recovery_elapsed += delta
	var percent: int = clampi(floori(100.0 * _recovery_elapsed / RECOVERY_SECONDS), 1, 100)
	if percent != _recovery_percent:
		_recovery_percent = percent
		_update_recovery_bar()
	if _recovery_elapsed >= RECOVERY_SECONDS:
		_recovery_elapsed = -1.0
		_g_bible_recovered = true
		var top: int = _view_top
		var old_size: int = _text.size()
		var following: bool = _at_bottom()
		_comp_push(_recovery_result(), PROMPT_HOST + ":")
		if not following:
			_view_top = maxi(0, top - maxi(0, old_size + 1 - HISTORY_MAX))
		queue_redraw()


func _banner() -> void:
	_push_line([["Ubuntu", ORANGE], ["  |  Esports Workstation", FG]])
	_push_line([])
	_neofetch()


func _neofetch() -> void:
	var keys: Array = UBUNTU_INFO.keys()
	var heading: String = PROMPT_HOST
	for line: int in UBUNTU_LOGO.size():
		var row: Array = []
		var parts: PackedStringArray = UBUNTU_LOGO[line].split("|")
		var logo_width: int = 0
		for index: int in parts.size():
			row.append([parts[index], UBUNTU_RED if index % 2 == 0 else FG])
			logo_width += parts[index].length()
		row.append([" ".repeat(UBUNTU_LOGO_WIDTH - logo_width), FG])
		match line:
			0:
				row.append([heading, ORANGE])
			1:
				row.append(["-".repeat(heading.length()), DIM])
			_:
				var info_index: int = line - 2
				if info_index < keys.size():
					var key: String = keys[info_index]
					row.append([key + ": ", ORANGE])
					row.append([UBUNTU_INFO[key], FG])
		_push_line(row)
	var swatches: Array = [[" ".repeat(UBUNTU_LOGO_WIDTH), FG]]
	for color: Color in UBUNTU_SWATCHES:
		swatches.append(["###", color])
	_push_line(swatches)
	_push_line([])


func _prompt_line() -> void:
	_typing = ""
	var path: String = "~" + _cwd.trim_prefix(HOME) if _cwd.begins_with(HOME) else _cwd
	_push_line([[PROMPT_HOST, GREEN], [":", FG], [path, ORANGE], ["$ ", FG]])
	_cursor_col += 1
	queue_redraw()


func _run(cmd: String) -> void:
	var parts: PackedStringArray = cmd.split(" ", false)
	var name: String = parts[0]
	var arg: String = cmd.substr(name.length()).strip_edges()
	match name:
		"help":
			for usage: String in HELP:
				_push_line([[usage.rpad(22), ORANGE], [HELP[usage], FG]])
		"pwd":
			_say(_cwd)
		"ls":
			_list_files()
		"cd":
			var destination: String = _resolve(arg) if not arg.is_empty() else HOME
			if destination in DIRECTORIES:
				_cwd = destination
			else:
				_say("bash: cd: %s: No such directory" % arg)
		"cat":
			var path: String = _resolve(arg)
			if not _files.has(path):
				_say("cat: %s: No such file" % arg)
				return
			for line: String in String(_files[path]).split("\n"):
				_say_wrapped(line)
		"echo":
			_say(arg)
		"whoami":
			_say(LOGIN)
		"uname":
			_say("Linux" if arg.is_empty() else "Linux esports 6.8.0-generic x86_64 GNU/Linux")
		"lsb_release":
			_say("Description:  " + DISTRO)
			_say("Codename:     noble")
		"fastfetch", "neofetch":
			_neofetch()
		"df":
			_say("Filesystem      Size  Used Avail Use% Mounted on")
			_say("/dev/md0        1.8T  240G  1.6T  14% /")
			_say("/dev/nvme2n1p1  7.3T    0G  7.3T   0% /mnt/data")
			_say("Usable: 2 TB system + 8 TB data = " + DISK_CAPACITY)
		"free":
			_say("               total       used       free")
			_say("Mem:           256Gi      8.0Gi      248Gi")
		"hack", "date", "history", "exit", "logout":
			super._run(cmd)
		"clear":
			_text.clear()
			_cols.clear()
			_view_top = 0
			if _recovery_elapsed >= 0.0:
				_push_line([[_recovery_bar_text(), GREEN]])
		"7z", "7zz", "7zip":
			_seven_zip(parts.slice(1))
		"hashcat":
			_hashcat(arg)
		"codex", "codexide":
			_open_codex()
		_:
			if _g_bible_recovered and cmd.trim_prefix("-") == ScenePasswordGate.PASSWORD:
				_seven_zip(PackedStringArray(["x", HOME.path_join(G_BIBLE_ALIAS), cmd]))
			else:
				_push_line([["bash: %s: command not found" % name, RED]])


func _resolve(path: String) -> String:
	if path == "~" or path.begins_with("~/"):
		return (HOME + path.substr(1)).simplify_path()
	if path.begins_with("/"):
		return path.simplify_path()
	return _cwd.path_join(path).simplify_path()


func _list_files() -> void:
	var names: PackedStringArray = []
	for path: String in DIRECTORIES + _files.keys() + _archives.keys():
		if path != _cwd and path.get_base_dir() == _cwd:
			names.append(path.get_file())
	names.sort()
	for name: String in names:
		_say(name + "  [" + G_BIBLE_ALIAS + "]" if name == G_BIBLE_ARCHIVE.get_file() else name)


func _say_wrapped(line: String) -> void:
	var start: int = 0
	var width: int = 0
	for index: int in line.length():
		var cells: int = _char_cells(line[index])
		if width + cells > COLS:
			_say(line.substr(start, index - start))
			start = index
			width = 0
		width += cells
	_say(line.substr(start))


func _archive_path(filename: String) -> String:
	var archive: String = _resolve(filename)
	return G_BIBLE_ARCHIVE if archive == HOME.path_join(G_BIBLE_ALIAS) else archive


func _seven_zip(args: PackedStringArray) -> void:
	if args.is_empty() or args[0] in ["-h", "--help"]:
		_push_line([["7-Zip", ORANGE], ["  |  Virtual filesystem", FG]])
		_say("7z a <archive.7z> <file>...  Add virtual files")
		_say("7z l <archive.7z>            List archive contents")
		_say("7z t <archive.7z>            Test the archive")
		_say("7z x <archive.7z>            Extract to this directory")
		_say("Try: 7z l sample.7z")
		_say("7z x G-Bible.7z PASSWORD     Extract the protected story archive")
		return
	if args.size() < 2 or not args[1].ends_with(".7z"):
		_say("7z: specify an archive ending in .7z")
		return
	var archive: String = _archive_path(args[1])
	if archive == G_BIBLE_ARCHIVE:
		if args[0] == "a":
			_say("7z: the story archive is read-only")
			return
		if args[0] in ["l", "t", "x", "e"] and not _valid_story_password(args.slice(2)):
			_say("7z: missing or incorrect password")
			if _g_bible_recovered:
				_push_line(_recovery_result())
			else:
				_say("Recover it with: hashcat solve " + G_BIBLE_ALIAS)
				_say("Then run: 7z x " + G_BIBLE_ALIAS + " PASSWORD")
			return
	if args[0] == "a":
		_add_to_archive(archive, args.slice(2))
		return
	if not _archives.has(archive):
		_say("7z: %s: No such archive" % args[1])
		return
	var entries: Dictionary = _archives[archive]
	match args[0]:
		"l":
			_say("Archive: " + archive.get_file())
			for name: String in entries:
				_say("%7d  %s" % [String(entries[name]).length(), name])
		"t":
			_say("Everything is Ok  |  %d file(s)" % entries.size())
		"x", "e":
			for name: String in entries:
				var destination: String = _cwd.path_join(name)
				if _files.has(destination):
					_say("Skipping existing file: " + name)
					continue
				_files[destination] = entries[name]
				_say("Extracted: " + name)
			if archive == G_BIBLE_ARCHIVE:
				_say("Read the note: cat " + G_BIBLE_NOTE_NAME)
		_:
			_say("7z: unknown operation. Use 7z --help.")


func _valid_story_password(args: PackedStringArray) -> bool:
	var password: String = ScenePasswordGate.PASSWORD
	if args.size() == 1:
		return args[0] in [password, "-p" + password, "-" + password]
	return args.size() == 2 and args[0] == "-p" and args[1] == password


func _add_to_archive(archive: String, paths: PackedStringArray) -> void:
	if paths.is_empty() or archive.get_base_dir() not in DIRECTORIES or _files.has(archive):
		_say("7z: specify an archive path and at least one virtual file")
		return
	var entries: Dictionary = _archives.get(archive, {}).duplicate()
	for input: String in paths:
		var path: String = _resolve(input)
		if not _files.has(path):
			_say("7z: %s: No such file" % input)
			return
		entries[path.get_file()] = _files[path]
	_archives[archive] = entries
	_say("Everything is Ok  |  %d file(s)" % entries.size())


func _hashcat(arg: String) -> void:
	match arg:
		"", "-h", "--help":
			_push_line([["Hashcat", ORANGE], ["  |  Esports workstation", FG]])
			_say("hashcat -I             Show GPU devices")
			_say("hashcat --version      Show the demo build")
			_say("hashcat solve G-Bible.7z    Recover the story archive password")
		"-I", "--backend-info":
			_say("Backend: NVIDIA CUDA")
			for device: int in 8:
				_say("Device #%d: NVIDIA GeForce RTX 5090" % (device + 1))
		"-V", "--version":
			_say("hashcat (in-game demo)")
		_:
			if arg.begins_with("solve ") and _archive_path(arg.trim_prefix("solve ").strip_edges()) == G_BIBLE_ARCHIVE:
				_start_story_recovery()
			else:
				_say("hashcat: use hashcat --help")


func _start_story_recovery() -> void:
	if _g_bible_recovered:
		_push_line(_recovery_result())
		return
	if _recovery_elapsed >= 0.0:
		return
	_recovery_elapsed = 0.0
	_recovery_percent = 1
	_say("Target: " + G_BIBLE_ARCHIVE.get_file())
	_say("8 x RTX 5090  |  Estimated time: %d seconds" % RECOVERY_SECONDS)
	_push_line([[_recovery_bar_text(), GREEN]])


func _recovery_bar_text() -> String:
	var filled: int = ceili(_recovery_percent * RECOVERY_BAR_WIDTH / 100.0)
	return RECOVERY_BAR_PREFIX + "#".repeat(filled) + "-".repeat(RECOVERY_BAR_WIDTH - filled) \
		+ "] %3d%%" % _recovery_percent


func _update_recovery_bar() -> void:
	for row: int in range(_text.size() - 1, -1, -1):
		if _text[row].begins_with(RECOVERY_BAR_PREFIX):
			_text[row] = _recovery_bar_text().rpad(COLS)
			queue_redraw()
			return
	# The progress row can age out if enough commands fill the scrollback.
	if _recovery_percent == 100:
		_comp_push([[_recovery_bar_text(), GREEN]], PROMPT_HOST + ":")


func _recovery_result() -> Array:
	var password: String = ScenePasswordGate.PASSWORD
	return [["Recovered password: ", GREEN], [password, FG],
		["  |  Run: ", DIM], ["7z x " + G_BIBLE_ALIAS + " " + password, FG]]


func feed(event: InputEvent) -> bool:
	if _codex_panel == null or not _codex_panel.visible:
		return super.feed(event)
	var key: InputEventKey = event as InputEventKey
	if key == null:
		return true
	if key.pressed and not key.echo:
		if key.keycode == KEY_ESCAPE:
			_close_codex()
			return true
		if key.keycode in [KEY_ENTER, KEY_KP_ENTER]:
			_submit_codex(_codex_input.text)
			return true
	get_viewport().push_input(key, true)
	return true


func _open_codex() -> void:
	if _codex_panel == null:
		_build_codex()
	_codex_panel.show()
	_codex_previous_gui_disabled = get_viewport().gui_disable_input
	get_viewport().gui_disable_input = false
	_codex_input.grab_focus()


func _close_codex() -> void:
	if _codex_panel == null or not _codex_panel.visible:
		return
	_codex_input.release_focus()
	_codex_input.clear()
	_codex_log.clear()
	_codex_log.hide()
	_codex_logo.show()
	_codex_panel.hide()
	get_viewport().gui_disable_input = _codex_previous_gui_disabled


func _build_codex() -> void:
	_codex_panel = ColorRect.new()
	_codex_panel.name = "Codex"
	_codex_panel.color = Color("#0e0e0e")
	add_child(_codex_panel)
	_codex_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var margin: MarginContainer = MarginContainer.new()
	for side: String in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 18)
	_codex_panel.add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var layout: VBoxContainer = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 6)
	margin.add_child(layout)
	var theme: Theme = Theme.new()
	theme.default_font = terminal_font()
	theme.default_font_size = 19
	layout.theme = theme

	var title: RichTextLabel = RichTextLabel.new()
	title.fit_content = true
	title.push_color(Color("#62afff"))
	title.add_text(">_ ")
	title.pop()
	title.add_text("OpenAI Codex ")
	title.push_color(Color("#767676"))
	title.add_text("(v0.169.1)\n   " + _cwd)
	title.pop()
	layout.add_child(title)

	_codex_logo = Label.new()
	_codex_logo.text = "\n".join(CODEX_LOGO)
	_codex_logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_codex_logo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_codex_logo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_codex_logo.add_theme_color_override("font_color", Color("#696969"))
	_codex_logo.add_theme_font_size_override("font_size", 13)
	_codex_logo.add_theme_constant_override("line_spacing", 0)
	layout.add_child(_codex_logo)

	_codex_log = RichTextLabel.new()
	_codex_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_codex_log.scroll_following = true
	layout.add_child(_codex_log)
	_codex_log.hide()

	var prompt: HBoxContainer = HBoxContainer.new()
	layout.add_child(prompt)
	var chevron: Label = Label.new()
	chevron.text = "›"
	prompt.add_child(chevron)
	_codex_input = LineEdit.new()
	_codex_input.flat = true
	_codex_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_codex_input.placeholder_text = "Ask Codex to do anything"
	_codex_input.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	prompt.add_child(_codex_input)


func _submit_codex(question: String) -> void:
	if question.strip_edges().is_empty():
		return
	_codex_logo.hide()
	_codex_log.show()
	_codex_log.add_text("\n› " + question + "\n\n")
	_codex_log.push_color(RED)
	_codex_log.add_text(CODEX_REPLY + "\n")
	_codex_log.pop()
	_codex_input.clear()

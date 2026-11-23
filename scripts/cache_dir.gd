extends RefCounted
## 缓存目录统一入口（静态类，供 `static func` 调用）。
## 用 `preload("res://scripts/cache_dir.gd")` 然后 `CacheDir.dir_for(...)`。
##
## 所有可再生成的缓存都放到**可执行文件同目录**下的 `_cache/`，
## 不占用户的 AppData。真实存档（settings.cfg / bank_card.cfg /
## mech.cfg / parkour_*.cfg）仍留在 `user://`：那是玩家数据，不该和 exe 绑定。
##
## 为什么不直接改 `user://`：
##   Godot 4.7 的 `user://` 在进程启动时就定好了，运行时改
##   `application/config/custom_user_dir_name` **不生效**（实测，
##   `scripts/_probe_userdir.gd`）；`--user-data-dir` 玩家不会加。
##   ⇒ 只能自己算绝对路径。
##
## 如果 exe 目录不可写（装在 Program Files / 只读介质），自动退回 `user://`，
## 并在日志里说明，不崩。

const CACHE_SUBDIR := "_cache"

static var _root := ""
static var _portable := false
static var _resolved := false


## 缓存根（绝对路径）。首次调用时解析并创建。
static func root() -> String:
	if not _resolved:
		_resolve()
	return _root


## 是否真的用上了 exe 同目录（false = 退回了 user://）
static func is_portable() -> bool:
	if not _resolved:
		_resolve()
	return _portable


## 取缓存子目录绝对路径，必要时创建。`sub` 例：`"splat"`。
static func dir_for(sub: String = "") -> String:
	var r := root()
	if r.is_empty():
		return ""
	var d := r if sub.is_empty() else r.path_join(sub)
	if not DirAccess.dir_exists_absolute(d):
		DirAccess.make_dir_recursive_absolute(d)
	return d


## 取缓存文件绝对路径。`sub` 例：`"splat"`，`name` 例：`"room609.gdgsrt"`。
static func file_for(sub: String, name: String) -> String:
	var d := dir_for(sub)
	return "" if d.is_empty() else d.path_join(name)


## 给日志/UI 用的可读描述。
static func describe() -> String:
	var r := root()
	if r.is_empty():
		return "缓存不可用（没有可写目录）"
	return "%s — %s" % [r, "exe 同目录" if is_portable() else "AppData（退回）"]


static func _resolve() -> void:
	_resolved = true
	var base := ""
	if OS.has_feature("editor"):
		# 编辑器里 exe 是 Godot 自己，写它旁边不合适 —— 用项目目录
		base = ProjectSettings.globalize_path("res://")
	else:
		base = OS.get_executable_path().get_base_dir()

	var candidate := base.path_join(CACHE_SUBDIR)
	if _ensure_writable(candidate):
		_root = candidate
		_portable = true
		print("[CacheDir] 缓存根: %s（exe 同目录）" % _root)
		return

	var fallback := ProjectSettings.globalize_path("user://").path_join(CACHE_SUBDIR)
	if _ensure_writable(fallback):
		_root = fallback
		_portable = false
		push_warning("[CacheDir] exe 目录不可写，缓存退回: %s" % _root)
		return

	_root = ""
	_portable = false
	push_error("[CacheDir] 找不到任何可写缓存目录，缓存关闭")


## 创建目录并真写一个探针文件，确认可写（有些目录能建但写不进）。
static func _ensure_writable(dir: String) -> bool:
	if dir.is_empty():
		return false
	if not DirAccess.dir_exists_absolute(dir):
		if DirAccess.make_dir_recursive_absolute(dir) != OK:
			return false
	var probe := dir.path_join(".write_test")
	var f := FileAccess.open(probe, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string("ok")
	f.close()
	DirAccess.remove_absolute(probe)
	return true

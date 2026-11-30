extends RefCounted
## 缓存目录统一入口（静态类，供 `static func` 调用）。
## 用 `preload("res://scripts/cache_dir.gd")` 然后 `CacheDir.dir_for(...)`。
##
## 发布版缓存放在游戏同目录，编辑器运行时放在项目目录。
## 目录不可写时关闭磁盘缓存。

const CACHE_SUBDIR := "_cache"

static var _root := ""
static var _resolved := false


## 缓存根（绝对路径）。首次调用时解析并创建。
static func root() -> String:
	if not _resolved:
		_resolve()
	return _root


## 取缓存子目录绝对路径，必要时创建。`sub` 例：`"splat"`。
static func dir_for(sub: String = "") -> String:
	var r := root()
	if r.is_empty():
		return ""
	var d := r if sub.is_empty() else r.path_join(sub)
	if not DirAccess.dir_exists_absolute(d):
		if DirAccess.make_dir_recursive_absolute(d) != OK:
			return ""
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
	return r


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
		print("[CacheDir] 缓存根: %s" % _root)
		return
	push_warning("[CacheDir] 游戏目录不可写，磁盘缓存关闭")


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

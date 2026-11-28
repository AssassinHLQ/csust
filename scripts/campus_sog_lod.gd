extends RefCounted
## Builds a disk-backed octree from the full decoded SOG records. Leaves contain
## each source record exactly once. Only branches contain representative splats.

const CacheDir := preload("res://scripts/cache_dir.gd")
const SogRuntime := preload("res://scripts/sog_runtime.gd")
const CELL_BITS: int = 12
const INDEX_BITS: int = 26
const INDEX_MASK: int = (1 << INDEX_BITS) - 1
const NODE_CAP: int = 8192
const RECORD_STRIDE: int = SogRuntime.BYTES_PER_SPLAT
const CACHE_VERSION: int = 2
const NODE_TABLE_STRIDE: int = 16

var _ordered: PackedInt64Array
var _records: PackedByteArray
var _nodes: Array = []
var _compressed_sizes: PackedInt32Array = PackedInt32Array()
var _file: FileAccess
var _abort: Callable
var _stored: int = 0
var _leaf_count: int = 0


func get_or_build(source: String, progress: Callable, abort: Callable,
		refresh: bool = false) -> Dictionary:
	var digest: String = FileAccess.get_sha256(source)
	if digest.is_empty():
		return {"ok": false, "message": "无法读取校园原始 SOG"}
	var folder: String = CacheDir.dir_for("splat")
	if folder.is_empty():
		return {"ok": false, "message": "无法创建校园 LOD 缓存目录"}
	var prefix: String = folder.path_join("campus-lod-v%d-%s" % [CACHE_VERSION, digest])
	var manifest: String = prefix + ".manifest.json"
	var payload: String = prefix + ".nodes.bin"
	if not refresh:
		var cached: Dictionary = _read_cache(manifest, payload)
		if not cached.is_empty():
			return _result(manifest, cached, true)

	_abort = abort
	var decoded: Dictionary = SogRuntime.load_sog(source, {"progress": progress, "abort": abort})
	if not bool(decoded.get("ok", false)):
		return decoded
	var cloud: Resource = decoded["resource"]
	var count: int = decoded["count"]
	if count <= 0 or count > INDEX_MASK:
		return {"ok": false, "message": "校园 LOD 源点数量超出支持范围"}
	_records = cloud.get("point_data_byte")
	var bounds: AABB = decoded["aabb"]
	var half_size: float = maxf(bounds.get_longest_axis_size() * 0.5 + 0.0001, 0.0001)
	progress.call("index", 0, count)
	if not _index_points(cloud.get("xyz"), bounds.get_center(), half_size):
		return {"ok": false, "message": "校园 LOD 构建已取消"}
	var offset: Vector3 = decoded["center"]
	decoded.clear()
	cloud = null

	var suffix: String = ".tmp-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	var temp_payload: String = payload + suffix
	var temp_manifest: String = manifest + suffix
	_file = FileAccess.open(temp_payload, FileAccess.WRITE)
	if _file == null:
		return {"ok": false, "message": "无法写入校园 LOD 数据"}
	progress.call("write_lod", 0, count)
	var root: int = _write_node(0, count, bounds.get_center(), half_size, CELL_BITS - 1)
	var size: int = _file.get_position()
	_file.close()
	_file = null
	_records.clear()
	_ordered.clear()
	var success: bool = root == 0 and _leaf_count == count and size > 0
	var info: Dictionary = {
		"version": 1, "record_layout": "canonical", "sh_degree": 3,
		"stride_bytes": RECORD_STRIDE, "stride_words": RECORD_STRIDE >> 2,
		"node_cap": NODE_CAP, "leaf_cap": NODE_CAP, "root": root,
		"node_count": _compressed_sizes.size(), "source_splats": count,
		"stored_splats": _stored, "nodes_bytes": size, "nodes_bin": payload.get_file(),
		"aabb_min": _components(bounds.position), "aabb_max": _components(bounds.end),
		"sog_center": _components(offset), "node_table": _nodes,
		"zstd_sizes": Array(_compressed_sizes),
	}
	if success:
		var out: FileAccess = FileAccess.open(temp_manifest, FileAccess.WRITE)
		success = out != null
		if success:
			success = out.store_string(JSON.stringify(info))
			out.close()
	if success:
		success = DirAccess.rename_absolute(temp_payload, payload) == OK
		if success:
			success = DirAccess.rename_absolute(temp_manifest, manifest) == OK
	if not success:
		DirAccess.remove_absolute(temp_payload)
		DirAccess.remove_absolute(temp_manifest)
		# Another running copy may have published the same source while we built.
		if not _cancelled():
			var cached: Dictionary = _read_cache(manifest, payload)
			if not cached.is_empty():
				return _result(manifest, cached, true)
		return {"ok": false, "message": "校园 LOD 缓存构建未完成"}
	progress.call("write_lod", count, count)
	return _result(manifest, info, false)


func _read_cache(manifest: String, payload: String) -> Dictionary:
	if not FileAccess.file_exists(manifest) or not FileAccess.file_exists(payload):
		return {}
	var info: Variant = JSON.parse_string(FileAccess.get_file_as_string(manifest))
	if info is Dictionary and info.get("sog_center") is Array and info.has("zstd_sizes") \
		and int(info.get("nodes_bytes", -1)) == FileAccess.get_size(payload):
		return info
	return {}


func _index_points(points: PackedVector3Array, center: Vector3, half_size: float) -> bool:
	var interleave: PackedInt64Array = PackedInt64Array()
	var cells: int = 1 << CELL_BITS
	interleave.resize(cells)
	for i in cells:
		var bits: int = 0
		for bit in CELL_BITS:
			bits |= ((i >> bit) & 1) << (bit * 3)
		interleave[i] = bits
	var origin: Vector3 = center - Vector3.ONE * half_size
	var factor: float = float(cells) / (2.0 * half_size)
	var count: int = points.size()
	_ordered.resize(count)
	for i in count:
		if (i & 0xffff) == 0 and _cancelled():
			return false
		var p: Vector3 = (points[i] - origin) * factor
		var x: int = clampi(int(p.x), 0, cells - 1)
		var y: int = clampi(int(p.y), 0, cells - 1)
		var z: int = clampi(int(p.z), 0, cells - 1)
		var morton: int = interleave[x] | (interleave[y] << 1) | (interleave[z] << 2)
		_ordered[i] = (morton << INDEX_BITS) | i
	_ordered.sort()
	return not _cancelled()


func _write_node(first: int, end: int, center: Vector3, half_size: float, bit: int) -> int:
	if _cancelled():
		return -1
	var count: int = end - first
	var is_leaf: bool = count <= NODE_CAP
	if not is_leaf and bit < 0:
		return -1
	var splats: int = mini(count, NODE_CAP)
	var index: int = _compressed_sizes.size()
	# Parent error is in source units. A leaf always renders the source records.
	var error: float = 0.0 if is_leaf else half_size * 0.06
	var offset: int = _file.get_position()
	_nodes.append_array([center.x, center.y, center.z, half_size, error,
		offset, splats, count, -1, -1, -1, -1, -1, -1, -1, -1])
	var payload: PackedByteArray = PackedByteArray()
	# Only the distant proxy widens its footprints when fewer records represent a
	# branch. The leaf path writes the original position, covariance, alpha and SH.
	var variance_scale: float = minf(pow(float(count) / splats, 2.0 / 3.0), 16.0)
	for i in splats:
		var sample: int = first + ((2 * i + 1) * count / (2 * splats))
		var record_index: int = _ordered[sample] & INDEX_MASK
		var start: int = record_index * RECORD_STRIDE
		var record: PackedByteArray = _records.slice(start, start + RECORD_STRIDE)
		if not is_leaf:
			for word in range(4, 10):
				record.encode_float(word * 4, record.decode_float(word * 4) * variance_scale)
		payload.append_array(record)
	var stored: PackedByteArray = payload.compress(FileAccess.COMPRESSION_ZSTD)
	if stored.is_empty() or not _file.store_buffer(stored):
		return -1
	_compressed_sizes.append(stored.size())
	_stored += splats
	if is_leaf:
		_leaf_count += count
		return index

	var shift: int = INDEX_BITS + bit * 3
	var prefix: int = _ordered[first] & ~((1 << (shift + 3)) - 1)
	var child_half: float = half_size * 0.5
	var child_start: int = first
	for octant in 8:
		var next: int = end if octant == 7 else _lower_bound(child_start, end,
			prefix + ((octant + 1) << shift))
		if next > child_start:
			var direction := Vector3(
				1.0 if octant & 1 else -1.0,
				1.0 if octant & 2 else -1.0,
				1.0 if octant & 4 else -1.0)
			var child: int = _write_node(child_start, next,
				center + direction * child_half, child_half, bit - 1)
			if child < 0:
				return -1
			_nodes[index * NODE_TABLE_STRIDE + 8 + octant] = child
		child_start = next
	return index


func _lower_bound(first: int, end: int, key: int) -> int:
	while first < end:
		var middle: int = (first + end) >> 1
		if _ordered[middle] < key:
			first = middle + 1
		else:
			end = middle
	return first


func _cancelled() -> bool:
	return _abort.is_valid() and bool(_abort.call())


func _components(v: Vector3) -> Array[float]:
	return [v.x, v.y, v.z]


func _result(manifest: String, info: Dictionary, from_cache: bool) -> Dictionary:
	var center: Array = info["sog_center"]
	return {"ok": true, "manifest": manifest, "center": Vector3(center[0], center[1], center[2]),
		"from_cache": from_cache}

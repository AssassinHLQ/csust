@tool
extends RefCounted
class_name GaussianStreamLod

## Pure LOD selection for a GaussianStreamPack: frustum culling, screen-space
## error and the node-budget governor. No RenderingDevice, no scene tree, so it
## is headless-testable (tests/stream_lod_test.gd).
##
## The traversal descends while a node's screen-space error exceeds a threshold.
## The node budget bounds GPU slots. An optional point budget also sums the
## actual payload sizes in the selected frontier. When either limit is exceeded,
## the threshold is raised and the tree re-walked, coarsening the whole view
## instead of punching holes in it.

## Threshold growth per retry. The geometric phase coarsens the view uniformly;
## an infinite-threshold fallback follows exhausted finite retries and always
## collapses to the root, honouring any budget and any pack error scale.
const THRESHOLD_GROWTH := 1.7
const MAX_ATTEMPTS := 32
const MAX_THRESHOLD_CACHE_ENTRIES := 64
## Distance floor so a camera inside a node does not divide by zero.
const MIN_DISTANCE := 0.05

class SelectionScratch:
	extends RefCounted

	var planes: Array[Plane] = []
	var plane_candidates: Array[Vector4] = []
	var plane_coefficients := PackedVector4Array()
	var plane_radius_scales := PackedFloat32Array()
	var wanted: Array[int] = []
	var distances_squared := PackedFloat32Array()
	var traversal_stack: Array[int] = []
	var node_metrics: Dictionary = {}
	var best_wanted: Array[int] = []
	var best_distances_squared := PackedFloat32Array()
	var selected_splats: int = 0
	var best_selected_splats: int = 0

## Effective SSE threshold of the last select(), after budget retries. When the
## ideal set is over budget the threshold grows by THRESHOLD_GROWTH per retry,
## so the picture can be coarser than max_sse; diagnostics report this value.
static var last_threshold: float = 0.0
static var last_selected_splats: int = 0
static var last_splat_budget_overflow: int = 0
static var _threshold_cache: Dictionary = {}
static var _threshold_cache_order: Array[int] = []


## Six frustum half-spaces from a world->clip matrix.
##
## Gribb-Hartmann: row3 +/- rowN for the sides, and a depth pair that depends on
## the clip convention. Projection.create_perspective uses OpenGL depth
## (-w <= z <= w, pair row3+row2 / row3-row2); Godot's renderer uses reverse-Z
## (0 <= z <= w, pair row2 / row3-row2). The two are told apart geometrically:
## a near/far pair always faces opposite ways, so when the OpenGL pair's normals
## agree instead, the matrix is reverse-Z. This works on a combined
## projection*view matrix, where the depth scale is no longer readable directly.
static func extract_frustum_planes(
	matrix: Projection,
	result: Array[Plane] = [],
	candidates: Array[Vector4] = []
) -> Array[Plane]:
	result.clear()
	candidates.clear()
	var row0 := Vector4(matrix.x[0], matrix.y[0], matrix.z[0], matrix.w[0])
	var row1 := Vector4(matrix.x[1], matrix.y[1], matrix.z[1], matrix.w[1])
	var row2 := Vector4(matrix.x[2], matrix.y[2], matrix.z[2], matrix.w[2])
	var row3 := Vector4(matrix.x[3], matrix.y[3], matrix.z[3], matrix.w[3])
	candidates.append(row3 + row0)
	candidates.append(row3 - row0)
	candidates.append(row3 + row1)
	candidates.append(row3 - row1)
	var depth_a := row3 + row2
	var depth_b := row3 - row2
	var normal_a := Vector3(depth_a.x, depth_a.y, depth_a.z)
	var normal_b := Vector3(depth_b.x, depth_b.y, depth_b.z)
	var reverse_z := false
	if normal_a.length() > 1e-12 and normal_b.length() > 1e-12:
		reverse_z = normal_a.normalized().dot(normal_b.normalized()) > 0.0
	if reverse_z:
		candidates.append(row2)
		candidates.append(depth_b)
	else:
		candidates.append(depth_a)
		candidates.append(depth_b)
	for candidate in candidates:
		var normal := Vector3(candidate.x, candidate.y, candidate.z)
		var length := normal.length()
		if length < 1e-12:
			continue
		result.append(Plane(normal / length, candidate.w / length))
	return result


## Conservative AABB/frustum test: the box is rejected only when its corner
## furthest along a plane normal is still behind that plane.
static func aabb_in_frustum(planes: Array[Plane], box: AABB) -> bool:
	var end := box.position + box.size
	for plane in planes:
		var normal := plane.normal
		var corner := Vector3(
			end.x if normal.x >= 0.0 else box.position.x,
			end.y if normal.y >= 0.0 else box.position.y,
			end.z if normal.z >= 0.0 else box.position.z)
		if normal.dot(corner) + plane.d < 0.0:
			return false
	return true


static func distance_to_aabb(point: Vector3, box: AABB) -> float:
	var closest := point.clamp(box.position, box.position + box.size)
	return point.distance_to(closest)


## Pixels of world-space error a node projects to at `distance`.
## `focal_pixels` is viewport_height / (2 * tan(fov_y / 2)).
static func screen_space_error(geometric_error: float, distance: float, focal_pixels: float) -> float:
	if geometric_error <= 0.0:
		return 0.0
	return geometric_error * focal_pixels / maxf(distance, MIN_DISTANCE)


## Vertical focal length in pixels, taken from the projection matrix so the
## selection matches whatever FOV/aspect the camera actually renders with.
static func focal_pixels_from_projection(projection: Projection, viewport_height: float) -> float:
	return absf(projection.y[1]) * maxf(viewport_height, 1.0) * 0.5


## Nodes the viewer wants resident, nearest first.
##
## `camera_position` and the pack share a coordinate space (the stream node's
## local space). `budget` caps the node count; the returned array never exceeds
## it.
static func select(
	pack: GaussianStreamPack,
	camera_position: Vector3,
	view_projection: Projection,
	focal_pixels: float,
	max_sse: float,
	budget: int,
	max_splats: int = 0
) -> Array[int]:
	var result: Array[int] = []
	select_into(pack, camera_position, view_projection, focal_pixels, max_sse, budget,
		result, null, true, max_splats)
	return result


## Variant for callers that retain a result array across selections.
static func select_into(
	pack: GaussianStreamPack,
	camera_position: Vector3,
	view_projection: Projection,
	focal_pixels: float,
	max_sse: float,
	budget: int,
	result: Array,
	scratch: SelectionScratch = null,
	sort_result: bool = true,
	max_splats: int = 0
) -> void:
	result.clear()
	last_selected_splats = 0
	last_splat_budget_overflow = 0
	if pack == null or not pack.is_loaded() or budget <= 0:
		return
	var work := scratch if scratch != null else SelectionScratch.new()
	work.wanted.clear()
	work.distances_squared.clear()
	work.traversal_stack.clear()
	work.node_metrics.clear()
	work.best_wanted.clear()
	work.best_distances_squared.clear()
	work.selected_splats = 0
	work.best_selected_splats = 0
	var wanted: Array[int] = work.wanted
	var planes := extract_frustum_planes(view_projection, work.planes, work.plane_candidates)
	work.plane_coefficients.resize(planes.size())
	work.plane_radius_scales.resize(planes.size())
	for i in planes.size():
		var plane: Plane = planes[i]
		var normal: Vector3 = plane.normal
		work.plane_coefficients[i] = Vector4(normal.x, normal.y, normal.z, plane.d)
		work.plane_radius_scales[i] = absf(normal.x) + absf(normal.y) + absf(normal.z)
	var base_threshold := maxf(max_sse, 0.001)
	var threshold := base_threshold
	var pack_id := pack.get_instance_id()
	var used_threshold_hint := false
	var cached_hint: Variant = _threshold_cache.get(pack_id)
	if cached_hint is Dictionary \
			and int(cached_hint.get("budget", -1)) == budget \
			and int(cached_hint.get("max_splats", -1)) == max_splats \
			and float(cached_hint.get("max_sse", NAN)) == max_sse:
		var previous_threshold := float(cached_hint.get("threshold", base_threshold))
		if is_finite(previous_threshold) and previous_threshold > base_threshold:
			threshold = previous_threshold
			used_threshold_hint = true
	# After a budget miss, cache each visited node's error, distance, and frustum
	# result for this call's retries. A fitting first traversal avoids dictionary
	# overhead; sparse storage follows visited nodes rather than the whole pack.
	var cache_node_metrics := false
	var fit_found := false
	for attempt in MAX_ATTEMPTS:
		wanted.clear()
		work.distances_squared.clear()
		_traverse(pack, pack.root, camera_position, focal_pixels, threshold,
			budget, max_splats, wanted, work, cache_node_metrics)
		if _selection_fits(wanted, budget, max_splats, work.selected_splats):
			fit_found = true
			break
		cache_node_metrics = true
		# Preserve every finite step. Only an exhausted ladder uses the infinite
		# fallback, and it must actually traverse with that threshold.
		if attempt == MAX_ATTEMPTS - 1:
			threshold = INF
			wanted.clear()
			work.distances_squared.clear()
			_traverse(pack, pack.root, camera_position, focal_pixels, threshold,
				budget, max_splats, wanted, work, cache_node_metrics)
			fit_found = _selection_fits(wanted, budget, max_splats, work.selected_splats)
			break
		threshold *= THRESHOLD_GROWTH
	if used_threshold_hint and fit_found:
		var best_threshold := threshold
		work.best_wanted.assign(wanted)
		work.best_selected_splats = work.selected_splats
		work.best_distances_squared.resize(work.distances_squared.size())
		for i in work.distances_squared.size():
			work.best_distances_squared[i] = work.distances_squared[i]
		for _attempt in MAX_ATTEMPTS:
			if best_threshold <= base_threshold:
				break
			var candidate_threshold := maxf(base_threshold, best_threshold / THRESHOLD_GROWTH)
			if candidate_threshold >= best_threshold:
				break
			threshold = candidate_threshold
			wanted.clear()
			work.distances_squared.clear()
			_traverse(pack, pack.root, camera_position, focal_pixels, threshold,
				budget, max_splats, wanted, work, cache_node_metrics)
			if not _selection_fits(wanted, budget, max_splats, work.selected_splats):
				threshold = best_threshold
				wanted.assign(work.best_wanted)
				work.selected_splats = work.best_selected_splats
				work.distances_squared.resize(work.best_distances_squared.size())
				for i in work.best_distances_squared.size():
					work.distances_squared[i] = work.best_distances_squared[i]
				break
			best_threshold = candidate_threshold
			work.best_wanted.assign(wanted)
			work.best_selected_splats = work.selected_splats
			work.best_distances_squared.resize(work.distances_squared.size())
			for i in work.distances_squared.size():
				work.best_distances_squared[i] = work.distances_squared[i]
	last_threshold = threshold
	if is_finite(threshold) and threshold > base_threshold:
		if not _threshold_cache.has(pack_id):
			_threshold_cache_order.append(pack_id)
		_threshold_cache[pack_id] = {
			"threshold": threshold,
			"max_sse": max_sse,
			"budget": budget,
			"max_splats": max_splats,
		}
		while _threshold_cache_order.size() > MAX_THRESHOLD_CACHE_ENTRIES:
			_threshold_cache.erase(_threshold_cache_order.pop_front())
	else:
		_threshold_cache.erase(pack_id)
		_threshold_cache_order.erase(pack_id)
	last_selected_splats = work.selected_splats
	last_splat_budget_overflow = maxi(0, last_selected_splats - max_splats) if max_splats > 0 else 0

	if not sort_result:
		if result.size() != wanted.size():
			result.assign(wanted)
		return

	# Nearest first: the picture fills in from the camera outwards, and when a
	# load queue has to be truncated the far end is what waits.
	# Squared distances keep the same nearest-first order without one sqrt per node.
	var order := _sorted_indices(work.distances_squared)
	result.resize(wanted.size())
	for i in wanted.size():
		result[i] = wanted[order[i]]


static func _traverse(
	pack: GaussianStreamPack,
	start_node: int,
	camera_position: Vector3,
	focal_pixels: float,
	threshold: float,
	budget: int,
	max_splats: int,
	out: Array[int],
	work: SelectionScratch,
	cache_node_metrics: bool
) -> void:
	work.traversal_stack.clear()
	work.selected_splats = 0
	work.traversal_stack.append(start_node)
	while not work.traversal_stack.is_empty():
		var current: int = work.traversal_stack.pop_back()
		var metrics := Vector2(-2.0, -1.0)
		if cache_node_metrics:
			metrics = work.node_metrics.get(current, metrics)
		var error_scale: float = metrics.x
		var distance_squared: float = metrics.y
		if error_scale == -2.0:
			var computed_metrics := _stream_node_metrics(
				camera_position, focal_pixels, pack, current,
				work.plane_coefficients, work.plane_radius_scales)
			error_scale = computed_metrics.x
			distance_squared = computed_metrics.y
			if cache_node_metrics:
				work.node_metrics[current] = computed_metrics
		if error_scale < 0.0:
			continue
		var within_threshold := false
		if error_scale <= 0.0 or threshold == INF:
			within_threshold = true
		elif error_scale == error_scale:
			if distance_squared <= MIN_DISTANCE * MIN_DISTANCE:
				within_threshold = screen_space_error(
					error_scale, sqrt(maxf(distance_squared, 0.0)), 1.0) <= threshold
			else:
				var threshold_distance := error_scale / threshold
				var threshold_distance_squared := threshold_distance * threshold_distance
				var tolerance := maxf(threshold_distance_squared, 1e-12) * 0.000001
				if absf(distance_squared - threshold_distance_squared) <= tolerance:
					within_threshold = screen_space_error(
						error_scale, sqrt(maxf(distance_squared, 0.0)), 1.0) <= threshold
				else:
					within_threshold = distance_squared > threshold_distance_squared
		if within_threshold:
			out.append(current)
			work.selected_splats += maxi(0, int(pack.splat_count[current]))
			work.distances_squared.append(maxf(distance_squared, 0.0))
			if out.size() > budget or (max_splats > 0 and work.selected_splats > max_splats):
				return
			continue
		var descended := false
		for slot in range(7, -1, -1):
			var child := pack.children[current * 8 + slot]
			if child >= 0:
				descended = true
				work.traversal_stack.append(child)
		if not descended:
			out.append(current)
			work.selected_splats += maxi(0, int(pack.splat_count[current]))
			work.distances_squared.append(maxf(distance_squared, 0.0))
			if out.size() > budget or (max_splats > 0 and work.selected_splats > max_splats):
				return


static func _selection_fits(nodes: Array[int], node_budget: int,
		max_splats: int, selected_splats: int) -> bool:
	return nodes.size() <= node_budget and (max_splats <= 0 or selected_splats <= max_splats)


static func _error_within_threshold(error_scale: float, distance_squared: float, threshold: float) -> bool:
	if error_scale <= 0.0 or threshold == INF:
		return true
	if error_scale != error_scale:
		return false
	if distance_squared <= MIN_DISTANCE * MIN_DISTANCE:
		return screen_space_error(error_scale, sqrt(maxf(distance_squared, 0.0)), 1.0) <= threshold
	var threshold_distance := error_scale / threshold
	var threshold_distance_squared := threshold_distance * threshold_distance
	# Keep the original divide/sqrt comparison for values close enough to the
	# boundary that floating-point reassociation could change the selected node.
	var tolerance := maxf(threshold_distance_squared, 1e-12) * 0.000001
	if absf(distance_squared - threshold_distance_squared) <= tolerance:
		return screen_space_error(error_scale, sqrt(maxf(distance_squared, 0.0)), 1.0) <= threshold
	return distance_squared > threshold_distance_squared

## Returns [error scale, distance squared]; a negative error marks a culled node.
static func _stream_node_metrics(
	camera_position: Vector3,
	focal_pixels: float,
	pack: GaussianStreamPack,
	node: int,
	plane_coefficients: PackedVector4Array,
	plane_radius_scales: PackedFloat32Array
) -> Vector2:
	var centre_x: float = pack.centre_x[node]
	var centre_y: float = pack.centre_y[node]
	var centre_z: float = pack.centre_z[node]
	var half_size: float = pack.half_size[node]
	for i in plane_coefficients.size():
		var plane: Vector4 = plane_coefficients[i]
		var signed_centre: float = plane.x * centre_x + plane.y * centre_y \
			+ plane.z * centre_z + plane.w
		var projected_radius: float = plane_radius_scales[i] * half_size
		if signed_centre + projected_radius < 0.0:
			return Vector2(-1.0, -1.0)
	var dx: float = maxf(absf(camera_position.x - centre_x) - half_size, 0.0)
	var dy: float = maxf(absf(camera_position.y - centre_y) - half_size, 0.0)
	var dz: float = maxf(absf(camera_position.z - centre_z) - half_size, 0.0)
	var geometric_error: float = pack.geometric_error[node]
	var error_scale := 0.0 if geometric_error <= 0.0 else geometric_error * focal_pixels
	return Vector2(error_scale, dx * dx + dy * dy + dz * dz)


static func _distance_to_stream_node(camera_position: Vector3, pack: GaussianStreamPack, node: int) -> float:
	var half_size: float = pack.half_size[node]
	var dx: float = maxf(absf(camera_position.x - pack.centre_x[node]) - half_size, 0.0)
	var dy: float = maxf(absf(camera_position.y - pack.centre_y[node]) - half_size, 0.0)
	var dz: float = maxf(absf(camera_position.z - pack.centre_z[node]) - half_size, 0.0)
	return sqrt(dx * dx + dy * dy + dz * dz)


## Short lists keep insertion sort's low overhead; larger frontiers use the
## native O(n log n) sort. Ties retain the original traversal/IO priority.
static func _sorted_indices(values: PackedFloat32Array) -> PackedInt32Array:
	if values.size() <= 64:
		var small := PackedInt32Array()
		small.resize(values.size())
		for i in values.size():
			small[i] = i
		for i in range(1, small.size()):
			var key := small[i]
			var j := i - 1
			while j >= 0 and values[small[j]] > values[key]:
				small[j + 1] = small[j]
				j -= 1
			small[j + 1] = key
		return small
	var value_bytes := values.to_byte_array()
	var keys := PackedInt64Array()
	keys.resize(values.size())
	for i in values.size():
		var value := values[i]
		var bits := value_bytes.decode_u32(i * 4)
		if value < 0.0 or not is_finite(value) or (bits & 0x80000000) != 0:
			return _sorted_indices_fallback(values)
		# Nonnegative finite float bits preserve numeric order; the low word makes ties stable.
		keys[i] = (bits << 32) | i
	keys.sort()
	var packed_order := PackedInt32Array()
	packed_order.resize(values.size())
	for i in values.size():
		packed_order[i] = int(keys[i] & 0xffffffff)
	return packed_order


static func _sorted_indices_fallback(values: PackedFloat32Array) -> PackedInt32Array:
	var order: Array[int] = []
	order.resize(values.size())
	for i in values.size():
		order[i] = i
	order.sort_custom(func(a: int, b: int) -> bool:
		return values[a] < values[b] or (values[a] == values[b] and a < b))
	return PackedInt32Array(order)

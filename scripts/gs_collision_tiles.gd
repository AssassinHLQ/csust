extends RefCounted
## Shared geometry operations for the campus collision baker and its regression.

static func bucket_range(p: Vector3, support: float, halo: float, tile: float) -> Rect2i:
	var lo := Vector2i(floori((p.x - support - halo + 288.0) / tile), floori((p.z - support - halo + 564.0) / tile))
	var hi := Vector2i(floori((p.x + support + halo + 288.0) / tile), floori((p.z + support + halo + 564.0) / tile))
	lo = lo.max(Vector2i.ZERO)
	hi = hi.min(Vector2i(5, 5))
	return Rect2i(lo, (hi - lo + Vector2i.ONE).max(Vector2i.ZERO))

static func clip_faces(faces: PackedVector3Array, core: Rect2) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in range(0, faces.size(), 3):
		var a := faces[i]
		var b := faces[i + 1]
		var c := faces[i + 2]
		var lo := a.min(b).min(c)
		var hi := a.max(b).max(c)
		if hi.x < core.position.x or lo.x > core.end.x or hi.z < core.position.y or lo.z > core.end.y:
			continue
		if lo.x >= core.position.x and hi.x <= core.end.x and lo.z >= core.position.y and hi.z <= core.end.y:
			out.append_array(PackedVector3Array([a, b, c]))
			continue
		var polygon := PackedVector3Array([a, b, c])
		polygon = _clip_plane(polygon, 0, core.position.x, 1.0)
		polygon = _clip_plane(polygon, 0, core.end.x, -1.0)
		polygon = _clip_plane(polygon, 2, core.position.y, 1.0)
		polygon = _clip_plane(polygon, 2, core.end.y, -1.0)
		for k in range(1, polygon.size() - 1):
			if (polygon[k] - polygon[0]).cross(polygon[k + 1] - polygon[0]).length_squared() > 1.0e-12:
				out.append_array(PackedVector3Array([polygon[0], polygon[k], polygon[k + 1]]))
	return out

static func _clip_plane(polygon: PackedVector3Array, axis: int, bound: float, sign_: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	if polygon.is_empty():
		return out
	var previous := polygon[-1]
	var previous_distance := (previous[axis] - bound) * sign_
	for current in polygon:
		var distance := (current[axis] - bound) * sign_
		if (distance >= 0.0) != (previous_distance >= 0.0):
			var intersection := previous.lerp(current, previous_distance / (previous_distance - distance))
			intersection[axis] = bound
			out.append(intersection)
		if distance >= 0.0:
			out.append(current)
		previous = current
		previous_distance = distance
	return out

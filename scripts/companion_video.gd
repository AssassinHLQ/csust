extends VideoStreamPlayer

const MASK_SHADER := preload("res://assets/companion_video/alpha_mask.gdshader")
const VIDEO_DIR := "res://assets/companion_video"


static func clip_path(clip: String) -> String:
	return VIDEO_DIR.path_join(clip + ".ogv")


func play_clip(clip: String) -> bool:
	var path: String = clip_path(clip)
	if not ResourceLoader.exists(path, "VideoStream"):
		return false
	stream = load(path) as VideoStream
	if stream == null:
		return false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	expand = true
	loop = true
	var mask := ShaderMaterial.new()
	mask.shader = MASK_SHADER
	material = mask
	play()
	return true


func fit_in(box: Rect2, alignment: Vector2) -> void:
	var video_texture: Texture2D = get_video_texture()
	if video_texture == null:
		return
	var dimensions: Vector2 = video_texture.get_size() * Vector2(0.5, 1.0)
	if dimensions.x <= 0.0 or dimensions.y <= 0.0:
		return
	size = dimensions * minf(box.size.x / dimensions.x, box.size.y / dimensions.y)
	position = box.position + (box.size - size) * alignment

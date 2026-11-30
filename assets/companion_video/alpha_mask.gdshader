shader_type canvas_item;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	// Clamp to texel centers so bilinear filtering never crosses the seam.
	float half_texel = TEXTURE_PIXEL_SIZE.x * 0.5;
	float x = clamp(UV.x * 0.5, half_texel, 0.5 - half_texel);
	vec3 rgb = texture(TEXTURE, vec2(x, UV.y)).rgb;
	float mask = texture(TEXTURE, vec2(x + 0.5, UV.y)).r;
	// Snap near-black and near-white values left by video compression.
	float alpha = clamp((mask - 0.02) / 0.96, 0.0, 1.0);
	COLOR = tint * vec4(rgb, alpha);
}

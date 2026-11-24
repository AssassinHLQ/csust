shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

uniform float phase_strength : hint_range(0.0, 2.0) = 1.0;
uniform vec4 core_color : source_color = vec4(0.22, 0.025, 0.12, 1.0);
uniform vec4 accent_color : source_color = vec4(1.0, 0.68, 0.44, 1.0);

float ring_line(float radius, float center, float width) {
	return 1.0 - smoothstep(width, width * 2.4, abs(radius - center));
}

float arc_segment(float angle, float count, float fill, float offset) {
	float cell = fract((angle + offset) * count / 6.2831853);
	return smoothstep(0.035, 0.11, cell) * (1.0 - smoothstep(fill, fill + 0.055, cell));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float radius = length(p);
	if (radius > 1.0) {
		discard;
	}
	float angle = atan(p.y, p.x);
	float spin = TIME * 0.045;
	float reverse_spin = -TIME * 0.026;
	float outer_arc = ring_line(radius, 0.92, 0.006)
		* arc_segment(angle, 32.0, 0.78, spin);
	float middle_arc = ring_line(radius, 0.72, 0.005)
		* arc_segment(angle, 16.0, 0.66, reverse_spin);
	float inner_ring = ring_line(radius, 0.24, 0.006);
	float ticks = (1.0 - smoothstep(0.014, 0.032, abs(sin(angle * 24.0))))
		* ring_line(radius, 0.82, 0.024);
	float spokes = (1.0 - smoothstep(0.014, 0.034, abs(sin(angle * 12.0 + spin))))
		* smoothstep(0.31, 0.36, radius) * (1.0 - smoothstep(0.56, 0.61, radius));
	float glyph_band = ring_line(radius, 0.47, 0.005)
		* arc_segment(angle, 12.0, 0.42, reverse_spin);
	float center_star = (1.0 - smoothstep(0.018, 0.042, abs(sin(angle * 4.0 + spin))))
		* smoothstep(0.06, 0.10, radius) * (1.0 - smoothstep(0.19, 0.23, radius));
	float marks = outer_arc + middle_arc * 0.78 + ticks * 0.72 + spokes * 0.42
		+ glyph_band * 0.86 + inner_ring * 0.72 + center_star * 0.4;
	float pulse = 0.78 + 0.22 * sin(TIME * 2.0 - radius * 8.0);
	float ink = clamp(marks, 0.0, 1.0);
	float center_fill = (1.0 - smoothstep(0.12, 0.74, radius)) * 0.006;
	float alpha = clamp((center_fill + ink * 0.26) * phase_strength * pulse, 0.0, 0.48);
	vec3 color = mix(core_color.rgb, accent_color.rgb, clamp(ticks + glyph_band + center_star, 0.0, 1.0));
	ALBEDO = color * (0.52 + ink * 0.42);
	EMISSION = accent_color.rgb * ink * (0.18 + 0.14 * pulse) * phase_strength;
	ALPHA = alpha;
}

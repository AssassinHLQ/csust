shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;

uniform float intensity : hint_range(0.0, 2.0) = 1.0;
uniform vec3 rift_color : source_color = vec3(1.0, 0.025, 0.012);

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float y = p.y;
	float envelope = smoothstep(-1.0, -0.78, y) * (1.0 - smoothstep(0.72, 1.0, y));
	float bend = 0.11 * sin(y * 7.5 + TIME * 1.8) + 0.035 * sin(y * 23.0 - TIME * 2.7);
	float width = 0.14 + 0.045 * sin(y * 12.0 + TIME * 1.3);
	float distance_to_cut = abs(p.x - bend);
	float core = 1.0 - smoothstep(0.012, 0.045, distance_to_cut);
	float inner_glow = 1.0 - smoothstep(width, width + 0.06, distance_to_cut);
	float outer_glow = 1.0 - smoothstep(width + 0.08, width + 0.27, distance_to_cut);
	float teeth = step(0.60, fract((y * 15.0 + sin(y * 9.0 + TIME)) * 0.5));
	float side_sparks = teeth * outer_glow * step(0.18, abs(p.x - bend));
	float alpha = clamp((core * 0.95 + inner_glow * 0.42 + side_sparks * 0.22)
		* envelope * intensity, 0.0, 0.95);
	vec3 color = mix(rift_color, vec3(1.0, 0.20, 0.11), core * 0.82);
	ALBEDO = color * 0.25;
	EMISSION = color * intensity * (0.55 + core * 2.2);
	ALPHA = alpha;
}

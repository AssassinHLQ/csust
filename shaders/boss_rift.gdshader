shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;

uniform float intensity : hint_range(0.0, 2.0) = 1.0;
uniform vec3 rift_color : source_color = vec3(1.0, 0.035, 0.018);

void fragment() {
	float u = UV.x * 6.2831853;
	float v = UV.y;
	float sweep = u + sin(v * 18.0 - TIME * 2.1) * 0.12 + TIME * 0.32;
	float filaments = pow(max(0.0, sin(sweep * 11.0)), 9.0);
	float fracture = pow(max(0.0, sin(sweep * 3.0 + sin(v * 25.0) * 0.65)), 4.0);
	float vertical = pow(abs(sin(u * 17.0 + sin(v * 9.0) * 0.45)), 3.0);
	float ends = smoothstep(0.0, 0.13, v) * (1.0 - smoothstep(0.72, 1.0, v));
	float pulse = 0.62 + 0.38 * sin(TIME * 4.0 - v * 14.0);
	float alpha = clamp((filaments * 0.62 + fracture * 0.58 + vertical * 0.22)
		* ends * pulse * intensity, 0.0, 0.9);
	vec3 color = rift_color * (0.72 + filaments * 1.9 + fracture * 1.15);
	ALBEDO = color * 0.2;
	EMISSION = color * intensity;
	ALPHA = alpha;
}

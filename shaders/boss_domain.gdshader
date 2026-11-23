shader_type spatial;
render_mode unshaded, cull_disabled, blend_add;

uniform float phase_strength : hint_range(0.0, 2.0) = 1.0;
uniform vec4 core_color : source_color = vec4(0.85, 0.018, 0.035, 1.0);
uniform vec4 edge_color : source_color = vec4(1.0, 0.16, 0.075, 1.0);

float line(float value, float center, float width) {
	return 1.0 - smoothstep(width, width * 2.5, abs(value - center));
}

float hash(float value) {
	return fract(sin(value * 127.1 + 311.7) * 43758.5453);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float radius = length(p);
	float angle = atan(p.y, p.x);
	float spin = TIME * 0.035;
	float sector = fract((angle + spin) * 28.0 / 6.2831853);
	float sector_edge = min(sector, 1.0 - sector);
	float radial_noise = hash(floor((angle + spin) * 28.0 / 6.2831853));
	float crack_end = 0.47 + radial_noise * 0.46;
	float crack_gate = smoothstep(0.12, 0.23, radius)
		* (1.0 - smoothstep(crack_end - 0.035, crack_end + 0.02, radius));
	float crack = (1.0 - smoothstep(0.006, 0.026 + radial_noise * 0.012, sector_edge)) * crack_gate;
	float branches = line(sin(angle * 56.0 + radius * 24.0), 0.0, 0.028)
		* smoothstep(0.27, 0.39, radius) * (1.0 - smoothstep(0.76, 0.86, radius));
	float outer_arc = line(radius, 0.91, 0.0032)
		* step(0.13, fract((angle + spin) * 13.0 / 6.2831853))
		* step(fract((angle + spin) * 13.0 / 6.2831853), 0.83);
	float inner_arc = line(radius, 0.17, 0.004);
	float rune_ring = line(radius, 0.63, 0.004)
		* (1.0 - smoothstep(0.12, 0.20, sector_edge));
	float pulse = 0.62 + 0.38 * sin(TIME * 1.6 - radius * 11.0);
	float marks = crack * 1.05 + branches * 0.27 + outer_arc * 0.40
		+ inner_arc * 0.36 + rune_ring * 0.32;
	float center_haze = (1.0 - smoothstep(0.0, 0.20, radius)) * 0.035;
	float alpha = clamp((marks * pulse + center_haze) * phase_strength, 0.0, 0.84);
	vec3 color = mix(core_color.rgb, edge_color.rgb, clamp(crack + outer_arc, 0.0, 1.0));
	ALBEDO = color * 0.42;
	EMISSION = color * (0.16 + marks * 0.68) * phase_strength;
	ALPHA = alpha;
}

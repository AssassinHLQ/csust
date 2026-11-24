shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;

// 砸击地面预警圈。
//
// 为什么不用 StandardMaterial3D：
//   那边 `emission` **不吃 alpha**（自发光是加色，透明度管不着），
//   不开自发光又会在暗场里几乎看不见；实测第一版画出来是一块**实心红饼**
//   （出图 `_final_phase/9_telegraph.png`），根本不是"预警范围"。
// 这里：ALBEDO 直接 >1 让辉光接住，ALPHA 自己压，边上再亮一圈当边界。

uniform vec4 color : source_color = vec4(1.0, 0.16, 0.10, 1.0);
uniform float alpha = 0.30;
uniform float edge_width = 0.10;
uniform float pulse = 0.0;
uniform int style = 0;

float ring_line(float radius, float center, float width) {
	return 1.0 - smoothstep(width, width * 2.6, abs(radius - center));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	if (r > 1.0) {
		discard;
	}
	float sector = fract(a * 24.0 / 6.2831853);
	float segment = smoothstep(0.035, 0.10, sector)
		* (1.0 - smoothstep(0.74, 0.82, sector));
	float outer = ring_line(r, 0.93, edge_width * 0.26) * segment;
	float ticks = (1.0 - smoothstep(0.014, 0.03, abs(sin(a * 16.0))))
		* ring_line(r, 0.84, 0.032);
	float marks = outer + ticks * 0.75;
	if (style == 1) {
		float crosshair = (1.0 - smoothstep(0.018, 0.045, abs(sin(a * 4.0))))
			* smoothstep(0.40, 0.48, r) * (1.0 - smoothstep(0.72, 0.79, r));
		marks += ring_line(r, 0.31, 0.014) * 0.76 + crosshair * 0.42;
	} else if (style == 2) {
		float wedges = ring_line(r, 0.64, 0.012)
			* (1.0 - smoothstep(0.63, 0.72, fract(a * 10.0 / 6.2831853)));
		marks += ring_line(r, 0.27, 0.014) * 0.72 + wedges * 0.9;
	} else if (style == 3) {
		float rays = (1.0 - smoothstep(0.018, 0.04, abs(sin(a * 6.0))))
			* smoothstep(0.30, 0.38, r) * (1.0 - smoothstep(0.74, 0.82, r));
		marks += ring_line(r, 0.22, 0.012) + rays * 0.48;
	} else if (style == 4) {
		float spiral = 1.0 - smoothstep(0.022, 0.06,
			abs(fract(a * 1.8 / 6.2831853 - r * 1.35 - TIME * 0.16) - 0.5));
		marks += spiral * smoothstep(0.12, 0.24, r) * (1.0 - smoothstep(0.70, 0.82, r));
		marks += ring_line(r, 0.78, 0.012) * segment;
	} else if (style == 5) {
		float wave_a = ring_line(r, 0.20 + pulse * 0.24, 0.016);
		float wave_b = ring_line(r, 0.54 + pulse * 0.24, 0.014);
		marks += wave_a + wave_b + ring_line(r, 0.12, 0.010);
	}
	float fill = alpha * (0.025 + 0.02 * pulse);
	ALBEDO = color.rgb * (0.72 + marks * 0.50);
	EMISSION = color.rgb * marks * (0.18 + pulse * 0.10);
	ALPHA = clamp(fill + marks * 0.34, 0.0, 0.62);
}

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

float ring(float radius, float center, float width) {
	return 1.0 - smoothstep(width, width * 2.6, abs(radius - center));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	if (r > 1.0) {
		discard;
	}
	float rim = ring(r, 0.94, edge_width * 0.35);
	float marks = rim * 0.7;
	if (style == 1) {
		float dash = step(0.16, fract(a * 12.0 / 6.2831853))
			* step(fract(a * 12.0 / 6.2831853), 0.82);
		marks += ring(r, 0.32, 0.018) * 0.8 + ring(r, 0.78, 0.012) * dash;
		marks += (1.0 - smoothstep(0.025, 0.07, abs(sin(a * 8.0))))
			* smoothstep(0.34, 0.43, r) * (1.0 - smoothstep(0.72, 0.82, r)) * 0.32;
	} else if (style == 2) {
		float seg = step(0.12, fract(a * 20.0 / 6.2831853))
			* step(fract(a * 20.0 / 6.2831853), 0.70);
		marks += ring(r, 0.28, 0.016) * seg + ring(r, 0.58, 0.012) * (1.0 - seg * 0.35);
		marks += ring(r, 0.84, 0.010) * step(0.5, fract(a * 36.0 / 6.2831853));
	} else if (style == 3) {
		float cross = min(abs(sin(a * 16.0)), abs(cos(a * 16.0)));
		marks += ring(r, 0.22, 0.014) + ring(r, 0.61, 0.014) * (1.0 - smoothstep(0.02, 0.08, cross));
		marks += (1.0 - smoothstep(0.018, 0.05, cross))
			* smoothstep(0.20, 0.30, r) * (1.0 - smoothstep(0.60, 0.72, r)) * 0.34;
	} else if (style == 4) {
		float spiral = 1.0 - smoothstep(0.018, 0.055,
			abs(fract(a * 2.2 / 6.2831853 - r * 1.6 - TIME * 0.12) - 0.5));
		marks += spiral * smoothstep(0.12, 0.28, r) * (1.0 - smoothstep(0.80, 0.98, r));
		marks += ring(r, 0.76, 0.014) * step(0.18, fract(a * 10.0 / 6.2831853));
	} else if (style == 5) {
		float wave_a = ring(r, 0.25 + pulse * 0.24, 0.018);
		float wave_b = ring(r, 0.55 + pulse * 0.24, 0.016);
		marks += wave_a + wave_b + ring(r, 0.18, 0.012);
	}
	float fill = alpha * (0.42 + 0.3 * pulse);
	ALBEDO = color.rgb * (0.8 + marks * 1.35 + pulse * 0.15);
	ALPHA = clamp(fill + marks * 0.42, 0.0, 1.0);
}

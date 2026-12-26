shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

// Flama procedural del Camp dels Vàndalos: cada llengua de foc té el seu
// propi material (fase, velocitat i flexió) i es mou amb TIME. La forma es
// trenca per la punta amb soroll i el nucli crema més blanc que la vora.

uniform float phase = 0.0;
uniform float speed = 1.8;
uniform float bend = 0.12;
uniform float intensity = 1.45;
uniform float seed = 0.37;
uniform vec3 col_core : source_color = vec3(1.0, 0.76, 0.30);
uniform vec3 col_mid : source_color = vec3(1.0, 0.34, 0.055);
uniform vec3 col_edge : source_color = vec3(0.52, 0.04, 0.008);

varying float flame_v;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void vertex() {
	float h = clamp(VERTEX.y, 0.0, 2.0);
	float t = TIME * speed + phase + seed * 19.0;
	float sway = sin(t + h * 3.2) * 0.55 + sin(t * 2.17 + h * 6.1 + seed * 7.0) * 0.28;
	VERTEX.x += sway * bend * h * h;
	VERTEX.z += cos(t * 0.87 + 1.1 + h * 4.3 + seed * 5.0) * bend * 0.55 * h * h;
	VERTEX.y += sin(t * 1.7 + seed * 3.0) * 0.035 * h;
	flame_v = clamp(VERTEX.y, 0.0, 1.5);
}

void fragment() {
	float t = TIME * speed + phase + seed * 11.0;
	// Coordenada vertical esmolada i remoguda per dalt.
	float y_base = clamp(flame_v, 0.0, 1.0);
	float n1 = vnoise(vec2(y_base * 3.2 - t * 1.35, seed * 7.0 + UV.x * 2.0));
	float n2 = vnoise(vec2(y_base * 6.5 - t * 2.6, UV.x * 4.0 + seed * 13.0));
	float y = clamp(y_base + (n1 - 0.5) * 0.28 * y_base, 0.0, 1.0);
	float tip = 1.0 - smoothstep(0.42, 0.98, y + (n2 - 0.5) * 0.42);
	float base_fade = smoothstep(0.0, 0.12, y_base);
	float facing = clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0);
	float body = mix(0.32, 0.9, pow(facing, 0.6));
	vec3 col = mix(col_edge, col_mid, smoothstep(0.04, 0.42, y));
	col = mix(col, col_core, smoothstep(0.38, 0.82, y) * (0.42 + 0.42 * facing));
	float pulse = 0.84 + 0.2 * sin(t * 3.3 + n1 * 5.0);
	ALBEDO = col * intensity * pulse;
	ALPHA = clamp(base_fade * tip * body * (0.45 + 0.55 * n2), 0.0, 1.0);
}

shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled;

// Foc del Camp dels Vàndalos sobre un pla que gira amb la càmera (només
// l'eix vertical). El soroll puja amb TIME i mossega la silueta: compacta a la
// base, esfilagarsada a la punta. El cos tapa una mica el fons (premultiplicat)
// perquè de dia, contra el cel, no quedi rentat.

uniform float intensity = 1.5;
uniform float speed = 1.0;
instance uniform float seed = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	return vnoise(p) * 0.55 + vnoise(p * 2.1 + 3.7) * 0.29 + vnoise(p * 4.3 + 9.1) * 0.16;
}

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	vec2 to_cam = INV_VIEW_MATRIX[3].xz - origin.xz;
	to_cam /= max(length(to_cam), 0.001);
	vec3 side = vec3(to_cam.y, 0.0, -to_cam.x);
	mat4 facing = mat4(vec4(side, 0.0), vec4(0.0, 1.0, 0.0, 0.0),
		vec4(to_cam.x, 0.0, to_cam.y, 0.0), vec4(origin, 1.0));
	MODELVIEW_MATRIX = VIEW_MATRIX * facing;
}

void fragment() {
	float t = TIME * speed + seed * 5.3;
	float y = 1.0 - UV.y;
	float x = (UV.x - 0.5) * 2.0;
	// Gronxada general i ondulació que creix amb l'alçada.
	x += (vnoise(vec2(t * 0.9, seed)) - 0.5) * 0.42 * y;
	x += (fbm(vec2(x * 1.6 + seed, y * 2.2 - t * 1.7)) - 0.5) * 1.05 * smoothstep(0.03, 0.75, y);
	// Silueta: panxa baixa i punta que s'estreny.
	float width = 0.62 * pow(max(1.0 - y, 0.0), 0.72) * (0.72 + 0.9 * smoothstep(0.0, 0.16, y) - 0.45 * y);
	float shape = 1.0 - abs(x) / max(width, 0.001);
	// Llengües: soroll estirat en vertical que mossega de baix a dalt.
	float tongues = fbm(vec2(x * 3.6 + seed * 2.0, y * 2.6 - t * 2.5));
	float heat = shape + (tongues - 0.50) * (0.7 + 2.6 * y) - 0.42 * y * y;
	heat *= smoothstep(0.0, 0.07, y) * smoothstep(1.0, 0.86, y);
	float body = smoothstep(0.02, 0.34, heat);
	// Cap llengua no ha d'arribar al caire del quad: sense aquest tall, les
	// vores del pla es veien com un requadre taronja al voltant de la flama.
	body *= smoothstep(1.0, 0.70, abs(x));
	float core = smoothstep(0.30, 1.0, heat) * (1.0 - 0.55 * y);
	vec3 col = mix(vec3(0.78, 0.075, 0.008), vec3(1.0, 0.30, 0.030), smoothstep(0.06, 0.42, heat));
	col = mix(col, vec3(1.0, 0.66, 0.20), core);
	float flicker = 0.88 + 0.24 * vnoise(vec2(t * 5.0, seed * 3.0));
	ALPHA = body * (0.45 + 0.35 * core);
	if (ALPHA < 0.004) {
		discard;
	}
	// `blend_premul_alpha` suma ALBEDO tal qual: ha d'anar premultiplicat per
	// ALPHA, si no les zones febles de la vora renten tot el quad de taronja.
	ALBEDO = col * intensity * (0.75 + 1.25 * core) * flicker * ALPHA;
}

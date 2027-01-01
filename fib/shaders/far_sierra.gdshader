shader_type spatial;
render_mode fog_disabled, cull_disabled;
// Serra de fons (`caos_horta.gd`): roca als vessants drets, matoll i pinedes als suaus, clapes
// de terra i, si cal, neu a dalt. La boirina de la distància va aquí, perquè la boira del lloc la taparia tota.

uniform sampler2D mask : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 haze : source_color = vec3(0.50, 0.53, 0.57);
uniform float haze_low = 0.80;
uniform float haze_high = 0.42;
uniform float top = 90.0;
uniform float snow = 2.0;
uniform vec3 rock : source_color = vec3(0.47, 0.42, 0.36);
uniform vec3 soil : source_color = vec3(0.50, 0.39, 0.27);
uniform vec3 scrub : source_color = vec3(0.24, 0.27, 0.15);

varying vec3 wpos;
varying vec3 wn;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

vec4 read(float s) {
	vec3 w = abs(normalize(wn));
	w = pow(w, vec3(3.0));
	w /= w.x + w.y + w.z;
	return texture(mask, wpos.zy * s) * w.x + texture(mask, wpos.xz * s) * w.y + texture(mask, wpos.xy * s) * w.z;
}

void fragment() {
	vec4 big = read(0.0035);
	vec4 mid = read(0.014);
	vec4 fine = read(0.055);
	vec3 n = normalize(wn);
	float up = clamp(wpos.y / top, 0.0, 1.0);
	float steep = 1.0 - smoothstep(0.50, 0.82, n.y + (mid.r - 0.5) * 0.5);
	float green = smoothstep(0.46, 0.60, big.g * 0.4 + mid.g * 0.4 + fine.g * 0.2 - up * 0.10) * (1.0 - steep * 0.75);
	vec3 base = mix(soil, rock * (0.75 + 0.5 * mid.a), max(steep, smoothstep(0.55, 0.9, up) * 0.7));
	base = mix(base, scrub * (0.6 + 0.8 * fine.r), green * 0.9);
	base *= 0.68 + 0.64 * fine.g;
	base = mix(base, vec3(0.86, 0.88, 0.92), smoothstep(snow - 0.10, snow + 0.06, up + (mid.r - 0.5) * 0.35 - steep * 0.12));
	// Relleu fi: el gradient de la textura, que a aquesta distància fa de barranc petit.
	float e = 2.2;
	float gx = texture(mask, (wpos.xz + vec2(e, 0.0)) * 0.014).r - texture(mask, (wpos.xz - vec2(e, 0.0)) * 0.014).r;
	float gz = texture(mask, (wpos.xz + vec2(0.0, e)) * 0.014).r - texture(mask, (wpos.xz - vec2(0.0, e)) * 0.014).r;
	vec3 bent = normalize(n - vec3(gx, 0.0, gz) * 1.6);
	float far = mix(haze_low, haze_high, smoothstep(0.0, 0.75, up));
	ALBEDO = mix(base, haze, far);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	NORMAL = normalize((VIEW_MATRIX * vec4(FRONT_FACING ? bent : -bent, 0.0)).xyz);
}

shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Xapa pintada i abandonada a la intempèrie: pintura cremada pel sol per sobre,
// òxid que menja des de baix i des de les vores, i pols a les cares planes.
// Tot en espai món, perquè `StaticBatcher` fusiona els cotxes.
// COLOR: R aresta, G brutícia baixa, B variació, A oclusió cuita.

uniform sampler2D rust_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rust_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 paint_color : source_color = vec3(0.55, 0.52, 0.44);
uniform vec3 bleach_color : source_color = vec3(0.72, 0.69, 0.62);
uniform vec3 dust_color : source_color = vec3(0.46, 0.40, 0.31);
uniform float rust_amount : hint_range(0.0, 1.0) = 0.42;
uniform float dust_amount : hint_range(0.0, 1.0) = 0.55;
uniform float rust_scale = 1.1;
uniform float weather_wetness : hint_range(0.0, 1.0) = 0.0;

varying vec3 world_pos;
varying vec3 world_normal;
varying vec4 masks;

float _hash(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

float _noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(_hash(i), _hash(i + vec3(1, 0, 0)), f.x),
			mix(_hash(i + vec3(0, 1, 0)), _hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(_hash(i + vec3(0, 0, 1)), _hash(i + vec3(1, 0, 1)), f.x),
			mix(_hash(i + vec3(0, 1, 1)), _hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
	masks = COLOR;
}

void fragment() {
	vec3 n = normalize(world_normal);
	vec3 a = abs(n);
	vec2 uv = (a.y > a.x && a.y > a.z ? world_pos.xz : (a.x > a.z ? world_pos.zy : world_pos.xy)) * rust_scale;
	vec3 rust = texture(rust_albedo, uv).rgb;
	vec2 bump = texture(rust_normal, uv).xy * 2.0 - 1.0;

	float large = _noise(world_pos * 2.1 + 3.7);
	float mid = _noise(world_pos * 7.5);
	float fine = _noise(world_pos * 34.0);
	float up = clamp(n.y, 0.0, 1.0);
	float ao = mix(0.35, 1.0, masks.a);

	// Òxid: taques grans, més a baix, a les vores i als racons.
	float field = large * 0.46 + mid * 0.24 + fine * 0.18 + _noise(world_pos * 90.0) * 0.12;
	float push = masks.g * 0.20 + masks.r * 0.13 + (1.0 - masks.a) * 0.10 + up * 0.05;
	float limit = 0.90 - rust_amount * 0.62;
	float corroded = smoothstep(limit - 0.02, limit + 0.06, field + push);
	float halo = smoothstep(limit - 0.11, limit, field + push) * (1.0 - corroded);
	// Regalims: soroll estirat en vertical a les cares dretes.
	float streak = smoothstep(0.60, 0.80, _noise(vec3(world_pos.x * 15.0, world_pos.y * 1.3, world_pos.z * 15.0)))
		* (1.0 - up) * 0.55;

	vec3 paint = mix(paint_color, bleach_color, clamp(up * 0.75 + (large - 0.5) * 0.5, 0.0, 0.85));
	paint *= mix(0.86, 1.08, mid);
	paint = mix(paint, vec3(0.20, 0.10, 0.05), halo * 0.75 + streak * 0.5);
	vec3 base = mix(paint, rust * mix(vec3(0.34, 0.24, 0.20), vec3(0.50, 0.37, 0.30), fine), corroded);

	float dust = clamp((up * up * 0.95 + masks.g * 0.35) * smoothstep(0.28, 0.72, large * 0.5 + fine * 0.2 + mid * 0.3 + up * 0.1)
		* dust_amount, 0.0, 1.0) * (1.0 - weather_wetness);
	base = mix(base, dust_color, dust);
	base *= mix(1.0, 0.72, weather_wetness * 0.8) * mix(0.55, 1.0, ao);

	float rough = mix(mix(0.42, 0.66, up), 0.92, corroded);
	rough = mix(rough, 0.95, dust);
	ALBEDO = base;
	ROUGHNESS = mix(rough, 0.18, weather_wetness * 0.7);
	METALLIC = 0.0;
	AO = ao;
	float relief = mix(0.05, 0.75, corroded);
	vec3 offset = a.y > a.x && a.y > a.z ? vec3(bump.x, 0.0, bump.y)
		: (a.x > a.z ? vec3(0.0, bump.y, bump.x) : vec3(bump.x, bump.y, 0.0));
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(n + offset * relief), 0.0)).xyz);
}

shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

// Asfalt vell en espai món: gra a mida real, taques i apedaçats a escala de
// metres, clivelles i bassals localitzats que creixen amb la pluja.
// Projecció per eix dominant (una sola mostra per textura): les calçades són
// planes i no cal el triplanar complet de `hero_pbr`.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

// Multiplicador de l'albedo: la textura és molt fosca (~0,03 lineal) i un
// asfalt vell i sec ronda 0,06.
uniform vec3 tint = vec3(1.62, 1.82, 2.15);
uniform vec3 dust_color : source_color = vec3(0.33, 0.31, 0.28);
uniform float dust_amount : hint_range(0.0, 1.0) = 0.16;
uniform float uv_scale = 0.5;
uniform float normal_strength = 0.7;
uniform float roughness_dry = 0.9;
// Humitat del clima (0..1); l'escriu `SkyWeather`, igual que a `hero_pbr`.
uniform float weather_wetness : hint_range(0.0, 1.0) = 0.0;

varying vec3 world_pos;
varying vec3 world_normal;

float _hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float _noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(_hash(i), _hash(i + vec2(1.0, 0.0)), f.x),
		mix(_hash(i + vec2(0.0, 1.0)), _hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec3 n = normalize(world_normal);
	vec3 to_camera = CAMERA_POSITION_WORLD - world_pos;
	n = dot(n, to_camera) < 0.0 ? -n : n;
	vec3 a = abs(n);
	bool flat_top = a.y >= a.x && a.y >= a.z;
	vec2 m = flat_top ? world_pos.xz : (a.x > a.z ? world_pos.zy : world_pos.xy);
	vec2 uv = m * uv_scale;

	vec3 grain = texture(albedo_tex, uv).rgb;
	vec3 orm = texture(orm_tex, uv).rgb;
	vec2 bump = (texture(normal_tex, uv).xy * 2.0 - 1.0) * normal_strength;
	// La mateixa textura molt més gran i girada dona clivelles llargues i trenca
	// la repetició del gra.
	const mat2 ROT = mat2(vec2(0.8, -0.6), vec2(0.6, 0.8));
	float veins = texture(orm_tex, ROT * uv * 0.13).g;
	float cracks = 1.0 - smoothstep(0.27, 0.36, veins);

	float patches = _noise(m * 0.16) * 0.6 + _noise(m * 0.55 + 7.3) * 0.4;
	float dust = smoothstep(0.42, 0.85, _noise(m * 0.34 + 21.7) * 0.7 + orm.g * 0.45) * dust_amount;

	// Les taques fosques de la textura es repeteixen cada 2 m: se'n rebaixa el
	// contrast i les substitueix el soroll, que no es repeteix.
	const vec3 MEAN = vec3(0.030, 0.030, 0.025);
	vec3 base = mix(MEAN, grain, 0.45) * tint * mix(0.70, 1.30, patches);
	base *= mix(1.0, 0.62, cracks);
	base = mix(base, dust_color, dust);
	float rough = clamp(roughness_dry + (orm.g - 0.46) * 0.5, 0.5, 1.0);

	// Bassals: només a les zones baixes del soroll. En sec no n'hi ha.
	float basin = _noise(m * 0.30 + 3.1) * 0.62 + _noise(m * 1.1 + 11.9) * 0.27
		+ (1.0 - orm.g) * 0.16;
	float level = mix(1.0, 0.68, weather_wetness);
	float puddle = flat_top && weather_wetness > 0.01
		? smoothstep(level, level + 0.05, basin) : 0.0;
	float damp = clamp(weather_wetness * 0.75 + smoothstep(level - 0.14, level, basin) * weather_wetness, 0.0, 1.0);
	base *= mix(1.0, 0.55, max(damp, puddle));
	rough = mix(rough, rough * 0.62, damp);
	rough = mix(rough, 0.06, puddle);
	bump *= 1.0 - puddle;

	vec3 offset = flat_top ? vec3(bump.x, 0.0, bump.y)
		: (a.x > a.z ? vec3(0.0, bump.y, bump.x) : vec3(bump.x, bump.y, 0.0));

	ALBEDO = clamp(base, vec3(0.0), vec3(1.0));
	ROUGHNESS = rough;
	METALLIC = 0.0;
	SPECULAR = mix(0.35, 0.5, puddle);
	AO = mix(orm.r, 1.0, puddle);
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(n + offset), 0.0)).xyz);
}

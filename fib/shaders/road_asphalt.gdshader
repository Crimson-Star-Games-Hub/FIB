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

// Pedaços, esquerdes segellades i taques d'oli dels carrers d'El Raso.
uniform float street_detail : hint_range(0.0, 1.0) = 0.0;
// Pintura vial i cuneta d'un carrer recte centrat a X = 0 (Carrer Major).
uniform float street_marks : hint_range(0.0, 1.0) = 0.0;
// Pas de vianants: Z inicial i final al món (iguals, cap).
uniform vec2 crossing_z = vec2(0.0);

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
	if (street_detail > 0.0 && flat_top) {
		float pixel = max(length(dFdx(m)), length(dFdy(m)));
		float fine = _noise(m * 9.0);
		// Apedaçats rectangulars de rases i forats, amb la junta segellada.
		vec2 cell = floor(m / vec2(4.6, 6.2));
		float pick = _hash(cell + 13.0);
		if (pick > 0.52) {
			vec2 center = (cell + 0.3 + 0.4 * vec2(_hash(cell + 2.0), _hash(cell + 5.0))) * vec2(4.6, 6.2);
			vec2 half_size = vec2(0.45 + 1.0 * _hash(cell + 7.0), 0.5 + 1.7 * _hash(cell + 9.0));
			vec2 q = abs(m - center + (vec2(_noise(m * 3.0), _noise(m * 3.0 + 8.0)) - 0.5) * 0.05) - half_size;
			float d = max(q.x, q.y);
			float inside = 1.0 - smoothstep(0.0, max(pixel, 0.01), d);
			float seal = 1.0 - smoothstep(0.025, 0.025 + max(pixel, 0.012), abs(d));
			base = mix(base, base * mix(0.55, 0.82, pick * 2.0 - 1.0) + 0.004, inside);
			base = mix(base, vec3(0.010), seal * mix(0.35, 0.75, smoothstep(0.2, 0.6, fine)));
			rough = mix(rough, 0.62, seal * 0.6);
		}
		// Esquerdes llargues tapades amb quitrà.
		float path = abs(_noise(m * vec2(0.42, 0.16) + 31.0) * 0.75 + _noise(m * 1.3) * 0.18 + fine * 0.02 - 0.47);
		float slope = max(fwidth(path), 0.0004);
		float tar = (1.0 - smoothstep(0.0055, 0.0055 + slope * 1.5, path)) * smoothstep(0.40, 0.52, _noise(m * 0.23 + 4.0));
		base = mix(base, vec3(0.011), tar * 0.85);
		rough = mix(rough, 0.55, tar);
		// Pintura vial, menjada per les rodes i les esquerdes.
		float along = abs(fract(m.y / 7.5) - 0.5) * 7.5;
		float dash_z = (floor(m.y / 7.5) + 0.5) * 7.5;
		float paint = step(abs(m.x), 0.06) * step(along, 1.5)
			* step(3.0, max(crossing_z.x - dash_z, dash_z - crossing_z.y));
		if (m.y > crossing_z.x && m.y < crossing_z.y) {
			paint = step(fract(m.x + 0.25), 0.5) * step(abs(m.x), 6.5);
		} else if (abs(m.y - crossing_z.y - 1.1) < 0.2 && crossing_z.y > crossing_z.x) {
			paint = step(0.3, m.x) * step(m.x, 6.8);
		}
		float worn = smoothstep(0.42, 0.62, fine * 0.35 + _noise(m * 1.7 + 6.0) * 0.45 + (1.0 - orm.g) * 0.35);
		base = mix(base, vec3(0.42, 0.41, 0.37), paint * worn * (1.0 - tar) * 0.85 * street_marks);
		// Oli i sorra acumulada a les vores.
		base *= 1.0 - 0.45 * smoothstep(0.66, 0.80, _noise(m * 0.8 + 60.0));
		float gutter = smoothstep(6.0, 7.4, abs(m.x)) * smoothstep(0.25, 0.7, _noise(m * 1.1 + 14.0) * 0.7 + fine * 0.3);
		base = mix(base, dust_color * 0.72, gutter * 0.75 * street_marks);
	}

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

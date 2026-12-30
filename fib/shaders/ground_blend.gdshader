shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Terreny en espai món amb dues capes PBR barrejades per màscara de vèrtex
// (COLOR.r: 1 = capa A, 0 = capa B). La vora es trenca amb soroll i amb el
// relleu de la textura, així la quadrícula de la malla no es veu mai.
//  - variació de to a escala de metres i segona mostra girada contra la repetició
//  - juntes de llosa opcionals a la capa A (`joint_size` > 0)
//  - bassals localitzats quan plou (`weather_wetness`, l'escriu `SkyWeather`)

uniform sampler2D albedo_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_a : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_a : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D albedo_b : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_b : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_b : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

// Multiplicadors lineals de l'albedo (poden passar d'1).
uniform vec3 tint_a = vec3(1.0);
uniform vec3 tint_b = vec3(1.0);
uniform float scale_a = 0.4;
uniform float scale_b = 0.4;
uniform float rough_gain_a = 1.0;
uniform float rough_gain_b = 1.0;
uniform float normal_gain_a = 1.0;
uniform float normal_gain_b = 1.0;

// Terra de solar a la capa A (`yard_detail` > 0): grava, herba seca trepitjada i
// roderes, en lloc d'una sorra uniforme.
uniform float yard_detail : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D albedo_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_c : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint_c = vec3(1.0);
uniform float scale_c = 0.7;
uniform vec3 dry_grass : source_color = vec3(0.36, 0.33, 0.20);

uniform float macro_variation : hint_range(0.0, 0.6) = 0.24;
uniform float edge_noise : hint_range(0.0, 1.0) = 0.55;
uniform float joint_size = 0.0;
uniform float joint_width = 0.03;
uniform float puddle_amount : hint_range(0.0, 1.0) = 0.6;
uniform float weather_wetness : hint_range(0.0, 1.0) = 0.0;

// Platja i pistes de terra (tot a zero per defecte):
//  - `sand_grey`: treu saturació a la capa A
//  - `track_amount`: COLOR.g marca terra trepitjada, més fosca i compacta
//  - `shore_*`: sorra molla per sota d'una cota del món
uniform float sand_grey : hint_range(0.0, 1.0) = 0.0;
uniform float track_amount : hint_range(0.0, 1.0) = 0.0;
uniform float shore_amount : hint_range(0.0, 1.0) = 0.0;
uniform float shore_level = 0.0;
uniform float shore_blend = 0.2;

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

// Albedo amb una segona mostra girada i més gran: trenca la repetició.
vec3 _ground(sampler2D tex, vec2 uv, vec2 dx, vec2 dy, float blend) {
	const mat2 ROT = mat2(vec2(0.8, -0.6), vec2(0.6, 0.8));
	vec3 near = textureGrad(tex, uv, dx, dy).rgb;
	vec3 far = textureGrad(tex, ROT * uv * 0.37 + 0.41, ROT * dx * 0.37, ROT * dy * 0.37).rgb;
	return mix(near, far, blend);
}

void fragment() {
	vec2 m = world_pos.xz;
	vec2 mdx = dFdx(m);
	vec2 mdy = dFdy(m);
	float big = _noise(m * 0.09 + 5.7) * 0.6 + _noise(m * 0.31 + 17.1) * 0.4;
	float small = _noise(m * 1.7 + 2.3) * 0.6 + _noise(m * 5.3 + 9.1) * 0.4;

	// Màscara amb vora irregular.
	float mask = COLOR.r + ((big - 0.5) * 0.9 + (small - 0.5) * 0.7) * edge_noise
		* (1.0 - abs(COLOR.r * 2.0 - 1.0) * 0.55);
	mask = smoothstep(0.40, 0.60, mask);

	vec3 base = vec3(0.0);
	vec3 orm = vec3(0.0);
	vec2 bump = vec2(0.0);
	float repeat_mix = 0.25 + 0.4 * big;
	if (mask > 0.0) {
		vec2 uv = m * scale_a;
		vec2 dx = mdx * scale_a;
		vec2 dy = mdy * scale_a;
		vec3 c = _ground(albedo_a, uv, dx, dy, repeat_mix) * tint_a;
		vec3 o = textureGrad(orm_a, uv, dx, dy).rgb;
		o.g *= rough_gain_a;
		c = mix(c, vec3(dot(c, vec3(0.3, 0.55, 0.15))) * vec3(1.06, 1.0, 0.90), sand_grey);
		vec2 n = (textureGrad(normal_a, uv, dx, dy).xy * 2.0 - 1.0) * normal_gain_a;
		if (yard_detail > 0.0) {
			// La textura fa ones de duna: se'n baixa el contrast i el relleu.
			c = mix(vec3(dot(c, vec3(0.3, 0.55, 0.15))) * vec3(1.10, 1.0, 0.86), c, 0.45);
			n *= 0.45;
			float wide = _noise(m * 0.115 + 31.0) * 0.62 + _noise(m * 0.46 + 3.3) * 0.26 + small * 0.12;
			float gravel = smoothstep(0.50, 0.62, wide) * yard_detail;
			vec2 guv = m * scale_c;
			vec3 stones = textureGrad(albedo_c, guv, mdx * scale_c, mdy * scale_c).rgb * tint_c;
			vec2 stone_n = textureGrad(normal_c, guv, mdx * scale_c, mdy * scale_c).xy * 2.0 - 1.0;
			c = mix(c, stones, gravel * 0.85);
			n = mix(n, stone_n * 1.2, gravel);
			float straw = _noise(vec2(m.x * 23.0 + m.y * 9.0, m.y * 5.0 - m.x * 3.0));
			float grass = smoothstep(0.52, 0.70, _noise(m * 0.19 + 71.0) * 0.7 + _noise(m * 1.3 + 13.0) * 0.3)
				* smoothstep(0.30, 0.65, straw) * (1.0 - gravel * 0.7) * yard_detail;
			c = mix(c, dry_grass * (0.55 + 0.6 * straw), grass * 0.62);
			c *= 1.0 - 0.34 * smoothstep(0.58, 0.78, _noise(m * 0.37 + 90.0)) * yard_detail;
		}
		if (joint_size > 0.0) {
			vec2 slab = m / joint_size;
			vec2 cell = floor(slab);
			vec2 edge_dist = (0.5 - abs(fract(slab) - 0.5)) * joint_size;
			float d = min(edge_dist.x, edge_dist.y) + (small - 0.5) * joint_width * 0.7;
			// Amplada mínima d'un píxel perquè de lluny no parpellegi.
			float px = max(length(mdx), length(mdy));
			float joint = 1.0 - smoothstep(joint_width * 0.5, joint_width * 0.5 + max(px, 0.012), d);
			joint *= clamp(joint_width * 1.4 / max(px, 0.0001), 0.0, 1.0);
			c *= mix(0.86, 1.14, _hash(cell + 3.7));
			c *= mix(1.0, 0.5, joint);
			o.r *= mix(1.0, 0.6, joint);
		}
		base += c * mask;
		orm += o * mask;
		bump += n * mask;
	}
	if (mask < 1.0) {
		float w = 1.0 - mask;
		vec2 uv = m * scale_b;
		vec2 dx = mdx * scale_b;
		vec2 dy = mdy * scale_b;
		vec3 o = textureGrad(orm_b, uv, dx, dy).rgb;
		o.g *= rough_gain_b;
		base += _ground(albedo_b, uv, dx, dy, repeat_mix) * tint_b * w;
		orm += o * w;
		bump += (textureGrad(normal_b, uv, dx, dy).xy * 2.0 - 1.0) * normal_gain_b * w;
	}

	base *= mix(1.0 - macro_variation, 1.0 + macro_variation, big);
	base *= mix(0.92, 1.08, small);
	float rough = clamp(orm.g, 0.35, 1.0);

	if (track_amount > 0.0) {
		float track = smoothstep(0.25, 0.85, COLOR.g + (small - 0.5) * 0.5) * track_amount;
		base *= 1.0 - track * 0.75;
		bump *= 1.0 + track;
	}
	float shore = 0.0;
	if (shore_amount > 0.0) {
		float level = shore_level + (big - 0.5) * 0.10 + (small - 0.5) * 0.03;
		shore = (1.0 - smoothstep(level - shore_blend, level, world_pos.y)) * shore_amount;
		base *= mix(1.0, 0.34, shore);
		rough = mix(rough, 0.20, shore * shore);
		bump *= 1.0 - shore * 0.65;
	}

	// Bassals: només als replans i només quan plou.
	float puddle = 0.0;
	if (weather_wetness > 0.01) {
		float basin = _noise(m * 0.27 + 3.1) * 0.62 + _noise(m * 1.05 + 11.9) * 0.27
			+ (1.0 - orm.r) * 0.2;
		float level = mix(1.0, 0.68, weather_wetness);
		puddle = smoothstep(level, level + 0.05, basin) * puddle_amount
			* smoothstep(0.985, 0.998, world_normal.y);
		float damp = weather_wetness * 0.8;
		base *= mix(1.0, 0.52, max(damp, puddle));
		rough = mix(rough, rough * 0.68, damp);
		rough = mix(rough, 0.07, puddle);
		bump *= 1.0 - puddle;
	}

	ALBEDO = clamp(base, vec3(0.0), vec3(1.0));
	ROUGHNESS = rough;
	METALLIC = 0.0;
	SPECULAR = mix(0.35, 0.5, max(puddle, shore));
	AO = mix(orm.r, 1.0, puddle);
	vec3 wn = normalize(normalize(world_normal) + vec3(bump.x, 0.0, bump.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
}

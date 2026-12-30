shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Rajola d'interior sobre una sola malla: mosaic hidràulic, terratzo o rajola
// vidrada de paret. És un shader a part de `paving.gdshader` perquè aquell és
// d'exterior (molsa, bassals i llosa trencada) i s'hi paguen a cada píxel del
// carrer; aquí calen dibuix, cera i vidriat.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tex_scale = 0.9;
// Quant pesa el gra de la textura (el terratzo, molt; el vidriat, gens).
uniform float grain_amount : hint_range(0.0, 1.0) = 0.5;

uniform vec2 piece = vec2(0.20, 0.20);
uniform float bond : hint_range(0.0, 1.0) = 0.0;
uniform float joint = 0.0014;
// 0 llisa, 1 rosetó, 2 estrella, 3 triangles, 4 escacs.
uniform int pattern = 0;
uniform vec3 color_a : source_color = vec3(0.62, 0.56, 0.46);
uniform vec3 color_b : source_color = vec3(0.30, 0.18, 0.14);
uniform vec3 color_c : source_color = vec3(0.16, 0.20, 0.20);
uniform vec3 joint_color : source_color = vec3(0.20, 0.18, 0.15);
uniform vec3 dirt_color : source_color = vec3(0.13, 0.105, 0.075);
// Sanefa: mitges mides de la sala (0, cap) i peces que ocupa fins al dibuix.
uniform vec2 room_half = vec2(0.0);
// Filera de color a dalt de tot d'un sòcol (alçada en metres; 0, cap).
uniform float cap_height = 0.0;
uniform float cap_size = 0.10;
// Alçada de planta: les mides de paret es compten des del terra de cada planta.
uniform float storey_height = 0.0;

uniform float wear : hint_range(0.0, 1.0) = 0.45;
uniform float dirt_amount : hint_range(0.0, 1.0) = 0.5;
uniform float broken_amount : hint_range(0.0, 0.3) = 0.01;
uniform float gloss : hint_range(0.0, 1.0) = 0.5;
// Aigua que ha caigut del sostre (0, cap bassal).
uniform float puddle_amount : hint_range(0.0, 1.0) = 0.0;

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

float _in(float d, float w) {
	return 1.0 - smoothstep(-w, w, d);
}

// Dibuix de la peça; `p` va de -0,5 a 0,5 i `w` és el gruix d'un píxel.
vec3 _motif(vec2 p, float w, vec2 id) {
	vec2 q = abs(p);
	vec3 col = color_a;
	if (pattern == 1) {
		float d = length(q - 0.5);
		col = mix(col, color_b, _in(abs(d - 0.40) - 0.055, w));
		col = mix(col, color_c, _in(d - 0.24, w));
		col = mix(col, color_a, _in(d - 0.11, w));
		col = mix(col, color_b, _in(q.x + q.y - 0.17, w));
	} else if (pattern == 2) {
		float star = min(max(q.x, q.y), (q.x + q.y) * 0.707);
		col = mix(col, color_b, _in(star - 0.36, w));
		col = mix(col, color_a, _in(star - 0.25, w));
		col = mix(col, color_c, _in(star - 0.15, w));
		col = mix(col, color_c, _in(1.0 - q.x - q.y - 0.20, w));
	} else if (pattern == 4) {
		col = mod(id.x + id.y, 2.0) < 0.5 ? color_a : color_b;
	} else if (pattern == 3) {
		float side = mod(id.x + id.y, 2.0) < 0.5 ? p.x - p.y : p.x + p.y;
		col = mix(color_a, color_b, smoothstep(-w, w, side));
		col = mix(col, color_c, _in(max(q.x, q.y) - 0.13, w));
	}
	return col;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec3 n = normalize(world_normal);
	vec3 a = abs(n);
	bool top = a.y > 0.6;
	vec2 m = top ? world_pos.xz : (a.x > a.z ? world_pos.zy : world_pos.xy);
	float wall_y = storey_height > 0.0 ? mod(world_pos.y, storey_height) : world_pos.y;
	if (!top) {
		m.y = wall_y;
	}
	vec2 dx = dFdx(m);
	vec2 dy = dFdy(m);
	float pixel = max(length(dx), length(dy));

	float row = floor(m.y / piece.y);
	vec2 g = vec2(m.x / piece.x + row * bond, m.y / piece.y);
	vec2 id = floor(g);
	vec2 local = (g - id) * piece;
	vec2 to_edge = min(local, piece - local);
	float edge = min(to_edge.x, to_edge.y);
	float h1 = _hash(id + 3.7);
	float h2 = _hash(id + 91.3);
	float h3 = _hash(id + 47.1);

	vec2 shift = vec2(h1, h2) * 3.0;
	vec3 grain = textureGrad(albedo_tex, m * tex_scale + shift, dx * tex_scale, dy * tex_scale).rgb;
	vec2 bump = textureGrad(normal_tex, m * tex_scale + shift, dx * tex_scale, dy * tex_scale).xy * 2.0 - 1.0;

	float large = _noise(m * 0.33 + 5.1);
	float mid = _noise(m * 1.3 + 17.0);
	float fine = _noise(m * 9.0);

	float w = clamp(pixel / piece.x * 0.7, 0.008, 0.6);
	vec3 base = _motif((g - id) - 0.5, w, id);
	float wall_edge = 10.0;
	if (top && room_half.x > 0.0) {
		vec2 inside = room_half - abs(m);
		wall_edge = min(inside.x, inside.y);
		float tiles = wall_edge / piece.x;
		vec3 plain = mix(color_a, color_c, 0.55);
		vec3 frieze = mix(color_c, color_a, _in(abs(tiles - 1.5) - 0.30, w));
		frieze = mix(frieze, color_b, _in(abs(tiles - 1.5) - 0.10, w));
		base = mix(base, frieze, _in(tiles - 2.0, w));
		base = mix(base, plain, _in(tiles - 1.0, w));
	}
	if (!top && cap_height > 0.0) {
		float drop = cap_height - m.y;
		base = mix(base, color_c, _in(drop - cap_size, pixel));
		edge = min(edge, abs(drop - cap_size));
	}

	base *= 0.92 + 0.16 * h1;
	float speck = dot(grain, vec3(0.333));
	base *= mix(1.0, clamp(speck * 2.0, 0.45, 1.45), grain_amount);

	// El pas de la gent es menja el dibuix i la cera.
	float path = smoothstep(0.35, 0.75, large * 0.6 + mid * 0.4) * wear;
	base = mix(base, mix(vec3(dot(base, vec3(0.333))), color_a, 0.5) * (0.85 + 0.3 * speck), path * 0.42);

	float near = 1.0 - smoothstep(joint * 1.5, joint * 9.0, pixel);
	float gap = 1.0 - smoothstep(joint, joint + max(pixel, 0.0015), edge);
	float lip = 1.0 - smoothstep(joint, joint + 0.006, edge);

	float missing = step(1.0 - broken_amount * smoothstep(0.42, 0.72, large) * 2.5, h2);
	float crack = 0.0;
	if (h3 < broken_amount * 1.6) {
		vec2 c = local - piece * (0.3 + 0.4 * vec2(h1, h2));
		float angle = h1 * 6.283;
		float d = abs(dot(c, vec2(cos(angle), sin(angle))) + (_noise(m * 22.0) - 0.5) * 0.025);
		crack = 1.0 - smoothstep(0.0008, 0.0008 + max(pixel, 0.0015), d);
	}

	float corner = exp(-wall_edge * 3.5) * 0.6;
	if (!top) {
		corner = exp(-m.y * 5.0) * 0.55;
	}
	float dirt = clamp(smoothstep(0.42, 0.85, large * 0.4 + mid * 0.35 + fine * 0.25 + lip * 0.18) + corner, 0.0, 1.0)
		* dirt_amount;
	base = mix(base, dirt_color * (0.7 + 0.6 * fine), dirt * 0.62);
	base = mix(base, joint_color * (1.0 - dirt * 0.6), gap * mix(0.12, 0.9, near));
	base = mix(base, dirt_color * 0.5, crack * 0.85);
	vec3 mortar = vec3(0.17, 0.145, 0.115) * (0.55 + 0.5 * fine) * (0.7 + 0.6 * speck);
	base = mix(base, mortar, missing * (1.0 - lip * 0.55));

	float rough = mix(0.86, 0.20, gloss) + (fine - 0.5) * 0.10 + path * 0.22 + dirt * 0.40;
	rough = mix(rough, 0.95, max(max(gap * near, missing), crack));

	float puddle = 0.0;
	if (top && puddle_amount > 0.0) {
		float level = mix(0.95, 0.70, puddle_amount);
		puddle = smoothstep(level, level + 0.035, _noise(m * 0.21 + 61.0) * 0.8 + mid * 0.2 + gap * 0.03);
		base *= 1.0 - 0.42 * puddle;
		rough = mix(rough, 0.05, puddle);
	}

	vec2 tilt = (vec2(h1, h2) - 0.5) * 0.022;
	vec2 out_dir = to_edge.x < to_edge.y ? vec2(local.x < piece.x * 0.5 ? -1.0 : 1.0, 0.0)
		: vec2(0.0, local.y < piece.y * 0.5 ? -1.0 : 1.0);
	vec2 relief = bump * mix(0.16, 0.7, missing) * (0.4 + grain_amount) + tilt
		+ out_dir * lip * (1.0 - gap) * 0.35 * near * (missing > 0.5 ? -2.0 : 1.0);
	relief *= 1.0 - puddle * 0.95;
	vec3 offset = top ? vec3(relief.x, 0.0, relief.y)
		: (a.x > a.z ? vec3(0.0, relief.y, relief.x) : vec3(relief.x, relief.y, 0.0));

	ALBEDO = clamp(base, vec3(0.0), vec3(1.0));
	ROUGHNESS = clamp(rough, 0.05, 1.0);
	SPECULAR = 0.5;
	AO = 1.0 - 0.5 * max(gap * near, max(crack, missing * lip));
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(n + offset), 0.0)).xyz);
}

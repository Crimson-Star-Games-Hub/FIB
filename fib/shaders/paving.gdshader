shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

// Paviment de peces petites sobre una sola malla: lloses, panots o llambordins.
// Les peces, les juntes, els trencaments i la brutícia surten de la posició al
// món, sense cap malla per peça i sense cap repetició.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

// Mida de la peça (m) i decalatge entre fileres (0 en graella, 0,5 a trencajunts).
uniform vec2 piece = vec2(0.60, 0.40);
uniform float bond : hint_range(0.0, 1.0) = 0.5;
uniform float joint = 0.008;
// Solcs interiors de la peça (panot): 0 cap, 2 quatre pastilles.
uniform float grooves = 0.0;
uniform vec3 stone_color : source_color = vec3(0.60, 0.57, 0.51);
uniform vec3 band_color : source_color = vec3(0.225, 0.218, 0.205);
// Cada quants metres hi ha una faixa fosca (0, cap) i amplada de la faixa.
uniform float band_every = 0.0;
uniform float band_width = 0.4;
uniform vec3 dirt_color : source_color = vec3(0.235, 0.205, 0.160);
uniform vec3 moss_color : source_color = vec3(0.20, 0.22, 0.10);
uniform float dirt_amount : hint_range(0.0, 1.0) = 0.55;
uniform float broken_amount : hint_range(0.0, 0.3) = 0.028;
uniform float tex_scale = 0.55;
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
	// Les cintes de vorera tenen cares girades: la normal mira sempre a la càmera.
	vec3 n = normalize(world_normal);
	n = dot(n, CAMERA_POSITION_WORLD - world_pos) < 0.0 ? -n : n;
	vec3 a = abs(n);
	bool top = a.y > 0.6;
	vec2 m = top ? world_pos.xz : (a.x > a.z ? world_pos.zy : world_pos.xy);
	float pixel = max(length(dFdx(m)), length(dFdy(m)));

	// Faixes fosques que parteixen la plaça en quadres.
	float band = 0.0;
	if (band_every > 0.0) {
		vec2 b = abs(fract(m / band_every + 0.5) - 0.5) * band_every;
		band = step(min(b.x, b.y), band_width * 0.5);
	}

	float row = floor(m.y / piece.y);
	vec2 g = vec2(m.x / piece.x + row * bond, m.y / piece.y);
	vec2 id = floor(g);
	vec2 local = (g - id) * piece;
	vec2 to_edge = min(local, piece - local);
	float edge = min(to_edge.x, to_edge.y);
	float h1 = _hash(id + 3.7);
	float h2 = _hash(id + 91.3);
	float h3 = _hash(id + 47.1);

	vec2 uv = m * tex_scale + vec2(h1, h2) * 3.0;
	vec2 gx = dFdx(m) * tex_scale;
	vec2 gy = dFdy(m) * tex_scale;
	vec3 grain = textureGrad(albedo_tex, uv, gx, gy).rgb;
	vec3 orm = textureGrad(orm_tex, uv, gx, gy).rgb;
	vec2 bump = textureGrad(normal_tex, uv, gx, gy).xy * 2.0 - 1.0;

	float large = _noise(m * 0.21 + 5.1);
	float mid = _noise(m * 0.9 + 17.0);
	float fine = _noise(m * 6.5);

	// To de cada peça: la majoria iguals, alguna substituïda i més clara o fosca.
	vec3 base = mix(stone_color, band_color, band);
	base *= 0.88 + 0.24 * h1;
	base *= mix(1.0, h2 > 0.5 ? 1.16 : 0.74, step(0.93, h3));
	base *= mix(0.72, 1.28, clamp(dot(grain, vec3(0.333)) * 1.9, 0.0, 1.0));

	// Vora arrodonida i junta. Lluny, la junta es fon amb la mitjana.
	float near = 1.0 - smoothstep(joint * 0.8, joint * 6.0, pixel);
	float width = joint * (0.75 + 0.7 * fine);
	float gap = 1.0 - smoothstep(width, width + max(pixel, 0.004), edge);
	float bevel = 1.0 - smoothstep(width, width + 0.014, edge);
	if (grooves > 0.5) {
		vec2 cell = fract(local / piece * grooves) - 0.5;
		vec2 in_edge = (0.5 - abs(cell)) * piece / grooves;
		float line = min(in_edge.x, in_edge.y);
		gap = max(gap, (1.0 - smoothstep(0.003, 0.003 + max(pixel, 0.003), line)) * 0.55);
		bevel = max(bevel, (1.0 - smoothstep(0.003, 0.012, line)) * 0.7);
	}

	// Peces esquerdades, i d'altres que falten i deixen veure la terra.
	float crack = 0.0;
	float missing = step(1.0 - broken_amount * smoothstep(0.45, 0.75, large), h2);
	if (h3 < broken_amount * 3.0) {
		vec2 c = local - piece * (0.3 + 0.4 * vec2(h1, h2));
		float angle = h1 * 6.283;
		float d = abs(dot(c, vec2(cos(angle), sin(angle))) + (_noise(m * 14.0) - 0.5) * 0.05);
		crack = 1.0 - smoothstep(0.0015, 0.0015 + max(pixel, 0.003), d);
	}

	float dirt = smoothstep(0.38, 0.78, large * 0.45 + mid * 0.35 + fine * 0.2 + bevel * 0.12) * dirt_amount;
	float stain = smoothstep(0.62, 0.80, _noise(m * 0.55 + 40.0) * 0.7 + mid * 0.3) * 0.38;
	base *= 1.0 - stain;
	base = mix(base, dirt_color * (0.75 + 0.5 * fine), dirt * 0.62);
	vec3 joint_color = mix(dirt_color * 0.42, moss_color * 0.7, smoothstep(0.5, 0.72, _noise(m * 0.42 + 9.0)));
	base = mix(base, joint_color, gap * mix(0.35, 0.92, near));
	base = mix(base, joint_color * 0.6, crack * 0.85);
	vec3 soil = mix(dirt_color, stone_color, 0.35) * (0.30 + 0.45 * fine) * (0.7 + 0.6 * grain.r);
	base = mix(base, soil, missing * (1.0 - bevel * 0.4));

	float rough = clamp(0.80 + (orm.g - 0.5) * 0.35 + dirt * 0.1, 0.45, 1.0);
	rough = mix(rough, 0.97, max(gap, missing));

	// Relleu: cada peça una mica desnivellada, i la vora que baixa cap a la junta.
	vec2 tilt = (vec2(h1, h2) - 0.5) * 0.045 * (1.0 + 2.0 * step(0.95, h3));
	vec2 lip = to_edge.x < to_edge.y ? vec2(local.x < piece.x * 0.5 ? -1.0 : 1.0, 0.0)
		: vec2(0.0, local.y < piece.y * 0.5 ? -1.0 : 1.0);
	vec2 relief = bump * mix(0.55, 1.1, missing) + tilt + lip * bevel * (1.0 - gap) * 0.55 * near;

	float basin = _noise(m * 0.30 + 3.1) * 0.65 + (1.0 - orm.g) * 0.12 + gap * 0.1 + missing * 0.2;
	float level = mix(1.0, 0.62, weather_wetness);
	float puddle = top && weather_wetness > 0.01 ? smoothstep(level, level + 0.05, basin) : 0.0;
	base *= mix(1.0, 0.60, max(weather_wetness * 0.8, puddle));
	rough = mix(rough, rough * 0.55, weather_wetness * 0.8);
	rough = mix(rough, 0.06, puddle);
	relief *= 1.0 - puddle;

	vec3 offset = top ? vec3(relief.x, 0.0, relief.y)
		: (a.x > a.z ? vec3(0.0, relief.y, relief.x) : vec3(relief.x, relief.y, 0.0));
	ALBEDO = clamp(base, vec3(0.0), vec3(1.0));
	ROUGHNESS = rough;
	SPECULAR = 0.4;
	AO = mix(orm.r, 0.45, max(gap * near, crack));
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(n + offset), 0.0)).xyz);
}

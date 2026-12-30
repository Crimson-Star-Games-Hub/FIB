shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Parquet d'espiga amb vora de fusta fosca i filet, sobre un sol pla. Cada
// llistó gira la veta i té el seu to; la trama es compta en coordenades del món.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 mean_color = vec3(0.13, 0.057, 0.03);
uniform vec3 wood_color : source_color = vec3(0.40, 0.25, 0.14);
uniform vec3 border_color : source_color = vec3(0.17, 0.09, 0.05);
uniform vec3 line_color : source_color = vec3(0.55, 0.40, 0.20);
uniform float strip_width = 0.10;
uniform float ratio = 6.0;
uniform float tex_scale = 0.9;
uniform vec2 room_center = vec2(0.0);
uniform vec2 room_half = vec2(8.0);
uniform float border = 0.55;
uniform float gloss : hint_range(0.0, 1.0) = 0.6;
uniform float wear : hint_range(0.0, 1.0) = 0.35;

varying vec3 world_pos;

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
}

void fragment() {
	vec2 m = world_pos.xz;
	float pixel = max(length(dFdx(m)), length(dFdy(m)));
	vec2 inside = room_half - abs(m - room_center);
	float wall = min(inside.x, inside.y);

	// Espiga a 45 graus: cada cel·la d'un llistó d'ample sap de quin és.
	vec2 r = vec2(m.x + m.y, m.y - m.x) * 0.70711 / strip_width;
	vec2 cell = floor(r);
	float k = mod(cell.x - cell.y, ratio * 2.0);
	bool flat_strip = k < ratio;
	vec2 origin = flat_strip ? vec2(cell.x - k, cell.y) : vec2(cell.x, cell.y - (ratio * 2.0 - 1.0 - k));
	vec2 q = r - origin;
	vec2 along = flat_strip ? q : q.yx;
	vec2 id = origin + (flat_strip ? 0.0 : 500.5);
	float edge = min(min(along.y, 1.0 - along.y), min(along.x, ratio - along.x)) * strip_width;

	float in_border = step(wall, border);
	if (in_border > 0.5) {
		bool side = inside.x < inside.y;
		vec2 b = side ? vec2(m.y, inside.x) : vec2(m.x, inside.y);
		float lane = floor(b.y / (border / 4.0));
		float piece = floor(b.x / 1.4 + lane * 0.37);
		id = vec2(piece, lane + (side ? 900.0 : 950.0));
		along = vec2(b.x, b.y) / strip_width;
		float ly = mod(b.y, border / 4.0);
		float lx = fract(b.x / 1.4 + lane * 0.37) * 1.4;
		edge = min(min(ly, border / 4.0 - ly), min(lx, 1.4 - lx));
	}
	float h1 = _hash(id + 3.7);
	float h2 = _hash(id + 61.0);

	vec2 uv = along.yx * strip_width * tex_scale + vec2(h1, h2) * 7.0;
	vec2 gx = vec2(pixel * tex_scale, 0.0);
	vec3 grain = textureGrad(albedo_tex, uv, gx, gx.yx).rgb / mean_color;
	grain = mix(vec3(1.0), clamp(grain, 0.25, 2.2), 0.75);
	vec2 bump = textureGrad(normal_tex, uv, gx, gx.yx).xy * 2.0 - 1.0;

	vec3 base = mix(wood_color, border_color, in_border) * grain * (0.74 + 0.52 * h1);
	float w = max(pixel * 0.8, 0.0008);
	float inlay = max(1.0 - smoothstep(0.012, 0.012 + w, abs(wall - border)),
		1.0 - smoothstep(0.006, 0.006 + w, abs(wall - border * 0.75)));
	base = mix(base, line_color * (0.8 + 0.4 * h2), inlay);

	float large = _noise(m * 0.5 + 9.0);
	float mid = _noise(m * 2.3 + 2.0);
	float fine = _noise(m * 15.0);
	float path = smoothstep(0.35, 0.8, large * 0.6 + mid * 0.4) * wear;
	base = mix(base, vec3(dot(base, vec3(0.33))) * vec3(1.10, 0.98, 0.84), path * 0.35);
	float near = 1.0 - smoothstep(0.004, 0.03, pixel);
	float gap = (1.0 - smoothstep(0.0006, 0.0006 + w, edge)) * (1.0 - inlay);
	base *= 1.0 - gap * mix(0.12, 0.65, near);
	base *= 1.0 - exp(-max(wall, 0.0) * 6.0) * 0.45;

	ALBEDO = clamp(base, vec3(0.0), vec3(1.0));
	ROUGHNESS = clamp(mix(0.75, 0.22, gloss) + path * 0.28 + (fine - 0.5) * 0.08 + gap * 0.3 + (h2 - 0.5) * 0.06, 0.08, 1.0);
	SPECULAR = 0.45;
	vec2 tilt = (vec2(h1, h2) - 0.5) * 0.016 + bump * 0.10;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(tilt.x, 1.0, tilt.y)), 0.0)).xyz);
}

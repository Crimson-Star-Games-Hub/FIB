shader_type spatial;
render_mode cull_disabled;

// Vitrall emplomat dibuixat a partir de les UV en metres (x des del centre de
// la finestra, y des de l'ampit). No depèn de cap textura.

uniform vec2 size = vec2(0.86, 1.8);
// 0 finestra d'arc, 1 rosetó.
uniform int kind = 0;
uniform vec3 field_color : source_color = vec3(0.80, 0.78, 0.60);
uniform vec3 color_a : source_color = vec3(0.60, 0.07, 0.05);
uniform vec3 color_b : source_color = vec3(0.08, 0.17, 0.48);
uniform vec3 color_c : source_color = vec3(0.85, 0.48, 0.08);
uniform vec3 color_d : source_color = vec3(0.10, 0.34, 0.17);
uniform float glow = 1.4;
uniform float missing = 0.03;

float _hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float _noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(_hash(i), _hash(i + vec2(1.0, 0.0)), f.x), mix(_hash(i + vec2(0.0, 1.0)), _hash(i + vec2(1.0)), f.x), f.y);
}

vec3 _pick(float h) {
	return h < 0.3 ? color_a : (h < 0.6 ? color_b : (h < 0.82 ? color_c : color_d));
}

// Acumula la peça de vidre i la distància al plom més proper.
void _piece(inout vec3 col, inout float lead, inout vec2 id, bool inside, float edge, vec3 c, vec2 new_id) {
	if (inside) {
		col = c;
		lead = edge;
		id = new_id;
	} else {
		lead = min(lead, edge);
	}
}

void fragment() {
	vec2 p = UV;
	vec3 col = field_color;
	float lead = 1.0;
	vec2 id = vec2(0.0);
	if (kind == 0) {
		// Rombes clars, sanefa de peces i un medalló amb creu.
		vec2 q = vec2(p.x / 0.13 + p.y / 0.19, p.x / 0.13 - p.y / 0.19);
		id = floor(q);
		vec2 f = abs(fract(q) - 0.5);
		lead = (0.5 - max(f.x, f.y)) * 0.105;
		col = mix(field_color, _pick(_hash(id + 5.0)), step(0.90, _hash(id)));
		float spring = size.y - size.x * 0.5;
		float d = p.y > spring ? size.x * 0.5 - length(vec2(p.x, p.y - spring)) : min(size.x * 0.5 - abs(p.x), p.y);
		float along = p.y > spring ? atan(p.x, p.y - spring) * size.x * 0.45 : (abs(p.x) > size.x * 0.5 - p.y ? p.y : p.x);
		float cell = along / 0.115;
		float cut = (0.5 - abs(fract(cell) - 0.5)) * 0.115;
		vec2 bid = vec2(floor(cell), sign(p.x) * 7.0 + 31.0);
		_piece(col, lead, id, d < 0.095, min(min(0.095 - d, cut), abs(d - 0.03)), d < 0.03 ? color_c : _pick(mod(floor(cell), 2.0) * 0.4 + 0.05), bid);
		vec2 m = p - vec2(0.0, size.y * 0.56);
		float r = length(m);
		float a = atan(m.y, m.x);
		float petal = 0.5 - abs(fract(a / TAU * 8.0) - 0.5);
		_piece(col, lead, id, r < 0.245, min(0.245 - r, abs(r - 0.185)), r > 0.185 ? (petal > 0.0 && fract(a / TAU * 8.0) < 0.5 ? color_a : color_c) : color_b, vec2(floor(a / TAU * 8.0), 90.0));
		if (r < 0.245 && r > 0.185) {
			lead = min(lead, petal * r * TAU / 8.0);
		}
		vec2 c = abs(m - vec2(0.0, 0.015 * step(0.0, m.y)));
		float cross_d = min(max(c.x - 0.026, c.y - 0.135), max(c.x - 0.095, abs(m.y - 0.035) - 0.026));
		_piece(col, lead, id, cross_d < 0.0, abs(cross_d), color_c * 1.15, vec2(3.0, 77.0));
	} else {
		vec2 m = p - vec2(0.0, size.y * 0.5);
		float r = length(m) / (size.y * 0.5);
		float a = atan(m.y, m.x) / TAU;
		float sectors = r < 0.28 ? 8.0 : (r < 0.62 ? 16.0 : 24.0);
		float s = a * sectors + (r < 0.62 ? 0.0 : 0.5);
		float k = floor(s);
		float inner = r < 0.28 ? 0.0 : (r < 0.62 ? 0.28 : 0.62);
		float outer = r < 0.28 ? 0.28 : (r < 0.62 ? 0.62 : 0.97);
		lead = min(min(r - inner, outer - r) * size.y * 0.5, (0.5 - abs(fract(s) - 0.5)) * r * size.y * PI / sectors);
		id = vec2(k, inner * 40.0);
		col = r < 0.28 ? color_c : (r < 0.62 ? (mod(k, 2.0) < 0.5 ? color_b : field_color) : (mod(k, 3.0) < 0.5 ? color_a : (mod(k, 3.0) < 1.5 ? color_b : color_d)));
		vec2 disc = vec2(fract(s) - 0.5, 0.0);
		float dot_d = length(vec2(disc.x * r * size.y * PI / sectors, (r - 0.80) * size.y * 0.5)) - 0.075;
		if (r > 0.62 && dot_d < 0.012) {
			lead = abs(dot_d);
			col = dot_d < 0.0 ? color_c : col;
			id += dot_d < 0.0 ? vec2(50.0) : vec2(0.0);
		}
	}
	float px = fwidth(p.x) + fwidth(p.y);
	float line = 1.0 - smoothstep(0.0045, 0.0045 + max(px, 0.0015), lead);
	line *= mix(1.0, 0.45, smoothstep(0.01, 0.05, px));
	float h = _hash(id + 13.0);
	float gone = step(1.0 - missing, _hash(id + 41.0));
	// Vidre bufat: aigües, bombolles i brutícia als cantons de cada peça.
	float wave = _noise(p * vec2(16.0, 9.0) + h * 40.0);
	float soot = smoothstep(0.02, 0.0, lead) * 0.5 + 0.5 * _noise(p * 3.1 + 9.0) * _noise(p * 23.0);
	vec3 glass = col * (0.72 + 0.35 * h) * (0.75 + 0.5 * wave) * (1.0 - 0.55 * soot);
	glass = mix(glass, vec3(0.70, 0.80, 0.95), gone);
	ALBEDO = mix(glass * 0.25, vec3(0.035), line);
	EMISSION = glass * glow * (1.0 - line);
	ROUGHNESS = mix(0.16 + 0.2 * soot, 0.62, line);
	METALLIC = line * 0.5;
	NORMAL_MAP = vec3(0.5 + (wave - 0.5) * 0.25 + (h - 0.5) * 0.06, 0.5 + (_noise(p * 14.0 + 77.0) - 0.5) * 0.25, 1.0);
	NORMAL_MAP_DEPTH = 0.7;
}

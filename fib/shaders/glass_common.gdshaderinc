// Vidre vell compartit per `glass.gdshader` (translúcid) i
// `glass_window.gdshader` (opac, finestres vistes des del carrer).

uniform vec3 tint : source_color = vec3(0.2, 0.27, 0.27);
uniform vec3 dirt_color : source_color = vec3(0.36, 0.33, 0.27);
uniform float dirt_amount : hint_range(0.0, 1.0) = 0.45;
// Ones del vidre antic: fan que el reflex no sigui un mirall perfecte.
uniform float waviness : hint_range(0.0, 0.1) = 0.018;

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

vec2 _pane_uv() {
	vec3 a = abs(world_normal);
	return a.y > max(a.x, a.z) ? world_pos.xz : (a.x > a.z ? world_pos.zy : world_pos.xy);
}

// Pols a taques i regalims verticals.
float _dirt(vec2 uv) {
	float cloud = _noise(uv * 2.3) * 0.6 + _noise(uv * 9.0 + 4.1) * 0.4;
	float run = _noise(vec2(uv.x * 14.0, uv.y * 0.8));
	return clamp(smoothstep(0.35, 0.85, cloud * 0.65 + run * 0.35) + 0.12, 0.0, 1.0) * dirt_amount;
}

vec3 _wavy_normal(vec3 n, vec2 uv, mat4 view_matrix) {
	float t = _noise(uv * 3.1 + 7.7);
	vec2 slope = vec2(t - 0.5, _noise(uv * 3.1 + 31.3) - 0.5) * waviness * 2.0;
	vec3 a = abs(world_normal);
	vec3 bend = a.y > max(a.x, a.z) ? vec3(slope.x, 0.0, slope.y)
		: (a.x > a.z ? vec3(0.0, slope.y, slope.x) : vec3(slope, 0.0));
	return normalize(n + mat3(view_matrix) * bend);
}

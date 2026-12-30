shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// Aigua residual: tan tèrbola que no se'n veu el fons, així que és opaca i no
// llegeix ni la pantalla ni la profunditat. Corre cap on diu `flow` i arrossega
// clapes d'escuma bruta que es peguen a les vores del canal (UV.x va de vora a vora).

uniform sampler2D ripple_tex : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 water_color : source_color = vec3(0.085, 0.092, 0.058);
uniform vec3 shallow_color : source_color = vec3(0.150, 0.140, 0.088);
uniform vec3 scum_color : source_color = vec3(0.25, 0.235, 0.165);
uniform vec2 flow = vec2(0.0, 0.16);
uniform float ripple_strength = 0.62;
uniform float scum_amount : hint_range(0.0, 1.0) = 0.30;
uniform float canal_width = 4.2;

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
	float to_edge = min(UV.x, 1.0 - UV.x) * canal_width;
	// A prop de la vora l'aigua va més lenta.
	vec2 drift = flow * TIME;
	vec2 p = world_pos.xz;
	vec2 n1 = texture(ripple_tex, (p - drift) * 0.55).xy;
	vec2 n2 = texture(ripple_tex, (p.yx - drift.yx * 1.7) * 0.21 + 0.37).xy;
	vec2 ripple = (n1 + n2 - 1.0) * ripple_strength;

	vec2 along = normalize(flow + vec2(0.0001));
	vec2 q = p - drift * 0.55;
	vec2 s = vec2(dot(q, along) * 0.45, dot(q, vec2(-along.y, along.x)));
	s += (_noise(s * 1.3) - 0.5) * 0.8;
	float raft = _noise(s * 1.15) * 0.62 + _noise(s * 3.7) * 0.38;
	float edge = 1.0 - smoothstep(0.04, 0.55, to_edge);
	float scum = smoothstep(0.80 - scum_amount * 0.36 - edge * 0.30, 0.92 - edge * 0.22, raft + edge * 0.10);
	float cells = _noise(q * 19.0) * 0.6 + _noise(q * 43.0) * 0.4;
	scum *= smoothstep(0.24, 0.62, cells + scum * 0.22);

	vec3 col = mix(water_color, shallow_color, clamp(edge * 0.8 + _noise(p * 0.6) * 0.35, 0.0, 1.0));
	ALBEDO = mix(col, scum_color * (0.65 + cells * 0.5), scum * 0.82);
	ROUGHNESS = mix(0.17, 0.72, scum);
	SPECULAR = 0.5;
	vec3 wn = normalize(vec3(ripple.x * (1.0 - scum * 0.6) + (cells - 0.5) * scum * 0.35, 1.0, ripple.y * (1.0 - scum * 0.6)));
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
}

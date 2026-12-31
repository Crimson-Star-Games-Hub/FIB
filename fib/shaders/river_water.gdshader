shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// Aigua quieta del Segura: un fil verd i tèrbol amb arrugues petites que baixen
// amb el corrent. `sea_water.gdshader` llegeix la pantalla i la profunditat per
// fer onades i escuma; aquí l'aigua és opaca i no cal pagar-ho.

uniform vec3 deep_color : source_color = vec3(0.105, 0.135, 0.075);
uniform vec3 scum_color : source_color = vec3(0.26, 0.29, 0.11);
uniform float flow = 0.18;
uniform float ripple = 0.16;

varying vec3 world_pos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz + vec2(TIME * flow, 0.0);
	float near = clamp(1.0 - length(VERTEX) / 70.0, 0.0, 1.0);
	float hx = noise(p * 1.7 + 0.12) - noise(p * 1.7 - vec2(0.12, 0.0)) + 0.5 * (noise(p * 4.3 + vec2(0.1, TIME * 0.2)) - noise(p * 4.3));
	float hz = noise(p * vec2(1.2, 2.6) + vec2(0.0, 0.14)) - noise(p * vec2(1.2, 2.6) - vec2(0.0, 0.14));
	vec3 n = normalize(vec3(-hx * ripple * near, 1.0, -hz * ripple * near));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float scum = smoothstep(0.58, 0.74, noise(world_pos.xz * vec2(0.22, 0.75) + TIME * 0.012) * 0.7 + noise(world_pos.xz * 1.9) * 0.3);
	ALBEDO = mix(deep_color, scum_color, scum * 0.8);
	ROUGHNESS = mix(0.07, 0.75, scum);
	SPECULAR = 0.5;
}

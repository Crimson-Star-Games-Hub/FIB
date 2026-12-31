shader_type particles;
// Partícules dels impactes i del fum (`ImpactEffects`). Les llança el codi una a una
// amb la seva posició, velocitat, mida i color; aquí només volen i s'apaguen.
// CUSTOM: x angle, y edat (0..1), z dibuix del full, w opacitat inicial.

uniform float gravity = 0.0;
uniform float drag = 0.0;
// Quant creix cada segon (respecte de la mida inicial) i empenta cap amunt.
uniform float growth = 0.0;
uniform float turbulence = 0.0;
uniform float spin = 0.0;
// 0: bafarada de cara a la vista. 1: ratlla al llarg de la velocitat. 2: tros que gira.
uniform int kind = 0;
// Metres de ratlla per cada m/s.
uniform float streak = 0.012;
// Fracció de la vida que triga a aparèixer del tot.
uniform float fade_in = 0.06;
uniform float fade_out = 0.35;

float hash(uint n) {
	n = (n << 13U) ^ n;
	n = n * (n * n * 15731U + 789221U) + 1376312589U;
	return float(n & 0x7fffffffU) / float(0x7fffffff);
}

void start() {
	USERDATA1 = vec4(length(TRANSFORM[0].xyz), 0.6 + 0.6 * hash(RANDOM_SEED + NUMBER), hash(NUMBER * 3U + RANDOM_SEED), 0.0);
}

void process() {
	float size = USERDATA1.x;
	float life = LIFETIME * USERDATA1.y;
	CUSTOM.y += DELTA / life;
	float age = CUSTOM.y;
	if (age >= 1.0) {
		ACTIVE = false;
	}
	VELOCITY.y -= gravity * DELTA;
	VELOCITY *= exp(-drag * DELTA);
	float t = age * life;
	float seed = USERDATA1.z * 40.0;
	VELOCITY += turbulence * DELTA * vec3(sin(t * 5.0 + seed), 0.6, cos(t * 4.3 + seed * 1.7));
	float out_fade = 1.0 - smoothstep(fade_out, 1.0, age);
	if (kind == 0) {
		float s = size * (1.0 + growth * sqrt(t));
		TRANSFORM[0].xyz = vec3(s, 0.0, 0.0);
		TRANSFORM[1].xyz = vec3(0.0, s, 0.0);
		TRANSFORM[2].xyz = vec3(0.0, 0.0, s);
		CUSTOM.x += spin * (USERDATA1.z - 0.5) * DELTA;
		COLOR.a = CUSTOM.w * smoothstep(0.0, fade_in, age) * out_fade * out_fade;
	} else if (kind == 1) {
		float speed = length(VELOCITY);
		vec3 y = speed > 0.01 ? VELOCITY / speed : vec3(0.0, 1.0, 0.0);
		vec3 x = normalize(cross(y, abs(y.y) < 0.9 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0)));
		TRANSFORM[0].xyz = x * size * out_fade;
		TRANSFORM[1].xyz = y * max(speed * streak, size) * max(out_fade, 0.05);
		TRANSFORM[2].xyz = cross(x, y) * size * out_fade;
	} else {
		float a = spin * (USERDATA1.z - 0.5) * DELTA;
		vec3 axis = normalize(vec3(USERDATA1.z - 0.5, 0.6, USERDATA1.y - 0.9));
		float c = cos(a);
		float s = sin(a);
		for (int i = 0; i < 3; i++) {
			vec3 v = TRANSFORM[i].xyz;
			TRANSFORM[i].xyz = v * c + cross(axis, v) * s + axis * dot(axis, v) * (1.0 - c);
		}
		if (age > 0.8) {
			for (int i = 0; i < 3; i++) {
				TRANSFORM[i].xyz *= exp(-14.0 * DELTA);
			}
		}
	}
}

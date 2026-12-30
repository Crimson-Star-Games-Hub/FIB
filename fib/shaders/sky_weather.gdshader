shader_type sky;
// Cel dinàmic: barreja els HDRI de dia, capvespre i nit segons l'hora i hi
// afegeix estrelles i lluna de nit, núvols lents de dia i llamps de tempesta.
// Cada HDRI es gira i es deforma una mica perquè el seu sol quedi exactament
// on és la llum direccional.
// El controla `scripts/sky_weather.gd` (no s'usa sol).

uniform sampler2D panorama_day : filter_linear_mipmap, repeat_enable;
uniform sampler2D panorama_dusk : filter_linear_mipmap, repeat_enable;
uniform sampler2D panorama_night : filter_linear_mipmap, repeat_enable;
uniform float sky_energy = 1.0;
uniform float night_factor = 0.0;
uniform float dusk_factor = 0.0;
uniform vec3 sun_direction = vec3(0.0, 0.8, 0.6);
uniform vec3 sun_color : source_color = vec3(1.0, 0.95, 0.88);
uniform float sun_visible = 0.0;
uniform vec3 ground_color = vec3(0.2, 0.17, 0.13);
uniform float storm_strength = 0.0;
uniform float flash = 0.0;
uniform vec2 cloud_offset = vec2(0.0, 0.0);
uniform float cloud_coverage = 0.46;
uniform vec3 cloud_lit_color : source_color = vec3(0.9, 0.9, 0.94);
uniform vec3 cloud_dark_color : source_color = vec3(0.22, 0.24, 0.3);
uniform vec3 moon_direction = vec3(-0.42, 0.48, -0.77);
uniform float moon_radius = 0.042;

// On és el sol dins de cada HDRI: azimut i alçada, en radiants.
const vec2 DAY_PANO_SUN = vec2(0.5967, 0.8330);
const vec2 DUSK_PANO_SUN = vec2(0.6581, 0.0353);
// Fins a quina distància del sol (radiants) es deforma l'HDRI.
const float WARP_RADIUS = 1.35;
// Topall de lluminositat: el sol de l'HDRI ja el fa la llum direccional.
const float VIEW_CLAMP = 5.0;
const float RADIANCE_CLAMP = 2.0;
const vec3 NIGHT_HORIZON = vec3(0.045, 0.062, 0.105);
const vec3 NIGHT_ZENITH = vec3(0.010, 0.016, 0.038);
const float STORM_CLOUD_THRESHOLD = 0.02;
const float SUN_RADIUS = 0.0105;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec2 hash22(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash12(i);
	float b = hash12(i + vec2(1.0, 0.0));
	float c = hash12(i + vec2(0.0, 1.0));
	float d = hash12(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	mat2 rot = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8));
	for (int i = 0; i < 5; i++) {
		v += a * value_noise(p);
		p = rot * p * 2.04 + vec2(13.1, 7.7);
		a *= 0.5;
	}
	return v;
}

vec3 star_layer(vec2 suv, float density, float scale, float t) {
	vec2 g = suv * vec2(scale * 2.0, scale);
	vec2 cell = floor(g);
	vec2 f = fract(g) - 0.5;
	float h = hash12(cell + vec2(density * 173.0, 3.3));
	float present = step(1.0 - density, h);
	vec2 rnd = hash22(cell);
	vec2 off = (rnd - 0.5) * 0.72;
	float dist = length(f - off);
	float size = mix(0.035, 0.095, hash12(cell + 11.3));
	float core = smoothstep(size, size * 0.15, dist);
	float twinkle = 0.78 + 0.22 * sin(t * (1.4 + rnd.x * 2.8) + rnd.y * 6.2831);
	vec3 tint = mix(vec3(0.72, 0.82, 1.0), vec3(1.0, 0.88, 0.72), rnd.x);
	return tint * core * present * twinkle * (0.65 + rnd.y * 0.9);
}

vec2 aligned_uv(vec3 dir, vec2 pano_sun) {
	vec3 sdir = normalize(sun_direction);
	float near = 1.0 - smoothstep(0.0, WARP_RADIUS, acos(clamp(dot(dir, sdir), -1.0, 1.0)));
	float el = asin(clamp(dir.y, -1.0, 1.0)) + (pano_sun.y - asin(sdir.y)) * near;
	float az = atan(dir.x, -dir.z) - atan(sdir.x, -sdir.z) + pano_sun.x;
	return vec2(az / 6.28318530718 + 0.5, clamp(0.5 - el / 3.14159265359, 0.001, 0.999));
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	vec2 uv = vec2(atan(dir.x, -dir.z) / 6.28318530718 + 0.5,
		acos(clamp(dir.y, -1.0, 1.0)) / 3.14159265359);
	float top = AT_CUBEMAP_PASS ? RADIANCE_CLAMP : VIEW_CLAMP;
	vec3 day_col = min(textureLod(panorama_day, aligned_uv(dir, DAY_PANO_SUN), 0.0).rgb, vec3(top));
	vec3 dusk_col = min(textureLod(panorama_dusk, aligned_uv(dir, DUSK_PANO_SUN), 0.0).rgb, vec3(top));
	day_col = mix(day_col, dusk_col, clamp(dusk_factor, 0.0, 1.0));
	vec3 night_col = textureLod(panorama_night, uv, 0.0).rgb;
	// L'HDRI de nit té arbres i llums de poble a l'horitzó: només en fem servir
	// la volta i a sota hi va un degradat net.
	vec3 night_low = mix(NIGHT_HORIZON, NIGHT_ZENITH, smoothstep(0.0, 0.7, dir.y));
	night_col = mix(night_low, night_col, smoothstep(0.62, 0.92, dir.y));
	float night = clamp(night_factor, 0.0, 1.0);
	vec3 col = mix(day_col, night_col, smoothstep(0.0, 1.0, night)) * sky_energy;

	// Disc i halo del sol (als reflexos no: ja hi ha la llum direccional).
	if (!AT_CUBEMAP_PASS && sun_visible > 0.001) {
		float ang = acos(clamp(dot(dir, normalize(sun_direction)), -1.0, 1.0));
		float disc = 1.0 - smoothstep(SUN_RADIUS * 0.8, SUN_RADIUS, ang);
		float halo = exp(-ang * 30.0) * 1.2 + exp(-ang * 7.0) * 0.22;
		col += sun_color * (disc * 24.0 + halo) * sun_visible
			* smoothstep(-0.01, 0.01, dir.y) * (1.0 - storm_strength);
	}

	// Estrelles de la nit (només sobre l'horitzó i quan és fosc).
	float above = smoothstep(-0.02, 0.14, dir.y);
	float star_vis = smoothstep(0.55, 0.98, night) * above;
	if (star_vis > 0.001) {
		vec3 stars = star_layer(uv, 0.055, 150.0, TIME)
			+ star_layer(uv + vec2(0.37, 0.11), 0.032, 285.0, TIME * 0.73) * 0.7;
		col += stars * star_vis;
	}

	// Lluna amb halo, fases i maria procedural.
	vec3 mdir = normalize(moon_direction);
	float moon_ang = acos(clamp(dot(dir, mdir), -1.0, 1.0));
	float moon_vis = smoothstep(0.45, 0.95, night) * smoothstep(0.0, 0.10, dir.y);
	if (moon_vis > 0.001) {
		float disc = 1.0 - smoothstep(moon_radius * 0.96, moon_radius, moon_ang);
		float glow = exp(-moon_ang * 42.0) * 0.6 + exp(-moon_ang * 11.0) * 0.14;
		vec3 up_ref = abs(mdir.y) > 0.95 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0);
		vec3 right = normalize(cross(up_ref, mdir));
		vec3 up = cross(mdir, right);
		vec2 mp = vec2(dot(dir, right), dot(dir, up)) / moon_radius;
		float maria = fbm(mp * 2.3 + vec2(3.1, 1.7));
		float detail = value_noise(mp * 8.0 + 5.0);
		float limb = sqrt(max(0.0, 1.0 - dot(mp, mp)));
		float shade = 0.72 + 0.28 * smoothstep(0.34, 0.72, maria) - 0.12 * detail;
		float phase_shadow = smoothstep(0.62, 1.02, length(mp - vec2(0.55, 0.25)));
		float lit = clamp(shade * mix(0.42, 1.0, phase_shadow) * (0.5 + 0.5 * limb), 0.0, 1.0);
		vec3 moon_col = vec3(0.92, 0.94, 1.0) * (lit * disc * 2.5 + glow);
		col += moon_col * moon_vis;
	}

	// Núvols lents (dia) i cobertura de tempesta (pluja).
	if (dir.y > 0.002) {
		vec2 cp = dir.xz / (dir.y + 0.22) * 1.75 + cloud_offset;
		float n1 = fbm(cp * 1.35);
		float n2 = fbm(cp * 2.85 + vec2(5.2, 1.3));
		float density = n1 * 0.72 + n2 * 0.28;
		// `cov` és el llindar: com més baix, més cel tapat.
		float cov = mix(clamp(cloud_coverage, 0.05, 0.95), STORM_CLOUD_THRESHOLD, storm_strength);
		float soft = mix(0.18, 0.30, storm_strength);
		float cloud = smoothstep(cov, cov + soft, density);
		cloud *= smoothstep(0.01, 0.13, dir.y);
		if (cloud > 0.001) {
			float lit = smoothstep(0.35, 0.78, n1) * (0.65 + 0.35 * n2);
			vec3 ccol = mix(cloud_dark_color, cloud_lit_color, lit);
			ccol = mix(ccol, vec3(0.15, 0.17, 0.21), storm_strength * 0.55);
			ccol *= mix(1.0, 0.22, night);
			ccol += vec3(0.75, 0.84, 1.0) * flash * (0.55 + 0.85 * (1.0 - density));
			col = mix(col, ccol, cloud * mix(0.88, 0.97, storm_strength));
		}
	}

	// El llampega il·lumina tot el cel fins i tot on no hi ha núvols.
	col += vec3(0.55, 0.68, 0.95) * flash * 0.22;
	// Als reflexos i a l'ambient, l'hemisferi de sota és el rebot del terra.
	if (AT_CUBEMAP_PASS) {
		col = mix(ground_color, col, smoothstep(-0.12, 0.02, dir.y));
	}
	COLOR = col;
}

shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Terra de marbre art déco de la mansió: lloses fosques i clares, filets de
// llautó encastats, sanefa que segueix la sala i, si n'hi ha, un sol radiant.
// Tot és una sola superfície: abans eren desenes de caixes daurades al terra.

uniform sampler2D dark_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D light_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 dark_tint : source_color = vec3(1.0);
uniform vec3 light_tint : source_color = vec3(1.0);
uniform vec3 accent_tint : source_color = vec3(0.10, 0.16, 0.13);
uniform vec3 brass : source_color = vec3(0.70, 0.50, 0.22);
uniform float tex_scale = 0.42;

// Sala en coordenades del món: centre i mitges mides.
uniform vec2 room_center = vec2(0.0);
uniform vec2 room_half = vec2(13.5);
uniform float slab = 1.5;
uniform float border = 0.9;
// Sol radiant: centre (x, z) i radi (0, cap).
uniform vec3 sun = vec3(0.0);
uniform float gloss : hint_range(0.0, 1.0) = 0.8;
uniform float dirt_amount : hint_range(0.0, 1.0) = 0.35;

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
	vec2 dx = dFdx(m);
	vec2 dy = dFdy(m);
	float pixel = max(length(dx), length(dy));
	float w = max(pixel * 0.8, 0.0008);

	vec2 p = m - room_center;
	vec2 inside = room_half - abs(p);
	float wall = min(inside.x, inside.y);

	// Quantes lloses senceres hi caben, perquè la trama quedi centrada.
	vec2 field_half = room_half - border;
	vec2 count = max(floor(field_half * 2.0 / slab + 0.5), vec2(1.0));
	vec2 piece = field_half * 2.0 / count;
	vec2 g = (p + field_half) / piece;
	vec2 id = floor(g);
	vec2 local = (g - id - 0.5) * piece;
	vec2 edge2 = piece * 0.5 - abs(local);
	float edge = min(edge2.x, edge2.y);

	// 0 fosc, 1 clar, 2 color
	float light = 0.0;
	float accent = 0.0;
	float metal = 0.0;
	float key = _hash(id + 7.3);

	// Rombe a cada encreuament de quatre lloses.
	vec2 corner = piece * 0.5 - abs(local);
	float diamond = corner.x + corner.y - slab * 0.20;
	light = 1.0 - smoothstep(-w, w, diamond);
	metal = 1.0 - smoothstep(0.007, 0.007 + w, abs(diamond));
	float seam = (1.0 - smoothstep(0.0012, 0.0012 + w, edge)) * (1.0 - light);

	// Sanefa de la vora: clar, fosc i clar amb filets.
	float in_border = 1.0 - smoothstep(border - w, border + w, wall);
	float band = smoothstep(border * 0.36 - w, border * 0.36 + w, wall) * (1.0 - smoothstep(border * 0.74 - w, border * 0.74 + w, wall));
	light = mix(light, 1.0 - band, in_border * step(border * 0.12, wall));
	light = mix(light, 0.0, 1.0 - smoothstep(border * 0.12 - w, border * 0.12 + w, wall));
	metal *= 1.0 - in_border;
	seam *= 1.0 - in_border;
	for (int i = 0; i < 4; i++) {
		float at = border * (i == 0 ? 0.12 : (i == 1 ? 0.36 : (i == 2 ? 0.74 : 1.0)));
		metal = max(metal, 1.0 - smoothstep(0.009, 0.009 + w, abs(wall - at)));
	}

	if (sun.z > 0.0) {
		vec2 q = m - sun.xy;
		float r = length(q);
		float disc = 1.0 - smoothstep(sun.z - w, sun.z + w, r);
		float a = atan(q.y, q.x) / 6.28318 * 32.0;
		float ray = abs(fract(a) - 0.5);
		float arc = 6.28318 * r / 32.0;
		float inner = sun.z * 0.80;
		float body = step(r, inner);
		float ray_light = 1.0 - smoothstep(-w, w, (ray - 0.25) * arc);
		float s_light = mix(0.0, ray_light, body);
		float s_metal = (1.0 - smoothstep(0.006, 0.006 + w, abs(ray - 0.25) * arc)) * body;
		s_metal = max(s_metal, 1.0 - smoothstep(0.014, 0.014 + w, abs(r - inner)));
		s_metal = max(s_metal, 1.0 - smoothstep(0.014, 0.014 + w, abs(r - sun.z)));
		s_metal = max(s_metal, 1.0 - smoothstep(0.008, 0.008 + w, abs(r - sun.z * 0.90)));
		accent = step(inner, r) * step(r, sun.z * 0.90);
		light = mix(light, s_light, disc);
		metal = mix(metal, s_metal, disc);
		seam *= 1.0 - disc;
		accent *= disc;
		id = mix(id, vec2(floor(a + 0.25), 99.0), disc);
	}

	vec2 shift = vec2(_hash(id + 3.1), _hash(id + 41.7)) * 5.0;
	float turn = step(0.5, key);
	vec2 uv = mix(m, m.yx * vec2(1.0, -1.0), turn) * tex_scale + shift;
	vec3 dark = textureGrad(dark_tex, uv, dx * tex_scale, dy * tex_scale).rgb * dark_tint;
	vec3 clear = textureGrad(light_tex, uv, dx * tex_scale, dy * tex_scale).rgb * light_tint;
	vec3 base = mix(dark, clear, light);
	base = mix(base, dark * 0.5 + accent_tint * (0.6 + dot(clear, vec3(0.6))), accent * 0.8);
	base *= 0.93 + 0.14 * key;

	float large = _noise(m * 0.45 + 3.0);
	float mid = _noise(m * 2.1 + 11.0);
	float fine = _noise(m * 13.0);
	// El pas de la gent apaga la cera pel mig de la sala.
	float dull = smoothstep(0.35, 0.8, large * 0.6 + mid * 0.4) * dirt_amount;
	float corner_dirt = exp(-max(wall, 0.0) * 5.0) * dirt_amount;
	base = mix(base, base * 0.55 + vec3(0.020, 0.016, 0.011), clamp(dull * 0.35 + corner_dirt * 0.7, 0.0, 1.0));
	base = mix(base, base * 0.35, seam * 0.8);
	vec3 gold = brass * (0.75 + 0.35 * fine);

	ALBEDO = mix(base, gold, metal);
	METALLIC = metal * 0.95;
	ROUGHNESS = clamp(mix(mix(0.62, 0.13, gloss), 0.30, metal) + dull * 0.30 + corner_dirt * 0.3 + (fine - 0.5) * 0.05 + seam * 0.4, 0.06, 1.0);
	SPECULAR = 0.5;
	// Cada llosa cau una mica diferent: el reflex es trenca a les juntes.
	vec2 tilt = (vec2(_hash(id + 17.0), _hash(id + 29.0)) - 0.5) * 0.010;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(tilt.x, 1.0, tilt.y)), 0.0)).xyz);
}

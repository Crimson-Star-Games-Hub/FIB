shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// Mar de la Platja del Naufragi: onades analítiques, fresnel de posta de sol,
// escuma a la línia de la marea, refracció real per pantalla i absorció
// submarina (el fons marí es veu desplaçat per les normals de l'onada i es
// tenyeix segons el gruix d'aigua que travessa la llum).

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;

uniform vec3 deep_color : source_color = vec3(0.016, 0.045, 0.058);
uniform vec3 shallow_color : source_color = vec3(0.065, 0.145, 0.145);
uniform vec3 scatter_color : source_color = vec3(0.045, 0.155, 0.145);
uniform vec3 sky_color : source_color = vec3(0.95, 0.55, 0.31);
uniform vec3 foam_color : source_color = vec3(0.72, 0.74, 0.69);
uniform float wave_amp = 0.085;
uniform float wave_speed = 0.55;
uniform float normal_strength = 4.2;
uniform float roughness_v = 0.09;
// Relleu fi de l'aigua (mapa de normals que es desplaça en dues direccions).
uniform sampler2D ripple_tex : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float ripple_strength = 0.22;
// Refracció: desplaçament màxim en pantalla (atenuat amb la distància).
uniform float refraction_strength = 0.034;
// Absorció per metre d'aigua (R, G i B s'atenuen a ritmes diferents).
uniform float absorption = 1.5;
// Brillantor de les càustiques sobre el fons marí poc profund.
uniform float caustic_strength = 0.22;

varying vec3 world_pos;

float wave_h(vec2 p, float t) {
	return sin(p.x * 0.16 + p.y * 0.10 + t * 0.80) * 0.55
		+ sin(p.x * 0.37 - p.y * 0.23 + t * 1.25) * 0.28
		+ sin(p.x * 0.07 + p.y * 0.31 - t * 0.55) * 0.35;
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += wave_h(wp.xz, TIME * wave_speed) * wave_amp;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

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

// Profunditat lineal (en espai de vista) a partir del buffer de profunditat.
float linear_depth(vec2 uv, mat4 inv_proj) {
	float d = texture(depth_tex, uv).x;
	vec4 ndc = vec4(uv * 2.0 - 1.0, d, 1.0);
	vec4 view = inv_proj * ndc;
	view.xyz /= view.w;
	return -view.z;
}

void fragment() {
	float t = TIME * wave_speed;
	vec2 p = world_pos.xz;
	float a = p.x * 0.16 + p.y * 0.10 + t * 0.80;
	float b = p.x * 0.37 - p.y * 0.23 + t * 1.25;
	float c = p.x * 0.07 + p.y * 0.31 - t * 0.55;
	float hx = cos(a) * 0.16 * 0.55 + cos(b) * 0.37 * 0.28 + cos(c) * 0.07 * 0.35;
	float hz = cos(a) * 0.10 * 0.55 - cos(b) * 0.23 * 0.28 + cos(c) * 0.31 * 0.35;
	hx += cos(p.x * 1.35 + p.y * 0.55 + t * 2.1) * 0.07 + cos(p.x * 2.4 - p.y * 0.9 - t * 2.6) * 0.035;
	hz += cos(p.x * 1.35 + p.y * 0.55 + t * 2.1) * 0.03 + cos(p.y * 1.9 + p.x * 0.6 + t * 1.9) * 0.075;
	float near_fade = 1.0 / (1.0 + length(VERTEX) * 0.028);
	vec2 ripple = texture(ripple_tex, p * 0.23 + vec2(t * 0.055, t * 0.03)).xy
		+ texture(ripple_tex, p.yx * 0.083 - vec2(t * 0.02, t * 0.035)).xy - 1.0;
	vec3 wn = normalize(vec3(-hx * wave_amp * normal_strength, 1.0, -hz * wave_amp * normal_strength));
	wn = normalize(wn + vec3(ripple.x, 0.0, ripple.y) * ripple_strength * near_fade);
	vec3 wn_view = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	NORMAL = wn_view;

	// Gruix d'aigua entre la superfície i el que hi ha darrere (fons o buc).
	float frag_depth = -VERTEX.z;
	float scene_depth = linear_depth(SCREEN_UV, INV_PROJECTION_MATRIX);

	// Mostra refringida: desplacem la UV segons la normal de l'onada. Si la
	// mostra cau damunt d'un objecte que és per sobre de l'aigua (moll, casc),
	// tornem a la mostra directa per no arrossegar la seva vora dins l'aigua.
	float dist_fade = clamp(1.0 - frag_depth / 160.0, 0.25, 1.0);
	vec2 refr_uv = clamp(SCREEN_UV + NORMAL.xy * refraction_strength * dist_fade,
		vec2(0.001), vec2(0.999));
	float refr_scene_depth = linear_depth(refr_uv, INV_PROJECTION_MATRIX);
	if (refr_scene_depth < frag_depth + 0.02) {
		refr_uv = SCREEN_UV;
		refr_scene_depth = scene_depth;
	}
	float refr_depth = max(refr_scene_depth - frag_depth, 0.0);
	vec3 scene_col = texture(screen_tex, refr_uv).rgb;

	// Absorció submarina: el vermell desapareix abans que el blau/verd i el
	// fons es fon amb el color de dispersió de l'aigua a mesura que és més fondo.
	vec3 absorb = vec3(0.60, 0.15, 0.11) * absorption;
	vec3 trans = exp(-absorb * refr_depth);
	vec3 underwater = mix(shallow_color, deep_color, smoothstep(0.0, 8.0, refr_depth));
	vec3 refracted = scene_col * trans + underwater * (1.0 - trans);

	// Càustiques subtils sobre el fons marí poc profund.
	float c1 = sin(p.x * 2.1 + p.y * 1.3 + t * 2.3 + sin(p.y * 1.7 - t * 1.1));
	float c2 = sin(p.y * 2.4 - p.x * 1.1 - t * 1.9 + sin(p.x * 1.3 + t * 0.9));
	float caustic = pow(abs(c1 * c2), 4.0);
	refracted += scatter_color * caustic * caustic_strength
		* exp(-refr_depth * 0.35) * (1.0 - clamp(refr_depth * 0.15, 0.0, 0.7));

	vec3 v = normalize(VIEW);
	float fres = pow(1.0 - clamp(dot(wn_view, v), 0.0, 1.0), 4.0);

	// Escuma: depèn de l'aigua que hi ha de debò a sota, així ressegueix la costa,
	// les roques, els pilots i el casc. `column` és la fondària vertical en metres.
	vec4 ground_view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_tex, SCREEN_UV).x, 1.0);
	float ground_y = (INV_VIEW_MATRIX * vec4(ground_view.xyz / ground_view.w, 1.0)).y;
	float column = max(world_pos.y - ground_y, 0.0);
	vec2 q = p + (vec2(_noise(p * 1.1 + t * 0.2), _noise(p * 1.1 + 31.0 - t * 0.17)) - 0.5) * 0.9;
	float cells = abs(_noise(q * 3.4 + vec2(t * 0.35, -t * 0.22)) - 0.5) + abs(_noise(q * 8.3 - vec2(t * 0.3, t * 0.4)) - 0.5) * 0.7;
	float lace = clamp(1.0 - cells * 2.1, 0.0, 1.0) * 0.8 + _noise(q * 21.0) * 0.2;
	float swell = _noise(vec2(p.x * 0.16, t * 0.35)) - 0.5;
	float wash = 1.0 - smoothstep(0.015, 0.11 + swell * 0.12, column);
	float roll = fract(column * 1.35 + t * 0.16 + swell * 0.5);
	float breaker = smoothstep(0.80, 0.97, roll) * (1.0 - smoothstep(0.97, 1.0, roll))
		* (1.0 - smoothstep(0.42, 0.85, column)) * smoothstep(0.38, 0.62, _noise(p * vec2(0.12, 0.3) + 9.0));
	float contact = 1.0 - smoothstep(0.0, 0.35, scene_depth - frag_depth);
	float foam = clamp(wash * smoothstep(0.38, 0.86, lace + wash * wash * 0.45)
		+ breaker * smoothstep(0.36, 0.80, lace) * 0.85 + contact * smoothstep(0.35, 0.80, lace) * 0.7, 0.0, 1.0);

	// La superfície combina la refracció amb el reflex del cel de posta de sol;
	// l'escuma tapa el fons a la línia de la marea.
	float shallow_tint = 1.0 - smoothstep(0.1, 1.2, column);
	// L'escuma és blanca només si el cel la il·lumina.
	vec3 foam_lit = foam_color * clamp(dot(sky_color, vec3(0.3, 0.55, 0.15)) * 2.3, 0.02, 1.0);
	vec3 body = mix(refracted, mix(deep_color, shallow_color, shallow_tint), 0.18);
	vec3 col = mix(body, sky_color, clamp(fres * 0.56, 0.0, 0.56));
	col = mix(col, foam_lit, foam * 0.90);

	// El color ja ve il·luminat de la pantalla (o és el cel/escuma): va a
	// EMISSION perquè la llum directa no el torni a multiplicar. El PBR queda
	// per a l'especular i els reflexos d'entorn/SSR (roughness baixa).
	ALBEDO = vec3(0.0);
	ROUGHNESS = mix(roughness_v, 0.52, foam);
	METALLIC = 0.0;
	SPECULAR = 0.70;
	EMISSION = col + sky_color * fres * 0.30;
}

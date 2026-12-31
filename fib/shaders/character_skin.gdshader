shader_type spatial;
render_mode cull_back;
// Pell dels personatges modulars. La dispersió subsuperficial es fa dins de la
// funció de llum (la vora de l'ombra s'enrogeix i el vermell llegeix la normal
// suau), sense la passada de pantalla de Godot: no costa gairebé res i funciona
// a les finestres amb fons transparent (`CharacterPreview`).
// La cicatriu és una capa RGBA opcional en el mateix espai UV que la pell.
// Els colors de vèrtex (`characters_source/skin_bake.py`) diuen on hi ha ombra
// (R), greix (G), sang (B) i barba (A): sense aquestes diferències de brillantor
// i de color entre zones, la pell sembla de cera.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D pore_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D blotch_tex : filter_linear_mipmap, repeat_enable;
uniform bool use_scar = false;
uniform sampler2D scar_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D scar_normal_tex : hint_normal, filter_linear_mipmap, repeat_disable;
// Mitjana de la cara a la textura i color real que li toca al to de pell.
uniform vec3 mean = vec3(0.6, 0.38, 0.26);
uniform vec3 target = vec3(0.5, 0.3, 0.2);
uniform float contrast = 1.25;
uniform float normal_strength = 0.55;
uniform float pore_strength = 0.55;
uniform float pore_scale = 26.0;
uniform float roughness = 0.52;
uniform float specular_f0 = 0.028;
uniform float scatter = 1.0;
// Correcció del color de cada to (els blancs de les fotos tiren a rosa).

// Propis de cada persona: comparteixen material.
// 0 a les malles sense colors de vèrtex (braços en primera persona).
instance uniform float zones = 1.0;
instance uniform float stubble : hint_range(0.0, 1.0) = 0.0;
instance uniform float dirt : hint_range(0.0, 1.0) = 0.0;
instance uniform float freckles : hint_range(0.0, 1.0) = 0.0;
instance uniform float blotch_offset = 0.0;
// Pell de Ghoul: gris de cuir vell, clapes fosques i relleu esquerdat.
instance uniform float decay : hint_range(0.0, 1.0) = 0.0;

varying vec3 soft_normal;

// Illa UV de l'interior de la boca: hi arriba poca llum.
const vec2 MOUTH_UV_MIN = vec2(0.772, 0.855);
const float MOUTH_DARK = 0.22;
const vec3 DIRT_COLOR = vec3(0.115, 0.085, 0.060);
const vec3 DECAY_TINT = vec3(1.00, 0.93, 0.74);
const vec3 DECAY_DARK = vec3(0.090, 0.050, 0.038);
const float DECAY_RELIEF = 1.5;

// Punts rodons repartits a l'atzar, de mides i intensitats diferents.
float spots(vec2 p) {
	vec2 cell = floor(p);
	vec3 h = fract(sin(vec3(dot(cell, vec2(127.1, 311.7)), dot(cell, vec2(269.5, 183.3)), dot(cell, vec2(419.2, 371.9)))) * 43758.5453);
	float size = 0.10 + 0.20 * h.z;
	return (1.0 - smoothstep(size * 0.5, size, distance(fract(p), 0.3 + 0.4 * h.xy))) * step(0.45, h.z) * h.x;
}

void fragment() {
	vec4 zone = mix(vec4(1.0, 0.40, 0.0, 0.0), COLOR, zones);
	vec3 base = texture(albedo_tex, UV).rgb;
	vec3 n = texture(normal_tex, UV).rgb;
	vec3 pore = texture(pore_tex, UV * pore_scale).rgb;
	vec2 fine = texture(pore_tex, UV * pore_scale * 3.7).rg - 0.5;
	vec2 relief = (pore.rg - 0.5) + fine * 0.6;
	base = target * pow(base / mean, vec3(contrast));
	float scar = 0.0;
	if (use_scar) {
		vec4 s = texture(scar_tex, UV);
		scar = s.a;
		base = mix(base, target * pow(s.rgb / mean, vec3(contrast)), scar);
		n = mix(n, texture(scar_normal_tex, UV).rgb, scar);
	}
	float lips = smoothstep(1.35, 1.75, base.r / max(base.g, 0.004) * target.g / target.r);
	n.xy += relief * pore_strength * (1.0 - lips * 0.5);
	soft_normal = NORMAL;
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = normal_strength;

	// Clapes: sang a flor de pell en unes zones, groc i gris en d'altres.
	vec2 shift = vec2(blotch_offset, blotch_offset * 0.37);
	float broad = texture(blotch_tex, UV * 3.1 + shift).r;
	float small = texture(blotch_tex, UV * 13.0 + shift).r;
	float mottle = broad * 0.6 + small * 0.4 - 0.5;
	base *= 1.0 + mottle * 0.22;
	float blood = (zone.b * (0.55 + small * 0.4) + max(mottle, 0.0) * 0.30) * mix(0.55, 1.0, scatter);
	base *= mix(vec3(1.0), vec3(1.05, 0.82, 0.72), clamp(blood, 0.0, 1.0));
	base *= mix(vec3(1.0), vec3(0.97, 0.98, 0.90), clamp(-mottle * 1.6, 0.0, 1.0));
	// Pigues: taques petites al nas i a les galtes.
	if (freckles > 0.0) {
		float speck = max(spots(UV * 150.0), spots(UV * 235.0 + 7.3) * 0.7);
		base *= mix(vec3(1.0), vec3(0.70, 0.56, 0.44), speck * freckles * clamp(zone.b * 1.6, 0.0, 1.0));
	}
	// Ombra de barba afaitada.
	float hairs = 0.55 + 0.9 * clamp(0.5 - fine.x - fine.y, 0.0, 1.0);
	float beard = clamp(zone.a * stubble * hairs, 0.0, 1.0);
	base = mix(base, base * vec3(0.42, 0.40, 0.39), beard * 0.85);
	// Brutícia i suor seca, sobretot on la pell fa plec.
	float grime = dirt * clamp(smoothstep(0.42, 0.75, broad * 0.6 + small * 0.4) + (1.0 - zone.r) * 0.9, 0.0, 1.0);
	base = mix(base, DIRT_COLOR, grime * 0.55);

	if (decay > 0.0) {
		// Dues escales de clapa: grans de pell morta i petites d'esquerda.
		float patches = smoothstep(0.50, 0.62, broad * 0.6 + small * 0.4);
		float crack = texture(blotch_tex, UV * 34.0 + shift * 2.0).r;
		vec3 dead = vec3(dot(base, vec3(0.35, 0.50, 0.15))) * DECAY_TINT * (0.72 + crack * 0.45);
		dead = mix(dead, DECAY_DARK, patches * 0.60 + smoothstep(0.55, 0.70, crack) * 0.25);
		base = mix(base, dead * mix(0.45, 1.0, zone.r), decay);
		vec2 slope = vec2(texture(blotch_tex, UV * 34.0 + shift * 2.0 + vec2(0.012, 0.0)).r,
			texture(blotch_tex, UV * 34.0 + shift * 2.0 + vec2(0.0, 0.012)).r) - crack;
		NORMAL_MAP = vec3(n.xy + slope * DECAY_RELIEF * decay, n.z);
		NORMAL_MAP_DEPTH = mix(normal_strength, 1.0, decay);
	}

	// Interior de la boca: hi arriba poca llum.
	if (UV.x > MOUTH_UV_MIN.x && UV.y > MOUTH_UV_MIN.y) {
		base *= MOUTH_DARK;
	}
	float cavity = mix(0.45, 1.0, zone.r);
	ALBEDO = min(base * mix(vec3(0.66, 0.50, 0.46), vec3(1.0), smoothstep(0.10, 0.75, zone.r)), vec3(0.9));
	float rough = roughness + 0.17 - zone.g * 0.15 - lips * 0.12 - scar * 0.08;
	rough += (small - 0.5) * 0.12 + length(relief) * 0.22 + beard * 0.12 + grime * 0.15;
	ROUGHNESS = clamp(rough, 0.24, 1.0);
	METALLIC = 0.0;
	SPECULAR = 0.30 * cavity;
	AO = zone.r;
	AO_LIGHT_AFFECT = 0.35;
}

float lobe(float nh, float nl, float nv, float rough) {
	float a = rough * rough;
	float a2 = a * a;
	float d = nh * nh * (a2 - 1.0) + 1.0;
	float vis = 0.5 / max(mix(2.0 * nl * nv, nl + nv, a), 0.001);
	return a2 / (PI * d * d) * vis;
}

void light() {
	vec3 lit = LIGHT_COLOR * ATTENUATION;
	float sharp = dot(NORMAL, LIGHT);
	float soft = dot(normalize(soft_normal), LIGHT);
	vec3 wrap = vec3(0.16, 0.055, 0.03) * scatter;
	vec3 nl3 = mix(vec3(sharp), vec3(soft), vec3(0.55, 0.22, 0.10) * scatter);
	DIFFUSE_LIGHT += clamp((nl3 + wrap) / ((1.0 + wrap) * (1.0 + wrap)), 0.0, 1.0) * lit / PI;
	float nl = clamp(sharp, 0.0, 1.0);
	vec3 h = normalize(LIGHT + VIEW);
	float nh = clamp(dot(NORMAL, h), 0.0, 1.0);
	float nv = clamp(dot(NORMAL, VIEW), 0.02, 1.0);
	float fresnel = specular_f0 + (1.0 - specular_f0) * pow(1.0 - clamp(dot(h, VIEW), 0.0, 1.0), 5.0);
	// Dos lòbuls: la pell és mat amb una capa fina de greix.
	float spec = mix(lobe(nh, nl, nv, min(ROUGHNESS * 1.25, 1.0)), lobe(nh, nl, nv, ROUGHNESS * 0.78), 0.22);
	SPECULAR_LIGHT += vec3(spec * fresnel * nl) * lit * SPECULAR_AMOUNT;
}

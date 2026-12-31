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
// Porta la textura a la reflectància real de cada to de pell.
uniform float level = 1.0;
// Relació vermell/verd mitjana del to: el que la supera de llarg són llavis.
uniform float red_ratio = 1.6;
uniform float normal_strength = 0.9;
uniform float pore_strength = 0.55;
uniform float pore_scale = 26.0;
uniform float roughness = 0.52;
uniform float specular_f0 = 0.028;
uniform float scatter = 1.0;
// Correcció del color de cada to (els blancs de les fotos tiren a rosa).
uniform vec3 warmth = vec3(1.0);

// Propis de cada persona: comparteixen material.
// 0 a les malles sense colors de vèrtex (braços en primera persona).
instance uniform float zones = 1.0;
instance uniform float stubble : hint_range(0.0, 1.0) = 0.0;
instance uniform float dirt : hint_range(0.0, 1.0) = 0.0;
instance uniform float freckles : hint_range(0.0, 1.0) = 0.0;
instance uniform float blotch_offset = 0.0;

varying vec3 soft_normal;

// Illa UV de la cavitat de la boca: passa a pocs mil·límetres de la galta i la
// travessava. Les seves normals miren endins, i per tant així s'encongeix.
const vec2 MOUTH_UV_MIN = vec2(0.772, 0.855);
const float MOUTH_SHRINK = 0.010;
const vec3 DIRT_COLOR = vec3(0.115, 0.085, 0.060);

// Punts rodons repartits a l'atzar, de mides i intensitats diferents.
float spots(vec2 p) {
	vec2 cell = floor(p);
	vec3 h = fract(sin(vec3(dot(cell, vec2(127.1, 311.7)), dot(cell, vec2(269.5, 183.3)), dot(cell, vec2(419.2, 371.9)))) * 43758.5453);
	float size = 0.10 + 0.20 * h.z;
	return (1.0 - smoothstep(size * 0.5, size, distance(fract(p), 0.3 + 0.4 * h.xy))) * step(0.45, h.z) * h.x;
}

void vertex() {
	if (UV.x > MOUTH_UV_MIN.x && UV.y > MOUTH_UV_MIN.y) {
		VERTEX += NORMAL * MOUTH_SHRINK;
	}
}

void fragment() {
	vec4 zone = mix(vec4(1.0, 0.40, 0.0, 0.0), COLOR, zones);
	vec3 base = texture(albedo_tex, UV).rgb;
	vec3 n = texture(normal_tex, UV).rgb;
	vec3 pore = texture(pore_tex, UV * pore_scale).rgb;
	vec2 fine = texture(pore_tex, UV * pore_scale * 3.7).rg - 0.5;
	vec2 relief = (pore.rg - 0.5) + fine * 0.6;
	float scar = 0.0;
	if (use_scar) {
		vec4 s = texture(scar_tex, UV);
		scar = s.a;
		base = mix(base, s.rgb, scar);
		n = mix(n, texture(scar_normal_tex, UV).rgb, scar);
	}
	float lips = smoothstep(1.35, 1.75, base.r / max(base.g, 0.004) / red_ratio);
	n.xy += relief * pore_strength * (1.0 - lips * 0.5);
	soft_normal = NORMAL;
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = normal_strength;

	// Clapes: sang a flor de pell en unes zones, groc i gris en d'altres.
	vec2 shift = vec2(blotch_offset, blotch_offset * 0.37);
	float broad = texture(blotch_tex, UV * 3.1 + shift).r;
	float small = texture(blotch_tex, UV * 13.0 + shift).r;
	float mottle = broad * 0.6 + small * 0.4 - 0.5;
	base *= level * warmth;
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
	base = mix(base, DIRT_COLOR * (0.6 + level * 0.4), grime * 0.55);

	float cavity = mix(0.45, 1.0, zone.r);
	ALBEDO = base * mix(vec3(0.66, 0.50, 0.46), vec3(1.0), smoothstep(0.10, 0.75, zone.r));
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

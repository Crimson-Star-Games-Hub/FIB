shader_type spatial;
render_mode cull_back;
// Pell dels personatges modulars. La dispersió subsuperficial es fa dins de la
// funció de llum (la vora de l'ombra s'enrogeix i el vermell llegeix la normal
// suau), sense la passada de pantalla de Godot: no costa gairebé res i funciona
// a les finestres amb fons transparent (`CharacterPreview`).
// La cicatriu és una capa RGBA opcional en el mateix espai UV que la pell.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D pore_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool use_scar = false;
uniform sampler2D scar_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D scar_normal_tex : hint_normal, filter_linear_mipmap, repeat_disable;
// Porta la textura a la reflectància real de cada to de pell.
uniform float level = 1.0;
// Relació vermell/verd mitjana del to: el que la supera de llarg són llavis.
uniform float red_ratio = 1.6;
uniform float normal_strength = 0.55;
uniform float pore_strength = 0.35;
uniform float pore_scale = 18.0;
uniform float roughness = 0.52;
uniform float specular_f0 = 0.028;
uniform float scatter = 1.0;

varying vec3 soft_normal;

// Illa UV de la cavitat de la boca: passa a pocs mil·límetres de la galta i la
// travessava. Les seves normals miren endins, i per tant així s'encongeix.
const vec2 MOUTH_UV_MIN = vec2(0.772, 0.855);
const float MOUTH_SHRINK = 0.010;

void vertex() {
	if (UV.x > MOUTH_UV_MIN.x && UV.y > MOUTH_UV_MIN.y) {
		VERTEX += NORMAL * MOUTH_SHRINK;
	}
}

void fragment() {
	vec3 base = texture(albedo_tex, UV).rgb;
	vec3 n = texture(normal_tex, UV).rgb;
	vec2 pore = texture(pore_tex, UV * pore_scale).rg - 0.5;
	float scar = 0.0;
	if (use_scar) {
		vec4 s = texture(scar_tex, UV);
		scar = s.a;
		base = mix(base, s.rgb, scar);
		n = mix(n, texture(scar_normal_tex, UV).rgb, scar);
	}
	float lips = smoothstep(1.35, 1.75, base.r / max(base.g, 0.004) / red_ratio);
	n.xy += pore * pore_strength * (1.0 - lips * 0.6);
	soft_normal = NORMAL;
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = normal_strength;
	ALBEDO = base * level;
	ROUGHNESS = clamp(roughness - lips * 0.16 - scar * 0.08 + length(pore) * 0.25, 0.2, 1.0);
	METALLIC = 0.0;
	SPECULAR = 0.35;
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
	vec3 wrap = vec3(0.32, 0.10, 0.05) * scatter;
	vec3 nl3 = mix(vec3(sharp), vec3(soft), vec3(0.75, 0.30, 0.15) * scatter);
	DIFFUSE_LIGHT += clamp((nl3 + wrap) / ((1.0 + wrap) * (1.0 + wrap)), 0.0, 1.0) * lit / PI;
	float nl = clamp(sharp, 0.0, 1.0);
	vec3 h = normalize(LIGHT + VIEW);
	float nh = clamp(dot(NORMAL, h), 0.0, 1.0);
	float nv = clamp(dot(NORMAL, VIEW), 0.02, 1.0);
	float fresnel = specular_f0 + (1.0 - specular_f0) * pow(1.0 - clamp(dot(h, VIEW), 0.0, 1.0), 5.0);
	// Dos lòbuls: la pell és mat amb una capa fina de greix.
	float spec = mix(lobe(nh, nl, nv, min(ROUGHNESS * 1.25, 1.0)), lobe(nh, nl, nv, ROUGHNESS * 0.72), 0.35);
	SPECULAR_LIGHT += vec3(spec * fresnel * nl) * lit * SPECULAR_AMOUNT;
}

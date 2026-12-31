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
// Mitjana de la cara a la textura i color real que li toca al to de pell.
uniform vec3 mean = vec3(0.6, 0.38, 0.26);
uniform vec3 target = vec3(0.5, 0.3, 0.2);
uniform float contrast = 1.25;
// Sang sota la pell a galtes, nas, orelles i barbeta.
uniform float flush = 0.55;
uniform float normal_strength = 0.55;
uniform float pore_strength = 0.35;
uniform float pore_scale = 18.0;
uniform float roughness = 0.52;
uniform float specular_f0 = 0.028;
uniform float scatter = 1.0;

varying vec3 soft_normal;

// Illa UV de l'interior de la boca: hi arriba poca llum.
const vec2 MOUTH_UV_MIN = vec2(0.772, 0.855);
const float MOUTH_DARK = 0.22;

float spot(vec2 uv, vec2 at, vec2 size) {
	vec2 d = (uv - at) / size;
	return exp(-dot(d, d));
}

void fragment() {
	vec3 base = texture(albedo_tex, UV).rgb;
	vec3 n = texture(normal_tex, UV).rgb;
	vec2 pore = texture(pore_tex, UV * pore_scale).rg - 0.5;
	base = target * pow(base / mean, vec3(contrast));
	float scar = 0.0;
	if (use_scar) {
		vec4 s = texture(scar_tex, UV);
		scar = s.a;
		base = mix(base, target * pow(s.rgb / mean, vec3(contrast)), scar);
		n = mix(n, texture(scar_normal_tex, UV).rgb, scar);
	}
	float lips = smoothstep(1.35, 1.75, base.r / max(base.g, 0.004) * target.g / target.r);
	// La cara és simètrica a la textura respecte de v = 0.517.
	vec2 face = vec2(UV.x, abs(UV.y - 0.517));
	float nose = spot(face, vec2(0.877, 0.0), vec2(0.014, 0.016));
	float blood = 0.8 * nose + 0.75 * spot(face, vec2(0.882, 0.062), vec2(0.022, 0.028))
		+ spot(face, vec2(0.846, 0.141), vec2(0.022, 0.022)) + 0.35 * spot(face, vec2(0.937, 0.0), vec2(0.014, 0.022));
	float blotch = texture(pore_tex, UV * 0.9).r - 0.5;
	blood = clamp(blood + blotch * 0.35, 0.0, 1.0) * flush * scatter * (1.0 - lips);
	base *= mix(vec3(1.0), vec3(1.04, 0.74, 0.72), blood);
	if (UV.x > MOUTH_UV_MIN.x && UV.y > MOUTH_UV_MIN.y) {
		base *= MOUTH_DARK;
	}
	n.xy += pore * pore_strength * (1.0 - lips * 0.6);
	soft_normal = NORMAL;
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = normal_strength;
	ALBEDO = clamp(base, 0.0, 0.9);
	ROUGHNESS = clamp(roughness - lips * 0.16 - nose * 0.08 - scar * 0.08 + length(pore) * 0.25, 0.2, 1.0);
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
	vec3 wrap = vec3(0.24, 0.08, 0.04) * scatter;
	vec3 nl3 = mix(vec3(sharp), vec3(soft), vec3(0.55, 0.28, 0.15) * scatter);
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

shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Roba: difusa i plecs del GLB amb un teixit fi repetit a sobre, perquè de prop
// es vegi el fil i no la trama gruixuda de la textura.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D weave_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float roughness = 0.84;
uniform float specular = 0.22;
uniform float normal_strength = 0.45;
uniform float weave_strength = 0.8;
uniform float weave_scale = 12.0;
uniform float sheen = 0.12;
uniform float coat = 0.0;

void fragment() {
	vec3 base = texture(albedo_tex, UV).rgb * tint.rgb;
	vec3 n = texture(normal_tex, UV).rgb;
	vec2 weave = texture(weave_tex, UV * weave_scale).rg - 0.5;
	n.xy += weave * weave_strength;
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = normal_strength;
	ALBEDO = base * (1.0 - length(weave) * weave_strength * 0.35);
	ROUGHNESS = roughness;
	SPECULAR = specular;
	METALLIC = 0.0;
	RIM = sheen;
	RIM_TINT = 0.6;
	CLEARCOAT = coat;
	CLEARCOAT_ROUGHNESS = 0.35;
}

shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Pell realista dels personatges modulars amb una capa opcional de cicatriu.
// La textura base és la de MakeHuman (difusa + normals) i la cicatriu arriba
// com una textura RGBA transparent amb el seu propi mapa de normals, en el
// mateix espai UV que la pell.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D scar_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D scar_normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float normal_strength = 0.55;
uniform float roughness = 0.56;
uniform float metallic_specular = 0.42;
uniform vec4 scar_tint : source_color = vec4(1.0);

void fragment() {
	vec4 base_col = texture(albedo_tex, UV);
	vec4 scar_col = texture(scar_tex, UV);
	float mask = clamp(scar_col.a, 0.0, 1.0);
	ALBEDO = mix(base_col.rgb, scar_col.rgb * scar_tint.rgb, mask);
	ROUGHNESS = mix(roughness, 0.44, mask * 0.35);
	METALLIC = 0.0;
	SPECULAR = metallic_specular;
	vec3 base_n = texture(normal_tex, UV).rgb;
	vec3 scar_n = texture(scar_normal_tex, UV).rgb;
	NORMAL_MAP = mix(base_n, scar_n, mask);
	NORMAL_MAP_DEPTH = normal_strength;
}

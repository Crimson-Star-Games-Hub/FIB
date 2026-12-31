shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Parts dures de l'equipament: metalls, polímers, cautxú i vidre fosc. Textura
// repetida amb la UV en metres i colors de vèrtex com els de la roba
// (R oclusió, G desgast amb 0,5 neutre, A alçada). Les arestes perden la pintura
// i ensenyen el metall; als racons s'hi fa pols, greix i rovell.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D grime_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float texture_scale = 2.0;
uniform float grime_scale = 1.6;
uniform float normal_strength = 0.8;
// Multiplica la rugositat de la textura i hi suma una base.
uniform float rough_mul = 1.0;
uniform float rough_add = 0.0;
uniform float metal = 1.0;
// Quant se'n va la pintura a les arestes i què hi ha a sota.
uniform float chip = 0.5;
uniform vec3 bare_color : source_color = vec3(0.56, 0.55, 0.53);
uniform float bare_metal = 1.0;
uniform vec3 crust_color : source_color = vec3(0.30, 0.17, 0.10);
uniform float wear = 0.6;
// Vidre: color llis, sense el gra de la textura.
uniform bool plain = false;

void fragment() {
	vec2 uv = UV * texture_scale;
	vec3 base = (plain ? vec3(1.0) : texture(albedo_tex, uv).rgb) * tint.rgb;
	vec3 orm = plain ? vec3(1.0, 1.0, 0.0) : texture(orm_tex, uv).rgb;
	float big = texture(grime_tex, UV * grime_scale).r;
	float fine = texture(grime_tex, UV * grime_scale * 6.1).r;
	float rough = clamp(orm.g * rough_mul + rough_add, 0.0, 1.0);
	float metallic = orm.b * metal;
	// Arestes i ratllades.
	float edge = smoothstep(0.56, 0.80, COLOR.g + (fine - 0.5) * 0.55);
	edge = max(edge, smoothstep(0.735, 0.79, fine) * 0.7) * chip * wear * 1.4;
	edge = clamp(edge, 0.0, 1.0);
	base = mix(base, bare_color, edge);
	metallic = mix(metallic, bare_metal, edge);
	rough = mix(rough, 0.42, edge);
	// Crosta als racons, a sota de les vores i a clapes.
	float hollow = smoothstep(0.80, 0.30, COLOR.r) + smoothstep(0.46, 0.20, COLOR.g) * 0.7;
	float crust = clamp((hollow * 0.8 + smoothstep(0.52, 0.78, big) * 0.55 + COLOR.a * 0.35) * smoothstep(0.32, 0.62, fine), 0.0, 1.0) * wear;
	base = mix(base, crust_color * (0.55 + fine * 0.7), crust * 0.75);
	metallic *= 1.0 - crust * 0.9;
	rough = mix(rough, 0.90, crust * 0.85);
	rough += (big - 0.5) * 0.22;
	ALBEDO = base * mix(0.55, 1.0, COLOR.r);
	METALLIC = metallic;
	ROUGHNESS = clamp(rough, 0.08, 1.0);
	SPECULAR = 0.5 * mix(0.3, 1.0, COLOR.r);
	NORMAL_MAP = texture(normal_tex, uv).rgb;
	NORMAL_MAP_DEPTH = normal_strength;
	AO = COLOR.r;
	AO_LIGHT_AFFECT = 0.5;
}

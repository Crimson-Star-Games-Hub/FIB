shader_type spatial;
render_mode blend_premul_alpha, depth_draw_never, cull_back, diffuse_burley, specular_schlick_ggx;

// Vidre translúcid. L'alfa premultiplicada manté el reflex sencer encara que el
// vidre sigui gairebé transparent. No copia la pantalla (sense refracció).

#include "res://shaders/glass_common.gdshaderinc"

uniform float opacity : hint_range(0.0, 1.0) = 0.35;
uniform vec3 glow : source_color = vec3(0.0);
uniform float glow_energy = 0.0;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec2 uv = _pane_uv();
	float dirt = _dirt(uv);
	NORMAL = _wavy_normal(NORMAL, uv, VIEW_MATRIX);
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0);
	float body = mix(opacity, 0.92, dirt * 0.55);
	ALBEDO = mix(tint, dirt_color, dirt) * body;
	EMISSION = glow * glow_energy;
	ROUGHNESS = mix(0.05, 0.6, dirt);
	SPECULAR = 0.5;
	METALLIC = 0.0;
	ALPHA = mix(body, 1.0, fresnel * 0.8);
	PREMUL_ALPHA_FACTOR = 1.0;
}

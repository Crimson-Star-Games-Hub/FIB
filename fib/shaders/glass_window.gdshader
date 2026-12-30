shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Finestra vista des de fora: interior fosc, reflex del cel i pols.

#include "res://shaders/glass_common.gdshaderinc"

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec2 uv = _pane_uv();
	float dirt = _dirt(uv);
	NORMAL = _wavy_normal(NORMAL, uv, VIEW_MATRIX);
	ALBEDO = mix(tint, dirt_color, dirt * 0.5);
	ROUGHNESS = mix(0.06, 0.55, dirt);
	SPECULAR = 0.6;
	METALLIC = 0.0;
}

shader_type spatial;
// Capa de color del mode de construcció (peça mirada, lloc bo o dolent).
// S'acosta a la càmera més que cap `SurfaceLift`; si no, el material de sota la tapa.
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled, fog_disabled;

uniform vec4 tint : source_color = vec4(0.35, 0.95, 0.55, 0.35);
uniform float edge = 0.45;
const float LIFT = 0.004;

void vertex() {
	vec4 view = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	view.xyz *= 1.0 - LIFT;
	POSITION = PROJECTION_MATRIX * view;
}

void fragment() {
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.0);
	ALBEDO = tint.rgb;
	ALPHA = clamp(tint.a + rim * edge, 0.0, 0.9);
}

shader_type spatial;
render_mode cull_back;
// Ulls: la textura porta els dos globus amb l'iris vermellós. Se'n conserva el
// dibuix de les fibres i el color el dona `iris_color`.

uniform sampler2D source_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 iris_color : source_color = vec3(0.32, 0.18, 0.09);
uniform vec2 center_a = vec2(0.705, 0.297);
uniform vec2 center_b = vec2(0.291, 0.709);
uniform float iris_radius = 0.113;
uniform float pupil = 0.30;
uniform float fiber_mean = 0.09;
// Mirada (radians, esquerra i amunt): l'iris es desplaça per la superfície del globus.
instance uniform vec2 gaze = vec2(0.0);
const float UV_PER_RADIAN_X = 0.212;
const float UV_PER_RADIAN_Y = 0.234;

varying float lid;

void vertex() {
	// La parpella de dalt i les pestanyes fan ombra al terç superior del globus.
	lid = smoothstep(0.02, 0.42, NORMAL.y);
}

void fragment() {
	// Els dos ulls tenen la U en sentit contrari.
	float side = UV.x > UV.y ? 1.0 : -1.0;
	vec2 uv = UV - vec2(side * gaze.x * UV_PER_RADIAN_X, -gaze.y * UV_PER_RADIAN_Y);
	vec3 src = texture(source_tex, uv).rgb;
	float r = min(distance(uv, center_a), distance(uv, center_b)) / iris_radius;
	float soft = fwidth(r) + 0.02;
	float fibers = clamp(src.r / fiber_mean, 0.45, 1.9);
	vec3 iris = iris_color * fibers * mix(1.25, 0.75, smoothstep(pupil, 0.95, r));
	iris *= 1.0 - 0.75 * smoothstep(0.78, 1.02, r);
	iris *= smoothstep(pupil - soft, pupil + soft, r);
	// Blanc de l'ull: mai blanc pur, i més fosc cap a la parpella.
	vec3 sclera = mix(vec3(dot(src, vec3(0.333))), src, 0.75) * vec3(0.66, 0.62, 0.59);
	sclera *= 1.0 - 0.55 * smoothstep(1.25, 2.3, r);
	ALBEDO = mix(iris * 0.80, sclera, smoothstep(1.02 - soft, 1.10 + soft, r)) * (1.0 - 0.60 * lid);
	ROUGHNESS = mix(0.06, 0.22, smoothstep(0.9, 1.3, r));
	SPECULAR = 0.5;
	METALLIC = 0.0;
	AO = 0.65;
	AO_LIGHT_AFFECT = 0.25;
}

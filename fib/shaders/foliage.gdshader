shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_lambert_wrap, specular_schlick_ggx;

// Targetes de fulles. Les normals del model són esfèriques (de la copa), i a les
// cares del darrere el motor les girava: miraven al revés de la càmera i el
// reflex rasant les tornava blanques. Aquí es conserven i no brillen.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 backlight : source_color = vec3(0.28, 0.36, 0.14);
uniform float roughness = 0.85;
uniform float alpha_threshold = 0.34;
// Variació de to entre arbres.
uniform float tone_variation = 0.22;
uniform float sway = 0.035;

varying float tone;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	tone = fract(sin(dot(origin.xz, vec2(12.9898, 78.233))) * 43758.5453);
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME * 1.3 + origin.x * 0.7 + origin.z * 0.5;
	float gust = sin(t) * 0.6 + sin(t * 2.3 + wp.x * 0.9 + wp.y * 1.3) * 0.4;
	VERTEX.xz += vec2(gust, gust * 0.6) * sway * clamp(VERTEX.y * 0.25, 0.0, 1.0);
}

void fragment() {
	vec4 leaf = texture(albedo_tex, UV);
	// Els mipmaps aprimen l'alfa: es compensa perquè la copa no s'aclareixi de lluny.
	float mip = max(textureQueryLod(albedo_tex, UV).x, 0.0);
	float alpha = leaf.a * (1.0 + mip * 0.25);
	if (alpha < alpha_threshold) {
		discard;
	}
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL;
	// Una normal que mira enrere es porta fins a la silueta.
	n += VIEW * max(0.08 - dot(n, VIEW), 0.0);
	NORMAL = normalize(n);
	vec3 warm = mix(vec3(0.94, 1.04, 0.92), vec3(1.12, 1.0, 0.80), tone);
	ALBEDO = leaf.rgb * tint * COLOR.rgb * warm * mix(1.0 - tone_variation, 1.0 + tone_variation, tone);
	BACKLIGHT = backlight * leaf.rgb * 2.0;
	ROUGHNESS = roughness;
	SPECULAR = 0.12;
	METALLIC = 0.0;
}

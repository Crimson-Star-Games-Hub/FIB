shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Cabells, barbes i celles amb tint real: la textura original (targetes amb
// alfa) aporta el patró dels filaments; el color de destí és `hair_tone`. La
// lluminositat original es normalitza (`source_luma`) perquè el tint funcioni
// tant sobre textures fosques (afro, militar) com platejades (bob02). Per evitar
// l'aspecte de plastilina es combinen: alt contrast de metxa, filtre passa-alt
// de brins a LOD 0 (manté el detall als retrats), mapa de normals derivat del
// relleu dels brins, rugositat variable i un toc de llum de contra.

uniform sampler2D source_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 hair_tone : source_color = vec4(1.0);
uniform float source_luma = 0.20;
uniform float alpha_threshold = 0.10;
uniform float roughness = 0.60;
uniform float specular_amount = 0.28;
uniform float normal_strength = 1.6;
uniform bool use_normal = false;

float lum_at(vec2 uv) {
	vec4 c = textureLod(source_tex, uv, 0.0);
	return dot(c.rgb, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec4 src = texture(source_tex, UV);
	if (src.a < alpha_threshold) {
		discard;
	}
	float lum = dot(src.rgb, vec3(0.299, 0.587, 0.114));
	float ratio = clamp(lum / max(source_luma, 0.015), 0.25, 1.90);
	// Filtratge passa-alt sobre els brins (mostreig a resolució completa).
	vec2 px = vec2(1.6 / 512.0, 1.6 / 512.0);
	float l0 = lum_at(UV);
	float avg = 0.25 * (lum_at(UV + vec2(px.x, 0.0)) + lum_at(UV - vec2(px.x, 0.0))
		+ lum_at(UV + vec2(0.0, px.y)) + lum_at(UV - vec2(0.0, px.y)));
	float highpass = clamp((l0 - avg) / max(source_luma * 0.115, 0.012), -1.0, 1.0);
	float strand = clamp(pow(ratio, 1.45) * 0.58 + highpass * 0.26, 0.08, 0.95);
	vec3 col = hair_tone.rgb * strand;
	// Petita variació cromàtica heretada de la textura original (càlid/fred).
	vec3 chroma = src.rgb / max(lum, 0.01);
	col *= mix(vec3(1.0), clamp(chroma, vec3(0.78), vec3(1.32)), 0.10);
	ALBEDO = col;
	ROUGHNESS = clamp(roughness + (0.52 - strand) * 0.38, 0.30, 0.95);
	SPECULAR = specular_amount * (0.45 + strand * 0.95);
	BACKLIGHT = hair_tone.rgb * 0.12;
	RIM = 0.32;
	RIM_TINT = 0.45;
	AO = clamp(0.38 + 0.62 * smoothstep(0.30, 1.10, ratio), 0.0, 1.0);
	if (use_normal) {
		NORMAL_MAP = textureLod(normal_tex, UV, 0.0).rgb;
		NORMAL_MAP_DEPTH = normal_strength;
	}
}

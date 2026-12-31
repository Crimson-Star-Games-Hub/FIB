shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Roba: difusa i relleu de la peça amb un teixit fi repetit a sobre, perquè de
// prop es vegi el fil i no la trama gruixuda de la textura. Els colors de vèrtex
// (`characters_source/cloth`) hi posen l'ombra dels plecs, el desgast de les
// arestes i la brutícia de vores i camals: sense això, la roba sembla de goma.
//   COLOR.r oclusió, .g desgast (0,5 neutre), .b proximitat a una vora, .a camals

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D weave_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grime_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
// UV de la malla -> textura (1 a les peces amb textura pròpia).
uniform float texture_scale = 1.0;
// Mitjana de la textura: les teles repetides es normalitzen i el tint hi mana.
uniform float texture_level = 1.0;
// Els cuirs repetits només donen el gra: el color és tot del tint.
uniform bool mono = false;
// Colors de fa cent cinquanta anys: res no hi queda viu.
uniform float fade = 0.22;
uniform float roughness = 0.84;
uniform float specular = 0.22;
uniform float metallic = 0.0;
uniform float normal_strength = 0.45;
uniform float weave_strength = 0.8;
uniform float weave_scale = 12.0;
uniform float grime_scale = 1.0;
uniform float sheen = 0.12;
uniform float coat = 0.0;
// Quant de gastada i de bruta és la peça.
uniform float wear = 0.5;
uniform float dirt = 0.5;
uniform vec3 dust_color : source_color = vec3(0.46, 0.38, 0.29);
// Fals a les malles sense colors de vèrtex (mànigues en primera persona).
uniform bool baked = false;
uniform vec4 unbaked = vec4(1.0, 0.5, 0.0, 0.0);

void fragment() {
	vec4 data = baked ? COLOR : unbaked;
	vec2 uv = UV * texture_scale;
	vec3 base = texture(albedo_tex, uv).rgb;
	base = (mono ? vec3(dot(base, vec3(0.333))) : base) / texture_level * tint.rgb;
	base = mix(base, vec3(dot(base, vec3(0.299, 0.587, 0.114))) * vec3(1.05, 1.0, 0.93), fade);
	vec3 n = texture(normal_tex, uv).rgb;
	vec2 weave = texture(weave_tex, UV * weave_scale).rg - 0.5;
	float big = texture(grime_tex, UV * grime_scale).r;
	float fine = texture(grime_tex, UV * grime_scale * 5.3).r;
	float blot = clamp(big * 0.65 + fine * 0.35, 0.0, 1.0);
	n.xy += weave * weave_strength;
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = normal_strength;
	base *= 1.0 - length(weave) * weave_strength * 0.35;
	float luma = dot(base, vec3(0.299, 0.587, 0.114));
	// Color cremat pel sol a clapes.
	base = mix(base, vec3(luma) * vec3(1.06, 1.0, 0.92), wear * 0.35 * smoothstep(0.35, 0.75, blot));
	// Arestes i vores fregades: s'hi veu el fil clar.
	float rub = smoothstep(0.58, 0.95, data.g + (blot - 0.5) * 0.35);
	rub = max(rub, smoothstep(0.80, 1.0, data.b) * smoothstep(0.42, 0.62, fine) * 0.8);
	base = mix(base, vec3(luma * 1.25 + 0.05) * vec3(1.03, 1.0, 0.94), rub * wear * 0.55);
	// Pols als camals i a les vores; greix als plecs.
	float grime = max(data.a, data.b * 0.45) * smoothstep(0.30, 0.70, blot + data.a * 0.25);
	base = mix(base, dust_color * (0.22 + luma * 1.1), clamp(grime * dirt * 0.75, 0.0, 0.85));
	float sweat = (1.0 - smoothstep(0.15, 0.50, data.g)) * smoothstep(0.35, 0.7, fine);
	base *= 1.0 - sweat * dirt * 0.45;
	base *= mix(1.0, 0.86 + blot * 0.28, dirt);
	ALBEDO = base * mix(0.62, 1.0, data.r);
	ROUGHNESS = clamp(roughness + (blot - 0.5) * 0.18 + grime * 0.10 - rub * coat, 0.05, 1.0);
	SPECULAR = specular * mix(0.4, 1.0, data.r);
	METALLIC = metallic;
	AO = data.r;
	AO_LIGHT_AFFECT = 0.45;
	RIM = sheen * data.r;
	RIM_TINT = 0.6;
	CLEARCOAT = coat * (1.0 - grime * dirt);
	CLEARCOAT_ROUGHNESS = 0.45;
}

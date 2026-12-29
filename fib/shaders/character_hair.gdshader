shader_type spatial;
render_mode cull_disabled;
// Cabells, barbes i celles amb tint real: la textura (targetes amb alfa) aporta
// el dibuix dels brins i `hair_tone` el color. La brillantor és anisòtropa: una
// banda travessada als brins, blanca i estreta, i una altra de tenyida i ampla.

uniform sampler2D source_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 hair_tone : source_color = vec4(1.0);
// Lluminositat mitjana de la textura: permet tenyir igual les fosques i les clares.
uniform float source_luma = 0.20;
uniform float alpha_threshold = 0.10;
uniform float roughness = 0.60;
uniform float specular_amount = 0.28;
uniform float normal_strength = 1.0;
uniform bool use_normal = false;
// 0 = rínxols sense direcció clara, 1 = cabell pentinat.
uniform float anisotropy = 1.0;
// Contrast entre brins; a les celles el fons transparent el falsejaria.
uniform float strand_contrast = 1.0;
// Desfà la vora en pèls solts (barbes): 0 = tall net.
uniform float frayed_edge = 0.0;

// Pentinats de `hair/build_hair.py`: COLOR.r = ombra de capa i d'arrel,
// COLOR.g = to propi de cada ble, COLOR.b = arrel (0) a punta (1).
uniform bool card_data = false;

varying vec3 strand_dir;
varying float strand_shift;
varying float fine_mask;

void fragment() {
	vec4 src = texture(source_tex, UV);
	// Els mipmaps aprimen l'alfa: es compensa perquè no surtin calbes de lluny.
	float mip = max(textureQueryLod(source_tex, UV).x, 0.0);
	float cover = src.a * (1.0 + mip * 0.25);
	float limit = alpha_threshold;
	if (card_data) {
		// Vora tramada: els pèls prims es veuen prims en lloc d'engruixir-se.
		vec2 px = floor(FRAGCOORD.xy);
		float dither = fract(52.9829189 * fract(dot(px, vec2(0.06711056, 0.00583715))));
		limit = mix(0.18, 0.62, dither);
		// Les normals surten del volum del pentinat, no de la cara de la targeta.
		if (!FRONT_FACING) {
			NORMAL = -NORMAL;
		}
	}
	if (cover < limit) {
		discard;
	}
	if (frayed_edge > 0.0) {
		float inner = textureLod(source_tex, UV, mip + 4.5).a;
		vec2 cell = floor(UV * vec2(900.0, 160.0));
		float hair = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
		if (inner < 0.35 + hair * 0.6 * frayed_edge) {
			discard;
		}
	}
	vec3 luma = vec3(0.299, 0.587, 0.114);
	float lum = dot(src.rgb, luma);
	float local = dot(textureLod(source_tex, UV, mip + 4.0).rgb, luma);
	float fine = clamp(pow(lum / max(local, 0.012), 1.4), 0.25, 2.0);
	fine = mix(1.0, fine, strand_contrast);
	float broad = clamp(local / max(source_luma, 0.015), 0.65, 1.4);
	float strand = 0.55 * fine * mix(1.0, broad, 0.4);
	vec3 chroma = clamp(src.rgb / max(lum, 0.01), vec3(0.78), vec3(1.32));
	ALBEDO = clamp(hair_tone.rgb * strand * mix(vec3(1.0), chroma, 0.10), vec3(0.0), vec3(0.85));
	float layer_ao = 1.0;
	if (card_data) {
		layer_ao = COLOR.r;
		// Arrels més fosques, puntes cremades pel sol i cap ble igual que el del costat.
		vec3 warm = mix(vec3(0.97, 0.99, 1.02), vec3(1.05, 1.0, 0.93), COLOR.g);
		ALBEDO *= mix(0.30, 1.0, layer_ao) * mix(0.90, 1.12, COLOR.g) * warm * mix(0.95, 1.12, COLOR.b);
	}
	ROUGHNESS = roughness;
	SPECULAR = specular_amount * 0.5;
	// Els brins del fons es tapen entre ells.
	AO = clamp(0.5 + 0.5 * smoothstep(0.25, 1.0, fine * broad), 0.0, 1.0) * layer_ao;
	AO_LIGHT_AFFECT = 0.5;
	strand_dir = BINORMAL;
	fine_mask = fine * layer_ao;
	strand_shift = clamp(fine - 1.0, -1.0, 1.0) * 0.22;
	if (use_normal) {
		NORMAL_MAP = texture(normal_tex, UV).rgb;
		NORMAL_MAP_DEPTH = normal_strength;
	}
}

float band(vec3 t, vec3 h, float power) {
	float th = dot(t, h);
	return pow(max(1.0 - th * th, 0.0), power * 0.5);
}

void light() {
	vec3 lit = LIGHT_COLOR * ATTENUATION;
	float nl = dot(NORMAL, LIGHT);
	DIFFUSE_LIGHT += vec3(clamp((nl + 0.25) / 1.5625, 0.0, 1.0)) * lit / PI;
	vec3 h = normalize(LIGHT + VIEW);
	vec3 t = normalize(strand_dir);
	float shine = 1.0 - ROUGHNESS;
	float primary = band(normalize(t + NORMAL * (strand_shift - 0.08)), h, mix(18.0, 140.0, shine));
	float secondary = band(normalize(t + NORMAL * (strand_shift + 0.14)), h, mix(6.0, 34.0, shine));
	float round_lobe = pow(clamp(dot(NORMAL, h), 0.0, 1.0), 12.0);
	primary = mix(round_lobe * 0.5, primary, anisotropy);
	secondary = mix(round_lobe, secondary, anisotropy);
	vec3 tinted = ALBEDO * 0.8 + 0.02;
	float facing = smoothstep(-0.1, 0.5, nl);
	SPECULAR_LIGHT += (vec3(primary * 0.014) * clamp(fine_mask, 0.2, 1.6) + tinted * secondary * 0.09 * clamp(fine_mask, 0.3, 1.5))
		* facing * specular_amount * lit * SPECULAR_AMOUNT;
}

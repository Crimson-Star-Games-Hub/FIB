shader_type spatial;
// Pell d'animal amb pèl de debò: la malla base i unes quantes còpies inflades
// que només conserven els brins (`shell` 0 = base, 1 = punta del pèl).
// Les dades surten de `bear_source/build_bear.py`: posició i normal en repòs a
// les UV, perquè la textura no llisqui quan l'animal es mou.
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D fur_albedo : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D fur_normal : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D skin_albedo : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D skin_normal : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D strands : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float fur_scale = 1.3;
uniform float skin_scale = 2.2;
uniform float strand_scale = 3.6;
uniform vec3 fur_tint = vec3(1.0);
uniform vec3 skin_tint = vec3(1.0);
uniform float shell : hint_range(0.0, 1.0) = 0.0;
uniform float fur_length = 0.075;
// Cap on cau el pèl, a l'espai del model.
uniform vec3 comb = vec3(0.0, -0.55, 0.45);
uniform float wetness : hint_range(0.0, 1.0) = 0.0;

varying vec3 rest;
varying vec3 weight;
varying vec3 fur; // pell nua, llargada, foscor

void vertex() {
	// glTF desa la V girada.
	rest = vec3(UV.x, 1.0 - UV.y, UV2.x);
	vec2 side = vec2(CUSTOM0.x, 1.0 - CUSTOM0.y);
	weight = vec3(side, max(0.0, 1.0 - side.x - side.y));
	weight = pow(weight, vec3(2.0));
	weight /= weight.x + weight.y + weight.z + 0.0001;
	fur = vec3(CUSTOM0.z, 1.0 - CUSTOM0.w, 1.0 - UV2.y);
	float reach = fur_length * fur.y * shell;
	VERTEX += (NORMAL + comb * shell) * reach;
}

vec4 tri(sampler2D map, vec3 p) {
	return texture(map, p.yz) * weight.x + texture(map, p.xz) * weight.y + texture(map, p.xy) * weight.z;
}

vec4 tri_normal(sampler2D map, vec3 p) {
	return texture(map, p.yz) * weight.x + texture(map, p.xz) * weight.y + texture(map, p.xy) * weight.z;
}

void fragment() {
	vec4 strand = tri(strands, rest * strand_scale);
	float bald = smoothstep(0.35, 0.65, fur.x + (strand.g - 0.5) * 0.5);
	if (shell > 0.001) {
		// Cada brin s'aprima cap a la punta i s'acaba a la seva alçada.
		if (strand.r * mix(1.15, 0.9, bald) < shell * 0.92 + 0.12 || fur.y < 0.05 || bald > 0.6) {
			discard;
		}
	}
	vec3 pelt = tri(fur_albedo, rest * fur_scale).rgb * fur_tint * mix(0.70, 1.30, strand.g);
	// L'arrel queda a l'ombra dels altres pèls.
	pelt *= mix(0.42, 1.25, shell);
	vec3 skin = tri(skin_albedo, rest * skin_scale).rgb * skin_tint;
	// La vora de la clapa és una crosta fosca, no un retall net.
	skin *= mix(0.30, 1.0, smoothstep(0.5, 1.0, fur.x));
	ALBEDO = mix(pelt, skin, bald) * (1.0 - min(fur.z, 1.0) * 0.94);
	vec3 bump = mix(tri_normal(fur_normal, rest * fur_scale).rgb, tri_normal(skin_normal, rest * skin_scale).rgb, bald) * 2.0 - 1.0;
	vec3 side = normalize(cross(NORMAL, vec3(0.0, 1.0, 0.001)));
	NORMAL = normalize(NORMAL + (side * bump.x + cross(NORMAL, side) * bump.y) * mix(0.5, 0.8, bald) * (1.0 - shell * 0.6));
	ROUGHNESS = mix(mix(0.86, 0.72, shell), mix(0.62, 0.30, max(fur.z, wetness)), bald);
	SPECULAR = mix(0.22, 0.45, bald);
}

shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Equipament: cuirs, lones, metalls, polímers, cautxú i vidre fosc. Textura
// repetida amb la UV en metres, un mapa de detall (`gear/gear_detail.py`) que hi
// posa gra, plecs i cops, i colors de vèrtex com els de la roba (R oclusió,
// G desgast amb 0,5 neutre, A alçada).
// UV2 diu si la vora de la peça és a prop (1 a la vora, 0 a `EDGE_REACH`): X la
// dels costats i Y la de dalt i baix. Amb això les costures, el cantell fregat i
// l'òxid es dibuixen per píxel i no depenen de quants triangles té la peça.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D grime_tex : filter_linear_mipmap, repeat_enable;
// RG relleu, B fondària, A fregades.
uniform sampler2D detail_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float texture_scale = 2.0;
uniform float grime_scale = 1.6;
uniform float detail_scale = 3.0;
uniform float normal_strength = 0.8;
uniform float detail_strength = 1.0;
// Quant s'enfosqueix el fons de les esquerdes i quant es veuen les fregades.
uniform float cavity = 0.6;
uniform float scuff = 0.5;
// Cuirs i lones: la textura només dona el gra i el color és tot del tint.
uniform bool mono = false;
uniform float texture_level = 1.0;
/// Quant es nota el dibuix de la textura (el plàstic de color gairebé no en té).
uniform float texture_amount = 1.0;
// Multiplica la rugositat de la textura i hi suma una base.
uniform float rough_mul = 1.0;
uniform float rough_add = 0.0;
uniform float metal = 1.0;
// Quant se'n va la pintura a les arestes i què hi ha a sota.
uniform float chip = 0.5;
uniform vec3 bare_color : source_color = vec3(0.56, 0.55, 0.53);
uniform float bare_metal = 1.0;
uniform float bare_rough = 0.42;
uniform vec3 crust_color : source_color = vec3(0.30, 0.17, 0.10);
uniform float crust_amount = 1.0;
uniform float wear = 0.6;
// Costura: distància a la vora en metres (0, sense costura), pas i color del fil.
uniform float stitch_inset = 0.0;
uniform float stitch_pitch = 0.0062;
uniform vec3 stitch_color : source_color = vec3(0.42, 0.33, 0.22);
// Amplada del cantell gastat, en metres.
uniform float edge_width = 0.004;
// Vidre: color llis, sense el gra de la textura.
uniform bool plain = false;

const float EDGE_REACH = 0.10;
const float EDGE_CORNER = 0.012;

varying float has_edge;

void vertex() {
	has_edge = max(UV2.x, UV2.y);
}

// Inclina la normal segons un relleu en metres calculat al mateix fragment.
vec3 bump(vec3 n, vec3 p, float h) {
	vec3 px = dFdx(p);
	vec3 py = dFdy(p);
	vec3 a = cross(py, n);
	vec3 b = cross(n, px);
	float det = dot(px, a);
	vec3 slope = sign(det) * (dFdx(h) * a + dFdy(h) * b);
	return normalize(abs(det) * n - slope);
}

void fragment() {
	vec2 uv = UV * texture_scale;
	vec3 base = plain ? vec3(1.0) : texture(albedo_tex, uv).rgb;
	base = (mono ? vec3(dot(base, vec3(0.333))) : base) / texture_level * tint.rgb;
	base = mix(tint.rgb, base, texture_amount);
	vec3 orm = plain ? vec3(1.0, 1.0, 0.0) : texture(orm_tex, uv).rgb;
	// Dues escales girades: la repetició del detall no es nota.
	vec4 near = texture(detail_tex, UV * detail_scale);
	vec4 wide = texture(detail_tex, mat2(vec2(0.819, 0.574), vec2(-0.574, 0.819)) * UV * detail_scale * 0.43 + 0.37);
	float big = texture(grime_tex, UV * grime_scale).r;
	float fine = texture(grime_tex, UV * grime_scale * 6.1).r;
	float deep = (plain ? 0.0 : 1.0 - near.b * mix(1.0, wide.b, 0.45)) * cavity;
	float rubbed = plain ? 0.0 : clamp(near.a * 0.75 + wide.a * 0.45, 0.0, 1.0) * scuff;
	float rough = clamp(orm.g * rough_mul + rough_add, 0.0, 1.0);
	float metallic = orm.b * metal;

	// --- Vora de la peça ---
	vec2 away = (1.0 - UV2) * EDGE_REACH;
	float rim = min(away.x, away.y);
	if (max(away.x, away.y) < EDGE_CORNER) {
		rim = max(EDGE_CORNER - length(EDGE_CORNER - away), 0.0);
	}
	float pixel = fwidth(rim);
	float ragged = rim + (fine - 0.5) * edge_width * 1.5;
	float lip = has_edge > 0.0 ? 1.0 - smoothstep(edge_width * 0.35, edge_width * 1.3, ragged) : 0.0;
	float relief = 0.0;
	float thread = 0.0;
	float groove = 0.0;
	if (stitch_inset > 0.0 && has_edge > 0.0) {
		float across = (rim - stitch_inset) / 0.0011;
		float run = (away.x < away.y ? UV.y : UV.x) / stitch_pitch;
		float beat = abs(fract(run) - 0.5) * 2.0;
		float seen = 1.0 - smoothstep(0.0009, 0.0024, pixel);
		groove = exp(-across * across * 0.16) * seen;
		thread = (1.0 - smoothstep(0.55, 1.05, abs(across))) * (1.0 - smoothstep(0.66, 0.86, beat)) * seen;
		// La punxada estreny la pell; entre la costura i la vora hi queda un cordó.
		relief = thread * 0.0007 - groove * 0.0011 + exp(-pow((rim - stitch_inset * 0.5) / (stitch_inset * 0.36), 2.0)) * 0.0006 * seen;
	}

	// --- Arestes i fregades: se'n va la pintura o es veu la pell crua ---
	float edge = smoothstep(0.58, 0.86, COLOR.g + (fine - 0.5) * 0.45);
	edge = max(edge, lip * (0.45 + 0.75 * fine));
	edge = max(edge, rubbed) * chip * (0.35 + wear);
	edge = clamp(edge, 0.0, 1.0);
	base = mix(base, bare_color, edge);
	metallic = mix(metallic, bare_metal, edge);
	rough = mix(rough, bare_rough, edge);

	// --- Crosta als racons, a sota de les vores i als forats ---
	float hollow = smoothstep(0.85, 0.35, COLOR.r) * 0.9 + smoothstep(0.46, 0.18, COLOR.g) * 0.5;
	float creep = has_edge > 0.0 ? (1.0 - smoothstep(0.0, 0.035, rim)) * 0.35 : 0.0;
	float patchy = smoothstep(0.50, 0.85, big * 0.55 + fine * 0.35 + wide.a * 0.2);
	float crust = (hollow + creep + patchy * 0.28 + COLOR.a * 0.25) * smoothstep(0.22, 0.72, fine * 0.7 + big * 0.3) + deep * 0.5;
	crust = clamp(crust * wear * crust_amount * (1.0 - edge * 0.6), 0.0, 1.0);
	base = mix(base, crust_color * (0.55 + fine * 0.7), crust * 0.8);
	metallic *= 1.0 - crust * 0.9;
	rough = mix(rough, 0.92, crust * 0.85);

	base *= (1.0 - deep * 0.75) * (1.0 - groove * 0.45);
	base *= 0.84 + big * 0.32;
	base = mix(base, stitch_color * (0.7 + fine * 0.6), thread);
	metallic *= 1.0 - thread;
	rough = mix(rough, 0.95, max(thread, deep * 0.6)) + (big - 0.5) * 0.20;

	ALBEDO = base * mix(0.55, 1.0, COLOR.r);
	METALLIC = metallic;
	ROUGHNESS = clamp(rough, 0.08, 1.0);
	SPECULAR = 0.5 * mix(0.3, 1.0, COLOR.r) * (1.0 - deep * 0.7);
	if (relief != 0.0) {
		NORMAL = bump(NORMAL, VERTEX, relief);
	}
	vec2 slope = (texture(normal_tex, uv).rg * 2.0 - 1.0) * normal_strength;
	if (!plain) {
		slope += ((near.rg * 2.0 - 1.0) + (wide.rg * 2.0 - 1.0) * 0.7) * detail_strength;
	}
	slope *= 0.5;
	NORMAL_MAP = vec3(slope * 0.5 + 0.5, 1.0);
	NORMAL_MAP_DEPTH = 2.0;
	AO = COLOR.r;
	AO_LIGHT_AFFECT = 0.55;
}

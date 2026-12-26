shader_type canvas_item;
render_mode blend_mix, unshaded;

// Filtre retro PS1 «AAA». Redibuixa el món 3D amb l'aspecte d'un joc clàssic de
// consola passat per un CRT de qualitat, per unificar textures de packs diferents:
//   - baixa resolució (píxels grossos, mostreig per veí més proper);
//   - color de 15 bits (5 bits per canal) amb tramat ordenat de Bayer 4x4;
//   - aberració cromàtica radial i curvatura subtil de pantalla (CRT);
//   - scanlines horitzontals fines;
//   - etalonatge de color càlid (daurat, art decó negre i or).
// Viu a la capa -1 (vegeu GameSettings.RETRO_LAYER): per sota del llenç per
// defecte (índex 0, on són els menús i la interfície) i per sobre del món 3D.
// Així només pixel·litza el 3D i deixa HUD i menús nítids.

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;

// Mida del «píxel retro» en píxels de pantalla: 4.0 a 1080p ≈ 480×270.
uniform float pixel_size : hint_range(1.0, 12.0) = 4.0;
// Nivells de color per canal. 32 = 5 bits per canal (el color de la PS1).
uniform float color_levels : hint_range(2.0, 64.0) = 32.0;
// Intensitat del tramat ordenat de Bayer (1 = complet).
uniform float dither_amount : hint_range(0.0, 1.0) = 1.0;
// Aberració cromàtica radial, en píxels a la vora de la pantalla.
uniform float aberration : hint_range(0.0, 8.0) = 1.5;
// Curvatura de la pantalla (distorsió de barril subtil, estil CRT).
uniform float curvature : hint_range(0.0, 0.3) = 0.05;
// Intensitat de les scanlines (línies horitzontals fosques).
uniform float scanline_strength : hint_range(0.0, 1.0) = 0.25;
// Alçada del cicle de scanline en píxels (més gran = línies més gruixudes).
uniform float scanline_size : hint_range(1.0, 8.0) = 3.0;
// Etalonatge de color: tint càlid, saturació i contrast.
uniform vec3 grade_tint : source_color = vec3(1.04, 0.99, 0.88);
uniform float grade_saturation : hint_range(0.0, 2.0) = 0.85;
uniform float grade_contrast : hint_range(0.5, 2.0) = 1.1;

const float BAYER[16] = {
	0.0,  8.0,  2.0, 10.0,
	12.0, 4.0, 14.0,  6.0,
	3.0, 11.0,  1.0,  9.0,
	15.0, 7.0, 13.0,  5.0
};

// Valor del patró de Bayer 4x4 en [0, 1) per a la coordenada de fragment.
float bayer_value(ivec2 p) {
	return BAYER[(p.y & 3) * 4 + (p.x & 3)] / 16.0;
}

void fragment() {
	// Curvatura CRT: distorsió de barril subtil al voltant del centre.
	vec2 centered = UV - vec2(0.5);
	float r2 = dot(centered, centered);
	vec2 uv = centered * (1.0 + curvature * r2) + vec2(0.5);

	// Baixa resolució: quantitza la coordenada a la graella de píxels grossos.
	vec2 res = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 px = uv * res;
	vec2 block = floor(px / pixel_size);
	vec2 block_center = (block + vec2(0.5)) * pixel_size;

	// Aberració cromàtica radial: separa R i B, creix cap a les vores.
	vec2 rel = block_center - 0.5 * res;
	float dist = length(rel) / (0.5 * length(res));
	vec2 dir = length(rel) > 0.001 ? rel / length(rel) : vec2(0.0);
	vec2 off = dir * aberration * dist;

	vec2 uv_base = block_center / res;
	float r = texture(screen_tex, uv_base + off / res).r;
	float g = texture(screen_tex, uv_base).g;
	float b = texture(screen_tex, uv_base - off / res).b;
	vec3 col = vec3(r, g, b);

	// Etalonatge de color càlid (daurat) abans de quantitzar.
	float luma = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(luma), col, grade_saturation);
	col = (col - vec3(0.5)) * grade_contrast + vec3(0.5);
	col *= grade_tint;
	col = clamp(col, 0.0, 1.0);

	// Quantització del color (5 bits) amb tramat ordenat de Bayer.
	float dither = (bayer_value(ivec2(floor(FRAGCOORD.xy))) - 0.5) * dither_amount;
	col = floor(col * (color_levels - 1.0) + 0.5 + dither) / (color_levels - 1.0);
	col = clamp(col, 0.0, 1.0);

	// Scanlines CRT subtils (una línia fosca suau per cicle).
	float scanline = 0.5 + 0.5 * sin(FRAGCOORD.y * (6.28318530718 / scanline_size));
	col *= mix(vec3(1.0), vec3(scanline), scanline_strength);

	COLOR = vec4(col, 1.0);
}

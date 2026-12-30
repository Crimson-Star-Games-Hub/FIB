shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;


// Versió lleugera per a la qualitat Baix: sense segona capa de detall, sense
// les mostres d'escorrenties, amb menys soroll i sense vernís. Ha de ser un
// shader a part: amb una condició dins del mateix shader no s'estalvia temps.
#define HERO_SIMPLE
#include "res://shaders/hero_pbr_body.gdshaderinc"

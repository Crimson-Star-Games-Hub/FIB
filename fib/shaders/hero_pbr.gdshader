shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;


// Versió completa. El cos és compartit amb `hero_pbr_simple.gdshader`.
#include "res://shaders/hero_pbr_body.gdshaderinc"

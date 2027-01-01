shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Façanes senceres. El cos és compartit amb `caos_facade_ferida.gdshader`.
#include "res://shaders/caos_facade_body.gdshaderinc"

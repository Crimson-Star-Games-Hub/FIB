shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Façanes amb forats. A part perquè el `discard` és car: només el paguen els edificis ferits.
#define FERIDES
#include "res://shaders/caos_facade_body.gdshaderinc"

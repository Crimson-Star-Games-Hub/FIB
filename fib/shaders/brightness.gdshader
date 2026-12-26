shader_type canvas_item;
// Ajusta la brillantor de tota la pantalla multiplicant el color final.
// El ColorRect que l'usa es troba a la capa més alta (100) i llegeix la
// textura de pantalla, de manera que veu tot el que s'ha dibuixat per sota:
// el món 3D, el HUD i els menús. Amb brillantor 1.0 es desactiva.

uniform float brightness : hint_range(0.5, 1.5) = 1.0;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;

void fragment() {
	vec3 color = texture(screen_tex, SCREEN_UV).rgb;
	COLOR = vec4(color * brightness, 1.0);
}

shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;

// Cos calent vist per la mira tèrmica (`ScopeThermal`). El magenta és el senyal
// que `scope_view.gdshader` tradueix a calor: no es veu mai tal qual.

uniform float heat : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	// Les parts que miren a la càmera irradien més que les vores.
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float h = heat * mix(0.35, 1.0, facing);
	ALBEDO = vec3(h, 0.0, h);
}

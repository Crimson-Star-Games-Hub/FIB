shader_type canvas_item;
render_mode blend_mix, unshaded;

// Vinyeta fosca per als marges de la pantalla. És l'equivalent a un
// post-processat retro: el centre queda net i les cantonades s'enfosqueixen
// amb un to càlid, sense arribar a negre pur.

uniform vec3 tint : source_color = vec3(0.016, 0.013, 0.01);
uniform float strength : hint_range(0.0, 1.0) = 0.62;
uniform float softness : hint_range(0.05, 1.5) = 0.55;
// 0 = vinyeta el·líptica (segueix la proporció de la pantalla),
// 1 = vinyeta rodona (més marcada a les cantonades).
uniform float roundness : hint_range(0.0, 1.0) = 0.65;

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 p = UV - vec2(0.5);
	p.x *= mix(1.0, aspect, roundness);
	float d = length(p) / 0.7071;
	float edge = smoothstep(softness, 1.0 + softness, d);
	COLOR = vec4(tint, clamp(edge * strength, 0.0, 1.0));
}

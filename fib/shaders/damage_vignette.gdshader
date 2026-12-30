shader_type canvas_item;
// Vinyeta vermella de salut baixa. El centre queda net i els marges es tenyeixen
// suaument; `strength` el controla el HUD segons la salut i el colp recent.

uniform float strength : hint_range(0.0, 1.0) = 0.0;
// 0 = sense batec (opció de moviment reduït).
uniform float pulse_amount : hint_range(0.0, 1.0) = 1.0;
uniform vec4 tint : source_color = vec4(0.55, 0.03, 0.02, 1.0);

void fragment() {
	vec2 centered = UV - vec2(0.5);
	float distance_to_edge = length(centered * vec2(1.0, 1.55));
	float edge = smoothstep(0.32, 0.78, distance_to_edge);
	float pulse = 0.86 + 0.14 * sin(TIME * 6.0) * pulse_amount;
	float alpha = edge * strength * pulse;
	COLOR = vec4(tint.rgb, alpha);
}

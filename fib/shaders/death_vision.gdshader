shader_type canvas_item;

// Visió de mort: desenfocament radial, visió doble i pèrdua de color a mesura
// que el jugador s'està morint. `strength` va de 0 (nítid) a 1 (agonia).
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform float strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 center = vec2(0.5);
	vec2 dir = uv - center;
	float s = clamp(strength, 0.0, 1.0);

	if (s <= 0.001) {
		COLOR = texture(screen_texture, uv);
	} else {
		// Visió doble: una còpia fantasma que oscil·la lleugerament.
		vec2 wobble = vec2(0.010, 0.004) * (0.7 + 0.3 * sin(TIME * 2.3));
		vec2 ghost_uv = clamp(uv + wobble * s, vec2(0.0), vec2(1.0));
		vec3 base = texture(screen_texture, uv).rgb;
		vec3 ghost = texture(screen_texture, ghost_uv).rgb;
		vec3 col = mix(base, max(base, ghost), s * 0.85);

		// Desenfocament radial: mostres cap al centre, més fortes als extrems.
		vec3 blur = vec3(0.0);
		float total = 0.0;
		for (int i = 1; i <= 6; i++) {
			float f = float(i) / 6.0;
			float w = 1.0 - f * 0.55;
			blur += texture(screen_texture, uv - dir * f * 0.05 * s).rgb * w;
			total += w;
		}
		blur /= total;
		col = mix(col, blur, s * 0.7);

		// Pèrdua de color i vinyeta que estreny la visió.
		float gray = dot(col, vec3(0.299, 0.587, 0.114));
		col = mix(col, vec3(gray), s * 0.4);
		float edge = smoothstep(0.25, 0.72, length(dir));
		col *= 1.0 - s * 0.55 * edge;

		COLOR = vec4(col, 1.0);
	}
}

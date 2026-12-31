shader_type canvas_item;
render_mode unshaded;

// Pantalla de tub dels ordinadors del joc. Rep el text en blanc i negre, a
// baixa resolució, i li posa el color del fòsfor, la curvatura, les línies, el
// resplendor i el reflex del vidre.

uniform sampler2D noise_tex : repeat_enable, filter_linear;
// Mida del text en píxels grossos.
uniform vec2 grid = vec2(400.0, 264.0);
uniform vec3 phosphor : source_color = vec3(1.0, 0.64, 0.2);
uniform float curvature : hint_range(0.0, 0.3) = 0.07;
uniform float scanlines : hint_range(0.0, 1.0) = 0.34;
uniform float glow : hint_range(0.0, 2.0) = 0.55;
// 0 atura el parpelleig i la franja (moviment reduït).
uniform float motion : hint_range(0.0, 1.0) = 1.0;
// 0 = tub apagat, 1 = encès: la imatge s'obre des d'una línia.
uniform float power : hint_range(0.0, 1.0) = 1.0;

// Mostreig que manté el píxel gros nítid encara que l'escala no sigui entera.
float ink(sampler2D tex, vec2 uv) {
	vec2 p = uv * grid;
	vec2 edge = fwidth(p);
	vec2 f = fract(p);
	vec2 s = clamp(f / max(edge, vec2(0.0001)), 0.0, 0.5)
		+ clamp((f - 1.0) / max(edge, vec2(0.0001)) + 0.5, 0.0, 0.5);
	return textureLod(tex, (floor(p) + s) / grid, 0.0).r;
}

void fragment() {
	vec2 c = UV - 0.5;
	vec2 uv = c * (1.0 + curvature * dot(c, c) * 2.0) + 0.5;
	// Encesa: la imatge creix en vertical.
	uv.y = (uv.y - 0.5) / max(power, 0.004) + 0.5;
	vec2 inside = step(vec2(0.0), uv) * step(uv, vec2(1.0));
	float on = inside.x * inside.y;

	float text = ink(TEXTURE, uv);
	// Resplendor: el fòsfor taca una mica els píxels del voltant.
	float halo = 0.0;
	for (int x = -2; x <= 2; x++) {
		for (int y = -2; y <= 2; y++) {
			float w = exp(-float(x * x + y * y) * 0.45);
			halo += textureLod(TEXTURE, uv + vec2(float(x), float(y)) / grid, 0.0).r * w;
		}
	}
	halo /= 6.2;

	float line = 0.5 + 0.5 * cos((uv.y * grid.y) * 6.28318530718 + 3.14159);
	float light = text * mix(1.0, 0.45 + 0.55 * line, scanlines) + halo * glow;
	float band = smoothstep(0.86, 1.0, fract(uv.y * 0.6 - TIME * 0.07)) * motion;
	light *= 1.0 + band * 0.12 + sin(TIME * 47.0) * 0.012 * motion;
	light += (1.0 - power) * 0.9;

	vec3 col = phosphor * light * on;
	// Els píxels més forts tiren cap al blanc.
	col += vec3(0.16) * smoothstep(0.75, 1.4, light) * on;
	// El tub encès mai no és negre del tot.
	float grain = texture(noise_tex, uv * 2.0 + vec2(fract(TIME * 3.1), fract(TIME * 5.7)) * motion).r;
	col += phosphor * (0.062 + 0.03 * grain + band * 0.02) * (0.7 + 0.3 * line) * on;

	float r = dot(c, c);
	col *= 1.0 - 1.1 * r;
	// Reflex suau del vidre, a dalt.
	float shine = smoothstep(0.55, 0.0, length((UV - vec2(0.24, 0.05)) * vec2(1.0, 1.9)));
	col += vec3(0.75, 0.85, 1.0) * shine * 0.03;

	// Cantonades arrodonides del vidre.
	vec2 q = abs(c) - vec2(0.5) + vec2(0.035, 0.053);
	float corner = length(max(q / vec2(0.035, 0.053), vec2(0.0)));
	COLOR = vec4(col * smoothstep(1.0, 0.93, corner), 1.0);
}

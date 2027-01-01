shader_type canvas_item;
render_mode unshaded;

// El que es veu per una mira d'augment: el tub negre, la vora del vidre i la
// imatge del mig tal com la dona la mira (neta, intensificador de llum o calor).
// La retícula la dibuixa `ScopeReticle` al damunt.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
// 0 = no es mira per la mira, 1 = del tot.
uniform float blend : hint_range(0.0, 1.0) = 0.0;
// Radi del cercle, en parts de l'alçada de la pantalla.
uniform float radius = 0.47;
// 0 = neta, 1 = visió nocturna, 2 = tèrmica (valors de `WeaponOptics`).
uniform int vision = 0;
// On cau l'ull respecte del centre de la mira: l'ombra es mou amb l'arma.
uniform vec2 eye = vec2(0.0);
// 0 atura el gra (moviment reduït).
uniform float motion = 1.0;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

float grain(vec2 p, float t) {
	return fract(sin(dot(p, vec2(12.9898, 78.233)) + t) * 43758.5453);
}

// Fòsfor verd: aixeca les ombres i es queda curt amb molta llum.
vec3 night(vec2 uv, vec2 px) {
	float l = luma(texture(screen_tex, uv).rgb);
	float halo = 0.0;
	for (int i = 0; i < 8; i++) {
		float a = float(i) * 0.7854;
		halo += max(0.0, luma(texture(screen_tex, uv + vec2(cos(a), sin(a)) * px * 7.0).rgb) - 0.45);
	}
	l = pow(l, 0.55) * 1.25 + halo * 0.10;
	float tick = floor(TIME * 24.0 * motion);
	l += (grain(floor(uv / px / 2.0), tick) - 0.5) * 0.13;
	l = 1.0 - exp(-1.6 * max(l, 0.0));
	return vec3(0.10, 1.0, 0.34) * clamp(l, 0.0, 1.1) + vec3(0.0, 0.03, 0.012);
}

// El món fred en blaus foscos; els cossos, del porpra al blanc segons la calor.
// `ScopeThermal` els pinta de magenta: és l'únic que té molt més vermell i blau
// que verd.
vec3 thermal(vec2 uv, vec2 px) {
	vec2 cell = (floor(uv / px / 2.0) + 0.5) * px * 2.0;
	vec3 c = texture(screen_tex, cell).rgb;
	float heat = smoothstep(0.08, 0.90, min(c.r, c.b) - c.g);
	float cold = pow(luma(c), 0.6) * 0.34;
	cold += (grain(cell / px, floor(TIME * 12.0 * motion)) - 0.5) * 0.035;
	vec3 world = vec3(0.35, 0.50, 0.95) * cold + vec3(0.010, 0.014, 0.045);
	vec3 hot = mix(vec3(0.55, 0.05, 0.55), vec3(1.0, 0.38, 0.06), smoothstep(0.10, 0.50, heat));
	hot = mix(hot, vec3(1.0, 0.93, 0.62), smoothstep(0.50, 1.0, heat));
	return mix(world, hot, smoothstep(0.03, 0.16, heat));
}

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE;
	vec2 c = (SCREEN_UV - 0.5) * vec2(px.y / px.x, 1.0);
	float r = length(c);
	float edge = px.y * 1.5;
	float k = r / radius;
	// El vidre corba una mica la imatge a la vora.
	vec2 uv = (SCREEN_UV - 0.5) * (1.0 - 0.035 * k * k * k * k) + 0.5;
	vec3 col;
	if (vision == 1) {
		col = night(uv, px);
	} else if (vision == 2) {
		col = thermal(uv, px);
	} else {
		vec2 split = c * px.y / px * px * k * k * 1.6;
		col = vec3(texture(screen_tex, uv + split).r, texture(screen_tex, uv).g, texture(screen_tex, uv - split).b);
		col *= vec3(0.985, 1.0, 0.975);
	}
	// Ombra de la pupil·la: es desplaça si l'ull no és al mig.
	float pupil = length(c - eye) / radius;
	col *= 1.0 - smoothstep(0.80, 1.0, pupil) * 0.92;
	// Tub: negre, amb un filet de llum a l'interior.
	float tube = smoothstep(radius - edge, radius + edge, r);
	float rim = exp(-pow((r - radius * 1.018) / (radius * 0.008), 2.0));
	float lip = exp(-pow((r - radius * 1.055) / (radius * 0.022), 2.0));
	float light = 0.5 - 0.5 * c.y / max(r, 0.001);
	vec3 metal = vec3(0.10, 0.095, 0.085) * rim * light + vec3(0.030, 0.028, 0.025) * lip * (1.0 - light);
	col = mix(col, metal, tube);
	COLOR = vec4(col, blend);
}

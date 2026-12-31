shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx, shadows_disabled;

// Imatge en moviment de totes les pantalles del joc (`AnimatedScreens`): terminals,
// monitors de constants, televisors, radars, oscil·loscopis i visors petits.
//
// Un sol material per a tot: què mostra cada pantalla va als vèrtexs, i així
// `StaticBatcher` les pot fusionar i totes juntes costen una sola crida.
//   UV     0-1 dins de la pantalla, amb l'origen a dalt a l'esquerra
//   UV2    x = tipus + llavor (part decimal), y = amplada / alçada
//   COLOR  rgb = color del fòsfor, a = pàgina de text / 16

const int KIND_TERMINAL = 0;
const int KIND_VITALS = 1;
const int KIND_TV = 2;
const int KIND_RADAR = 3;
const int KIND_SCOPE = 4;
const int KIND_READOUT = 5;
const int KIND_SPECIMEN = 6;

const float TERMINAL_COLS = 32.0;
const float READOUT_COLS = 12.0;
// Alçada d'una línia respecte de l'amplada d'una lletra, i lletra dins la línia.
const float LINE_HEIGHT = 1.62;
const float GLYPH_HEIGHT = 1.3333;
// Línies de temps que s'espera amb la pantalla plena.
const int PAUSE_ROWS = 4;
const vec3 AMBER = vec3(1.0, 0.55, 0.12);
const vec3 PALE_BLUE = vec3(0.45, 0.80, 1.0);

uniform sampler2D glyphs : filter_linear_mipmap, repeat_disable;
// Una lletra per texel: cada fila és una línia de text (`ScreenPages`).
uniform sampler2D pages : filter_nearest, repeat_disable;
// Primera fila i nombre de files de cada pàgina.
uniform ivec2 page_rows[16];
// `HdrEmissives` la calibra amb la qualitat, com la resta de llums.
uniform float intensity = 2.0;
// Opció d'accessibilitat de moviment reduït: neu lenta i sense salts d'imatge.
uniform float calm : hint_range(0.0, 1.0) = 0.0;
// Fracció de la distància que s'acosta a la càmera (`SurfaceLift`).
uniform float surface_lift = 0.0;
// Per canviar la pàgina i el color d'una pantalla concreta durant la partida.
uniform int forced_page = -1;
uniform vec3 forced_tint = vec3(1.0);

varying flat int kind;
varying flat int page;
varying flat float seed;
varying flat float aspect;
varying flat vec3 tint;


void vertex() {
	kind = int(floor(UV2.x));
	seed = fract(UV2.x);
	aspect = max(UV2.y, 0.05);
	page = forced_page >= 0 ? forced_page : int(COLOR.a * 16.0 + 0.5);
	tint = forced_page >= 0 ? forced_tint : COLOR.rgb;
	if (surface_lift > 0.0) {
		vec3 to_camera = CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz;
		vec3 camera_local = vec3(
			dot(MODEL_MATRIX[0].xyz, to_camera) / dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz),
			dot(MODEL_MATRIX[1].xyz, to_camera) / dot(MODEL_MATRIX[1].xyz, MODEL_MATRIX[1].xyz),
			dot(MODEL_MATRIX[2].xyz, to_camera) / dot(MODEL_MATRIX[2].xyz, MODEL_MATRIX[2].xyz));
		VERTEX += (camera_local - VERTEX) * surface_lift;
	}
}


float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}


float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}


float bell(float x, float center, float width) {
	float d = (x - center) / width;
	return exp(-d * d);
}


// Lletra de la matriu 16×4. Les derivades són les de la graella sencera, que és
// contínua: les de dins de cada casella saltarien a les vores.
float glyph(int code, vec2 cell, vec2 dx, vec2 dy) {
	if (code <= 32 || code > 95 || cell.x < 0.0 || cell.x > 1.0 || cell.y < 0.0 || cell.y > 1.0) {
		return 0.0;
	}
	int i = code - 32;
	const vec2 grid = vec2(16.0, 4.0);
	return textureGrad(glyphs, (vec2(float(i % 16), float(i / 16)) + cell) / grid, dx / grid, dy / grid).r;
}


int letter(int col, int line, ivec2 rows) {
	int row = rows.x + ((line % rows.y) + rows.y) % rows.y;
	return int(texelFetch(pages, ivec2(col, row), 0).r * 255.0 + 0.5);
}


// Text que s'escriu sol, línia a línia. En omplir la pantalla s'esborra i continua a
// dalt: si pugés, l'antialiàsing temporal hi deixaria les lletres dobles.
vec3 terminal(vec2 uv, float t) {
	ivec2 rows = page_rows[clamp(page, 0, 15)];
	if (rows.y <= 0) {
		return vec3(0.0);
	}
	vec2 p = vec2(uv.x, uv.y / aspect);
	p = (p - vec2(0.035, 0.030)) / 0.93 * TERMINAL_COLS;
	p.y /= LINE_HEIGHT;
	vec2 dx = dFdx(p) * vec2(1.0, LINE_HEIGHT / GLYPH_HEIGHT);
	vec2 dy = dFdy(p) * vec2(1.0, LINE_HEIGHT / GLYPH_HEIGHT);
	int visible_rows = max(int(floor((1.0 / aspect - 0.05) / 0.93 * TERMINAL_COLS / LINE_HEIGHT)), 1);
	int col = int(floor(p.x));
	int row = int(floor(p.y));
	if (col < 0 || col >= int(TERMINAL_COLS) || row < 0 || row >= visible_rows) {
		return vec3(0.0);
	}
	float clock = t * mix(0.55, 0.85, seed);
	float fill = float(visible_rows + PAUSE_ROWS);
	int head = int(floor(mod(clock, fill)));
	if (row > min(head, visible_rows - 1)) {
		return vec3(0.0);
	}
	int line = int(floor(clock / fill)) * visible_rows + row;
	vec2 cell = vec2(fract(p.x), fract(p.y) * LINE_HEIGHT / GLYPH_HEIGHT);
	int code = letter(col, line, rows);
	bool order = letter(0, line, rows) == 62; // les línies amb «>» són més clares
	float ink = 0.0;
	if (row == min(head, visible_rows - 1)) {
		int typed = head > row ? int(TERMINAL_COLS) : int(fract(clock) * 1.7 * TERMINAL_COLS);
		int last = 0;
		for (int i = 0; i < int(TERMINAL_COLS); i++) {
			if (letter(i, line, rows) > 32) {
				last = i + 1;
			}
		}
		bool writing = typed < last;
		if (col < typed) {
			ink = glyph(code, cell, dx, dy);
		}
		if (col == min(typed, last) && (writing || fract(t * 1.6) < 0.55)) {
			ink = glyph(94, cell, dx, dy);
		}
	} else {
		ink = glyph(code, cell, dx, dy);
	}
	return tint * ink * (order ? 1.0 : 0.62);
}


// Poques lletres i grosses, que van canviant.
vec3 readout(vec2 uv, float t) {
	ivec2 rows = page_rows[clamp(page, 0, 15)];
	if (rows.y <= 0) {
		return vec3(0.0);
	}
	vec2 p = vec2(uv.x - 0.5, (uv.y - 0.5) / aspect) / 0.90 * READOUT_COLS;
	p += vec2(READOUT_COLS * 0.5, GLYPH_HEIGHT * 0.5);
	p.y /= GLYPH_HEIGHT;
	float clock = t * 0.38;
	int col = int(floor(p.x));
	if (col < 0 || col >= int(READOUT_COLS) || p.y < 0.0 || p.y > 1.0) {
		return vec3(0.0);
	}
	float ink = glyph(letter(col, int(floor(clock)), rows), vec2(fract(p.x), p.y), dFdx(p), dFdy(p));
	return tint * ink * smoothstep(0.0, 0.06, fract(clock));
}


float ecg(float beat) {
	float x = fract(beat);
	return 0.10 * bell(x, 0.17, 0.030) - 0.12 * bell(x, 0.272, 0.010) + bell(x, 0.300, 0.011)
		- 0.24 * bell(x, 0.330, 0.012) + 0.22 * bell(x, 0.54, 0.050);
}


float pulse_wave(float beat) {
	float x = fract(beat - 0.18);
	return bell(x, 0.30, 0.13) + 0.38 * bell(x, 0.58, 0.12);
}


float breath(float x) {
	return 0.5 + 0.42 * sin(x * TAU) + 0.08 * sin(x * TAU * 2.0 + 0.6);
}


float trace_value(int lane, float when, float rate) {
	if (lane == 0) {
		return ecg(when * rate);
	}
	return lane == 1 ? pulse_wave(when * rate) : breath(when * 0.25);
}


float number(vec2 p, int value, vec2 dx, vec2 dy) {
	int col = int(floor(p.x));
	if (col < 0 || col > 2 || p.y < 0.0 || p.y > 1.0) {
		return 0.0;
	}
	int digit = col == 0 ? value / 100 : (col == 1 ? (value / 10) % 10 : value % 10);
	if (col == 0 && digit == 0) {
		return 0.0;
	}
	return glyph(48 + digit, vec2(fract(p.x), p.y), dx, dy);
}


// Monitor de constants: tres corbes que es redibuixen i les seves xifres.
vec3 vitals(vec2 uv, float t) {
	const float SWEEP = 4.0;
	const float SPLIT = 0.74;
	int lane = clamp(int(uv.y * 3.0), 0, 2);
	float slot = floor(t / 3.0);
	int bpm = 66 + int(seed * 18.0) + int(hash(vec2(slot, seed * 91.0)) * 5.0);
	float rate = (68.0 + floor(seed * 18.0)) / 60.0;
	vec3 color = lane == 0 ? tint : (lane == 1 ? AMBER : PALE_BLUE);
	float y = 1.0 - (uv.y * 3.0 - float(lane));
	float light = 0.0;
	// Xifres. Les derivades es calculen aquí, fora de cap condició.
	vec2 p = vec2((uv.x - SPLIT - 0.02) / 0.075, (0.72 - y) / 0.075 / GLYPH_HEIGHT / (3.0 * aspect));
	vec2 dx = vec2(dFdx(uv.x), dFdx(uv.y) / GLYPH_HEIGHT / aspect) / 0.075;
	vec2 dy = vec2(dFdy(uv.x), dFdy(uv.y) / GLYPH_HEIGHT / aspect) / 0.075;
	float x = uv.x / SPLIT;
	float px = max(fwidth(uv.x), 0.0005);
	float py = max(fwidth(uv.y) * 3.0, 0.0005);
	if (uv.x > SPLIT) {
		int value = lane == 0 ? bpm : (lane == 1 ? 95 + int(hash(vec2(slot, 7.0 + seed)) * 4.0)
			: 14 + int(hash(vec2(slot, 13.0 + seed)) * 3.0));
		light = number(p, value, dx, dy);
		if (lane == 0) {
			vec2 dot_at = vec2(uv.x - 0.965, (uv.y - 0.05) / aspect);
			light += step(length(dot_at), 0.014) * step(fract(t * rate - 0.28), 0.22);
		}
	} else {
		float age = fract(t / SWEEP - x);
		float when = t - age * SWEEP;
		float step_x = 0.004;
		float value = trace_value(lane, when, rate);
		float slope = (trace_value(lane, when + step_x * SWEEP, rate) - value) / step_x;
		float level = 0.16 + 0.66 * value;
		// Distància a la corba, corregida amb el pendent perquè el pic no s'aprimi.
		float slope_uv = 0.66 * slope / 3.0 / SPLIT / aspect;
		float dist = abs(y - level) / sqrt(1.0 + slope_uv * slope_uv);
		float width = 0.020 + py * 0.7;
		light = smoothstep(width + py, width * 0.4, dist);
		light *= mix(1.0, 0.45, age) * smoothstep(0.97, 0.90, age);
	}
	// Separadors fluixos entre franges.
	float rule = smoothstep(py + 0.012, 0.0, min(y, 1.0 - y)) * 0.10;
	rule += smoothstep(px + 0.003, 0.0, abs(uv.x - SPLIT)) * 0.10;
	return color * light + tint * rule;
}


// Carta d'ajust que es deixa veure entre la neu.
float test_card(vec2 uv) {
	vec2 q = vec2(uv.x - 0.5, (uv.y - 0.5) / aspect);
	float grid = max(step(0.94, fract(uv.x * 12.0)), step(0.94, fract(uv.y * 12.0 / aspect)));
	float card = mix(0.34, 0.75, grid);
	float r = length(q);
	if (r < 0.30) {
		float band = uv.y;
		if (band < 0.40) {
			card = floor(uv.x * 14.0) / 14.0;
		} else if (band < 0.60) {
			card = step(0.5, fract(uv.x * mix(10.0, 40.0, uv.x)));
		} else {
			card = 1.0 - floor(uv.x * 10.0) / 10.0;
		}
	}
	return mix(card, 0.95, smoothstep(0.008, 0.004, abs(r - 0.30)));
}


vec3 television(vec2 uv, float t) {
	float frame = floor(t * mix(14.0, 3.0, calm));
	// Quanta imatge arriba: va i ve cada pocs segons.
	float signal = smoothstep(0.35, 0.65, value_noise(vec2(t * 0.16, seed * 57.0))) * 0.80;
	float wild = 1.0 - calm;
	vec2 at = uv;
	float tear = step(0.80, value_noise(vec2(uv.y * 9.0, t * 2.3 + seed * 31.0)));
	at.x += (tear * 0.05 + 0.006 * sin(uv.y * 40.0 + t * 9.0)) * wild * (1.0 - signal * 0.5);
	at.y = fract(at.y + wild * smoothstep(0.86, 1.0, value_noise(vec2(t * 0.45, seed * 11.0))) * t * 0.7);
	vec2 grain = floor(uv * vec2(130.0, 150.0 / aspect));
	float snow = hash(grain + vec2(frame * 17.0, frame * 5.0 + seed * 400.0));
	snow = snow * snow * snow;
	// De lluny un píxel hi agafa molts grans: s'hi veu el gris de la mitjana.
	snow = mix(snow, 0.25, smoothstep(0.005, 0.018, fwidth(uv.x)));
	// Taques i ratlles més lentes: són el que es veu moure des de l'altra banda de la sala,
	// perquè l'escalat temporal fa la mitjana del gra fi.
	float pace = mix(1.0, 0.25, calm);
	float blotch = value_noise(vec2(uv.x * 3.0 + t * 1.9 * pace, uv.y * 14.0 - t * 5.0 * pace));
	float streak = smoothstep(0.66, 0.90, value_noise(vec2(uv.x * 1.6 + floor(t * 7.0 * pace) * 3.7, uv.y * 46.0 + floor(t * 7.0 * pace) * 11.0)));
	snow = snow * mix(0.35, 1.7, blotch) + streak * 0.55;
	float picture = mix(snow * 0.80, test_card(at) * 0.72 + snow * 0.28, signal);
	float hum = smoothstep(0.0, 0.35, abs(fract(uv.y - t * 0.13 * pace) - 0.5));
	return tint * picture * mix(0.16, 0.46, hum);
}


vec3 radar(vec2 uv, float t) {
	vec2 q = vec2(uv.x - 0.5, (uv.y - 0.5) / aspect) / (0.46 * min(1.0, 1.0 / aspect));
	float r = length(q);
	float px = fwidth(r) + 0.004;
	float ring = abs(fract(r * 3.0 + 0.5) - 0.5) / 3.0;
	float light = smoothstep(px * 1.6, 0.0, ring) * 0.28;
	light += smoothstep(px * 1.6, 0.0, min(abs(q.x), abs(q.y))) * 0.20;
	float sweep = t * 0.16;
	float behind = fract(sweep - atan(q.y, q.x) / TAU);
	light += pow(1.0 - behind, 9.0) * 0.55;
	for (int i = 0; i < 5; i++) {
		// Cada contacte es mou una mica a cada volta.
		float id = float(i) + seed * 37.0;
		float turn = floor(sweep - hash(vec2(id, 1.0)));
		float angle = hash(vec2(id, 1.0)) + 0.012 * sin(turn * 0.8 + id);
		float range = 0.25 + 0.65 * fract(hash(vec2(id, 2.0)) + turn * 0.021);
		vec2 at = vec2(cos(angle * TAU), sin(angle * TAU)) * range;
		float age = fract(sweep - angle);
		light += smoothstep(0.050 + px, 0.018, length(q - at)) * pow(1.0 - age, 2.5);
	}
	return tint * light * step(r, 1.01);
}


vec3 scope(vec2 uv, float t) {
	vec2 q = uv - 0.5;
	float px = fwidth(uv.x);
	vec2 grid = abs(fract(q * vec2(8.0, 8.0 / aspect) + 0.5) - 0.5) / vec2(8.0, 8.0 / aspect);
	float light = smoothstep(px * 1.5 + 0.002, 0.0, min(grid.x, grid.y)) * 0.16;
	float drift = t * 1.7;
	float swell = 0.65 + 0.35 * sin(t * 0.45 + seed * 6.0);
	float phase = q.x * TAU * 2.5 + drift;
	float wave = 0.24 * swell * sin(phase) + 0.07 * sin(phase * 3.0 - t * 2.6);
	float slope = 0.24 * swell * cos(phase) * TAU * 2.5 + 0.21 * TAU * 2.5 * cos(phase * 3.0 - t * 2.6);
	float dist = abs(-q.y - wave) / sqrt(1.0 + slope * slope);
	light += smoothstep(0.012 + px * 1.5, 0.003, dist) + 0.16 * smoothstep(0.07, 0.0, dist);
	return tint * light;
}


// Mostra d'un microscopi: cèl·lules que suren i la línia d'escombrat.
vec3 specimen(vec2 uv, float t) {
	vec2 p = uv * 7.0 + vec2(t * 0.11, t * 0.05 + seed * 20.0);
	vec2 base = floor(p);
	float near = 9.0;
	float edge = 9.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 id = base + vec2(float(x), float(y));
			vec2 wobble = 0.5 + 0.38 * sin(t * 0.7 + TAU * vec2(hash(id), hash(id + 19.0)));
			float d = length(id + wobble - p);
			edge = d < near ? near : min(edge, d);
			near = min(near, d);
		}
	}
	float light = 0.18 + 0.5 * smoothstep(0.12, 0.02, edge - near) + 0.55 * smoothstep(0.17, 0.08, near);
	float scan = fract(uv.y - t * 0.22);
	return tint * light * (0.55 + 0.45 * scan * scan);
}


void fragment() {
	// La neu i els pols no han de quedar sincronitzats entre pantalles.
	float t = TIME + seed * 240.0;
	vec3 image = vec3(0.0);
	if (kind == KIND_TERMINAL) {
		image = terminal(UV, t);
	} else if (kind == KIND_VITALS) {
		image = vitals(UV, t);
	} else if (kind == KIND_TV) {
		image = television(UV, t);
	} else if (kind == KIND_RADAR) {
		image = radar(UV, t);
	} else if (kind == KIND_SCOPE) {
		image = scope(UV, t);
	} else if (kind == KIND_READOUT) {
		image = readout(UV, t);
	} else {
		image = specimen(UV, t);
	}
	// Tub: fons que mai no és negre del tot, línies, refresc que baixa i vores fosques.
	image += tint * 0.022;
	float lines = 150.0 / aspect;
	float fade = clamp(1.0 - fwidth(UV.y * lines) * 1.6, 0.0, 1.0);
	image *= 1.0 - 0.22 * fade * (0.5 + 0.5 * cos(UV.y * lines * TAU));
	image *= 1.0 + 0.10 * (1.0 - calm) * smoothstep(0.88, 1.0, fract(UV.y - t * 0.31));
	vec2 rim = UV * (1.0 - UV);
	image *= mix(0.45, 1.0, smoothstep(0.0, 0.028, rim.x * rim.y));

	ALBEDO = vec3(0.012, 0.016, 0.015);
	ROUGHNESS = 0.16;
	SPECULAR = 0.35;
	EMISSION = image * intensity;
}

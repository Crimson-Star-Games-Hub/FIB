// Façana sencera de Ciudad Caos sobre quatre triangles: finestres amb brancals,
// persianes, vidre i habitació al darrere, calculats per raig des de la càmera.
// Tots els edificis comparteixen el material; cada cara diu quin estil fa servir.
//
//   UV  = (nombre de cel·la, metres per damunt de la primera planta de la cara)
//   UV2 = (estil + llavor de l'edifici a la part decimal, amplada de la cel·la)
//   COLOR = color del mur (sRGB)

const int STYLES = 20;

uniform sampler2D plaster_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D plaster_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D plaster_orm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D concrete_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D concrete_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D concrete_orm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

// x alçada de planta, y amplada de finestra, z alçada de finestra, w ampit
uniform vec4 opening[STYLES];
// x fondària del brancal, y cada quantes cel·les hi ha porta de balcó, z fulles, w planxa de forjat vista
uniform vec4 joinery[STYLES];
// x persianes, y cortines, z llums enceses, w vidres trencats
uniform vec4 life[STYLES];
// x mur (0 guix, 1 maó, 2 formigó, 3 pedra, 4 granit, 5 gresite), y guix caigut, z brutícia, w tipus de persiana
uniform vec4 wall[STYLES];
uniform vec4 frame_color[STYLES];
#ifdef FERIDES
// Ferides (`caos_ferida.gd`): centre i radis de cada forat, en metres del món.
uniform int wounds = 0;
uniform vec3 wound_at[4];
uniform vec3 wound_size[4];
#endif
// De 0 a 1: vidres trencats, sutge i guix caigut.
uniform float ruin = 0.0;
uniform float weather_wetness : hint_range(0.0, 1.0) = 0.0;

varying vec3 world_pos;
varying vec3 world_normal;
varying flat int style;
varying flat float seed;
varying flat float cell_w;

float _hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float _noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(_hash(i), _hash(i + vec2(1.0, 0.0)), f.x),
		mix(_hash(i + vec2(0.0, 1.0)), _hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
	style = int(floor(UV2.x + 0.0005));
	seed = fract(UV2.x + 0.0005) * 97.0;
	cell_w = UV2.y;
}

// Maó vist regular: retorna color, junta i relleu.
vec3 _bricks(vec2 p, vec3 tint, float pixel, out float joint, out vec2 slope) {
	vec2 size = vec2(0.25, 0.066);
	float row = floor(p.y / size.y);
	vec2 g = vec2(p.x / size.x + 0.5 * mod(row, 2.0), p.y / size.y);
	vec2 id = floor(g);
	vec2 to_edge = min(fract(g), 1.0 - fract(g)) * size;
	float edge = min(to_edge.x, to_edge.y);
	float near = 1.0 - smoothstep(0.012, 0.05, pixel);
	joint = (1.0 - smoothstep(0.004, 0.004 + max(pixel, 0.003), edge)) * mix(0.35, 1.0, near);
	slope = (_hash(id + 3.0) - 0.5) * vec2(0.10, 0.06) * near;
	float tone = 0.78 + 0.44 * mix(0.5, _hash(id), near);
	vec3 burnt = mix(tint, tint * vec3(0.62, 0.55, 0.55), step(0.86, _hash(id + 17.0)) * near);
	return mix(burnt * tone, vec3(0.40, 0.37, 0.33), joint * 0.75);
}

void fragment() {
	vec3 n = normalize(world_normal);
	bool flat_top = abs(n.y) > 0.5;
	vec3 t = flat_top ? vec3(1.0, 0.0, 0.0) : normalize(cross(vec3(0.0, 1.0, 0.0), n));
	vec3 b = flat_top ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 1.0, 0.0);
	vec4 op = opening[style];
	vec4 jo = joinery[style];
	vec4 li = life[style];
	vec4 wa = wall[style];
	vec3 tint = pow(COLOR.rgb, vec3(2.2));

	vec2 wm = vec2(dot(world_pos, t), dot(world_pos, b));
	vec2 m = vec2(UV.x * cell_w, UV.y);
	vec2 gx = dFdx(wm);
	vec2 gy = dFdy(wm);
	float pixel = max(length(gx), length(gy));

	// Distància a la vora del forat: negativa a dins, i la franja de fora queda escrostonada.
	float torn = 9.0;
#ifdef FERIDES
	for (int i = 0; i < wounds; i++) {
		vec3 away = (world_pos - wound_at[i]) / wound_size[i];
		torn = min(torn, (length(away) - 1.0) * min(wound_size[i].y, 4.0));
	}
	if (torn < 2.5) {
		vec2 brick = floor(wm / vec2(0.25, 0.066));
		torn += (_noise(wm * 0.9 + 3.0) - 0.5) * 1.5 + (_noise(wm * 2.7) - 0.5) * 0.7 + (_hash(brick) - 0.5) * 0.22;
		if (torn < 0.0) {
			discard;
		}
	}
#endif

	float cu = floor(UV.x);
	float fl = floor(UV.y / op.x);
	vec2 cell = vec2(cu + seed * 3.0, fl + seed);
	float x = (UV.x - cu - 0.5) * cell_w;
	float y = UV.y - fl * op.x;
	float h1 = _hash(cell + 1.7);
	float h2 = _hash(cell + 41.3);
	float h3 = _hash(cell + 83.9);
	float h4 = _hash(cell + 127.1);

	li.w = mix(li.w, max(li.w, 0.72), ruin * step(0.01, op.y));
	li.x *= 1.0 - 0.45 * ruin;
	li.y *= 1.0 - 0.5 * ruin;
	li.z *= 1.0 - ruin;
	wa.z = max(wa.z, 0.85 * ruin);
	wa.y = wa.y > 0.01 ? wa.y + 0.10 * ruin : wa.y;
	// Pisos cremats: la finestra és negra i el fum ha pujat per la façana.
	float burnt = op.y > 0.4 ? step(1.0 - 0.20 * ruin, _hash(floor(cell / vec2(2.0, 1.0)) + 211.0)) : 0.0;
	float burnt_low = op.y > 0.4 ? step(1.0 - 0.20 * ruin, _hash(floor((cell - vec2(0.0, 1.0)) / vec2(2.0, 1.0)) + 211.0)) : 0.0;
	if (burnt > 0.5) { li = vec4(0.0, 0.0, 0.0, 1.0); }
	bool door = jo.y > 0.5 && mod(cu + floor(seed), jo.y) < 0.5;
	float sill = door ? 0.06 : op.w;
	vec2 half_size = vec2(min(op.y, cell_w - 0.12) * 0.5, (op.w + op.z - sill) * 0.5);
	vec2 p = vec2(x, y - sill - half_size.y);
	vec2 to_hole = abs(p) - half_size;
	float hole = op.y > 0.01 && !flat_top
		? 1.0 - smoothstep(-pixel * 0.6, pixel * 0.6, max(to_hole.x, to_hole.y)) : 0.0;

	// --- Mur ---------------------------------------------------------------
	float large = _noise(wm * 0.16 + seed);
	float mid = _noise(wm * 0.85 + seed * 2.0);
	float fine = _noise(wm * 5.5);
	float kind = wa.x;
	vec3 color;
	vec2 relief;
	float rough;
	float ao = 1.0;
	float spec = 0.35;
	float metal = 0.0;
	vec3 emission = vec3(0.0);
	if (kind < 0.5 || kind > 4.5) {
		vec2 uv = wm * 0.42;
		vec3 tex = textureGrad(plaster_tex, uv, gx * 0.42, gy * 0.42).rgb;
		relief = (textureGrad(plaster_normal, uv, gx * 0.42, gy * 0.42).xy * 2.0 - 1.0) * 0.55;
		rough = clamp(0.80 + textureGrad(plaster_orm, uv, gx * 0.42, gy * 0.42).g * 0.18, 0.0, 1.0);
		color = tint * mix(0.80, 1.16, clamp(dot(tex, vec3(0.4)), 0.0, 1.0));
		if (kind > 4.5) {
			// Gresite: tessel·les de vidre de 2,5 cm.
			vec2 g = wm / 0.027;
			vec2 e = min(fract(g), 1.0 - fract(g));
			float near = 1.0 - smoothstep(0.005, 0.02, pixel);
			float gap = (1.0 - smoothstep(0.05, 0.14, min(e.x, e.y))) * near;
			color = tint * (0.72 + 0.5 * mix(0.5, _hash(floor(g)), 0.35 + 0.65 * near));
			color = mix(color, vec3(0.38, 0.36, 0.33), gap * 0.7);
			rough = mix(0.32, 0.85, gap);
			spec = 0.5;
			relief = (vec2(_hash(floor(g) + 5.0), _hash(floor(g) + 9.0)) - 0.5) * 0.10 * near;
		}
	} else if (kind < 1.5) {
		float joint;
		color = _bricks(wm, tint, pixel, joint, relief);
		rough = mix(0.82, 0.95, joint);
	} else {
		float s = kind > 2.5 ? 0.30 : 0.36;
		vec3 tex = textureGrad(concrete_tex, wm * s, gx * s, gy * s).rgb;
		relief = (textureGrad(concrete_normal, wm * s, gx * s, gy * s).xy * 2.0 - 1.0) * 0.42;
		rough = 0.86;
		color = tint * mix(0.62, 1.30, clamp(dot(tex, vec3(0.42)), 0.0, 1.0));
		if (kind < 2.5) {
			// Formigó encofrat: taulons horitzontals i forats dels tirants.
			float board = fract(wm.y / 0.18);
			float line = 1.0 - smoothstep(0.0, 0.05 + pixel * 4.0, min(board, 1.0 - board));
			color *= 1.0 - line * 0.22 * (1.0 - smoothstep(0.03, 0.12, pixel));
			color *= 0.93 + 0.14 * _hash(vec2(floor(wm.y / 0.18), floor(wm.x / 2.4)));
		} else {
			// Carreus polits amb junta fina.
			vec2 block = vec2(1.20, 0.60);
			float row = floor(wm.y / block.y);
			vec2 g = vec2(wm.x / block.x + 0.5 * mod(row, 2.0), wm.y / block.y);
			vec2 e = min(fract(g), 1.0 - fract(g)) * block;
			float line = 1.0 - smoothstep(0.003, 0.003 + max(pixel, 0.004), min(e.x, e.y));
			color *= 0.90 + 0.20 * _hash(floor(g));
			color *= 1.0 - line * 0.45 * (1.0 - smoothstep(0.01, 0.05, pixel));
			relief *= 0.35;
			rough = kind > 3.5 ? 0.16 : 0.50;
			spec = 0.5;
			if (kind > 3.5) {
				color *= 0.75 + 0.9 * step(0.80, _noise(wm * 46.0)) + 0.5 * mid;
			}
		}
	}
	// Cantell del forjat vist, com una faixa clara a cada planta.
	if (jo.w > 0.01 && !flat_top) {
		float band = 1.0 - smoothstep(jo.w - 0.01, jo.w + 0.01 + pixel, y);
		vec3 slab = vec3(0.30, 0.285, 0.26) * (0.82 + 0.36 * mid);
		color = mix(color, slab, band);
		relief = mix(relief, vec2(0.0, -0.5) * smoothstep(jo.w - 0.03, jo.w, y), band);
	}
	// Guix caigut: es veu el maó buit de sota.
	float bare = 0.0;
	if (wa.y > 0.01) {
		float field = large * 0.52 + mid * 0.30 + fine * 0.18;
		field += 0.55 * (1.0 - smoothstep(0.0, 1.5, torn));
		bare = smoothstep(0.0, 0.015 + pixel * 0.4, field - (1.0 - wa.y));
		if (bare > 0.0) {
			float joint;
			vec2 slope;
			vec3 under = _bricks(wm * vec2(0.8, 0.55), vec3(0.36, 0.17, 0.10), pixel, joint, slope);
			float lip = 1.0 - smoothstep(0.0, 0.05, field - (1.0 - wa.y));
			color = mix(color, under * (1.0 - 0.55 * lip), bare);
			relief = mix(relief, slope + vec2(0.0, 0.5) * lip, bare);
			rough = mix(rough, 0.95, bare);
		}
	}
	// Brutícia: regalims sota els ampits, fum a dalt i esquitxades a baix.
	float under_sill = (1.0 - smoothstep(half_size.x * 0.7, half_size.x + 0.12, abs(x)))
		* smoothstep(sill - 1.1, sill - 0.05, y) * step(y, sill);
	float runs = _noise(vec2(wm.x * 9.0, wm.y * 0.35 + seed));
	float dirt = (under_sill * smoothstep(0.35, 0.9, runs) * 0.5 + smoothstep(0.52, 0.95, large * 0.55 + runs * 0.25 + mid * 0.2) * 0.42
		+ smoothstep(1.4, 0.0, world_pos.y) * (0.35 + 0.4 * mid)) * wa.z;
	// Sutge damunt de cada finestra cremada, que s'esvaeix cap al pis de sobre.
	float side_fade = 1.0 - smoothstep(half_size.x * 0.75, half_size.x + 0.55, abs(x) + 0.25 * mid);
	float smoke = burnt * side_fade * smoothstep(sill, op.x, y) + burnt_low * side_fade * (1.0 - smoothstep(0.0, op.x * 0.55, y));
	dirt += smoke * (0.75 + 0.5 * runs) + (1.0 - smoothstep(0.0, 0.9, torn)) * 0.35;
	color = mix(color, vec3(0.055, 0.048, 0.040), clamp(dirt, 0.0, 0.86));
	rough = mix(rough, 0.95, clamp(dirt, 0.0, 1.0) * 0.6);
	vec3 nn = normalize(n + t * relief.x + b * relief.y);

	// --- Obertura ------------------------------------------------------------
	if (hole > 0.0) {
		vec3 dir = normalize(world_pos - CAMERA_POSITION_WORLD);
		vec3 d = vec3(dot(dir, t), dir.y, max(-dot(dir, n), 0.04));
		vec2 slide = d.xy / d.z;
		vec2 q = p + slide * jo.x;
		vec2 over = abs(q) - half_size;
		vec3 c;
		vec3 wn = n;
		float r = 0.9;
		float s = 0.4;
		float o = 1.0;
		vec3 e = vec3(0.0);
		vec3 trim = frame_color[style].rgb;
		if (max(over.x, over.y) > 0.0) {
			// Brancal, llinda o ampit.
			vec2 to_side = (half_size * sign(d.xy) - p) / slide;
			bool side = to_side.x < to_side.y;
			float depth = clamp((side ? to_side.x : to_side.y) / jo.x, 0.0, 1.0);
			c = tint * (0.62 + 0.25 * fine) * (kind > 3.5 && kind < 4.5 ? 1.6 : 1.0);
			wn = side ? -sign(d.x) * t : -sign(d.y) * vec3(0.0, 1.0, 0.0);
			o = mix(1.0, 0.55, depth);
		} else {
			float leaf_w = half_size.x * 2.0 / jo.z;
			float in_leaf = abs(fract((q.x + half_size.x) / leaf_w) - 0.5) * leaf_w;
			float bar = min(leaf_w * 0.5 - in_leaf, half_size.y - abs(q.y));
			if (op.z > 2.6 || door) {
				bar = min(bar, abs(q.y + half_size.y - 0.75) + 0.015);
			}
			float frame = 1.0 - smoothstep(0.045 - pixel * 0.5, 0.045 + pixel * 0.5, bar);
			// Persiana: tancada, a mitges o oberta.
			float level = h1 < li.x ? (h2 < 0.36 ? 1.0 : (h2 < 0.7 ? 0.62 : 0.30)) : 0.09;
			float from_top = half_size.y - q.y;
			float drop = level * half_size.y * 2.0;
			bool blind = wa.w > 0.5 && from_top < drop;
			// Vidre i habitació del darrere.
			float broken = step(h3, li.w);
			float open_w = mix(0.15, 0.95, h4);
			vec2 qc = q + slide * 0.10;
			float folds = sin(qc.x * 34.0 + 3.0 * _noise(vec2(qc.x * 3.0, cell.x)));
			vec3 fabric = mix(vec3(0.62, 0.58, 0.50), mix(vec3(0.42, 0.16, 0.11), vec3(0.20, 0.30, 0.28), h2), step(0.62, h3));
			float cloth = step(h4, li.y) * step(open_w * half_size.x, abs(qc.x));
			float veil = step(1.0 - li.y * 0.6, h2) * 0.45;
			vec3 room = mix(vec3(0.42, 0.36, 0.28), vec3(0.28, 0.34, 0.33), h2);
			vec3 lo = vec3(-cell_w * 0.5, -sill - half_size.y, 0.0);
			vec3 hi = vec3(cell_w * 0.5, op.x - sill - half_size.y - 0.25, 3.6);
			vec3 tr = (mix(lo, hi, step(vec3(0.0), d)) - vec3(q, 0.0)) / d;
			float hit = min(tr.x, min(tr.y, tr.z));
			vec3 at = vec3(q, 0.0) + d * hit;
			float light_in = exp(-at.z * 0.75);
			vec3 inside = room * (hit == tr.y ? (d.y < 0.0 ? 0.55 : 1.15) : (hit == tr.z ? 0.9 : 0.75));
			// Un moble fosc contra la paret del fons.
			float shelf = step(abs(at.x - (h1 - 0.5) * cell_w * 0.6), 0.55) * step(at.y, lo.y + 1.0 + h4) * step(3.5, at.z);
			inside *= mix(1.0, 0.35, shelf);
			bool lit = h4 < li.z;
			vec3 warm = mix(vec3(1.0, 0.62, 0.28), vec3(0.75, 0.86, 1.0), step(0.86, h2));
			vec3 seen = inside * (0.05 + 0.26 * light_in);
			vec3 cloth_c = fabric * (0.62 + 0.26 * folds);
			seen = mix(seen, cloth_c * 0.42, cloth);
			seen = mix(seen, vec3(0.42, 0.40, 0.35) * (0.8 + 0.12 * folds), veil * (1.0 - cloth));
			e = lit ? warm * mix(inside * (0.45 + 0.5 * exp(-length(at - vec3(0.0, hi.y, 1.6)) * 0.55)) * 1.5, cloth_c * 0.8, cloth) : vec3(0.0);
			// Pols i regalims al vidre.
			float dust = clamp((_noise(q * 3.0 + cell * 7.0) * 0.6 + _noise(vec2(q.x * 15.0, q.y * 0.8) + cell) * 0.4) * wa.z, 0.0, 1.0);
			c = mix(seen, vec3(0.27, 0.245, 0.20), dust * 0.30);
			e *= 1.0 - dust * 0.4;
			r = mix(0.05, 0.42, dust);
			s = 0.55;
			float shard = _noise(q * 5.0 + cell * 3.0) + 0.8 * smoothstep(0.35, 0.0, bar);
			if (broken > 0.5 && shard < 0.75) {
				c = inside * 0.045;
				r = 1.0;
				s = 0.05;
			}
			o = mix(0.55, 1.0, smoothstep(0.0, 0.25, half_size.y - q.y));
			c = mix(c, trim * (0.85 + 0.2 * fine), frame);
			r = mix(r, 0.42, frame);
			e *= 1.0 - frame;
			if (blind) {
				bool roller = wa.w > 1.5;
				float pitch = roller ? 0.085 : 0.048;
				float slat = fract(from_top / pitch);
				float fade = 1.0 - smoothstep(pitch * 0.25, pitch * 0.9, pixel);
				vec3 pick = h3 < 0.45 ? vec3(0.60, 0.57, 0.49) : (h3 < 0.70 ? vec3(0.50, 0.44, 0.33)
					: (h3 < 0.86 ? vec3(0.20, 0.13, 0.08) : vec3(0.14, 0.25, 0.19)));
				if (roller) {
					pick = mix(vec3(0.33, 0.34, 0.34), h3 < 0.3 ? vec3(0.13, 0.24, 0.30) : vec3(0.30, 0.25, 0.20), 0.45);
				}
				c = pick * (0.86 + 0.2 * mid) * (1.0 - 0.55 * smoothstep(0.80, 0.98, slat) * fade);
				float rust = roller ? smoothstep(0.52, 0.80, mid * 0.6 + _noise(vec2(wm.x * 12.0, wm.y * 0.7)) * 0.4) : 0.0;
				c = mix(c, vec3(0.16, 0.065, 0.028), rust * 0.75);
				// Pintades a les persianes metàl·liques.
				if (roller && h4 > 0.45) {
					float tag = _noise(vec2(q.x * 2.2, q.y * 1.5) + cell * 5.0);
					float stroke = 1.0 - smoothstep(0.02, 0.05, abs(tag - 0.5));
					vec3 spray = h1 < 0.4 ? vec3(0.03) : (h1 < 0.7 ? vec3(0.45, 0.06, 0.05) : vec3(0.08, 0.20, 0.42));
					c = mix(c, spray, stroke * 0.85 * step(abs(q.y + 0.35), 0.75));
				}
				c = mix(c, vec3(0.05, 0.043, 0.035), 0.35 * wa.z * runs);
				wn = normalize(n + vec3(0.0, 1.0, 0.0) * (0.5 - slat) * 0.7 * fade);
				r = roller ? 0.6 : 0.55;
				s = 0.35;
				e = vec3(0.0);
				o = 0.92;
			} else if (frame < 0.5) {
				// Ones del vidre: el reflex no és un mirall perfecte.
				wn = normalize(n + t * (_noise(q * 2.3 + cell) - 0.5) * 0.05 + b * (_noise(q * 2.9 + 9.0 + cell) - 0.5) * 0.05);
			}
			metal = 0.0;
		}
		color = mix(color, c, hole);
		nn = normalize(mix(nn, wn, hole));
		rough = mix(rough, r, hole);
		spec = mix(spec, s, hole);
		ao = mix(ao, o, hole);
		emission = e * hole;
	}

	color *= mix(1.0, 0.70, weather_wetness * (1.0 - hole));
	rough = mix(rough, rough * 0.6, weather_wetness * 0.7);
	ALBEDO = clamp(color, vec3(0.0), vec3(1.0));
	ROUGHNESS = clamp(rough, 0.04, 1.0);
	SPECULAR = spec;
	METALLIC = metal;
	AO = ao;
	AO_LIGHT_AFFECT = 0.5;
	EMISSION = emission;
	NORMAL = normalize((VIEW_MATRIX * vec4(nn, 0.0)).xyz);
}

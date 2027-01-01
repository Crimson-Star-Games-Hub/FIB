shader_type spatial;
render_mode cull_back;
// Façanes de les cases del fons (`maqueta_far.gd`): un sol pla per paret i aquí s'hi dibuixen
// les plantes, les finestres enfonsades amb el seu marc, les persianes, els balcons, la cornisa
// i la brutícia. UV = metres al llarg i amunt; UV2 = amplada i alçada de la paret; COLOR = llavor de
// la casa (r), part esfondrada (g) i cara sense finestres (b).

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D decay_mask : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint : source_color = vec3(1.0);
uniform float uv_scale = 0.5;
// Arrebossat: la textura de sota (el totxo) només surt on ha saltat.
uniform sampler2D under_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 under_tint : source_color = vec3(0.60, 0.40, 0.31);
uniform float under_scale = 0.7;
uniform bool has_under = false;
uniform float decay = 0.0;
uniform float floor_h = 3.0;
uniform float bay = 3.0;
// Diferència de color entre una casa i la del costat.
uniform float variety = 0.16;
uniform vec3 shutter_color : source_color = vec3(0.16, 0.20, 0.17);

varying vec3 wpos;
varying vec3 wnorm;
varying vec3 tan_w;

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

// 1 dins del rectangle centrat, amb la vora suavitzada a la mida del píxel.
float box(vec2 p, vec2 half_size, vec2 px) {
	vec2 e = smoothstep(half_size + px, half_size - px, abs(p));
	return e.x * e.y;
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnorm = normalize(mat3(MODEL_MATRIX) * NORMAL);
	tan_w = normalize(cross(vec3(0.0, 1.0, 0.0), wnorm));
}

void fragment() {
	vec3 n = normalize(wnorm);
	vec2 px = max(fwidth(UV), vec2(0.004));
	vec2 wall = UV * uv_scale + COLOR.r * 7.3;
	vec3 base = texture(albedo_tex, wall).rgb * tint;
	vec3 tn = texture(normal_tex, wall).xyz * 2.0 - 1.0;
	float seed = COLOR.r;
	base *= 1.0 + (vec3(hash(vec2(seed, 1.0)), hash(vec2(seed, 2.0)), hash(vec2(seed, 3.0))) - 0.5) * variety * vec3(2.0, 1.7, 1.9);
	vec2 bump = tn.xy * 0.5;
	float rough = 0.9;

	// Sòcol, faixa entre plantes i cornisa.
	float up = UV.y;
	float level = floor(up / floor_h);
	float in_floor = up - level * floor_h;
	float band = smoothstep(px.y, -px.y, abs(in_floor - 0.06) - 0.09) * step(0.5, level);
	float cornice = smoothstep(-px.y, px.y, up - (UV2.y - 0.45)) * (1.0 - COLOR.g);
	float plinth = smoothstep(px.y, -px.y, up - 0.8);
	base = mix(base, base * 1.18 + 0.02, max(band, cornice) * 0.8);
	base = mix(base, base * 0.72, plinth * 0.7);
	bump.y += (band + cornice) * 0.25;

	float has = (1.0 - COLOR.b) * step(1.9, UV2.x);
	if (has > 0.5) {
		float bays = max(floor(UV2.x / bay), 1.0);
		float width = UV2.x / bays;
		float col = floor(UV.x / width);
		vec2 id = vec2(col + seed * 91.0, level + seed * 37.0);
		float kind = hash(id);
		vec2 size = vec2(0.52, level < 0.5 ? 0.85 : 0.78);
		float mid = level < 0.5 ? 1.25 : 1.55;
		// Balconera: finestra fins a terra amb barana.
		float balcony = step(0.5, level) * step(0.62, hash(vec2(col + seed * 13.0, 5.0)));
		if (balcony > 0.5) {
			size.y = 1.12;
			mid = 1.28;
		}
		vec2 p = vec2(UV.x - (col + 0.5) * width, in_floor - mid);
		float fits = step(up - in_floor + mid + size.y + 0.25, UV2.y);
		// El forat té fondària: la paret s'hi veu de gairell.
		vec3 view_w = normalize(INV_VIEW_MATRIX[3].xyz - wpos);
		float facing = max(dot(view_w, n), 0.15);
		vec2 slip = vec2(dot(view_w, tan_w), view_w.y) / facing;
		const float RECESS = 0.24;
		float hole = box(p, size, px) * fits;
		vec2 inner = p - slip * RECESS;
		float pane = box(inner, size, px);
		float trim_edge = box(p, size + 0.13, px) * fits - hole;
		base = mix(base, base * 1.14 + 0.015, clamp(trim_edge, 0.0, 1.0) * 0.9);
		// Brancals a l'ombra.
		base = mix(base, base * 0.42, hole * (1.0 - pane));
		vec3 inside = vec3(0.018, 0.019, 0.021);
		vec2 frame = abs(vec2(abs(inner.x) - size.x * 0.5, inner.y * 1.0));
		float bars = max(smoothstep(0.035 + px.x, 0.035 - px.x, abs(inner.x)),
			max(smoothstep(0.03 + px.y, 0.03 - px.y, abs(inner.y - size.y * 0.35)),
			max(smoothstep(-px.x, px.x, abs(inner.x) - size.x + 0.06), smoothstep(-px.y, px.y, abs(inner.y) - size.y + 0.06))));
		vec3 wood = mix(shutter_color, vec3(0.20, 0.15, 0.10), step(0.5, hash(vec2(seed, 9.0))));
		float broken = step(0.35 + 0.5 * (1.0 - decay), hash(id + 7.0));
		vec3 fill = mix(inside, wood * 0.8, bars * (1.0 - broken * 0.7));
		float shut = step(0.56, kind) * (1.0 - step(0.90, kind) * decay);
		float slats = 0.65 + 0.35 * smoothstep(0.2, 0.8, abs(fract(inner.y * 11.0) * 2.0 - 1.0));
		slats = mix(slats, 0.82, clamp(px.y * 14.0, 0.0, 1.0));
		float drop = mix(1.0, step(-size.y + 2.0 * size.y * hash(id + 3.0) * 0.8, inner.y), step(kind, 0.78));
		fill = mix(fill, wood * slats, shut * drop);
		base = mix(base, fill, hole * pane);
		rough = mix(rough, mix(0.22, 0.85, max(shut * drop, broken)), hole * pane);
		bump *= 1.0 - hole;
		// Ampit i barana.
		float sill = smoothstep(px.y, -px.y, abs(p.y + size.y + 0.05) - 0.05) * smoothstep(px.x, -px.x, abs(p.x) - size.x - 0.12) * fits;
		base = mix(base, base * 1.25, sill * (1.0 - balcony));
		if (balcony > 0.5) {
			float rail = smoothstep(px.x, -px.x, abs(p.x) - size.x - 0.32) * fits;
			float slab = smoothstep(px.y, -px.y, abs(p.y + size.y + 0.06) - 0.08) * rail;
			float top = smoothstep(px.y, -px.y, abs(p.y + size.y - 0.95) - 0.025) * rail;
			float posts = smoothstep(0.012 + px.x, 0.012 - px.x, abs(fract(p.x / 0.13) - 0.5) * 0.13) * rail
				* step(-size.y, p.y) * step(p.y, -size.y + 0.95);
			posts = mix(posts, 0.20 * rail * step(-size.y, p.y) * step(p.y, -size.y + 0.95), clamp(px.x * 16.0, 0.0, 1.0));
			base = mix(base, vec3(0.03, 0.03, 0.032), max(posts, top) * 0.9);
			base = mix(base, base * 0.8, slab);
			float under = smoothstep(0.55, 0.0, -(p.y + size.y + 0.14)) * step(p.y + size.y + 0.14, 0.0) * rail;
			base *= 1.0 - under * 0.45;
		}
		// Degoters sota cada ampit.
		float stain = smoothstep(1.5, 0.0, -(p.y + size.y)) * step(p.y, -size.y) * smoothstep(size.x + 0.1, size.x - 0.2, abs(p.x));
		base *= 1.0 - stain * (0.10 + 0.35 * decay) * texture(decay_mask, UV * 0.125 + seed).a;
	}
	if (decay > 0.001) {
		vec4 a = texture(decay_mask, UV * 0.055 + seed * 3.1);
		vec4 b = texture(decay_mask, UV * 0.23 + seed * 5.7);
		base = mix(base, vec3(dot(base, vec3(0.3, 0.59, 0.11))) * vec3(1.0, 0.94, 0.84), 0.35 * decay);
		base *= mix(1.0, 0.42 + 0.80 * a.r, 0.8 * decay);
		base = mix(base, vec3(0.045, 0.040, 0.032), smoothstep(0.50, 0.78, b.a * 0.6 + a.a * 0.4) * 0.6 * decay);
		float peel = smoothstep(0.0, 0.03, a.r * 0.6 + b.g * 0.4 - 0.62);
		vec3 bare = has_under ? texture(under_tex, UV * under_scale).rgb * under_tint : base * 0.62;
		base = mix(base, bare * (0.6 + 0.5 * b.g), peel * 0.85 * decay);
		base = mix(base, vec3(0.075, 0.070, 0.045), smoothstep(2.6, 0.0, up) * (0.3 + 0.5 * b.g) * decay);
	}
	ALBEDO = clamp(base, vec3(0.0), vec3(1.0));
	ROUGHNESS = rough;
	SPECULAR = 0.35;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(n + tan_w * bump.x + vec3(0.0, bump.y, 0.0)), 0.0)).xyz);
}

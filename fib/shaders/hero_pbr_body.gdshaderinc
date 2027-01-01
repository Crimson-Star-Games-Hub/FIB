// PBR triplanar en espai món amb:
//  - albedo, normal (whiteout) i ORM (R=AO, G=rugositat, B=metall) en espai món
//  - màscares de vèrtex COLOR_0: R aresta, G brutícia baixa, B variació, A AO cuita
//  - segona capa de detall (normal_tex a escala gran i rotada) i macro-variació 3D
//  - offset i to per instància a partir de l'origen del model (sense paràmetres extra)
//  - desgast físic: escorrenties per gravetat, humitat baixa, rovell i vores amb soroll

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D metal_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
// Fusta: UV en metres al llarg de la veta i tangents fets per `WoodGrain`.
uniform bool grain_uv = false;
uniform bool use_orm = false;
uniform bool use_metal_tex = false;
// true: triplanar en espai món (mons estàtics). false: espai objecte, per a
// models que es mouen amb la càmera (armes en primera persona) i no han de
// nedar amb el moviment ni dependre de l'origen de la instància.
uniform bool triplanar_world_space = true;

uniform vec3 tint : source_color = vec3(1.0);
uniform float uv_scale = 0.5;
uniform float rough_base = 0.6;
uniform float rough_tex_mix = 0.75;
uniform float rough_gain = 1.0;
uniform float metallic_base = 0.0;
// Metall pintat: la pintura és dielèctrica i només les vores són metall.
uniform bool painted = false;
// Xapa escrostonada: el tint només va on la textura diu que hi ha metall.
uniform float peeling = 0.0;
uniform float normal_strength = 1.0;
uniform float normal_mix = 1.0;
uniform float orm_ao = 0.8;

uniform float edge_strength = 0.85;
uniform vec3 edge_color : source_color = vec3(0.8, 0.65, 0.35);
uniform float edge_metallic = 0.0;
uniform float edge_roughness = 0.25;

uniform vec3 grime_color : source_color = vec3(0.05, 0.045, 0.035);
uniform float grime_amount = 0.55;
uniform float variation_amount = 0.16;

// Segona capa de detall (micro-superfície) i macro-variació.
uniform float detail_scale = 4.3;
uniform float detail_mix = 0.32;
uniform float detail_normal = 0.38;
uniform float macro_variation = 0.16;
uniform float macro_scale = 0.23;
uniform float instance_variation = 1.0;

// Vent suau per vèrtex (Fase D): cortines penjades i vegetació arrelada.
// 0 = cap, 1 = penjat (pes cap avall, -Y), 2 = arrelat (creix cap amunt, +Y),
// 3 = teles del camp, 4 = bandera onejant ancorada al pal (eix local +X),
// 5 = tela penjada en repòs (interior sense vent, ancorada per dalt a Y).
uniform float sway_strength = 0.0;
// Fracció de la distància que la superfície s'acosta a la càmera perquè no
// parpellegi amb una altra al mateix pla (SurfaceLift). A la pantalla no es mou.
uniform float surface_lift = 0.0;
uniform float sway_speed = 1.6;
uniform int sway_mode = 0;
uniform float sway_length = 3.8;
uniform float sway_flutter = 0.3;
uniform float sway_anchor_y = 0.0;

// Desgast físic: escorrenties verticals, humitat baixa i rovell.
uniform float streak_strength = 0.5;
// Escorrenties de soroll i no de la textura: sobre un arrebossat, la rugositat
// del totxo de sota hi dibuixaria els junts com si fossin taulons.
uniform bool streak_noise = false;
uniform vec3 streak_color : source_color = vec3(0.055, 0.05, 0.04);
uniform float low_damp_height = 0.85;
uniform float low_damp = 0.3;
// Clima compartit: `SkyWeather` escriu aquí la humitat de pluja/bassals (0..1)
// perquè tots els materials hero quedin mullats i més lluents durant la pluja.
uniform float weather_wetness : hint_range(0.0, 1.0) = 0.0;
uniform float rust_strength = 0.4;
uniform vec3 rust_color : source_color = vec3(0.24, 0.10, 0.04);

// Oclusió ambiental cuita al vèrtex (canal alfa de COLOR_0) + AO de l'ORM.
uniform float ao_strength = 0.85;
uniform float ao_cavity_dark = 0.35;

// Segona capa per màscara: guix que ha caigut i ensenya el maó, o restes de guix
// sobre un mur de maó. `layer_amount` és la part de paret que cobreix.
uniform sampler2D layer_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D layer_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float layer_amount = 0.0;
uniform vec3 layer_tint : source_color = vec3(1.0);
uniform float layer_scale = 0.5;
uniform float layer_roughness = 0.9;
// 1 = la capa sobresurt (guix sobre maó), -1 = queda enfonsada (maó sota guix).
uniform float layer_raise = 1.0;

// Abandonament (`CityMaterialLibrary.decay`): un segle i mig de pluja, sutge, pintura
// que salta, esquerdes i molsa. 0 = el material de sempre, sense cap cost.
uniform float decay = 0.0;
uniform float decay_moss = 0.5;
uniform float decay_ground = 0.0;
// Taques, gra, esquerdes i regalims (`paint_desgast.py`). Una textura i no soroll calculat:
// la quadrícula del soroll es veia de prop com si fossin ombres pixelades.
uniform sampler2D decay_mask : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
// Què hi ha sota la pintura o l'arrebossat; alfa 0 = pedra o maó, que només s'enfosqueix.
uniform vec4 decay_under : source_color = vec4(0.0);

uniform float clearcoat_strength = 0.0;
uniform float clearcoat_roughness_v = 0.15;

varying vec3 world_pos;
varying vec3 world_normal;
varying vec3 wear_col;
varying float ao_baked;
varying vec3 inst_offset;
varying float inst_seed;
varying vec4 grain_dir;

float _hash31(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

vec3 _hash33(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.xxy + p.yxx) * p.zyx);
}

float _vnoise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float n000 = _hash31(i);
	float n100 = _hash31(i + vec3(1.0, 0.0, 0.0));
	float n010 = _hash31(i + vec3(0.0, 1.0, 0.0));
	float n110 = _hash31(i + vec3(1.0, 1.0, 0.0));
	float n001 = _hash31(i + vec3(0.0, 0.0, 1.0));
	float n101 = _hash31(i + vec3(1.0, 0.0, 1.0));
	float n011 = _hash31(i + vec3(0.0, 1.0, 1.0));
	float n111 = _hash31(i + vec3(1.0, 1.0, 1.0));
	return mix(
		mix(mix(n000, n100, f.x), mix(n010, n110, f.x), f.y),
		mix(mix(n001, n101, f.x), mix(n011, n111, f.x), f.y),
		f.z);
}

// Triplanar que només llegeix les projeccions que hi pesen. Les parets i els
// terres estan alineats amb els eixos: passen de tres mostres a una. Els
// gradients són explícits perquè les lectures queden dins de condicionals.
vec3 _tri(sampler2D tex, vec3 p, vec3 dx, vec3 dy, vec3 w) {
	vec3 c = vec3(0.0);
	if (w.x > 0.0) {
		c += textureGrad(tex, p.zy, dx.zy, dy.zy).rgb * w.x;
	}
	if (w.y > 0.0) {
		c += textureGrad(tex, p.xz, dx.xz, dy.xz).rgb * w.y;
	}
	if (w.z > 0.0) {
		c += textureGrad(tex, p.xy, dx.xy, dy.xy).rgb * w.z;
	}
	return c;
}

void vertex() {
	if (sway_strength > 0.0001) {
		vec3 sway_origin = MODEL_MATRIX[3].xyz;
		float weight = 0.0;
		vec3 camp_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		if (sway_mode == 1) {
			weight = clamp(-VERTEX.y / 1.35, 0.0, 1.25);
		} else if (sway_mode == 2) {
			weight = clamp(VERTEX.y / 0.45, 0.0, 1.3);
		} else if (sway_mode == 3) {
			// Teles del camp (tendes, cobertes, draps): oneig suau de la part
			// alta i ondulació espacial perquè lots fusionats onegin desiguals.
			weight = clamp((camp_wp.y - 0.25) / 2.35, 0.22, 1.15);
		} else if (sway_mode == 4) {
			// Bandera: el pes creix des del pal (x = 0) fins al vol.
			weight = clamp(VERTEX.x / max(sway_length, 0.01), 0.0, 1.0);
		} else if (sway_mode == 5) {
			// Drap penjat en repòs: el pes creix des de la vora superior
			// (sway_anchor_y) fins al baix del drap.
			weight = clamp((sway_anchor_y - VERTEX.y) / max(sway_length, 0.01), 0.0, 1.0);
		}
		float wc = min(weight, 1.0);
		weight = wc * wc * (3.0 - 2.0 * wc) + max(weight - 1.0, 0.0) * 0.35;
		float sway_phase = sway_origin.x * 0.71 + sway_origin.z * 0.53 + sway_origin.y * 0.37;
		float sway_t = TIME * sway_speed + sway_phase;
		if (sway_mode == 3) {
			// Teles del camp: el camp d'oneig depèn només de la posició de món.
			// No s'hi pot barrejar `sway_phase` (l'origen del lot): el
			// `StaticBatcher` separa cada material en un node diferent i els
			// pegats cosits a la lona agafarien una fase pròpia i s'enfonsarien
			// per sota la coberta.
			float camp_ph = camp_wp.x * 0.55 + camp_wp.z * 0.47 + camp_wp.y * 0.38;
			float camp_t = TIME * sway_speed + camp_ph;
			float billow = sin(camp_t) + 0.45 * sin(camp_t * 2.13 + camp_wp.x * 1.7 + camp_wp.z * 0.9);
			float ripple = cos(camp_t * 0.87 + 1.2 + camp_wp.z * 2.3 + camp_wp.y * 2.1)
				+ 0.35 * sin(camp_t * 1.9 + camp_wp.x * 2.4);
			float lift = sin(camp_t * 1.35 + camp_wp.x * 1.8 + camp_wp.z * 1.1);
			VERTEX.x += billow * sway_strength * weight;
			VERTEX.z += ripple * sway_strength * 0.85 * weight;
			VERTEX.y += lift * sway_strength * 0.35 * weight;
		} else if (sway_mode == 4) {
			// Bandera: ones viatgeres del pal al vol, amb billowing a Z local,
			// arrissament vertical i escurçament lleuger quan el drap s'infla.
			float along = max(VERTEX.x, 0.0);
			float flag_t = TIME * sway_speed;
			float ph_a = flag_t * 2.35 - along * 3.8 + VERTEX.y * 0.55;
			float ph_b = flag_t * 5.1 - along * 6.4 + VERTEX.y * 1.35 + 1.3;
			float ph_c = flag_t * 1.15 - along * 2.1 + 0.7;
			float wave = sin(ph_a) * 0.68 + sin(ph_b) * 0.32;
			float amp = sway_strength * weight;
			VERTEX.z += (wave + sin(ph_c) * 0.22) * amp;
			VERTEX.y += (cos(ph_a) * 0.18 + sin(ph_c) * 0.12) * amp * sway_flutter;
			VERTEX.x -= abs(wave) * amp * 0.18 * weight;
			// Normal coherent amb el pendent de l'ona perquè la llum marqui els plecs.
			float d_dx = (-cos(ph_a) * 3.8 * 0.68 - cos(ph_b) * 6.4 * 0.32) * amp;
			float d_dy = (cos(ph_a) * 0.55 * 0.68 + cos(ph_b) * 1.35 * 0.32) * amp;
			float side = sign(NORMAL.z);
			if (abs(side) < 0.5) {
				side = 1.0;
			}
			NORMAL = normalize(vec3(-d_dx * side, -d_dy * side, NORMAL.z));
		} else if (sway_mode == 5) {
			// Tela quieta en un interior sense vent: bateg molt suau i lent
			// de les vores baixes, sense ones viatgeres ni inflat de bandera.
			float amp = sway_strength * weight;
			float ripple = sin(sway_t + VERTEX.y * 2.1 + VERTEX.x * 3.0);
			float crease = sin(sway_t * 1.63 + VERTEX.y * 4.6 + VERTEX.x * 1.4);
			VERTEX.z += (ripple * 0.62 + crease * sway_flutter) * amp;
			VERTEX.x += sin(sway_t * 0.77 + VERTEX.y * 1.7 + VERTEX.x * 2.6) * amp * 0.35;
		} else {
			float sway_x = sin(sway_t) + 0.42 * sin(sway_t * 2.17 + 1.3);
			float sway_z = cos(sway_t * 0.83 + 0.4) + 0.35 * sin(sway_t * 1.73 + 0.9);
			VERTEX.x += sway_x * sway_strength * weight;
			if (sway_mode == 1) {
				// Cortines penjades a la paret: només s'onegen cap endins (+Z
				// local, la normal de la paret); així no s'incrusten al mur.
				VERTEX.z += (sway_z * 0.5 + 0.5) * sway_strength * 0.7 * weight;
			} else {
				VERTEX.z += sway_z * sway_strength * 0.7 * weight;
			}
		}
	}
	wear_col = COLOR.rgb;
	// Malla sense màscara de desgast (peces fetes per codi): Godot hi posa blanc,
	// que voldria dir "tot aresta i tot brutícia". Es fa servir un valor neutre.
	if (min(COLOR.r, min(COLOR.g, COLOR.b)) > 0.995) {
		wear_col = vec3(0.0, 0.25, 0.5);
	}
	ao_baked = COLOR.a;
	if (layer_amount > 0.0) {
		// Els murs grans només tenen vèrtexs a les cantonades: la màscara cuita hi
		// diu "aresta" i "racó fosc" a tota la paret. S'hi deixa només un indici.
		wear_col = vec3(wear_col.r * 0.12, wear_col.g * 0.45, wear_col.b);
		ao_baked = mix(0.72, 1.0, ao_baked);
	}
	if (grain_uv) {
		grain_dir = vec4(mat3(MODEL_MATRIX) * TANGENT, dot(cross(NORMAL, TANGENT), BINORMAL));
	}
	if (triplanar_world_space) {
		world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		world_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
		// Origen de la instància -> desplaçament i to pseudoaleatoris. Les
		// peces fusionades per StaticBatcher comparteixen origen, però la
		// variació espacial (macro) i les màscares de vèrtex ja les diferencien.
		vec3 origin = MODEL_MATRIX[3].xyz;
		vec3 h = _hash33(origin * 0.713 + vec3(3.17, 1.91, 5.43));
		inst_offset = h * vec3(5.3, 2.7, 4.1) * instance_variation;
		inst_seed = h.x;
	} else {
		// Espai objecte estable (viewmodels): res d'origen de món ni d'offset.
		world_pos = VERTEX;
		world_normal = normalize(NORMAL);
		inst_offset = vec3(0.0);
		inst_seed = 0.37;
	}
	if (surface_lift > 0.0) {
		// Càmera en espai local, sense invertir la matriu (eixos perpendiculars).
		vec3 to_camera = CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz;
		vec3 camera_local = vec3(
			dot(MODEL_MATRIX[0].xyz, to_camera) / dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz),
			dot(MODEL_MATRIX[1].xyz, to_camera) / dot(MODEL_MATRIX[1].xyz, MODEL_MATRIX[1].xyz),
			dot(MODEL_MATRIX[2].xyz, to_camera) / dot(MODEL_MATRIX[2].xyz, MODEL_MATRIX[2].xyz));
		VERTEX += (camera_local - VERTEX) * surface_lift;
	}
}

void fragment() {
	vec3 wn = normalize(world_normal);
	vec3 bw = pow(abs(wn), vec3(4.0));
	bw = max(bw - 0.04 * (bw.x + bw.y + bw.z), vec3(0.0));
	bw /= max(bw.x + bw.y + bw.z, 0.0001);
	vec3 p = (world_pos + inst_offset) * uv_scale;
	if (grain_uv) {
		// Una sola projecció, la de la peça.
		bw = vec3(0.0, 0.0, 1.0);
		p = vec3(UV * uv_scale, 0.0);
	}
	vec3 pdx = dFdx(p);
	vec3 pdy = dFdy(p);

	// Albedo triplanar.
	vec3 albedo_tex_rgb = _tri(albedo_tex, p, pdx, pdy, bw);

	// ORM empaquetat (R=AO, G=rugositat, B=metall) o camí llegat.
	float tex_ao = 1.0;
	float rgh;
	float mtl_raw = 1.0;
	if (use_orm) {
		vec3 orm = _tri(orm_tex, p, pdx, pdy, bw);
		tex_ao = orm.r;
		rgh = orm.g;
		mtl_raw = orm.b;
	} else {
		rgh = _tri(rough_tex, p, pdx, pdy, bw).r;
		if (use_metal_tex) {
			mtl_raw = _tri(metal_tex, p, pdx, pdy, bw).r;
		}
	}

	// Normal triplanar amb Whiteout blend.
	vec3 nx = vec3(0.0);
	vec3 ny = vec3(0.0);
	vec3 nz = vec3(0.0);
	if (bw.x > 0.0) {
		nx = textureGrad(normal_tex, p.zy, pdx.zy, pdy.zy).xyz * 2.0 - 1.0;
		nx = vec3(nx.xy + wn.zy, abs(nx.z) * wn.x);
	}
	if (bw.y > 0.0) {
		ny = textureGrad(normal_tex, p.xz, pdx.xz, pdy.xz).xyz * 2.0 - 1.0;
		ny = vec3(ny.xy + wn.xz, abs(ny.z) * wn.y);
	}
	if (bw.z > 0.0 && !grain_uv) {
		nz = textureGrad(normal_tex, p.xy, pdx.xy, pdy.xy).xyz * 2.0 - 1.0;
		nz = vec3(nz.xy + wn.xy, abs(nz.z) * wn.z);
	}
	vec3 base_n = normalize(nx.zyx * bw.x + ny.xzy * bw.y + nz.xyz * bw.z);
	vec3 grain_t = vec3(0.0);
	vec3 grain_b = vec3(0.0);
	if (grain_uv) {
		grain_t = normalize(grain_dir.xyz - wn * dot(wn, grain_dir.xyz));
		grain_b = cross(wn, grain_t) * sign(grain_dir.w);
		vec3 gn = textureGrad(normal_tex, p.xy, pdx.xy, pdy.xy).xyz * 2.0 - 1.0;
		base_n = normalize(grain_t * gn.x + grain_b * gn.y + wn * max(gn.z, 0.1));
	}
	vec3 wn_pert = normalize(mix(wn, base_n, clamp(normal_strength * normal_mix, 0.0, 1.5)));

	// Projecció dominant per a les capes barates (detall, macro, escorrenties).
	vec3 ad = abs(wn);
	bool y_dom = (ad.y >= ad.x && ad.y >= ad.z);
	vec2 uv_dom = y_dom ? world_pos.xz : (ad.x > ad.z ? world_pos.zy : world_pos.xy);

	// Segona capa de detall: normal_tex rotada 37° i a escala gran, desplaçada
	// per instància. Una sola mostra extra.
	const mat2 DET_ROT = mat2(vec2(0.7986, -0.6018), vec2(0.6018, 0.7986));
	vec2 duv = (DET_ROT * uv_dom) * detail_scale + inst_offset.xz * 0.71 + inst_offset.yy * 0.33;
	if (grain_uv) {
		duv = UV * detail_scale;
	}
#ifdef HERO_SIMPLE
	vec3 dn = vec3(0.0, 0.0, 1.0);
#else
	vec3 dn = texture(normal_tex, duv).xyz * 2.0 - 1.0;
#endif
	vec3 det_w;
	if (grain_uv) {
		det_w = grain_t * dn.x + grain_b * dn.y;
	} else if (y_dom) {
		det_w = vec3(dn.x, 0.0, dn.y);
	} else if (ad.x > ad.z) {
		det_w = vec3(0.0, dn.y, dn.x);
	} else {
		det_w = vec3(dn.x, dn.y, 0.0);
	}
	wn_pert = normalize(wn_pert + det_w * detail_normal * 0.4);
	float detail_noise = clamp(0.5 + 0.5 * (dn.x * 0.55 + dn.y * 0.35 + dn.z * 0.25), 0.0, 1.0);

	// Macro-variació espacial 3D (trenca la repetició a escala de metres).
	float macro = _vnoise(world_pos * macro_scale + inst_offset * 0.21);
#ifdef HERO_SIMPLE
	macro = macro * 0.65 + 0.175;
#else
	macro = macro * 0.65 + _vnoise(world_pos * (macro_scale * 2.7) + vec3(11.3, 4.7, 8.1)) * 0.35;
#endif
	float inst_tone = 0.90 + 0.20 * inst_seed;

	// Màscares de vèrtex + AO cuit + AO de textura.
	float edge = clamp(wear_col.r * edge_strength * (0.55 + 0.9 * detail_noise), 0.0, 1.0);
	edge = smoothstep(0.08, 0.92, edge);
	float grime = clamp(wear_col.g * grime_amount, 0.0, 1.0);
	float var = wear_col.b;

	// Escorrenties per gravetat: mostres allargades en vertical sobre l'ORM.
	float wall = 1.0 - smoothstep(0.35, 0.80, abs(wn.y));
	float horiz = (ad.x > ad.z ? world_pos.z + inst_offset.z : world_pos.x + inst_offset.x) * uv_scale;
	vec2 suv = vec2(horiz * 0.75 + inst_offset.x * 0.13, (world_pos.y + inst_offset.y * 0.03) * 0.055);
	vec2 sdx = dFdx(suv);
	vec2 sdy = dFdy(suv);
	float streak = 0.0;
	// Els terres i sostres no tenen escorrenties: s'estalvien les dues mostres.
	if (wall * streak_strength > 0.001) {
#ifdef HERO_SIMPLE
		// La rugositat ja llegida fa de mitjana de les dues mostres.
		float sn_a = rgh;
		float sn_b = rgh;
#else
		const vec2 S2 = vec2(2.1, 0.65);
		vec2 suv_b = suv * S2 + vec2(0.37, 0.61);
		float sn_a = use_orm ? textureGrad(orm_tex, suv, sdx, sdy).g
			: textureGrad(rough_tex, suv, sdx, sdy).r;
		float sn_b = use_orm ? textureGrad(orm_tex, suv_b, sdx * S2, sdy * S2).g
			: textureGrad(rough_tex, suv_b, sdx * S2, sdy * S2).r;
#endif
		if (streak_noise) {
			sn_a = _vnoise(vec3(horiz * 4.3, world_pos.y * 0.31, 3.0));
			sn_b = _vnoise(vec3(horiz * 15.0 + world_pos.y * 0.4, world_pos.y * 0.55, 8.0));
		}
		float sn_c = _vnoise(vec3(horiz * 2.1, world_pos.y * 0.16, inst_seed * 7.0));
		streak = smoothstep(0.50, 0.80, sn_a * 0.55 + sn_b * 0.30 + sn_c * 0.15 + grime * 0.16 + edge * 0.10);
		streak *= wall * streak_strength * (0.45 + 0.55 * max(grime, wear_col.g));
	}

	// Segona capa (guix-maó): taques grans amb la vora trencada pel relleu.
	float layer = 0.0;
	float layer_rim = 0.0;
	vec3 layer_rgb = vec3(0.0);
	if (layer_amount * wall > 0.001) {
		float field = _vnoise(world_pos * 0.62 + vec3(7.1, 2.3, 5.9)) * 0.60
			+ _vnoise(world_pos * 2.3 + vec3(1.7, 9.2, 3.3)) * 0.27
			+ _vnoise(world_pos * 9.0) * 0.13 + (rgh - 0.6) * 0.10;
		// El camp es concentra al voltant de 0,5: es passa a cobertura real.
		float limit = 0.5 + (0.5 - layer_amount) * 0.62;
		float soft = 0.006 + fwidth(field);
		layer = smoothstep(limit - soft, limit + soft, field) * wall;
		float inside = layer_raise > 0.0 ? limit - field : field - limit;
		layer_rim = (1.0 - smoothstep(0.0, 0.035, inside)) * step(-soft, inside) * wall;
		if (layer > 0.0) {
			vec2 luv = (ad.x > ad.z ? world_pos.zy : world_pos.xy) * layer_scale;
			vec2 ldx = dFdx(uv_dom) * layer_scale;
			vec2 ldy = dFdy(uv_dom) * layer_scale;
			tex_ao = mix(tex_ao, 1.0, layer);
			layer_rgb = textureGrad(layer_albedo, luv, ldx, ldy).rgb * layer_tint;
			vec3 ln = textureGrad(layer_normal, luv, ldx, ldy).xyz * 2.0 - 1.0;
			vec3 layer_n = ad.x > ad.z ? vec3(0.0, ln.y, ln.x) : vec3(ln.x, ln.y, 0.0);
			wn_pert = normalize(mix(wn_pert, wn + layer_n * 0.8, layer));
		}
	}

	float ao_c = clamp(mix(1.0, ao_baked, ao_strength) * mix(1.0, tex_ao, orm_ao), 0.0, 1.0);

	// Humitat baixa: taques a prop del nivell del terra (y del món) amb un
	// llindar de soroll perquè no sigui una banda uniforme.
	float low = 1.0 - smoothstep(0.02, low_damp_height, world_pos.y);
#ifdef HERO_SIMPLE
	float low_noise = macro;
#else
	float low_noise = _vnoise(vec3(world_pos.x * 0.7, world_pos.y * 1.4, world_pos.z * 0.7) + inst_offset);
#endif
	low = clamp(low * smoothstep(0.35, 0.75, low_noise) * 1.6, 0.0, 1.0) * low_damp;
	float wet = clamp(low + streak * 0.5 + weather_wetness * (0.55 + 0.45 * low_noise), 0.0, 1.0);

	// Rovell sobre els metalls (i vores) segons brutícia, escorrenties i detall.
	float metal_mask = step(0.25, metallic_base);
	float rust = clamp((grime * 0.5 + streak * 1.4 + edge * 0.45 + (detail_noise - 0.5) * 0.45)
		* rust_strength * metal_mask, 0.0, 1.0);
	rust = smoothstep(0.16, 0.62, rust);

	// Composició de l'albedo.
	vec3 base = albedo_tex_rgb * tint;
	base = mix(base, albedo_tex_rgb * 0.55, (1.0 - smoothstep(0.25, 0.75, mtl_raw)) * peeling);
	base = mix(base, layer_rgb, layer);
	base *= 1.0 - layer_rim * 0.5;
	base *= mix(1.0 - variation_amount, 1.0 + variation_amount, var);
	base *= inst_tone * mix(1.0 - macro_variation, 1.0 + macro_variation, macro);
	base *= mix(1.0 - detail_mix * 0.4, 1.0 + detail_mix * 0.4, detail_noise);
	base = mix(base, grime_color * (0.75 + 0.5 * dot(base, vec3(0.33))), grime * 0.72);
	base = mix(base, streak_color, clamp(streak, 0.0, 0.85));
	base = mix(base, rust_color, rust);
	base = mix(base, edge_color, edge * 0.82);
	base *= mix(1.0, 0.68, wet);
	float decay_dust = 0.0;
	if (decay > 0.001) {
		// Dues mides de taca sobre la projecció dominant. El gradient surt de la posició:
		// a les arestes, on canvia la projecció, no hi queda cap línia borrosa.
		vec3 wdx = dFdx(world_pos);
		vec3 wdy = dFdy(world_pos);
		vec2 ddx = y_dom ? wdx.xz : (ad.x > ad.z ? wdx.zy : wdx.xy);
		vec2 ddy = y_dom ? wdy.xz : (ad.x > ad.z ? wdy.zy : wdy.xy);
		// Parets paral·leles a prop l'una de l'altra no poden tenir la mateixa taca.
		float d_side = y_dom ? floor(world_pos.y * 0.3) : floor((ad.x > ad.z ? world_pos.x : world_pos.z) * 0.5);
		vec2 d_off = fract(vec2(d_side * 0.317, d_side * 0.171));
		vec2 d_uv = uv_dom * 0.055 + d_off;
		vec4 d_a = textureGrad(decay_mask, d_uv, ddx * 0.055, ddy * 0.055);
		vec4 d_b = textureGrad(decay_mask, DET_ROT * uv_dom * 0.23 + d_off.yx, DET_ROT * ddx * 0.23, DET_ROT * ddy * 0.23);
		float d_mid = d_b.g;
#ifdef HERO_SIMPLE
		float d_far = d_a.r;
		float d_big = d_a.r;
		float d_fine = d_mid;
#else
		float d_far = textureGrad(decay_mask, DET_ROT * uv_dom * 0.017, DET_ROT * ddx * 0.017, DET_ROT * ddy * 0.017).r;
		float d_big = clamp(0.5 + (d_a.r - 0.5) * 0.8 + (d_far - 0.5) * 0.6, 0.0, 1.0);
		float d_fine = textureGrad(decay_mask, uv_dom * 0.91, ddx * 0.91, ddy * 0.91).g;
#endif
		// La brutícia s'asseu als junts i als forats del mateix material: vora nítida.
		float d_low = clamp((0.30 - dot(albedo_tex_rgb, vec3(0.33))) * 0.35, -0.10, 0.05) + (1.0 - tex_ao) * 0.30 - 0.05;
		float d_up = smoothstep(0.55, 0.85, wn.y);
		// Color apagat i sutge a taques grans.
		base = mix(base, vec3(dot(base, vec3(0.30, 0.59, 0.11))) * vec3(1.0, 0.94, 0.84), 0.42 * decay);
		base *= mix(1.0, 0.34 + 0.78 * d_big, 0.85 * decay);
		if (wall > 0.01) {
			// Arrebossat o pintura que ha saltat.
			float d_peel = d_big * 0.52 + d_mid * 0.33 + d_fine * 0.15;
			d_peel = smoothstep(0.0, 0.03, d_peel + d_low * 0.4 - (0.69 - 0.09 * decay)) * wall;
			base = mix(base, mix(base * 0.5, decay_under.rgb, decay_under.a) * (0.6 + 0.8 * d_fine), d_peel * 0.85 * min(decay, 1.0));
			// Regalims de dalt a baix.
			float d_rain = textureGrad(decay_mask, uv_dom * 0.125 + d_off, ddx * 0.125, ddy * 0.125).a * 0.8 + d_big * 0.2;
			// Només allà on l'aigua baixa: tota la paret ratllada semblaria fusta.
			d_rain = smoothstep(0.46, 0.74, d_rain) * smoothstep(0.50, 0.68, d_far * 0.65 + d_mid * 0.35) * wall;
			base = mix(base, vec3(0.045, 0.040, 0.032), d_rain * 0.74 * decay);
			// Peu de paret: fang esquitxat, humitat i molsa.
			float d_foot = 1.0 - smoothstep(0.05, 0.7 + 2.6 * d_big, world_pos.y - decay_ground);
			d_foot *= wall * (0.55 + 0.45 * d_mid);
			vec3 d_soil = mix(vec3(0.085, 0.070, 0.050), vec3(0.060, 0.085, 0.030), smoothstep(0.42, 0.62, d_mid) * decay_moss);
			base = mix(base, d_soil * (0.6 + 0.8 * d_fine), clamp(d_foot * decay, 0.0, 0.88));
			decay_dust = max(d_rain * 0.5, d_foot);
		}
		// Esquerdes: poques i fines, només on la taca gran és alta.
		float d_crack = max(d_a.b * smoothstep(0.40, 0.58, d_big), d_b.b * smoothstep(0.58, 0.72, d_big) * 0.7);
		base *= 1.0 - d_crack * 0.6 * min(decay, 1.0);
		if (d_up > 0.01) {
			// Terra: pols, fang sec i molsa que tapen el paviment a clapes.
			float d_dirt = smoothstep(0.40, 0.66, d_big * 0.50 + d_mid * 0.35 + d_fine * 0.15 + d_low);
			vec3 d_earth = mix(vec3(0.150, 0.120, 0.085), vec3(0.075, 0.090, 0.035), smoothstep(0.55, 0.72, d_mid) * decay_moss);
			d_earth *= (0.55 + 0.9 * d_fine) * (0.8 + 0.5 * detail_noise * tex_ao);
			base = mix(base, d_earth, d_dirt * d_up * 0.80 * decay);
			decay_dust = max(decay_dust, d_dirt * d_up);
		}
	}
	// Cavitats: enfosqueix l'albedo (es nota fins i tot amb SSAO desactivat).
	base *= mix(1.0 - ao_cavity_dark, 1.0, ao_c);

	float rough = mix(rough_base, rgh * rough_gain, rough_tex_mix);
	rough = mix(rough, layer_roughness, layer);
	rough += grime * 0.20;
	rough = mix(rough, edge_roughness, edge);
	rough = mix(rough, min(1.0, rough + 0.12), 1.0 - ao_c);
	rough = mix(rough, 0.90, rust);
	rough = mix(rough, 0.96, decay_dust * min(decay, 1.0) * 0.85);
	rough = mix(rough, rough * 0.42, wet * 0.8);

	float metal = metallic_base;
	if (metallic_base > 0.001) {
		metal = metallic_base * mix(1.0, mtl_raw, use_orm ? 0.85 : 0.55);
	}
	if (painted) {
		metal = 0.0;
	}
	metal = mix(metal, edge_metallic, edge);
	metal = mix(metal, 0.08, rust);

	ALBEDO = clamp(base, vec3(0.0), vec3(1.0));
	ROUGHNESS = clamp(rough, 0.03, 1.0);
	METALLIC = clamp(metal, 0.0, 1.0);
	SPECULAR = 0.5;
	AO = ao_c;
#ifndef HERO_SIMPLE
	CLEARCOAT = clearcoat_strength * (1.0 - clamp(rust + wet, 0.0, 1.0) * 0.6);
	CLEARCOAT_ROUGHNESS = clearcoat_roughness_v;
#endif
	vec3 view_n = triplanar_world_space
		? (VIEW_MATRIX * vec4(wn_pert, 0.0)).xyz
		: (VIEW_MATRIX * MODEL_MATRIX * vec4(wn_pert, 0.0)).xyz;
	NORMAL = normalize(view_n);
}

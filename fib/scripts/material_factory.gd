class_name MaterialFactory
extends RefCounted
## Fàbrica de materials PBR amb textures procedurals per donar realisme
## (relleu, variació de color i rugositat) en lloc de colors plans.
##
## Totes les textures es generen en temps d'execució amb FastNoiseLite, de
## manera que no calen fitxers d'asset externs. Les textures són asíncrones:
## es veuen planes el primer frame i es refinen quan estan llestes.

const TEX_SIZE := 256

## Les textures de soroll són cares de generar (256×256, seamless). Molts
## materials repeteixen exactament els mateixos paràmetres (per exemple, cada
## objecte recollible del mateix tipus), així que es comparteixen.
const PORE_SEED := 4177
const PORE_FREQUENCY := 0.09
const GRIME_SEED := 7731
const GRIME_FREQUENCY := 0.012

static var _noise_cache: Dictionary = {}


static func _gradient(low: float, high: float) -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 1.0])
	g.colors = PackedColorArray([Color(low, low, low, 1.0), Color(high, high, high, 1.0)])
	return g


static func _noise_tex(seed: int, freq: float, octaves: int, as_normal := false, seamless := true, ramp_low := 0.85, ramp_high := 1.15) -> NoiseTexture2D:
	var key := "%d|%.6f|%d|%s|%s|%.4f|%.4f" % [
		seed, freq, octaves, as_normal, seamless, ramp_low, ramp_high
	]
	# Referència feble: la textura es comparteix mentre algun material la faci
	# servir, però es pot alliberar en canviar d'escena.
	var cached_ref: WeakRef = _noise_cache.get(key)
	if cached_ref != null:
		var cached := cached_ref.get_ref() as NoiseTexture2D
		if cached != null:
			return cached
	var n := FastNoiseLite.new()
	n.seed = seed
	n.frequency = freq
	n.fractal_octaves = octaves
	n.fractal_lacunarity = 2.0
	n.fractal_gain = 0.5
	var t := NoiseTexture2D.new()
	t.width = TEX_SIZE
	t.height = TEX_SIZE
	t.seamless = seamless
	t.noise = n
	t.color_ramp = _gradient(ramp_low, ramp_high)
	if as_normal:
		t.as_normal_map = true
		t.bump_strength = 2.0
	_noise_cache[key] = weakref(t)
	return t


## Relleu fi de porus (cel·les) per a la pell; compartit per tots els personatges.
static func pore_normal() -> NoiseTexture2D:
	var tex := _noise_tex(PORE_SEED, PORE_FREQUENCY, 1, true)
	var noise := tex.noise as FastNoiseLite
	if noise.noise_type != FastNoiseLite.TYPE_CELLULAR:
		noise.noise_type = FastNoiseLite.TYPE_CELLULAR
		tex.generate_mipmaps = true
	return tex


## Taques irregulars sense costura (0 = net, 1 = brut) per al desgast de la roba
## i l'equipament dels personatges.
static func grime_noise() -> NoiseTexture2D:
	return _noise_tex(GRIME_SEED, GRIME_FREQUENCY, 5, false, true, 0.0, 1.0)


## Material PBR bàsic amb textures procedurals (albedo noise, normal, roughness).
static func make_material(
	base_color: Color,
	roughness: float = 0.7,
	metallic: float = 0.0,
	normal_strength: float = 1.0,
	texture_scale: float = 2.0,
	seed: int = 0,
) -> StandardMaterial3D:
	var m := _make_base(base_color, roughness, metallic, normal_strength, texture_scale, seed)
	SurfaceLift.apply_next(m, SurfaceLift.Family.METAL if metallic > 0.5 else SurfaceLift.Family.BASE)
	return m


static func _make_base(
	base_color: Color, roughness: float, metallic: float,
	normal_strength: float, texture_scale: float, seed: int,
) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = base_color
	m.roughness = 1.0
	m.metallic = metallic
	m.uv1_scale = Vector3(texture_scale, texture_scale, texture_scale)
	m.uv1_triplanar = true
	m.uv1_triplanar_sharpness = 1.0

	# Albedo: soroll suau per trencar la uniformitat.
	var albedo_noise := _noise_tex(seed + 1, 0.02, 3, false, true, 0.82, 1.18)
	m.albedo_texture = albedo_noise

	# Normal map procedural.
	var normal_noise := _noise_tex(seed + 2, 0.035, 4, true, true, 0.5, 1.5)
	m.normal_enabled = true
	m.normal_texture = normal_noise
	m.normal_scale = normal_strength

	# Roughness texture (canal vermell) centrada al voltant del valor objectiu.
	var r_low := clampf(roughness - 0.18, 0.0, 1.0)
	var r_high := clampf(roughness + 0.18, 0.0, 1.0)
	var rough_noise := _noise_tex(seed + 3, 0.025, 3, false, true, r_low, r_high)
	m.roughness_texture = rough_noise
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED

	if metallic > 0.5:
		var metal_noise := _noise_tex(seed + 4, 0.018, 3, false, true, 0.7, 1.0)
		m.metallic_texture = metal_noise
		m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED

	return m


## Material de marbre: base fosca amb venes clares, brillant, normal suau.
static func make_marble(base: Color, vein: Color, seed: int = 10) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color.WHITE
	m.roughness = 1.0
	m.metallic = 0.08
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	m.uv1_scale = Vector3(1.5, 1.5, 1.5)
	m.uv1_triplanar = true
	m.uv1_triplanar_sharpness = 1.0

	# Albedo amb venes de color (rampa de dos colors).
	var n := FastNoiseLite.new()
	n.seed = seed
	n.frequency = 0.015
	n.fractal_octaves = 5
	n.fractal_lacunarity = 2.2
	n.fractal_gain = 0.55
	var albedo_tex := NoiseTexture2D.new()
	albedo_tex.width = TEX_SIZE
	albedo_tex.height = TEX_SIZE
	albedo_tex.seamless = true
	albedo_tex.noise = n
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	grad.colors = PackedColorArray([base, base, vein])
	albedo_tex.color_ramp = grad
	m.albedo_texture = albedo_tex

	# Normal suau.
	var normal_tex := _noise_tex(seed + 2, 0.04, 3, true, true, 0.5, 1.5)
	m.normal_enabled = true
	m.normal_texture = normal_tex
	m.normal_scale = 0.35

	# Roughness: marbre polit, lleugerament variable.
	var r_tex := _noise_tex(seed + 3, 0.03, 3, false, true, 0.12, 0.28)
	m.roughness_texture = r_tex
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED

	# Capa de vernís (clearcoat) per marbre polit.
	m.clearcoat_enabled = true
	m.clearcoat = 0.35
	m.clearcoat_roughness = 0.12
	SurfaceLift.apply_next(m, SurfaceLift.Family.POLISHED)

	return m


## Material de pedra rugosa.
static func make_stone(base: Color, seed: int = 20) -> StandardMaterial3D:
	var m := make_material(base, 0.85, 0.0, 1.6, 2.5, seed)
	# Variació de to subtil per evitar monocromia (pedra viva).
	var n := FastNoiseLite.new()
	n.seed = seed + 7
	n.frequency = 0.012
	n.fractal_octaves = 3
	var tex := NoiseTexture2D.new()
	tex.width = TEX_SIZE
	tex.height = TEX_SIZE
	tex.seamless = true
	tex.noise = n
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	var warm := base.lerp(Color(0.45, 0.38, 0.3), 0.35)
	var cool := base.lerp(Color(0.25, 0.3, 0.4), 0.35)
	grad.colors = PackedColorArray([cool, warm])
	tex.color_ramp = grad
	# Combinem: usem aquesta textura com a detall d'albedo sobre la base.
	# StandardMaterial només permet una albedo_texture; substituïm la genèrica.
	m.albedo_texture = tex
	m.albedo_color = Color.WHITE
	return m


## Material de fusta: la textura de la biblioteca PBR tenyida amb `base`.
static func make_wood(base: Color, _seed: int = 30) -> StandardMaterial3D:
	# `load` en lloc de `preload`: la biblioteca ja depèn d'aquest fitxer.
	var library: GDScript = load("res://scripts/pbr_material_library.gd")
	var m: StandardMaterial3D = library.make(&"wood")
	m.albedo_color = library.tint_for(&"wood", base)
	return m


## Material metàl·lic (or, acer, ferro).
static func make_metal(base: Color, roughness: float = 0.3, seed: int = 40) -> StandardMaterial3D:
	var m := make_material(base, roughness, 1.0, 0.6, 2.0, seed)
	# Metall raspallat: anisotropia subtil.
	m.anisotropy_enabled = true
	m.anisotropy = 0.35
	return m


## Or daurat: metall polit amb variació subtil de to, relleu i rugositat
## (evita l'aspecte de plàstic groc pla).
static func make_gold(base: Color, roughness: float = 0.25, seed: int = 40) -> StandardMaterial3D:
	var m := _make_base(base, roughness, 1.0, 0.45, 1.8, seed)
	SurfaceLift.apply_next(m, SurfaceLift.Family.TRIM)
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	# Or raspallat: anisotropia subtil.
	m.anisotropy_enabled = true
	m.anisotropy = 0.3
	return m


## Material de vidre translúcid vell (vegeu `GlassMaterial`).
static func make_glass(base: Color, _seed: int = 50) -> ShaderMaterial:
	return load("res://scripts/glass_material.gd").make(base)


## Material de tela/tapís.
static func make_fabric(base: Color, seed: int = 60) -> StandardMaterial3D:
	var m := _make_base(base, 0.95, 0.0, 0.5, 4.0, seed)
	SurfaceLift.apply_next(m, SurfaceLift.Family.CLOTH)
	return m

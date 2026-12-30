class_name PbrMaterialLibrary
extends RefCounted
## Biblioteca de materials PBR amb textures reals (albedo, normal, roughness,
## metall i oclusió) per a l'Art Déco. Complementa `MaterialFactory`: aquesta
## classe s'usa per als materials "finals" i `MaterialFactory` queda com a
## fallback procedural si algun asset no s'ha importat.
##
## Les textures viuen a `assets/materials/ambientcg/` i són CC0 (vegeu el
## README del directori). Totes les mostres es fan amb triplanar perquè les
## peces generades per codi no necessiten UVs perfectes.

const ROOT := "res://assets/materials/ambientcg/"
const MaterialFactoryScript := preload("res://scripts/material_factory.gd")
const CALIBRATION := preload("res://scripts/texture_calibration.gd")

## Paràmetres per material. `tint` multiplica l'albedo de la textura; els
## colors de textura són clars, així que el tint fixa la paleta del joc.
const MATERIALS := {
	&"marble": {
		"folder": "marble012",
		"tint": Color(0.52, 0.54, 0.58),
		"roughness": 0.42,
		"metallic": 0.0,
		"normal_scale": 1.0,
		"texture_scale": 0.25,
		"triplanar_sharpness": 2.0,
		"clearcoat": 0.22,
		"clearcoat_roughness": 0.16,
	},
	&"stone": {
		"folder": "concrete034",
		"tint": Color(0.25, 0.26, 0.27),
		"roughness": 0.82,
		"metallic": 0.0,
		"normal_scale": 1.2,
		"texture_scale": 0.38,
		"triplanar_sharpness": 2.0,
	},
	&"wood": {
		"folder": "wood051",
		"tint": Color(0.46, 0.32, 0.23),
		"roughness": 0.55,
		"metallic": 0.0,
		"normal_scale": 0.9,
		"texture_scale": 0.65,
		"triplanar_sharpness": 2.0,
	},
	&"gold": {
		"folder": "brass048a",
		"tint": Color(0.98, 0.74, 0.32),
		"roughness": 0.28,
		"metallic": 1.0,
		"normal_scale": 0.6,
		"texture_scale": 0.8,
		"triplanar_sharpness": 3.0,
		"anisotropy": 0.25,
	},
	&"steel": {
		"folder": "metal009",
		"tint": Color(0.22, 0.24, 0.27),
		"roughness": 0.38,
		"metallic": 1.0,
		"normal_scale": 0.5,
		"texture_scale": 0.6,
		"triplanar_sharpness": 3.0,
		"anisotropy": 0.2,
	},
	&"leather": {
		"folder": "leather037",
		"tint": Color(0.46, 0.20, 0.15),
		"roughness": 0.62,
		"metallic": 0.0,
		"normal_scale": 1.0,
		"texture_scale": 1.0,
		"triplanar_sharpness": 2.0,
	},
	&"fabric": {
		"folder": "fabric019",
		"tint": Color(0.14, 0.26, 0.20),
		"roughness": 0.95,
		"metallic": 0.0,
		"normal_scale": 0.8,
		"texture_scale": 1.2,
		"triplanar_sharpness": 2.0,
	},
	&"concrete": {
		"folder": "concrete034",
		"tint": Color(0.42, 0.42, 0.40),
		"roughness": 0.9,
		"metallic": 0.0,
		"normal_scale": 1.5,
		"texture_scale": 0.45,
		"triplanar_sharpness": 2.0,
	},
	&"concrete_dark": {
		"folder": "concrete036",
		"tint": Color(0.20, 0.21, 0.20),
		"roughness": 0.92,
		"metallic": 0.0,
		"normal_scale": 1.6,
		"texture_scale": 0.5,
		"triplanar_sharpness": 2.0,
	},
	&"paint_white": {
		"folder": "paintedplaster017",
		"tint": Color(0.72, 0.72, 0.64),
		"roughness": 0.62,
		"metallic": 0.0,
		"normal_scale": 0.8,
		"texture_scale": 0.4,
		"triplanar_sharpness": 2.0,
	},
	# Pintura llisa: el `paintedplaster016` és guix escrostonat amb maó a la
	# vista i, tenyit de verd, semblava camuflatge.
	&"paint_green": {
		"folder": "paintedplaster017",
		"tint": Color(0.22, 0.39, 0.31),
		"roughness": 0.58,
		"metallic": 0.0,
		"normal_scale": 0.8,
		"texture_scale": 0.4,
		"triplanar_sharpness": 2.0,
	},
	# Rajola de PVC o terratzo fi, per a paviments interiors gastats.
	&"vinyl_tile": {
		"folder": "tiles043",
		"tint": Color(0.60, 0.59, 0.54),
		"roughness": 0.6,
		"metallic": 0.0,
		"normal_scale": 1.0,
		"texture_scale": 0.8,
		"triplanar_sharpness": 4.0,
	},
	&"plywood": {
		"folder": "wood060",
		"tint": Color(0.47, 0.35, 0.21),
		"roughness": 0.82,
		"metallic": 0.0,
		"normal_scale": 1.0,
		"texture_scale": 0.6,
		"triplanar_sharpness": 2.0,
	},
	&"rust": {
		"folder": "rust009",
		"tint": Color(0.36, 0.20, 0.12),
		"roughness": 0.78,
		"metallic": 0.45,
		"normal_scale": 1.0,
		"texture_scale": 0.7,
		"triplanar_sharpness": 2.5,
	},
	&"church_terrazzo": {
		"folder": "terrazzo005",
		"tint": Color(0.44, 0.42, 0.38),
		"roughness": 0.48,
		"metallic": 0.0,
		"normal_scale": 0.75,
		"texture_scale": 0.35,
		"triplanar_sharpness": 2.0,
		"clearcoat": 0.18,
		"clearcoat_roughness": 0.22,
	},
	&"church_terrazzo_dark": {
		"folder": "terrazzo005",
		"tint": Color(0.22, 0.215, 0.205),
		"roughness": 0.42,
		"metallic": 0.0,
		"normal_scale": 0.8,
		"texture_scale": 0.4,
		"triplanar_sharpness": 2.0,
		"clearcoat": 0.22,
		"clearcoat_roughness": 0.18,
	},
	&"church_runner": {
		"folder": "carpet015",
		"tint": Color(0.30, 0.055, 0.055),
		"roughness": 0.95,
		"metallic": 0.0,
		"normal_scale": 0.85,
		"texture_scale": 1.5,
		"triplanar_sharpness": 2.0,
	},
	&"church_oak": {
		"folder": "wood051",
		"tint": Color(0.17, 0.10, 0.055),
		"roughness": 0.48,
		"metallic": 0.0,
		"normal_scale": 0.9,
		"texture_scale": 0.7,
		"triplanar_sharpness": 2.0,
		"clearcoat": 0.12,
		"clearcoat_roughness": 0.25,
	},
	&"church_bronze": {
		"folder": "brass048a",
		"tint": Color(0.56, 0.38, 0.16),
		"roughness": 0.38,
		"metallic": 1.0,
		"normal_scale": 0.7,
		"texture_scale": 0.8,
		"triplanar_sharpness": 3.0,
		"anisotropy": 0.2,
	},
	# Sorra escanejada de platja (Poly Haven, CC0): costat sec i humit.
	&"coast_sand": {
		"source": "polyhaven",
		"folder": "coast_sand_02",
		"tint": Color(0.94, 0.82, 0.66),
		"roughness": 0.96,
		"metallic": 0.0,
		"normal_scale": 1.25,
		"texture_scale": 0.42,
		"triplanar_sharpness": 2.0,
	},
	&"coast_sand_wet": {
		"source": "polyhaven",
		"folder": "coast_sand_01",
		"tint": Color(0.62, 0.55, 0.45),
		"roughness": 0.44,
		"metallic": 0.0,
		"normal_scale": 1.35,
		"texture_scale": 0.46,
		"triplanar_sharpness": 2.0,
	},
	&"coast_gravel": {
		"folder": "gravel043",
		"tint": Color(0.54, 0.49, 0.38),
		"roughness": 0.95,
		"metallic": 0.0,
		"normal_scale": 1.5,
		"texture_scale": 0.95,
		"triplanar_sharpness": 2.0,
	},
	&"forest_floor": {
		"folder": "ground054",
		"tint": Color(0.10, 0.13, 0.065),
		"roughness": 0.97,
		"metallic": 0.0,
		"normal_scale": 1.0,
		"texture_scale": 0.14,
		"triplanar_sharpness": 2.0,
	},
	&"forest_asphalt": {
		"folder": "asphalt026c",
		"tint": Color(0.065, 0.07, 0.075),
		"roughness": 0.92,
		"metallic": 0.0,
		"normal_scale": 0.5,
		"texture_scale": 0.14,
		"triplanar_sharpness": 2.0,
	},
	&"forest_gravel": {
		"folder": "gravel043",
		"tint": Color(0.20, 0.19, 0.15),
		"roughness": 0.96,
		"metallic": 0.0,
		"normal_scale": 1.0,
		"texture_scale": 0.45,
		"triplanar_sharpness": 2.0,
	},
	# Camp dels Vàndalos: terra de bosc més càlida, clariana trepitjada,
	# camí de terra i fang humit.
	&"camp_forest_soil": {
		"folder": "ground054",
		"tint": Color(0.18, 0.17, 0.105),
		"roughness": 0.97,
		"metallic": 0.0,
		"normal_scale": 1.05,
		"texture_scale": 0.13,
		"triplanar_sharpness": 2.0,
	},
	&"camp_clearing": {
		"folder": "ground080",
		"tint": Color(0.44, 0.345, 0.245),
		"roughness": 0.95,
		"metallic": 0.0,
		"normal_scale": 1.15,
		"texture_scale": 0.15,
		"triplanar_sharpness": 2.0,
	},
	&"camp_path": {
		"folder": "gravel043",
		"tint": Color(0.46, 0.365, 0.255),
		"roughness": 0.97,
		"metallic": 0.0,
		"normal_scale": 1.2,
		"texture_scale": 0.22,
		"triplanar_sharpness": 2.0,
	},
	&"camp_mud": {
		"folder": "ground054",
		"tint": Color(0.26, 0.205, 0.15),
		"roughness": 0.36,
		"metallic": 0.0,
		"normal_scale": 1.35,
		"texture_scale": 0.26,
		"triplanar_sharpness": 2.0,
		"clearcoat": 0.3,
		"clearcoat_roughness": 0.16,
	},

}


static func ids() -> Array:
	return MATERIALS.keys()


## Retorna un material PBR nou (no compartit) per al material `id`.
static func make(id: StringName) -> StandardMaterial3D:
	var spec: Dictionary = MATERIALS.get(id, {})
	if spec.is_empty():
		return MaterialFactoryScript.make_material(Color(0.5, 0.5, 0.5), 0.7, 0.0, 0.8, 1.0, 0)
	var tint: Color = spec.get("tint", Color.WHITE)
	var color_tex := _load_texture(id, "color")
	if color_tex == null:
		# Encara no s'ha importat l'asset: no trenquem l'escena.
		return MaterialFactoryScript.make_material(tint, float(spec.get("roughness", 0.7)), float(spec.get("metallic", 0.0)), 0.8, 1.0, 0)

	var m := StandardMaterial3D.new()
	m.albedo_color = tint_for(id, tint)
	m.albedo_texture = color_tex
	var folder := String(spec.get("folder", ""))
	WoodGrain.mark(m, folder)
	# El valor multiplica la textura: així la mitjana coincideix amb `roughness`.
	m.roughness = CALIBRATION.roughness_gain(folder, float(spec.get("roughness", 0.7)))
	m.metallic = float(spec.get("metallic", 0.0))
	m.uv1_triplanar = true
	m.uv1_triplanar_sharpness = float(spec.get("triplanar_sharpness", 2.0))
	m.uv1_scale = Vector3.ONE * float(spec.get("texture_scale", 1.0))
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX

	var normal_tex := _load_texture(id, "normal")
	if normal_tex != null:
		m.normal_enabled = true
		m.normal_texture = normal_tex
		m.normal_scale = float(spec.get("normal_scale", 1.0)) * CALIBRATION.normal_gain(folder)

	var orm_tex := _load_texture(id, "orm")
	if orm_tex != null:
		# ORM empaquetat: R=AO, G=rugositat, B=metall.
		m.roughness_texture = orm_tex
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		m.metallic_texture = orm_tex
		m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
		m.ao_enabled = true
		m.ao_texture = orm_tex
		m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	else:
		var rough_tex := _load_texture(id, "roughness")
		if rough_tex != null:
			m.roughness_texture = rough_tex
			m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED

		var metal_tex := _load_texture(id, "metalness")
		if metal_tex != null:
			m.metallic_texture = metal_tex
			m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED

		var ao_tex := _load_texture(id, "ao")
		if ao_tex != null:
			m.ao_enabled = true
			m.ao_texture = ao_tex
			m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED

	if float(spec.get("clearcoat", 0.0)) > 0.0:
		m.clearcoat_enabled = true
		m.clearcoat = float(spec.get("clearcoat", 0.0))
		m.clearcoat_roughness = float(spec.get("clearcoat_roughness", 0.15))
	if float(spec.get("anisotropy", 0.0)) > 0.0:
		m.anisotropy_enabled = true
		m.anisotropy = float(spec.get("anisotropy", 0.0))
	SurfaceLift.apply_next(m, SurfaceLift.family_of(String(id).capitalize()))
	return m


## Color que cal posar a `albedo_color` perquè el material es vegi del color
## `tint`: les textures de fusta i metall ja porten color propi.
static func tint_for(id: StringName, tint: Color) -> Color:
	return CALIBRATION.tint_for(String((MATERIALS.get(id, {}) as Dictionary).get("folder", "")), tint)


## Versió del material amb emissió (per a llums, candelabres i obeliscs).
static func make_emissive(id: StringName, emission: Color, energy: float) -> StandardMaterial3D:
	var m := make(id)
	m.emission_enabled = true
	m.emission = emission
	m.emission_energy_multiplier = energy
	return m


## Comprova que les textures d'un material existeixen i es poden carregar.
static func has_textures(id: StringName) -> bool:
	return _load_texture(id, "color") != null


static func _load_texture(id: StringName, slot: String) -> Texture2D:
	var spec: Dictionary = MATERIALS.get(id, {})
	if spec.is_empty():
		return null
	var folder := str(spec.get("folder", ""))
	var path := ""
	if str(spec.get("source", "ambientcg")) == "polyhaven":
		# Poly Haven: diff / nor_gl / arm empaquetat (R=AO, G=rugositat, B=metall).
		var map_name := str({"color": "diff", "normal": "nor_gl", "orm": "arm"}.get(slot, slot))
		path = "res://assets/polyhaven/%s/textures/%s_%s_2k.jpg" % [folder, folder, map_name]
	else:
		path = ROOT + folder + "/" + folder + "_" + slot + ".jpg"
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D

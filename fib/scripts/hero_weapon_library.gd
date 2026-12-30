class_name HeroWeaponLibrary
extends RefCounted
## Models HERO de les armes en primera persona (Fase C).
##
## Substitueix els models del PSX Mega Pack i els procedurals de
## `weapon_viewmodel.gd` per GLB propis fets a Blender
## (`assets/models/hero_extra/HE_*.glb`) amb el mateix contracte d'orientació
## que `WeaponModelLibrary`: les armes de foc apunten cap a **-Z** (endavant) i
## les cos a mà creixen cap a **+Y** (amunt), amb l'empunyadura a l'origen.
##
## Cada arma porta un sol material amb UV i textures PBR pròpies, cuites a Blender
## per `hero_extra_source/build_weapons.py` a `weapon_textures/`. No fan servir el
## triplanar `hero_pbr`: el desgast ha de seguir les arestes de cada peça i, com
## que l'arma és filla de la càmera, una textura en espai món nedaria en caminar.

const TEXTURE_ROOT := "res://assets/models/hero_extra/weapon_textures/"
## Prefix del material dels GLB d'arma: `MAT_Weapon_<nom del fitxer>`.
const MATERIAL_PREFIX := "MAT_Weapon_"
## Brillantor de les parts emissores (tub de descàrrega i manòmetre de l'arc).
const EMISSION_ENERGY := 2.2
## A la mà l'arma no baixa mai de detall: els LOD es mengen lletres i cargols.
const VIEWMODEL_LOD_BIAS := 16.0

const MODEL_PATHS := {
	&"pistola_plom": "HE_PistolaPlom",
	&"pistola_casolana": "HE_PistolaCasolana",
	&"escopeta_rovell": "HE_EscopetaRovell",
	&"barra_ferro": "HE_BarraFerro",
	&"bat_violencia": "HE_BatViolencia",
	&"arc_voltage": "HE_ArcVoltage",
	&"quitapenas": "HE_Quitapenas",
	# Armes basades en armes reals (`WeaponCatalog`).
	&"glock_17": "HE_Glock17",
	&"colt_1911": "HE_Colt1911",
	&"colt_python": "HE_ColtPython",
	&"uzi": "HE_Uzi",
	&"mp5": "HE_MP5",
	&"ak47": "HE_AK47",
	&"m4a1": "HE_M4A1",
	&"cetme_c": "HE_CetmeC",
	&"mauser_m43": "HE_MauserM43",
	&"dragunov_svd": "HE_DragunovSVD",
	&"winchester_94": "HE_Winchester94",
	&"remington_870": "HE_Remington870",
	&"matxet": "HE_Matxet",
	&"katana": "HE_Katana",
	&"taser_x26": "HE_TaserX26",
}

## Les armes cos a mà (i la Quitapenas, que també es llança) creixen amunt.
const MELEE_IDS: Array[StringName] = [
	&"barra_ferro", &"bat_violencia", &"quitapenas", &"matxet", &"katana",
]

static var _materials: Dictionary = {}


static func has_model(id: StringName) -> bool:
	return MODEL_PATHS.has(id)


static func model_ids() -> Array:
	return MODEL_PATHS.keys()


static func model_path(id: StringName) -> String:
	if not MODEL_PATHS.has(id):
		return ""
	return HeroExtraAssets.path_for(String(MODEL_PATHS[id]))


static func is_melee(id: StringName) -> bool:
	return MELEE_IDS.has(id)


## Material amb les textures cuites de l'arma. Null si el nom no és d'una arma.
static func weapon_material(mat_name: String) -> Material:
	if not mat_name.begins_with(MATERIAL_PREFIX):
		return null
	if _materials.has(mat_name):
		return _materials[mat_name]
	var base := TEXTURE_ROOT + mat_name.trim_prefix(MATERIAL_PREFIX)
	var mat := ORMMaterial3D.new()
	mat.resource_name = mat_name
	mat.albedo_texture = load(base + "_albedo.webp")
	mat.orm_texture = load(base + "_orm.webp")
	mat.normal_enabled = true
	mat.normal_texture = load(base + "_normal.webp")
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if ResourceLoader.exists(base + "_emission.webp"):
		mat.emission_enabled = true
		mat.emission_texture = load(base + "_emission.webp")
		mat.emission_energy_multiplier = EMISSION_ENERGY
	_materials[mat_name] = mat
	return mat


static func _apply_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.lod_bias = VIEWMODEL_LOD_BIAS
		if mi.mesh != null:
			for i in range(mi.mesh.get_surface_count()):
				var src := mi.mesh.surface_get_material(i)
				if src == null:
					continue
				var mat := weapon_material(String(src.resource_name))
				if mat != null:
					mi.set_surface_override_material(i, mat)
	for child in node.get_children():
		_apply_materials(child)


## Crea el model hero de l'arma (ja orientat canònicament). Null si no en té.
static func make(id: StringName) -> Node3D:
	var path := model_path(id)
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var scene := load(path) as PackedScene
	if scene == null:
		return null
	var model := scene.instantiate() as Node3D
	if model == null:
		return null
	_apply_materials(model)
	var wrapper := Node3D.new()
	wrapper.name = "HeroWeaponModel"
	wrapper.add_child(model)
	return wrapper


## Com `make()`, però amb ombra i LOD: per a armes al món (NPCs, terra, clavades).
static func make_world(id: StringName) -> Node3D:
	var model := make(id)
	if model != null:
		for mesh in model.find_children("*", "GeometryInstance3D", true, false):
			(mesh as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			(mesh as GeometryInstance3D).lod_bias = 1.0
	return model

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
## Els materials són els de `HeroMaterialLibrary`, però duplicats amb
## `triplanar_world_space = false` al shader: l'arma és filla de la càmera i el
## triplanar en espai món faria nedar la textura en caminar.

const MODEL_PATHS := {
	&"pistola_plom": "HE_PistolaPlom",
	&"pistola_casolana": "HE_PistolaCasolana",
	&"escopeta_rovell": "HE_EscopetaRovell",
	&"barra_ferro": "HE_BarraFerro",
	&"bat_violencia": "HE_BatViolencia",
	&"arc_voltage": "HE_ArcVoltage",
	&"quitapenas": "HE_Quitapenas",
}

## Les armes cos a mà (i la Quitapenas, que també es llança) creixen amunt.
const MELEE_IDS: Array[StringName] = [&"barra_ferro", &"bat_violencia", &"quitapenas"]

static var _vm_materials: Dictionary = {}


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


## Material duplicat per a viewmodel: triplanar en espai objecte (estable).
static func viewmodel_material(mat_name: String) -> Material:
	if _vm_materials.has(mat_name):
		return _vm_materials[mat_name]
	var src: Material = HeroMaterialLibrary.get_material(mat_name)
	if src == null:
		src = BrutalistMaterialLibrary.get_material(mat_name)
	if src == null:
		return null
	var m := src.duplicate() as Material
	if m is ShaderMaterial:
		(m as ShaderMaterial).set_shader_parameter("triplanar_world_space", false)
	m.resource_name = mat_name
	_vm_materials[mat_name] = m
	return m


static func _apply_viewmodel_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mi.mesh != null:
			for i in range(mi.mesh.get_surface_count()):
				var src := mi.mesh.surface_get_material(i)
				if src == null:
					continue
				var mat := viewmodel_material(String(src.resource_name))
				if mat != null:
					mi.set_surface_override_material(i, mat)
	for child in node.get_children():
		_apply_viewmodel_materials(child)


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
	_apply_viewmodel_materials(model)
	var wrapper := Node3D.new()
	wrapper.name = "HeroWeaponModel"
	wrapper.add_child(model)
	return wrapper

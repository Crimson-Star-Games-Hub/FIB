class_name CharacterGear
extends RefCounted
## Posa i treu l'equipament d'un `ModularCharacter`: armadura, casc o barret i
## màscara. Les malles segueixen l'esquelet del cos com la roba, i el cabell, la
## barba i la forma de la cara s'hi adapten perquè res no travessi.

const DIR := "res://assets/models/characters/gear/%s/%s.glb"
## Les plaques tenen cantells vius: simplificades com la roba, semblaven foses.
const LOD_BIAS := 0.8
## Sota una màscara la cara s'acosta a la neutra: ningú no la veu i hi cap.
const MASKED_FACE := 0.25
## Shape keys dels pentinats (`hair/under_hat.py`): el cabell s'aplana sota el
## barret en lloc de tallar-se. `HatLow` és per als que arriben al clatell.
const HAT_HIGH := "HatHigh"
const HAT_LOW := "HatLow"
const LOW_HATS: Array[StringName] = [&"hat_beanie", &"hat_hood", &"helmet_combat", &"helmet_scrap", &"helmet_riot"]


static func path_for(mesh: StringName, gender: StringName) -> String:
	return DIR % ["female" if gender == CharacterStyleLibrary.GENDER_FEMALE else "male", mesh]


## Instància vestida amb els seus materials, o null si l'objecte no es veu
## (la relíquia, per exemple, va a la ranura d'armadura però no té malla).
static func instance_for(item_id: StringName, gender: StringName) -> Node3D:
	if not GearLibrary.is_gear(item_id):
		return null
	var def := ItemDB.by_id(item_id)
	var packed := ModularCharacter.cached_scene(path_for(def.outfit_mesh, gender)) if def != null else null
	if packed == null:
		return null
	var node := packed.instantiate() as Node3D
	for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		for i in range(mi.mesh.get_surface_count()):
			mi.set_surface_override_material(i, CharacterFabrics.for_source(
				mi.mesh.surface_get_material(i), def.outfit_tint, GearLibrary.wear_of(item_id)))
	return node


## Adapta cabell, barba i cara al que es porta posat.
static func fit_head(meshes: Array[MeshInstance3D], gear: Dictionary, beard_style: int) -> bool:
	var hat := ""
	var mask := false
	for id: StringName in gear.values():
		if GearLibrary.is_hat(id):
			hat = HAT_LOW if LOW_HATS.has(GearLibrary.ITEMS[id]["mesh"]) else HAT_HIGH
		mask = mask or GearLibrary.is_mask(id)
	for mi in meshes:
		var role := String(mi.name)
		if CharacterStyleLibrary.HAIR_NODE_NAMES.has(role):
			# Els pentinats amagats no gasten res.
			for key in [HAT_HIGH, HAT_LOW]:
				var shape := mi.find_blend_shape_by_name(key)
				if shape >= 0:
					mi.set_blend_shape_value(shape, 1.0 if key == hat and mi.visible else 0.0)
		var beard := CharacterStyleLibrary.BEARD_NODE_NAMES.find(role)
		if beard >= 0:
			mi.visible = beard_style == beard + 1 and not mask
	return mask

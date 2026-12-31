class_name CharacterGear
extends RefCounted
## Posa i treu l'equipament d'un `ModularCharacter`: armadura, casc o barret i
## màscara. Les malles segueixen l'esquelet del cos com la roba, i el cabell, la
## barba i la forma de la cara s'hi adapten perquè res no travessi.

const DIR := "res://assets/models/characters/gear/%s/%s.glb"
## Sota una màscara la cara s'acosta a la neutra: ningú no la veu i hi cap.
const MASKED_FACE := 0.25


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
	var hat := false
	var mask := false
	for id: StringName in gear.values():
		hat = hat or GearLibrary.is_hat(id)
		mask = mask or GearLibrary.is_mask(id)
	for mi in meshes:
		var role := String(mi.name)
		if CharacterStyleLibrary.HAIR_NODE_NAMES.has(role):
			mi.set_instance_shader_parameter(&"under_hat", 1.0 if hat else 0.0)
		var beard := CharacterStyleLibrary.BEARD_NODE_NAMES.find(role)
		if beard >= 0:
			mi.visible = beard_style == beard + 1 and not mask
	return mask

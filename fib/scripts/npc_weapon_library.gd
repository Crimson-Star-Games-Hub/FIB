class_name NpcWeaponLibrary
extends RefCounted
## Armes que poden portar els NPCs humans i models visuals associats.
##
## Reaprofita els models HERO de `HeroWeaponLibrary` per a les armes del
## catàleg (`ItemDB`) i n'afegeix un de propi només per al ganivet d'en Jonatan
## (`ganivet`, sense entrada a `ItemDB` perquè és una arma d'NPC). També
## centralitza la classificació punys / cos a cos / a distància i l'arma per
## defecte de cada rol, perquè els spawners no hagin de repetir taules.

const MaterialFactoryScript := preload("res://scripts/material_factory.gd")

const MODE_FISTS := &"fists"
const MODE_MELEE := &"melee"
const MODE_RANGED := &"ranged"

## Armes a distància: el projectil o tret surt de la boca del canó.
const RANGED_WEAPONS: Array[StringName] = [
	&"pistola_plom",
	&"pistola_casolana",
	&"escopeta_rovell",
	&"arc_voltage",
]
## Armes cos a cos que poden equipar els NPCs.
const MELEE_WEAPONS: Array[StringName] = [
	&"bat_violencia",
	&"barra_ferro",
	&"ganivet",
]

## Arma per defecte segons el rol (model o id de diàleg). Buit = punys.
const ROLE_WEAPONS := {
	# L'Arc Voltage és únic: només el té l'Alcalde i cau amb ell.
	&"alcalde": &"arc_voltage",
	&"carlos": &"pistola_casolana",
	&"guarda": &"barra_ferro",
	&"guarda_vip": &"bat_violencia",
	&"guarda_despatx": &"barra_ferro",
	&"sargento": &"pistola_plom",
	&"vandalo_guarda": &"pistola_casolana",
	&"vandalo_lider": &"pistola_casolana",
	&"vandalo_bruto": &"bat_violencia",
	&"vandalo_quimic": &"barra_ferro",
}


static func mode_for(weapon_id: StringName) -> StringName:
	if weapon_id == &"":
		return MODE_FISTS
	if RANGED_WEAPONS.has(weapon_id):
		return MODE_RANGED
	if MELEE_WEAPONS.has(weapon_id):
		return MODE_MELEE
	var def := ItemDB.by_id(weapon_id)
	if def != null:
		if def.damage_type == Attribute.VIOLENCIA:
			return MODE_MELEE
		return MODE_RANGED
	return MODE_FISTS


static func is_ranged(weapon_id: StringName) -> bool:
	return mode_for(weapon_id) == MODE_RANGED


static func is_melee(weapon_id: StringName) -> bool:
	return mode_for(weapon_id) == MODE_MELEE


static func damage_type_for(weapon_id: StringName) -> StringName:
	if weapon_id == &"ganivet" or weapon_id == &"":
		return Attribute.VIOLENCIA
	var def := ItemDB.by_id(weapon_id)
	if def != null:
		return def.damage_type
	return Attribute.VIOLENCIA


## Animació que ha de reproduir l'animador per a l'arma indicada.
static func attack_animation_for(weapon_id: StringName) -> StringName:
	match mode_for(weapon_id):
		MODE_RANGED:
			return &"shoot"
		MODE_MELEE:
			return &"melee"
		_:
			return &"punch"


## Retorna el primer id de `ROLE_WEAPONS` que coincideixi amb el diàleg o el
## model de l'NPC (buit si no en té cap d'assignat: atacarà amb els punys).
static func default_for(model_id: StringName, dialogue_id: StringName) -> StringName:
	if ROLE_WEAPONS.has(dialogue_id):
		return ROLE_WEAPONS[dialogue_id]
	if ROLE_WEAPONS.has(model_id):
		return ROLE_WEAPONS[model_id]
	return &""


## Construeix el model visible de l'arma amb l'orientació canònica de
## `HeroWeaponLibrary`: les de foc apunten cap a -Z i les cos a cos creixen
## cap a +Y, amb l'empunyadura a l'origen.
static func build_model(weapon_id: StringName) -> Node3D:
	if weapon_id == &"" or weapon_id == &"quitapenas":
		return null
	if weapon_id == &"ganivet":
		return _build_knife()
	var model := HeroWeaponLibrary.make(weapon_id)
	if model != null:
		_enable_world_shadows(model)
	return model


static func _enable_world_shadows(node: Node) -> void:
	if node is GeometryInstance3D:
		(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for child in node.get_children():
		_enable_world_shadows(child)


## Ganivet senzill d'acer amb mànec de fusta (arma d'NPC, no equipable).
static func _build_knife() -> Node3D:
	var root := Node3D.new()
	root.name = "NpcKnife"
	var steel := MaterialFactoryScript.make_material(
		Color(0.58, 0.60, 0.63), 0.30, 0.85, 0.5, 2.5, 511)
	var handle_mat := MaterialFactoryScript.make_material(
		Color(0.20, 0.12, 0.07), 0.75, 0.05, 0.6, 3.0, 512)
	var blade := MeshInstance3D.new()
	var blade_mesh := BoxMesh.new()
	blade_mesh.size = Vector3(0.012, 0.24, 0.045)
	blade.mesh = blade_mesh
	blade.material_override = steel
	blade.position = Vector3(0.0, 0.19, 0.0)
	root.add_child(blade)
	var tip := MeshInstance3D.new()
	var tip_mesh := PrismMesh.new()
	tip_mesh.size = Vector3(0.012, 0.06, 0.045)
	tip.mesh = tip_mesh
	tip.material_override = steel
	tip.position = Vector3(0.0, 0.34, 0.0)
	tip.rotation.z = PI * 0.5
	root.add_child(tip)
	var guard := MeshInstance3D.new()
	var guard_mesh := BoxMesh.new()
	guard_mesh.size = Vector3(0.022, 0.012, 0.085)
	guard.mesh = guard_mesh
	guard.material_override = steel
	guard.position = Vector3(0.0, 0.065, 0.0)
	root.add_child(guard)
	var handle := MeshInstance3D.new()
	var handle_mesh := CylinderMesh.new()
	handle_mesh.top_radius = 0.014
	handle_mesh.bottom_radius = 0.017
	handle_mesh.height = 0.10
	handle_mesh.radial_segments = 12
	handle.mesh = handle_mesh
	handle.material_override = handle_mat
	handle.position = Vector3(0.0, 0.01, 0.0)
	root.add_child(handle)
	return root

class_name ItemModel
extends RefCounted
## Model 3D i icona de qualsevol objecte. És la font única de la fitxa de
## l'inventari i de l'eina que dibuixa les icones (`tools/render_item_icons.gd`):
## així la icona és sempre el mateix objecte que es veu en 3D i a terra.

const Visuals := preload("res://scripts/item_pickup_visuals.gd")
const CatacumbesAssetsScript := preload("res://scripts/catacumbes_assets.gd")
const ICON_DIR := "res://assets/Icons/Items/"
const GARMENTS := "res://assets/models/characters/garments/male/"


static var _icons: Dictionary = {}


## Icona dibuixada a partir del model, o null si encara no s'ha generat.
## Es guarda a la memòria: `ItemDB.by_id()` munta tota la llista cada vegada.
static func icon(id: StringName) -> Texture2D:
	if not _icons.has(id):
		var path := icon_path(id)
		_icons[id] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _icons[id]


static func icon_path(id: StringName) -> String:
	return ICON_DIR + String(id).replace("à", "a") + ".png"


## Model de l'objecte, o null si només hi hauria el paquet genèric.
static func make(def: ItemDef) -> Node3D:
	if def == null:
		return null
	if def.is_weapon():
		var weapon := HeroWeaponLibrary.make_world(def.model_id())
		WeaponOptics.fit(weapon, def)
		return weapon
	if GearLibrary.is_gear(def.id):
		return CharacterGear.instance_for(def.id, CharacterStyleLibrary.GENDER_MALE)
	if not def.outfit_mesh.is_empty():
		return _garment(def)
	var root := Node3D.new()
	if def.id == &"reliquiari":
		CatacumbesAssetsScript.spawn(root, "reliquary_box", Vector3.ZERO)
	elif Visuals.ITEM_ASSETS.has(def.id):
		Visuals.build(root, def.id)
	if root.get_child_count() == 0:
		root.free()
		return null
	return root


## Peça de roba sola, sense cos, amb el mateix tint que porta el personatge.
static func _garment(def: ItemDef) -> Node3D:
	var path := GARMENTS + String(ModularCharacter.GARMENT_PATHS.get(def.outfit_mesh, ""))
	if not ResourceLoader.exists(path):
		return null
	var root := (load(path) as PackedScene).instantiate() as Node3D
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var mat := CharacterMaterialLibrary.tint_garment(mi.get_active_material(i),
				def.outfit_tint, def.outfit_finish, CharacterMaterialLibrary.uv_density_of(mi.mesh),
				ClothingLibrary.wear_of(def.id), CharacterMaterialLibrary.has_vertex_data(mi.mesh))
			if mat != null:
				mi.set_surface_override_material(i, mat)
	return root


## Com es presenta: les armes de foc de perfil, les altres de tres quarts.
static func display_yaw(def: ItemDef) -> float:
	return PI * 0.5 if def.is_weapon() and not Combat.is_melee(def) else 0.45


## Caixa que ocupa el model, en coordenades de `root`.
static func bounds(root: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or not mi.visible:
			continue
		var local := Transform3D.IDENTITY
		var step: Node = mi
		while step != root and step is Node3D:
			local = (step as Node3D).transform * local
			step = step.get_parent()
		var box := local * mi.get_aabb()
		out = box if first else out.merge(box)
		first = false
	return out

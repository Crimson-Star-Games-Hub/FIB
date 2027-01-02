class_name HeroExtraAssets
extends RefCounted
const AMBIENT_FX := preload("res://scripts/ambient_fx.gd")
## Carregador dels assets HERO (`assets/models/hero_extra/`): armes cos a mà,
## terminal de l'Inhibidor, llar Art Deco, teles amb plecs, males herbes,
## papers, cables, planxa repenjada, portes (fusta, gran, metàl·lica i
## pesant), tapa de clavegueram i banc de fabricació.
##
## Substitueix cada material `MAT_*` del GLB pel de `BrutalistMaterialLibrary`
## (que alhora delega en `HeroMaterialLibrary` pels noms compartits i té els
## especials emissors del terminal). Els props de món fan servir el triplanar
## en espai món del shader; les armes tenen textures cuites pròpies i les
## resol `HeroWeaponLibrary.weapon_material()`.

const ROOT := "res://assets/models/hero_extra/"

## Àlies curt -> nom del fitxer GLB (sense extensió).
const MODELS := {
	&"pistol": "HE_PistolaPlom",
	&"pistol_homemade": "HE_PistolaCasolana",
	&"shotgun": "HE_EscopetaRovell",
	&"iron_bar": "HE_BarraFerro",
	&"baton": "HE_BatViolencia",
	&"voltage_arc": "HE_ArcVoltage",
	&"quitapenas": "HE_Quitapenas",
	&"terminal": "HE_ControlTerminal",
	&"hearth": "HE_Llar",
	&"cloth_drape": "HE_ClothDrape",
	&"tarp_fold": "HE_TarpFold",
	&"weeds": "HE_Weeds",
	&"paper_scatter": "HE_PaperScatter",
	&"cable_coil": "HE_CableCoil",
	&"leaning_panel": "HE_LeaningPanel",
	&"door_wood": "HE_DoorWood",
	&"door_grand": "HE_DoorGrand",
	&"door_metal": "HE_DoorMetal",
	&"door_heavy": "HE_DoorHeavy",
	&"manhole_hatch": "HE_ManholeHatch",
	&"crafting_bench": "HE_CraftingBench",
}

## Tipus que es poden escampar als passadissos i sales (HeroDressing).
const DRESSING_KINDS: Array[String] = [
	"paper_scatter", "cable_coil", "weeds", "cloth_drape", "tarp_fold", "leaning_panel", "hearth",
]

static var _scene_cache: Dictionary = {}


static func file_for(asset: String) -> String:
	return String(MODELS.get(StringName(asset), asset))


static func path_for(asset: String) -> String:
	return ROOT + file_for(asset) + ".glb"


static func has_asset(asset: String) -> bool:
	return FileAccess.file_exists(path_for(asset))


static func _load_scene(path: String) -> PackedScene:
	if _scene_cache.has(path):
		return _scene_cache[path]
	if not ResourceLoader.exists(path):
		push_warning("HeroExtraAssets: falta el model %s" % path)
		return null
	var ps := load(path) as PackedScene
	_scene_cache[path] = ps
	return ps


## Substitueix cada material `MAT_*` pel de la biblioteca de materials del món.
static func apply_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for i in range(mi.mesh.get_surface_count()):
				var src := mi.mesh.surface_get_material(i)
				if src == null:
					continue
				var mat_name := String(src.resource_name)
				if mat_name.is_empty():
					continue
				var mat := HeroWeaponLibrary.weapon_material(mat_name)
				if mat == null:
					mat = BrutalistMaterialLibrary.get_material(mat_name)
				if mat == null:
					mat = HeroMaterialLibrary.get_material(mat_name)
				if mat != null:
					mi.set_surface_override_material(i, mat)
	for child in node.get_children():
		apply_materials(child)


## Instancia el GLB amb materials resolts (sense posicionar).
static func make(asset: String) -> Node3D:
	var ps := _load_scene(path_for(asset))
	if ps == null:
		return null
	var inst := ps.instantiate() as Node3D
	if inst == null:
		return null
	apply_materials(inst)
	AnimatedScreens.attach(inst)
	return inst


## Instancia l'asset amb un embolcall com `MansionAssets`: `pos` a l'origen del
## prop, gir Y en graus, escala i col·lisió opcional per AABB.
static func spawn(parent: Node, asset: String, pos: Vector3, yaw_deg: float = 0.0,
		scale_f: float = 1.0, collide: bool = false, node_name: String = "") -> Node3D:
	var inst := make(asset)
	if inst == null:
		return null
	var display := file_for(asset)
	inst.name = node_name if not node_name.is_empty() else "Hero_" + display
	var wrapper := Node3D.new()
	wrapper.name = inst.name
	parent.add_child(wrapper)
	wrapper.position = pos
	wrapper.rotation_degrees.y = yaw_deg
	wrapper.scale = Vector3.ONE * scale_f
	inst.position = Vector3.ZERO
	inst.rotation_degrees = Vector3.ZERO
	inst.scale = Vector3.ONE
	wrapper.add_child(inst)
	wrapper.set_meta(&"fib_asset", true)
	if collide:
		var aabb := MansionAssets.local_aabb(inst)
		if aabb.size.length_squared() > 0.0001:
			PropCollision.add_for_prop(wrapper, aabb, display)
	# Teles (HE_TarpFold...) i llars onejen/cremen com la resta de kits; el
	# foc de la llar el gestiona AmbientLife, que hi afegeix brases a mà.
	AMBIENT_FX.attach_piece(wrapper, display, asset != "hearth")
	return wrapper

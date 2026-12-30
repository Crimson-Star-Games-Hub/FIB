extends RefCounted
## Carregador dels models de Blender dels pickups d'objectes
## (`assets/models/item_pickups/`, generats amb
## `assets/models/item_pickups_source/build_pickup_assets.py`).
##
## Els GLB porten materials de rol (`MAT_PickupGlass`, `MAT_PickupLabel`,
## `MAT_PickupBody`...) que `item_pickup_visuals.gd` substitueix per la paleta
## PBR de cada objecte (color, metall, rugositat i transparència). Així una
## mateixa ampolla de vi serveix per al vi blanc i el negre canviant només la
## paleta.

const ROOT := "res://assets/models/item_pickups/"

## Àlies d'asset -> fitxer GLB (sense extensió).
const MODELS := {
	&"wine_bottle": "PK_WineBottle",
	&"beer_bottle": "PK_BeerBottle",
	&"champagne_bottle": "PK_ChampagneBottle",
	&"liquor_bottle": "PK_LiquorBottle",
	&"caviar_tin": "PK_CaviarTin",
	&"meat_plate": "PK_MeatPlate",
	&"chocolate_box": "PK_ChocolateBox",
	&"empty_bottle": "PK_EmptyBottle",
	&"crushed_can": "PK_CrushedCan",
	&"wet_paper": "PK_WetPaper",
	&"contract_note": "PK_ContractNote",
	&"paper_note": "PK_PaperNote",
	&"coin_pile": "PK_CoinPile",
	&"dirty_rag": "PK_DirtyRag",
	&"dead_battery": "PK_DeadBattery",
	&"broken_cup": "PK_BrokenCup",
	&"ammo_box": "PK_AmmoBox",
	&"bandage": "PK_Bandage",
	&"battery": "PK_Battery",
	&"chalk": "PK_Chalk",
	&"cheese": "PK_Cheese",
	&"crucifix": "PK_Crucifix",
	&"eggs": "PK_Eggs",
	&"first_aid": "PK_FirstAid",
	&"leather": "PK_Leather",
	&"milk": "PK_Milk",
	&"plastic": "PK_Plastic",
	&"powder": "PK_Powder",
	&"radio": "PK_Radio",
	&"ration": "PK_Ration",
	&"remedy": "PK_Remedy",
	&"scrap_iron": "PK_ScrapIron",
	&"scrap_mix": "PK_ScrapMix",
	&"screws": "PK_Screws",
	&"sentinel_core": "PK_SentinelCore",
	&"shells": "PK_Shells",
	&"toolbox": "PK_Toolbox",
	&"vegetables": "PK_Vegetables",
	&"generic_parcel": "PK_GenericParcel",
}

static var _scene_cache: Dictionary = {}


static func file_for(asset: String) -> String:
	return String(MODELS.get(StringName(asset), ""))


static func path_for(asset: String) -> String:
	var file := file_for(asset)
	return ROOT + file + ".glb" if not file.is_empty() else ""


static func has_asset(asset: String) -> bool:
	var path := path_for(asset)
	return not path.is_empty() and ResourceLoader.exists(path)


static func _load_scene(path: String) -> PackedScene:
	if _scene_cache.has(path):
		return _scene_cache[path]
	if not ResourceLoader.exists(path):
		push_warning("ItemPickupAssets: falta el model %s" % path)
		return null
	var ps := load(path) as PackedScene
	_scene_cache[path] = ps
	return ps


## Instancia el GLB del pickup amb origen a la base (postura de repòs).
static func make(asset: String) -> Node3D:
	var path := path_for(asset)
	if path.is_empty():
		return null
	var ps := _load_scene(path)
	if ps == null:
		return null
	var inst := ps.instantiate() as Node3D
	if inst == null:
		return null
	inst.name = "PickupModel"
	inst.position = Vector3.ZERO
	inst.rotation = Vector3.ZERO
	return inst

extends RefCounted
## Carregador dels models dels objectes solts (`assets/models/item_pickups/`),
## generats amb `assets/models/furniture_source/furn_pickups.py`. Tenen la base
## a y = 0 i la mida real.

const ROOT := "res://assets/models/item_pickups/"

## Àlies d'asset -> fitxer GLB (sense extensió).
const MODELS := {
	&"wine_bottle": "PK_WineBottle",
	&"white_wine": "PK_WineWhite",
	&"beer_bottle": "PK_BeerBottle",
	&"champagne_bottle": "PK_ChampagneBottle",
	&"cognac_bottle": "PK_Cognac",
	&"whisky_bottle": "PK_Whisky",
	&"vodka_bottle": "PK_Vodka",
	&"milk_can": "PK_MilkCan",
	&"caviar_tin": "PK_CaviarTin",
	&"meat_plate": "PK_MeatPlate",
	&"chocolate_box": "PK_ChocolateBox",
	&"eggs": "PK_Eggs",
	&"cheese": "PK_Cheese",
	&"vegetables": "PK_Vegetables",
	&"ration": "PK_Ration",
	&"first_aid_kit": "PK_FirstAidKit",
	&"bandage": "PK_Bandage",
	&"home_remedy": "PK_HomeRemedy",
	&"tiza_dose": "PK_Tiza",
	&"bullets": "PK_Bullets",
	&"shells": "PK_Shells",
	&"car_battery": "PK_CarBattery",
	&"gunpowder": "PK_Gunpowder",
	&"scrap_iron": "PK_ScrapIron",
	&"scrap_metal": "PK_ScrapMetal",
	&"screws": "PK_Screws",
	&"repair_kit": "PK_RepairKit",
	&"plastic_waste": "PK_PlasticWaste",
	&"leather_roll": "PK_Leather",
	&"empty_bottle": "PK_EmptyBottle",
	&"crushed_can": "PK_CrushedCan",
	&"wet_paper": "PK_WetPaper",
	&"dirty_rag": "PK_DirtyRag",
	&"dead_battery": "PK_DeadBattery",
	&"broken_cup": "PK_BrokenCup",
	&"contract_note": "PK_ContractNote",
	&"password_note": "PK_PaperNote",
	# El registre de l'Almacén: un document de paper, però enquadernat.
	&"paper_note": "PK_Ledger",
	&"coin_pile": "PK_CoinPile",
	&"field_radio": "PK_FieldRadio",
	&"sentinel_core": "PK_SentinelCore",
	&"orbital_key": "PK_OrbitalKey",
	&"crucifix": "PK_Crucifix",
	&"lock_picks": "PK_LockPicks",
	&"fuel_can": "PK_FuelCan",
	&"engine_belt": "PK_EngineBelt",
	&"motel_key_3": "PK_MotelKey3",
	&"motel_key_6": "PK_MotelKey6",
	&"folded_clothes": "PK_FoldedClothes",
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

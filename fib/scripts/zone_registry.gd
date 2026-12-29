class_name ZoneRegistry
extends RefCounted
## Registre central dels títols de les escenes 3D.
##
## D'aquí surten el títol emergent d'entrar per primer cop a una zona
## (`ZoneTitleOverlay`) i els títols de les targetes de partida (`SaveGame`).
## Els textos són a la fitxa de cada ubicació (`scripts/locations/<id>.gd`).

const LocationRegistryScript := preload("res://scripts/locations/location_registry.gd")

## Títols grans del títol emergent (majúscules, estil cinema).
static var TITLES: Dictionary = LocationRegistryScript.table("scene", "title")

## Títols descriptius per a les ranures de partida (estil frase).
static var CARD_TITLES: Dictionary = LocationRegistryScript.table("scene", "card_title")

static var HOUSE_SCENE: String = LocationRegistryScript.by_id("casa_raso").scene


## Títol gran per a l'escena. Les cases comparteixen escena i reben el títol
## de la casa concreta (`HouseRegistry`) si se'ls passa l'id.
static func title_for_scene(scene_path: String, house_id: StringName = &"") -> String:
	if scene_path == HOUSE_SCENE and house_id != &"" \
			and HouseRegistry.has_house(house_id):
		return HouseRegistry.interior_title(house_id)
	return String(TITLES.get(scene_path, ""))


## Clau persistent del títol emergent: una per escena (o una per casa).
static func zone_key(scene_path: String, house_id: StringName = &"") -> String:
	if scene_path == HOUSE_SCENE and house_id != &"" and HouseRegistry.has_house(house_id):
		return HOUSE_SCENE + ":" + String(house_id)
	return scene_path


## Títol per a les targetes de partida; si l'escena és desconeguda, en deriva
## un de llegible a partir del nom del fitxer.
static func card_title(scene_path: String) -> String:
	if CARD_TITLES.has(scene_path):
		return String(CARD_TITLES[scene_path])
	if scene_path.is_empty():
		return "-"
	return scene_path.get_file().get_basename().capitalize()

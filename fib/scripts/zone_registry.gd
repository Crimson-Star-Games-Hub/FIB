class_name ZoneRegistry
extends RefCounted
## Registre central dels títols de les escenes 3D.
##
## És l'única font de veritat per al títol emergent que surt en entrar per
## primera vegada a una zona (`ZoneTitleOverlay`) i per als títols de les
## targetes de la pantalla de partides (`SaveGame`). Les rutes d'escena són
## aquí i no s'escampen literals pels scripts.

## Títols grans del títol emergent (majúscules, estil cinema).
const TITLES := {
	"res://scenes/main.tscn": "EL BANQUET",
	"res://scenes/game.tscn": "HOSPITAL CENTRAL",
	"res://scenes/raso.tscn": "EL RASO",
	"res://scenes/ajuntament.tscn": "AJUNTAMENT DE EL RASO",
	"res://scenes/clavegueram.tscn": "CLAVEGUERAM DE EL RASO",
	"res://scenes/bunker.tscn": "BÚNKER DE L'INHIBIDOR",
	"res://scenes/motel.tscn": "MOTEL",
	"res://scenes/esglesia.tscn": "ESGLÉSIA DE EL RASO",
	"res://scenes/catacumbes.tscn": "CATACUMBES",
	"res://scenes/casa_raso.tscn": "CASA DE EL RASO",
	"res://scenes/fabrica_conserves.tscn": "CONSERVES DEL MAR",
	"res://scenes/fabrica_hierros.tscn": "HIERROS DEL MAR",
	"res://scenes/fabrica_textiles.tscn": "TEXTILES RUIZ",
	"res://scenes/platja_naufragi.tscn": "PLATJA DEL NAUFRAGI",
	"res://scenes/camp_vandals.tscn": "CAMP DELS VÀNDALOS",
	"res://scenes/caos_arrabal.tscn": "CIUDAD CAOS",
	"res://scenes/caos_casco.tscn": "CASCO VIEJO",
	"res://scenes/caos_caridad.tscn": "HOSPITAL DE LA CARIDAD",
	"res://scenes/caos_coso.tscn": "EL COSO",
	"res://scenes/caos_ensanche.tscn": "EL ENSANCHE",
	"res://scenes/caos_embajada.tscn": "EMBAJADA DE LA CONFEDERACIÓN DEL EBRO",
	"res://scenes/caos_estacion.tscn": "LA ESTACIÓN",
	"res://scenes/caos_almacen.tscn": "ALMACÉN DE LA ESTACIÓN",
}

## Títols descriptius per a les ranures de partida (estil frase).
const CARD_TITLES := {
	"res://scenes/main.tscn": "Mansió · El Banquet",
	"res://scenes/game.tscn": "Hospital Central",
	"res://scenes/raso.tscn": "El Raso",
	"res://scenes/ajuntament.tscn": "Ajuntament de El Raso",
	"res://scenes/clavegueram.tscn": "Clavegueram de El Raso",
	"res://scenes/bunker.tscn": "Búnker de l'Inhibidor",
	"res://scenes/motel.tscn": "Motel de El Raso",
	"res://scenes/esglesia.tscn": "Església de El Raso",
	"res://scenes/catacumbes.tscn": "Catacumbes",
	"res://scenes/casa_raso.tscn": "Casa de El Raso",
	"res://scenes/fabrica_conserves.tscn": "Conserves del Mar",
	"res://scenes/fabrica_hierros.tscn": "Hierros del Mar",
	"res://scenes/fabrica_textiles.tscn": "Textiles Ruiz",
	"res://scenes/platja_naufragi.tscn": "Platja del Naufragi",
	"res://scenes/camp_vandals.tscn": "Camp dels Vàndalos",
	"res://scenes/caos_arrabal.tscn": "Ciudad Caos · El Arrabal",
	"res://scenes/caos_casco.tscn": "Ciudad Caos · El Casco Viejo",
	"res://scenes/caos_caridad.tscn": "Ciudad Caos · Hospital de la Caridad",
	"res://scenes/caos_coso.tscn": "Ciudad Caos · El Coso",
	"res://scenes/caos_ensanche.tscn": "Ciudad Caos · El Ensanche",
	"res://scenes/caos_embajada.tscn": "Ciudad Caos · Embaixada de la CdE",
	"res://scenes/caos_estacion.tscn": "Ciudad Caos · La Estación",
	"res://scenes/caos_almacen.tscn": "Ciudad Caos · Almacén de la Estación",
}

const HOUSE_SCENE := "res://scenes/casa_raso.tscn"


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

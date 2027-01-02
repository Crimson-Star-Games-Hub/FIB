class_name FreeTravel
extends RefCounted
## Viatge de trampes (F1): a qualsevol lloc, des de qualsevol lloc, sense gastar res ni passar hores.
## Amb `GameState.cheat_free_travel`, el mapa el fa servir en lloc dels viatges normals.

const PDATA := preload("res://scripts/provincial_map_data.gd")
const Registry := preload("res://scripts/locations/location_registry.gd")
## La introducció és una missió a part, amb un altre personatge: no s'hi entra ni se'n surt així.
const INTRO := "mansion"


## Viatge a un lloc del mapa. Retorna el mateix que `Caravan.depart()`: `ok`, `reason`, `scene_path` i `title`.
static func to_place(from_id: StringName, to_id: StringName) -> Dictionary:
	if not PDATA.has_location(to_id) or from_id == to_id:
		return {"ok": false, "reason": "Ja hi ets."}
	GameState.discover_provincial_location(to_id)
	GameState.set_pending_arrival(PDATA.travel_arrival(from_id, to_id))
	var data := PDATA.location(to_id)
	return {"ok": true, "reason": "", "scene_path": SceneTransitions.scene_path(PDATA.entry_scene(to_id)),
		"title": String(data["travel_title"])}


## Totes les escenes on es pot anar: districtes i interiors.
static func scenes() -> Array:
	return Registry.all().filter(func(def) -> bool: return def.id != INTRO)


## Deixa a punt l'arribada a una escena qualsevol. Retorna el mateix que `to_place()`.
static func to_scene(id: String) -> Dictionary:
	var def := Registry.by_id(id)
	if def == null or id == INTRO:
		return {"ok": false, "reason": "Aquest lloc no existeix."}
	if GameState.first_mission:
		return {"ok": false, "reason": "A la introducció no es pot: comença una partida nova des del menú."}
	var arrival := def.default_arrival
	if arrival == &"" and not def.arrivals.is_empty():
		arrival = StringName(def.arrivals.keys()[0])
	if GameState.current_house == &"":
		GameState.set_current_house(HouseRegistry.default_id())
	GameState.set_pending_arrival(arrival)
	return {"ok": true, "reason": "", "scene_path": def.scene, "title": scene_name(def)}


static func scene_name(def) -> String:
	return String(def.card_title if def.card_title != "" else def.title)


## Descobreix tots els llocs del mapa. Retorna quants n'hi ha de nous.
static func discover_all() -> int:
	return PDATA.ORDER.filter(func(id: StringName) -> bool: return GameState.discover_provincial_location(id)).size()

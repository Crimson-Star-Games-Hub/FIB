class_name ProvincialMapData
extends RefCounted
## Dades del **mapa provincial** de FIB: les cinc ubicacions actuals
## (Naufragi, El Raso, Campament Vándalo, Ciudad Caos i Granada), les rutes que les
## uneixen i el cost de cada viatge en racions.
##
## És l'única font de veritat per al mapa provincial (`MapScreen` /
## `ProvincialMap`), per a l'estat persistent de `GameState` i per al viatge
## ràpid. Els noms visibles són els que es mostren al plànol provincial.

const LocationRegistryScript := preload("res://scripts/locations/location_registry.gd")

const LOCATION_RASO := &"raso"
const LOCATION_NAUFRAGI := &"naufragi"
const LOCATION_CAMP := &"camp_vandals"
const LOCATION_CAOS := &"ciudad_caos"
const LOCATION_GRANADA := &"granada"

## Ordre geogràfic d'oest a est (nord a dalt, est a la dreta).
const ORDER: Array[StringName] = [
	LOCATION_CAMP,
	LOCATION_GRANADA,
	LOCATION_RASO,
	LOCATION_CAOS,
	LOCATION_NAUFRAGI,
]

## Ubicació coneguda des del primer moment: El Raso és el nucli del joc.
const STARTING_LOCATION := LOCATION_RASO

## Cost dels viatges de llarg abast amb la moneda de viatge (`ItemDB.racio()`).
const RATION_ID := &"racio"

const LOCATIONS := {
	LOCATION_NAUFRAGI: {
		"name": "Naufragi",
		"full_name": "Naufragi",
		"travel_title": "PLATJA DEL NAUFRAGI",
		"subtitle": "La cala del CSCL Europa",
		"description": "La costa on va encallar el CSCL Europa. La fita de pedra de la platja obre la ruta.",
		"discover_hint": "Arriba a la fita de pedra de la Platja del Naufragi.",
		"scene_id": "platja_naufragi",
		"map_id": "platja_naufragi",
		"x": 0.82,
		"y": 0.55,
	},
	LOCATION_RASO: {
		"name": "El Raso",
		"full_name": "El Raso",
		"travel_title": "EL RASO",
		"subtitle": "El poble i l'Hospital Central",
		"description": "El nucli del poble, l'hospital i el centre de les rutes de la província.",
		"discover_hint": "",
		"scene_id": "raso",
		"map_id": "raso",
		"x": 0.50,
		"y": 0.47,
	},
	LOCATION_CAMP: {
		"name": "Campament Vándalo",
		"full_name": "Campament Vándalo",
		"travel_title": "CAMP DELS VÀNDALOS",
		"subtitle": "La clariana del bosc de ponent",
		"description": "El campament amagat dels Vàndalos, al bosc de ponent d'El Raso.",
		"discover_hint": "Troba la porta del campament al camí de ponent d'El Raso.",
		"scene_id": "camp_vandals",
		"map_id": "camp_vandals",
		"x": 0.18,
		"y": 0.43,
	},
	LOCATION_CAOS: {
		"name": "Ciudad Caos",
		"full_name": "Ciudad Caos",
		"travel_title": "CIUDAD CAOS",
		"subtitle": "El Arrabal, la ciutat que no es va refer",
		"description": "L'antiga Múrcia, en ruïnes i en mans de ningú. El Arrabal n'és la porta d'entrada.",
		"discover_hint": "Arriba a El Arrabal després de la Successió.",
		"scene_id": "caos_arrabal",
		"map_id": "caos_arrabal",
		"x": 0.47,
		"y": 0.15,
	},
	LOCATION_GRANADA: {
		"name": "Granada",
		"full_name": "Granada",
		"travel_title": "GRANADA",
		"subtitle": "La capital del Tecnat d'Al-Andalus",
		"description": "Palaus plens de màquines a dalt i carrers blancs a baix. El Tecnat hi governa des de la Alhambra.",
		"discover_hint": "Acosta't a la Delegació del Tecnat, a l'Ensanche de Ciudad Caos.",
		"scene_id": "granada",
		"map_id": "granada",
		"x": 0.24,
		"y": 0.84,
	},
}

## Rutes del mapa provincial. El cost és en racions (`ItemDB.racio()`).
## La ruta directa entre el Naufragi i el Campament travessa la província i
## costa el mateix que fer escala a El Raso (2 racions).
const ROUTES := [
	{"id": &"raso_naufragi", "a": LOCATION_RASO, "b": LOCATION_NAUFRAGI, "cost": 1},
	{"id": &"raso_camp_vandals", "a": LOCATION_RASO, "b": LOCATION_CAMP, "cost": 1},
	{"id": &"naufragi_camp_vandals", "a": LOCATION_NAUFRAGI, "b": LOCATION_CAMP, "cost": 2},
	{"id": &"raso_ciudad_caos", "a": LOCATION_RASO, "b": LOCATION_CAOS, "cost": 2},
	{"id": &"ciudad_caos_granada", "a": LOCATION_CAOS, "b": LOCATION_GRANADA, "cost": 3},
]

## Arribada declarada a `SceneTransitions.ARRIVALS` per a cada viatge
## (origen > destí). Totes són punts segurs fora dels triggers de sortida.
const TRAVEL_ARRIVALS := {
	"raso>naufragi": &"fast_travel_naufragi",
	"naufragi>raso": &"raso_from_platja_naufragi",
	"raso>camp_vandals": &"camp_vandals_from_raso",
	"camp_vandals>raso": &"raso_from_camp_vandals",
	"naufragi>camp_vandals": &"camp_vandals_from_raso",
	"camp_vandals>naufragi": &"fast_travel_naufragi",
	"raso>ciudad_caos": &"fast_travel_caos",
	"naufragi>ciudad_caos": &"fast_travel_caos",
	"camp_vandals>ciudad_caos": &"fast_travel_caos",
	"ciudad_caos>raso": &"raso_from_ciudad_caos",
	"ciudad_caos>naufragi": &"fast_travel_naufragi",
	"ciudad_caos>camp_vandals": &"camp_vandals_from_raso",
	"raso>granada": &"fast_travel_granada",
	"naufragi>granada": &"fast_travel_granada",
	"camp_vandals>granada": &"fast_travel_granada",
	"ciudad_caos>granada": &"fast_travel_granada",
	"granada>raso": &"raso_from_ciudad_caos",
	"granada>naufragi": &"fast_travel_naufragi",
	"granada>camp_vandals": &"camp_vandals_from_raso",
	"granada>ciudad_caos": &"fast_travel_caos",
}


static func has_location(location_id: StringName) -> bool:
	return LOCATIONS.has(location_id)


static func location(location_id: StringName) -> Dictionary:
	return LOCATIONS.get(location_id, {})


static func display_name(location_id: StringName) -> String:
	return String(location(location_id).get("name", ""))


static func has_route(route_id: StringName) -> bool:
	return not route_by_id(route_id).is_empty()


static func route_by_id(route_id: StringName) -> Dictionary:
	for route in ROUTES:
		if StringName(route.get("id", &"")) == route_id:
			return route
	return {}


static func route_cost(route_id: StringName) -> int:
	return int(route_by_id(route_id).get("cost", 0))


## Rutes que queden obertes amb un conjunt d'ubicacions descobertes: una ruta
## existeix quan els dos extrems són descoberts.
static func route_ids_unlocked_by(discovered: Dictionary) -> Array[StringName]:
	var out: Array[StringName] = []
	for route in ROUTES:
		var a: StringName = StringName(route.get("a", &""))
		var b: StringName = StringName(route.get("b", &""))
		if bool(discovered.get(String(a), false)) and bool(discovered.get(String(b), false)):
			out.append(StringName(route.get("id", &"")))
	return out


## Cost mínim en racions entre dues ubicacions usant només les rutes obertes.
## Retorna -1 si no hi ha cap camí.
static func travel_cost(from_id: StringName, to_id: StringName, unlocked_routes: Dictionary) -> int:
	if not has_location(from_id) or not has_location(to_id):
		return -1
	if from_id == to_id:
		return 0
	var dist: Dictionary = {}
	for location_id in ORDER:
		dist[String(location_id)] = 1_000_000
	dist[String(from_id)] = 0
	var visited: Dictionary = {}
	while true:
		var current := ""
		var best := 1_000_000
		for location_id in ORDER:
			var key := String(location_id)
			if bool(visited.get(key, false)):
				continue
			if int(dist.get(key, 1_000_000)) < best:
				best = int(dist.get(key, 1_000_000))
				current = key
		if current.is_empty() or best >= 1_000_000:
			break
		visited[current] = true
		for route in ROUTES:
			var route_id := StringName(route.get("id", &""))
			if not bool(unlocked_routes.get(String(route_id), false)):
				continue
			var a := String(route.get("a", ""))
			var b := String(route.get("b", ""))
			var other := ""
			if a == current:
				other = b
			elif b == current:
				other = a
			if other.is_empty():
				continue
			var candidate := best + int(route.get("cost", 0))
			if candidate < int(dist.get(other, 1_000_000)):
				dist[other] = candidate
	var result := int(dist.get(String(to_id), 1_000_000))
	return result if result < 1_000_000 else -1


static func travel_arrival(from_id: StringName, to_id: StringName) -> StringName:
	return StringName(TRAVEL_ARRIVALS.get("%s>%s" % [String(from_id), String(to_id)], &""))


## Ubicació provincial corresponent a un mapa local de `MapScreen.MAPS`.
static func location_for_map_id(map_id: String) -> StringName:
	var def := LocationRegistryScript.by_id(map_id)
	return def.provincial if def != null else &""


## Ubicació provincial corresponent a una ruta d'escena.
static func location_for_scene_path(scene_path: String) -> StringName:
	var def := LocationRegistryScript.by_scene(scene_path)
	return def.provincial if def != null else &""


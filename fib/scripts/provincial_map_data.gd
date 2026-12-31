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
const LOCATION_ZARAGOZA := &"zaragoza"
const LOCATION_PUERTO_HUNDIDO := &"puerto_hundido"
const LOCATION_M_ZERO := &"m_zero"
const LOCATION_BARCELONA := &"barcelona"

## Ordre geogràfic d'oest a est (nord a dalt, est a la dreta).
const ORDER: Array[StringName] = [
	LOCATION_CAMP,
	LOCATION_RASO,
	LOCATION_CAOS,
	LOCATION_NAUFRAGI,
	LOCATION_GRANADA,
	LOCATION_ZARAGOZA,
	LOCATION_PUERTO_HUNDIDO,
	LOCATION_M_ZERO,
	LOCATION_BARCELONA,
]

## Ubicació coneguda des del primer moment: El Raso és el nucli del joc.
const STARTING_LOCATION := LOCATION_RASO

## Cost dels viatges de llarg abast amb la moneda de viatge (`ItemDB.racio()`).
const RATION_ID := &"racio"

## Províncies del mapa GLOBAL. Cada una té una ciutat al centre (`capital`), que és el node
## que es veu al mapa global; els altres llocs només surten al mapa de la seva província.
## `x`, `y`: posició dins del mapa global, de 0 a 1. `coast`: hi ha mar a llevant.
## Per afegir un lloc a una província n'hi ha prou amb una fila a `LOCATIONS` i una a `ROUTES`.
const PROVINCES := {
	&"ciudad_caos": {"name": "Província de Ciudad Caos", "subtitle": "Costa de llevant", "capital": LOCATION_CAOS, "x": 0.649, "y": 0.746, "coast": true},
	&"granada": {"name": "Província de Granada", "subtitle": "Terres del Tecnat d'Al-Andalus", "capital": LOCATION_GRANADA, "x": 0.457, "y": 0.849, "coast": false},
	&"zaragoza": {"name": "Província de Zaragoza", "subtitle": "Terres de la Confederació de l'Ebre", "capital": LOCATION_ZARAGOZA, "x": 0.668, "y": 0.276, "coast": false},
	&"puerto_hundido": {"name": "Província de Puerto Hundido", "subtitle": "Terres inundades de llevant", "capital": LOCATION_PUERTO_HUNDIDO, "x": 0.695, "y": 0.555, "coast": true},
	&"m_zero": {"name": "Província de M-Zero", "subtitle": "Terres de la Segona Gran Horda", "capital": LOCATION_M_ZERO, "x": 0.452, "y": 0.433, "coast": false},
	&"barcelona": {"name": "Província de Barcelona", "subtitle": "Costa que ningú no governa", "capital": LOCATION_BARCELONA, "x": 0.880, "y": 0.300, "coast": true},
}

const LOCATIONS := {
	LOCATION_NAUFRAGI: {
		"province": &"ciudad_caos",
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
		"province": &"ciudad_caos",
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
		"province": &"ciudad_caos",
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
		"province": &"ciudad_caos",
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
		"province": &"granada",
		"name": "Granada",
		"full_name": "Granada",
		"travel_title": "GRANADA",
		"subtitle": "La capital del Tecnat d'Al-Andalus",
		"description": "Palaus plens de màquines a dalt i carrers blancs a baix. El Tecnat hi governa des de la Alhambra.",
		"discover_hint": "Acosta't a la Delegació del Tecnat, a l'Ensanche de Ciudad Caos.",
		"scene_id": "granada",
		"map_id": "granada",
		"x": 0.50,
		"y": 0.45,
	},
	LOCATION_ZARAGOZA: {
		"province": &"zaragoza",
		"name": "Zaragoza",
		"full_name": "Zaragoza",
		"travel_title": "ZARAGOZA",
		"subtitle": "La capital de la Confederació de l'Ebre",
		"description": "Formigó, torns i aigua racionada a l'ombra del Pilar. Aquí es reuneix l'Assemblea de la Confederació.",
		"discover_hint": "Acosta't a l'Embaixada de la Confederació, a l'Ensanche de Ciudad Caos.",
		"scene_id": "zaragoza",
		"map_id": "zaragoza",
		"x": 0.50,
		"y": 0.45,
	},
	LOCATION_PUERTO_HUNDIDO: {
		"province": &"puerto_hundido",
		"name": "Puerto Hundido",
		"full_name": "Puerto Hundido",
		"travel_title": "PUERTO HUNDIDO",
		"subtitle": "La ciutat que la mar es va quedar",
		"description": "L'antiga València, amb els carrers fets canals. Ningú no hi mana: la Horda i la Confederació se la miren de reüll.",
		"discover_hint": "Ves a les vies de llevant de La Estación, a Ciudad Caos.",
		"scene_id": "puerto_hundido",
		"map_id": "puerto_hundido",
		"x": 0.50,
		"y": 0.45,
	},
	LOCATION_M_ZERO: {
		"province": &"m_zero",
		"name": "M-Zero",
		"full_name": "M-Zero",
		"travel_title": "M-ZERO",
		"subtitle": "La capital de la Segona Gran Horda",
		"description": "L'antic Madrid. La Horda hi desfila entre trofeus fins a la vora del cràter.",
		"discover_hint": "Acosta't als corrals de la Horda de La Estación, a Ciudad Caos.",
		"scene_id": "m_zero",
		"map_id": "m_zero",
		"x": 0.50,
		"y": 0.45,
	},
	LOCATION_BARCELONA: {
		"province": &"barcelona",
		"name": "Barcelona",
		"full_name": "Barcelona",
		"travel_title": "BARCELONA",
		"subtitle": "La cruïlla que ningú no governa",
		"description": "La Confederació en té un carrer i el Sindicat Comercial, un altre. La resta és de qui hi arriba primer.",
		"discover_hint": "Arriba al Dique de Puerto Hundido, d'on surten els vaixells.",
		"scene_id": "barcelona",
		"map_id": "barcelona",
		"x": 0.50,
		"y": 0.45,
	},
}

## Rutes. Les que uneixen dues províncies surten al mapa global; les altres, al provincial.
## El cost és en racions (`ItemDB.racio()`).
## La ruta directa entre el Naufragi i el Campament travessa la província i
## costa el mateix que fer escala a El Raso (2 racions).
const ROUTES := [
	{"id": &"raso_naufragi", "a": LOCATION_RASO, "b": LOCATION_NAUFRAGI, "cost": 1},
	{"id": &"raso_camp_vandals", "a": LOCATION_RASO, "b": LOCATION_CAMP, "cost": 1},
	{"id": &"naufragi_camp_vandals", "a": LOCATION_NAUFRAGI, "b": LOCATION_CAMP, "cost": 2},
	{"id": &"raso_ciudad_caos", "a": LOCATION_RASO, "b": LOCATION_CAOS, "cost": 2},
	{"id": &"ciudad_caos_granada", "a": LOCATION_CAOS, "b": LOCATION_GRANADA, "cost": 3},
	{"id": &"ciudad_caos_zaragoza", "a": LOCATION_CAOS, "b": LOCATION_ZARAGOZA, "cost": 4},
	{"id": &"ciudad_caos_puerto_hundido", "a": LOCATION_CAOS, "b": LOCATION_PUERTO_HUNDIDO, "cost": 3},
	{"id": &"ciudad_caos_m_zero", "a": LOCATION_CAOS, "b": LOCATION_M_ZERO, "cost": 4},
	{"id": &"puerto_hundido_barcelona", "a": LOCATION_PUERTO_HUNDIDO, "b": LOCATION_BARCELONA, "cost": 3},
	{"id": &"zaragoza_barcelona", "a": LOCATION_ZARAGOZA, "b": LOCATION_BARCELONA, "cost": 3},
]

## Arribada de cada destinació, vingui d'on vingui. Totes són punts segurs fora dels passos.
const ARRIVALS := {
	LOCATION_NAUFRAGI: &"fast_travel_naufragi",
	LOCATION_RASO: &"raso_from_ciudad_caos",
	LOCATION_CAMP: &"camp_vandals_from_raso",
	LOCATION_CAOS: &"fast_travel_caos",
	LOCATION_GRANADA: &"fast_travel_granada",
	LOCATION_ZARAGOZA: &"fast_travel_zaragoza",
	LOCATION_PUERTO_HUNDIDO: &"fast_travel_puerto_hundido",
	LOCATION_M_ZERO: &"fast_travel_m_zero",
	LOCATION_BARCELONA: &"fast_travel_barcelona",
}
## Excepcions (origen > destí): a El Raso s'hi entra pel costat d'on es ve.
const TRAVEL_ARRIVALS := {
	"naufragi>raso": &"raso_from_platja_naufragi",
	"camp_vandals>raso": &"raso_from_camp_vandals",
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
	return StringName(TRAVEL_ARRIVALS.get("%s>%s" % [String(from_id), String(to_id)], ARRIVALS.get(to_id, &"")))


static func province_of(location_id: StringName) -> StringName:
	return StringName(location(location_id).get("province", &""))


static func capital_of(province_id: StringName) -> StringName:
	return StringName((PROVINCES.get(province_id, {}) as Dictionary).get("capital", &""))


## Llocs d'una província, en l'ordre del mapa.
static func locations_in(province_id: StringName) -> Array[StringName]:
	return ORDER.filter(func(id: StringName) -> bool: return province_of(id) == province_id)


## Nodes del mapa global: la capital de cada província.
static func capitals() -> Array[StringName]:
	var out: Array[StringName] = []
	for province_id: StringName in PROVINCES:
		out.append(capital_of(province_id))
	return out


## Cert si la ruta va d'una província a una altra.
static func is_global_route(route: Dictionary) -> bool:
	return province_of(route.get("a", &"")) != province_of(route.get("b", &""))


## Ubicació provincial corresponent a un mapa local de `MapScreen.MAPS`.
static func location_for_map_id(map_id: String) -> StringName:
	var def := LocationRegistryScript.by_id(map_id)
	return def.provincial if def != null else &""


## Ubicació provincial corresponent a una ruta d'escena.
static func location_for_scene_path(scene_path: String) -> StringName:
	var def := LocationRegistryScript.by_scene(scene_path)
	return def.provincial if def != null else &""


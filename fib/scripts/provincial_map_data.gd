class_name ProvincialMapData
extends RefCounted
## Dades dels **mapes provincial i global**: províncies, llocs, distàncies i cost en racions d'anar a peu.
## No hi ha rutes. Dins d'una província es va a peu a qualsevol lloc descobert; d'una a una altra, no
## (`Caravan`).
##
## És l'única font de veritat per al mapa provincial (`MapScreen` /
## `ProvincialMap`), per a l'estat persistent de `GameState` i per al viatge
## ràpid. Els noms visibles són els que es mostren al plànol provincial.

const LocationRegistryScript := preload("res://scripts/locations/location_registry.gd")

const BACKDROP := preload("res://scripts/map_backdrop.gd")

const LOCATION_RASO := &"raso"
const LOCATION_NAUFRAGI := &"naufragi"
const LOCATION_CAMP := &"camp_vandals"
const LOCATION_CAOS := &"ciudad_caos"
const LOCATION_VENTA := &"venta_contador"
const LOCATION_GRANADA := &"granada"
const LOCATION_ZARAGOZA := &"zaragoza"
const LOCATION_PUERTO_HUNDIDO := &"puerto_hundido"
const LOCATION_M_ZERO := &"m_zero"
const LOCATION_BARCELONA := &"barcelona"
const LOCATION_HOSPITAL_UNIVERSITARI := &"hospital_universitari"

## Ordre geogràfic d'oest a est (nord a dalt, est a la dreta).
const ORDER: Array[StringName] = [
	LOCATION_VENTA,
	LOCATION_CAMP,
	LOCATION_RASO,
	LOCATION_CAOS,
	LOCATION_NAUFRAGI,
	LOCATION_GRANADA,
	LOCATION_ZARAGOZA,
	LOCATION_PUERTO_HUNDIDO,
	LOCATION_M_ZERO,
	LOCATION_HOSPITAL_UNIVERSITARI,
	LOCATION_BARCELONA,
]

## Ubicació coneguda des del primer moment: El Raso és el nucli del joc.
const STARTING_LOCATION := LOCATION_RASO

## Moneda dels viatges a peu (`ItemDB.racio()`).
const RATION_ID := &"racio"

## Províncies del mapa GLOBAL. Cada una té una ciutat al centre (`capital`), que és el node
## que es veu al mapa global; els altres llocs només surten al mapa de la seva província.
## `x`, `y`: posició dins del mapa global, de 0 a 1. `coast`: hi ha mar a llevant.
## Per afegir un lloc a una província n'hi ha prou amb una fila a `LOCATIONS` i una a `ARRIVALS`.
const PROVINCES := {
	&"ciudad_caos": {"name": "Província de Ciudad Caos", "subtitle": "Costa de llevant", "capital": LOCATION_CAOS, "x": 0.649, "y": 0.746, "coast": true},
	&"granada": {"name": "Província de Granada", "subtitle": "Terres del Tecnat d'Al-Andalus", "capital": LOCATION_GRANADA, "x": 0.457, "y": 0.849, "coast": false},
	&"zaragoza": {"name": "Província de Zaragoza", "subtitle": "Terres de la Confederació de l'Ebre", "capital": LOCATION_ZARAGOZA, "x": 0.668, "y": 0.276, "coast": false},
	&"puerto_hundido": {"name": "Província de Puerto Hundido", "subtitle": "Terres inundades de llevant", "capital": LOCATION_PUERTO_HUNDIDO, "x": 0.695, "y": 0.555, "coast": true},
	&"m_zero": {"name": "Província de M-Zero", "subtitle": "Terres de la Segona Gran Horda", "capital": LOCATION_M_ZERO, "x": 0.452, "y": 0.433, "coast": false},
	&"barcelona": {"name": "Província de Barcelona", "subtitle": "Costa que ningú no governa", "capital": LOCATION_BARCELONA, "x": 0.880, "y": 0.300, "coast": true},
}

## Camps opcionals d'un lloc que queda lluny de la seva capital:
##   - `global`: on és de debò, en coordenades del mapa global. Les distàncies es mesuren des d'allà. Al mapa global
##     no hi surt: només hi ha les capitals, i els altres llocs es trien al mapa de la seva província.
##   - `stop`: cert si hi para la caravana, com a les capitals.
const LOCATIONS := {
	LOCATION_VENTA: {
		"province": &"ciudad_caos",
		"name": "Venta del Contador",
		"full_name": "Venta del Contador",
		"travel_title": "VENTA DEL CONTADOR",
		"subtitle": "El port, a mig camí de Granada",
		"description": "Una casa de parets blanques al capdamunt del port. Qui va de Ciudad Caos a Granada hi fa nit.",
		"discover_hint": "Pregunta per on passa qui va de Ciudad Caos a Granada.",
		"scene_id": "venta_contador",
		"map_id": "venta_contador",
		"x": 0.12,
		"y": 0.84,
		"global": Vector2(0.553, 0.7975),
		"stop": true,
	},
	LOCATION_NAUFRAGI: {
		"province": &"ciudad_caos",
		"name": "Naufragi",
		"full_name": "Naufragi",
		"travel_title": "PLATJA DEL NAUFRAGI",
		"subtitle": "La cala del CSCL Europa",
		"description": "La costa on va encallar el CSCL Europa. Una fita de pedra marca el camí.",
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
		"description": "El nucli del poble, l'hospital i el centre de la província.",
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
		"discover_hint": "Segueix la carretera de llevant d'El Raso fins a El Arrabal.",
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
		"discover_hint": "Mira les taquilles de La Estación, a Ciudad Caos, o demana als Barons qui comercia amb el riu.",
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
	LOCATION_HOSPITAL_UNIVERSITARI: {
		"province": &"barcelona",
		"name": "Hospital Universitari",
		"full_name": "Hospital Universitari de Terrassa",
		"travel_title": "HOSPITAL UNIVERSITARI DE TERRASSA",
		"subtitle": "El Consorci Sanitari, entre Terrassa i Sabadell",
		"description": "L'hospital universitari del carrer de Torrebonica, a mig camí entre Terrassa i Sabadell.",
		"discover_hint": "",
		"scene_id": "hospital_universitari",
		"map_id": "hospital_universitari",
		"x": 0.34,
		"y": 0.30,
	},
}

## Els costos surten de la distància en línia recta, no d'una llista de rutes. A peu només es va d'un lloc
## a un altre de la mateixa província, i es paga amb racions: tantes per unitat de mapa. Una província és
## més llarga de nord a sud que el dibuix.
const LOCAL_RATE := 3.0
const LOCAL_STRETCH := 1.6
## Quilòmetres per unitat del mapa global (alçada de la península = 1) i del d'una província.
const KM_GLOBAL := 870.0
const KM_LOCAL := 60.0
## Quilòmetres que es fan amb una ració, per als llocs amb posició global pròpia.
const KM_PER_RATION := 20.0

## Arribada de cada destinació, vingui d'on vingui. Totes són punts segurs fora dels passos.
const ARRIVALS := {
	LOCATION_VENTA: &"fast_travel_venta_contador",
	LOCATION_NAUFRAGI: &"fast_travel_naufragi",
	LOCATION_RASO: &"raso_from_ciudad_caos",
	LOCATION_CAMP: &"camp_vandals_from_raso",
	LOCATION_CAOS: &"fast_travel_caos",
	LOCATION_GRANADA: &"fast_travel_granada",
	LOCATION_ZARAGOZA: &"fast_travel_zaragoza",
	LOCATION_PUERTO_HUNDIDO: &"fast_travel_puerto_hundido",
	LOCATION_M_ZERO: &"fast_travel_m_zero",
	LOCATION_BARCELONA: &"fast_travel_barcelona",
	LOCATION_HOSPITAL_UNIVERSITARI: &"fast_travel_hospital_universitari",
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


## Racions que costa anar a peu d'un lloc a un altre; -1 si algun no existeix o és d'una altra província.
static func travel_cost(from_id: StringName, to_id: StringName) -> int:
	if not has_location(from_id) or not same_province(from_id, to_id):
		return -1
	if from_id == to_id:
		return 0
	if is_far(from_id) or is_far(to_id):
		return maxi(1, roundi(_global_km(from_id, to_id) / KM_PER_RATION))
	return maxi(1, roundi(_local_distance(from_id, to_id) * LOCAL_RATE))


## Quilòmetres entre dos llocs. Entre províncies s'hi sumen els trams de cada lloc fins a la seva capital.
static func distance_km(from_id: StringName, to_id: StringName) -> int:
	if from_id != to_id and (is_far(from_id) or is_far(to_id)):
		return roundi(_global_km(from_id, to_id))
	if same_province(from_id, to_id):
		return roundi(_local_distance(from_id, to_id) * KM_LOCAL)
	var from_province := province_of(from_id)
	var to_province := province_of(to_id)
	var road := _global_position(from_province).distance_to(_global_position(to_province))
	var legs := _local_distance(from_id, capital_of(from_province)) \
		+ _local_distance(to_id, capital_of(to_province))
	return roundi(road * KM_GLOBAL + legs * KM_LOCAL)


## Cert si el lloc té posició pròpia al mapa global.
static func is_far(location_id: StringName) -> bool:
	return location(location_id).has("global")


## Posició al mapa global, de 0 a 1, del node que representa un lloc.
static func global_point(location_id: StringName) -> Vector2:
	var data: Dictionary = PROVINCES.get(province_of(location_id), {})
	return location(location_id).get("global", Vector2(data.get("x", 0.5), data.get("y", 0.5)))


## Node que representa un lloc al mapa global: la capital de la seva província.
static func global_node(location_id: StringName) -> StringName:
	return capital_of(province_of(location_id))


## Distància en línia recta al mapa global, comptant on és cada lloc dins de la seva província.
static func _global_km(from_id: StringName, to_id: StringName) -> float:
	return _global_km_position(from_id).distance_to(_global_km_position(to_id))


static func _global_km_position(location_id: StringName) -> Vector2:
	var at := global_point(location_id)
	var out := Vector2(at.x * BACKDROP.PENINSULA_RATIO, at.y) * KM_GLOBAL
	if is_far(location_id):
		return out
	return out + (_local_position(location_id) - _local_position(capital_of(province_of(location_id)))) * KM_LOCAL


static func same_province(from_id: StringName, to_id: StringName) -> bool:
	return province_of(from_id) == province_of(to_id)


static func _local_distance(from_id: StringName, to_id: StringName) -> float:
	return _local_position(from_id).distance_to(_local_position(to_id))


static func _local_position(location_id: StringName) -> Vector2:
	var data := location(location_id)
	return Vector2(data.get("x", 0.5), float(data.get("y", 0.5)) * LOCAL_STRETCH)


static func _global_position(province_id: StringName) -> Vector2:
	var data: Dictionary = PROVINCES.get(province_id, {})
	return Vector2(float(data.get("x", 0.5)) * BACKDROP.PENINSULA_RATIO, data.get("y", 0.5))


## Escena per on s'entra a un lloc des de fora. Gairebé sempre és la de la taula; a Zaragoza, la guerra pot fer
## que s'hi hagi d'entrar per una altra banda (`EbreFront.entry()`).
static func entry_scene(location_id: StringName) -> String:
	return String(_entry(location_id).get("scene", location(location_id).get("scene_id", "")))


static func _entry(location_id: StringName) -> Dictionary:
	return EbreFront.entry(DialogueManager.flags) if location_id == EbreFront.ZARAGOZA else {}


static func travel_arrival(from_id: StringName, to_id: StringName) -> StringName:
	var entry := _entry(to_id)
	if entry.has("arrival"):
		return entry["arrival"]
	return StringName(TRAVEL_ARRIVALS.get("%s>%s" % [String(from_id), String(to_id)], ARRIVALS.get(to_id, &"")))


static func province_of(location_id: StringName) -> StringName:
	return StringName(location(location_id).get("province", &""))


static func capital_of(province_id: StringName) -> StringName:
	return StringName((PROVINCES.get(province_id, {}) as Dictionary).get("capital", &""))


## Llocs d'una província, en l'ordre del mapa.
static func locations_in(province_id: StringName) -> Array[StringName]:
	return ORDER.filter(func(id: StringName) -> bool: return province_of(id) == province_id)


## Capital de cada província.
static func capitals() -> Array[StringName]:
	var out: Array[StringName] = []
	for province_id: StringName in PROVINCES:
		out.append(capital_of(province_id))
	return out


## Ubicació provincial corresponent a un mapa local de `MapScreen.MAPS`.
static func location_for_map_id(map_id: String) -> StringName:
	var def := LocationRegistryScript.by_id(map_id)
	return def.provincial if def != null else &""


## Ubicació provincial corresponent a una ruta d'escena.
static func location_for_scene_path(scene_path: String) -> StringName:
	var def := LocationRegistryScript.by_scene(scene_path)
	return def.provincial if def != null else &""


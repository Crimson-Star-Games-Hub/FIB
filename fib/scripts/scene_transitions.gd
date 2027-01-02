class_name SceneTransitions
extends RefCounted
## Transicions entre escenes: rutes, portals i arribades.
##
## Les dades viuen a la fitxa de cada ubicació (`scripts/locations/<id>.gd`). La
## porta desa un `arrival_id` a `GameState.pending_arrival` i l'escena de
## destinació (`location_scene.gd`) crida `apply_pending_arrival()` per col·locar
## el jugador; no hi ha cap booleà per porta.

const LocationRegistryScript := preload("res://scripts/locations/location_registry.gd")

## Rutes centrals de les escenes que participen en transicions noves.
static var SCENES: Dictionary = LocationRegistryScript.table("id", "scene")

## Portals entre escenes per a l'orientació del HUD: cada aresta uneix dos
## punts (un per costat) amb la posició dins del mapa on és el portal i
## l'etiqueta que veu el jugador des d'aquell costat. Les portes de les cases
## s'afegeixen dinàmicament des de `HouseRegistry` a `portal_links()`.
static var PORTAL_LINKS: Array = LocationRegistryScript.portals()

## Arribades: identificador → escena, posició i gir del jugador.
static var ARRIVALS: Dictionary = LocationRegistryScript.arrivals()


static func scene_path(scene_id: String) -> String:
	return String(SCENES.get(scene_id, ""))


## Portals de totes les escenes per calcular la ruta del waypoint. Retorna una
## còpia perquè ningú no muti la taula. Les sis cases comparteixen escena i
## porta interior, així que hi ha un sol enllaç genèric (entrar i sortir per
## una altra casa seria un teletransport).
static func portal_links() -> Array:
	var links: Array = PORTAL_LINKS.duplicate(true)
	var house_id := HouseRegistry.default_id()
	var spec := HouseRegistry.get_house(house_id)
	var outside: Vector3 = spec.get("outside", Vector3.ZERO)
	links.append({
		"id": "raso_casa_raso",
		"a": {
			"map": "raso",
			"floor": 0,
			"x": outside.x,
			"z": outside.z,
			"label": String(spec.get("map_name", "Casa de El Raso")),
		},
		"b": {
			"map": "casa_raso",
			"floor": 0,
			"x": 0.0,
			"z": 5.5,
			"label": "Sortida al carrer",
		},
	})
	return links


## Arribada per identificador. Les sortides de les cases es generen a partir
## de `HouseRegistry` (`raso_from_casa_<id>`); així no cal duplicar sis
## entrades més a la taula fixa.
static func arrival(arrival_id: StringName) -> Dictionary:
	var key := String(arrival_id)
	if key.begins_with("raso_from_casa_"):
		return HouseRegistry.raso_exit(StringName(key.trim_prefix("raso_from_casa_")))
	if key.begins_with(StoryEvents.ARRIVAL_PREFIX):
		return StoryEvents.arrival(key)
	return ARRIVALS.get(key, {})


## Aplica l'arribada pendent (si n'hi ha) al jugador de l'escena. Retorna cert
## si s'ha col·locat el jugador i fals si no hi havia cap arribada pendent.
static func apply_pending_arrival(host: Node3D) -> bool:
	if host == null or not host.is_inside_tree():
		return false
	var gs := host.get_node_or_null("/root/GameState")
	if gs == null or not gs.has_method("take_pending_arrival"):
		return false
	var arrival_id: StringName = gs.take_pending_arrival()
	if arrival_id == &"":
		return false
	return place_player(host, arrival_id)


## Col·loca el jugador a una arribada. Retorna fals si l'arribada no existeix.
static func place_player(host: Node3D, arrival_id: StringName) -> bool:
	var data := arrival(arrival_id)
	if data.is_empty():
		return false
	var player := host.get_tree().get_first_node_in_group("player")
	if player is Node3D:
		var body := player as Node3D
		body.global_position = data.get("position", body.global_position)
		body.rotation.y = float(data.get("yaw", body.rotation.y))
	return true

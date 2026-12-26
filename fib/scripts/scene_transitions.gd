class_name SceneTransitions
extends RefCounted
## Registre únic de les escenes del món i de les arribades entre escenes.
##
## Les portes noves no afegeixen un booleà a `GameState` per cada aresta: la
## porta desa un `arrival_id` a `GameState.pending_arrival` i l'escena de
## destinació crida `apply_pending_arrival()` per col·locar el jugador. Així
## totes les transicions es declaren en aquesta taula.

## Rutes centrals de les escenes que participen en transicions noves.
const SCENES := {
	"raso": "res://scenes/raso.tscn",
	"esglesia": "res://scenes/esglesia.tscn",
	"catacumbes": "res://scenes/catacumbes.tscn",
	"casa_raso": "res://scenes/casa_raso.tscn",
	"fabrica_conserves": "res://scenes/fabrica_conserves.tscn",
	"fabrica_hierros": "res://scenes/fabrica_hierros.tscn",
	"fabrica_textiles": "res://scenes/fabrica_textiles.tscn",
	"platja_naufragi": "res://scenes/platja_naufragi.tscn",
	"camp_vandals": "res://scenes/camp_vandals.tscn",
	"motel": "res://scenes/motel.tscn",
	"caos_arrabal": "res://scenes/caos_arrabal.tscn",
	"caos_casco": "res://scenes/caos_casco.tscn",
	"caos_caridad": "res://scenes/caos_caridad.tscn",
	"caos_coso": "res://scenes/caos_coso.tscn",
	"caos_ensanche": "res://scenes/caos_ensanche.tscn",
	"caos_embajada": "res://scenes/caos_embajada.tscn",
	"caos_estacion": "res://scenes/caos_estacion.tscn",
	"caos_almacen": "res://scenes/caos_almacen.tscn",
}

## Portals entre escenes per a l'orientació del HUD: cada aresta uneix dos
## punts (un per costat) amb la posició dins del mapa on és el portal i
## l'etiqueta que veu el jugador des d'aquell costat. Les portes de les cases
## s'afegeixen dinàmicament des de `HouseRegistry` a `portal_links()`.
const PORTAL_LINKS := [
	{
		"id": "raso_hospital",
		"a": {"map": "raso", "floor": 0, "x": -6.0, "z": -70.3, "label": "Hospital General"},
		"b": {"map": "hospital", "floor": 0, "x": -6.0, "z": 26.9, "label": "Sortida a El Raso"},
	},
	{
		"id": "raso_esglesia",
		"a": {"map": "raso", "floor": 0, "x": -28.0, "z": -30.3, "label": "Església"},
		"b": {"map": "esglesia", "floor": 0, "x": 0.0, "z": 15.0, "label": "Sortida a El Raso"},
	},
	{
		"id": "esglesia_catacumbes",
		"a": {"map": "esglesia", "floor": 0, "x": 4.0, "z": -15.0, "label": "Porta de les catacumbes"},
		"b": {"map": "catacumbes", "floor": 0, "x": 0.0, "z": 26.9, "label": "Sortida a l'església"},
	},
	{
		"id": "raso_ajuntament",
		"a": {"map": "raso", "floor": 0, "x": 19.0, "z": -30.3, "label": "Ajuntament"},
		"b": {"map": "ajuntament", "floor": 0, "x": 0.0, "z": 8.15, "label": "Sortida a El Raso"},
	},
	{
		"id": "raso_motel",
		"a": {"map": "raso", "floor": 0, "x": 34.6, "z": 5.0, "label": "Motel"},
		"b": {"map": "motel", "floor": 0, "x": -17.3, "z": 0.0, "label": "Sortida a El Raso"},
	},
	{
		"id": "raso_motel_upper",
		"a": {"map": "raso", "floor": 0, "x": 35.0, "z": 12.0, "label": "Motel (balcó)"},
		"b": {"map": "motel", "floor": 1, "x": -17.3, "z": 10.0, "label": "Sortida al balcó"},
	},
	{
		"id": "raso_clavegueram",
		"a": {"map": "raso", "floor": 0, "x": 2.5, "z": 58.0, "label": "Tapa del clavegueram"},
		"b": {"map": "clavegueram", "floor": 0, "x": 3.4, "z": 27.5, "label": "Sortida a El Raso"},
	},
	{
		"id": "clavegueram_bunker",
		"a": {"map": "clavegueram", "floor": 0, "x": 24.8, "z": 0.0, "label": "Porta del búnker"},
		"b": {"map": "bunker", "floor": 0, "x": 0.0, "z": 15.0, "label": "Sortida al clavegueram"},
	},
	{
		"id": "raso_fabrica_conserves",
		"a": {"map": "raso", "floor": 0, "x": -55.5, "z": 78.6, "label": "Conserves del Mar"},
		"b": {"map": "fabrica_conserves", "floor": 0, "x": -11.5, "z": -9.1, "label": "Sortida a El Raso"},
	},
	{
		"id": "raso_fabrica_hierros",
		"a": {"map": "raso", "floor": 0, "x": -11.5, "z": 78.6, "label": "Hierros del Mar"},
		"b": {"map": "fabrica_hierros", "floor": 0, "x": -11.5, "z": -9.1, "label": "Sortida a El Raso"},
	},
	{
		"id": "raso_fabrica_textiles",
		"a": {"map": "raso", "floor": 0, "x": 32.5, "z": 78.6, "label": "Textiles Ruiz"},
		"b": {"map": "fabrica_textiles", "floor": 0, "x": -11.5, "z": -9.1, "label": "Sortida a El Raso"},
	},
	{
		"id": "raso_platja_naufragi",
		"a": {"map": "raso", "floor": 0, "x": 79.4, "z": -31.0, "label": "Platja del Naufragi"},
		"b": {"map": "platja_naufragi", "floor": 0, "x": 0.0, "z": 75.8, "label": "Tornar a El Raso"},
	},
	{
		"id": "raso_camp_vandals",
		"a": {"map": "raso", "floor": 0, "x": -79.4, "z": 64.5, "label": "Camp dels Vàndalos"},
		"b": {"map": "camp_vandals", "floor": 0, "x": -3.1, "z": 51.2, "label": "Tornar a El Raso"},
	},
	{
		"id": "raso_ciudad_caos",
		"a": {"map": "raso", "floor": 0, "x": 79.4, "z": 76.0, "label": "Ciudad Caos"},
		"b": {"map": "caos_arrabal", "floor": 0, "x": 0.0, "z": 40.5, "label": "Carretera de El Raso"},
	},
	{
		"id": "arrabal_casco",
		"a": {"map": "caos_arrabal", "floor": 0, "x": 0.0, "z": -36.5, "label": "Casco Viejo"},
		"b": {"map": "caos_casco", "floor": 0, "x": 0.0, "z": 40.0, "label": "Sortida a El Arrabal"},
	},
	{
		"id": "casco_caridad",
		"a": {"map": "caos_casco", "floor": 0, "x": 20.7, "z": 4.0, "label": "Hospital de la Caridad"},
		"b": {"map": "caos_caridad", "floor": 0, "x": -6.8, "z": 0.0, "label": "Sortida al Casco Viejo"},
	},
	{
		"id": "casco_coso",
		"a": {"map": "caos_casco", "floor": 0, "x": 27.0, "z": -14.5, "label": "Plaza de Toros · El Coso"},
		"b": {"map": "caos_coso", "floor": 0, "x": 0.0, "z": 15.6, "label": "Sortida al Casco Viejo"},
	},
	{
		"id": "casco_ensanche",
		"a": {"map": "caos_casco", "floor": 0, "x": -42.3, "z": -3.0, "label": "El Ensanche"},
		"b": {"map": "caos_ensanche", "floor": 0, "x": -41.0, "z": 0.0, "label": "Sortida al Casco Viejo"},
	},
	{
		"id": "ensanche_embajada",
		"a": {"map": "caos_ensanche", "floor": 0, "x": 0.0, "z": -27.8, "label": "Embaixada de la Confederació de l'Ebre"},
		"b": {"map": "caos_embajada", "floor": 0, "x": 0.0, "z": 9.9, "label": "Sortida a El Ensanche"},
	},
	{
		"id": "ensanche_estacion",
		"a": {"map": "caos_ensanche", "floor": 0, "x": 0.0, "z": 42.0, "label": "La Estación"},
		"b": {"map": "caos_estacion", "floor": 0, "x": 0.0, "z": -41.0, "label": "Sortida a El Ensanche"},
	},
	{
		"id": "estacion_almacen",
		"a": {"map": "caos_estacion", "floor": 0, "x": 28.0, "z": 31.8, "label": "Almacén de la Estación"},
		"b": {"map": "caos_almacen", "floor": 0, "x": 0.0, "z": -8.0, "label": "Sortida a La Estación"},
	},
]

## Arribades: identificador → escena, posició i gir del jugador.
const ARRIVALS := {
	"esglesia_from_raso": {
		"scene": "esglesia",
		"position": Vector3(0.0, 0.2, 14.2),
		"yaw": 0.0,
	},
	"raso_from_esglesia": {
		"scene": "raso",
		"position": Vector3(-28.0, 0.2, -28.6),
		"yaw": PI,
	},
	"catacumbes_from_esglesia": {
		"scene": "catacumbes",
		"position": Vector3(0.0, 0.2, 25.0),
		"yaw": 0.0,
	},
	"esglesia_from_catacumbes": {
		"scene": "esglesia",
		"position": Vector3(4.0, 0.8, -13.8),
		"yaw": PI,
	},
	# Entrada a l'interior reutilitzable de les cases. L'escena el sobreescriu
	# amb l'entrada exacta de la casa; el punt és només una salvaguarda.
	"casa_raso": {
		"scene": "casa_raso",
		"position": Vector3(0.0, 0.2, 4.6),
		"yaw": 0.0,
	},
	# Interiors de les tres fàbriques bessones. S'entra per la porta de la
	# façana nord (X = centre de la nau − 11,5) i es surt a l'esplanada.
	"fabrica_conserves_from_raso": {
		"scene": "fabrica_conserves",
		"position": Vector3(-11.5, 0.2, -8.1),
		"yaw": PI,
	},
	"raso_from_fabrica_conserves": {
		"scene": "raso",
		"position": Vector3(-55.5, 0.2, 76.3),
		"yaw": 0.0,
	},
	"fabrica_hierros_from_raso": {
		"scene": "fabrica_hierros",
		"position": Vector3(-11.5, 0.2, -8.1),
		"yaw": PI,
	},
	"raso_from_fabrica_hierros": {
		"scene": "raso",
		"position": Vector3(-11.5, 0.2, 76.3),
		"yaw": 0.0,
	},
	"fabrica_textiles_from_raso": {
		"scene": "fabrica_textiles",
		"position": Vector3(-11.5, 0.2, -8.1),
		"yaw": PI,
	},
	"raso_from_fabrica_textiles": {
		"scene": "raso",
		"position": Vector3(32.5, 0.2, 76.3),
		"yaw": 0.0,
	},
	# Platja del Naufragi: s'hi surt pel portal de llevant de El Raso i
	# s'arriba darrere del portal de pedra, mirant cap a la cala (nord).
	"platja_naufragi_from_raso": {
		"scene": "platja_naufragi",
		"position": Vector3(0.0, 3.65, 74.0),
		"yaw": 0.0,
	},
	"raso_from_platja_naufragi": {
		"scene": "raso",
		"position": Vector3(76.5, 0.2, -31.0),
		"yaw": PI * 0.5,
	},
	# Viatge ràpid al Naufragi: s'arriba a la sorra, vora la fita de pedra i
	# fora del trigger de tornada cap a El Raso.
	"fast_travel_naufragi": {
		"scene": "platja_naufragi",
		"position": Vector3(-8.0, 0.25, 14.5),
		"yaw": 0.0,
	},
	# Camp dels Vàndalos: s'hi arriba pel camí de terra de ponent d'El Raso i
	# el jugador apareix al sud del bosc, mirant cap al camp (nord, yaw 0).
	"camp_vandals_from_raso": {
		"scene": "camp_vandals",
		"position": Vector3(-3.1, 0.4, 51.2),
		"yaw": 0.0,
	},
	"raso_from_camp_vandals": {
		"scene": "raso",
		"position": Vector3(-76.8, 0.2, 64.5),
		"yaw": -PI * 0.5,
	},
	# Motel: accés ràpid a la planta alta per l'escala exterior i sortida al
	# balcó des de la porta única de dalt. La posició de tornada queda sobre la
	# llosa del balcó (y = 4,31 + marge), així que no s'ha d'ajustar al terreny.
	"motel_upper_from_raso": {
		"scene": "motel",
		"position": Vector3(-17.0, 4.6, 10.0),
		"yaw": -PI * 0.5,
	},
	"raso_from_motel_upper": {
		"scene": "raso",
		"position": Vector3(35.0, 4.51, 12.0),
		"yaw": PI * 0.5,
	},
	# Ciudad Caos: el jugador arriba a El Arrabal pel control de la carretera
	# (sud del districte) mirant cap al nord, i en torna a El Raso cap a la
	# carretera de llevant.
	"caos_arrabal_from_raso": {
		"scene": "caos_arrabal",
		"position": Vector3(0.0, 0.2, 40.5),
		"yaw": 0.0,
	},
	"caos_arrabal_from_epilogue": {
		"scene": "caos_arrabal",
		"position": Vector3(0.0, 0.2, 40.5),
		"yaw": 0.0,
	},
	"fast_travel_caos": {
		"scene": "caos_arrabal",
		"position": Vector3(0.0, 0.2, 40.5),
		"yaw": 0.0,
	},
	"raso_from_ciudad_caos": {
		"scene": "raso",
		"position": Vector3(76.4, 0.2, 76.0),
		"yaw": PI * 0.5,
	},
	# El Casco Viejo (Fase 2): s'hi entra pel portal nord d'El Arrabal i es
	# torna a sortir per la mateixa porta. L'Hospital de la Caridad i El Coso
	# són interiors amb porta pròpia al Casco.
	"caos_casco_from_arrabal": {
		"scene": "caos_casco",
		"position": Vector3(0.0, 0.2, 38.0),
		"yaw": 0.0,
	},
	"caos_arrabal_from_casco": {
		"scene": "caos_arrabal",
		"position": Vector3(0.0, 0.2, -30.0),
		"yaw": PI,
	},
	"caos_caridad_from_casco": {
		"scene": "caos_caridad",
		"position": Vector3(-5.6, 0.2, 0.0),
		"yaw": -PI * 0.5,
	},
	"caos_casco_from_caridad": {
		"scene": "caos_casco",
		"position": Vector3(19.4, 0.2, 4.0),
		"yaw": PI * 0.5,
	},
	"caos_coso_from_casco": {
		"scene": "caos_coso",
		"position": Vector3(0.0, 0.2, 13.0),
		"yaw": 0.0,
	},
	"caos_casco_from_coso": {
		"scene": "caos_casco",
		"position": Vector3(27.0, 0.2, -13.2),
		"yaw": PI,
	},
	# El Ensanche i l'Embaixada de la CdE (Fase 3): s'entra des del portal de
	# ponent del Casco Viejo i la porta de l'Embaixada dona a l'interior Art Deco.
	"caos_ensanche_from_casco": {
		"scene": "caos_ensanche",
		"position": Vector3(-37.5, 0.2, 0.0),
		"yaw": -PI * 0.5,
	},
	"caos_casco_from_ensanche": {
		"scene": "caos_casco",
		"position": Vector3(-40.0, 0.2, -3.0),
		"yaw": -PI * 0.5,
	},
	"caos_embajada_from_ensanche": {
		"scene": "caos_embajada",
		"position": Vector3(0.0, 0.2, 8.2),
		"yaw": 0.0,
	},
	"caos_ensanche_from_embajada": {
		"scene": "caos_ensanche",
		"position": Vector3(0.0, 0.2, -23.6),
		"yaw": PI,
	},
	# La Estación (Fase 4): s'hi entra pel pas sud de l'Ensanche i s'arriba a
	# l'accés nord de l'estació mirant cap al sud. L'Almacén és al sud-est.
	"caos_estacion_from_ensanche": {
		"scene": "caos_estacion",
		"position": Vector3(0.0, 0.2, -38.2),
		"yaw": PI,
	},
	"caos_ensanche_from_estacion": {
		"scene": "caos_ensanche",
		"position": Vector3(0.0, 0.2, 36.0),
		"yaw": 0.0,
	},
	"caos_almacen_from_estacion": {
		"scene": "caos_almacen",
		"position": Vector3(0.0, 0.2, -6.0),
		"yaw": PI,
	},
	"caos_estacion_from_almacen": {
		"scene": "caos_estacion",
		"position": Vector3(28.0, 0.2, 30.6),
		"yaw": 0.0,
	},
}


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
	var data := arrival(arrival_id)
	if data.is_empty():
		return false
	var player := host.get_tree().get_first_node_in_group("player")
	if player is Node3D:
		var body := player as Node3D
		body.global_position = data.get("position", body.global_position)
		body.rotation.y = float(data.get("yaw", body.rotation.y))
	return true

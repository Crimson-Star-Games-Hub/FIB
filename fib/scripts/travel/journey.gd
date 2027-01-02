class_name Journey
extends RefCounted
## Un viatge en curs (`GameState.road.journey`). `start()` el paga (`TravelInfo.trip()`) i en sorteja els
## esdeveniments, i `TravelScreen` l'ensenya. Els litres i les racions es paguen en sortir i el que se'n veu
## a mig camí es calcula enrere des de l'estat real: així el que faci un esdeveniment s'hi nota de seguida.
## Les hores, en canvi, passen a mesura que s'avança (`advance()`), perquè a mig camí es pot baixar a la
## carretera (`road_scene.gd`) i allà ha de ser l'hora que toca.

const PDATA := preload("res://scripts/provincial_map_data.gd")

## Mitjans, tal com els demanen els esdeveniments.
const WALK := "peu"
const VEHICLE := "vehicle"
const CARAVAN := "caravana"
const TRAIN := "tren"
## Com es pot sortir d'una escena de carretera, i la clau de la resposta que diu a quin node porta: amb el pas
## lliure, sense que t'hagin vist, fent mitja volta o perdent el que es defensava.
const EXITS: Array[String] = ["next", "next_pass", "next_turn", "next_fail"]
## Arribada de l'escena de carretera (`scripts/locations/carretera.gd`).
const ROAD_ARRIVAL := &"carretera"

var from: StringName
var to: StringName
## El de `TravelInfo`: a peu, amb caravana, amb tren o l'id d'un vehicle.
var mode: StringName
var km := 0
var hours := 0.0
var litres := 0.0
## Racions que s'han menjat pel camí.
var rations := 0
## Cert si es va amb la caravana sense pagar: toca defensar-la.
var escort := false
var stops: Array[Dictionary] = []
## Fins on s'ha arribat (de 0 a 1) i quina parada ve ara.
var at := 0.0
var next_stop := 0
## Sort de les respostes arriscades.
var dice: RandomNumberGenerator
## El que ha tornat el viatge: `ok`, `reason`, `arrival`, `scene_path` i `title`.
var result: Dictionary = {}
## Escena de carretera on s'ha baixat: `scene` (la taula), `event` i, per a cada sortida d'`EXITS`, el node per
## on continua l'esdeveniment. Buit si no s'ha baixat enlloc.
var road: Dictionary = {}
## El viatge lliure del menú de trampes hi va directe, si no és amb vehicle o per provar un esdeveniment.
var instant := false


static func start(from_id: StringName, to_id: StringName, travel_mode: StringName) -> Journey:
	var out := Journey.new()
	out.from = from_id
	out.to = to_id
	out.mode = travel_mode
	# Final ocult de la Guàrdia: amb la península en flames no hi ha viatge.
	var dm: Node = Engine.get_main_loop().root.get_node_or_null("DialogueManager") \
		if Engine.get_main_loop() != null else null
	if dm != null and bool(dm.call("get_flag", "final_guarda_actiu", false)):
		out.result = {"ok": false,
			"reason": "El cel és en flames. No hi ha cap camí que porti enlloc."}
		return out
	var eaten := GameState.inventory.count_of(PDATA.RATION_ID)
	out.result = TravelInfo.trip(from_id, to_id, travel_mode)
	if not out.result["ok"]:
		return out
	GameState.road.travelling = true
	out.rations = eaten - GameState.inventory.count_of(PDATA.RATION_ID)
	out.hours = float(out.result.get("hours", 0.0))
	out.litres = float(out.result.get("litres", 0.0))
	out.escort = bool(out.result.get("escort", false))
	out.instant = from_id == &"" or (GameState.cheat_free_travel and not VehicleCatalog.has(travel_mode)
		and GameState.road.forced == "")
	if out.instant:
		out.advance(1.0)
		return out
	out.km = PDATA.distance_km(from_id, to_id)
	out.dice = GameState.road.dice("respostes")
	out.stops = TravelEvents.draw(out)
	GameState.road.journey = out
	return out


func kind() -> String:
	if VehicleCatalog.has(mode):
		return VEHICLE
	if mode == TravelInfo.TRAIN:
		return TRAIN
	return CARAVAN if Caravan.goes(from, to, mode) else WALK


## Província on s'és en un punt del camí.
func province_at(point: float) -> StringName:
	return PDATA.province_of(from if point < 0.5 else to)


## Avança fins a `point` i fa passar les hores d'aquest tros.
func advance(point: float) -> void:
	var share := point - at
	at = point
	if share > 0.0 and hours > 0.0:
		Rest.pass_hours(hours * share)
		# El rellotge no avisa si les hores donen just la volta.
		QuestManager.check_deadlines()


# --- A la carretera ------------------------------------------------------------------

## Baixa a una escena de carretera per una resposta d'un esdeveniment. Hi deixa l'arribada a punt.
func enter_road(event_id: String, choice: Dictionary) -> void:
	road = {"scene": String(choice["scene"]), "event": event_id}
	for exit in EXITS:
		# Sense text propi, passar d'amagat acaba igual que passar lluitant.
		road[exit] = String(choice.get(exit, choice["next"]))
	GameState.set_pending_arrival(ROAD_ARRIVAL)


## Torna al camí i torna a deixar a punt l'arribada a la destinació. Retorna el node per on continua
## l'esdeveniment.
func leave_road(exit: String) -> Dictionary:
	var out := {"event": road["event"], "node": road[exit]}
	road = {}
	GameState.set_pending_arrival(result["arrival"])
	return out


## Deixa el viatge a mig camí i es queda en un lloc per on es passa. El vehicle hi aparca, i els litres i les
## racions que faltaven per gastar tornen; el passatge de la caravana, no.
func divert(place: StringName) -> void:
	var left := 1.0 - at
	var data := PDATA.location(place)
	if kind() == VEHICLE:
		GameState.vehicles.add_litres(mode, litres * left)
		var spot := RoadTrip.free_spot(PDATA.entry_scene(place), mode)
		GameState.vehicles.park(mode, PDATA.entry_scene(place), spot["position"], spot["yaw"])
	var back := floori(rations * left)
	if back > 0:
		GameState.add_item(ItemDB.racio(), back)
	GameState.discover_provincial_location(place)
	result = {"ok": true, "arrival": PDATA.travel_arrival(from, place),
		"scene_path": SceneTransitions.scene_path(PDATA.entry_scene(place)), "title": String(data["travel_title"])}
	GameState.set_pending_arrival(result["arrival"])
	to = place
	km = roundi(km * at)
	hours *= at
	litres *= at
	rations -= back
	stops = stops.slice(0, next_stop)
	at = 1.0


# --- El que es veu en un punt del camí (de 0 a 1) --------------------------------------

func total_hours_at(point: float) -> float:
	return DayNight.total_hours() + hours * (point - at)


func clock_at(point: float) -> float:
	return fposmod(total_hours_at(point), 24.0)


func litres_at(point: float) -> float:
	return GameState.vehicles.litres(mode) + litres * (1.0 - point)


func rations_at(point: float) -> int:
	return GameState.inventory.count_of(PDATA.RATION_ID) + ceili(rations * (1.0 - point))


# --- Desar -----------------------------------------------------------------------------

func to_save_data() -> Dictionary:
	return {
		"from": String(from), "to": String(to), "mode": String(mode), "km": km, "hours": hours, "litres": litres,
		"rations": rations, "escort": escort, "stops": stops.duplicate(true), "at": at, "next_stop": next_stop,
		# Són enters de 64 bits: com a número, el JSON els arrodoniria.
		"dice": [str(dice.seed), str(dice.state)],
		"arrival": String(result["arrival"]), "scene_path": String(result["scene_path"]),
		"title": String(result["title"]), "road": road.duplicate(),
	}


static func from_save_data(data: Dictionary) -> Journey:
	var out := Journey.new()
	out.from = StringName(String(data["from"]))
	out.to = StringName(String(data["to"]))
	out.mode = StringName(String(data["mode"]))
	out.km = int(data["km"])
	out.hours = float(data["hours"])
	out.litres = float(data["litres"])
	out.rations = int(data["rations"])
	out.escort = bool(data["escort"])
	out.stops.assign(data["stops"])
	out.at = float(data["at"])
	out.next_stop = int(data["next_stop"])
	out.dice = RandomNumberGenerator.new()
	out.dice.seed = String(data["dice"][0]).to_int()
	out.dice.state = String(data["dice"][1]).to_int()
	out.result = {"ok": true, "arrival": StringName(String(data["arrival"])), "scene_path": data["scene_path"],
		"title": data["title"]}
	out.road = data["road"]
	return out

class_name Journey
extends RefCounted
## Un viatge en curs. `start()` el paga (`TravelInfo.trip()`) i en sorteja els esdeveniments, i
## `TravelScreen` l'ensenya. Com que ja s'ha pagat tot en sortir, el que es veu a mig camí es calcula enrere
## des de l'estat real: així el que faci un esdeveniment s'hi nota de seguida.

const PDATA := preload("res://scripts/provincial_map_data.gd")

## Mitjans, tal com els demanen els esdeveniments.
const WALK := "peu"
const VEHICLE := "vehicle"
const CARAVAN := "caravana"

var from: StringName
var to: StringName
## El de `TravelInfo`: a peu, amb caravana o l'id d'un vehicle.
var mode: StringName
var km := 0
var hours := 0.0
var litres := 0.0
## Racions que s'han menjat pel camí.
var rations := 0
var stops: Array[Dictionary] = []
## Sort de les respostes arriscades.
var dice: RandomNumberGenerator
## El que ha tornat el viatge: `ok`, `reason`, `scene_path` i `title`.
var result: Dictionary = {}
## El viatge lliure del menú de trampes hi va directe, si no és amb vehicle o per provar un esdeveniment.
var instant := false


static func start(from_id: StringName, to_id: StringName, travel_mode: StringName) -> Journey:
	var out := Journey.new()
	out.from = from_id
	out.to = to_id
	out.mode = travel_mode
	var eaten := GameState.inventory.count_of(PDATA.RATION_ID)
	out.result = TravelInfo.trip(from_id, to_id, travel_mode)
	if not out.result["ok"]:
		return out
	GameState.road.travelling = true
	out.rations = eaten - GameState.inventory.count_of(PDATA.RATION_ID)
	out.hours = float(out.result.get("hours", 0.0))
	out.litres = float(out.result.get("litres", 0.0))
	out.instant = from_id == &"" or (GameState.cheat_free_travel and not VehicleCatalog.has(travel_mode)
		and GameState.road.forced == "")
	if out.instant:
		return out
	out.km = PDATA.distance_km(from_id, to_id)
	out.dice = GameState.road.dice("respostes")
	out.stops = TravelEvents.draw(out)
	return out


func kind() -> String:
	if VehicleCatalog.has(mode):
		return VEHICLE
	return WALK if PDATA.same_province(from, to) else CARAVAN


## Província on s'és en un punt del camí.
func province_at(at: float) -> StringName:
	return PDATA.province_of(from if at < 0.5 else to)


# --- El que es veu en un punt del camí (`at`, de 0 a 1) ------------------------------

func total_hours_at(at: float) -> float:
	return DayNight.total_hours() - hours * (1.0 - at)


func clock_at(at: float) -> float:
	return fposmod(total_hours_at(at), 24.0)


func litres_at(at: float) -> float:
	return GameState.vehicles.litres(mode) + litres * (1.0 - at)


func rations_at(at: float) -> int:
	return GameState.inventory.count_of(PDATA.RATION_ID) + ceili(rations * (1.0 - at))

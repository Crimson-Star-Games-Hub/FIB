class_name TravelInfo
extends RefCounted
## El que diu el mapa d'un viatge: textos del panell i del botó, i l'etiqueta del camí. Les regles són
## a `GameState.evaluate_fast_travel()` (a peu, dins d'una província), a `Caravan` (entre capitals), a
## `TrainLine` (el tren) i a `RoadTrip` (amb vehicle propi). `trip()` fa el viatge que `describe()` anuncia.

const PDATA := preload("res://scripts/provincial_map_data.gd")

## Qui ha obert el mapa: la tecla, un traginer, el tren o un vehicle (llavors el mode és l'id del vehicle).
const WALK := &""
const CARAVAN := &"caravana"
const TRAIN := &"tren"


## `{lines, button, can_go, late}` per anar de `from_id` a `to_id`. `mode`: qui ha obert el mapa.
static func describe(from_id: StringName, to_id: StringName, mode := WALK) -> Dictionary:
	var data := PDATA.location(to_id)
	var out := {"lines": PackedStringArray([String(data.get("description", ""))]), "button": "VIATJAR",
		"can_go": false, "late": false}
	if from_id == to_id:
		_say(out, "Ets aquí. Tria una altra ubicació per viatjar.", "ETS AQUÍ")
	elif GameState.cheat_free_travel and not VehicleCatalog.has(mode):
		# També és la manera de sortir d'una escena de carretera mentre es fan proves.
		_say(out, "Trampa activa: s'hi va de franc.", "VIATJAR GRATIS")
		out["can_go"] = true
	elif GameState.road.journey != null:
		_say(out, "Ets a mig camí. Primer cal acabar aquest viatge.", "DE CAMÍ")
	elif not GameState.is_provincial_location_discovered(to_id):
		_say(out, ("Per descobrir. " + String(data.get("discover_hint", ""))).strip_edges(), "PER DESCOBRIR")
	elif VehicleCatalog.has(mode):
		_describe_road(out, mode, to_id)
	elif mode == TRAIN:
		_describe_train(out, from_id, to_id)
	elif from_id != &"" and Caravan.goes(from_id, to_id, mode):
		if mode == CARAVAN:
			_describe_caravan(out, from_id, to_id)
		else:
			_describe_too_far(out, from_id, to_id)
	else:
		_describe_walk(out, from_id, to_id)
	return out


## Fa el viatge: el cobra i en deixa l'arribada a punt. Retorna `ok`, `reason`, `scene_path` i `title`.
static func trip(from_id: StringName, to_id: StringName, mode := WALK) -> Dictionary:
	if VehicleCatalog.has(mode):
		return RoadTrip.depart(mode, to_id)
	if GameState.cheat_free_travel:
		return FreeTravel.to_place(from_id, to_id)
	if mode == TRAIN:
		return TrainLine.depart(from_id, to_id)
	if not Caravan.goes(from_id, to_id, mode):
		return GameState.try_fast_travel(to_id, from_id)
	return Caravan.depart(from_id, to_id)


static func _say(out: Dictionary, line: String, button := "") -> void:
	out["lines"].append(line)
	if button != "":
		out["button"] = button


static func _describe_walk(out: Dictionary, from_id: StringName, to_id: StringName) -> void:
	var check := GameState.evaluate_fast_travel(from_id, to_id)
	if not check["ok"]:
		_say(out, check["reason"])
		return
	out["can_go"] = true
	var from_name := PDATA.display_name(from_id)
	var cost := rations_text(check["cost"])
	if int(check["missing"]) > 0:
		_say(out, "Des de %s: %s de camí i %s, i te'n falten %d. Hi pots anar igualment, però hi arribaràs malferit." % [
			from_name, hours_text(check["hours"]), cost, check["missing"]], "MARXA FORÇADA · -%d DE SALUT" % ceili(check["health_loss"]))
	else:
		_say(out, "Viatge des de %s · %s de camí · Cost: %s." % [from_name, hours_text(check["hours"]), cost], "VIATJAR · %s" % cost)
	_describe_late(out, check)


static func _describe_too_far(out: Dictionary, from_id: StringName, to_id: StringName) -> void:
	var stop := from_id if Caravan.is_stop(from_id) else PDATA.capital_of(PDATA.province_of(from_id))
	_say(out, "És a %d km: a peu no s'hi arriba. Cal un vehicle, o la caravana que para a l'entrada de %s." % [
		PDATA.distance_km(from_id, to_id), PDATA.display_name(stop)], "MASSA LLUNY A PEU")


static func _describe_caravan(out: Dictionary, from_id: StringName, to_id: StringName) -> void:
	var trip := Caravan.evaluate(from_id, to_id)
	if not trip["ok"]:
		_say(out, trip["reason"])
		return
	out["can_go"] = true
	var way := "%d km · %s de camí." % [trip["km"], hours_text(trip["hours"])]
	if trip["escort"]:
		_say(out, "%s El passatge val %d Vaines i no hi arribes: hi pots anar d'escorta, de franc. Si pel camí ataquen el camió, et tocarà defensar-lo." % [
			way, trip["price"]], "ANAR D'ESCORTA")
	else:
		_say(out, "%s Passatge: %d Vaines." % [way, trip["price"]], "PUJAR · %d VAINES" % trip["price"])
	_describe_late(out, trip)


static func _describe_train(out: Dictionary, from_id: StringName, to_id: StringName) -> void:
	var trip := TrainLine.evaluate(from_id, to_id)
	if trip.has("price"):
		_say(out, "%d km · %s de camí. Bitllet: %d Vaines." % [trip["km"], hours_text(trip["hours"]), trip["price"]],
			"PUJAR · %d VAINES" % trip["price"])
	if not trip["ok"]:
		_say(out, trip["reason"])
		return
	out["can_go"] = true
	_describe_late(out, trip)


static func _describe_road(out: Dictionary, vehicle: StringName, to_id: StringName) -> void:
	var trip := RoadTrip.evaluate(vehicle, to_id)
	if int(trip["km"]) == 0:
		_say(out, trip["reason"])
		return
	_say(out, "%d km · %s de camí · %s L · %s." % [trip["km"], hours_text(trip["hours"]),
		litres_text(trip["litres"]), rations_text(trip["rations"])])
	if int(trip["missing_litres"]) > 0:
		_say(out, "Et falten %d L al dipòsit." % trip["missing_litres"], "NO HI ARRIBES · FALTEN %d L" % trip["missing_litres"])
		return
	out["can_go"] = true
	out["button"] = "CONDUIR · %s L" % litres_text(trip["litres"])
	if int(trip["missing_rations"]) > 0:
		_say(out, "Et falten %s: hi pots anar igualment, però hi arribaràs malferit." % rations_text(trip["missing_rations"]),
			"CONDUIR AMB GANA · -%d DE SALUT" % ceili(trip["health_loss"]))
	_describe_late(out, trip)


static func _describe_late(out: Dictionary, trip: Dictionary) -> void:
	if not (trip["late"] as Array).is_empty():
		out["late"] = true
		_say(out, "Quan hi arribis ja haurà vençut: %s." % ", ".join(trip["late"]))


## Etiqueta del camí dibuixat: racions si s'hi va a peu, quilòmetres si no.
static func path_label(from_id: StringName, to_id: StringName, by_road := false) -> String:
	if not by_road and PDATA.same_province(from_id, to_id):
		return rations_text(PDATA.travel_cost(from_id, to_id))
	return "%d km" % PDATA.distance_km(from_id, to_id)


static func rations_text(count: int) -> String:
	return "1 ració" if count == 1 else "%d racions" % count


## Litres amb una xifra decimal, sempre cap amunt: el mapa no pot prometre menys del que gasta.
static func litres_text(litres: float) -> String:
	return ("%.1f" % absf(ceilf(litres * 10.0 - 0.001) / 10.0)).trim_suffix(".0").replace(".", ",")


static func hours_text(hours: float) -> String:
	var total := maxi(1, roundi(hours))
	if total < 24:
		return "%d hores" % total
	var days := "1 dia" if total < 48 else "%d dies" % (total / 24)
	var rest := total % 24
	return days if rest == 0 else "%s i %d %s" % [days, rest, "hora" if rest == 1 else "hores"]

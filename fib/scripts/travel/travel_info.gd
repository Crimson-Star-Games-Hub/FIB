class_name TravelInfo
extends RefCounted
## El que diu el mapa d'un viatge: textos del panell i del botó, i l'etiqueta del camí. Les regles són
## a `GameState.evaluate_fast_travel()` (a peu, dins d'una província) i a `Caravan` (entre capitals).

const PDATA := preload("res://scripts/provincial_map_data.gd")


## `{lines, button, can_go, late}` per anar de `from_id` a `to_id`. `caravan`: el mapa l'ha obert un traginer.
static func describe(from_id: StringName, to_id: StringName, caravan: bool) -> Dictionary:
	var data := PDATA.location(to_id)
	var out := {"lines": PackedStringArray([String(data.get("description", ""))]), "button": "VIATJAR",
		"can_go": false, "late": false}
	if from_id == to_id:
		_say(out, "Ets aquí. Tria una altra ubicació per viatjar.", "ETS AQUÍ")
	elif not GameState.is_provincial_location_discovered(to_id):
		_say(out, ("Per descobrir. " + String(data.get("discover_hint", ""))).strip_edges(), "PER DESCOBRIR")
	elif from_id != &"" and not PDATA.same_province(from_id, to_id):
		if caravan:
			_describe_caravan(out, from_id, to_id)
		else:
			_describe_too_far(out, from_id, to_id)
	else:
		_describe_walk(out, from_id, to_id)
	return out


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
		_say(out, "Des de %s: %s, i te'n falten %d. Hi pots anar igualment, però hi arribaràs malferit." % [
			from_name, cost, check["missing"]], "MARXA FORÇADA · -%d DE SALUT" % ceili(check["health_loss"]))
	else:
		_say(out, "Viatge des de %s · Cost: %s." % [from_name, cost], "VIATJAR · %s" % cost)


static func _describe_too_far(out: Dictionary, from_id: StringName, to_id: StringName) -> void:
	var stop := PDATA.capital_of(PDATA.province_of(from_id))
	_say(out, "És a %d km: a peu no s'hi arriba. La caravana para a l'entrada de %s." % [
		PDATA.distance_km(from_id, to_id), PDATA.display_name(stop)], "MASSA LLUNY A PEU")


static func _describe_caravan(out: Dictionary, from_id: StringName, to_id: StringName) -> void:
	var trip := Caravan.evaluate(from_id, to_id)
	if not trip["ok"]:
		_say(out, trip["reason"])
		return
	out["can_go"] = true
	var way := "%d km · %s de camí." % [trip["km"], hours_text(trip["hours"])]
	if trip["escort"]:
		_say(out, "%s El passatge val %d Vaines i no hi arribes: hi pots anar d'escorta, de franc, però hi arribaràs malferit." % [
			way, trip["price"]], "ANAR D'ESCORTA · -%d DE SALUT" % ceili(trip["health_loss"]))
	else:
		_say(out, "%s Passatge: %d Vaines." % [way, trip["price"]], "PUJAR · %d VAINES" % trip["price"])
	if not (trip["late"] as Array).is_empty():
		out["late"] = true
		_say(out, "Quan hi arribis ja haurà vençut: %s." % ", ".join(trip["late"]))


## Etiqueta del camí dibuixat: racions si s'hi va a peu, quilòmetres si no.
static func path_label(from_id: StringName, to_id: StringName) -> String:
	if PDATA.same_province(from_id, to_id):
		return rations_text(PDATA.travel_cost(from_id, to_id))
	return "%d km" % PDATA.distance_km(from_id, to_id)


static func rations_text(count: int) -> String:
	return "1 ració" if count == 1 else "%d racions" % count


static func hours_text(hours: float) -> String:
	var total := maxi(1, roundi(hours))
	if total < 24:
		return "%d hores" % total
	var days := "1 dia" if total < 48 else "%d dies" % (total / 24)
	var rest := total % 24
	return days if rest == 0 else "%s i %d %s" % [days, rest, "hora" if rest == 1 else "hores"]

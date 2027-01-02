class_name Caravan
extends RefCounted
## Caravana: porta de capital a capital i a les parades del camí (camp `stop`), a qualsevol que ja es conegui. Es paga amb Vaines i amb hores.
## Qui no pot pagar hi va d'escorta: no costa diners, però pel camí ataquen el camió (`carretera_escorta.gd`).
## Així ningú no es queda atrapat en una ciutat, perquè d'una província a una altra no s'hi va a peu.
##
## Cada lloc té la seva parada al camp `caravan` de la fitxa, i la porta un traginer amb el diàleg
## `caravana.json`. L'acció `open_caravan` obre el mapa global en mode caravana.

const PDATA := preload("res://scripts/provincial_map_data.gd")

## Va al pas de qui camina al costat del camió, comptant les parades de nit.
const KM_PER_HOUR := 25.0
const PRICE_PER_KM := 0.25


## Què costa el viatge, sense gastar res: `ok`, `reason`, `km`, `hours`, `price`, `escort`, `late` (missions que venceran pel camí), `arrival`, `scene_path` i `title`.
static func evaluate(from_id: StringName, to_id: StringName) -> Dictionary:
	var out := {"ok": false, "reason": "", "late": []}
	if not is_stop(from_id):
		out["reason"] = "D'aquí no surt cap caravana."
	elif not is_stop(to_id) or from_id == to_id:
		out["reason"] = "La caravana no hi va."
	elif not GameState.is_provincial_location_discovered(to_id):
		out["reason"] = "Encara no saps que existeix."
	if out["reason"] != "":
		return out
	return quote(from_id, to_id, KM_PER_HOUR, PRICE_PER_KM)


## El viatge fet amb un passatge de `price_per_km`, a `speed` km/h. `escort`: no hi ha prou Vaines.
static func quote(from_id: StringName, to_id: StringName, speed: float, price_per_km: float) -> Dictionary:
	var km := PDATA.distance_km(from_id, to_id)
	var data := PDATA.location(to_id)
	var hours := km / speed
	var price := ceili(km * price_per_km)
	return {"ok": true, "reason": "", "km": km, "hours": hours, "price": price,
		"escort": GameState.inventory.vaines < price, "late": quests_lost_in(hours),
		"arrival": PDATA.travel_arrival(from_id, to_id),
		"scene_path": SceneTransitions.scene_path(String(data["scene_id"])), "title": String(data["travel_title"])}


## Paga i deixa l'arribada a punt. Les hores les fa passar `Journey`, a mesura que s'avança.
static func depart(from_id: StringName, to_id: StringName) -> Dictionary:
	var trip := evaluate(from_id, to_id)
	if trip["ok"]:
		pay(from_id, trip)
	return trip


## Cobra el passatge (l'escorta no en paga) i deixa l'arribada a punt.
static func pay(from_id: StringName, trip: Dictionary) -> void:
	if not trip["escort"]:
		GameState.inventory.spend_vaines(trip["price"])
	# D'on se surt sempre se sap tornar.
	GameState.discover_provincial_location(from_id)
	GameState.set_pending_arrival(trip["arrival"])


static func is_stop(location_id: StringName) -> bool:
	return location_id != &"" and (location_id in PDATA.capitals() or bool(PDATA.location(location_id).get("stop", false)))


## Cert si aquest viatge es fa amb la caravana: entre províncies sempre i, dins d'una, només si el mapa l'ha obert
## un traginer i hi ha parada a les dues puntes.
static func goes(from_id: StringName, to_id: StringName, mode: StringName) -> bool:
	return not PDATA.same_province(from_id, to_id) \
		or (mode == TravelInfo.CARAVAN and is_stop(from_id) and is_stop(to_id))


## Noms de les missions que venceran si passen `hours` hores.
static func quests_lost_in(hours: float) -> Array[String]:
	var out: Array[String] = []
	var arrival := DayNight.total_hours() + hours
	for quest_id: StringName in QuestManager.get_quests():
		if QuestManager.is_completed(quest_id) or QuestManager.is_failed(quest_id):
			continue
		var limit := QuestManager.deadline_hours(quest_id)
		if limit >= 0.0 and limit <= arrival:
			out.append(QuestManager.quest_name(quest_id))
	return out

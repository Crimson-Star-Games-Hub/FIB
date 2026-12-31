class_name Caravan
extends RefCounted
## Caravana: porta de capital a capital, a qualsevol que ja es conegui. Es paga amb Vaines i amb hores.
## Qui no pot pagar hi va d'escorta: no costa diners, però hi arriba malferit. Així ningú no es queda
## atrapat en una ciutat, perquè d'una província a una altra no s'hi va a peu.
##
## Cada capital té la seva parada al camp `caravan` de la fitxa, i la porta un traginer amb el diàleg
## `caravana.json`. L'acció `open_caravan` obre el mapa global en mode caravana.

const PDATA := preload("res://scripts/provincial_map_data.gd")

## Va al pas de qui camina al costat del camió, comptant les parades de nit.
const KM_PER_HOUR := 25.0
const PRICE_PER_KM := 0.25
## Part de la salut màxima que costa fer d'escorta.
## TODO(fase 4 del pla de viatges): serà un combat a la carretera.
const ESCORT_WOUND := 0.25


## Què costa el viatge, sense gastar res: `ok`, `reason`, `km`, `hours`, `price`, `escort`,
## `health_loss`, `late` (missions que venceran pel camí), `arrival`, `scene_path` i `title`.
static func evaluate(from_id: StringName, to_id: StringName) -> Dictionary:
	var out := {"ok": false, "reason": "", "km": 0, "hours": 0.0, "price": 0, "escort": false,
		"health_loss": 0.0, "late": [], "arrival": &"", "scene_path": "", "title": ""}
	if not is_stop(from_id):
		out["reason"] = "D'aquí no surt cap caravana."
	elif not is_stop(to_id) or from_id == to_id:
		out["reason"] = "La caravana no hi va."
	elif not GameState.is_provincial_location_discovered(to_id):
		out["reason"] = "Encara no saps que existeix."
	if out["reason"] != "":
		return out
	var km := PDATA.distance_km(from_id, to_id)
	var data := PDATA.location(to_id)
	out["ok"] = true
	out["km"] = km
	out["hours"] = km / KM_PER_HOUR
	out["price"] = ceili(km * PRICE_PER_KM)
	out["escort"] = GameState.inventory.vaines < int(out["price"])
	if out["escort"]:
		out["health_loss"] = GameState.travel_wound(ESCORT_WOUND)
	out["late"] = quests_lost_in(out["hours"])
	out["arrival"] = PDATA.travel_arrival(from_id, to_id)
	out["scene_path"] = SceneTransitions.scene_path(String(data["scene_id"]))
	out["title"] = String(data["travel_title"])
	return out


## Paga, fa passar les hores i deixa l'arribada a punt. La interfície carrega després `scene_path`.
static func depart(from_id: StringName, to_id: StringName) -> Dictionary:
	var trip := evaluate(from_id, to_id)
	if not trip["ok"]:
		return trip
	if trip["escort"]:
		GameState.lose_health_travelling(trip["health_loss"])
	else:
		GameState.inventory.spend_vaines(trip["price"])
	# D'on se surt sempre se sap tornar.
	GameState.discover_provincial_location(from_id)
	GameState.set_pending_arrival(trip["arrival"])
	Rest.pass_hours(trip["hours"])
	# El rellotge no avisa si les hores donen just la volta.
	QuestManager.check_deadlines()
	return trip


static func is_stop(location_id: StringName) -> bool:
	return location_id != &"" and location_id in PDATA.capitals()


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

class_name TrainLine
extends RefCounted
## El tren: una sola línia, de La Estación de Ciudad Caos a Puerto Hundido. Costa molt menys que la caravana i
## és més ràpid que qualsevol vehicle, però només hi va quan El Chapista l'ha engegat (missió «La quarta via»).
## Cada parada és el camp `train` de la fitxa, i el cotxe on es puja, `TrainCar`.

const PDATA := preload("res://scripts/provincial_map_data.gd")
const Registry := preload("res://scripts/locations/location_registry.gd")

const KM_PER_HOUR := 55.0
const PRICE_PER_KM := 0.08
## Flag que diu que el tren ja va.
const RUNNING := "tren_en_marxa"
## Lloc del mapa → fitxa on para. A Ciudad Caos no s'atura a l'entrada, sinó a l'estació.
const STOPS := {&"ciudad_caos": "caos_estacion", &"puerto_hundido": "puerto_hundido"}


static func is_running() -> bool:
	return bool(DialogueManager.get_flag(RUNNING, false))


## L'altra punta de la línia, o buit si d'aquí no en surt cap tren.
static func other_end(from_id: StringName) -> StringName:
	if not STOPS.has(from_id):
		return &""
	return STOPS.keys().filter(func(id: StringName) -> bool: return id != from_id)[0]


## Com `Caravan.evaluate()`, però sense Vaines no s'hi puja. `price` només hi és si el tren hi va.
static func evaluate(from_id: StringName, to_id: StringName) -> Dictionary:
	var out := {"ok": false, "reason": "", "late": []}
	if from_id == &"" or to_id != other_end(from_id):
		out["reason"] = "La via només va de La Estación, a Ciudad Caos, fins a Puerto Hundido."
	elif not is_running():
		out["reason"] = "El tren no funciona."
	if out["reason"] != "":
		return out
	out = Caravan.quote(from_id, to_id, KM_PER_HOUR, PRICE_PER_KM)
	var stop := Registry.by_id(STOPS[to_id])
	out["arrival"] = StringName(String(stop.train["arrival"]))
	out["scene_path"] = SceneTransitions.scene_path(stop.id)
	out["title"] = stop.title
	# D'escorta només s'hi va amb la caravana.
	if out["escort"]:
		out["ok"] = false
		out["escort"] = false
		out["reason"] = "No tens prou Vaines per al bitllet."
	return out


static func depart(from_id: StringName, to_id: StringName) -> Dictionary:
	var trip := evaluate(from_id, to_id)
	if trip["ok"]:
		Caravan.pay(from_id, trip)
	return trip

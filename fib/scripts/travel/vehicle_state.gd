class_name VehicleState
extends RefCounted
## Els vehicles del jugador: on són, quants litres tenen i què porten al maleter. L'estat viu a
## `GameState.vehicles` i es desa amb la partida. Un vehicle és sempre on s'ha deixat: només el mou
## `RoadTrip`, o la trampa del menú F1.

## Ha canviat on són els vehicles. `VehicleYard` els torna a col·locar.
signal moved

## id -> {"place": fitxa del lloc, "x", "y", "z", "yaw", "litres", "cargo": [{id, count, durability}]}
var _owned: Dictionary = {}
## Cotxes espatllats que ja no tenen res al dipòsit.
var _siphoned: Dictionary = {}


func has(id: StringName) -> bool:
	return _owned.has(String(id))


func ids_at(place: String) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: String in _owned:
		if String(_owned[id]["place"]) == place:
			out.append(StringName(id))
	return out


## Dona un vehicle al jugador. Si ja el té, no canvia res.
func grant(id: StringName, place: String, position: Vector3, yaw: float, litres := 0.0) -> bool:
	if has(id) or not VehicleCatalog.has(id):
		return false
	_owned[String(id)] = {"litres": 0.0, "cargo": []}
	add_litres(id, litres)
	park(id, place, position, yaw)
	return true


## Dona el vehicle allà on el troba el jugador (camp `found` del catàleg), o a l'aparcament del lloc.
func give(id: StringName) -> bool:
	if not VehicleCatalog.has(id):
		return false
	var found: Dictionary = VehicleCatalog.TYPES[id]["found"]
	var spot := found if found.has("position") else RoadTrip.free_spot(found["place"], id)
	return not spot.is_empty() and grant(id, found["place"], spot["position"], spot["yaw"], found["litres"])


func park(id: StringName, place: String, position: Vector3, yaw: float) -> void:
	if not has(id):
		return
	_owned[String(id)].merge({"place": place, "x": position.x, "y": position.y, "z": position.z, "yaw": yaw}, true)
	moved.emit()


func place(id: StringName) -> String:
	return String(_record(id).get("place", ""))


func position(id: StringName) -> Vector3:
	var data := _record(id)
	return Vector3(float(data.get("x", 0.0)), float(data.get("y", 0.0)), float(data.get("z", 0.0)))


func yaw(id: StringName) -> float:
	return float(_record(id).get("yaw", 0.0))


# --- Dipòsit -------------------------------------------------------------------

func litres(id: StringName) -> float:
	return float(_record(id).get("litres", 0.0))


## Afegeix (o treu) litres sense passar-se del dipòsit. Retorna els que han entrat.
func add_litres(id: StringName, amount: float) -> float:
	if not has(id):
		return 0.0
	var before := litres(id)
	var after := clampf(before + amount, 0.0, float(VehicleCatalog.TYPES[id]["tank"]))
	_owned[String(id)]["litres"] = after
	return after - before


## Litres sencers que encara hi caben.
func room(id: StringName) -> int:
	return floori(float(VehicleCatalog.TYPES[id]["tank"]) - litres(id) + 0.001) if has(id) else 0


# --- Maleter -------------------------------------------------------------------

## Llista viva del maleter: l'edita `VehicleTrunk`.
func cargo(id: StringName) -> Array:
	return _record(id).get("cargo", [])


func cargo_weight(id: StringName) -> float:
	var total := 0.0
	for entry: Dictionary in cargo(id):
		var def := ItemDB.by_id(StringName(String(entry["id"])))
		total += def.weight * int(entry["count"]) if def != null else 0.0
	return total


## Objectes modificats que hi ha als maleters: `GameState` en desa la recepta amb la partida.
func cargo_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for id: String in _owned:
		for entry: Dictionary in _owned[id]["cargo"]:
			out.append(StringName(String(entry["id"])))
	return out


# --- Cotxes espatllats -----------------------------------------------------------

func is_siphoned(car: StringName) -> bool:
	return _siphoned.has(String(car))


func mark_siphoned(car: StringName) -> void:
	_siphoned[String(car)] = true


# --- Partida desada ----------------------------------------------------------------

func clear() -> void:
	_owned.clear()
	_siphoned.clear()


func to_save_data() -> Dictionary:
	return {"owned": _owned.duplicate(true), "siphoned": _siphoned.keys()}


func restore(data: Dictionary) -> void:
	clear()
	var owned: Dictionary = data.get("owned", {})
	for id: String in owned:
		if VehicleCatalog.has(StringName(id)):
			_owned[id] = (owned[id] as Dictionary).duplicate(true)
			for entry: Dictionary in _owned[id].get("cargo", []):
				entry["count"] = int(entry["count"])
	for car: String in data.get("siphoned", []):
		_siphoned[car] = true
	moved.emit()


func _record(id: StringName) -> Dictionary:
	return _owned.get(String(id), {})

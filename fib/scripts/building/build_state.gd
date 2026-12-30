class_name BuildState
extends RefCounted
## Què hi ha construït a cada zona de construcció i què hi ha al seu magatzem.
## L'estat viu a `GameState.building` i es desa amb la partida.
##
## Les posicions són locals a la zona (`BuildZone`): si l'edifici es mou, les
## peces el segueixen. Una zona que el jugador no ha trepitjat mai no té
## registre; `start()` hi posa els mobles que ja hi havia.

## Ha canviat alguna cosa d'una zona (peces o magatzem).
signal changed(zone: StringName)

## Zona -> {"next": int, "pieces": [registre], "stored": {id: quantitat}}
var _zones: Dictionary = {}


func is_started(zone: StringName) -> bool:
	return _zones.has(String(zone))


## Primera visita: la zona comença amb `defaults` (vegeu `make_record`).
func start(zone: StringName, defaults: Array) -> void:
	if is_started(zone):
		return
	_zones[String(zone)] = {"next": 1, "pieces": [], "stored": {}}
	for item in defaults:
		add(zone, make_record(StringName(item["id"]), item["pos"], float(item.get("yaw", 0.0)),
			int(item.get("support", 0)), bool(item.get("original", false))))


## Registre d'una peça. `support` és el `uid` de la peça que l'aguanta (0 = la
## sala) i `original`, si ja hi era abans que el jugador hi construís.
static func make_record(id: StringName, pos: Vector3, yaw: float, support := 0,
		original := false) -> Dictionary:
	return {
		"id": String(id), "x": pos.x, "y": pos.y, "z": pos.z, "yaw": yaw,
		"support": support, "original": original,
	}


static func record_transform(record: Dictionary) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, float(record["yaw"])),
		Vector3(float(record["x"]), float(record["y"]), float(record["z"])))


func pieces(zone: StringName) -> Array:
	return _zone(zone).get("pieces", [])


func piece(zone: StringName, uid: int) -> Dictionary:
	for record in pieces(zone):
		if int(record["uid"]) == uid:
			return record
	return {}


## Afegeix el registre i en retorna el `uid`. Els `uid` no es reaprofiten mai:
## són la clau del contingut dels armaris.
func add(zone: StringName, record: Dictionary) -> int:
	if not is_started(zone):
		start(zone, [])
	var data := _zone(zone)
	var uid := int(data["next"])
	data["next"] = uid + 1
	record["uid"] = uid
	(data["pieces"] as Array).append(record)
	changed.emit(zone)
	return uid


func move(zone: StringName, uid: int, pos: Vector3, yaw: float, support: int) -> bool:
	var record := piece(zone, uid)
	if record.is_empty():
		return false
	record["x"] = pos.x
	record["y"] = pos.y
	record["z"] = pos.z
	record["yaw"] = yaw
	record["support"] = support
	changed.emit(zone)
	return true


func remove(zone: StringName, uid: int) -> bool:
	var list := pieces(zone)
	for i in range(list.size()):
		if int(list[i]["uid"]) == uid:
			list.remove_at(i)
			changed.emit(zone)
			return true
	return false


## Totes les peces que descansen sobre `uid`, també les que ho fan indirectament.
func dependents(zone: StringName, uid: int) -> Array[int]:
	var out: Array[int] = []
	var pending: Array[int] = [uid]
	while not pending.is_empty():
		var current: int = pending.pop_back()
		for record in pieces(zone):
			var other := int(record["uid"])
			if int(record["support"]) == current and other != uid and not out.has(other):
				out.append(other)
				pending.append(other)
	return out


# --- Magatzem ------------------------------------------------------------------

func stored_count(zone: StringName, id: StringName) -> int:
	return int((_zone(zone).get("stored", {}) as Dictionary).get(String(id), 0))


func stored_ids(zone: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for key in (_zone(zone).get("stored", {}) as Dictionary):
		out.append(StringName(key))
	return out


func store(zone: StringName, id: StringName) -> void:
	if not is_started(zone):
		start(zone, [])
	var stored: Dictionary = _zone(zone)["stored"]
	stored[String(id)] = int(stored.get(String(id), 0)) + 1
	changed.emit(zone)


func take_stored(zone: StringName, id: StringName) -> bool:
	var count := stored_count(zone, id)
	if count <= 0:
		return false
	var stored: Dictionary = _zone(zone)["stored"]
	if count == 1:
		stored.erase(String(id))
	else:
		stored[String(id)] = count - 1
	changed.emit(zone)
	return true


# --- Guardat -------------------------------------------------------------------

func to_save_data() -> Dictionary:
	return _zones.duplicate(true)


## Restaura l'estat desat. Una peça que ja no és al catàleg es descarta.
func restore(data: Dictionary) -> void:
	_zones.clear()
	for key in data:
		var source: Dictionary = data[key] if data[key] is Dictionary else {}
		var zone := {"next": maxi(1, int(source.get("next", 1))), "pieces": [], "stored": {}}
		for raw in source.get("pieces", []):
			if not (raw is Dictionary) or not BuildCatalog.has(StringName(raw.get("id", ""))):
				continue
			var record := make_record(StringName(raw["id"]),
				Vector3(float(raw.get("x", 0.0)), float(raw.get("y", 0.0)), float(raw.get("z", 0.0))),
				float(raw.get("yaw", 0.0)), int(raw.get("support", 0)), bool(raw.get("original", false)))
			record["uid"] = int(raw.get("uid", 0))
			zone["next"] = maxi(int(zone["next"]), int(record["uid"]) + 1)
			(zone["pieces"] as Array).append(record)
		var stored: Dictionary = source.get("stored", {})
		for id in stored:
			if BuildCatalog.has(StringName(id)) and int(stored[id]) > 0:
				zone["stored"][String(id)] = int(stored[id])
		_zones[String(key)] = zone


func clear() -> void:
	_zones.clear()


func _zone(zone: StringName) -> Dictionary:
	return _zones.get(String(zone), {})

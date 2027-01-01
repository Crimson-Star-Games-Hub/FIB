extends RefCounted
## Unió entre dos districtes de la mateixa ciutat: la porta de l'un és la mateixa porta de l'altre.
##
## Tot surt de les taules: la sortida de A cap a B, la de B cap a A i les arribades de les fitxes, que
## diuen quin costat és el de dins. `transform` porta un punt del món de B al món de A.

const REGISTRY := preload("res://scripts/locations/location_registry.gd")
const CAOS := preload("res://scripts/caos_unions.gd")
const TABLE := "res://scripts/ciutats/maqueta_%s.gd"

static var _cache: Dictionary = {}


static func table(id: String) -> Dictionary:
	var path := TABLE % id
	if not ResourceLoader.exists(path):
		return {}
	return (load(path) as GDScript).get_script_constant_map()


## Unions de `id`: [{id, arrival, title, at, out, half, transform}]. `at` és el centre de la porta a
## cota de terra, i `out` la direcció cap enfora. Els interiors i les altres ciutats no hi són.
static func links(id: String) -> Array[Dictionary]:
	if _cache.has(id):
		return _cache[id]
	var found: Array[Dictionary] = []
	for pas: Dictionary in CAOS.PASSOS.get(id, []):
		found.append(_join(CAOS.porta(pas), CAOS.porta(CAOS.tornada(id, pas)), pas["a"], pas["arrival"], pas["title"]))
	for row: Array in _exits(id):
		var here := _gate(id, row)
		var there := _twin(id, row)
		if here.is_empty() or there.is_empty() or found.any(func(l: Dictionary) -> bool: return l["id"] == row[0]):
			continue
		found.append(_join(here, there, row[0], row[1], row[2]))
	_cache[id] = found
	return found


static func _join(here: Dictionary, there: Dictionary, id: String, arrival: StringName, title: String) -> Dictionary:
	var turn := (there["out"] as Vector3).signed_angle_to(-(here["out"] as Vector3), Vector3.UP)
	var basis := Basis(Vector3.UP, turn)
	here.merge({
		"id": id, "arrival": arrival, "title": title,
		"transform": Transform3D(basis, (here["at"] as Vector3) - basis * (there["at"] as Vector3)),
		"twin": there,
	})
	return here


static func is_exterior(id: String) -> bool:
	var data := table(id)
	return not data.is_empty() and not bool(data.get("INTERIOR", false))


static func _exits(id: String) -> Array:
	return table(id).get("SORTIDES", []).filter(func(row: Array) -> bool:
		return row[0] != "mapa" and is_exterior(String(row[0])))


## La sortida de tornada que queda més a prop d'on arriba qui ve de `id`.
static func _twin(id: String, row: Array) -> Dictionary:
	var def = REGISTRY.by_id(row[0])
	if def == null or not def.arrivals.has(String(row[1])):
		return {}
	var landing: Vector3 = def.arrivals[String(row[1])]["position"]
	var best := {}
	var near := INF
	for back: Array in _exits(row[0]):
		if back[0] != id:
			continue
		var gate := _gate(row[0], back)
		if not gate.is_empty() and landing.distance_to(gate["at"]) < near:
			near = landing.distance_to(gate["at"])
			best = gate
	return best if near < 16.0 else {}


static func _gate(id: String, row: Array) -> Dictionary:
	var at := Vector3(row[3], row[4], row[5])
	var inside := Vector3.ZERO
	# El costat de dins és el de l'arribada més propera d'aquest mateix lloc.
	var near := INF
	for arrival: Dictionary in REGISTRY.by_id(id).arrivals.values():
		var p: Vector3 = arrival["position"]
		if p.distance_to(at) < near:
			near = p.distance_to(at)
			inside = p
	var along_x: bool = row[6] < row[7]
	var out := Vector3(signf(at.x - inside.x), 0, 0) if along_x else Vector3(0, 0, signf(at.z - inside.z))
	if out == Vector3.ZERO:
		return {}
	return {"at": at, "out": out, "half": float(row[7] if along_x else row[6]) * 0.5}

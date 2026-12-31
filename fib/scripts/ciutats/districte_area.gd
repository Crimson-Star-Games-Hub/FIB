extends RefCounted
## Rectangles que ocupen els districtes veïns, el seu mar i els camins de sortida, vistos des d'aquí.

const UNIO := preload("res://scripts/ciutats/districte_unio.gd")
const SIDE := 8.0
const ROAD_HALF := 8.0
const ROAD_LONG := 190.0
const ANY := 1.0e6


## Rectangle que ocupa el districte veí.
static func empremta(link: Dictionary) -> Rect2:
	var lim: Array = UNIO.table(link["id"]).get("LIMITS", [60.0, -60.0, 60.0])
	return _aqui(link, [-lim[0] - SIDE, lim[0] + SIDE, lim[1] - SIDE, lim[2] + SIDE])


## Aigües del veí, enllà de la porta. Amb `below`, només les que queden per sota d'aquesta cota.
static func mars(link: Dictionary, below := ANY) -> Array[Rect2]:
	var list: Array[Rect2] = []
	for row: Array in UNIO.table(link["id"]).get("AIGUA", []):
		if float(row[4]) + (link["transform"] as Transform3D).origin.y < below:
			var r := tall(row, link["twin"])
			if r[1] > r[0] and r[3] > r[2]:
				list.append(_aqui(link, r))
	return list


## Retalla [x0, x1, z0, z1, ...] al costat de dins de la porta `gate`.
static func tall(row: Array, gate: Dictionary) -> Array:
	var r := row.duplicate()
	var at: Vector3 = gate["at"]
	var out: Vector3 = gate["out"]
	if out.z > 0.5:
		r[3] = minf(r[3], at.z)
	elif out.z < -0.5:
		r[2] = maxf(r[2], at.z)
	elif out.x > 0.5:
		r[1] = minf(r[1], at.x)
	else:
		r[0] = maxf(r[0], at.x)
	return r


## Camí recte que surt d'una porta cap al mapa: `row` és la fila de `SORTIDES`.
static func cami(row: Array, limits: Array) -> Rect2:
	var x := float(row[3])
	var z := float(row[5])
	if row[6] < row[7]:
		return Rect2(x if x > 0.0 else x - ROAD_LONG, z - ROAD_HALF, ROAD_LONG, ROAD_HALF * 2.0)
	var south := absf(z - float(limits[2])) < absf(z - float(limits[1]))
	return Rect2(x - ROAD_HALF, z if south else z - ROAD_LONG, ROAD_HALF * 2.0, ROAD_LONG)


## `a` sense la part que tapa `b`: fins a quatre rectangles.
static func resta(a: Rect2, b: Rect2) -> Array[Rect2]:
	var c := a.intersection(b)
	if not c.has_area():
		return [a]
	var list: Array[Rect2] = []
	for r: Rect2 in [
		Rect2(a.position.x, a.position.y, a.size.x, c.position.y - a.position.y),
		Rect2(a.position.x, c.end.y, a.size.x, a.end.y - c.end.y),
		Rect2(a.position.x, c.position.y, c.position.x - a.position.x, c.size.y),
		Rect2(c.end.x, c.position.y, a.end.x - c.end.x, c.size.y),
	]:
		if r.size.x > 0.01 and r.size.y > 0.01:
			list.append(r)
	return list


static func _aqui(link: Dictionary, r: Array) -> Rect2:
	var here: AABB = (link["transform"] as Transform3D) * AABB(Vector3(r[0], 0, r[2]), Vector3(r[1] - r[0], 1, r[3] - r[2]))
	return Rect2(here.position.x, here.position.z, here.size.x, here.size.z)

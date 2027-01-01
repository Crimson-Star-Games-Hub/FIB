class_name CiutatRelleu
extends RefCounted
## Relleu del terreny d'una ciutat de taula: pujades i baixades, i el fons de l'aigua.
##
## Les taules s'escriuen planes, com sempre, i el relleu hi passa per sota: cada terra, cada
## peça, cada llum i cada persona puja o baixa el que diu `alcada(x, z)` en aquell punt. Sota
## cada edifici el terreny fa una esplanada, perquè cap casa no quedi a l'aire ni colgada.
##
##   RELLEU := [[x, z, radi x, radi z, alçada], ...]   turons (alçada positiva) i clots (negativa)
##   LLIT   := {"fons": -1.8, "riba": 6.0, "vora": 0.3}  fons de l'aigua, en metres respecte de la cota
##             del terra inundat: fondària a partir de `riba` metres de la terra ferma, i alçada
##             de la sorra que s'hi acumula a tocar. Sense `LLIT`, el fons és pla.
##             "bancs": [[x, z, radi x, radi z, cota], ...] són illes de fang que surten de l'aigua.
##
## Prop de cada sortida i de l'arribada el relleu torna a ser zero: així encaixa amb el
## districte del costat i amb les portes.

const CELL := 1.0
## Marge de la quadrícula per fora de LIMITS.
const MARGIN := 24.0
## Distància de la sortida on comença i on acaba de créixer el relleu.
const EXIT_FLAT := 5.0
const EXIT_BLEND := 18.0
## Esplanada de cada peça: metres de vora plana i metres de transició.
const PAD_FLAT := 0.35
const PAD_BLEND := 2.6
## Les peces més petites que això seguixen el pendent, sense esplanada.
const PAD_MIN := 1.6
const PAD_FOOT := 0.3
## Esplanada de fang al voltant del que toca el fons de l'aigua.
const SILT_BLEND := 3.4
const SILT_TOP := 0.04
## Part del radi d'un banc de fang que fa de platja.
const BANK_EDGE := 0.24
## Peces que suren: no acumulen fang.
const AFLOAT: Array[String] = ["VLC_PlataformaBidons", "VLC_PasseraPenjada", "VLC_PontBarques", "VLC_MercatFlotant",
	"VLC_HortFlotant", "VLC_CasaBarcassa", "VLC_EmbarcadorFacana"]

var origin := Vector2.ZERO
var columns := 0
var rows := 0
## Alçada que se suma a la terra ferma, i cota del fons (o INF si no n'hi ha).
var land := PackedFloat32Array()
var bed := PackedFloat32Array()
var has_land := false
var has_bed := false
var _bumps: Array = []
var _flat: Array[Vector2] = []
var _noise := FastNoiseLite.new()


## Relleu de cada taula: el fan servir el lloc i els districtes que el veuen de lluny.
static var _made: Dictionary = {}


static func fet(table: Script) -> bool:
	return _made.has(table.resource_path)


## El relleu d'una taula (`maqueta_<id>.gd`), o null si és plana.
static func de(table: Script) -> CiutatRelleu:
	if not _made.has(table.resource_path):
		var values := table.get_script_constant_map()
		var read := func(key: String, other: Variant) -> Variant: return values.get(key, other)
		_made[table.resource_path] = make(read, places(read))
	return _made[table.resource_path]


## Totes les peces de la taula, amb les repetides: [{nom, pos, gir, fons, opcions}].
static func places(table: Callable) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row: Array in table.call("PECES", []):
		out.append(_place(row[0], Vector3(row[1], row[2], row[3]), row[4], row[5] if row.size() > 5 else {}))
	for row: Array in table.call("TIRES", []):
		out.append_array(tira(row))
	for row: Array in table.call("RODES", []):
		out.append_array(roda(row))
	return out


static func _place(nom: String, pos: Vector3, gir: float, opcions: Dictionary) -> Dictionary:
	return {"nom": nom, "pos": pos, "gir": gir, "fons": opcions.get("fons", false), "opcions": opcions}


## Repeteix una peça cap a la seva dreta (l'eix X de la peça, ja girat).
static func tira(row: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var pas: Vector3
	if row[6] is Array:
		pas = Vector3(row[6][0], row[6][1], row[6][2])
	else:
		pas = Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(row[4])) * float(row[6])
	for i in int(row[5]):
		out.append(_place(row[0], Vector3(row[1], row[2], row[3]) + pas * i, row[4], row[7] if row.size() > 7 else {}))
	return out


## Reparteix una peça en cercle; `primera` i `última` deixen un tram obert.
static func roda(row: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var opcions: Dictionary = row[9] if row.size() > 9 else {}
	for i in range(int(row[6]), int(row[7]) + 1):
		var angle := 360.0 / float(row[5]) * i + float(opcions.get("desfasa", 0.0))
		var away := Vector3(0, 0, row[4]).rotated(Vector3.UP, deg_to_rad(angle))
		out.append(_place(row[0], Vector3(row[1], row[2], row[3]) + away, angle + float(row[8]), opcions))
	return out


## `places` són les peces de la taula: [{nom, pos, gir, fons}]. Torna null si la ciutat no té relleu.
static func make(table: Callable, places: Array[Dictionary]) -> CiutatRelleu:
	var bumps: Array = table.call("RELLEU", [])
	var cfg: Dictionary = table.call("LLIT", {})
	var lim: Array = table.call("LIMITS", [])
	if lim.is_empty() or (bumps.is_empty() and cfg.is_empty()):
		return null
	var out := CiutatRelleu.new()
	out._bumps = bumps
	out._noise.seed = 31
	out._noise.frequency = 0.09
	out.origin = Vector2(-float(lim[0]) - MARGIN, float(lim[1]) - MARGIN)
	out.columns = int(ceilf((float(lim[0]) + MARGIN) * 2.0 / CELL)) + 1
	out.rows = int(ceilf((float(lim[2]) - float(lim[1]) + MARGIN * 2.0) / CELL)) + 1
	for row: Array in table.call("SORTIDES", []):
		out._flat.append(Vector2(row[3], row[5]))
	var start: Array = table.call("ARRIBADA", [])
	if not start.is_empty():
		out._flat.append(Vector2(start[0], start[2]))
	if not bumps.is_empty():
		out._shape_land(places)
	if not cfg.is_empty():
		out._shape_bed(cfg, table.call("TERRES", []), table.call("AIGUA", []), places)
	return out


func area() -> Rect2:
	return Rect2(origin, Vector2(columns - 1, rows - 1) * CELL)


## Metres que puja (o baixa) la terra ferma en aquest punt.
func alcada(x: float, z: float) -> float:
	return _read(land, x, z) if has_land else 0.0


## Cota del fons de l'aigua en aquest punt.
func fons(x: float, z: float) -> float:
	return _read(bed, x, z)


func _read(grid: PackedFloat32Array, x: float, z: float) -> float:
	var u := clampf((x - origin.x) / CELL, 0.0, columns - 1.001)
	var v := clampf((z - origin.y) / CELL, 0.0, rows - 1.001)
	var i := int(u)
	var j := int(v)
	var at := j * columns + i
	return lerpf(lerpf(grid[at], grid[at + 1], u - i), lerpf(grid[at + columns], grid[at + columns + 1], u - i), v - j)


## Turons i clots abans de fer les esplanades.
func _hills(x: float, z: float) -> float:
	var total := 0.0
	for b: Array in _bumps:
		var t := 1.0 - Vector2((x - b[0]) / b[2], (z - b[1]) / b[3]).length()
		if t > 0.0:
			total += float(b[4]) * t * t * (3.0 - 2.0 * t)
	if total == 0.0:
		return 0.0
	for p in _flat:
		total *= smoothstep(EXIT_FLAT, EXIT_BLEND, p.distance_to(Vector2(x, z)))
	return total


func _shape_land(places: Array[Dictionary]) -> void:
	has_land = true
	land.resize(columns * rows)
	for j in rows:
		for i in columns:
			land[j * columns + i] = _hills(origin.x + i * CELL, origin.y + j * CELL)
	var pads: Array = []
	for p in places:
		for box: Array in _feet(p):
			var pos: Vector3 = p["pos"]
			pads.append([box, _hills(pos.x, pos.z)])
	_pad(land, pads, PAD_BLEND)


func _shape_bed(cfg: Dictionary, grounds: Array, waters: Array, places: Array[Dictionary]) -> void:
	has_bed = true
	bed.resize(columns * rows)
	var level := waters[0][4] as float
	var dry: Array[Rect2] = []
	for g: Array in grounds:
		if float(g[4]) > level:
			dry.append(Rect2(g[0], g[2], g[1] - g[0], g[3] - g[2]))
	var deep: float = cfg["fons"]
	var reach: float = cfg.get("riba", 6.0)
	var lip: float = cfg.get("vora", 0.3)
	for j in rows:
		for i in columns:
			var p := origin + Vector2(i, j) * CELL
			var shore := INF
			for r in dry:
				shore = minf(shore, Vector2(maxf(maxf(r.position.x - p.x, p.x - r.end.x), 0.0),
					maxf(maxf(r.position.y - p.y, p.y - r.end.y), 0.0)).length())
			var n := _noise.get_noise_2d(p.x, p.y)
			var m := _noise.get_noise_2d(p.x * 3.1 + 70.0, p.y * 3.1)
			var near := 1.0 - smoothstep(0.0, reach * (1.0 + n * 1.5), shore)
			var level_here := lerpf(deep + n * 0.5 + m * 0.15, lip + n * 0.8 + m * 0.25, near)
			for b: Array in cfg.get("bancs", []):
				var t := 1.0 - Vector2((p.x - b[0]) / b[2], (p.y - b[1]) / b[3]).length() + n * 0.12
				level_here = lerpf(level_here, float(b[4]) + n * 0.12, smoothstep(0.0, BANK_EDGE, t))
			bed[j * columns + i] = level_here
	var pads: Array = []
	for p in places:
		if AFLOAT.any(func(start: String) -> bool: return String(p["nom"]).begins_with(start)):
			continue
		if (p["pos"] as Vector3).y < level:
			for box: Array in _feet(p):
				pads.append([box, (p["pos"] as Vector3).y - SILT_TOP])
	_pad(bed, pads, SILT_BLEND, true)


## Petjades d'una peça: [centre, eix x, eix z, mitges mides]. Només el que toca a terra.
func _feet(p: Dictionary) -> Array:
	var out: Array = []
	if p["fons"]:
		return out
	var xf := Transform3D(Basis(Vector3.UP, deg_to_rad(p["gir"])), p["pos"])
	var solids: Array = CityKit.catalog().get(p["nom"], {}).get("solids", [])
	if String(p["nom"]).begins_with("RV_"):
		return out
	for raw: Array in solids:
		if float(raw[1]) - float(raw[4]) * 0.5 > PAD_FOOT or maxf(raw[3], raw[5]) < PAD_MIN:
			continue
		var local := xf * Transform3D(Basis(Vector3.UP, deg_to_rad(raw[6])), Vector3(raw[0], raw[1], raw[2]))
		out.append([Vector2(local.origin.x, local.origin.z), Vector2(local.basis.x.x, local.basis.x.z),
			Vector2(local.basis.z.x, local.basis.z.z), Vector2(raw[3], raw[5]) * 0.5])
	return out


## Aplana la quadrícula sota cada petjada i hi fa una transició al voltant.
func _pad(grid: PackedFloat32Array, pads: Array, blend: float, only_raise := false) -> void:
	var sum := PackedFloat32Array()
	var weight := PackedFloat32Array()
	var most := PackedFloat32Array()


	sum.resize(grid.size())
	weight.resize(grid.size())
	most.resize(grid.size())
	for pad: Array in pads:
		var c: Vector2 = pad[0][0]
		var ax: Vector2 = pad[0][1]
		var az: Vector2 = pad[0][2]
		var half: Vector2 = pad[0][3]
		var reach := ax.abs() * half.x + az.abs() * half.y + Vector2.ONE * (PAD_FLAT + blend)
		var lo := ((c - reach - origin) / CELL).floor()
		var hi := ((c + reach - origin) / CELL).ceil()
		for j in range(maxi(0, int(lo.y)), mini(rows - 1, int(hi.y)) + 1):
			for i in range(maxi(0, int(lo.x)), mini(columns - 1, int(hi.x)) + 1):
				var d := origin + Vector2(i, j) * CELL - c
				var over := (Vector2(d.dot(ax), d.dot(az)).abs() - half).max(Vector2.ZERO)
				var w := 1.0 - smoothstep(PAD_FLAT, PAD_FLAT + blend, over.length())
				if w <= 0.0:
					continue
				var at := j * columns + i
				var k := w * w * w * w
				sum[at] += k * float(pad[1])
				weight[at] += k
				most[at] = maxf(most[at], w)
	for at in grid.size():
		if weight[at] > 0.0:
			var level := lerpf(grid[at], sum[at] / weight[at], most[at])
			grid[at] = maxf(grid[at], level) if only_raise else level

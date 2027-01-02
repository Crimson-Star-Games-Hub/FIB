class_name CiutatDesgast
extends RefCounted
## Un segle i mig d'abandonament damunt d'una ciutat ja muntada: materials bruts i runa,
## brossa, herba i cotxes cremats per terra. Les quantitats són a `ciutat_desgast_dades.gd`.
##
## `maqueta_world.gd` crida `begin()` abans de posar cap peça, perquè demanin ja els materials
## bruts, i `finish()` quan ja hi són totes, per saber on hi ha parets, portes i passos.
## El repartiment surt sempre igual: la llavor és el nom del lloc.

const DADES := preload("res://scripts/ciutats/ciutat_desgast_dades.gd")
const CELL := 6.0
const CHUNK := 34.0
## Fins a quina distància busca una paret on arrambar una peça.
const WALL_REACH := 3.0
const TRIES := 9
## Pas lliure que ha de quedar davant d'una peça que topa.
const WALK := 1.7
const DOOR_CLEAR := 1.8
const EXIT_CLEAR := 2.6
const ARRIVAL_CLEAR := 3.0
const PASS_CLEAR := 2.2
const NPC_CLEAR := 0.9
## Un terra més alt que això sobre l'arribada és un sostre o un terrat.
const MAX_RISE := 6.0
const MAX_RISE_INTERIOR := 1.6
## Part de l'alçada d'una runa que topa: s'hi pot pujar trepitjant-la.
const SOLID_HEIGHT := 0.6
## Distància on desapareix, segons la mida.
const SEE_SMALL := 28.0
const SEE_MEDIUM := 40.0
const SEE_LARGE := 90.0
const FLOAT_SINK := 0.06
## De les peces escasses, cada lloc només en fa servir una part, i més quantitat de cada una:
## menys crides de dibuix i un aspecte propi a cada districte.
const RARE := 2.0
const RARE_KEPT := 0.55
const RARE_BOOST := 1.6

## Ho apaguen les mesures de rendiment, per comparar.
static var apagat := false

var _world: Node3D
var _row: Dictionary
var _boxes: Dictionary = {}
var _taken: Dictionary = {}
var _keep: Array = []       # [Vector2, radi]
var _rects: Array[Rect2] = []
## On només es pot posar el que es travessa caminant.
var _walk_rects: Array[Rect2] = []
var _grounds: Array = []
var _waters: Array = []


static func id_of(world: Node3D) -> String:
	var table := world.get("dades") as Script
	return "" if table == null else table.resource_path.get_file().get_basename().trim_prefix("maqueta_")


## Abans de posar peces: els materials que es demanin a partir d'ara surten bruts.
static func begin(world: Node3D) -> void:
	var row: Dictionary = {} if apagat else DADES.CIUTATS.get(id_of(world), {})
	CityMaterialLibrary.decay = row.get("decay", 0.0)
	CityMaterialLibrary.decay_moss = row.get("molsa", 0.5)
	CityMaterialLibrary.decay_ground = row.get("cota", 0.0)


static func finish(world: Node3D) -> void:
	var id := id_of(world)
	if DADES.CIUTATS.has(id) and not apagat:
		var work := CiutatDesgast.new(world, id)
		work._build(work.pla(id))
	CityMaterialLibrary.decay = 0.0


## Com `finish`, amb el repartiment calculat a part i la runa posada a trossos.
static func finish_in_slices(world: Node3D, pause: Callable) -> void:
	var id := id_of(world)
	if DADES.CIUTATS.has(id) and not apagat:
		var work := CiutatDesgast.new(world, id)
		# El catàleg es llegeix el primer cop que es demana: millor ara que des de l'altre fil.
		_size("RV_")
		await pause.call()
		if FeinaAPart.tancant: return
		var items: Array[Dictionary] = []
		await FeinaAPart.fes(world.get_tree(), func() -> void: items.assign(work.pla(id)))
		if FeinaAPart.tancant: return
		await work._build(items, pause)
		if FeinaAPart.tancant: return
	CityMaterialLibrary.decay = 0.0


func _init(world: Node3D, id: String) -> void:
	_world = world
	_row = DADES.CIUTATS.get(id, {})
	_read_world(id)


## Què va on: [{nom, xf, radi, topa, lloc}]. No crea cap node.
func pla(id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var area := _area(_grounds)
	var wet := _area(_waters)
	for k in DADES.PECES.size():
		var spec: Array = DADES.PECES[k]
		var share: float = _row.get(spec[1], 0.0)
		if share <= 0.0:
			continue
		var rng := RandomNumberGenerator.new()
		rng.seed = hash("%s|%d" % [id, k])
		var water: bool = spec[2] == "aigua"
		if float(spec[3]) < RARE and not water:
			if rng.randf() > RARE_KEPT:
				continue
			share *= RARE_BOOST
		var wanted := (wet if water else area) / 1000.0 * float(spec[3]) * share
		var count := int(wanted) + (1 if rng.randf() < fposmod(wanted, 1.0) else 0)
		for i in count:
			for t in TRIES:
				var item := _try(spec, rng, _waters if water else _grounds)
				if not item.is_empty():
					out.append(item)
					_take(item)
					break
	return out


func _try(spec: Array, rng: RandomNumberGenerator, areas: Array) -> Dictionary:
	if areas.is_empty():
		return {}
	var at := _sample(areas, rng)
	var scale := rng.randf_range(spec[4], spec[5])
	var size := _size(spec[0]) * scale
	var half := Vector2(size.x, size.z) * 0.5
	var radius := half.length() * 0.8
	var p := Vector2(at.x, at.z)
	var yaw := rng.randf() * TAU
	if spec[2] in ["paret", "mur"]:
		var wall := _nearest(p, at.y, spec[2] == "mur")
		if wall.is_empty() or wall["d"] <= 0.0 or wall["d"] > WALL_REACH:
			return {}
		var n: Vector2 = wall["n"]
		var on_wall: bool = spec[2] == "mur"
		if on_wall and wall["top"] < at.y + size.y:
			return {}
		p = wall["p"] + n * (half.y * (0.0 if on_wall else 0.9) + 0.03)
		yaw = atan2(n.x, n.y) + (0.0 if on_wall else rng.randf_range(-0.25, 0.25) + (PI if rng.randf() < 0.5 else 0.0))
		radius = maxf(half.x, half.y) * 0.9
		if spec[6] and not _free(p + n * (half.y + WALK * 0.5), at.y, WALK * 0.5):
			return {}
	elif not _free(p, at.y, radius + (WALK if spec[6] else 0.1)):
		return {}
	if not is_equal_approx(_top(areas, p), at.y) or (areas == _grounds and _under_water(p, at.y)):
		return {}
	for off: Vector2 in [Vector2(half.x, 0), Vector2(-half.x, 0), Vector2(0, half.y), Vector2(0, -half.y)]:
		var q := p + off.rotated(-yaw)
		if spec[2] != "mur" and not is_equal_approx(_top(areas, q), at.y):
			return {}
	if not _allowed(p, radius, spec[6]) or _crowded(p, radius * (0.9 if spec[2] == "mur" else 0.75)):
		return {}
	if spec[2] == "paret" and _inside(p, at.y, half.x * 0.7, half.y * 0.7, yaw):
		return {}
	var y: float = at.y - (FLOAT_SINK * 2.0 if spec[2] == "aigua" else 0.0)
	var basis := Basis(Vector3.UP, yaw).scaled(Vector3.ONE * scale)
	return {"nom": spec[0], "xf": Transform3D(basis, Vector3(p.x, y, p.y)), "radi": radius, "topa": spec[6],
		"lloc": spec[2], "mida": size}


# --- Lectura del lloc -------------------------------------------------------------------

func _read_world(id: String) -> void:
	var start: Array = _world.call("taula", "ARRIBADA", [0.0, 0.0, 0.0, 0.0])
	var rise := MAX_RISE_INTERIOR if _world.call("taula", "INTERIOR", false) else MAX_RISE
	var lim: Array = _world.call("taula", "LIMITS", [60.0, -60.0, 60.0])
	var inside := Rect2(-lim[0], lim[1], lim[0] * 2.0, lim[2] - lim[1]).grow(-0.5)
	for g: Array in _world.call("taula", "TERRES", []):
		var r := Rect2(g[0], g[2], g[1] - g[0], g[3] - g[2]).intersection(inside)
		if r.has_area() and float(g[4]) <= start[1] + rise:
			_grounds.append([r, float(g[4])])
	for w: Array in _world.call("taula", "AIGUA", []):
		var r := Rect2(w[0], w[2], w[1] - w[0], w[3] - w[2]).intersection(inside)
		if r.has_area():
			_waters.append([r, float(w[4])])
	for p: Dictionary in _world.get("posades"):
		if p["fons"]:
			continue
		# El repartiment es fa sobre la taula plana; el relleu s'hi suma en posar cada cosa.
		var xf: Transform3D = p["node"].transform
		xf.origin.y -= float(p.get("puja", 0.0))
		if String(p["nom"]).begins_with("RV_"):
			_keep.append([Vector2(xf.origin.x, xf.origin.z), 1.0, false])
			continue
		for raw: Array in CityKit.catalog().get(p["nom"], {}).get("solids", []):
			_add_box(xf * Transform3D(Basis(Vector3.UP, deg_to_rad(raw[6])), Vector3(raw[0], raw[1], raw[2])),
				Vector3(raw[3], raw[4], raw[5]) * 0.5)
		for kind: Array in [["door", DOOR_CLEAR], ["npc", NPC_CLEAR]]:
			for a: Dictionary in CityKit.anchors(p["nom"], kind[0]):
				var out := Basis(Vector3.UP, deg_to_rad(a["yaw"])) * Vector3(0, 0, kind[1] * 0.6 if kind[0] == "door" else 0.0)
				for q: Vector3 in [xf * a["position"], xf * (a["position"] + out)]:
					_keep.append([Vector2(q.x, q.z), kind[1], false])
	for row: Array in _world.call("taula", "SORTIDES", []):
		_rects.append(Rect2(row[3] - row[6] * 0.5, row[5] - row[7] * 0.5, row[6], row[7]).grow(EXIT_CLEAR))
	for r: Array in _row.get("net", []):
		_rects.append(Rect2(r[0], r[2], r[1] - r[0], r[3] - r[2]))
	for r: Array in _row.get("net_solids", []):
		_walk_rects.append(Rect2(r[0], r[2], r[1] - r[0], r[3] - r[2]))
	_keep.append([Vector2(start[0], start[2]), ARRIVAL_CLEAR, false])
	var sheet := "res://scripts/locations/%s.gd" % id
	if ResourceLoader.exists(sheet):
		var arrivals: Dictionary = (load(sheet) as GDScript).new().get("arrivals")
		for key: Variant in arrivals:
			var at: Vector3 = arrivals[key]["position"]
			_keep.append([Vector2(at.x, at.z), ARRIVAL_CLEAR, false])
	for at: Array in _world.call("taula", "PASSOS", []):
		_keep.append([Vector2(at[0], at[2]), PASS_CLEAR, true])


func _add_box(xf: Transform3D, half: Vector3) -> void:
	var c := Vector2(xf.origin.x, xf.origin.z)
	var ax := Vector2(xf.basis.x.x, xf.basis.x.z).normalized()
	var az := Vector2(xf.basis.z.x, xf.basis.z.z).normalized()
	var box := [c, ax, az, Vector2(half.x, half.z), xf.origin.y - half.y, xf.origin.y + half.y]
	var reach := ax.abs() * half.x + az.abs() * half.z + Vector2.ONE * (WALL_REACH + 0.5)
	for ix in range(floori((c.x - reach.x) / CELL), floori((c.x + reach.x) / CELL) + 1):
		for iz in range(floori((c.y - reach.y) / CELL), floori((c.y + reach.y) / CELL) + 1):
			var key := Vector2i(ix, iz)
			if not _boxes.has(key):
				_boxes[key] = []
			_boxes[key].append(box)


# --- Consultes en planta ----------------------------------------------------------------

func _area(areas: Array) -> float:
	var total := 0.0
	for a: Array in areas:
		total += (a[0] as Rect2).get_area()
	return minf(total, 14000.0)


func _sample(areas: Array, rng: RandomNumberGenerator) -> Vector3:
	var total := 0.0
	for a: Array in areas:
		total += (a[0] as Rect2).get_area()
	var pick := rng.randf() * total
	var chosen: Array = areas[-1]
	for a: Array in areas:
		pick -= (a[0] as Rect2).get_area()
		if pick <= 0.0:
			chosen = a
			break
	var r: Rect2 = chosen[0]
	return Vector3(rng.randf_range(r.position.x, r.end.x), chosen[1], rng.randf_range(r.position.y, r.end.y))


func _top(areas: Array, p: Vector2) -> float:
	var best := -INF
	for a: Array in areas:
		if (a[0] as Rect2).has_point(p):
			best = maxf(best, a[1])
	return best


func _under_water(p: Vector2, y: float) -> bool:
	return _top(_waters, p) > y


## Paret més propera: {d, p (punt de la cara), n (cap enfora), top}. `d` negativa és a dins.
func _nearest(p: Vector2, y: float, tall := false) -> Dictionary:
	var best := {}
	for b: Array in _boxes.get(Vector2i(floori(p.x / CELL), floori(p.y / CELL)), []):
		if b[4] > y + (0.4 if tall else 1.8) or b[5] < y + (2.4 if tall else 0.3):
			continue
		var d := p - (b[0] as Vector2)
		var l := Vector2(d.dot(b[1]), d.dot(b[2]))
		var h: Vector2 = b[3]
		var over := l.abs() - h
		var dist := maxf(over.x, over.y) if over.x <= 0.0 or over.y <= 0.0 else over.length()
		if not best.is_empty() and dist >= best["d"]:
			continue
		# Només serveix de paret la cara que hi ha al davant, no una cantonada.
		var along_x := over.x > over.y
		var n: Vector2 = (b[1] if along_x else b[2]) * (signf(l.x) if along_x else signf(l.y))
		var face := l
		if along_x:
			face.x = h.x * signf(l.x)
		else:
			face.y = h.y * signf(l.y)
		best = {"d": dist, "p": (b[0] as Vector2) + b[1] * face.x + b[2] * face.y, "n": n, "top": b[5],
			"corner": over.x > 0.0 and over.y > 0.0}
	return {} if best.get("corner", false) and best["d"] > 0.0 else best


func _distance(p: Vector2, y: float) -> float:
	var best := INF
	for b: Array in _boxes.get(Vector2i(floori(p.x / CELL), floori(p.y / CELL)), []):
		if b[4] > y + 1.8 or b[5] < y + 0.05:
			continue
		var d := p - (b[0] as Vector2)
		var over := Vector2(d.dot(b[1]), d.dot(b[2])).abs() - (b[3] as Vector2)
		best = minf(best, maxf(over.x, over.y) if over.x <= 0.0 or over.y <= 0.0 else over.length())
	return best


func _free(p: Vector2, y: float, radius: float) -> bool:
	return _distance(p, y) > radius


func _inside(p: Vector2, y: float, hx: float, hz: float, yaw: float) -> bool:
	for off: Vector2 in [Vector2.ZERO, Vector2(hx, 0), Vector2(-hx, 0), Vector2(0, hz), Vector2(0, -hz)]:
		if _distance(p + off.rotated(-yaw), y) < -0.25:
			return true
	return false


func _allowed(p: Vector2, radius: float, solid: bool) -> bool:
	for r in _rects + (_walk_rects if solid else []):
		if r.grow(radius).has_point(p):
			return false
	for k: Array in _keep:
		if (solid or not k[2]) and p.distance_to(k[0]) < float(k[1]) + (radius if solid else radius * 0.5):
			return false
	return true


func _crowded(p: Vector2, radius: float) -> bool:
	var c := Vector2i(floori(p.x / CELL), floori(p.y / CELL))
	for ix in range(-1, 2):
		for iz in range(-1, 2):
			for t: Array in _taken.get(c + Vector2i(ix, iz), []):
				if p.distance_to(t[0]) < (float(t[1]) + radius) * 0.8:
					return true
	return false


func _take(item: Dictionary) -> void:
	var at: Vector3 = item["xf"].origin
	var key := Vector2i(floori(at.x / CELL), floori(at.z / CELL))
	if not _taken.has(key):
		_taken[key] = []
	_taken[key].append([Vector2(at.x, at.z), item["radi"] * (0.9 if item["lloc"] == "mur" else 0.75)])


static func _size(nom: String) -> Vector3:
	if nom.begins_with("RV_"):
		var m: Array = ReservaAssets.catalog().get(nom, {}).get("mida", [1.0, 1.0, 1.0])
		return Vector3(m[0], m[1], m[2])
	return CityKit.bounds(nom).size


# --- Construcció ------------------------------------------------------------------------

func _build(items: Array[Dictionary], pause := Callable()) -> void:
	if items.is_empty():
		return
	var root := Node3D.new()
	root.name = "Desgast"
	root.set_meta(StaticBatcher.KEEP_META, true)
	_world.add_child(root)
	var solids := StaticBody3D.new()
	solids.name = "DesgastCol"
	root.add_child(solids)
	var groups := {}
	for item in items:
		if item["lloc"] != "aigua":
			var xf: Transform3D = item["xf"]
			xf.origin = _world.call("puja", xf.origin)
			item["xf"] = xf
		if not groups.has(item["nom"]):
			groups[item["nom"]] = []
		groups[item["nom"]].append([item["xf"], Color.WHITE])
		if item["topa"]:
			_solid(solids, item)
	for nom: String in groups:
		multi(root, nom, groups[nom])
		if pause.is_valid():
			await pause.call()
			if FeinaAPart.tancant: return


func _solid(body: StaticBody3D, item: Dictionary) -> void:
	var size: Vector3 = item["mida"]
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(size.x * 0.8, size.y * SOLID_HEIGHT, size.z * 0.8)
	shape.shape = box
	var xf: Transform3D = item["xf"]
	shape.transform = Transform3D(xf.basis.orthonormalized(), xf.origin + Vector3.UP * box.size.y * 0.5)
	body.add_child(shape)


## Moltes còpies d'una mateixa peça: `entries` és `[Transform3D, Color]` de cadascuna. `see` és fins a on es
## veu; sense dir-ho, surt de la mida. També el fa servir `road_world.gd` per a les mates i els arbres.
static func multi(root: Node3D, nom: String, entries: Array, see := 0.0) -> void:
	var model := ReservaAssets.make(nom) if nom.begins_with("RV_") else CityKit.make(nom)
	if model == null:
		return
	var size := _size(nom)
	var longest := maxf(size.x, maxf(size.y, size.z))
	if see <= 0.0:
		see = SEE_SMALL if size.y < 0.4 else (SEE_MEDIUM if longest < 3.0 else SEE_LARGE)
	var n := 0
	for raw in model.find_children("*", "MeshInstance3D", true, false):
		var mi := raw as MeshInstance3D
		var mesh := mi.mesh.duplicate() as ArrayMesh
		for i in mesh.get_surface_count():
			mesh.surface_set_material(i, CityMaterialLibrary.get_material(DADES.PINTA[nom]) if DADES.PINTA.has(nom)
				else mi.get_active_material(i))
		var local := mi.transform
		var up := mi.get_parent()
		while up is Node3D and up != model:
			local = (up as Node3D).transform * local
			up = up.get_parent()
		var moved := entries.map(func(e: Array) -> Array: return [(e[0] as Transform3D) * local, e[1]])
		ChunkedMultiMesh.build(root, "%s_%d" % [nom, n], moved, CHUNK,
			[{"mesh": mesh, "suffix": "", "range_end": see, "cast_shadow": size.y > 1.0}])
		n += 1
	model.free()

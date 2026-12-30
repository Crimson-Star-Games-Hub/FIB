class_name BuildStructures
extends RefCounted
## Peces d'estructura del sistema de construcció: parets, marcs de porta i de
## finestra, tarima, escales... fetes amb fusta recuperada.
##
## Cada peça es munta tauló a tauló una sola vegada (`_mesh_for`) i queda en una
## malla amb una superfície per material. Els taulons surten de `MeshFactory`,
## els materials de `RasoMaterialLibrary` i la veta de `WoodGrain`.
##
## Totes tenen l'origen al centre de la planta i la base a y = 0; la llargada va
## per X i el gruix per Z. Els extrems acaben exactament a la mida nominal (sempre
## múltiple de 0,25 m) perquè dues peces de costat es toquin sense escletxa.
## Dins d'una peça, el que es toca es posa de cap o a cotes diferents: mai dues
## cares visibles al mateix pla.

## Mida nominal de cada peça.
const SIZES := {
	&"wall": Vector3(2.0, 2.75, 0.12),
	&"wall_half": Vector3(2.0, 1.1, 0.12),
	&"wall_door": Vector3(2.0, 2.75, 0.12),
	&"wall_window": Vector3(2.0, 2.75, 0.12),
	&"floor_platform": Vector3(2.0, 0.2, 2.0),
	&"stairs": Vector3(1.0, 1.0, 1.25),
	&"ramp": Vector3(1.0, 0.2, 1.0),
	&"column": Vector3(0.25, 2.75, 0.25),
	&"railing": Vector3(2.0, 1.0, 0.09),
	&"counter_wood": Vector3(2.0, 1.0, 0.55),
}
## Forats lliures (x, y des de terra, amplada, alçada).
const DOORWAY := Rect2(-0.55, 0.0, 1.1, 2.2)
const WINDOW := Rect2(-0.5, 0.95, 1.0, 1.1)
const STEPS := 5

const Joiner := preload("res://scripts/building/build_joiner.gd")
const BOARD := Joiner.BOARD
const PAINTED := Joiner.PAINTED
const FRAME := Joiner.FRAME
const IRON := Joiner.IRON
const BEVEL := Joiner.BEVEL

# --- Fusteria (m) --------------------------------------------------------------
const PAINTED_CHANCE := 0.22
const SPLICE_CHANCE := 0.3
const CAP := 0.05
const SKIRTING := 0.11
const CASING := 0.09
const LINING := 0.03
const STUD := 0.045
## Capes de la paret, de darrere (-Z) a davant.
const HALF := 0.06
const Z_BRACE := -0.043
const Z_STUD := -0.044
const Z_PLATE := -0.047
const Z_SHEET := 0.004
const Z_BOARD := 0.030
const Z_FRONT := 0.052

static var _meshes: Dictionary = {}


static func aliases() -> Array:
	return SIZES.keys()


## Instancia una peça a l'origen de `parent`. Amb `collide`, hi afegeix la
## col·lisió de la forma real (el pas de la porta queda lliure).
static func spawn(parent: Node, asset: String, collide := false) -> Node3D:
	var alias := StringName(asset)
	if parent == null or not SIZES.has(alias):
		return null
	var wrapper := Node3D.new()
	wrapper.name = "Estructura_" + asset
	wrapper.set_meta(&"fib_asset", true)
	parent.add_child(wrapper)
	var visual := MeshInstance3D.new()
	visual.name = "Fusteria"
	visual.mesh = _mesh_for(alias)
	wrapper.add_child(visual)
	if collide:
		_add_collision(wrapper, alias)
	return wrapper


# --- Col·lisió -----------------------------------------------------------------

static func _add_collision(wrapper: Node3D, alias: StringName) -> void:
	var body := StaticBody3D.new()
	body.name = "Collision"
	wrapper.add_child(body)
	if alias == &"ramp":
		var s: Vector3 = SIZES[alias] * Vector3(0.5, 1.0, 0.5)
		var wedge := ConvexPolygonShape3D.new()
		wedge.points = PackedVector3Array([
			Vector3(-s.x, 0, s.z), Vector3(s.x, 0, s.z), Vector3(-s.x, 0, -s.z),
			Vector3(s.x, 0, -s.z), Vector3(-s.x, s.y, -s.z), Vector3(s.x, s.y, -s.z)])
		_add_shape(body, wedge, Vector3.ZERO)
		return
	for box in collision_boxes(alias):
		var shape := BoxShape3D.new()
		shape.size = (box as AABB).size
		_add_shape(body, shape, (box as AABB).get_center())


static func _add_shape(body: StaticBody3D, shape: Shape3D, pos: Vector3) -> void:
	var node := CollisionShape3D.new()
	node.shape = shape
	node.position = pos
	body.add_child(node)


## Caixes de col·lisió d'una peça, en coordenades seves (la rampa no en té: fa
## servir un tascó).
static func collision_boxes(alias: StringName) -> Array[AABB]:
	var size: Vector3 = SIZES[alias]
	var out: Array[AABB] = []
	match alias:
		&"ramp":
			pass
		&"wall_door":
			out = _boxes_around(DOORWAY, size)
		&"wall_window":
			out = _boxes_around(WINDOW, size)
			# La creu del finestró: s'hi veu i s'hi dispara, però no s'hi passa.
			var c := WINDOW.get_center()
			out.append(AABB(Vector3(c.x - 0.02, WINDOW.position.y, -0.02), Vector3(0.04, WINDOW.size.y, 0.04)))
			out.append(AABB(Vector3(WINDOW.position.x, c.y - 0.02, -0.02), Vector3(WINDOW.size.x, 0.04, 0.04)))
		&"stairs":
			var rise := size.y / STEPS
			var run := size.z / STEPS
			for i in STEPS:
				out.append(AABB(Vector3(-size.x * 0.5, i * rise, -size.z * 0.5),
					Vector3(size.x, rise, size.z - i * run)))
		_:
			out.append(AABB(Vector3(-size.x * 0.5, 0.0, -size.z * 0.5), size))
	return out


static func _boxes_around(hole: Rect2, size: Vector3) -> Array[AABB]:
	var x := size.x * 0.5
	var z := size.z * 0.5
	var out: Array[AABB] = [
		AABB(Vector3(-x, 0, -z), Vector3(hole.position.x + x, size.y, size.z)),
		AABB(Vector3(hole.end.x, 0, -z), Vector3(x - hole.end.x, size.y, size.z)),
		AABB(Vector3(hole.position.x, hole.end.y, -z), Vector3(hole.size.x, size.y - hole.end.y, size.z)),
	]
	if hole.position.y > 0.0:
		out.append(AABB(Vector3(hole.position.x, 0, -z), Vector3(hole.size.x, hole.position.y, size.z)))
	return out


# --- Peces ---------------------------------------------------------------------

static func _mesh_for(alias: StringName) -> ArrayMesh:
	if _meshes.has(alias):
		return _meshes[alias]
	var j := Joiner.new(hash(String(alias)))
	match alias:
		&"wall", &"wall_half":
			_wall(j, SIZES[alias].y, Rect2())
		&"wall_door":
			_wall(j, SIZES[alias].y, DOORWAY)
		&"wall_window":
			_wall(j, SIZES[alias].y, WINDOW)
			_sash(j, WINDOW)
		&"floor_platform":
			_platform(j)
		&"stairs":
			_stairs(j)
		&"ramp":
			_ramp(j)
		&"column":
			_column(j)
		&"railing":
			_railing(j)
		&"counter_wood":
			_counter(j)
	_meshes[alias] = j.commit()
	return _meshes[alias]


## Envà: davant, taulons verticals i sòcol; darrere, l'entramat vist sobre un
## folre horitzontal que tapa les escletxes. `hole` buit vol dir sense obertura.
static func _wall(j: Joiner, h: float, hole: Rect2) -> void:
	var top := h - CAP
	j.board(FRAME, Vector3(-1, top, -HALF), Vector3(1, h, HALF))
	if not hole.has_area():
		_panel(j, Rect2(-1, 0, 2, top), Rect2(-1, 0, 2, top))
		_studs(j, -1.0, 1.0, 0.0, top, [-0.36, 0.31])
		_brace(j, Vector2(-0.94, 0.12), Vector2(0.94, top - 0.07))
		return
	var inner := hole.grow_individual(LINING, LINING if hole.position.y > 0.0 else 0.0, LINING, LINING)
	var outer := hole.grow_individual(CASING, CASING if hole.position.y > 0.0 else 0.0, CASING, CASING)
	for side in [-1.0, 1.0]:
		var edge := -1.0 if side < 0.0 else inner.end.x
		var width := inner.position.x + 1.0
		_panel(j, Rect2(edge, 0, width, top),
			Rect2(-1.0 if side < 0.0 else outer.end.x, 0, outer.position.x + 1.0, top))
		_studs(j, edge, edge + width, 0.0, top, [])
		# Bastiment, tapajunts i nansa de cada costat.
		var x0 := inner.position.x if side < 0.0 else hole.end.x
		j.board(PAINTED, Vector3(x0, hole.position.y, -HALF), Vector3(x0 + LINING, hole.end.y, HALF))
		x0 = outer.position.x if side < 0.0 else inner.end.x
		j.board(PAINTED, Vector3(x0, inner.position.y, Z_BOARD), Vector3(x0 + CASING - LINING, inner.end.y, 0.057))
		x0 = edge if side > 0.0 else edge + width - 0.07
		for y in [0.4, 1.3, 2.0]:
			j.nail(Vector3(x0 + 0.035, y, Z_STUD), Vector3.FORWARD)
	# Llinda.
	j.board(PAINTED, Vector3(inner.position.x, hole.end.y, -HALF), Vector3(inner.end.x, inner.end.y, HALF))
	j.board(PAINTED, Vector3(outer.position.x, inner.end.y, Z_BOARD), Vector3(outer.end.x, outer.end.y, 0.059))
	_panel(j, Rect2(inner.position.x, inner.end.y, inner.size.x, top - inner.end.y),
		Rect2(outer.position.x, outer.end.y, outer.size.x, top - outer.end.y))
	_studs(j, inner.position.x, inner.end.x, inner.end.y, top, [])
	if hole.position.y <= 0.0:
		return
	# Ampit.
	j.board(PAINTED, Vector3(inner.position.x, inner.position.y, -HALF), Vector3(inner.end.x, hole.position.y, HALF))
	j.board(PAINTED, Vector3(outer.position.x, outer.position.y, Z_BOARD), Vector3(outer.end.x, inner.position.y, 0.055))
	_panel(j, Rect2(inner.position.x, 0, inner.size.x, inner.position.y),
		Rect2(outer.position.x, 0, outer.size.x, outer.position.y))
	_studs(j, inner.position.x, inner.end.x, 0.0, inner.position.y, [0.03])


## Folre (`back`) i taulons vistos (`front`), amb sòcol si arriba a terra.
static func _panel(j: Joiner, back: Rect2, front: Rect2) -> void:
	j.place = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO)
	# Folre: les mateixes posts, però ajagudes i sense escletxa.
	j.cladding(Rect2(back.position.y, -back.end.x, back.size.y, back.size.x), Z_SHEET, Z_BOARD,
		{"mat": FRAME, "gap": Vector2.ZERO, "width": Vector2(0.17, 0.27), "uneven": 0.0, "front_shade": 0.3})
	j.place = Transform3D.IDENTITY
	if front.position.y <= 0.0:
		j.board(PAINTED, Vector3(front.position.x, 0, Z_BOARD), Vector3(front.end.x, SKIRTING, HALF))
		front = Rect2(front.position.x, SKIRTING, front.size.x, front.size.y - SKIRTING)
	j.cladding(front, Z_BOARD, Z_FRONT, {"painted": PAINTED_CHANCE, "splice": SPLICE_CHANCE, "nails": 0.07})


## Entramat de darrere entre `x0` i `x1`: travesser de baix, muntants i nusos.
static func _studs(j: Joiner, x0: float, x1: float, y0: float, y1: float, inner: Array) -> void:
	j.board(FRAME, Vector3(x0, y0, Z_PLATE), Vector3(x1, y0 + 0.07, Z_SHEET))
	var low := y0 + 0.07
	var lefts: Array = [x0]
	lefts.append_array(inner)
	lefts.append(x1 - STUD)
	for i in lefts.size():
		var x: float = lefts[i]
		j.board(FRAME, Vector3(x, low, Z_STUD), Vector3(x + STUD, y1, Z_SHEET))
		if i == 0 or y1 - low < 1.5:
			continue
		var y := lerpf(low, y1, 0.48) + j.rng.randf_range(-0.09, 0.09)
		j.board(FRAME, Vector3(lefts[i - 1] + STUD, y, Z_STUD + 0.003), Vector3(x, y + STUD, Z_SHEET))


## Riostra clavada en diagonal per damunt dels muntants.
static func _brace(j: Joiner, from: Vector2, to: Vector2) -> void:
	var dir := to - from
	var basis := Basis(Vector3.BACK, dir.angle())
	var mid := (from + to) * 0.5
	j.beam(BOARD, Vector3(dir.length(), 0.085, 0.015), Transform3D(basis, Vector3(mid.x, mid.y, Z_BRACE - 0.0075)), BEVEL)
	for t in [0.02, 0.33, 0.67, 0.98]:
		var p := from.lerp(to, t)
		for s in [-0.02, 0.02]:
			j.nail(Vector3(p.x + s, p.y - s * 0.5, Z_BRACE - 0.015), Vector3.FORWARD)


## Bastidor i creu de la finestra, sense vidre: fa molt que no n'hi ha.
static func _sash(j: Joiner, hole: Rect2) -> void:
	var a := hole.position
	var b := hole.end
	var c := hole.get_center()
	var w := 0.045
	for x in [a.x, b.x - w]:
		j.board(PAINTED, Vector3(x, a.y, -0.018), Vector3(x + w, b.y, 0.018))
	for y in [a.y, b.y - w]:
		j.board(PAINTED, Vector3(a.x + w, y, -0.016), Vector3(b.x - w, y + w, 0.016))
	j.board(PAINTED, Vector3(c.x - 0.016, a.y + w, -0.012), Vector3(c.x + 0.016, b.y - w, 0.012))
	for x in [Vector2(a.x + w, c.x - 0.016), Vector2(c.x + 0.016, b.x - w)]:
		j.board(PAINTED, Vector3(x.x, c.y - 0.014, -0.010), Vector3(x.y, c.y + 0.014, 0.010))


static func _platform(j: Joiner) -> void:
	# Cèrcol, llit fosc sota els taulons i entarimat.
	for z in [-1.0, 0.965]:
		j.board(FRAME, Vector3(-1, 0, z), Vector3(1, 0.172, z + 0.035))
	for x in [-1.0, 0.965]:
		j.board(FRAME, Vector3(x, 0, -0.965), Vector3(x + 0.035, 0.172, 0.965))
	j.board(FRAME, Vector3(-0.965, 0.14, -0.965), Vector3(0.965, 0.165, 0.965), 0.0, 0.3)
	j.place = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO)
	j.cladding(Rect2(-1, -1, 2, 2), 0.172, 0.2,
		{"splice": 0.55, "painted": 0.0, "nails": 0.03, "uneven": 0.002, "grime": 0.55})
	j.place = Transform3D.IDENTITY


## Escala tancada: puja cap a -Z.
static func _stairs(j: Joiner) -> void:
	var size: Vector3 = SIZES[&"stairs"]
	var rise := size.y / STEPS
	var run := size.z / STEPS
	var back := -size.z * 0.5
	for i in STEPS:
		var front := -back - i * run
		var next := maxf(front - run - 0.03, back)
		var y := i * rise
		var under := y + rise - 0.03
		j.board(PAINTED, Vector3(-0.492, y, front - 0.03), Vector3(0.492, under + 0.005, front - 0.02))
		var middle := (next + front) * 0.5 + j.rng.randf_range(-0.02, 0.02)
		j.board(BOARD, Vector3(-0.5, under, next), Vector3(0.5, y + rise, middle - 0.002), BEVEL, 1.0, 0.5)
		j.board(BOARD, Vector3(-0.5, under, middle + 0.002), Vector3(0.5, y + rise, front), 0.008, 1.0, 0.5)
		for x in [-0.45, 0.45]:
			for z in [next + 0.05, front - 0.05]:
				j.nail(Vector3(x, y + rise, z), Vector3.UP)
		# Galtes, una per costat i graó.
		var tail := back + 0.022 if i == STEPS - 1 else next
		for side in [-1.0, 1.0]:
			j.place = Transform3D(Basis(Vector3.UP, PI * 0.5 * side), Vector3.ZERO)
			j.cladding(Rect2(0.03 - front if side > 0.0 else tail, 0, front - 0.03 - tail, under), 0.465, 0.49,
				{"uneven": 0.003, "gap": Vector2(0.001, 0.003)})
		j.place = Transform3D.IDENTITY
	j.place = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	j.cladding(Rect2(-0.49, 0, 0.98, size.y - 0.03), -back - 0.022, -back, {"uneven": 0.003})
	j.place = Transform3D.IDENTITY


## Rampa cap a -Z: arriba a l'alçada de la tarima.
static func _ramp(j: Joiner) -> void:
	var size: Vector3 = SIZES[&"ramp"]
	var half := size.z * 0.5
	var thick := 0.026
	var slope := atan2(size.y - thick, size.z)
	var length := (size.z - thick * sin(slope)) / cos(slope)
	for x in [-0.485, -0.0225, 0.44]:
		j.wedge(FRAME, x, x + STUD, Vector2(half - 0.008, 0.0), Vector2(-half + 0.012, size.y - thick + 0.002))
	# Pla de la rampa: X amunt (acaba a 0), Y de través i Z cap enfora.
	var tilt := Basis(Vector3.RIGHT, -PI * 0.5 + slope)
	j.place = Transform3D(tilt, Vector3(0, size.y, -half + thick * sin(slope))) \
		* Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3.ZERO)
	# Taulons de través, amb tres llistons perquè no s'hi rellisqui.
	j.cladding(Rect2(-length, -0.5, length, 1.0), -thick, 0.0,
		{"nails": 0.035, "uneven": 0.002, "painted": 0.0, "grime": 0.55})
	for t in [0.25, 0.5, 0.75]:
		j.board(FRAME, Vector3(-length * t - 0.016, -0.46, -0.004), Vector3(-length * t + 0.016, 0.46, 0.009))
	j.place = Transform3D.IDENTITY


static func _column(j: Joiner) -> void:
	var h: float = SIZES[&"column"].y
	j.block(BOARD, 0.125, 0.0, 0.16, 0.010)
	j.block(FRAME, 0.113, 0.16, 0.195, 0.008)
	j.block(FRAME, 0.113, h - 0.155, h - 0.12, 0.008)
	j.block(BOARD, 0.125, h - 0.12, h, 0.010)
	# Quatre taulons al voltant d'un pal, lligats amb fleix.
	for i in 4:
		j.place = Transform3D(Basis(Vector3.UP, i * PI * 0.5), Vector3.ZERO)
		var x0 := -0.1 if i % 2 == 0 else -0.076
		j.cladding(Rect2(x0, 0.195, -2.0 * x0, h - 0.35), 0.076, 0.1,
			{"mat": BOARD if i != 1 else PAINTED, "uneven": 0.0, "gap": Vector2(0.002, 0.002),
			"width": Vector2(0.09, 0.12), "nails": 0.12})
	j.place = Transform3D.IDENTITY
	for y in [0.62, 2.02]:
		j.block(IRON, 0.103, y, y + 0.035, 0.0015)


static func _railing(j: Joiner) -> void:
	j.board(BOARD, Vector3(-1, 0.945, -0.045), Vector3(1, 1.0, 0.045), 0.009)
	for x in [-1.0, -0.035, 0.93]:
		j.board(FRAME, Vector3(x, 0, -0.035), Vector3(x + 0.07, 0.945, 0.035), 0.006)
	for x0 in [-0.93, 0.035]:
		var x1: float = x0 + 0.895
		j.board(FRAME, Vector3(x0, 0.10, -0.024), Vector3(x1, 0.165, 0.024))
		j.board(FRAME, Vector3(x0, 0.885, -0.022), Vector3(x1, 0.93, 0.022))
		for i in 6:
			var x: float = lerpf(x0, x1, (i + 0.5) / 6.0) + j.rng.randf_range(-0.012, 0.012)
			var width := snappedf(j.rng.randf_range(0.05, 0.085), 0.005)
			var tilt := Basis(Vector3.BACK, j.rng.randf_range(-0.03, 0.03))
			var depth := 0.016 + 0.004 * (i % 3)
			j.beam(PAINTED if j.rng.randf() < 0.3 else BOARD, Vector3(width, 0.755, depth),
				Transform3D(tilt, Vector3(x, 0.525, 0.0)), 0.003)


## Taulell: davant (+Z) folrat i darrere obert, amb prestatges.
static func _counter(j: Joiner) -> void:
	var top := 0.955
	var cuts := [-0.275, -0.10, 0.09, 0.275]
	for i in 3:
		j.board(BOARD, Vector3(-1, top, cuts[i]), Vector3(1, 1.0, cuts[i + 1]), 0.006, 1.0, 0.3)
	j.board(PAINTED, Vector3(-1, 0, 0.225), Vector3(1, 0.10, 0.262))
	j.cladding(Rect2(-1, 0.10, 2, top - 0.10), 0.225, 0.25, {"painted": 0.45, "nails": 0.06})
	j.board(FRAME, Vector3(-0.975, 0.10, 0.205), Vector3(0.975, top, 0.225), 0.0, 0.5)
	for side in [-1.0, 1.0]:
		j.place = Transform3D(Basis(Vector3.UP, PI * 0.5 * side), Vector3.ZERO)
		j.cladding(Rect2(-0.225 if side > 0.0 else -0.25, 0, 0.475, top), 0.975, 1.0,
			{"uneven": 0.0, "gap": Vector2(0.001, 0.001)})
	j.place = Transform3D.IDENTITY
	j.board(FRAME, Vector3(-0.012, 0.085, -0.236), Vector3(0.012, 0.87, 0.205))
	j.board(FRAME, Vector3(-0.975, 0.87, -0.25), Vector3(0.975, top, -0.228))
	j.board(FRAME, Vector3(-0.975, 0, -0.225), Vector3(0.975, 0.06, -0.205))
	j.board(BOARD, Vector3(-0.975, 0.06, -0.246), Vector3(0.975, 0.085, 0.205))
	for x0 in [-0.975, 0.012]:
		j.board(BOARD, Vector3(x0, 0.47, -0.240), Vector3(x0 + 0.963, 0.492, 0.205))

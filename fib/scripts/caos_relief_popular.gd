extends RefCounted
## Façana dels **blocs populars**: galeries de forjat vist, ampits desiguals,
## torres d'escala amb gelosia i tot el que la gent hi ha afegit pel seu compte.

const FACE := preload("res://scripts/caos_facade_face.gd")
const LIFE := preload("res://scripts/caos_facade_life.gd")
const SHOPS := preload("res://scripts/caos_shopfront.gd")

const DEPTH := 1.25
const SLAB := 0.20
## Els forjats no poden coincidir amb la coberta del bloc del costat.
const SLAB_LIFT := 0.014
const PARAPET := 1.0
const PARAPET_THICK := 0.12
const PARAPET_OUT := 1.13
const DIVIDER_EVERY := 2
const STAIR_FROM := 17.0
const STAIR_EVERY := 6
const STAIR_DEPTH := 2.2
const STAIR_EXTRA := 1.8
const SLAB_COLOR := Color(0.50, 0.48, 0.44)
const HOMEMADE: Array[Color] = [Color(0.56, 0.66, 0.68), Color(0.76, 0.60, 0.42), Color(0.72, 0.70, 0.62),
	Color(0.50, 0.60, 0.48), Color(0.74, 0.52, 0.46)]
const SHEETS: Array[Color] = [Color(0.24, 0.40, 0.56), Color(0.56, 0.56, 0.50), Color(0.34, 0.42, 0.28)]
## Quina part dels pisos té cada cosa.
const BARS_SHARE := 0.22
const ENCLOSED_SHARE := 0.20
const HOMEMADE_SHARE := 0.16
const AWNING_SHARE := 0.24
const LAUNDRY_SHARE := 0.26
const AIRCON_SHARE := 0.24
const DISH_SHARE := 0.10
const SHEET_SHARE := 0.07


## `first` és la cota del primer forjat i `floors`, quants n'hi ha per sobre.
## Retorna les caixes de les torres d'escala, que necessiten col·lisió.
static func build(node: Node3D, mesh, face, look: Dictionary, rng: RandomNumberGenerator, first: float,
		floor_h: float, floors: int) -> Array[AABB]:
	var cells: int = FACE.cells_for(face.length, look["style"])
	var step: float = face.length / cells
	var stairs: Array[int] = []
	var asked: Variant = look.get("stairs")
	if asked is Dictionary and (asked as Dictionary).has(face.side):
		stairs.assign(asked[face.side])
	elif face.length > STAIR_FROM:
		var every := clampi(STAIR_EVERY, 3, cells - 1)
		var c := every / 2
		while c < cells - 1:
			stairs.append(c)
			c += every
	# Cel·les sense galeria als extrems, on hi toca la d'un altre bloc.
	var asked_bare: Variant = look.get("bare", [0, 0])
	var bare: Array = (asked_bare as Dictionary).get(face.side, [0, 0]) if asked_bare is Dictionary else asked_bare
	var from := int(bare[0])
	var to := cells - int(bare[1])
	for f in floors:
		var y := first + floor_h * f
		face.box(mesh, &"formigo", step * (from + to) * 0.5, y - SLAB * 0.5 + SLAB_LIFT, DEPTH * 0.5 - 0.02,
			Vector3(step * (to - from) - 0.06, SLAB, DEPTH), SLAB_COLOR)
		for c in range(from, to):
			if not c in stairs:
				_flat(mesh, face, look, rng, step * (c + 0.5), y, step, floor_h, f)
			if c % DIVIDER_EVERY == 0 and c > from and not c in stairs and not (c - 1) in stairs:
				face.box(mesh, &"obra", step * c, y + (floor_h - SLAB) * 0.5, 0.51,
					Vector3(0.10, floor_h - SLAB - 0.03, 1.06), look["parapet"])
	var towers: Array[AABB] = []
	for c in stairs:
		towers.append(_stair(node, mesh, face, look, step * (c + 0.5), step, first + floor_h * floors))
	if face.bottom > 0.01:
		return towers
	var taken: Array = stairs.duplicate()
	if stairs.is_empty() and cells >= 2:
		taken.append(cells / 2 if cells % 2 == 1 else cells / 2 - 1)
		SHOPS.doorway(mesh, face, step * (int(taken[0]) + 0.5), 1.5, look["parapet"])
	taken.append_array(range(0, from) + range(to, cells))
	SHOPS.small_shops(node, mesh, face, (look.get("queue", {}) as Dictionary).get(face.side, []), taken)
	return towers


static func _flat(mesh, face, look: Dictionary, rng: RandomNumberGenerator, u: float, y: float, step: float,
		floor_h: float, level: int) -> void:
	var kind := rng.randf()
	var color: Color = look["parapet"]
	if rng.randf() < HOMEMADE_SHARE:
		color = HOMEMADE[rng.randi() % HOMEMADE.size()]
	color = color.darkened(rng.randf_range(0.0, 0.10))
	var enclosed := kind > 1.0 - ENCLOSED_SHARE
	if kind < BARS_SHARE:
		LIFE.bars(mesh, face, u, y, PARAPET_OUT, step - 0.03, PARAPET, look.get("iron", LIFE.IRON))
	else:
		face.box(mesh, &"obra", u, y + PARAPET * 0.5 - 0.09, PARAPET_OUT, Vector3(step, PARAPET + 0.18, PARAPET_THICK), color)
		face.box(mesh, &"formigo", u, y + PARAPET + 0.03, PARAPET_OUT, Vector3(step - 0.004, 0.06, PARAPET_THICK + 0.07), SLAB_COLOR)
	var clear := floor_h - SLAB - PARAPET - 0.07
	if enclosed:
		LIFE.enclosure(mesh, face, u, y + PARAPET + 0.06, PARAPET_OUT, step - 0.12, clear,
			LIFE.ALUMINIUM if rng.randf() < 0.7 else Color(0.27, 0.20, 0.14))
	elif rng.randf() < AWNING_SHARE:
		LIFE.awning(mesh, face, u, y + floor_h - SLAB - 0.05, PARAPET_OUT - 0.10, step - 0.35, 0.85,
			look["awning"], rng.randf() < 0.3)
	elif rng.randf() < SHEET_SHARE:
		LIFE.sheet(mesh, face, u, y + floor_h - SLAB - 0.01, PARAPET_OUT - 0.02, step - 0.3, clear + 0.4,
			SHEETS[rng.randi() % SHEETS.size()])
	if not enclosed and rng.randf() < LAUNDRY_SHARE:
		LIFE.laundry(mesh, face, u, y + PARAPET + 0.02, PARAPET_OUT + 0.30, step - 0.4, rng)
		for s: float in [-1.0, 1.0]:
			face.box(mesh, &"metall", u + s * (step * 0.5 - 0.2), y + PARAPET + 0.02, PARAPET_OUT + 0.18,
				Vector3(0.02, 0.02, 0.28), LIFE.IRON)
	if rng.randf() < AIRCON_SHARE and kind >= BARS_SHARE:
		LIFE.aircon(mesh, face, u + rng.randf_range(-0.4, 0.4), y + 0.42, PARAPET_OUT + PARAPET_THICK * 0.5)
	elif level > 1 and rng.randf() < DISH_SHARE and not enclosed:
		LIFE.dish(mesh, face, u + 0.5, y + PARAPET + 0.45, PARAPET_OUT)
	if rng.randf() < 0.12:
		LIFE.pots(mesh, face, u - 0.9, y + PARAPET + 0.06, PARAPET_OUT, rng)


## Torre d'escala: gelosia de formigó de dalt a baix i portal a peu pla.
static func _stair(_node: Node3D, mesh, face, look: Dictionary, u: float, width: float, top: float) -> AABB:
	var a: Vector3 = face.at(u - width * 0.5, 0.0, -0.1)
	var b: Vector3 = face.at(u + width * 0.5, top + STAIR_EXTRA, STAIR_DEPTH)
	var box := AABB(a, Vector3.ZERO).expand(b)
	for side: String in ["n", "s", "e", "w"]:
		var f = FACE.new(box, side)
		if side == face.side:
			f.skin(mesh, &"mitgera", -0.06, 3.0, 0.0, look["parapet"], 0.3)
			f.skin(mesh, &"celosia", 3.0, box.end.y, 3.0, Color(0.62, 0.59, 0.53), 0.1)
			f.box(mesh, &"formigo", width * 0.5, 3.0, 0.40, Vector3(width + 0.30, 0.18, 1.0), SLAB_COLOR)
			SHOPS.doorway(mesh, f, width * 0.5, 1.5, look["parapet"])
		elif absf(f.normal.dot(face.normal)) < 0.5:
			f.skin(mesh, &"mitgera", -0.06, box.end.y, 0.0, look["wall"], 0.6)
		elif face.bottom > 0.01:
			# Sota un bloc aixecat, la torre també es veu per darrere.
			f.skin(mesh, &"mitgera", -0.06, face.bottom + 0.05, 0.0, look["wall"], 0.6)
	_lid(mesh, box)
	return box


static func _lid(mesh, box: AABB) -> void:
	mesh.box(&"formigo", Vector3(box.get_center().x, box.end.y + 0.08, box.get_center().z),
		Vector3(box.size.x + 0.24, 0.17, box.size.z + 0.24), SLAB_COLOR)

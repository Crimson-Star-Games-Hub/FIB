extends RefCounted
## **Palaus de la plaça**: la font seca del Cardenal, el Palacio Episcopal d'almagra i
## pedra i la façana de l'Hospital de la Caridad. La porta, els llums i el rètol de
## l'hospital són a `caos_casco_barrios.gd`.

const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const STONE := preload("res://scripts/caos_stonework.gd")
const LIFE := preload("res://scripts/caos_facade_life.gd")
const TOWER := preload("res://scripts/caos_casco_tower.gd")

const PALACIO := AABB(Vector3(-42.15, -0.06, -31.75), Vector3(16.5, 11.06, 19.5))
const FOUNTAIN_POS := Vector3(-8.0, 0.0, 8.0)
const FOUNTAIN_RADIUS := 3.0

const PALE := Color(0.80, 0.73, 0.59)
const GREY_STONE := Color(0.62, 0.57, 0.48)
const ALMAGRA := Color(0.62, 0.34, 0.27)
const ALBERO := Color(0.76, 0.57, 0.32)
const WOOD := Color(0.22, 0.13, 0.08)
const GREEN_WOOD := Color(0.15, 0.27, 0.20)
const DUST := Color(0.42, 0.36, 0.27)

var _b


func _init(builder) -> void:
	_b = builder


func build(root: Node3D) -> void:
	_fountain(root)
	await _b.respira()
	_palacio(root)
	await _b.respira()


func _fountain(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "FontPlazaCardenal"
	root.add_child(node)
	var mesh = MESH.new(node, "Font", MATERIALS.pieces())
	var c := FOUNTAIN_POS
	var r := FOUNTAIN_RADIUS
	# Dos graons octogonals, vas amb motllura i fons ple de terra.
	STONE.lathe(mesh, &"obra", c, [[r + 0.55, -0.05], [r + 0.55, 0.15], [r + 0.24, 0.16], [r + 0.24, 0.31], [r - 0.3, 0.32]], GREY_STONE, 8)
	STONE.lathe(mesh, &"obra", c, [[r - 0.06, 0.28], [r + 0.02, 0.40], [r - 0.14, 0.50], [r - 0.12, 0.76], [r + 0.08, 0.90], [r + 0.10, 1.00], [r - 0.32, 1.02], [r - 0.36, 0.5]], PALE, 32)
	STONE.lathe(mesh, &"obra", c, [[r - 0.33, 0.62], [r * 0.5, 0.70], [0.01, 0.72]], DUST, 24)
	STONE.lathe(mesh, &"obra", c, [[0.95, 0.60], [0.95, 0.95], [0.72, 1.02], [0.46, 1.25], [0.38, 1.75], [0.56, 1.95], [0.50, 2.05], [1.50, 2.42], [1.62, 2.55], [1.60, 2.64], [1.42, 2.62], [0.4, 2.42]], PALE, 24)
	STONE.lathe(mesh, &"obra", c, [[0.42, 2.40], [0.30, 2.62], [0.24, 3.10], [0.40, 3.25], [0.44, 3.40], [0.004, 3.42]], PALE, 16)
	STONE.statue(mesh, c + Vector3.UP * 3.40, 1.75, Basis(Vector3.UP, 0.35), GREY_STONE.lightened(0.08))
	# Quatre mascarons amb el broc sec.
	for i in 4:
		var turn := Basis(Vector3.UP, PI * 0.5 * i + PI * 0.25)
		mesh.box(&"obra", c + turn.z * 0.80 + Vector3.UP * 1.28, Vector3(0.42, 0.46, 0.34), PALE.darkened(0.06), turn)
		mesh.rod(&"metall", c + turn.z * 0.92 + Vector3.UP * 1.22, c + turn.z * 1.26 + Vector3.UP * 1.16, 0.045, Color(0.24, 0.27, 0.20), 7)
		for s: float in [-0.10, 0.10]:
			mesh.box(&"obra", c + turn * Vector3(s, 0.0, 0.985) + Vector3.UP * 1.38, Vector3(0.09, 0.05, 0.03), GREY_STONE.darkened(0.5), turn)
	mesh.commit()
	_b.add_collision_box(node, Vector3(r * 1.9, 1.0, r * 1.9), c + Vector3.UP * 0.5, 0.0, "ColisioFont")


## Barana de ferro d'un balcó sobre llosa de pedra.
static func balcony(mesh, f: Transform3D, x: float, y: float, w: float, out: float, stone: Color) -> void:
	STONE.box(mesh, &"obra", f, Vector3(x, y - 0.07, out * 0.5 - 0.02), Vector3(w, 0.15, out + 0.04), stone)
	for s: float in [-1.0, 1.0]:
		STONE.box(mesh, &"obra", f, Vector3(x + s * w * 0.36, y - 0.30, out * 0.34), Vector3(0.20, 0.34, out * 0.66), stone)
	for h: float in [0.10, 1.0]:
		STONE.box(mesh, &"metall", f, Vector3(x, y + h, out - 0.06), Vector3(w - 0.04, 0.045, 0.045), LIFE.IRON)
		for s: float in [-1.0, 1.0]:
			STONE.box(mesh, &"metall", f, Vector3(x + s * (w * 0.5 - 0.04), y + h, out * 0.5), Vector3(0.04, 0.04, out - 0.1), LIFE.IRON)
	var bars := roundi(w / 0.16)
	for i in bars + 1:
		mesh.box(&"metall", f * Vector3(x + (w - 0.08) * (float(i) / bars - 0.5), y + 0.53, out - 0.06), Vector3(0.018, 0.92, 0.018), LIFE.IRON, f.basis, true)


## Reixa de baix: barrots i dues traves.
static func grille(mesh, f: Transform3D, x: float, y0: float, y1: float, w: float, out: float) -> void:
	for i in 7:
		mesh.box(&"metall", f * Vector3(x + w * (i / 6.0 - 0.5), (y0 + y1) * 0.5, out), Vector3(0.024, y1 - y0, 0.024), LIFE.IRON, f.basis, true)
	for t: float in [0.08, 0.5, 0.92]:
		STONE.box(mesh, &"metall", f, Vector3(x, lerpf(y0, y1, t), out - 0.012), Vector3(w + 0.14, 0.035, 0.035), LIFE.IRON)


static func pilaster(mesh, f: Transform3D, x: float, y0: float, y1: float, w: float, out: float, stone: Color) -> void:
	STONE.box(mesh, &"obra", f, Vector3(x, (y0 + y1) * 0.5, out * 0.5 - 0.02), Vector3(w, y1 - y0, out), stone)
	STONE.box(mesh, &"obra", f, Vector3(x, y1 - 0.22, out * 0.5 + 0.03), Vector3(w + 0.24, 0.36, out + 0.10), stone)
	STONE.box(mesh, &"obra", f, Vector3(x, y1 - 0.52, out * 0.5 + 0.005), Vector3(w + 0.10, 0.08, out + 0.05), stone)


func _palacio(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "PalacioEpiscopal"
	root.add_child(node)
	var mesh = MESH.new(node, "Palau", MATERIALS.pieces())
	var box := PALACIO
	var top := box.end.y
	var c := box.get_center()
	for side: Array in [[Vector3.RIGHT, box.end.x, box.size.z, 7], [Vector3.BACK, box.end.z, box.size.x, 5], [Vector3.FORWARD, box.position.z, box.size.x, 0], [Vector3.LEFT, box.position.x, box.size.z, 0]]:
		var n: Vector3 = side[0]
		var origin := Vector3(side[1] if absf(n.x) > 0.5 else c.x, 0.0, side[1] if absf(n.z) > 0.5 else c.z)
		var f := STONE.frame(origin, n)
		var half := float(side[2]) * 0.5
		STONE.wall(mesh, f, -half, half, box.position.y, top, &"mitgera", ALMAGRA, 0.62)
		if int(side[3]) == 0:
			continue
		var grand := int(side[3]) == 7
		_palace_front(mesh, f, half, int(side[3]), grand)
	STONE.tile_roof(mesh, Vector2(box.position.x, box.position.z), Vector2(box.end.x, box.end.z), top + 0.34, 2.6, 0.75)
	mesh.commit()
	_b.add_collision_box(node, Vector3(17.1, 11.4, 19.8), Vector3(c.x + 0.2, 5.7, c.z), 0.0, "ColisioPalacio")
	_b.add_sign("PALACIO EPISCOPAL", Vector3(box.end.x + 0.62, 5.42, c.z), 90.0, 22, Color(0.92, 0.84, 0.64), node)
	_b.raso("rubble", Vector3(-22.6, 0.0, -9.6), 25.0, 0.9, false, "RunaPalacio", node)
	_b.raso("rubble", Vector3(-22.5, 0.0, -33.4), -20.0, 0.85, false, "RunaPalacio2", node)


func _palace_front(mesh, f: Transform3D, half: float, bays: int, grand: bool) -> void:
	var step := half * 2.0 / bays
	# Les motllures de la façana bona tapen la cantonada; les altres s'hi aturen just abans.
	var reach := half + (0.21 if grand else -0.012)
	STONE.sweep(mesh, &"obra", f, STONE.straight(-reach, reach), -0.05, STONE.band(1.05, 0.20), GREY_STONE)
	STONE.sweep(mesh, &"obra", f, STONE.straight(-reach, reach), 5.75, STONE.cornice(0.42, 0.34), PALE)
	STONE.sweep(mesh, &"obra", f, STONE.straight(-half - 0.2, half + 0.2), 10.35, STONE.cornice(0.95, 0.72), PALE)
	for i in bays:
		var x := (i - (bays - 1) * 0.5) * step
		if grand and i == bays / 2:
			continue
		var low := STONE.opening(x, 1.25, 1.75, 2.6, 0.0)
		STONE.window(mesh, f, low, 0.0, PALE, WOOD)
		grille(mesh, f, x, 1.80, 4.30, 1.12, 0.20)
		var high := STONE.opening(x, 1.25, 6.45, 2.75, 0.20, 8)
		STONE.window(mesh, f, high, 0.0, PALE, WOOD, GREEN_WOOD if i % 3 != 1 else Color.TRANSPARENT)
		balcony(mesh, f, x, 6.40, 1.9, 0.62, PALE)
		# Orla de rocalla damunt de cada balcó.
		STONE.trail(mesh, &"obra", f, [Vector3(x - 0.95, 9.42, 0), Vector3(x - 0.5, 9.62, 0), Vector3(x, 10.0, 0), Vector3(x + 0.5, 9.62, 0), Vector3(x + 0.95, 9.42, 0)], 0.13, -0.05, 0.22, PALE)
	for s: float in [-1.0, 1.0]:
		pilaster(mesh, f, s * (half - 0.34), 0.95, 10.4, 0.60, 0.24, PALE)
		if grand:
			pilaster(mesh, f, s * step * 0.62, 0.95, 10.4, 0.50, 0.30, PALE)
	if not grand:
		return
	# Portada central: porta, columnes, balcó principal i escut.
	var door := STONE.opening(0.0, 2.3, 0.12, 4.2, 1.15, 12)
	STONE.fill(mesh, &"obra", f, door, 0.03, WOOD)
	for s: float in [-1.0, 1.0]:
		for r in 3:
			STONE.box(mesh, &"obra", f, Vector3(s * 0.56, 0.85 + 1.0 * r, 0.05), Vector3(0.82, 0.80, 0.07), WOOD.lightened(0.08))
		for r in 4:
			STONE.lathe(mesh, &"metall", f * Vector3(s * 0.18, 0.7 + 0.8 * r, 0.05), [[0.05, 0.0], [0.05, 0.05]], Color(0.25, 0.22, 0.16), 6)
	STONE.trail(mesh, &"obra", f, STONE.opening(0.0, 2.3, 0.0, 4.32, 1.15, 12), 0.32, -0.05, 0.34, PALE)
	STONE.box(mesh, &"obra", f, Vector3(0.0, 4.55, 0.22), Vector3(0.42, 0.62, 0.42), PALE)
	balcony(mesh, f, 0.0, 6.40, 3.3, 0.95, PALE)
	STONE.window(mesh, f, STONE.opening(0.0, 1.5, 6.5, 2.7, 0.20, 8), 0.0, PALE, WOOD, GREEN_WOOD)
	TOWER._gable(mesh, f, 0.0, 11.3, 4.4, 1.5)
	STONE.fill(mesh, &"obra", f, [Vector3(-2.2, 11.2, 0), Vector3(0.0, 12.75, 0), Vector3(2.2, 11.2, 0)], 0.10, ALMAGRA)
	TOWER._shield(mesh, f, Vector3(0.0, 11.75, 0.10), 0.85)
	for x: float in [-half + 0.4, -2.6, 2.6, half - 0.4]:
		STONE.lathe(mesh, &"obra", f * Vector3(x, 11.28, 0.30), [[0.26, 0.0], [0.26, 0.16], [0.11, 0.28], [0.27, 0.62], [0.27, 0.74], [0.08, 0.98], [0.004, 1.15]], PALE, 10)


## Façana de l'hospital: `f` és el seu marc, amb la porta a x = 0. `size` és el del cos.
static func hospital(mesh, center: Vector3, size: Vector3) -> void:
	var box := AABB(center - Vector3(size.x * 0.5, 0.06, size.z * 0.5), size + Vector3.UP * 0.06)
	var top := box.end.y
	for side: Array in [[Vector3.LEFT, Vector3(box.position.x, 0, center.z), size.z], [Vector3.FORWARD, Vector3(center.x, 0, box.position.z), size.x], [Vector3.BACK, Vector3(center.x, 0, box.end.z), size.x], [Vector3.RIGHT, Vector3(box.end.x, 0, center.z), size.z]]:
		var f := STONE.frame(side[1], side[0])
		var half := float(side[2]) * 0.5
		var front := (side[0] as Vector3).x < -0.5
		var north := (side[0] as Vector3).z < -0.5
		if front:
			var gate := STONE.opening(0.0, 3.1, 0.0, 4.9, 1.55, 14)
			STONE.pierced_wall(mesh, f, -half, half, box.position.y, top, gate, &"mitgera", ALBERO, 0.42, PALE, 0.2)
			_hospital_portal(mesh, f, gate, half)
		else:
			STONE.wall(mesh, f, -half, half, box.position.y, top, &"mitgera", ALBERO, 0.2)
		if north:
			for i in 4:
				var x := (i - 1.5) * size.x / 4.0
				STONE.window(mesh, f, STONE.opening(x, 1.15, 1.7, 2.3, 0.0), 0.0, PALE, WOOD)
				grille(mesh, f, x, 1.75, 3.95, 1.02, 0.20)
				STONE.window(mesh, f, STONE.opening(x, 1.05, 5.9, 1.9, 0.0), 0.0, PALE, WOOD, GREEN_WOOD if i % 2 == 0 else Color.TRANSPARENT)
		if front or north:
			var reach := half + (0.10 if front else -0.012)
			STONE.sweep(mesh, &"obra", f, STONE.straight(-reach, reach), 4.95, STONE.cornice(0.34, 0.26), PALE)
		var trim := half + (0.12 if front else -0.02)
		STONE.sweep(mesh, &"obra", f, STONE.straight(-trim, trim), 8.75, STONE.cornice(0.72, 0.50), PALE)
	STONE.tile_roof(mesh, Vector2(box.position.x, box.position.z), Vector2(box.end.x, box.end.z), top + 0.02, 2.1, 0.62)


static func _hospital_portal(mesh, f: Transform3D, gate: Array, half: float) -> void:
	for s: float in [-1.0, 1.0]:
		STONE.sweep(mesh, &"obra", f, STONE.straight(1.9 if s > 0.0 else -half - 0.1, half + 0.1 if s > 0.0 else -1.9), -0.05, STONE.band(1.0, 0.14), GREY_STONE)
		var x := s * 4.45
		STONE.window(mesh, f, STONE.opening(x, 1.35, 1.75, 2.6, 0.67), 0.0, PALE, WOOD)
		grille(mesh, f, x, 1.80, 3.70, 1.22, 0.20)
		STONE.window(mesh, f, STONE.opening(x, 1.25, 5.8, 2.2, 0.62), 0.0, PALE, WOOD, GREEN_WOOD)
		pilaster(mesh, f, s * (half - 0.32), 0.9, 8.8, 0.56, 0.20, PALE)
		STONE.box(mesh, &"obra", f, Vector3(s * 2.30, 0.45, 0.36), Vector3(0.82, 0.94, 0.74), GREY_STONE)
		STONE.column(mesh, f * Vector3(s * 2.30, 0.90, 0.36), 4.0, 0.25, PALE, f.basis)
		STONE.lathe(mesh, &"obra", f * Vector3(s * 2.30, 5.55, 0.34), [[0.24, 0.0], [0.24, 0.12], [0.10, 0.24], [0.25, 0.52], [0.24, 0.64], [0.07, 0.86], [0.004, 1.0]], PALE, 10)
	STONE.fill(mesh, &"obra", f, gate, -0.38, Color(0.05, 0.042, 0.036))
	STONE.trail(mesh, &"obra", f, gate, 0.30, -0.1, 0.22, PALE)
	STONE.sweep(mesh, &"obra", f, STONE.straight(-2.85, 2.85, 0.12), 4.96, STONE.cornice(0.56, 0.62), PALE)
	# Òcul i frontó corbat, amb la creu.
	var c := f * Vector3(0.0, 7.35, 0.0)
	var turned := f.basis * Basis(Vector3.RIGHT, PI * 0.5)
	var n := f.basis.z
	mesh.loft(&"obra", [mesh.ring(c, 1.05, 20, turned), mesh.ring(c + n * 0.20, 1.05, 20, turned), mesh.ring(c + n * 0.20, 0.80, 20, turned), mesh.ring(c + n * 0.03, 0.78, 20, turned)], PALE, true, false)
	mesh.loft(&"vidre", [mesh.ring(c + n * 0.03, 0.80, 20, turned), mesh.ring(c + n * 0.031, 0.001, 20, turned)], Color.WHITE, true, false)
	for i in 3:
		mesh.box(&"metall", f * Vector3(0.0, 7.35, 0.05 + 0.004 * i), Vector3(1.56, 0.07, 0.05), WOOD, f.basis * Basis(Vector3.BACK, PI * i / 3.0))
	var arc := STONE.opening(0.0, 7.4, 9.40, 1.75, 1.75, 16)
	STONE.fill(mesh, &"obra", f, arc, 0.05, ALBERO)
	STONE.trail(mesh, &"obra", f, arc, 0.26, -0.30, 0.34, PALE)
	mesh.box(&"obra", f * Vector3(0.0, 11.55, 0.0), Vector3(0.7, 0.5, 0.5), PALE, f.basis)
	mesh.box(&"metall", f * Vector3(0.0, 12.55, 0.0), Vector3(0.10, 1.6, 0.10), LIFE.IRON, f.basis)
	mesh.box(&"metall", f * Vector3(0.0, 12.85, 0.0), Vector3(0.80, 0.10, 0.08), LIFE.IRON, f.basis)

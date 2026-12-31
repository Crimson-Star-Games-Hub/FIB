extends RefCounted
## **Torre de formigó** d'El Ensanche amb els acabats definitius. Les mides són
## les de `caos_landmarks.gd`, que la segueix fent en gris als districtes on només
## es veu de fons.

const LANDMARKS := preload("res://scripts/caos_landmarks.gd")
const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const FACE := preload("res://scripts/caos_facade_face.gd")
const LIFE := preload("res://scripts/caos_facade_life.gd")
const SHOPS := preload("res://scripts/caos_shopfront.gd")

const RAW := Color(0.55, 0.53, 0.48)
const SLAB := Color(0.46, 0.44, 0.40)
const RECESS := 0.6
const PANEL := 0.24
const PANELS := 4
const STEP_FLOORS := 4
const STEP_INSET := 1.5
const AWNING := Color(0.62, 0.38, 0.18)
const AWNING_SHARE := 0.10
const ENCLOSED_SHARE := 0.14


static func build(b, parent: Node3D, pos: Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = "TorreDeFormigo"
	parent.add_child(node)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1969
	var mesh = MESH.new(node, "Detall", MATERIALS.pieces())
	var floors: int = LANDMARKS.CONCRETE_FLOORS
	var h: float = LANDMARKS.CONCRETE_FLOOR_H
	var full := Vector2(LANDMARKS.CONCRETE_SIZE.x, LANDMARKS.CONCRETE_SIZE.y)
	for f in floors:
		var inset := maxf(0.0, float(f - (floors - STEP_FLOORS))) * STEP_INSET
		var size := full - Vector2.ONE * inset * 2.0
		var y := h * f
		var core := AABB(pos + Vector3(-size.x * 0.5 + RECESS, y, -size.y * 0.5 + RECESS),
			Vector3(size.x - RECESS * 2.0, h, size.y - RECESS * 2.0))
		var body = MESH.new(node, "Cos", MATERIALS.pieces(), core.get_center(), core.size)
		for side: String in ["n", "s", "e", "w"]:
			var face = FACE.new(core, side)
			if f == 0:
				face.skin(body, &"mitgera", -0.06, h, 0.0, RAW, 0.3)
			else:
				face.skin(body, &"torre", y, y + h, y, RAW, fposmod(0.17 * f + 0.23, 0.97))
		body.commit()
		if f == 0:
			SHOPS.doorway(mesh, FACE.new(core, "w"), core.size.z * 0.5, 2.0, RAW)
			_piers(mesh, pos, size, h)
			continue
		mesh.box(&"formigo", pos + Vector3(0.0, y - 0.113, 0.0), Vector3(size.x + 0.5, 0.26, size.y + 0.5), SLAB)
		_parapets(mesh, pos + Vector3(0.0, y, 0.0), size, rng)
		_life(mesh, core, y, h, rng)
	_crown(mesh, pos + Vector3(0.0, h * floors, 0.0), rng)
	mesh.commit()
	b.add_collision_box(node, Vector3(full.x, 40.0, full.y), pos + Vector3(0.0, 20.0, 0.0), 0.0, "ColisioTorreDeFormigo")
	return node


## Ampits en ziga-zaga d'1,7 m, amb junta d'encofrat a cada tram.
static func _parapets(mesh, pos: Vector3, size: Vector2, rng: RandomNumberGenerator) -> void:
	var height: float = LANDMARKS.CONCRETE_PARAPET
	var y := height * 0.5 - 0.3
	for side: float in [-1.0, 1.0]:
		for i in PANELS:
			var bend: float = LANDMARKS.ZIGZAG_ANGLE * (1.0 if i % 2 == 0 else -1.0) * side
			var tone := RAW.darkened(rng.randf_range(0.0, 0.16))
			var turned := Basis(Vector3.UP, bend)
			for along_x: bool in [true, false]:
				var span := (size.x if along_x else size.y) / PANELS
				var out := side * (size.y if along_x else size.x) * 0.5
				var at := Vector3((i - 1.5) * span, y, out) if along_x else Vector3(out, y + 0.02, (i - 1.5) * span)
				var length := span / cos(bend) + 0.12
				var dims := Vector3(length, height, PANEL) if along_x else Vector3(PANEL, height - 0.008, length)
				# Trams veïns a cotes diferents: es creuen a cada plec.
				mesh.box(&"formigo", pos + at + Vector3.UP * 0.01 * (i % 2), dims, tone, turned)
				var cap := Vector3(length, 0.07, PANEL + 0.12) if along_x else Vector3(PANEL + 0.12, 0.062, length)
				mesh.box(&"formigo", pos + at + Vector3.UP * (height * 0.5 + 0.03), cap, SLAB, turned)


static func _life(mesh, core: AABB, y: float, h: float, rng: RandomNumberGenerator) -> void:
	for side: String in ["n", "w", "s"]:
		var face = FACE.new(core, side)
		var bays := maxi(2, roundi(face.length / 3.4))
		for i in bays:
			var u: float = face.length * (i + 0.5) / bays
			if rng.randf() < AWNING_SHARE:
				LIFE.awning(mesh, face, u, y + h - 0.34, 0.12, 2.6, 0.95, AWNING if rng.randf() < 0.6 else Color(0.22, 0.34, 0.26))
			elif rng.randf() < ENCLOSED_SHARE:
				LIFE.enclosure(mesh, face, u, y + 1.45, 0.34, 3.0, h - 1.75, LIFE.ALUMINIUM)
			elif rng.randf() < 0.12:
				LIFE.aircon(mesh, face, u, y + 2.35, 0.0)


## Baixos: pilars en V que aguanten el primer voladís.
static func _piers(mesh, pos: Vector3, size: Vector2, h: float) -> void:
	for i in PANELS + 1:
		for side: float in [-1.0, 1.0]:
			var x := clampf((i - PANELS * 0.5) * size.x / PANELS, -size.x * 0.5 + 0.3, size.x * 0.5 - 0.3)
			var z := clampf((i - PANELS * 0.5) * size.y / PANELS, -size.y * 0.5 + 0.3, size.y * 0.5 - 0.3)
			mesh.box(&"formigo", pos + Vector3(x, h * 0.5 - 0.16, side * (size.y * 0.5 - 0.28)), Vector3(0.45, h - 0.2, 0.5), SLAB)
			if i > 0 and i < PANELS:
				mesh.box(&"formigo", pos + Vector3(side * (size.x * 0.5 - 0.28), h * 0.5 - 0.16, z), Vector3(0.5, h - 0.2, 0.45), SLAB)


static func _crown(mesh, pos: Vector3, rng: RandomNumberGenerator) -> void:
	var box := AABB(pos + Vector3(-2.5, -0.05, -2.5), Vector3(5.0, 3.6, 5.0))
	for side: String in ["n", "s", "e", "w"]:
		FACE.new(box, side).skin(mesh, &"celosia", box.position.y, box.end.y, box.position.y, RAW, 0.4)
	mesh.box(&"formigo", Vector3(pos.x, box.end.y + 0.1, pos.z), Vector3(5.5, 0.25, 5.5), SLAB)
	for i in 3:
		LIFE.antenna(mesh, Vector3(pos.x - 1.6 + 1.6 * i, box.end.y + 0.2, pos.z + (0.9 if i == 1 else -0.9)), 3.4 + i, rng.randf() * TAU)

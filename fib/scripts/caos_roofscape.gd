extends RefCounted
## **Terrats**: ampit, casetó de l'ascensor, dipòsits, antenes i roba. Trenquen la
## línia de coberta, que és el que més es veu des del carrer contra el cel.

const FACE := preload("res://scripts/caos_facade_face.gd")
const LIFE := preload("res://scripts/caos_facade_life.gd")

const PARAPET := 1.0
const HUT := Vector3(3.6, 2.7, 3.2)
const HUT_EVERY := 15.0
const TANK_COLOR := Color(0.60, 0.58, 0.52)
const EDGE_INSET := 0.13


## Ampit de les quatre cares, tret de `skip` (la que toca un altre cos).
static func parapets(mesh, box: AABB, look: Dictionary, skip := "") -> void:
	var trim: Color = look.get("trim", Color(0.62, 0.59, 0.52))
	for side: String in ["n", "s", "e", "w"]:
		if side == skip:
			continue
		var face = FACE.new(box, side)
		# Els ampits nord i sud tapen les cantonades; els altres hi topen.
		var length: float = face.length - 0.03 if side in "ns" else face.length - 0.52
		face.box(mesh, &"obra", face.length * 0.5, box.end.y + PARAPET * 0.5 + 0.007, -EDGE_INSET, Vector3(length, PARAPET + 0.04, 0.24), look["wall"] if look.get("style") != &"avinguda_cinta" else trim)
		face.box(mesh, &"formigo", face.length * 0.5, box.end.y + PARAPET + 0.03, -EDGE_INSET, Vector3(length + (0.09 if side in "ns" else -0.02), 0.07, 0.34), trim)


static func build(mesh, box: AABB, look: Dictionary, rng: RandomNumberGenerator) -> void:
	parapets(mesh, box, look)
	if box.size.x < 6.0 or box.size.z < 6.0:
		return
	var along_x := box.size.x >= box.size.z
	var length := box.size.x if along_x else box.size.z
	var count := maxi(1, floori(length / HUT_EVERY))
	var c := box.get_center()
	for i in count:
		var u := (float(i) - (count - 1) * 0.5) * HUT_EVERY
		var pos := Vector3(c.x + (u if along_x else 0.0), box.end.y, c.z + (0.0 if along_x else u))
		_hut(mesh, pos, look)
		_tanks(mesh, pos + Vector3(0.0, 0.0, 2.7) if box.size.z > 9.0 else pos + Vector3(3.2, 0.0, 0.0), rng)
	for i in clampi(roundi(length / 7.0), 1, 5):
		var spot := Vector3(rng.randf_range(box.position.x + 0.8, box.end.x - 0.8), box.end.y,
			box.position.z + 0.7 if rng.randf() < 0.5 else box.end.z - 0.7)
		LIFE.antenna(mesh, spot, rng.randf_range(2.6, 4.4), rng.randf() * TAU)


static func _hut(mesh, pos: Vector3, look: Dictionary) -> void:
	var box := AABB(pos - Vector3(HUT.x * 0.5, 0.05, HUT.z * 0.5), HUT)
	for side: String in ["n", "s", "e", "w"]:
		FACE.new(box, side).skin(mesh, &"terrat", box.position.y, box.end.y, box.position.y, look["wall"], 0.4)
	mesh.box(&"formigo", Vector3(pos.x, box.end.y + 0.09, pos.z), Vector3(HUT.x + 0.4, 0.2, HUT.z + 0.4), Color(0.52, 0.50, 0.46))


## Dipòsits rodons de fibrociment sobre bigues.
static func _tanks(mesh, pos: Vector3, rng: RandomNumberGenerator) -> void:
	for i in rng.randi_range(1, 3):
		var p := pos + Vector3(-1.2 + 1.15 * i, 0.0, 0.0)
		for s: float in [-0.3, 0.3]:
			mesh.box(&"formigo", p + Vector3(s, 0.2, 0.0), Vector3(0.18, 0.44, 0.9), Color(0.48, 0.46, 0.42))
		mesh.cylinder(&"formigo", p + Vector3(0.0, 0.41, 0.0), 0.46, 1.05, TANK_COLOR, 14, 0.50)
		mesh.cylinder(&"formigo", p + Vector3(0.0, 1.46, 0.0), 0.53, 0.07, TANK_COLOR.darkened(0.1), 14)

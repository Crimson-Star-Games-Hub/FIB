class_name SiegeGangway
extends Node3D
## Empostissat que la Horda munta de nit per sobre de la resclosa: rampa, tram
## pla i baixada fins a la passera de l'assut. Sense ell, la riba esquerra i
## les comportes estan separades per les baranes de la resclosa i no hi ha
## assalt possible. També hi passa el jugador.

const X := -45.9
const WIDTH := 1.7
## Perfil (z, cota) de la riba a la passera.
const PROFILE: Array[Vector2] = [Vector2(-56.4, 5.02), Vector2(-52.7, 6.28), Vector2(-43.0, 6.28), Vector2(-39.2, 5.02)]
const PLANK := 0.24
const GAP := 0.025
const THICKNESS := 0.06
const RAIL_HEIGHT := 0.85
const POST_EVERY := 2.4
const SOLID_DEPTH := 0.12


func _ready() -> void:
	name = "Empostissat"
	var wood := [MaterialFactory.make_wood(Color(0.36, 0.27, 0.18), 71), MaterialFactory.make_wood(Color(0.28, 0.22, 0.16), 72),
		MaterialFactory.make_wood(Color(0.42, 0.33, 0.24), 73)]
	var body := StaticBody3D.new()
	body.name = "Terra"
	add_child(body)
	for i in PROFILE.size() - 1:
		_stretch(PROFILE[i], PROFILE[i + 1], wood, body, i)


## Un tram recte: taulons travessers, dos travessers llargs, baranes i col·lisió.
func _stretch(a: Vector2, b: Vector2, wood: Array, body: StaticBody3D, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4100 + seed_value
	var from := Vector3(X, a.y, a.x)
	var to := Vector3(X, b.y, b.x)
	var length := from.distance_to(to)
	var basis := Basis.looking_at(to - from)
	var count := int(length / (PLANK + GAP))
	for i in count:
		var at := from.lerp(to, (i + 0.5) / count)
		var turn := Basis(Vector3.UP, rng.randf_range(-0.03, 0.03))
		_beam(Vector3(WIDTH + rng.randf_range(-0.1, 0.14), THICKNESS, PLANK),
			Transform3D(basis * turn, at - basis.y * (THICKNESS * 0.5 + rng.randf_range(0.0, 0.012))), wood[rng.randi() % wood.size()])
	for side: float in [-1.0, 1.0]:
		var shift := basis.x * (side * (WIDTH * 0.5 - 0.12))
		_beam(Vector3(0.1, 0.16, length), Transform3D(basis, (from + to) * 0.5 + shift - basis.y * (THICKNESS + 0.1)), wood[1])
		var edge := basis.x * (side * (WIDTH * 0.5 + 0.1))
		_beam(Vector3(0.05, 0.11, length), Transform3D(basis, (from + to) * 0.5 + edge + Vector3.UP * RAIL_HEIGHT), wood[2])
		for i in int(length / POST_EVERY) + 1:
			var at := from.lerp(to, clampf((i * POST_EVERY + 0.2) / length, 0.0, 0.98)) + edge
			_beam(Vector3(0.08, RAIL_HEIGHT + 0.3, 0.08), Transform3D(Basis(Vector3.UP, 0.1 * i), at + Vector3.UP * (RAIL_HEIGHT * 0.5 - 0.12)), wood[0])
		_solid(body, Vector3(0.08, RAIL_HEIGHT, length), Transform3D(basis, (from + to) * 0.5 + edge + Vector3.UP * (RAIL_HEIGHT * 0.5)))
	_solid(body, Vector3(WIDTH + 0.2, SOLID_DEPTH, length + 0.04), Transform3D(basis, (from + to) * 0.5 - basis.y * (SOLID_DEPTH * 0.5)))


func _beam(size: Vector3, where: Transform3D, mat: Material) -> void:
	var mesh := MeshInstance3D.new()
	mesh.mesh = MeshFactory.box(size)
	mesh.material_override = mat
	mesh.transform = where
	add_child(mesh)


func _solid(body: StaticBody3D, size: Vector3, where: Transform3D) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.transform = where
	body.add_child(shape)

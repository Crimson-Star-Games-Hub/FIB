extends RefCounted
## Una cara d'un edifici vista de fora: `u` corre d'esquerra a dreta, `y` és la
## cota i `out` és la distància cap al carrer. Dona la graella de finestres, de
## manera que balcons, tendals i aparells d'aire cauen sempre on toca.

const MATERIALS := preload("res://scripts/caos_facade_materials.gd")

var side: String
var origin: Vector3
var along: Vector3
var normal: Vector3
var basis: Basis
var length: float
var bottom: float
var top: float


func _init(box: AABB, face_side: String) -> void:
	side = face_side
	bottom = box.position.y
	top = box.end.y
	normal = {"n": Vector3(0, 0, -1), "s": Vector3(0, 0, 1), "e": Vector3(1, 0, 0), "w": Vector3(-1, 0, 0)}[side]
	along = Vector3.UP.cross(normal)
	basis = Basis(along, Vector3.UP, normal)
	length = box.size.x if side in "ns" else box.size.z
	origin = Vector3(box.position.x, 0.0, box.position.z)
	match side:
		"n": origin = Vector3(box.end.x, 0.0, box.position.z)
		"s": origin = Vector3(box.position.x, 0.0, box.end.z)
		"e": origin = Vector3(box.end.x, 0.0, box.end.z)


func at(u: float, y: float, out: float = 0.0) -> Vector3:
	return origin + along * u + Vector3.UP * y + normal * out


static func cells_for(face_length: float, style: StringName) -> int:
	var spec: Dictionary = MATERIALS.STYLES[style]
	var count := maxi(1, roundi(face_length / float(spec["cell"])))
	# Les façanes simètriques tenen sempre una obertura al mig.
	return count - 1 if spec.get("odd", false) and count % 2 == 0 else count


## Pla de façana entre dues cotes. `base_y` és on comença la primera planta.
func skin(mesh, style: StringName, y0: float, y1: float, base_y: float, color: Color,
		seed_value: float, out := 0.0) -> void:
	var count := cells_for(length, style)
	mesh.quad(&"pell", at(0.0, y0, out), at(length, y0, out), at(length, y1, out), at(0.0, y1, out),
		color, Vector2(0.0, y0 - base_y), Vector2(count, y1 - base_y),
		Vector2(float(MATERIALS.style_index(style)) + clampf(seed_value, 0.0, 0.98), length / count))


## Caixa enganxada a la cara: `size` és (al llarg, alçada, sortint) i `out` la
## distància del centre al pla de façana.
func box(mesh, key: StringName, u: float, y: float, out: float, size: Vector3, color: Color,
		sides_only := false) -> void:
	mesh.box(key, at(u, y, out), size, color, basis, sides_only)

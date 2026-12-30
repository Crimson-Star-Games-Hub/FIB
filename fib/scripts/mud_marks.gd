class_name MudMarks
extends RefCounted
## Taques i roderes de fang sobre els camins d'El Raso: malles d'un sol pla amb
## la vora esvaïda per l'alfa del color de vèrtex, perquè no es vegi cap disc ni
## cap cinta retallada damunt la grava o l'asfalt.

const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")
const SIDES := 22
const WOBBLE := 0.16

static var _material: StandardMaterial3D


static func material() -> StandardMaterial3D:
	if _material == null:
		_material = PBR_LIBRARY.make(&"camp_mud").duplicate() as StandardMaterial3D
		_material.resource_name = "MAT_MudMarks"
		_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_material.vertex_color_use_as_albedo = true
	return _material


## Taca de contorn irregular amb el centre a `pos` i semieixos `radius`.
static func patch(parent: Node3D, node_name: String, pos: Vector3, radius: Vector2,
		yaw: float) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var inner: Array[Vector3] = []
	var outer: Array[Vector3] = []
	for i in range(SIDES):
		var a := TAU * float(i) / float(SIDES)
		var r := 1.0 + WOBBLE * (sin(a * 3.0 + pos.x) + 0.6 * sin(a * 5.0 + pos.z))
		var dir := Vector3(cos(a) * radius.x * r, 0.0, sin(a) * radius.y * r)
		inner.append(dir * 0.55)
		outer.append(dir * 1.15)
	for i in range(SIDES):
		var j := (i + 1) % SIDES
		_tri(st, [Vector3.ZERO, inner[i], inner[j]], [1.0, 1.0, 1.0])
		_tri(st, [inner[i], outer[i], outer[j]], [1.0, 0.0, 0.0])
		_tri(st, [inner[i], outer[j], inner[j]], [1.0, 0.0, 1.0])
	var mi := _commit(parent, node_name, st)
	mi.position = pos
	mi.rotation.y = yaw
	return mi


## Rodera al llarg de `centers` (amb la cota ja posada) de semiamplada `half`.
static func rut(parent: Node3D, node_name: String, centers: Array[Vector3],
		half: float) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var last := centers.size() - 1
	for i in range(last):
		var a := centers[i]
		var b := centers[i + 1]
		var wa := _across(centers, i) * half * (1.0 + 0.3 * sin(float(i) * 1.7))
		var wb := _across(centers, i + 1) * half * (1.0 + 0.3 * sin(float(i + 1) * 1.7))
		# S'esvaeix als dos extrems i es debilita a trams, com una rodera real.
		var ka := _strength(i, last)
		var kb := _strength(i + 1, last)
		for side: float in [-1.0, 1.0]:
			_tri(st, [a, a + wa * side, b + wb * side], [ka, 0.0, 0.0])
			_tri(st, [a, b + wb * side, b], [ka, 0.0, kb])
	return _commit(parent, node_name, st)


static func _across(centers: Array[Vector3], i: int) -> Vector3:
	var d := centers[mini(i + 1, centers.size() - 1)] - centers[maxi(i - 1, 0)]
	return Vector3(-d.z, 0.0, d.x).normalized()


static func _strength(i: int, last: int) -> float:
	var ends := clampf(float(mini(i, last - i)) / 4.0, 0.0, 1.0)
	return ends * (0.72 + 0.28 * sin(float(i) * 0.61))


## Triangle mirant amunt, sigui quin sigui l'ordre dels punts.
static func _tri(st: SurfaceTool, points: Array, alphas: Array) -> void:
	var a: Vector3 = points[0]
	var up: bool = (points[2] - a).cross(points[1] - a).y > 0.0
	for k: int in ([0, 1, 2] if up else [0, 2, 1]):
		var p: Vector3 = points[k]
		st.set_normal(Vector3.UP)
		st.set_color(Color(1.0, 1.0, 1.0, alphas[k]))
		st.set_uv(Vector2(p.x, p.z) * 0.25)
		st.add_vertex(p)


static func _commit(parent: Node3D, node_name: String, st: SurfaceTool) -> MeshInstance3D:
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = st.commit()
	mi.material_override = material()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

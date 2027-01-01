extends RefCounted
## Acumula peces de façana en poques malles: una per material i edifici.
##
## Un bloc té centenars d'ampits, baranes i tendals. Un `MeshInstance3D` per peça
## faria lenta la càrrega; aquí cada peça són vèrtexs i el color va al vèrtex, de
## manera que tots els edificis comparteixen els mateixos materials i
## `StaticBatcher` els pot tornar a fusionar.

## `StaticBatcher.HEAVY_MESH_TRIS`: una malla més gran no es fusionaria.
const MAX_TRIS := 2800
## Barrots, vidres, llautó i paviments i coses menudes no fan ombra: serien la meitat dels
## triangles i una crida de dibuix més per cada cascada.
const NO_SHADOW: Array[StringName] = [&"metall", &"vidre", &"llum", &"retol", &"llauto",
	&"asfalt", &"vorera", &"plaza", &"llambordins", &"passeig", &"pista", &"menut", &"balast"]

const FERIDA := preload("res://scripts/caos_ferida.gd")

var _parent: Node3D
var _name: String
var _materials: Dictionary
var _buffers: Dictionary = {}
var _made := 0
## Origen de les malles i, si és un cos massís, la seva mida: així `StaticOccluder`
## sap que tapa el que hi ha al darrere.
var _offset := Vector3.ZERO
var _solid := Vector3.ZERO
## Ferides de l'edifici: el que hi cau a dins no es dibuixa. La pell (`pell`) la retalla el shader.
var wounds: Array = []


func _init(parent: Node3D, base_name: String, materials: Dictionary, offset := Vector3.ZERO,
		solid := Vector3.ZERO) -> void:
	_parent = parent
	_offset = offset
	_solid = solid
	_name = base_name
	_materials = materials


func _buffer(key: StringName, extra_tris: int) -> Dictionary:
	if _buffers.has(key):
		var current: Dictionary = _buffers[key]
		if (current["i"] as PackedInt32Array).size() / 3 + extra_tris > MAX_TRIS:
			_flush(key)
	if not _buffers.has(key):
		_buffers[key] = {"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(),
			"u": PackedVector2Array(), "w": PackedVector2Array(), "i": PackedInt32Array()}
	return _buffers[key]


## Quadrilàter `a` (baix esquerra), `b` (baix dreta), `c` (dalt dreta), `d` (dalt
## esquerra) vist des de fora. `uv` és [mínim, màxim]; `facing`, la normal si no és
## la del pla (fulles d'una copa).
func quad(key: StringName, a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color,
		uv0 := Vector2.ZERO, uv1 := Vector2.ONE, uv2 := Vector2.ZERO, facing := Vector3.ZERO) -> void:
	var buf := _buffer(key, 2)
	var normal := (b - a).cross(d - a).normalized() if facing == Vector3.ZERO else facing
	_corners(buf, [a, b, c, d], normal, color,
		[uv0, Vector2(uv1.x, uv0.y), uv1, Vector2(uv0.x, uv1.y)], uv2)


func _corners(buf: Dictionary, points: Array, normal: Vector3, color: Color, uvs: Array,
		uv2 := Vector2.ZERO) -> void:
	var first := (buf["v"] as PackedVector3Array).size()
	for k in 4:
		buf["v"].append(points[k] - _offset)
		buf["n"].append(normal)
		buf["c"].append(color)
		buf["u"].append(uvs[k])
		buf["w"].append(uv2)
	for k: int in [0, 3, 2, 0, 2, 1]:
		buf["i"].append(first + k)


## Caixa de `size` centrada a `center`, orientada amb `basis`. `sides_only`
## estalvia les dues tapes del cap (barrots de barana).
func box(key: StringName, center: Vector3, size: Vector3, color: Color,
		basis := Basis.IDENTITY, sides_only := false) -> void:
	var buf := _buffer(key, 12)
	var x := basis.x * size.x * 0.5
	var y := basis.y * size.y * 0.5
	var z := basis.z * size.z * 0.5
	var faces := [[z, x, y], [-z, -x, y], [x, -z, y], [-x, z, y], [y, x, -z], [-y, x, z]]
	for i in 4 if sides_only else 6:
		var out: Vector3 = faces[i][0]
		var u: Vector3 = faces[i][1]
		var v: Vector3 = faces[i][2]
		var o := center + out
		_corners(buf, [o - u - v, o + u - v, o + u + v, o - u + v], out.normalized(), color,
			[Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])


## Superfície entre anells de punts (tubs, columnes, troncs, buc del tramvia).
## Cada anell es recorre en sentit antihorari vist des del final.
func loft(key: StringName, rings: Array, color: Color, closed := true, smooth := true) -> void:
	var count := (rings[0] as Array).size()
	var spans := count if closed else count - 1
	for r in rings.size() - 1:
		var low: Array = rings[r]
		var high: Array = rings[r + 1]
		var buf := _buffer(key, spans * 2)
		var c0 := _center(low)
		var c1 := _center(high)
		for k in spans:
			var j := (k + 1) % count
			var pts := [low[k], low[j], high[j], high[k]]
			var normal: Vector3 = (pts[1] - pts[0]).cross(pts[3] - pts[0])
			if normal.length_squared() < 1e-12:
				normal = (pts[2] - pts[1]).cross(pts[3] - pts[1])
			normal = normal.normalized()
			var first := (buf["v"] as PackedVector3Array).size()
			_corners(buf, pts, normal, color, [Vector2(float(k) / spans, float(r)),
				Vector2(float(k + 1) / spans, float(r)), Vector2(float(k + 1) / spans, float(r + 1)),
				Vector2(float(k) / spans, float(r + 1))])
			if smooth:
				var mids := [c0, c0, c1, c1]
				for q in 4:
					var out: Vector3 = pts[q] - mids[q]
					var axis := (c1 - c0).normalized()
					out -= axis * out.dot(axis)
					if out.length_squared() > 1e-8:
						buf["n"][first + q] = (out.normalized() + normal * 0.35).normalized()


static func _center(ring: Array) -> Vector3:
	var sum := Vector3.ZERO
	for p: Vector3 in ring:
		sum += p
	return sum / ring.size()


## Anell horitzontal de `sides` punts al voltant de `center`.
static func ring(center: Vector3, radius: float, sides := 12, basis := Basis.IDENTITY) -> Array:
	var out: Array = []
	for k in sides:
		var a := -TAU * k / sides
		out.append(center + basis * Vector3(cos(a) * radius, 0.0, sin(a) * radius))
	return out


## Cilindre o con vertical de `base` cap amunt, amb tapa a dalt.
func cylinder(key: StringName, base: Vector3, radius: float, height: float, color: Color,
		sides := 12, top_radius := -1.0) -> void:
	var tr := radius if top_radius < 0.0 else top_radius
	var top := base + Vector3.UP * height
	loft(key, [ring(base, radius, sides), ring(top, tr, sides)], color)
	if tr > 0.01:
		loft(key, [ring(top, tr, sides), ring(top, 0.0005, sides)], color, true, false)


## Tub recte entre dos punts (barrots inclinats, cables, tirants).
func rod(key: StringName, from: Vector3, to: Vector3, radius: float, color: Color, sides := 6) -> void:
	var axis := (to - from).normalized()
	var side := axis.cross(Vector3.UP)
	side = Vector3.RIGHT if side.length_squared() < 0.001 else side.normalized()
	var frame := Basis(side, axis, side.cross(axis))
	loft(key, [ring(from, radius, sides, frame), ring(to, radius, sides, frame)], color)


func commit() -> void:
	for key: StringName in _buffers.keys():
		_flush(key)


func _cut(buf: Dictionary) -> void:
	var kept := PackedInt32Array()
	var index: PackedInt32Array = buf["i"]
	var points: PackedVector3Array = buf["v"]
	for t in range(0, index.size(), 3):
		if not FERIDA.dins(wounds, (points[index[t]] + points[index[t + 1]] + points[index[t + 2]]) / 3.0 + _offset):
			kept.append_array([index[t], index[t + 1], index[t + 2]])
	buf["i"] = kept


func _flush(key: StringName) -> void:
	var buf: Dictionary = _buffers[key]
	_buffers.erase(key)
	if not wounds.is_empty() and key != &"pell":
		_cut(buf)
	if (buf["i"] as PackedInt32Array).is_empty():
		return
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = buf["v"]
	arrays[Mesh.ARRAY_NORMAL] = buf["n"]
	arrays[Mesh.ARRAY_COLOR] = buf["c"]
	arrays[Mesh.ARRAY_TEX_UV] = buf["u"]
	arrays[Mesh.ARRAY_TEX_UV2] = buf["w"]
	arrays[Mesh.ARRAY_INDEX] = buf["i"]
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	# El fusionador les torna a necessitar, i demanar-les a la targeta gràfica l'atura.
	mesh.set_meta(StaticBatcher.ARRAYS_META, arrays)
	var mi := MeshInstance3D.new()
	mi.name = "%s_%s%d" % [_name, key, _made]
	mi.mesh = mesh
	mi.material_override = _materials[key]
	if key in NO_SHADOW:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = _offset
	if _solid != Vector3.ZERO:
		mesh.set_meta(MeshFactory.SOLID_BOX_META, _solid)
	_parent.add_child(mi)
	_made += 1

class_name MeshFactory
extends RefCounted
## Primitives de qualitat per al món: caixes amb bisell i columnes estriades.
##
## `art_deco_builder.gd` i els altres builders generaven caixes de 12 triangles
## amb arestes de 90°. Aquest mòdul genera una caixa amb un bisell de 2-5 cm
## (6 cares + 12 arestes + 8 cantonades) i una columna amb estries reals. Els
## bisells atrapen la llum i són el canvi que més es nota en un entorn "HD".

const DEFAULT_BEVEL := 0.028
const CYLINDER_SIDES := 48
const FLUTE_SEGMENTS := 96

## Les malles són recursos compartits: dues peces de la mateixa mida poden
## apuntar al mateix `Mesh` en lloc de generar-ne una de nova. Les claus es
## redondegen a mil·límetres perquè les mides calculades (x1 - x0, etc.)
## coincideixin encara que arribin amb soroll de coma flotant.
const CACHE_SCALE := 1000.0
const SOLID_BOX_META := &"solid_box_size"
static var _bevel_cache: Dictionary = {}
static var _fluted_cache: Dictionary = {}
static var _cylinder_cache: Dictionary = {}
static var _smooth_cache: Dictionary = {}
static var _box_cache: Dictionary = {}
static var _sphere_cache: Dictionary = {}
static var _torus_cache: Dictionary = {}


## Caixa simple compartida (sense bisell) per als constructors de món.
static func box(size: Vector3) -> BoxMesh:
	var s := Vector3(maxf(size.x, 0.001), maxf(size.y, 0.001), maxf(size.z, 0.001))
	var key := Vector3i(
		roundi(s.x * CACHE_SCALE), roundi(s.y * CACHE_SCALE), roundi(s.z * CACHE_SCALE)
	)
	var cached: BoxMesh = _box_cache.get(key)
	if cached != null:
		return cached
	var mesh := BoxMesh.new()
	mesh.size = s
	_box_cache[key] = mesh
	return mesh


## Cilindre llis compartit. `sides` forma part de la clau perquè el nombre de
## cares canvia la malla.
static func cylinder(radius: float, height: float, sides := 24) -> CylinderMesh:
	var r := maxf(radius, 0.001)
	var h := maxf(height, 0.001)
	var seg := maxi(sides, 16)
	var key := Vector3i(roundi(r * CACHE_SCALE), roundi(h * CACHE_SCALE), seg)
	var cached: CylinderMesh = _cylinder_cache.get(key)
	if cached != null:
		return cached
	var mesh := CylinderMesh.new()
	mesh.top_radius = r
	mesh.bottom_radius = r
	mesh.height = h
	mesh.radial_segments = seg
	_cylinder_cache[key] = mesh
	return mesh


## Esfera compartida. Si `height` és <= 0, s'usa el diàmetre.
static func sphere(radius: float, height := -1.0, radial_segments := 16, rings := 8) -> SphereMesh:
	var r := maxf(radius, 0.001)
	var h := r * 2.0 if height <= 0.0 else maxf(height, 0.001)
	var key := Vector4i(
		roundi(r * CACHE_SCALE), roundi(h * CACHE_SCALE), radial_segments, rings
	)
	var cached: SphereMesh = _sphere_cache.get(key)
	if cached != null:
		return cached
	var mesh := SphereMesh.new()
	mesh.radius = r
	mesh.height = h
	mesh.radial_segments = maxi(radial_segments, 3)
	mesh.rings = maxi(rings, 1)
	_sphere_cache[key] = mesh
	return mesh


## Torus compartit (anells, medallons i nanses).
static func torus(inner_radius: float, outer_radius: float, rings := 48, ring_segments := 8) -> TorusMesh:
	var inner := maxf(inner_radius, 0.01)
	var outer := maxf(outer_radius, inner + 0.01)
	var key := Vector4i(
		roundi(inner * CACHE_SCALE), roundi(outer * CACHE_SCALE), rings, ring_segments
	)
	var cached: TorusMesh = _torus_cache.get(key)
	if cached != null:
		return cached
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner
	mesh.outer_radius = outer
	mesh.rings = maxi(rings, 3)
	mesh.ring_segments = maxi(ring_segments, 3)
	_torus_cache[key] = mesh
	return mesh


## Retorna els trams de [lo, hi] que queden fora de les obertures donades.
## Cada obertura pot ser un `Vector2` o un `Array [inici, final]`. Serveix per
## partir motllures, sòcols i baranes al voltant de portes i finestres.
static func segments_outside(lo: float, hi: float, openings: Array) -> Array[Vector2]:
	var gaps: Array[Vector2] = []
	for opening in openings:
		if opening is Vector2:
			gaps.append(opening as Vector2)
		elif opening is Array and (opening as Array).size() >= 2:
			gaps.append(Vector2(float(opening[0]), float(opening[1])))
	gaps.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var result: Array[Vector2] = []
	var current := lo
	for gap in gaps:
		var start := clampf(gap.x, lo, hi)
		var end := clampf(gap.y, lo, hi)
		if end <= start:
			continue
		if start > current:
			result.append(Vector2(current, start))
		current = maxf(current, end)
	if current < hi:
		result.append(Vector2(current, hi))
	return result


## Caixa amb bisell. El bisell s'ajusta sol perquè no es mengi peces primes
## (per exemple, les incrustacions daurades de 4 cm).
static func beveled_box(size: Vector3, bevel := DEFAULT_BEVEL) -> Mesh:
	var s := Vector3(maxf(size.x, 0.001), maxf(size.y, 0.001), maxf(size.z, 0.001))
	var b := minf(bevel, minf(s.x, minf(s.y, s.z)) * 0.45)
	if b <= 0.0012:
		return box(s)
	var key := Vector4i(
		roundi(s.x * CACHE_SCALE), roundi(s.y * CACHE_SCALE),
		roundi(s.z * CACHE_SCALE), roundi(b * CACHE_SCALE)
	)
	var cached: Mesh = _bevel_cache.get(key)
	if cached != null:
		return cached

	var half := s * 0.5
	var ix := half.x - b
	var iy := half.y - b
	var iz := half.z - b
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Cares planes.
	_add_polygon(st, [
		Vector3(half.x, iy, -iz), Vector3(half.x, iy, iz),
		Vector3(half.x, -iy, iz), Vector3(half.x, -iy, -iz),
	], Vector3.RIGHT, half, 0)
	_add_polygon(st, [
		Vector3(-half.x, iy, iz), Vector3(-half.x, iy, -iz),
		Vector3(-half.x, -iy, -iz), Vector3(-half.x, -iy, iz),
	], Vector3.LEFT, half, 0)
	_add_polygon(st, [
		Vector3(-ix, half.y, -iz), Vector3(ix, half.y, -iz),
		Vector3(ix, half.y, iz), Vector3(-ix, half.y, iz),
	], Vector3.UP, half, 1)
	_add_polygon(st, [
		Vector3(-ix, -half.y, iz), Vector3(ix, -half.y, iz),
		Vector3(ix, -half.y, -iz), Vector3(-ix, -half.y, -iz),
	], Vector3.DOWN, half, 1)
	_add_polygon(st, [
		Vector3(-ix, iy, half.z), Vector3(ix, iy, half.z),
		Vector3(ix, -iy, half.z), Vector3(-ix, -iy, half.z),
	], Vector3.BACK, half, 2)
	_add_polygon(st, [
		Vector3(-ix, -iy, -half.z), Vector3(ix, -iy, -half.z),
		Vector3(ix, iy, -half.z), Vector3(-ix, iy, -half.z),
	], Vector3.FORWARD, half, 2)

	# 12 arestes bisellades (quads).
	for sy in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_add_polygon(st, [
				Vector3(-ix, sy * half.y, sz * iz),
				Vector3(ix, sy * half.y, sz * iz),
				Vector3(ix, sy * iy, sz * half.z),
				Vector3(-ix, sy * iy, sz * half.z),
			], Vector3(0.0, sy, sz).normalized(), half, 0)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_add_polygon(st, [
				Vector3(sx * half.x, -iy, sz * iz),
				Vector3(sx * half.x, iy, sz * iz),
				Vector3(sx * ix, iy, sz * half.z),
				Vector3(sx * ix, -iy, sz * half.z),
			], Vector3(sx, 0.0, sz).normalized(), half, 1)
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			_add_polygon(st, [
				Vector3(sx * half.x, sy * iy, -iz),
				Vector3(sx * half.x, sy * iy, iz),
				Vector3(sx * ix, sy * half.y, iz),
				Vector3(sx * ix, sy * half.y, -iz),
			], Vector3(sx, sy, 0.0).normalized(), half, 2)

	# 8 cantonades bisellades (triangles).
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				_add_polygon(st, [
					Vector3(sx * half.x, sy * iy, sz * iz),
					Vector3(sx * ix, sy * half.y, sz * iz),
					Vector3(sx * ix, sy * iy, sz * half.z),
				], Vector3(sx, sy, sz).normalized(), half, 0)

	st.generate_tangents()
	var mesh := st.commit()
	# `StaticOccluder` hi llegeix la mida per tractar-la com una caixa massissa.
	mesh.set_meta(SOLID_BOX_META, s)
	_bevel_cache[key] = mesh
	return mesh


## Columna cilíndrica amb estries verticals. Les estries són geometria real,
## no una textura, perquè la silueta de la columna també canviï amb la llum.
static func fluted_cylinder(radius: float, height: float, flutes := 20, depth := 0.035, segments := FLUTE_SEGMENTS) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h := maxf(height, 0.001)
	var r := maxf(radius, 0.001)
	var seg := maxi(segments, 24)
	var depth_clamped := minf(depth, r * 0.18)
	var key := Vector4i(
		roundi(r * CACHE_SCALE), roundi(h * CACHE_SCALE),
		flutes * 1000 + seg, roundi(depth_clamped * CACHE_SCALE)
	)
	var cached: Mesh = _fluted_cache.get(key)
	if cached != null:
		return cached as ArrayMesh
	var half_h := h * 0.5

	for i in range(seg):
		var a0 := TAU * float(i) / float(seg)
		var a1 := TAU * float(i + 1) / float(seg)
		var f0 := 0.5 + 0.5 * cos(float(flutes) * a0)
		var f1 := 0.5 + 0.5 * cos(float(flutes) * a1)
		var r0 := r - depth_clamped * pow(f0, 1.5)
		var r1 := r - depth_clamped * pow(f1, 1.5)
		var dr0 := 0.75 * depth_clamped * float(flutes) * sin(float(flutes) * a0) * sqrt(maxf(f0, 0.0))
		var dr1 := 0.75 * depth_clamped * float(flutes) * sin(float(flutes) * a1) * sqrt(maxf(f1, 0.0))
		var n0 := Vector3(r0 * cos(a0) + dr0 * sin(a0), 0.0, r0 * sin(a0) - dr0 * cos(a0)).normalized()
		var n1 := Vector3(r1 * cos(a1) + dr1 * sin(a1), 0.0, r1 * sin(a1) - dr1 * cos(a1)).normalized()
		var p00 := Vector3(r0 * cos(a0), -half_h, r0 * sin(a0))
		var p01 := Vector3(r0 * cos(a0), half_h, r0 * sin(a0))
		var p11 := Vector3(r1 * cos(a1), half_h, r1 * sin(a1))
		var p10 := Vector3(r1 * cos(a1), -half_h, r1 * sin(a1))
		var outward := (n0 + n1).normalized()
		_add_tri_normals(st, p00, p01, p11, n0, n0, n1, outward,
			Vector2(float(i) / float(seg), 0.0), Vector2(float(i) / float(seg), 1.0), Vector2(float(i + 1) / float(seg), 1.0))
		_add_tri_normals(st, p00, p11, p10, n0, n1, n1, outward,
			Vector2(float(i) / float(seg), 0.0), Vector2(float(i + 1) / float(seg), 1.0), Vector2(float(i + 1) / float(seg), 0.0))

	# Tapes superior i inferior (triangles amb centre propi).
	for i in range(seg):
		var a0 := TAU * float(i) / float(seg)
		var a1 := TAU * float(i + 1) / float(seg)
		var p0 := Vector3(r * cos(a0), half_h, r * sin(a0))
		var p1 := Vector3(r * cos(a1), half_h, r * sin(a1))
		_add_tri(st, Vector3(0, half_h, 0), p0, p1, Vector3.UP)
		var b0 := Vector3(r * cos(a0), -half_h, r * sin(a0))
		var b1 := Vector3(r * cos(a1), -half_h, r * sin(a1))
		_add_tri(st, Vector3(0, -half_h, 0), b1, b0, Vector3.DOWN)

	st.generate_tangents()
	var mesh := st.commit()
	_fluted_cache[key] = mesh
	return mesh


## Cilindre llis amb UVs i normals correctes per a llums, baranes i mobiliari.
static func smooth_cylinder(radius: float, height: float, sides := CYLINDER_SIDES) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h := maxf(height, 0.001)
	var r := maxf(radius, 0.001)
	var seg := maxi(sides, 16)
	var key := Vector3i(roundi(r * CACHE_SCALE), roundi(h * CACHE_SCALE), seg)
	var cached: Mesh = _smooth_cache.get(key)
	if cached != null:
		return cached as ArrayMesh
	var half_h := h * 0.5
	for i in range(seg):
		var a0 := TAU * float(i) / float(seg)
		var a1 := TAU * float(i + 1) / float(seg)
		var n0 := Vector3(cos(a0), 0.0, sin(a0))
		var n1 := Vector3(cos(a1), 0.0, sin(a1))
		var p00 := Vector3(r * cos(a0), -half_h, r * sin(a0))
		var p01 := Vector3(r * cos(a0), half_h, r * sin(a0))
		var p11 := Vector3(r * cos(a1), half_h, r * sin(a1))
		var p10 := Vector3(r * cos(a1), -half_h, r * sin(a1))
		var outward := (n0 + n1).normalized()
		_add_tri_normals(st, p00, p01, p11, n0, n0, n1, outward,
			Vector2(float(i) / float(seg), 0.0), Vector2(float(i) / float(seg), 1.0), Vector2(float(i + 1) / float(seg), 1.0))
		_add_tri_normals(st, p00, p11, p10, n0, n1, n1, outward,
			Vector2(float(i) / float(seg), 0.0), Vector2(float(i + 1) / float(seg), 1.0), Vector2(float(i + 1) / float(seg), 0.0))
		var p0top := Vector3(r * cos(a0), half_h, r * sin(a0))
		var p1top := Vector3(r * cos(a1), half_h, r * sin(a1))
		_add_tri(st, Vector3(0, half_h, 0), p0top, p1top, Vector3.UP)
		var p0bot := Vector3(r * cos(a0), -half_h, r * sin(a0))
		var p1bot := Vector3(r * cos(a1), -half_h, r * sin(a1))
		_add_tri(st, Vector3(0, -half_h, 0), p1bot, p0bot, Vector3.DOWN)
	st.generate_tangents()
	var mesh := st.commit()
	_smooth_cache[key] = mesh
	return mesh


static func _add_polygon(st: SurfaceTool, points: Array, outward: Vector3, half: Vector3, uv_axis: int) -> void:
	if points.size() < 3:
		return
	# Godot considera front la cara en sentit horari (cross product cap endins);
	# per això invertim l'ordre si el cross apunta cap enfora.
	var p0: Vector3 = points[0]
	var p1: Vector3 = points[1]
	var p2: Vector3 = points[2]
	var cross: Vector3 = (p1 - p0).cross(p2 - p0)
	if cross.dot(outward) > 0.0:
		points.reverse()
	for i in range(1, points.size() - 1):
		var a: Vector3 = points[0]
		var b: Vector3 = points[i]
		var c: Vector3 = points[i + 1]
		_add_vertex(st, a, outward, _uv_for(a, half, uv_axis))
		_add_vertex(st, b, outward, _uv_for(b, half, uv_axis))
		_add_vertex(st, c, outward, _uv_for(c, half, uv_axis))


static func _add_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, outward: Vector3) -> void:
	var cross := (b - a).cross(c - a)
	if cross.dot(outward) > 0.0:
		var tmp := b
		b = c
		c = tmp
	_add_vertex(st, a, outward, Vector2(0.5, 0.5))
	_add_vertex(st, b, outward, Vector2(0.5, 0.5))
	_add_vertex(st, c, outward, Vector2(0.5, 0.5))


static func _add_tri_normals(
	st: SurfaceTool,
	a: Vector3, b: Vector3, c: Vector3,
	na: Vector3, nb: Vector3, nc: Vector3,
	outward: Vector3,
	uva: Vector2, uvb: Vector2, uvc: Vector2
) -> void:
	var cross := (b - a).cross(c - a)
	if cross.dot(outward) > 0.0:
		var tmp := b
		b = c
		c = tmp
		var tmp_n := nb
		nb = nc
		nc = tmp_n
		var tmp_uv := uvb
		uvb = uvc
		uvc = tmp_uv
	_add_vertex(st, a, na, uva)
	_add_vertex(st, b, nb, uvb)
	_add_vertex(st, c, nc, uvc)


static func _add_vertex(st: SurfaceTool, v: Vector3, n: Vector3, uv: Vector2) -> void:
	st.set_normal(n)
	st.set_uv(uv)
	st.add_vertex(v)


static func _uv_for(v: Vector3, half: Vector3, axis: int) -> Vector2:
	var sx := maxf(half.x * 2.0, 0.001)
	var sy := maxf(half.y * 2.0, 0.001)
	var sz := maxf(half.z * 2.0, 0.001)
	match axis:
		0:
			return Vector2(v.z / sz + 0.5, v.y / sy + 0.5)
		1:
			return Vector2(v.x / sx + 0.5, v.z / sz + 0.5)
		_:
			return Vector2(v.x / sx + 0.5, v.y / sy + 0.5)

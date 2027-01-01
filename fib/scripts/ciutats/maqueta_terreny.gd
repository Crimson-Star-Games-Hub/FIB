extends RefCounted
## Terres amb relleu de les maquetes: la mateixa fila de `TERRES`, però amb la cara de dalt
## ondulada segons `CiutatRelleu` i la col·lisió igual que el que es veu. El crida `maqueta_builder.gd`.

## Pendent a partir del qual no val la pena fer la malla fina (tot pla).
const FLAT := 0.01
const THIN := 0.12
const LIP := 0.05
## Base dels costats: sempre més avall que el punt més fondo.
const SIDE_MARGIN := 0.3


## Si aquesta fila necessita malla pròpia: és el fons de l'aigua o hi passa algun turó.
static func cal(b: RefCounted, row: Array) -> bool:
	return es_fons(b, row) or (b.relleu.has_land and _hilly(b.relleu, row))


## El terra que queda sota l'aigua de la taula.
static func es_fons(b: RefCounted, row: Array) -> bool:
	if not b.relleu.has_bed:
		return false
	var r := Rect2(row[0], row[2], row[1] - row[0], row[3] - row[2])
	for w: Array in b.aigues:
		if float(w[4]) > float(row[4]) and Rect2(w[0], w[2], w[1] - w[0], w[3] - w[2]).intersection(r).get_area() > r.get_area() * 0.5:
			return true
	return false


static func _hilly(relleu: CiutatRelleu, row: Array) -> bool:
	for x in _lines(row[0], row[1], relleu.area().position.x, relleu.area().end.x, 2.0):
		for z in _lines(row[2], row[3], relleu.area().position.y, relleu.area().end.y, 2.0):
			if absf(relleu.alcada(x, z)) > FLAT:
				return true
	return false


## Línies de la malla entre `a` i `b`: les de la quadrícula del relleu i les dues vores.
static func _lines(a: float, b: float, lo: float, hi: float, step := 1.0) -> PackedFloat32Array:
	var out := PackedFloat32Array([a])
	var k := ceilf((maxf(a, lo) - lo) / step)
	while lo + k * step < minf(b, hi):
		if lo + k * step > out[-1] + 0.02 and lo + k * step < b - 0.02:
			out.append(lo + k * step)
		k += 1.0
	out.append(b)
	return out


static func terra(b: RefCounted, row: Array) -> void:
	var relleu: CiutatRelleu = b.relleu
	var under := es_fons(b, row)
	var area := relleu.area()
	var xs := _lines(row[0], row[1], area.position.x, area.end.x)
	var zs := _lines(row[2], row[3], area.position.y, area.end.y)
	var height := func(x: float, z: float) -> float:
		return relleu.fons(x, z) if under else float(row[4]) + relleu.alcada(x, z)
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var index := PackedInt32Array()
	var low := INF
	for j in zs.size():
		for i in xs.size():
			var x := xs[i]
			var z := zs[j]
			var y: float = height.call(x, z)
			low = minf(low, y)
			points.append(Vector3(x, y, z))
			normals.append(Vector3(height.call(x - 0.5, z) - height.call(x + 0.5, z), 1.0,
				height.call(x, z - 0.5) - height.call(x, z + 0.5)).normalized())
	var n := xs.size()
	for j in zs.size() - 1:
		for i in n - 1:
			var a := j * n + i
			# La diagonal segueix el pendent més suau: les crestes no fan dents de serra.
			if absf(points[a].y - points[a + n + 1].y) < absf(points[a + 1].y - points[a + n].y):
				index.append_array([a, a + 1, a + n + 1, a, a + n + 1, a + n])
			else:
				index.append_array([a, a + 1, a + n, a + 1, a + n + 1, a + n])
	_place(b.world, points, normals, index, row[5], "Terra")
	var faces := PackedVector3Array()
	for k in index:
		faces.append(points[k])
	if float(row[4]) - float(row[6]) > THIN or under:
		faces.append_array(_sides(b.world, xs, zs, points, minf(row[6], low - SIDE_MARGIN), row[7]))
	if not b.terreny_toca():
		return
	var body := StaticBody3D.new()
	body.name = "TerraCol"
	var shape := CollisionShape3D.new()
	var solid := ConcavePolygonShape3D.new()
	solid.set_faces(faces)
	shape.shape = solid
	body.add_child(shape)
	b.world.add_child(body)


static func _sides(world: Node3D, xs: PackedFloat32Array, zs: PackedFloat32Array, points: PackedVector3Array,
		base: float, material: String) -> PackedVector3Array:
	var n := xs.size()
	var rings: Array = [[], [], [], []]
	for i in n:
		rings[0].append(points[i])
		rings[1].append(points[(zs.size() - 1) * n + n - 1 - i])
	for j in zs.size():
		rings[2].append(points[(zs.size() - 1 - j) * n])
		rings[3].append(points[j * n + n - 1])
	var away := [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT]
	var v := PackedVector3Array()
	var normals := PackedVector3Array()
	var index := PackedInt32Array()
	var faces := PackedVector3Array()
	for side in 4:
		for k in (rings[side] as Array).size() - 1:
			# Una mica endins i avall: la llosa de dalt fa vol i no comparteixen cap pla.
			var a: Vector3 = rings[side][k] - away[side] * LIP - Vector3.UP * 0.02
			var c: Vector3 = rings[side][k + 1] - away[side] * LIP - Vector3.UP * 0.02
			var at := v.size()
			v.append_array([a, c, Vector3(c.x, base, c.z), Vector3(a.x, base, a.z)])
			for q in 4:
				normals.append(away[side])
			index.append_array([at, at + 2, at + 1, at, at + 3, at + 2])
			faces.append_array([rings[side][k], Vector3(c.x, base, c.z), rings[side][k + 1],
				rings[side][k], Vector3(a.x, base, a.z), Vector3(c.x, base, c.z)])
	_place(world, v, normals, index, material, "Costats")
	return faces


static func _place(world: Node3D, v: PackedVector3Array, normals: PackedVector3Array, index: PackedInt32Array,
		material: String, node_name: String) -> void:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = CityMaterialLibrary.get_material(material)
	world.add_child(mi)

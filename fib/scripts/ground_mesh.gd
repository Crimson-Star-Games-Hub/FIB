class_name GroundMesh
extends RefCounted
## Malla de terreny en graella amb col·lisió, a partir d'una funció de cota i
## una de color de vèrtex. La comparteixen `PlatjaTerrain` i `CampTerrain`; el
## material (`GroundMaterial`) barreja les capes segons el color.


## `height_at(x, z) -> float` i `color_at(x, z) -> Color`. La mida de `area` ha
## de ser múltiple de `cell`. La col·lisió s'afegeix a `body`.
static func patch(root: Node3D, body: StaticBody3D, node_name: String, area: Rect2,
		cell: float, mat: Material, height_at: Callable, color_at: Callable) -> MeshInstance3D:
	var cols := int(round(area.size.x / cell))
	var rows := int(round(area.size.y / cell))
	var w := cols + 1
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	verts.resize(w * (rows + 1))
	normals.resize(verts.size())
	colors.resize(verts.size())
	for iz in range(rows + 1):
		var z := area.position.y + float(iz) * cell
		for ix in range(w):
			var x := area.position.x + float(ix) * cell
			var y: float = height_at.call(x, z)
			verts[iz * w + ix] = Vector3(x, y, z)
			colors[iz * w + ix] = color_at.call(x, z)
	for iz in range(rows + 1):
		for ix in range(w):
			var edge := ix == 0 or ix == cols or iz == 0 or iz == rows
			var v := verts[iz * w + ix]
			var left: float = height_at.call(v.x - cell, v.z) if edge else verts[iz * w + ix - 1].y
			var right: float = height_at.call(v.x + cell, v.z) if edge else verts[iz * w + ix + 1].y
			var back: float = height_at.call(v.x, v.z - cell) if edge else verts[(iz - 1) * w + ix].y
			var front: float = height_at.call(v.x, v.z + cell) if edge else verts[(iz + 1) * w + ix].y
			normals[iz * w + ix] = Vector3(left - right, cell * 2.0, back - front).normalized()
	var index := PackedInt32Array()
	index.resize(cols * rows * 6)
	var faces := PackedVector3Array()
	faces.resize(index.size())
	var k := 0
	for iz in range(rows):
		for ix in range(cols):
			var a := iz * w + ix
			for i: int in [a, a + 1, a + w + 1, a, a + w + 1, a + w]:
				index[k] = i
				faces[k] = verts[i]
				k += 1
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = index
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(faces)
	var col := CollisionShape3D.new()
	col.shape = shape
	body.add_child(col)
	return add_mesh(root, node_name, arrays, mat)


static func add_mesh(root: Node3D, node_name: String, arrays: Array, mat: Material) -> MeshInstance3D:
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	return mi

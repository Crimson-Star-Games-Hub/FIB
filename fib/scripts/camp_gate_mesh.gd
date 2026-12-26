class_name CampGateMesh
extends RefCounted
## Malles rústiques de la **porta del Camp dels Vàndalos**: taulons de fusta
## deformats amb osques i xapes ondulades reals amb bonys. Generen color de
## vèrtex (R aresta, G brutícia baixa, B variació, A AO) perquè els materials
## PBR `hero_pbr.gdshader` mostrin desgast i humitat com la resta del kit.

static func _clamp01(v: float) -> float:
	return clampf(v, 0.0, 1.0)


static func _make_mesh(verts: PackedVector3Array, normals: PackedVector3Array,
		colors: PackedColorArray, indices: PackedInt32Array) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Tauló de fusta gruixut i guerxo: vores laterals irregulars, cap i base
## esqueixats, panxa corbada i osques a les cantonades.
static func plank_mesh(width: float, height: float, depth: float, seed: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var nx := 3
	var ny := 4
	var cols := nx + 1
	var rows := ny + 1
	var phase := rng.randf_range(0.0, TAU)
	var top_factor := rng.randf_range(0.93, 1.04)
	var top_jag: Array[float] = []
	var bottom_jag: Array[float] = []
	for c: int in cols:
		top_jag.append(rng.randf_range(-0.035, 0.03))
		bottom_jag.append(rng.randf_range(0.0, 0.035))
	if seed % 3 == 0:
		top_jag[cols - 1] -= 0.075
	if seed % 4 == 1:
		top_jag[0] -= 0.05
		top_jag[cols - 1] -= 0.03
	var bend := rng.randf_range(0.006, 0.016) * (1.0 if seed % 2 == 0 else -1.0)
	var grid_x: Array = []
	var grid_y: Array = []
	var grid_z: Array = []
	for r: int in rows:
		var v := float(r) / float(ny)
		for c: int in cols:
			var u := float(c) / float(nx)
			var wv := width * lerpf(0.94, top_factor, v)
			var x := (u - 0.5) * wv
			var y := v * height + pow(1.0 - v, 2.0) * bottom_jag[c] \
				+ pow(v, 2.0) * top_jag[c]
			var z := bend * sin(v * PI * 1.15 + phase) \
				+ 0.005 * sin(u * PI * 2.0 + v * 3.2 + phase)
			grid_x.append(x)
			grid_y.append(y)
			grid_z.append(z)
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	# Cara frontal (+Z) i posterior (-Z), compartint la mateixa panxa.
	var base_idx := [0, rows * cols]
	for side in 2:
		var sign_z := 1.0 if side == 0 else -1.0
		for r: int in rows:
			for c: int in cols:
				var k: int = r * cols + c
				var v := float(r) / float(ny)
				var edge := 0.10
				if c == 0 or c == nx or r == 0 or r == ny:
					edge = 0.62
				if (c == 0 or c == nx) and (r == 0 or r == ny):
					edge = 0.95
				var grime := _clamp01(0.22 + 0.48 * (1.0 - v) + 0.16 * rng.randf())
				var var_m := 0.34 + 0.30 * rng.randf()
				verts.append(Vector3(grid_x[k], grid_y[k],
					grid_z[k] + sign_z * depth * 0.5))
				var nrm := Vector3(0.0, 0.0, sign_z)
				# Lleuguer pendent de la panxa perquè la llum marqui el tauló.
				nrm.x = -0.22 * bend * cos((c / float(nx) - 0.5) * PI * 2.0)
				normals.append(nrm.normalized())
				colors.append(Color(edge, grime, var_m, 0.92))
		for r: int in ny:
			for c: int in nx:
				var off: int = int(base_idx[side])
				var a: int = off + r * cols + c
				var b: int = off + r * cols + c + 1
				var cc: int = off + (r + 1) * cols + c + 1
				var d: int = off + (r + 1) * cols + c
				if side == 0:
					indices.append_array(PackedInt32Array([a, b, cc, a, cc, d]))
				else:
					indices.append_array(PackedInt32Array([a, d, cc, a, cc, b]))
	# Cantells: connectem frontera frontal i posterior (doble sentit per seguretat).
	var edge_pairs: Array = []
	for c: int in cols:
		edge_pairs.append([0 * cols + c, 1 * cols + c])
		edge_pairs.append([ny * cols + c, ny * cols + c + 1])
	for r: int in rows:
		edge_pairs.append([r * cols, r * cols + 1])
		edge_pairs.append([r * cols + nx, (r + 1) * cols + nx])
	for pair in edge_pairs:
		var i0: int = pair[0]
		var i1: int = pair[1]
		if i1 >= rows * cols:
			i1 = rows * cols - 1
		var f0 := i0
		var f1 := i1
		var b0 := rows * cols + i0
		var b1 := rows * cols + i1
		var vi := verts.size()
		for src in [f0, f1, b1, b0]:
			verts.append(verts[src])
			normals.append((verts[src] - Vector3(0.0, height * 0.5, 0.0)).normalized())
			colors.append(Color(0.9, 0.7, 0.5, 0.85))
		indices.append_array(PackedInt32Array([vi, vi + 1, vi + 2, vi, vi + 2, vi + 3]))
		indices.append_array(PackedInt32Array([vi, vi + 2, vi + 1, vi, vi + 3, vi + 2]))
	return _make_mesh(verts, normals, colors, indices)


## Xapa ondulada real amb bonys i gruix, centrada a l'origen (pla XY, normal +Z).
static func corrugated_patch_mesh(width: float, height: float, ribs: int,
		seed: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var rows := maxi(9, ribs * 3)
	var cols := 3
	var phase := rng.randf_range(0.0, TAU)
	var amp := 0.013 * rng.randf_range(0.85, 1.15)
	var bow := rng.randf_range(0.008, 0.02)
	var thick := 0.009
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var gcols := cols + 1
	var grows := rows + 1
	var stride := gcols * grows
	for side in 2:
		for r: int in grows:
			var v := float(r) / float(rows)
			for c: int in gcols:
				var u := float(c) / float(cols)
				var x := (u - 0.5) * width
				var y := (v - 0.5) * height
				var ang := TAU * float(ribs) * v + phase
				var wave := amp * sin(ang) * (0.84 + 0.16 * sin(u * PI))
				var dent := 0.006 * sin(u * TAU * 1.3 + v * 3.1 + phase)
				var z := wave + dent + bow * sin(v * PI) * (1.0 - 0.4 * u)
				var dzdv := amp * cos(ang) * TAU * float(ribs) / height
				var nrm := Vector3(0.0, -dzdv, 1.0).normalized()
				var edge := 0.12
				if c == 0 or c == cols or r == 0 or r == rows:
					edge = 0.72
				var grime := _clamp01(0.28 + 0.42 * (1.0 - v) + 0.2 * rng.randf())
				var var_m := 0.3 + 0.36 * rng.randf()
				if side == 0:
					verts.append(Vector3(x, y, z))
					normals.append(nrm)
				else:
					verts.append(Vector3(x, y, z - thick))
					normals.append(-nrm)
				colors.append(Color(edge, grime, var_m, 0.9))
		var b: int = side * stride
		for r: int in rows:
			for c: int in cols:
				var a0: int = b + r * gcols + c
				var b0: int = a0 + 1
				var c0: int = a0 + gcols + 1
				var d0: int = a0 + gcols
				if side == 0:
					indices.append_array(PackedInt32Array([a0, b0, c0, a0, c0, d0]))
				else:
					indices.append_array(PackedInt32Array([a0, d0, c0, a0, c0, b0]))
	# Cantells amb gruix (doble sentit).
	for c: int in cols:
		_append_edge_quad(verts, normals, colors, indices, c, c + 1, stride)
		_append_edge_quad(verts, normals, colors, indices,
			rows * gcols + c, rows * gcols + c + 1, stride)
	for r: int in rows:
		_append_edge_quad(verts, normals, colors, indices,
			r * gcols, (r + 1) * gcols, stride)
		_append_edge_quad(verts, normals, colors, indices,
			r * gcols + cols, (r + 1) * gcols + cols, stride)
	return _make_mesh(verts, normals, colors, indices)


static func _append_edge_quad(verts: PackedVector3Array, normals: PackedVector3Array,
		colors: PackedColorArray, indices: PackedInt32Array,
		a: int, b: int, stride: int) -> void:
	var vi := verts.size()
	for src in [a, b, stride + b, stride + a]:
		verts.append(verts[src])
		normals.append(Vector3(0.0, 0.0, 1.0))
		colors.append(Color(0.8, 0.6, 0.4, 0.85))
	indices.append_array(PackedInt32Array([vi, vi + 1, vi + 2, vi, vi + 2, vi + 3]))
	indices.append_array(PackedInt32Array([vi, vi + 2, vi + 1, vi, vi + 3, vi + 2]))


## Afegeix color de v?rtex (R aresta, G brut?cia, B variaci?, A AO) a una
## malla primitiva de `MeshFactory` perqu? `hero_pbr.gdshader` no la tracti
## com una pe?a tota d'aresta desgastada (sense COLOR, el shader llegeix blanc).
static func vertex_colored(mesh: Mesh, edge: float, grime: float,
		variation: float = 0.5, ao: float = 0.93) -> ArrayMesh:
	if mesh == null or mesh.get_surface_count() == 0:
		return null
	var arrays: Array
	var prim := Mesh.PRIMITIVE_TRIANGLES
	if mesh is ArrayMesh:
		arrays = (mesh as ArrayMesh).surface_get_arrays(0)
		prim = (mesh as ArrayMesh).surface_get_primitive_type(0)
	else:
		arrays = mesh.get_mesh_arrays()
	if arrays.size() < Mesh.ARRAY_MAX:
		arrays.resize(Mesh.ARRAY_MAX)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colors := PackedColorArray()
	colors.resize(verts.size())
	for i in range(verts.size()):
		var p := verts[i]
		var e := clampf(edge + 0.08 * sin(p.x * 9.0 + p.z * 7.0 + p.y * 5.0), 0.0, 1.0)
		var g := clampf(grime + 0.16 * sin(p.y * 4.0 + p.x * 3.0), 0.0, 1.0)
		var v := clampf(variation + 0.22 * sin(p.x * 6.0 + p.y * 8.0 + p.z * 4.0), 0.0, 1.0)
		colors[i] = Color(e, g, v, ao)
	arrays[Mesh.ARRAY_COLOR] = colors
	if arrays[Mesh.ARRAY_TANGENT] == null:
		arrays[Mesh.ARRAY_TANGENT] = null
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(prim, arrays)
	return out

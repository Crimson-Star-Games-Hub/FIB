class_name ZfightGuard
extends RefCounted
## Guardià contra el **z-fighting** (cares coplanars de malles diferents que es
## trepitgen i fan parpellejar les textures).
##
## Norma del projecte: cap prop ni peça constructiva no pot tenir una cara
## visible en el mateix pla que una altra peça amb un material diferent. Si
## dos volums s'han de tocar (un tap d'acer sobre un cos de formigó, una vora
## sobre un paviment, una reixa dins d'un canal...), s'encasten uns mil·límetres
## o es deixen a cotes diferents (≥ 1 mm) perquè no coincideixin.
##
## `ZfightGuard.find_conflicts(node, opcions)` recorre les `MeshInstance3D`
## penjades de `node` i retorna una llista de conflictes entre triangles
## coplanars amb la mateixa normal (cares orientades cap al mateix costat).
## Opcions:
##   - `ignore_same_material` (defecte `true`): ignora solapaments entre
##     triangles que fan servir exactament el mateix material (p. ex. els
##     trams encavalcats d'una mateixa carretera).
##   - `exclude_names` (defecte `[]`): noms de nodes a saltar, amb tot el
##     seu subarbre.
##   - `max_conflicts` (defecte `50`): atura la cerca en arribar-hi.
##   - `plane_eps` (defecte `0.0006`): tolerància de pla.

const DEFAULT_PLANE_EPS := 0.0006
const OVERLAP_EPS := 0.0015


static func find_conflicts(root: Node, options: Dictionary = {}) -> Array:
	if root == null:
		return []
	var ignore_same_material := bool(options.get("ignore_same_material", true))
	var exclude_names: Array = options.get("exclude_names", []) as Array
	var max_conflicts := int(options.get("max_conflicts", 50))
	var plane_eps := float(options.get("plane_eps", DEFAULT_PLANE_EPS))
	var planes := {}
	_collect(root, planes, exclude_names, plane_eps)
	return _check_planes(planes, ignore_same_material, max_conflicts)


static func has_conflicts(root: Node, options: Dictionary = {}) -> bool:
	return not find_conflicts(root, options).is_empty()


# ============================================================================
#  Recollida de triangles axis-aligned
# ============================================================================

static func _collect(node: Node, planes: Dictionary, exclude_names: Array,
		plane_eps: float) -> void:
	if node == null:
		return
	if node is Node and exclude_names.has(String(node.name)):
		return
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null and mi.is_visible_in_tree() and mi.mesh.get_surface_count() > 0:
			_collect_mesh(mi, planes, plane_eps)
	for c in node.get_children():
		_collect(c, planes, exclude_names, plane_eps)


static func _collect_mesh(mi: MeshInstance3D, planes: Dictionary, plane_eps: float) -> void:
	var mesh := mi.mesh
	var xf := mi.global_transform
	for s in range(mesh.get_surface_count()):
		var mat: Material = null
		if mi.material_override != null:
			mat = mi.material_override
		else:
			mat = mi.get_surface_override_material(s)
			if mat == null:
				mat = mesh.surface_get_material(s)
		if GlassMaterial.is_transparent(mat):
			continue
		var arrays := mesh.surface_get_arrays(s)
		if arrays == null or arrays.size() < Mesh.ARRAY_MAX:
			continue
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		if verts.is_empty() or verts.size() < 3:
			continue
		var indices := PackedInt32Array()
		if arrays[Mesh.ARRAY_INDEX] != null:
			indices = arrays[Mesh.ARRAY_INDEX]
		var tri_count := (indices.size() / 3) if indices.size() > 0 else (verts.size() / 3)
		for t in range(tri_count):
			var ia: int = indices[t * 3] if indices.size() > 0 else t * 3
			var ib: int = indices[t * 3 + 1] if indices.size() > 0 else t * 3 + 1
			var ic: int = indices[t * 3 + 2] if indices.size() > 0 else t * 3 + 2
			var a := xf * verts[ia]
			var b := xf * verts[ib]
			var c := xf * verts[ic]
			var nrm := (b - a).cross(c - a)
			if nrm.length_squared() < 1e-12:
				continue
			nrm = nrm.normalized()
			var axis := 0
			if absf(nrm.y) > absf(nrm.x) and absf(nrm.y) >= absf(nrm.z):
				axis = 1
			elif absf(nrm.z) > absf(nrm.x) and absf(nrm.z) > absf(nrm.y):
				axis = 2
			var normal_comp := nrm[axis]
			if absf(normal_comp) < 0.9995:
				continue
			var sign := 1 if normal_comp > 0.0 else -1
			var coord: float = a[axis]
			if absf(b[axis] - coord) > 0.002 or absf(c[axis] - coord) > 0.002:
				continue
			var key := "%d_%d_%d" % [axis, sign, int(round(coord / plane_eps))]
			var u_axis := 1 if axis == 0 else 0
			var v_axis := 2 if axis != 2 else 1
			var p0 := Vector2(a[u_axis], a[v_axis])
			var p1 := Vector2(b[u_axis], b[v_axis])
			var p2 := Vector2(c[u_axis], c[v_axis])
			var minu := minf(p0.x, minf(p1.x, p2.x))
			var maxu := maxf(p0.x, maxf(p1.x, p2.x))
			var minv := minf(p0.y, minf(p1.y, p2.y))
			var maxv := maxf(p0.y, maxf(p1.y, p2.y))
			if not planes.has(key):
				planes[key] = []
			planes[key].append([
				p0, p1, p2, minu, maxu, minv, maxv, coord, axis, sign,
				mat, mi,
			])


# ============================================================================
#  Detecció de solapaments al mateix pla
# ============================================================================

static func _check_planes(planes: Dictionary, ignore_same_material: bool,
		max_conflicts: int) -> Array:
	var conflicts: Array = []
	for key in planes:
		var tris: Array = planes[key]
		var n := tris.size()
		if n < 2:
			continue
		tris.sort_custom(func(p, q): return float(p[3]) < float(q[3]))
		for i in range(n):
			var a: Array = tris[i]
			for j in range(i + 1, n):
				var b: Array = tris[j]
				if float(b[3]) >= float(a[4]) - OVERLAP_EPS:
					break
				if float(b[6]) <= float(a[5]) + OVERLAP_EPS \
						or float(b[5]) >= float(a[6]) - OVERLAP_EPS:
					continue
				# Dos triangles del mateix costat del pla han de ser coplanars
				# de debò (la clau els agrupa amb ±plane_eps).
				if absf(float(a[7]) - float(b[7])) > DEFAULT_PLANE_EPS * 1.5:
					continue
				if ignore_same_material and a[10] == b[10]:
					continue
				var ov := _tri_overlap(a, b)
				if ov.x > OVERLAP_EPS:
					var mi_a := a[11] as MeshInstance3D
					var mi_b := b[11] as MeshInstance3D
					conflicts.append({
						"axis": int(a[8]),
						"plane": float(a[7]),
						"overlap": ov.x,
						"a": String(mi_a.get_path()) if mi_a.is_inside_tree() else String(mi_a.name),
						"b": String(mi_b.get_path()) if mi_b.is_inside_tree() else String(mi_b.name),
						"pos": _sample_point(a, b, int(a[8])),
						"materials": [_mat_name(a[10]), _mat_name(b[10])],
					})
					if conflicts.size() >= max_conflicts:
						return conflicts
	return conflicts


static func _mat_name(mat: Variant) -> String:
	return (mat as Material).resource_name if mat is Material else ""


static func _tri_overlap(a: Array, b: Array) -> Vector2:
	var axes: Array = []
	for tri in [a, b]:
		for k in range(3):
			var e: Vector2 = tri[(k + 1) % 3] - tri[k]
			var nrm := Vector2(-e.y, e.x)
			if nrm.length_squared() > 1e-12:
				axes.append(nrm.normalized())
	var min_ov := 1e9
	for ax in axes:
		var a0: Vector2 = a[0]
		var a1: Vector2 = a[1]
		var a2: Vector2 = a[2]
		var b0: Vector2 = b[0]
		var b1: Vector2 = b[1]
		var b2: Vector2 = b[2]
		var amin: float = minf(a0.dot(ax), minf(a1.dot(ax), a2.dot(ax)))
		var amax: float = maxf(a0.dot(ax), maxf(a1.dot(ax), a2.dot(ax)))
		var bmin: float = minf(b0.dot(ax), minf(b1.dot(ax), b2.dot(ax)))
		var bmax: float = maxf(b0.dot(ax), maxf(b1.dot(ax), b2.dot(ax)))
		var ov: float = minf(amax, bmax) - maxf(amin, bmin)
		if ov <= 0.0:
			return Vector2.ZERO
		min_ov = minf(min_ov, ov)
	return Vector2(min_ov, 0.0)


static func _sample_point(a: Array, b: Array, axis: int) -> Vector3:
	var cu := 0.0
	var cv := 0.0
	for p in [a[0], a[1], a[2], b[0], b[1], b[2]]:
		cu += p.x
		cv += p.y
	cu /= 6.0
	cv /= 6.0
	var coord: float = float(a[7])
	if axis == 0:
		return Vector3(coord, cu, cv)
	if axis == 1:
		return Vector3(cu, coord, cv)
	return Vector3(cu, cv, coord)

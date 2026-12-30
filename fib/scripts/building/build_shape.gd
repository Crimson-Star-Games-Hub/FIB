class_name BuildShape
extends RefCounted
## Forma real d'una peça del catàleg: volum, triangles (per saber on toca un
## raig) i cel·les ocupades (per saber si dues peces es trepitgen). Es calcula
## una sola vegada per peça: el volum de seguida, i els triangles i les cel·les
## quan algú els demana, perquè són lents.
##
## Les cel·les són una quadrícula fina sobre la superfície del model, i no la
## seva capsa: així una cadira entra sota la taula i un coixí es pot posar al
## llit encara que el capçal sigui més alt.

## Costat de cada cel·la (m).
const CELL := 0.07
## Una peça més prima que això (catifes, papers) no fa nosa ni aguanta res.
const FLAT_HEIGHT := 0.06
## Trossos màxims en què es parteix el costat d'un triangle gran.
const MAX_SPLIT := 160
## Proporció de cel·les trepitjades a partir de la qual dues peces xoquen.
const OVERLAP_RATIO := 0.015
const OVERLAP_MIN_CELLS := 3

static var _cache: Dictionary = {}

var aabb := AABB()
## Triangles del model en coordenades de la peça.
var faces: PackedVector3Array:
	get:
		if faces.is_empty():
			for source in _sources:
				faces.append_array((source[1] as Transform3D) * (source[0] as Mesh).get_faces())
		return faces
## Centre de cada cel·la ocupada i les mateixes cel·les com a claus.
var cells: PackedVector3Array:
	get:
		if cells.is_empty() and not is_empty():
			_fill_cells()
		return cells
var _grid: Dictionary = {}
var _mesh: TriangleMesh
## Malles del model pendents de llegir: [Mesh, Transform3D].
var _sources: Array = []


## Forma d'una peça del catàleg. Construeix el model un moment per llegir-lo.
static func of(id: StringName) -> BuildShape:
	if _cache.has(id):
		return _cache[id]
	var holder := Node3D.new()
	var shape := BuildShape.new()
	if BuildCatalog.spawn(id, holder) != null:
		shape.read(holder)
	holder.free()
	_cache[id] = shape
	return shape


func is_flat() -> bool:
	return aabb.size.y < FLAT_HEIGHT


func is_empty() -> bool:
	return _sources.is_empty()


## Llegeix totes les malles de `root` (en coordenades de `root`).
func read(root: Node) -> void:
	_sources.clear()
	for child in root.get_children():
		_collect(child, Transform3D.IDENTITY)
	for i in range(_sources.size()):
		var box: AABB = (_sources[i][1] as Transform3D) * (_sources[i][0] as Mesh).get_aabb()
		aabb = box if i == 0 else aabb.merge(box)


func _collect(node: Node, parent_xform: Transform3D) -> void:
	var xform := parent_xform
	if node is Node3D:
		xform = parent_xform * (node as Node3D).transform
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		_sources.append([(node as MeshInstance3D).mesh, xform])
	for child in node.get_children():
		_collect(child, xform)


## Marca les cel·les per on passa cada triangle. Els triangles més petits que
## mitja cel·la, que són gairebé tots, només en marquen una.
func _fill_cells() -> void:
	_grid.clear()
	var to_cells := Transform3D(Basis.from_scale(Vector3.ONE / CELL), -aabb.position / CELL)
	var points := to_cells * faces
	for i in range(0, points.size() - 2, 3):
		var a := points[i]
		var ab := points[i + 1] - a
		var ac := points[i + 2] - a
		var longest := maxf(ab.length_squared(), maxf(ac.length_squared(), (ab - ac).length_squared()))
		if longest < 0.25:
			_grid[Vector3i(a.floor())] = true
			continue
		var n := clampi(ceili(sqrt(longest) * 1.1), 1, MAX_SPLIT)
		var du := ab / n
		var dv := ac / n
		for u in range(n + 1):
			var p := a + du * u
			for v in range(n + 1 - u):
				_grid[Vector3i(p.floor())] = true
				p += dv
	var centers := PackedVector3Array()
	for key in _grid:
		centers.append(aabb.position + (Vector3(key) + Vector3.ONE * 0.5) * CELL)
	cells = centers


func _key(p: Vector3) -> Vector3i:
	return Vector3i(((p - aabb.position) / CELL).floor())


## Primer punt on el raig (en coordenades de la peça) toca el model:
## {"position", "normal", "distance"}, o {} si no el toca.
func ray(origin: Vector3, direction: Vector3) -> Dictionary:
	if is_empty() or aabb.grow(0.01).intersects_ray(origin, direction) == null:
		return {}
	if _mesh == null:
		_mesh = TriangleMesh.new()
		_mesh.create_from_faces(faces)
	var hit := _mesh.intersect_ray(origin, direction)
	if hit.is_empty():
		return {}
	var normal: Vector3 = hit["normal"]
	if normal.dot(direction) > 0.0:
		normal = -normal
	return {
		"position": hit["position"], "normal": normal,
		"distance": origin.distance_to(hit["position"]),
	}


## Cert si aquesta peça, posada a `mine`, xoca amb `other` posada a `theirs`.
func overlaps(mine: Transform3D, other: BuildShape, theirs: Transform3D) -> bool:
	if is_empty() or other.is_empty() or is_flat() or other.is_flat():
		return false
	var to_other := theirs.affine_inverse() * mine
	if not (to_other * aabb).intersects(other.aabb):
		return false
	# Es recorre la peça amb menys cel·les: el resultat és el mateix.
	if cells.size() > other.cells.size():
		return other._hits(to_other.affine_inverse(), self)
	return _hits(to_other, other)


func _hits(to_other: Transform3D, other: BuildShape) -> bool:
	var limit := maxi(OVERLAP_MIN_CELLS, ceili(cells.size() * OVERLAP_RATIO))
	var count := 0
	for center in cells:
		if other._grid.has(other._key(to_other * center)):
			count += 1
			if count >= limit:
				return true
	return false


## Cert si la peça ocupa algun punt de la capsa `box` (en coordenades del món
## on és `mine`).
func touches_box(mine: Transform3D, box: AABB) -> bool:
	if is_empty() or not (mine * aabb).intersects(box):
		return false
	for center in cells:
		if box.has_point(mine * center):
			return true
	return false

class_name StaticOccluder
extends RefCounted
## Oclusors automàtics a partir de les parets i forjats d'un món.
##
## El motor no sap que una paret tapa el que hi ha al darrere si no té un
## `OccluderInstance3D`. Aquest mòdul reuneix les caixes opaques grans que
## `StaticBatcher` està a punt de fusionar i en fa un sol oclusor. Només
## s'accepten `BoxMesh` sense girs de shader ni forats: una paret amb porta
## es construeix amb diverses caixes, i l'obertura queda lliure.

const NODE_NAME := "OclusorsEstatics"
## Una caixa tapa prou si almenys dues dimensions arriben a aquesta mida.
const MIN_FACE_EDGE := 2.0
## L'oclusor es fa una mica més petit que la paret perquè mai no amagui
## motllures, quadres o portes que hi estan enganxats.
const INSET := 0.04
## Als exteriors grans (El Raso) els edificis són GLB i l'oclusor només tindria
## terra i voreres: costa CPU i no amaga res, i per això no es crea.
const MAX_WORLD_EXTENT := 160.0
const BOX_INDICES: Array[int] = [
	0, 1, 3, 0, 3, 2, 4, 6, 7, 4, 7, 5, 0, 4, 5, 0, 5, 1,
	2, 3, 7, 2, 7, 6, 0, 2, 6, 0, 6, 4, 1, 5, 7, 1, 7, 3,
]


## Cert si la peça és una caixa prou gran per tapar habitacions senceres.
static func is_occluder(mi: MeshInstance3D) -> bool:
	var size := solid_box_size(mi)
	if size == Vector3.ZERO:
		return false
	size *= mi.global_transform.basis.get_scale().abs()
	var wide := 0
	for axis in 3:
		if size[axis] >= MIN_FACE_EDGE:
			wide += 1
	return wide >= 2


## Mida de la caixa massissa (`BoxMesh` o `MeshFactory.beveled_box`), o zero si
## la malla no és una caixa i podria tenir forats.
static func solid_box_size(mi: MeshInstance3D) -> Vector3:
	if mi == null or mi.mesh == null:
		return Vector3.ZERO
	if mi.mesh is BoxMesh:
		return (mi.mesh as BoxMesh).size
	return mi.mesh.get_meta(MeshFactory.SOLID_BOX_META, Vector3.ZERO)


## Crea un sol oclusor amb totes les caixes de `pieces` (en espai de `root`).
static func build(root: Node3D, pieces: Array[MeshInstance3D]) -> OccluderInstance3D:
	if root == null or pieces.is_empty():
		return null
	var to_root := root.global_transform.affine_inverse()
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	for mi in pieces:
		var xform := to_root * mi.global_transform
		var scale := xform.basis.get_scale().abs()
		var half := solid_box_size(mi) * 0.5
		for axis in 3:
			# Les parets primes conserven un pla central encara que l'encongiment
			# sigui més gran que el seu gruix.
			half[axis] = maxf(half[axis] - INSET / maxf(scale[axis], 0.001), 0.0)
		var first := vertices.size()
		for corner in 8:
			vertices.append(xform * Vector3(
				half.x if corner & 1 else -half.x,
				half.y if corner & 2 else -half.y,
				half.z if corner & 4 else -half.z))
		for index in BOX_INDICES:
			indices.append(first + index)
	var bounds := AABB(vertices[0], Vector3.ZERO)
	for vertex in vertices:
		bounds = bounds.expand(vertex)
	if maxf(bounds.size.x, bounds.size.z) > MAX_WORLD_EXTENT:
		return null
	var shape := ArrayOccluder3D.new()
	shape.set_arrays(vertices, indices)
	var out := OccluderInstance3D.new()
	out.name = NODE_NAME
	out.occluder = shape
	root.add_child(out)
	return out

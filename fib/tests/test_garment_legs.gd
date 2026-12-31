@tool
extends McpTestSuite
## Els pantalons no s'han d'esparracar en separar les cames: dos vèrtexs units
## per una aresta no poden seguir cadascun una cama diferent (vegeu
## `characters_source/cloth/join_weights.py`).

const GARMENTS := "res://assets/models/characters/garments"
const MAX_JUMP := 0.55         ## Salt de pes entre cames dins d'una sola aresta.


func suite_name() -> String:
	return "garment_legs"


func test_trousers_do_not_tear_between_the_legs() -> void:
	var checked := 0
	for gender: String in ["male", "female"]:
		for file in DirAccess.get_files_at("%s/%s" % [GARMENTS, gender]):
			if not file.ends_with(".glb.import") or not file.begins_with("bottom_"):
				continue
			var path := "%s/%s/%s" % [GARMENTS, gender, file.trim_suffix(".import")]
			var root: Node = (load(path) as PackedScene).instantiate()
			for node in root.find_children("*", "MeshInstance3D", true, false):
				var jump := _worst_jump(node as MeshInstance3D)
				assert_true(jump <= MAX_JUMP, "%s: la tela s'estripa entre les cames (%.2f)" % [path, jump])
				checked += 1
			root.free()
	assert_true(checked >= 24, "S'han de revisar tots els pantalons (%d)" % checked)


func _worst_jump(piece: MeshInstance3D) -> float:
	var left := _bind(piece, "thigh_l")
	var right := _bind(piece, "thigh_r")
	assert_true(left >= 0 and right >= 0, "%s: falten les cuixes a l'skin" % piece.name)
	var worst := 0.0
	for surface in piece.mesh.get_surface_count():
		var data := piece.mesh.surface_get_arrays(surface)
		var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
		var count: int = (data[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		var width := bones.size() / count
		var side := PackedFloat32Array()
		side.resize(count)
		for i in bones.size():
			if bones[i] == left:
				side[i / width] += weights[i]
			elif bones[i] == right:
				side[i / width] -= weights[i]
		var tris: PackedInt32Array = data[Mesh.ARRAY_INDEX]
		for t in range(0, tris.size(), 3):
			for k in 3:
				worst = maxf(worst, absf(side[tris[t + k]] - side[tris[t + (k + 1) % 3]]))
	return worst


## Índex de l'os dins de l'skin, que és el que porten els vèrtexs.
func _bind(piece: MeshInstance3D, bone: String) -> int:
	var skeleton := piece.get_node_or_null(piece.skeleton) as Skeleton3D
	for i in piece.skin.get_bind_count():
		var found := String(piece.skin.get_bind_name(i))
		if found.is_empty() and skeleton != null:
			found = skeleton.get_bone_name(piece.skin.get_bind_bone(i))
		if found == bone:
			return i
	return -1

@tool
extends McpTestSuite
## Els pantalons no s'han d'esparracar en separar les cames: dos vèrtexs units
## per una aresta no poden seguir cadascun una cama diferent (vegeu
## `characters_source/cloth/join_weights.py`).

const GARMENTS := "res://assets/models/characters/garments"
const MAX_JUMP := 0.55         ## Salt de pes entre cames dins d'una sola aresta.

const LONG_PIECES: Array[String] = ["top_doctor_coat", "top_coat_worn", "top_trench", "bottom_skirt"]
## Un faldó tanca l'espai entre les cames i les seves arestes llargues s'hi han d'estirar:
## només s'estripa si el salt és dins d'una aresta més curta que això (m).
const SHORT_EDGE := 0.04
const MIN_LEG := 0.90          ## Part del pes que ha de dur la cama a mitja cuixa.


func suite_name() -> String:
	return "garment_legs"


func test_trousers_do_not_tear_between_the_legs() -> void:
	var checked := 0
	for gender: String in ["male", "female"]:
		for file in DirAccess.get_files_at("%s/%s" % [GARMENTS, gender]):
			if not file.ends_with(".glb.import") or not file.begins_with("bottom_") \
					or file.get_slice(".", 0) in LONG_PIECES:
				continue
			var path := "%s/%s/%s" % [GARMENTS, gender, file.trim_suffix(".import")]
			var root: Node = (load(path) as PackedScene).instantiate()
			for node in root.find_children("*", "MeshInstance3D", true, false):
				var jump := _worst_jump(node as MeshInstance3D)
				assert_true(jump <= MAX_JUMP, "%s: la tela s'estripa entre les cames (%.2f)" % [path, jump])
				checked += 1
			root.free()
	assert_true(checked >= 22, "S'han de revisar tots els pantalons (%d)" % checked)


func test_long_coats_and_skirts_follow_the_legs() -> void:
	for gender: String in ["male", "female"]:
		for key in LONG_PIECES:
			var path := "%s/%s/%s.glb" % [GARMENTS, gender, key]
			var root: Node = (load(path) as PackedScene).instantiate()
			var skeleton := root.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
			var hip := skeleton.get_bone_global_rest(skeleton.find_bone("thigh_l")).origin.y
			var knee := skeleton.get_bone_global_rest(skeleton.find_bone("calf_l")).origin.y
			for node in root.find_children("*", "MeshInstance3D", true, false):
				var piece := node as MeshInstance3D
				assert_true(_worst_jump(piece, true) <= MAX_JUMP, "%s: la tela s'estripa entre les cames" % path)
				var share := _leg_share(piece, lerpf(hip, knee, 0.4), lerpf(hip, knee, 0.6))
				assert_true(share >= MIN_LEG, "%s: el faldó no segueix les cames (%.2f)" % [path, share])
			root.free()


## Pes mínim de les cames en els vèrtexs entre dues alçades, sense les mànigues.
func _leg_share(piece: MeshInstance3D, low_end: float, high_end: float) -> float:
	var legs: Array[int] = []
	for bone in ["thigh_l", "thigh_r", "calf_l", "calf_r"]:
		legs.append(_bind(piece, bone))
	var hands: Array[int] = []
	for bone in ["lowerarm_l", "lowerarm_r", "hand_l", "hand_r"]:
		hands.append(_bind(piece, bone))
	var least := 1.0
	for surface in piece.mesh.get_surface_count():
		var data := piece.mesh.surface_get_arrays(surface)
		var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
		var width := bones.size() / points.size()
		for i in points.size():
			if points[i].y < minf(low_end, high_end) or points[i].y > maxf(low_end, high_end):
				continue
			var leg := 0.0
			var sleeve := 0.0
			for k in range(i * width, (i + 1) * width):
				if bones[k] in legs:
					leg += weights[k]
				elif bones[k] in hands:
					sleeve += weights[k]
			if sleeve < 0.05:
				least = minf(least, leg)
	return least


## Amb `loose` (faldons), compta la cama sencera i només les arestes curtes.
func _worst_jump(piece: MeshInstance3D, loose := false) -> float:
	var left := _bind(piece, "thigh_l")
	var right := _bind(piece, "thigh_r")
	assert_true(left >= 0 and right >= 0, "%s: falten les cuixes a l'skin" % piece.name)
	var lefts: Array[int] = [left]
	var rights: Array[int] = [right]
	if loose:
		lefts.append(_bind(piece, "calf_l"))
		rights.append(_bind(piece, "calf_r"))
	var worst := 0.0
	for surface in piece.mesh.get_surface_count():
		var data := piece.mesh.surface_get_arrays(surface)
		var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
		var points: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var count := points.size()
		var width := bones.size() / count
		var side := PackedFloat32Array()
		side.resize(count)
		for i in bones.size():
			if bones[i] in lefts:
				side[i / width] += weights[i]
			elif bones[i] in rights:
				side[i / width] -= weights[i]
		var tris: PackedInt32Array = data[Mesh.ARRAY_INDEX]
		for t in range(0, tris.size(), 3):
			for k in 3:
				var a := tris[t + k]
				var b := tris[t + (k + 1) % 3]
				if not loose or points[a].distance_to(points[b]) < SHORT_EDGE:
					worst = maxf(worst, absf(side[a] - side[b]))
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

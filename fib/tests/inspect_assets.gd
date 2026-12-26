extends SceneTree
## Eina d'inspecció (no és un test): recorre tots els models 3D importables
## de assets/Production i imprimeix les dimensions (AABB) de cada un, per poder
## escalar-los i posar-los a terra correctament en integrar-los a la mansió.
## Ús: godot --headless --path . --script res://tests/inspect_assets.gd > assets_aabb.txt

const EXTENSIONS: Array[String] = ["fbx", "glb", "gltf", "obj"]
const ROOT := "res://assets/Production"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var paths: Array[String] = []
	_collect(ROOT, paths)
	paths.sort()
	var n_ok := 0
	var n_fail := 0
	for p in paths:
		var info := _inspect(p)
		if info.is_empty():
			n_fail += 1
			continue
		n_ok += 1
		# format: tipus | path | sx | sy | sz | cx | cy | cz | n_meshes
		print("%s\t%s\t%.4f\t%.4f\t%.4f\t%.4f\t%.4f\t%.4f\t%d" % [
			info.type, p, info.size.x, info.size.y, info.size.z,
			info.center.x, info.center.y, info.center.z, info.meshes,
		])
	print("")
	print("=== OK %d · FALLA %d · TOTAL %d ===" % [n_ok, n_fail, paths.size()])
	quit(0)


func _collect(dir: String, out: Array[String]) -> void:
	var d := DirAccess.open(dir)
	if d == null:
		return
	d.list_dir_begin()
	var name := d.get_next()
	while not name.is_empty():
		var full := dir.path_join(name)
		if d.current_is_dir():
			_collect(full, out)
		else:
			var ext := full.get_extension().to_lower()
			if ext in EXTENSIONS:
				out.append(full)
		name = d.get_next()


## Retorna un Dictionary {type:String, size:Vector3, center:Vector3, meshes:int} o {} si falla.
func _inspect(path: String) -> Dictionary:
	var res: Resource = load(path)
	if res == null:
		return {}
	if res is PackedScene:
		var scene: PackedScene = res
		var node: Node = scene.instantiate()
		if node == null:
			return {}
		var boxes: Array[AABB] = []
		var mesh_count := _collect_aabbs(node, Transform3D(), boxes)
		node.queue_free()
		if boxes.is_empty():
			return {}
		var m := _merge(boxes)
		return {"type": "scene", "size": m.size, "center": m.get_center(), "meshes": mesh_count}
	if res is Mesh:
		var mesh: Mesh = res
		var aabb := mesh.get_aabb()
		return {"type": "mesh", "size": aabb.size, "center": aabb.get_center(), "meshes": 1}
	return {}


func _merge(boxes: Array[AABB]) -> AABB:
	var merged: AABB = boxes[0]
	for i in range(1, boxes.size()):
		merged = merged.merge(boxes[i])
	return merged


func _collect_aabbs(node: Node, parent_xform: Transform3D, out: Array[AABB]) -> int:
	var count := 0
	if node is Node3D:
		var xform := parent_xform * (node as Node3D).transform
		if node is MeshInstance3D:
			var mi := node as MeshInstance3D
			if mi.mesh != null:
				count += 1
				out.append(_transformed_aabb(mi.mesh.get_aabb(), xform))
		for c in node.get_children():
			count += _collect_aabbs(c, xform, out)
	return count


func _transformed_aabb(aabb: AABB, xform: Transform3D) -> AABB:
	var out := AABB()
	for x in [aabb.position.x, aabb.end.x]:
		for y in [aabb.position.y, aabb.end.y]:
			for z in [aabb.position.z, aabb.end.z]:
				out = out.expand(xform * Vector3(x, y, z))
	return out

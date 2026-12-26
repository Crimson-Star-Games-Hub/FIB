extends SceneTree
## Auditoria de rendiment dels kits de Blender de les catacumbes i les fàbriques.
## Ús: godot --headless --path . --script res://tests/audit_kit_performance.gd
## Imprimeix triangles, superfícies i materials per asset, totals i els cinc
## assets més pesats de cada kit (sense entrar en el joc ni en el render).


func _initialize() -> void:
	_report_kit("CATACUMBES", CatacumbesAssets.MODELS, CatacumbesAssets.ROOT)
	_report_kit("FACTORIES", FactoryAssets.MODELS, FactoryAssets.ROOT)
	quit(0)


func _report_kit(label: String, models: Dictionary, _root: String) -> void:
	var rows: Array = []
	var total_tris := 0
	var total_surf := 0
	for alias in models.keys():
		var path := CatacumbesAssets.ROOT if label == "CATACUMBES" else FactoryAssets.ROOT
		path += String(models[alias]) + ".glb"
		var s := _stats(load(path) as PackedScene)
		rows.append([String(alias), int(s.tris), int(s.surfaces), int(s.materials)])
		total_tris += int(s.tris)
		total_surf += int(s.surfaces)
	for r in rows:
		print("%s %-20s tris=%5d surfaces=%2d materials=%2d" % [label, r[0], r[1], r[2], r[3]])
	rows.sort_custom(func(a, b): return int(a[1]) > int(b[1]))
	print("=== %s: %d assets | %d tris | %d superfícies ===" % [label, rows.size(), total_tris, total_surf])
	var top := PackedStringArray()
	for i in range(mini(5, rows.size())):
		top.append("%s=%d" % [rows[i][0], rows[i][1]])
	print("=== %s top 5 tris: %s ===" % [label, ", ".join(top)])


func _stats(ps: PackedScene) -> Dictionary:
	var inst := ps.instantiate()
	var out := {"tris": 0, "surfaces": 0, "materials": 0}
	_walk(inst, out)
	inst.free()
	return out


func _walk(node: Node, out: Dictionary) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		var mesh := (node as MeshInstance3D).mesh
		out.surfaces += mesh.get_surface_count()
		for i in range(mesh.get_surface_count()):
			var mat := mesh.surface_get_material(i)
			if mat != null:
				out.materials += 1
			var arr := mesh.surface_get_arrays(i)
			var idx = arr[Mesh.ARRAY_INDEX]
			if idx != null and (idx as PackedInt32Array).size() > 0:
				out.tris += (idx as PackedInt32Array).size() / 3
			else:
				var v = arr[Mesh.ARRAY_VERTEX]
				if v != null:
					out.tris += (v as PackedVector3Array).size() / 3
	for c in node.get_children():
		_walk(c, out)

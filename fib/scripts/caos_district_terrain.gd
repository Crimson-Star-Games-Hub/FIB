extends RefCounted
## **Terreny pla compartit de Ciudad Caos**: malla per cel·les amb dues
## superfícies PBR (una per als carrers/places i una altra per als solars) i
## una col·lisió en caixa. El fan servir El Arrabal, El Casco Viejo i el
## sòl de l'arena d'El Coso.
##
## `cfg`:
##   - `half_x`, `z0`, `z1`, `grid_step`
##   - `uv_a`, `uv_b`: escala UV de cada superfície (Vector3)
##   - `surface_a`, `surface_b`: diccionari {id, tint, roughness?} per a
##     `PbrMaterialLibrary`; `id` ha d'existir a la biblioteca.
##   - `rects`: llista de [x0, z0, x1, z1] on s'aplica la superfície A; la
##     resta fa servir la superfície B.
##   - `node_name`, `collision_name`

const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")


static func build(parent: Node3D, cfg: Dictionary) -> void:
	var half_x := float(cfg.get("half_x", 56.0))
	var z0 := float(cfg.get("z0", -68.0))
	var z1 := float(cfg.get("z1", 60.0))
	var step := float(cfg.get("grid_step", 2.0))
	var rects: Array = cfg.get("rects", [])
	var mat_a := _make_surface(cfg.get("surface_a", {}), cfg.get("uv_a", Vector3.ONE * 0.22))
	var mat_b := _make_surface(cfg.get("surface_b", {}), cfg.get("uv_b", Vector3.ONE * 0.2))
	var cols := int(roundi((half_x * 2.0) / step))
	var rows := int(roundi((z1 - z0) / step))
	var st_a := SurfaceTool.new()
	st_a.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_b := SurfaceTool.new()
	st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	var has_a := false
	var has_b := false
	for iz in range(rows):
		var za := z0 + float(iz) * step
		var zb := za + step
		for ix in range(cols):
			var xa := -half_x + float(ix) * step
			var xb := xa + step
			var cx := (xa + xb) * 0.5
			var cz := (za + zb) * 0.5
			if _in_rects(cx, cz, rects):
				_add_quad(st_a, Vector3(xa, 0.0, za), Vector3(xb, 0.0, za),
					Vector3(xb, 0.0, zb), Vector3(xa, 0.0, zb))
				has_a = true
			else:
				_add_quad(st_b, Vector3(xa, 0.0, za), Vector3(xb, 0.0, za),
					Vector3(xb, 0.0, zb), Vector3(xa, 0.0, zb))
				has_b = true
	var mesh := ArrayMesh.new()
	if has_a:
		st_a.generate_tangents()
		st_a.commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, mat_a)
	if has_b:
		st_b.generate_tangents()
		st_b.commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, mat_b)
	var mi := MeshInstance3D.new()
	mi.name = String(cfg.get("node_name", "Terreny"))
	mi.mesh = mesh
	parent.add_child(mi)

	var body := StaticBody3D.new()
	body.name = String(cfg.get("collision_name", "ColisioTerreny"))
	body.position = Vector3(0.0, -0.1, (z0 + z1) * 0.5)
	parent.add_child(body)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(half_x * 2.0, 0.2, z1 - z0)
	shape.shape = box
	body.add_child(shape)


static func _make_surface(spec: Dictionary, uv_scale: Vector3) -> StandardMaterial3D:
	var mat := PBR_LIBRARY.make(StringName(String(spec.get("id", "concrete"))))
	if spec.has("tint"):
		mat.albedo_color = spec["tint"] as Color
	if spec.has("roughness"):
		mat.roughness = float(spec["roughness"])
	mat.uv1_scale = uv_scale
	return mat


static func _in_rects(x: float, z: float, rects: Array) -> bool:
	for r in rects:
		if x >= float(r[0]) and x <= float(r[2]) and z >= float(r[1]) and z <= float(r[3]):
			return true
	return false


static func _add_quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for p in [a, b, c, a, c, d]:
		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(p.x, p.z) * 0.5)
		st.add_vertex(p)

extends RefCounted
## **Terreny pla compartit de Ciudad Caos**: malla per cel·les amb dues
## capes PBR barrejades (una per als carrers/places i una altra per als solars) i
## una col·lisió en caixa. El fan servir El Arrabal, El Casco Viejo i el
## sòl de l'arena d'El Coso.
##
## `cfg`:
##   - `half_x`, `z0`, `z1`, `grid_step`
##   - `layer_a`, `layer_b`: capes de `GroundMaterial`
##   - `options`: paràmetres extra de `ground_blend.gdshader` (`joint_size`...)
##   - `rects`: llista de [x0, z0, x1, z1] on s'aplica la capa A; la
##     resta fa servir la capa B.
##   - `node_name`, `collision_name`


static func build(parent: Node3D, cfg: Dictionary) -> void:
	var half_x := float(cfg.get("half_x", 56.0))
	var z0 := float(cfg.get("z0", -68.0))
	var z1 := float(cfg.get("z1", 60.0))
	var step := float(cfg.get("grid_step", 2.0))
	var rects: Array = cfg.get("rects", [])
	var cols := int(roundi((half_x * 2.0) / step))
	var rows := int(roundi((z1 - z0) / step))
	# Una sola superfície: el color de vèrtex diu quina capa hi pesa i el shader
	# en trenca la vora.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for iz in range(rows):
		var za := z0 + float(iz) * step
		var zb := za + step
		for ix in range(cols):
			var xa := -half_x + float(ix) * step
			var xb := xa + step
			for p in [Vector2(xa, za), Vector2(xb, za), Vector2(xb, zb),
					Vector2(xa, za), Vector2(xb, zb), Vector2(xa, zb)]:
				st.set_normal(Vector3.UP)
				st.set_color(Color(1.0 if _in_rects(p.x, p.y, rects) else 0.0, 0.0, 0.0))
				st.add_vertex(Vector3(p.x, 0.0, p.y))
	var mesh := st.commit()
	mesh.surface_set_material(0, GroundMaterial.make(
		cfg.get("layer_a", {}), cfg.get("layer_b", {}), cfg.get("options", {})))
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


static func _in_rects(x: float, z: float, rects: Array) -> bool:
	for r in rects:
		if x >= float(r[0]) and x <= float(r[2]) and z >= float(r[1]) and z <= float(r[3]):
			return true
	return false

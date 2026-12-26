extends RefCounted
## Col·loca un arbre, arbust o matoll dels packs de natura del projecte.
##
## Els models ja existeixen a `assets/Production/retro_nature_pack` i
## `assets/Production/Forest Model Pack`, i `prop_dresser.gd` ja els fa servir a
## l'exterior de la mansió. Aquest mòdul n'extreu la part comuna (carregar el
## model, posar-lo a terra pel punt més baix del seu AABB, aplicar-hi cares a
## dues bandes, tenyir-lo i, si cal, una col·lisió de tronc) perquè qualsevol
## escena nova pugui plantar vegetació sense duplicar codi.

## Caché de materials tenyits: totes les instàncies del mateix model comparteixen
## el mateix material, de manera que el fusionador encara les pot agrupar.
static var _material_cache: Dictionary = {}


static func spawn(parent: Node, path: String, pos: Vector3, scale := 1.0,
		yaw_deg := 0.0, collide := false, tint := Color.WHITE) -> Node3D:
	var res: Resource = load(path)
	if res == null:
		return null
	var node: Node3D
	if res is PackedScene:
		node = (res as PackedScene).instantiate()
	elif res is Mesh:
		var mi := MeshInstance3D.new()
		mi.mesh = res as Mesh
		node = mi
	else:
		return null
	if node == null:
		return null
	var authored := _subtree_aabb(node)
	_apply_materials(node, tint)
	parent.add_child(node)
	node.scale = Vector3.ONE * scale
	node.rotation_degrees.y = yaw_deg
	node.position = Vector3(pos.x, pos.y - authored.position.y * scale, pos.z)
	# Fase D: les copes reben vent suau per codi des d'`AmbientLife`.
	node.add_to_group("wind_sway")
	if collide:
		var body := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		var cylinder := CylinderShape3D.new()
		cylinder.radius = 0.34
		cylinder.height = 2.6
		shape.shape = cylinder
		shape.position = Vector3(0.0, 1.3, 0.0)
		body.add_child(shape)
		node.add_child(body)
	return node


static func _subtree_aabb(root: Node) -> AABB:
	var boxes: Array[AABB] = []
	_collect_aabbs(root, Transform3D(), boxes)
	if boxes.is_empty():
		return AABB()
	var merged := boxes[0]
	for i in range(1, boxes.size()):
		merged = merged.merge(boxes[i])
	return merged


static func _collect_aabbs(node: Node, xform: Transform3D, boxes: Array[AABB]) -> void:
	if node is Node3D:
		var local_xform := xform * (node as Node3D).transform
		if node is MeshInstance3D:
			var mi := node as MeshInstance3D
			if mi.mesh != null:
				boxes.append(_xform_aabb(mi.mesh.get_aabb(), local_xform))
		for c in node.get_children():
			_collect_aabbs(c, local_xform, boxes)


static func _xform_aabb(aabb: AABB, xform: Transform3D) -> AABB:
	var out := AABB()
	for x in [aabb.position.x, aabb.end.x]:
		for y in [aabb.position.y, aabb.end.y]:
			for z in [aabb.position.z, aabb.end.z]:
				out = out.expand(xform * Vector3(x, y, z))
	return out


## Les fulles i els matolls low-poly solen ser plans: sense desactivar el
## culling, desapareixen mirats des del darrere. De passada, tenyeix els
## materials perquè no destaquin blancs en una escena de posta de sol.
static func _apply_materials(node: Node, tint: Color) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for i in range(mi.mesh.get_surface_count()):
				var mat := mi.mesh.surface_get_material(i)
				if mat is BaseMaterial3D:
					mi.set_surface_override_material(i, _tinted(mat, tint))
	for c in node.get_children():
		_apply_materials(c, tint)


static func _tinted(mat: Material, tint: Color) -> Material:
	var key := "%d|%s" % [mat.get_instance_id(), tint.to_html(false)]
	var cached: Material = _material_cache.get(key)
	if cached != null:
		return cached
	var copy := (mat as BaseMaterial3D).duplicate() as BaseMaterial3D
	if copy == null:
		return mat
	copy.cull_mode = BaseMaterial3D.CULL_DISABLED
	copy.albedo_color = Color(
		copy.albedo_color.r * tint.r,
		copy.albedo_color.g * tint.g,
		copy.albedo_color.b * tint.b,
		copy.albedo_color.a)
	_material_cache[key] = copy
	return copy

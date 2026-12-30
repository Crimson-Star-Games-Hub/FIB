extends RefCounted
## Col·loca rocs escanejats (fotogrametria) de Poly Haven, sota llicència CC0.
##
## Els models són fotogrametria real (no malles generades): tenen la silueta
## angular i les textures PBR (albedo, normal, roughness/occlusió) que donen
## l'aspecte de roca veritable que no es pot aconseguir amb primitives. Aquest
## mòdul fa el mateix que `tree_asset.gd` per a la vegetació: carrega l'escena
## importada, la posa a terra pel punt més baix de l'AABB, l'escala/rota, li
## aplica un tint subtil i, si cal, una col·lisió de caixa.

const ROOT := "res://assets/polyhaven/"

## Caché d'escenes i de materials tintats: totes les instàncies del mateix model
## comparteixen la mateixa escena i el mateix material, així el fusionador les
## pot agrupar.
static var _scene_cache: Dictionary = {}
static var _material_cache: Dictionary = {}


## `pos` és la base (terra). Retorna el node instanciat, o `null` si l'asset
## no existeix (l'escena continua sense trencar-se, com fa `PbrMaterialLibrary`).
static func spawn(parent: Node, id: String, pos: Vector3, scale := 1.0,
		yaw := 0.0, tilt := Vector3.ZERO, collide := true,
		tint := Color.WHITE) -> Node3D:
	var scene := _scene(id)
	if scene == null:
		return null
	var node: Node = scene.instantiate()
	if node == null or not node is Node3D:
		return null
	var authored := _subtree_aabb(node)
	_tint(node, tint)
	parent.add_child(node)
	node.scale = Vector3.ONE * scale
	node.rotation = Vector3(tilt.x, yaw, tilt.z)
	node.position = Vector3(pos.x, pos.y - authored.position.y * scale, pos.z)
	if collide:
		_add_collision(node, authored)
	return node


## Carrega i guarda en caché l'escena importada d'un model.
static func _scene(id: String) -> PackedScene:
	var cached: PackedScene = _scene_cache.get(id)
	if cached != null:
		return cached
	var path := ROOT + id + "/" + id + ".gltf"
	if not ResourceLoader.exists(path):
		return null
	var res: Resource = load(path)
	if res is PackedScene:
		_scene_cache[id] = res
		return res as PackedScene
	return null


## Col·lisió de caixa que cobreix l'AABB del model (suficient per a rocs: el
## jugador no els ha de poder travessar, no cal una malla convexa exacta).
static func _add_collision(node: Node3D, authored: AABB) -> void:
	var body := StaticBody3D.new()
	body.name = "Collider"
	node.add_child(body)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	# El cos penja del model, que ja porta l'escala: aquí va la mida original.
	box.size = authored.size
	shape.shape = box
	shape.position = authored.get_center()
	body.add_child(shape)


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


## Tenyeix els materials del model (per unificar-lo amb la paleta càlida i
## desaturada de la posta de sol de la platja).
static func _tint(node: Node, tint: Color) -> void:
	if tint.is_equal_approx(Color.WHITE):
		return
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for i in range(mi.mesh.get_surface_count()):
				var mat := mi.mesh.surface_get_material(i)
				if mat is BaseMaterial3D:
					mi.set_surface_override_material(i, _tinted(mat, tint))
	for c in node.get_children():
		_tint(c, tint)


static func _tinted(mat: Material, tint: Color) -> Material:
	var key := "%d|%s" % [mat.get_instance_id(), tint.to_html(false)]
	var cached: Material = _material_cache.get(key)
	if cached != null:
		return cached
	var copy := (mat as BaseMaterial3D).duplicate() as BaseMaterial3D
	if copy == null:
		return mat
	copy.albedo_color = Color(
		copy.albedo_color.r * tint.r,
		copy.albedo_color.g * tint.g,
		copy.albedo_color.b * tint.b,
		copy.albedo_color.a)
	_material_cache[key] = copy
	return copy

class_name StaticBatcher
extends RefCounted
## Fusiona la geometria estàtica d'un món en una sola malla per material i
## cel·la espacial.
##
## Els constructors del joc creen cada motllura, graó o barana com un
## `MeshInstance3D` independent. Amb milers de peces, això són milers de draw
## calls per fotograma i, sobretot, milers d'objectes extra a cada cascada
## d'ombra direccional. Aquest mòdul recorre l'arbre un cop acabada la
## construcció i combina les peces que comparteixen material.
##
## La fusió es reparteix en una graella de cel·les (`chunk_size`, 40 m per
## defecte): una sola malla per material i tot el món tindria una AABB gegant
## que el motor mai no podria retallar pel frustum ni per l'ombra, i dibuixaria
## cada fotograma tots els triangles de la ciutat fins i tot els de darrere la
## càmera. Cada lot es recentra al centre de la seva cel·la perquè la
## `visibility_range` (si s'hi afegeix) i el culling tinguin una AABB ajustada.
##
## No toca res que tingui estat propi: qualsevol node amb script (portes,
## objectes recollibles, cofres, terminals...) queda fora, igual que els seus
## fills. També respecta els nodes amb `visibility_range` propi (LODs o
## decoració que ha de desaparèixer per distància). Els cossos de col·lisió
## també es queden on són; només es fusiona la part visual.
##
## La crida és diferida a `process_frame` perquè altres nodes (per exemple
## `PropDresser`) encara puguin llegir les malles originals durant el seu
## `_ready`.

## Una peça només projecta ombra si és prou gran en les tres dimensions:
## les motllures, els aplics i el decorat petit no aporten ombra visible i
## costaven una passada sencera de l'ombra direccional.
const SHADOW_MIN_EDGE := 1.0
const SHADOW_MIN_VOLUME := 0.2
const BATCH_META := &"static_batcher_done"
## Un node amb aquest metacamp (i els seus fills) no es fusiona: algú n'ha de
## canviar els materials més tard, com l'Inhibidor en encendre'l o rebentar-lo.
const KEEP_META := &"static_batcher_keep"
## Mida de cel·la en metres per a la fusió espacial (0 = una sola malla global).
const DEFAULT_CHUNK_SIZE := 64.0
## Materials amb menys triangles totals que això es fusionen en un sol lot
## global: partir-los per cel·les multiplicaria els draw calls sense estalviar
## gaire vèrtexs. Els materials pesants (formigó, guix, teulades...) sí que es
## reparteixen per cel·les perquè el frustum i l'ombra els retallin.
const SMALL_MATERIAL_TRIS := 12000


## Programa la fusió per al final del fotograma actual.
static func bake_deferred(root: Node3D, chunk_size: float = DEFAULT_CHUNK_SIZE) -> void:
	if root == null or not root.is_inside_tree():
		return
	if root.has_meta(BATCH_META):
		return
	root.set_meta(BATCH_META, true)
	# Connexió amb una lambda pròpia per a cada món: el senyal `process_frame`
	# amb una funció estàtica enllaçada es deduplicava entre mons carregats al
	# mateix fotograma. La fusió s'executa quan tots els nodes ja han fet `_ready`.
	var tree := root.get_tree()
	if tree == null:
		return
	# Captura l'identificador i no el node: el món pot haver desaparegut abans.
	var root_id := root.get_instance_id()
	var deferred := func() -> void:
		_on_process_frame(instance_from_id(root_id) as Node3D, chunk_size)
	tree.process_frame.connect(deferred, CONNECT_ONE_SHOT)


static func _on_process_frame(root: Node3D, chunk_size: float) -> void:
	if not is_instance_valid(root) or not root.is_inside_tree():
		return
	bake(root, chunk_size)


## Fusiona totes les malles elegibles sota `root`. Retorna quants
## `MeshInstance3D` fusionats s'han creat.
static func bake(root: Node3D, chunk_size: float = DEFAULT_CHUNK_SIZE,
		small_material_tris: int = SMALL_MATERIAL_TRIS) -> int:
	if root == null:
		return 0
	var root_xform := root.global_transform.affine_inverse()
	var buckets: Dictionary = {}
	_collect(root, buckets, chunk_size, root_xform)
	_consolidate_small_materials(buckets, small_material_tris)
	var made := 0
	for key in buckets:
		var bucket: Dictionary = buckets[key]
		var center: Vector3 = bucket["center"]
		var recenter := Transform3D(Basis(), -center)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for item in bucket["items"]:
			st.append_from(item["mesh"], int(item["surface"]),
				recenter * root_xform * item["xform"])
		var merged := st.commit()
		if merged == null:
			continue
		var out := MeshInstance3D.new()
		out.name = "StaticBatch%d" % made
		out.mesh = merged
		out.material_override = bucket["material"]
		out.cast_shadow = bucket["shadow"]
		out.position = center
		root.add_child(out)
		made += 1
	for key in buckets:
		var bucket: Dictionary = buckets[key]
		for node in bucket["nodes"]:
			if is_instance_valid(node):
				node.queue_free()
	# Les peces que no s'han pogut fusionar (vidres, malles amb diverses
	# superfícies) també han de complir la política d'ombres.
	apply_shadow_policy(root)
	return made


## Aplica la política d'ombres a un subarbre sense fusionar-lo (props
## importats, que tenen diverses superfícies i estats propis).
static func apply_shadow_policy(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		var mat := _material_of(mi)
		var transparent := mat is BaseMaterial3D \
				and (mat as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
		if transparent or (mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF \
				and not should_cast_shadow(mi)):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for child in node.get_children():
		apply_shadow_policy(child)


## Cert si una peça és prou gran perquè la seva ombra es noti.
static func should_cast_shadow(mi: MeshInstance3D) -> bool:
	if mi == null or mi.mesh == null:
		return false
	if mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
		return false
	var scale := mi.global_transform.basis.get_scale().abs()
	var size := mi.mesh.get_aabb().size * scale
	if maxf(size.x, maxf(size.y, size.z)) < SHADOW_MIN_EDGE:
		return false
	return size.x * size.y * size.z >= SHADOW_MIN_VOLUME


## Cert si la instància gestiona la seva pròpia visibilitat per distància
## (LOD o decoració que ha de desaparèixer): llavors no s'ha de fusionar.
static func has_visibility_range(gi: GeometryInstance3D) -> bool:
	if gi == null:
		return false
	return gi.visibility_range_begin != 0.0 \
		or gi.visibility_range_end != 0.0 \
		or gi.visibility_range_begin_margin != 0.0 \
		or gi.visibility_range_end_margin != 0.0 \
		or gi.visibility_range_fade_mode != GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED


static func _collect(node: Node, buckets: Dictionary, chunk_size: float,
		root_xform: Transform3D) -> void:
	for child in node.get_children():
		# Un node amb script pot animar o transformar els seus fills: no els
		# fusionem mai, ni tan sols per separat.
		if child.get_script() != null or child.has_meta(KEEP_META):
			continue
		if child is GeometryInstance3D and has_visibility_range(child as GeometryInstance3D):
			continue
		if child is MeshInstance3D:
			var mi := child as MeshInstance3D
			_try_batch_mesh(mi, buckets, chunk_size, root_xform)
		_collect(child, buckets, chunk_size, root_xform)


## Intenta fusionar una MeshInstance3D. Suporta malles d'una o diverses
## superfícies (GLB hero multi-material): cada superfície opaca va al bucket del
## seu material, sempre que tota la malla sigui opaca i sense skin. Si hi ha
## alguna superfície translúcida (vidres), es deixa la malla sencera sense
## fusionar perquè necessita el seu ordre de pintat propi.
static func _try_batch_mesh(mi: MeshInstance3D, buckets: Dictionary,
		chunk_size: float, root_xform: Transform3D) -> void:
	if mi == null or mi.mesh == null or mi.skin != null or not mi.visible:
		return
	if mi.get_child_count() > 0:
		return
	var count := mi.mesh.get_surface_count()
	if count <= 0:
		return
	var mats: Array = []
	for s in range(count):
		var mat: Material = null
		if mi.material_override != null:
			mat = mi.material_override
		else:
			mat = mi.get_surface_override_material(s)
			if mat == null:
				mat = mi.mesh.surface_get_material(s)
		if mat == null:
			return
		if mat is BaseMaterial3D:
			var bm := mat as BaseMaterial3D
			# El vidre i altres materials translúcids necessiten el seu propi
			# ordre de pintat; fusionar-los podria canviar-ne l'aspecte.
			if bm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				return
		mats.append(mat)
	var shadow := should_cast_shadow(mi)
	var xform := mi.global_transform
	var world_box: AABB = xform * mi.mesh.get_aabb()
	var center_world := world_box.get_center()
	var cell := Vector2i.ZERO
	var center_local := Vector3.ZERO
	if chunk_size > 0.0:
		cell = Vector2i(floori(center_world.x / chunk_size),
			floori(center_world.z / chunk_size))
		var cell_world := Vector3((float(cell.x) + 0.5) * chunk_size, 0.0,
			(float(cell.y) + 0.5) * chunk_size)
		center_local = root_xform * cell_world
	for s in range(count):
		var mat: Material = mats[s]
		_add_surface_to_bucket(mi, s, mat, shadow, xform, cell, center_local,
			_surface_tri_count(mi.mesh, s), buckets)


static func _surface_tri_count(mesh: Mesh, surface: int) -> int:
	if mesh == null:
		return 0
	if mesh is ArrayMesh:
		var am := mesh as ArrayMesh
		var idx_len := am.surface_get_array_index_len(surface)
		if idx_len > 0:
			return idx_len / 3
		return am.surface_get_array_len(surface) / 3
	var arrays := mesh.surface_get_arrays(surface)
	var indices = arrays[Mesh.ARRAY_INDEX]
	if indices != null and (indices as PackedInt32Array).size() > 0:
		return (indices as PackedInt32Array).size() / 3
	var verts = arrays[Mesh.ARRAY_VERTEX]
	if verts != null:
		return (verts as PackedVector3Array).size() / 3
	return 0


## Agrupa en un sol lot global els materials lleugers repartits en moltes
## cel·les, per no pagar un draw call per cel·la i material petit.
static func _consolidate_small_materials(buckets: Dictionary,
		small_material_tris: int) -> void:
	if small_material_tris <= 0:
		return
	var groups: Dictionary = {}
	for key in buckets.keys():
		var bucket: Dictionary = buckets[key]
		var group_key := String(bucket["group"])
		if not groups.has(group_key):
			groups[group_key] = []
		(groups[group_key] as Array).append(key)
	for group_key in groups.keys():
		var keys: Array = groups[group_key]
		if keys.size() <= 1:
			continue
		var total := 0
		for k in keys:
			total += int((buckets[k] as Dictionary)["tris"])
		if total > small_material_tris:
			continue
		var target: Dictionary = buckets[keys[0]]
		target["center"] = Vector3.ZERO
		for i in range(1, keys.size()):
			var other: Dictionary = buckets[keys[i]]
			(target["items"] as Array).append_array(other["items"])
			(target["nodes"] as Array).append_array(other["nodes"])
			buckets.erase(keys[i])


static func _add_surface_to_bucket(mi: MeshInstance3D, surface: int, mat: Material,
		shadow: bool, xform: Transform3D, cell: Vector2i, center_local: Vector3,
		tris: int, buckets: Dictionary) -> void:
	var key := "%d_%d_%d_%d" % [mat.get_instance_id(), 1 if shadow else 0, cell.x, cell.y]
	var bucket: Dictionary = buckets.get(key, {})
	if bucket.is_empty():
		bucket = {
			"material": mat,
			"shadow": GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow \
					else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"group": "%d_%d" % [mat.get_instance_id(), 1 if shadow else 0],
			"center": center_local,
			"tris": 0,
			"items": [],
			"nodes": [],
		}
		buckets[key] = bucket
	bucket["tris"] = int(bucket["tris"]) + tris
	bucket["items"].append({"mesh": mi.mesh, "surface": surface, "xform": xform})
	bucket["nodes"].append(mi)


static func _material_of(mi: MeshInstance3D) -> Material:
	if mi.material_override != null:
		return mi.material_override
	# Les instàncies importades sovint sobreescriuen el material per superfície
	# (per exemple, per tenyir arbres). El fusionador ha de respectar-ho.
	var surface_override := mi.get_surface_override_material(0)
	if surface_override != null:
		return surface_override
	return mi.mesh.surface_get_material(0)

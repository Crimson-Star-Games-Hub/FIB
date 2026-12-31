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
## Qui mostra i amaga una peça durant la partida (per exemple les parades del
## mercat) l'ha de marcar amb `DYNAMIC_META`: fusionada, no es podria amagar.
##
## La crida és diferida a `process_frame` perquè altres nodes (per exemple
## `PropDresser`) encara puguin llegir les malles originals durant el seu
## `_ready`.

## Metadada dels nodes que canvien de visibilitat durant la partida.
const DYNAMIC_META := &"fib_dynamic"

## Una peça només projecta ombra si és prou gran en les tres dimensions:
## les motllures, els aplics i el decorat petit no aporten ombra visible i
## costaven una passada sencera de l'ombra direccional.
const SHADOW_MIN_EDGE := 1.0
const SHADOW_MIN_VOLUME := 0.2
const StaticOccluderScript := preload("res://scripts/static_occluder.gd")
## Un prop de menys d'1 m s'amaga a 80 vegades la seva mida: a 1080p i 80° de
## camp de visió ja només fa uns 8 píxels.
const SMALL_PROP_EDGE := 1.0
const SMALL_PROP_RANGE_FACTOR := 80.0
const SMALL_PROP_MIN_RANGE := 12.0
const SMALL_PROP_MARGIN := 1.0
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
## Els lots grans tornen a generar els nivells de detall: `SurfaceTool` perd els
## que porta cada GLB. Per sota d'aquest nombre de triangles no surt a compte.
const LOD_MIN_TRIS := 2000
const LOD_NORMAL_MERGE_ANGLE := 60.0
## Les malles importades amb més triangles que això (roques escanejades, buc del
## vaixell...) no es fusionen: soles poden baixar de LOD segons la distància,
## mentre que dins d'un lot de 64 m el jugador gairebé sempre hi és a dins i
## es dibuixarien senceres. Estalvien molt més que el draw call que costen.
const HEAVY_MESH_TRIS := 3000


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
	StaticOccluderScript.build(root, _occluder_pieces(buckets))
	var made := 0
	var indexed: Dictionary = {}
	for key in buckets:
		if _merge(root, buckets[key], root_xform, indexed, made):
			made += 1
	_finish(root, buckets)
	return made


## Com `bake`, però cridant `pause` entre lots perquè qui munta el món pugui cedir el fotograma.
static func bake_in_slices(root: Node3D, pause: Callable, chunk_size: float = DEFAULT_CHUNK_SIZE) -> void:
	root.set_meta(BATCH_META, true)
	var root_xform := root.global_transform.affine_inverse()
	var buckets: Dictionary = {}
	_collect(root, buckets, chunk_size, root_xform)
	_consolidate_small_materials(buckets, SMALL_MATERIAL_TRIS)
	await pause.call()
	StaticOccluderScript.build(root, _occluder_pieces(buckets))
	var made := 0
	var indexed: Dictionary = {}
	for key in buckets:
		await pause.call()
		if not is_instance_valid(root):
			return
		if _merge(root, buckets[key], root_xform, indexed, made):
			made += 1
	_finish(root, buckets)
	await pause.call()


static func _merge(root: Node3D, bucket: Dictionary, root_xform: Transform3D, indexed: Dictionary, number: int) -> bool:
	var center: Vector3 = bucket["center"]
	var recenter := Transform3D(Basis(), -center)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for item in bucket["items"]:
		var source := _indexed_source(item["mesh"], int(item["surface"]), indexed)
		st.append_from(source[0], source[1], recenter * root_xform * item["xform"])
	var merged := _commit_with_lods(st, int(bucket["tris"]))
	if merged == null:
		return false
	var out := MeshInstance3D.new()
	out.name = "StaticBatch%d" % number
	out.mesh = merged
	out.material_override = bucket["material"]
	out.cast_shadow = bucket["shadow"]
	out.position = center
	root.add_child(out)
	return true


static func _finish(root: Node3D, buckets: Dictionary) -> void:
	for key in buckets:
		for node in (buckets[key] as Dictionary)["nodes"]:
			if is_instance_valid(node):
				node.queue_free()
	WoodGrain.apply_to_loose(root)
	# Les peces que no s'han pogut fusionar (vidres, malles amb diverses
	# superfícies) també han de complir la política d'ombres.
	apply_shadow_policy(root)
	apply_small_prop_range(root)
	if not DistrictShadows.covers(root):
		ShadowProxy.apply(root)


## Malla i superfície a fusionar, sempre amb índexs. `SurfaceTool.append_from`
## no n'afegeix per a les malles que no en tenen (com les de `MeshFactory`), i
## si el lot també en porta d'indexades, els seus triangles no es dibuixen mai.
static func _indexed_source(mesh: Mesh, surface: int, cache: Dictionary) -> Array:
	var key := "%d|%d" % [mesh.get_instance_id(), surface]
	if not cache.has(key):
		var indices = mesh.surface_get_arrays(surface)[Mesh.ARRAY_INDEX]
		if indices != null and not (indices as PackedInt32Array).is_empty():
			cache[key] = [mesh, surface]
		else:
			var st := SurfaceTool.new()
			st.create_from(mesh, surface)
			st.index()
			cache[key] = [st.commit(), 0]
	return cache[key]


## Parets i forjats dels lots que poden tapar el que hi ha al darrere. Tots
## són opacs i sense script: `_try_batch_mesh` ja ha descartat la resta.
static func _occluder_pieces(buckets: Dictionary) -> Array[MeshInstance3D]:
	var pieces: Array[MeshInstance3D] = []
	for key in buckets:
		for node in (buckets[key] as Dictionary)["nodes"]:
			if StaticOccluderScript.is_occluder(node as MeshInstance3D):
				pieces.append(node as MeshInstance3D)
	return pieces


## Tanca la malla fusionada i, si és prou gran, hi genera els nivells de detall
## que el motor tria sol segons la mida en pantalla.
static func _commit_with_lods(st: SurfaceTool, tris: int) -> ArrayMesh:
	if tris < LOD_MIN_TRIS:
		return st.commit()
	st.index()
	var importer := ImporterMesh.new()
	importer.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays())
	importer.generate_lods(LOD_NORMAL_MERGE_ANGLE, 0.0, [])
	return importer.get_mesh()


## Deixa de dibuixar els props petits quan ja només ocupen uns pocs píxels.
## Com la fusió, no toca res amb script (objectes recollibles, portes, NPCs) ni
## el que ja té `visibility_range` propi.
static func apply_small_prop_range(node: Node) -> void:
	for child in node.get_children():
		if child.get_script() != null:
			continue
		if child is MeshInstance3D and (child as MeshInstance3D).mesh != null \
				and not has_visibility_range(child as MeshInstance3D):
			var mi := child as MeshInstance3D
			var size := (mi.global_transform * mi.mesh.get_aabb()).size
			var edge := maxf(size.x, maxf(size.y, size.z))
			if edge < SMALL_PROP_EDGE:
				mi.visibility_range_end = maxf(edge * SMALL_PROP_RANGE_FACTOR, SMALL_PROP_MIN_RANGE)
				mi.visibility_range_end_margin = SMALL_PROP_MARGIN
		apply_small_prop_range(child)


## Aplica la política d'ombres a un subarbre sense fusionar-lo (props
## importats, que tenen diverses superfícies i estats propis).
static func apply_shadow_policy(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		var mat := _material_of(mi)
		var transparent := GlassMaterial.is_transparent(mat)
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
		if child.has_meta(DYNAMIC_META):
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
	if is_heavy_mesh(mi.mesh):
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
		# El vidre i altres materials translúcids necessiten el seu propi
		# ordre de pintat; fusionar-los podria canviar-ne l'aspecte.
		if GlassMaterial.is_transparent(mat):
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


## Cert si la malla és prou pesada per conservar els seus propis LOD.
static func is_heavy_mesh(mesh: Mesh) -> bool:
	if not mesh is ArrayMesh:
		return false
	return triangle_count(mesh) > HEAVY_MESH_TRIS


## Triangles de totes les superfícies.
static func triangle_count(mesh: Mesh) -> int:
	var tris := 0
	for s in range(mesh.get_surface_count()):
		tris += _surface_tri_count(mesh, s)
	return tris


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
	# La fusta es refà amb la veta al llarg de cada peça.
	var wood := WoodGrain.is_wood(mat)
	mat = WoodGrain.material_for(mat)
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
	bucket["items"].append({
		"mesh": WoodGrain.oriented(mi.mesh, surface) if wood else mi.mesh,
		"surface": 0 if wood else surface, "xform": xform})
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

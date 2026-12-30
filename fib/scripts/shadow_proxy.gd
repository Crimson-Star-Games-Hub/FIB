class_name ShadowProxy
extends RefCounted
## Ombres barates per a les peces estàtiques pesants.
##
## Una peça hero té milers de triangles repartits en diversos materials, i cada
## llum amb ombra la torna a dibuixar sencera a cada cara o tram. L'ombra només
## necessita la silueta: aquest mòdul en fa una malla de **una sola
## superfície**, soldada i simplificada només per posició (sense normals ni
## materials que en frenin la reducció), i la penja de la peça com a «només ombra». La peça visible
## no canvia.
##
## Porta LOD propis, de manera que de lluny encara costa menys.

## Desviació màxima de la silueta respecte de la peça, en metres de món. Un
## texel de l'ombra del sol ja fa entre 2 i 5 cm.
const MAX_ERROR := 0.02
## Per sota d'això la peça ja és barata.
const MIN_TRIS := 1500
## Errors dels LOD de l'ombra, en múltiples de `MAX_ERROR`.
const LOD_STEPS := [3.0, 9.0]
## La simplificació s'atura aquí: una peça de filferro desapareixeria del tot.
const MIN_INDICES := 600
const NODE_NAME := "OmbraSimplificada"

## Malles d'ombra ja fetes, per malla d'origen i escala arrodonida.
static var _cache: Dictionary = {}


## Substitueix l'ombra de totes les peces pesants sota `node`. No toca res amb
## script, esquelet, visibilitat pròpia ni marcat com a dinàmic.
static func apply(node: Node) -> int:
	var made := 0
	for child in node.get_children():
		if child.get_script() != null or child.has_meta(StaticBatcher.DYNAMIC_META):
			continue
		made += apply(child)
		if child is MeshInstance3D and _wants_proxy(child as MeshInstance3D):
			made += 1 if _attach(child as MeshInstance3D) else 0
	return made


static func _wants_proxy(mi: MeshInstance3D) -> bool:
	return mi.mesh is ArrayMesh and mi.skin == null \
		and mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON \
		and not StaticBatcher.has_visibility_range(mi) \
		and StaticBatcher.triangle_count(mi.mesh) >= MIN_TRIS


static func _attach(mi: MeshInstance3D) -> bool:
	var axes := mi.global_transform.basis.get_scale().abs()
	var scale := snappedf(maxf(axes.x, maxf(axes.y, axes.z)), 0.25)
	var mesh := mesh_for(mi.mesh as ArrayMesh, MAX_ERROR / maxf(scale, 0.25))
	if mesh == null:
		return false
	var proxy := MeshInstance3D.new()
	proxy.name = NODE_NAME
	proxy.mesh = mesh
	proxy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	proxy.layers = mi.layers
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.add_child(proxy)
	return true


## Malla d'una superfície amb la silueta de `source`, o `null` si no en té.
static func mesh_for(source: ArrayMesh, max_error: float) -> ArrayMesh:
	var key := "%d|%.4f" % [source.get_instance_id(), max_error]
	if _cache.has(key) and is_instance_valid((_cache[key] as Array)[0]):
		return (_cache[key] as Array)[1]
	var made := _build(source, max_error)
	# Es guarda també l'origen perquè el seu identificador no es reaprofiti.
	_cache[key] = [source, made]
	return made


static func _build(source: ArrayMesh, max_error: float) -> ArrayMesh:
	# Còpia només amb posicions: així `index()` solda també les costures.
	var bare := ArrayMesh.new()
	for s in source.get_surface_count():
		if source.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
			return null
		var arrays := source.surface_get_arrays(s)
		if arrays[Mesh.ARRAY_INDEX] == null:
			return null
		var points := []
		points.resize(Mesh.ARRAY_MAX)
		points[Mesh.ARRAY_VERTEX] = arrays[Mesh.ARRAY_VERTEX]
		points[Mesh.ARRAY_INDEX] = arrays[Mesh.ARRAY_INDEX]
		bare.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, points)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in bare.get_surface_count():
		st.append_from(bare, s, Transform3D.IDENTITY)
	st.deindex()
	st.index()
	# El llindar de `generate_lod` és relatiu a la mida de la peça.
	var size := source.get_aabb().size
	var extent := maxf(size.x, maxf(size.y, size.z))
	var full: Array = st.commit_to_arrays()
	var best := st.generate_lod(max_error / extent, MIN_INDICES)
	if best.is_empty():
		return null
	var lods := {}
	var previous := best.size()
	for step in LOD_STEPS:
		if previous <= MIN_INDICES * 2:
			break
		var simpler := st.generate_lod(max_error * step / extent, MIN_INDICES)
		if not simpler.is_empty() and simpler.size() < previous * 0.8:
			lods[max_error * step] = simpler
			previous = simpler.size()
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = full[Mesh.ARRAY_VERTEX]
	out[Mesh.ARRAY_INDEX] = best
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out, [], lods)
	return mesh

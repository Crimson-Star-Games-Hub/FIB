class_name ChunkedMultiMesh
extends RefCounted
## Lots espacials de `MultiMeshInstance3D` amb nivells de detall (LOD).
##
## Un `MultiMeshInstance3D` amb totes les instàncies d'un bosc té una AABB que
## cobreix tot el món: el motor el considera visible sempre que qualsevol part
## entri al frustum i, per tant, dibuixa totes les instàncies i totes les seves
## ombres a cada fotograma. Aquest mòdul reparteix les instàncies en una graella
## de cel·les (cada cel·la és un node amb el seu origen al centre) i crea un
## `MultiMeshInstance3D` per cel·la i nivell de detall amb `visibility_range`.
## Així cada cel·la té una AABB ajustada (frustum culling real) i els nivells
## llunyans es retallen per distància i no projecten ombres.
##
## També recentra les transformades locals respecte del centre de la cel·la:
## `visibility_range` es mesura des de l'origen del node, de manera que totes
## les instàncies de la cel·la canvien de nivell alhora.

const DEFAULT_CHUNK_SIZE := 40.0


## Crea els lots de `entries` (cada element `[Transform3D, Color]`) sota `parent`.
## `levels` és una llista de diccionaris amb: `mesh`, `suffix`, `range_begin`,
## `range_end` (0 = sense límit) i `cast_shadow`. Retorna els nodes creats.
static func build(parent: Node3D, prefix: String, entries: Array, chunk_size: float,
		levels: Array, extra_meta: Dictionary = {}) -> Array[MultiMeshInstance3D]:
	var out: Array[MultiMeshInstance3D] = []
	if parent == null or entries.is_empty() or levels.is_empty():
		return out
	var step := maxf(chunk_size, 1.0)
	var cells: Dictionary = {}
	for entry in entries:
		var xf: Transform3D = entry[0]
		var color: Color = entry[1]
		var cell := Vector2i(floori(xf.origin.x / step), floori(xf.origin.z / step))
		if not cells.has(cell):
			cells[cell] = []
		(cells[cell] as Array).append([xf, color])
	for cell in cells.keys():
		var cell_entries: Array = cells[cell]
		var center := Vector3((float(cell.x) + 0.5) * step, 0.0, (float(cell.y) + 0.5) * step)
		for level_index in range(levels.size()):
			var level: Dictionary = levels[level_index]
			var mesh: Mesh = level.get("mesh") as Mesh
			if mesh == null:
				continue
			var mmi := _make_node(prefix, cell, center, mesh, cell_entries, level, level_index,
				extra_meta)
			if mmi == null:
				continue
			parent.add_child(mmi)
			out.append(mmi)
	return out


static func _make_node(prefix: String, cell: Vector2i, center: Vector3, mesh: Mesh,
		entries: Array, level: Dictionary, level_index: int,
		extra_meta: Dictionary) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = entries.size()
	var positions := PackedVector3Array()
	positions.resize(entries.size())
	for i in range(entries.size()):
		var xf: Transform3D = entries[i][0]
		positions[i] = xf.origin
		# Transformació local respecte del centre de la cel·la.
		mm.set_instance_transform(i, Transform3D(xf.basis, xf.origin - center))
		mm.set_instance_color(i, entries[i][1])
	var suffix := String(level.get("suffix", "LOD%d" % level_index))
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "%s_%d_%d_%s" % [prefix, cell.x, cell.y, suffix]
	mmi.multimesh = mm
	mmi.position = center
	mmi.visibility_range_begin = float(level.get("range_begin", 0.0))
	mmi.visibility_range_end = float(level.get("range_end", 0.0))
	mmi.cast_shadow = int(level.get("cast_shadow",
		GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)) \
		as GeometryInstance3D.ShadowCastingSetting
	# Metadades per a les proves (el buffer del MultiMesh viu al servidor de
	# render i en mode headless no es pot rellegir).
	mmi.set_meta("instance_positions", positions)
	mmi.set_meta("lod_level", level_index)
	mmi.set_meta("chunk", cell)
	for key in extra_meta.keys():
		mmi.set_meta(key, extra_meta[key])
	return mmi
	return mmi

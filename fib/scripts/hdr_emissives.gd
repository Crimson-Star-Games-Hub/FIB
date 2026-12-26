class_name HdrEmissives
extends RefCounted
## Calibratge dels materials emissius HDR segons el preset de qualitat (Fase F).
##
## Les energies d'emissió del joc estan pensades per a un bloom contingut
## (`glow_bloom` ≤ 0.07, `glow_hdr_threshold` ≥ 1.05). Perquè els presets de
## qualitat no deixin els blancs cremats ni perdin el halo de les llums, aquí
## es guarda l'energia base de cada material en un metacamp (`fib_emission_base`)
## i s'aplica un multiplicador global (`emissive_scale`) definit a
## `GameSettings.QUALITY_PRESETS`. Així canviar de Baix a Ultra no acumula
## escalats i els scripts que animen l'emissió (llums que parpelleguen,
## enemics, Inhibidor) poden consultar `HdrEmissives.scale`.

const BASE_META := &"fib_emission_base"
const SHADER_BASE_META := &"fib_shader_intensity_base"
## Límit de seguretat perquè cap emissió no cremi el bloom fins i tot a Ultra.
const MAX_HDR_ENERGY := 6.0
const MIN_HDR_ENERGY := 0.02

## Multiplicador actiu (l'actualitza `GameSettings` en aplicar un preset).
static var scale := 1.0


static func current_scale() -> float:
	return scale


static func base_energy(material: BaseMaterial3D) -> float:
	if material == null:
		return 0.0
	if material.has_meta(BASE_META):
		return float(material.get_meta(BASE_META))
	var base := material.emission_energy_multiplier
	material.set_meta(BASE_META, base)
	return base


## Aplica el factor HDR a un material. No toca materials sense emissió.
static func calibrate_material(material: Material, factor: float = -1.0) -> bool:
	if material == null:
		return false
	var f := factor if factor >= 0.0 else scale
	if material is BaseMaterial3D:
		var mat := material as BaseMaterial3D
		if not mat.emission_enabled:
			return false
		var base := base_energy(mat)
		if base <= 0.0:
			return false
		mat.emission_energy_multiplier = clampf(base * f, MIN_HDR_ENERGY, MAX_HDR_ENERGY)
		return true
	if material is ShaderMaterial:
		# La flama procedural del camp fa servir la uniform `intensity` com a
		# emissió HDR; la resta de shaders PBR no tenen emissió pròpia.
		var sm := material as ShaderMaterial
		if sm.shader == null or sm.get_shader_parameter("intensity") == null:
			return false
		var base_v: float
		if sm.has_meta(SHADER_BASE_META):
			base_v = float(sm.get_meta(SHADER_BASE_META))
		else:
			base_v = float(sm.get_shader_parameter("intensity"))
			sm.set_meta(SHADER_BASE_META, base_v)
		sm.set_shader_parameter("intensity", clampf(base_v * f, MIN_HDR_ENERGY, MAX_HDR_ENERGY))
		return true
	return false


## Recorre l'arbre i calibra tots els materials emissius que trobi. Retorna
## quants materials únics hi ha calibrat.
static func calibrate_scene(root: Node, factor: float = -1.0) -> int:
	var f := factor if factor >= 0.0 else scale
	scale = f
	if root == null:
		return 0
	var seen: Dictionary = {}
	_walk(root, f, seen)
	return seen.size()


static func _walk(node: Node, factor: float, seen: Dictionary) -> void:
	if node is GeometryInstance3D:
		var gi := node as GeometryInstance3D
		_try_material(gi.material_override, factor, seen)
		_try_material(gi.material_overlay, factor, seen)
		if gi is MeshInstance3D:
			var mi := gi as MeshInstance3D
			if mi.mesh != null:
				for i in range(mi.get_surface_override_material_count()):
					_try_material(mi.get_surface_override_material(i), factor, seen)
				for i in range(mi.mesh.get_surface_count()):
					_try_material(mi.mesh.surface_get_material(i), factor, seen)
		elif gi is MultiMeshInstance3D:
			var mmi := gi as MultiMeshInstance3D
			# MultiMesh no té `material_override` propi: el material s'assigna a
			# `MultiMeshInstance3D.material_override` (ja calibrat a dalt) o a les
			# superfícies de la malla del MultiMesh.
			if mmi.multimesh != null and mmi.multimesh.mesh != null:
				for i in range(mmi.multimesh.mesh.get_surface_count()):
					_try_material(mmi.multimesh.mesh.surface_get_material(i), factor, seen)
	if node is Light3D:
		# Els materials de lent opcionals dels llums parpellejants es calibren
		# també quan pengen d'una propietat exportada.
		var light := node as Light3D
		if light.get("lamp_material") is Material:
			_try_material(light.get("lamp_material") as Material, factor, seen)
		if light.get("lens_material") is Material:
			_try_material(light.get("lens_material") as Material, factor, seen)
	for child in node.get_children():
		_walk(child, factor, seen)


static func _try_material(material: Material, factor: float, seen: Dictionary) -> void:
	if material == null:
		return
	var id := material.get_instance_id()
	if seen.has(id):
		return
	if calibrate_material(material, factor):
		seen[id] = true

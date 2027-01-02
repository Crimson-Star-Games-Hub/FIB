class_name CampAssets
extends RefCounted
const AMBIENT_FX := preload("res://scripts/ambient_fx.gd")
## Carregador únic del kit del **Camp dels Vàndalos**
## (`assets/models/camp_vandals/`, models fets a Blender).
##
## Instancia el GLB, aplica `HeroMaterialLibrary` per nom de superfície
## (`MAT_*`) i, si cal, hi afegeix col·lisió automàtica a partir de l'AABB.
## Els assets alts o oberts (torre, tenda, tugurio, clos, forca) es munten amb
## col·lisió explícita als mòduls del món perquè el jugador hi pugui passar
## per dins o per sota.

const ROOT := "res://assets/models/camp_vandals/"

## Teles del camp que onegen amb el vent. Totes comparteixen exactament la
## mateixa amplitud i velocitat perquè les capes superposades (pegats cosits
## sobre la lona de la tenda) es desplacin juntes i no s'enfonsin per sota.
## El shader `hero_pbr.gdshader` (sway_mode 3) calcula l'ona només amb la
## posició de món, així que també és coherent després del `StaticBatcher`.
const CLOTH_SWAY := 0.075
const CLOTH_SWAY_SPEED := 1.42
const SWAY_CLOTH := {
	&"MAT_CampTarp": CLOTH_SWAY,
	&"MAT_CampTarpPatch": CLOTH_SWAY,
	&"MAT_CampTarpDark": CLOTH_SWAY,
	&"MAT_CampClothRed": CLOTH_SWAY,
	&"MAT_CampClothDark": CLOTH_SWAY,
}

static var _cloth_cache: Dictionary = {}

## Àlies curt -> nom del fitxer GLB (sense extensió).
const MODELS := {
	&"watchtower": "CV_Watchtower",
	&"palisade_wall": "CV_PalisadeWall",
	&"palisade_post": "CV_PalisadePost",
	&"barbed_fence": "CV_BarbedFence",
	&"barbed_coil": "CV_BarbedCoil",
	&"scrap_barrier": "CV_ScrapBarrier",
	&"torch_post": "CV_TorchPost",
	&"skull_pike": "CV_SkullPike",
	&"tent": "CV_Tent",
	&"drug_shack": "CV_DrugShack",
	&"drug_still": "CV_DrugStill",
	&"drug_table": "CV_DrugTable",
	&"drug_scatter": "CV_DrugScatter",
	&"drug_crate": "CV_DrugCrate",
	&"fire_pit": "CV_FirePit",
	&"trophy_rack": "CV_TrophyRack",
	&"pit_ring": "CV_PitRing",
	&"hanging_cage": "CV_HangingCage",
	&"scrap_pile": "CV_ScrapPile",
	&"gate_beam": "CV_GateBeam",
	&"log_seat": "CV_LogSeat",
	&"pole_lamp": "CV_PoleLamp",
	&"dais": "CV_Dais",
}

static var _scene_cache: Dictionary = {}


static func path_for(asset: String) -> String:
	var key := StringName(asset)
	var file: String = MODELS.get(key, str(key))
	return ROOT + file + ".glb"


static func _load_scene(path: String) -> PackedScene:
	if _scene_cache.has(path):
		return _scene_cache[path]
	if not ResourceLoader.exists(path):
		push_warning("CampAssets: falta el model %s" % path)
		return null
	var ps := load(path) as PackedScene
	_scene_cache[path] = ps
	return ps


## Instancia un asset del camp. `pos` és el punt de recolzament (base a Y=0).
static func spawn(parent: Node, asset: String, pos: Vector3, yaw_deg: float = 0.0,
		scale_f: float = 1.0, collide: bool = false, node_name: String = "") -> Node3D:
	var path := path_for(asset)
	var ps := _load_scene(path)
	if ps == null:
		return null
	var inst := ps.instantiate() as Node3D
	if inst == null:
		return null
	var display_name := String(MODELS.get(StringName(asset), StringName(asset)))
	inst.name = node_name if node_name != "" else "Camp_" + display_name
	_apply_materials(inst)
	var wrapper := Node3D.new()
	wrapper.name = inst.name
	# `true` força un nom llegible (TorxaCami2...) quan es repeteix el rol.
	parent.add_child(wrapper, true)
	wrapper.position = pos
	wrapper.rotation_degrees.y = yaw_deg
	wrapper.scale = Vector3.ONE * scale_f
	inst.position = Vector3.ZERO
	inst.rotation_degrees = Vector3.ZERO
	inst.scale = Vector3.ONE
	wrapper.add_child(inst)
	wrapper.set_meta(&"fib_asset", true)
	if collide:
		var aabb := MansionAssets.local_aabb(inst)
		if aabb.size.length_squared() > 0.0001:
			PropCollision.add_for_prop(wrapper, aabb, display_name)
	# Teles sense l'oneig de SWAY_CLOTH (matalassos, mantes...); el foc el
	# posen a mà els mòduls del camp, que ja criden CampFire.
	AMBIENT_FX.attach_piece(wrapper, display_name, false)
	return wrapper


## Substitueix cada material MAT_* del GLB pel material del projecte.
static func _apply_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for i in range(mi.mesh.get_surface_count()):
				var src := mi.mesh.surface_get_material(i)
				if src == null:
					continue
				var mat_name := String(src.resource_name)
				if mat_name == "":
					continue
				var mat := material_for(mat_name)
				if mat != null:
					mi.set_surface_override_material(i, mat)
	for child in node.get_children():
		_apply_materials(child)


## Material del projecte per a una superfície del kit; les teles del camp
## reben una còpia amb l'oneig del vent (sway_mode 3) compartida per material.
static func material_for(mat_name: String) -> Material:
	var key := StringName(mat_name)
	if not SWAY_CLOTH.has(key):
		return HeroMaterialLibrary.get_material(mat_name)
	if _cloth_cache.has(key):
		return _cloth_cache[key]
	var base := HeroMaterialLibrary.get_material(mat_name)
	if base == null:
		return null
	var cloth := base.duplicate() as ShaderMaterial
	if cloth == null:
		return base
	var amp := float(SWAY_CLOTH[key])
	cloth.set_shader_parameter("sway_mode", 3)
	cloth.set_shader_parameter("sway_strength", amp)
	cloth.set_shader_parameter("sway_speed", CLOTH_SWAY_SPEED)
	cloth.resource_name = mat_name
	_cloth_cache[key] = cloth
	return cloth

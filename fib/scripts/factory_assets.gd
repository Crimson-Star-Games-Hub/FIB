class_name FactoryAssets
extends RefCounted
## Carregador central dels assets Brutalista/Racionalista de les tres fàbriques
## bessones d'El Raso (`assets/models/factories_brutalist/`). Instancia el GLB
## de Blender, substitueix cada superfície `MAT_*` pel material PBR de
## `FactoryMaterialLibrary` (que reutilitza els catàlegs Brutalista i Hero) i
## afegeix col·lisió opcional amb `PropCollision`.

const ROOT := "res://assets/models/factories_brutalist/"

const MODELS := {
	&"conveyor": "FB_Conveyor",
	&"conveyor_stalled": "FB_ConveyorStalled",
	&"can_tray": "FB_CanTray",
	&"can_tray_spilled": "FB_CanTraySpilled",
	&"labeler": "FB_LabelerMachine",
	&"labeler_stalled": "FB_LabelerStalled",
	&"crate_open_cans": "FB_CrateOpenCans",
	&"crate_open_parts": "FB_CrateOpenParts",
	&"cardboard_collapsed": "FB_CardboardCollapsed",
	&"scrap_pile": "FB_ScrapPile",
	&"retort": "FB_Retort",
	&"brine_tank": "FB_BrineTank",
	&"fish_table": "FB_FishTable",
	&"fish_crate": "FB_FishCrate",
	&"cold_shelf": "FB_ColdShelf",
	&"compressor": "FB_Compressor",
	&"cold_door": "FB_ColdDoor",
	&"loom": "FB_Loom",
	&"loom_broken": "FB_LoomBroken",
	&"sewing_table": "FB_SewingTable",
	&"spool_rack": "FB_SpoolRack",
	&"spool_rack_tipped": "FB_SpoolRackTipped",
	&"dye_vat_red": "FB_DyeVatRed",
	&"dye_vat_blue": "FB_DyeVatBlue",
	&"folding_table": "FB_FoldingTable",
	&"cloth_trolley": "FB_ClothTrolley",
	&"forge": "FB_Forge",
	&"anvil": "FB_Anvil",
	&"power_hammer": "FB_PowerHammer",
	&"hydraulic_press": "FB_HydraulicPress",
	&"hydraulic_press_stalled": "FB_HydraulicPressStalled",
	&"bar_rack": "FB_BarRack",
	&"bar_stack": "FB_BarStack",
	&"overhead_crane": "FB_OverheadCrane",
	&"cut_saw": "FB_CutSaw",
	&"cut_saw_stalled": "FB_CutSawStalled",
	&"grinder": "FB_Grinder",
	&"quench_tank": "FB_QuenchTank",
	&"workbench": "FB_Workbench",
	&"locker_row": "FB_LockerRow",
	&"changing_bench": "FB_ChangingBench",
	&"peg_rail": "FB_PegRail",
	&"wash_basin": "FB_WashBasin",
	&"office_desk": "FB_OfficeDesk",
	&"hanging_lamp": "FB_HangingLamp",
	&"linear_light": "FB_LinearLight",
	&"pallet_crates": "FB_PalletCrates",
	&"hand_truck": "FB_HandTruck",
	&"fire_extinguisher": "FB_FireExtinguisher",
	&"hose_reel": "FB_HoseReel",
	&"traffic_cone": "FB_TrafficCone",
	&"roof_debris": "FB_RoofDebris",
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
		push_warning("FactoryAssets: falta el model %s" % path)
		return null
	var ps := load(path) as PackedScene
	_scene_cache[path] = ps
	return ps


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
	inst.name = node_name if node_name != "" else "Hero_" + display_name
	apply_materials(inst)
	var wrapper := Node3D.new()
	wrapper.name = inst.name
	parent.add_child(wrapper)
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
	LootPropCatalog.attach(wrapper, &"factories", asset)
	return wrapper


## Substitueix cada material `MAT_*` pel de la biblioteca de les fàbriques.
static func apply_materials(node: Node) -> void:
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
				var mat := FactoryMaterialLibrary.get_material(mat_name)
				if mat != null:
					mi.set_surface_override_material(i, mat)
	for child in node.get_children():
		apply_materials(child)

class_name RasoAssets
extends RefCounted
## Carregador únic del kit Brutalista/Racionalista d'El Raso, la gasolinera i
## el Motel (`assets/models/raso_brutalist/`, models fets a Blender).
## Instancia el GLB, aplica `RasoMaterialLibrary` per nom de superfície i, si
## cal, hi afegeix col·lisió automàtica a partir de l'AABB.

const ROOT := "res://assets/models/raso_brutalist/"

## Àlies curt -> nom del fitxer GLB (sense extensió).
const MODELS := {
	&"church": "RB_Church",
	&"town_hall": "RB_TownHall",
	&"town_hall_flag": "RB_TownHallFlag",
	# Portes i naus d'El Raso; les cases les tria `RasoHouses` pel nom del GLB
	&"house_interior": "RB_HouseInterior",
	&"church_interior": "RB_ChurchInterior",
	&"town_hall_floor_a": "RB_TownHallFloorA",
	&"town_hall_floor_b": "RB_TownHallFloorB",
	&"town_hall_floor_c": "RB_TownHallFloorC",
	&"town_hall_stairs": "RB_TownHallStairs",
	&"town_hall_skylight": "RB_TownHallSkylight",
	&"door_panelled": "RB_DoorPanelled",
	&"door_plank": "RB_DoorPlank",
	&"door_boards": "RB_DoorBoards",
	&"door_tall": "RB_DoorTall",
	&"door_church": "RB_DoorChurch",
	&"door_clinic": "RB_DoorClinic",
	&"door_steel": "RB_DoorSteel",
	&"factory_cannery": "RB_FactoryCannery",
	&"factory_foundry": "RB_FactoryFoundry",
	&"factory_mill": "RB_FactoryMill",
	&"factory_stack": "RB_FactoryStack",
	&"house_2f": "RB_HouseBlock2F",
	&"house_1f": "RB_HouseBlock1F",
	&"factory": "RB_FactoryHall",
	&"factory_ruined": "RB_FactoryHallRuined",
	&"chimney": "RB_Chimney",
	&"gas_canopy": "RB_GasCanopy",
	&"fuel_pump": "RB_FuelPump",
	&"gas_shop": "RB_GasShop",
	&"gas_totem": "RB_GasTotem",
	&"motel_block": "RB_MotelBlock",
	&"hospital_tower": "RB_HospitalTower",
	&"hospital_porch": "RB_HospitalPorch",
	&"hospital_sign": "RB_HospitalSign",
	&"hospital_hood": "RB_HospitalHood",
	&"motel_sign": "RB_MotelSign",
	&"empty_pool": "RB_EmptyPool",
	&"fountain": "RB_PlazaFountain",
	&"welcome_sign": "RB_WelcomeSign",
	&"street_lamp": "RB_StreetLamp",
	&"power_pole": "RB_PowerPole",
	&"bench": "RB_Bench",
	&"bus_stop": "RB_BusStop",
	&"dumpster": "RB_Dumpster",
	&"car": "RB_CarSedan",
	&"car_wreck": "RB_CarWreck",
	&"rubble_chunks": "RB_RubbleChunks",
	&"lamp_column": "RB_LampColumn",
	&"bench_iron": "RB_BenchIron",
	&"bus_shelter": "RB_BusShelter",
	&"manhole_frame": "RB_ManholeFrame",
	&"facade_shutter": "RB_FacadeShutter",
	&"facade_downpipe": "RB_FacadeDownpipe",
	&"facade_aircon": "RB_FacadeAircon",
	&"car_saloon": "RB_CarSaloon",
	&"car_saloon_wreck": "RB_CarSaloonWreck",
	&"dead_tree_oak": "RB_DeadTreeOak",
	&"dead_tree_olive": "RB_DeadTreeOlive",
	&"fountain_stone": "RB_FountainStone",
	&"power_pole_wood": "RB_PowerPoleWood",
	&"ruin_wall": "RB_RuinWall",
	&"dead_tree": "RB_DeadTree",
	&"service_canopy": "RB_ServiceCanopy",
	&"service_shop": "RB_ServiceShop",
	&"price_totem": "RB_PriceTotem",
	&"pump_sixties": "RB_PumpSixties",
	&"stall_canvas": "RB_StallCanvas",
	&"stall_goods": "RB_StallGoods",
	&"string_lights": "RB_StringLights",
	&"stall_folded": "RB_StallFolded",
	&"shelf_goods": "RB_ShelfGoods",
	&"crate_produce": "RB_CrateProduce",
	&"dumpster_steel": "RB_DumpsterSteel",
	&"drum_steel": "RB_DrumSteel",
	&"crate_slats": "RB_CrateSlats",
	&"container_box": "RB_ContainerBox",
	&"barrel": "RB_Barrel",
	&"crate": "RB_Crate",
	&"container": "RB_Container",
	&"rubble": "RB_RubblePile",
	&"market_stall": "RB_MarketStall",
	&"motel_desk": "RB_MotelReceptionDesk",
	&"key_board": "RB_MotelKeyBoard",
	&"sofa": "RB_MotelSofa",
	&"armchair": "RB_MotelArmchair",
	&"coffee_table": "RB_MotelCoffeeTable",
	&"luggage_cart": "RB_MotelLuggageCart",
	&"ice_machine": "RB_MotelIceMachine",
	&"plant": "RB_MotelPlant",
	&"bed": "RB_MotelBed",
	&"nightstand": "RB_MotelNightstand",
	&"desk": "RB_MotelDesk",
	&"window": "RB_MotelWindow",
	&"painting": "RB_MotelPainting",
	&"ceiling_lamp": "RB_MotelCeilingLamp",
	&"sconce": "RB_MotelWallSconce",
	# Segona passada: desgast, reparacions, mercat i extras del Motel
	&"damp_patch": "RB_DampPatch",
	&"peel_paint_teal": "RB_PeelPaintTeal",
	&"peel_paint_ochre": "RB_PeelPaintOchre",
	&"repair_plate": "RB_RepairPlate",
	&"repair_mortar": "RB_RepairMortar",
	&"market_shelf": "RB_MarketShelf",
	&"produce_crate": "RB_ProduceCrate",
	&"motel_luggage_rack": "RB_MotelLuggageRack",
	&"motel_radiator": "RB_MotelRadiator",
	&"motel_tv": "RB_MotelTV",
	&"motel_notice_board": "RB_MotelNoticeBoard",
	&"motel_wardrobe": "RB_MotelWardrobe",
	&"motel_painting_b": "RB_MotelPaintingB",
	&"motel_floor_lamp": "RB_MotelFloorLamp",
	&"motel_mattress": "RB_MotelMattress",
	&"motel_mess_table": "RB_MotelMessTable",
	&"motel_inside_a": "RB_MotelInsideA",
	&"motel_inside_b": "RB_MotelInsideB",
	&"trash_bin": "RB_TrashBin",
	&"trash_bag": "RB_TrashBag",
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
		push_warning("RasoAssets: falta el model %s" % path)
		return null
	var ps := load(path) as PackedScene
	_scene_cache[path] = ps
	return ps


## Crea el model amb els materials del kit, sense afegir-lo a cap node.
static func make(asset: String) -> Node3D:
	var ps := _load_scene(path_for(asset))
	var inst := ps.instantiate() as Node3D if ps != null else null
	if inst != null:
		apply_materials(inst)
		AnimatedScreens.attach(inst)
	return inst


## Instancia un asset del kit d'El Raso. `pos` és l'origen autoritzat (base o
## punt de muntatge). `collide`: true afegeix col·lisió automàtica des de l'AABB.
static func spawn(parent: Node, asset: String, pos: Vector3, yaw_deg: float = 0.0,
		scale_f: float = 1.0, collide: bool = false, node_name: String = "") -> Node3D:
	var inst := make(asset)
	if inst == null:
		return null
	var display_name := String(MODELS.get(StringName(asset), StringName(asset)))
	inst.name = node_name if node_name != "" else "Hero_" + display_name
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
	LootPropCatalog.attach(wrapper, &"raso", asset)
	return wrapper


## Recorre l'arbre i substitueix cada material MAT_* pel material del kit.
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
				var mat := RasoMaterialLibrary.get_material(mat_name)
				if mat != null:
					mi.set_surface_override_material(i, mat)
	for child in node.get_children():
		apply_materials(child)

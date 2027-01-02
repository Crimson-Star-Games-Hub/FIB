class_name MansionAssets
extends RefCounted
const AMBIENT_FX := preload("res://scripts/ambient_fx.gd")
## Carregador únic dels assets hero fets a Blender. Originalment només cobria
## la mansió Art Deco (`assets/models/mansion_hero/`); ara també carrega els kits
## Brutalista/Racionalista de l'Hospital (`hospital_brutalist/`), l'Ajuntament
## (`ajuntament_brutalist/`), les cases, l'Església i la Platja del Naufragi
## (`platja_brutalist/`).
## Instancia el GLB, aplica `HeroMaterialLibrary` per nom de superfície i, si
## cal, hi afegeix col·lisió automàtica.

const ROOT := "res://assets/models/mansion_hero/"
const HOSPITAL_ROOT := "res://assets/models/hospital_brutalist/"
const CHURCH_ROOT := "res://assets/models/church_brutalist/"
const CASA_ROOT := "res://assets/models/casa_brutalist/"
const AJUNTAMENT_ROOT := "res://assets/models/ajuntament_brutalist/"
const PLATJA_ROOT := "res://assets/models/platja_brutalist/"

## Àlies curt -> nom del fitxer GLB de la mansió (sense extensió).
const MODELS := {
	&"column": "AD_Column_11m",
	&"monument": "AD_Monument",
	&"chandelier": "AD_Chandelier",
	&"sconce": "AD_WallSconce",
	&"relief": "AD_WallRelief",
	&"table": "AD_BanquetTable4m",
	&"chair": "AD_DiningChair",
	&"candelabra": "AD_Candelabra",
	&"bed": "AD_Bed",
	&"desk": "AD_DeskVIP",
	&"safe": "AD_Safe",
	&"sofa": "AD_Sofa",
	&"armchair": "AD_Armchair",
	&"coffee_table": "AD_CoffeeTable",
	&"console": "AD_ConsoleCabinet",
	&"display": "AD_DisplayCabinet",
	&"planter": "AD_Planter",
	&"rug": "AD_Rug",
	&"nightstand": "AD_Nightstand",
	&"table_lamp": "AD_TableLamp",
	&"plate": "AD_PlateSetting",
	&"books": "AD_BookStack",
	&"counter": "AD_KitchenCounter",
	&"sink": "AD_SinkCounter",
	&"range": "AD_RangeOven",
	&"fridge": "AD_Refrigerator",
	&"pantry": "AD_PantryShelf",
	&"wardrobe": "AD_Wardrobe",
	&"streetlamp": "AD_StreetLamp",
	&"gate_pillar": "AD_GatePillar",
	&"piano": "AD_GrandPiano",
	&"shell_hall": "AD_MansionHall",
	&"shell_stairs": "AD_MansionStairs",
	&"shell_banquet": "AD_MansionBanquet",
	&"shell_ballroom": "AD_MansionBallroom",
	&"shell_service": "AD_MansionService",
	&"shell_gallery": "AD_MansionGallery",
	&"shell_suites_west": "AD_MansionSuitesWest",
	&"shell_suites_east": "AD_MansionSuitesEast",
}

## Fase C: variants d'aspecte per als props repetits. L'àlies no canvia; cada
## spawn tria un fitxer de la llista amb un hash determinista de la posició, de
## manera que la mateixa escena sempre té la mateixa combinació i el nom del
## node continua sent el de l'àlies base.
const VARIANTS := {
	"church": {
		&"pew": ["CH_Pew", "CH_PewBook", "CH_PewWorn", "CH_PewTorn"],
	},
	"hospital": {
		&"crate": ["BH_Crate", "BH_CrateOpen", "BH_CrateTaped", "BH_CrateStack"],
	},
}

## Índex de variant determinista (hash de la posició quantitzada a 5 cm).
static func variant_index_for(kit: String, asset: String, pos: Vector3) -> int:
	var table: Dictionary = VARIANTS.get(kit, {})
	var list: Array = table.get(StringName(asset), [])
	if list.size() <= 1:
		return 0
	var hx := int(round(pos.x * 20.0))
	var hz := int(round(pos.z * 20.0))
	var hy := int(round(pos.y * 20.0))
	var h := (hx * 73856093) ^ (hz * 19349663) ^ (hy * 83492791) ^ hash(kit)
	return posmod(h, list.size())


## Nom de fitxer de la variant per a l'àlies i la posició (buit si no n'hi ha).
static func variant_file_for(kit: String, asset: String, pos: Vector3) -> String:
	var table: Dictionary = VARIANTS.get(kit, {})
	var list: Array = table.get(StringName(asset), [])
	if list.is_empty():
		return ""
	return String(list[variant_index_for(kit, asset, pos)])


## Àlies curt -> fitxer GLB del kit Brutalista de l'Hospital.
const HOSPITAL_MODELS := {
	&"bed": "BH_HospitalBed",
	&"iv": "BH_IVStand",
	&"cabinet": "BH_BedsideCabinet",
	&"monitor": "BH_FloorMonitor",
	&"stretcher": "BH_Stretcher",
	&"wheelchair": "BH_Wheelchair",
	&"med_cart": "BH_MedCart",
	&"cleaning_cart": "BH_CleaningCart",
	&"reception": "BH_ReceptionCounter",
	&"bench": "BH_WaitingBench",
	&"office_chair": "BH_OfficeChair",
	&"file_cabinet": "BH_FilingCabinet",
	&"op_table": "BH_OperatingTable",
	&"surgery_lamp": "BH_SurgicalLamp",
	&"scrub_sink": "BH_ScrubSink",
	&"inst_cabinet": "BH_InstrumentCabinet",
	&"anesthesia": "BH_AnesthesiaMachine",
	&"shelf": "BH_ShelfUnit",
	&"crate": "BH_Crate",
	&"oxygen": "BH_OxygenTank",
	&"vending": "BH_VendingMachine",
	&"strip_window": "BH_StripWindow",
	&"instrument_trolley": "BH_InstrumentTrolley",
	&"defib_cart": "BH_DefibCart",
	&"privacy_screen": "BH_PrivacyScreen",
	&"locker": "BH_SteelLocker",
	&"drum": "BH_Drum",
	&"pallet": "BH_PalletLoad",
	&"suction": "BH_SuctionUnit",
	&"gas_panel": "BH_WallGasPanel",
	&"caution_sign": "BH_CautionSign",
	&"bin": "BH_WasteBin",
	&"nurse_station": "BH_NurseStation",
	&"wall_tv": "BH_WallTV",
	&"water_dispenser": "BH_WaterDispenser",
	&"stool": "BH_Stool",
	&"wall_oxygen": "BH_WallOxygen",
	&"radiator": "BH_Radiator",
}

## Àlies curt -> fitxer GLB del kit Brutalista de l'Església de El Raso.
const CHURCH_MODELS := {
	&"pew": "CH_Pew",
	&"confessional": "CH_Confessional",
	&"altar": "CH_Altar",
	&"tabernacle": "CH_Tabernacle",
	&"crucifix": "CH_Crucifix",
	&"candelabra": "CH_Candelabra",
	&"altar_candlestick": "CH_AltarCandlestick",
	&"votive_rack": "CH_VotiveRack",
	&"baptismal_font": "CH_BaptismalFont",
	&"holy_water_stoup": "CH_HolyWaterStoup",
	&"ambo": "CH_Ambo",
	&"celebrant_chair": "CH_CelebrantChair",
	&"madonna": "CH_Madonna",
	&"christ_statue": "CH_ChristStatue",
	&"station_plaque": "CH_StationPlaque",
	&"wall_sconce": "CH_WallSconce",
	&"nave_pendant": "CH_NavePendant",
	&"sanctuary_lamp": "CH_SanctuaryLamp",
	&"debris_pile": "CH_DebrisPile",
	&"slit_window": "CH_SlitWindow",
	&"sacristy_cabinet": "CH_SacristyCabinet",
	&"credence_table": "CH_CredenceTable",
	&"sacristy_table": "CH_SacristyTable",
	&"side_altar": "CH_SideAltar",
	&"tabernacle_plinth": "CH_TabernaclePlinth",
	&"retable": "CH_Retable",
}

## Àlies curt -> fitxer GLB del kit Brutalista de l'Ajuntament.
const AJUNTAMENT_MODELS := {
	&"reception": "AH_ReceptionCounter",
	&"registry": "AH_RegistryCounter",
	&"desk": "AH_OfficeDesk",
	&"mayor_desk": "AH_MayorDesk",
	&"drafting_table": "AH_DraftingTable",
	&"computer": "AH_CRTComputer",
	&"chair": "AH_Chair",
	&"mayor_chair": "AH_MayorChair",
	&"plenum_table": "AH_PlenumTable",
	&"library_table": "AH_LibraryTable",
	&"podium": "AH_Podium",
	&"bench": "AH_Bench",
	&"bookshelf": "AH_Bookshelf",
	&"file_cabinet": "AH_FilingCabinet",
	&"display_case": "AH_DisplayCase",
	&"notice_board": "AH_NoticeBoard",
	&"map_board": "AH_MapBoard",
	&"portrait": "AH_Portrait",
	&"clock": "AH_WallClock",
	&"flag": "AH_FlagStand",
	&"planter": "AH_Planter",
	&"sofa": "AH_Sofa",
	&"coffee_table": "AH_CoffeeTable",
	&"sideboard": "AH_Sideboard",
	&"safe": "AH_Safe",
	&"floor_lamp": "AH_FloorLamp",
	&"emblem": "AH_CivicEmblem",
	&"bin": "AH_Bin",
	&"rug": "AH_Rug",
	&"desk_lamp": "AH_DeskLamp",
	&"portrait_b": "AH_PortraitB",
	&"pendant_globe": "AH_PendantGlobe",
	&"atrium_chandelier": "AH_AtriumChandelier",
}

## Àlies curt -> fitxer GLB del kit Brutalista de les cases d'El Raso.
const CASA_MODELS := {
	&"table": "CB_DiningTable",
	&"chair": "CB_Chair",
	&"sideboard": "CB_Sideboard",
	&"radio": "CB_Radio",
	&"kitchen_base": "CB_KitchenBase",
	&"kitchen_sink": "CB_KitchenSink",
	&"kitchen_stove": "CB_KitchenStove",
	&"wall_cabinet": "CB_WallCabinet",
	&"fridge": "CB_Fridge",
	&"bed": "CB_Bed",
	&"nightstand": "CB_Nightstand",
	&"table_lamp": "CB_TableLamp",
	&"wardrobe": "CB_Wardrobe",
	&"shelf": "CB_Shelf",
	&"wall_shelf": "CB_WallShelf",
	&"sofa": "CB_Sofa",
	&"armchair": "CB_Armchair",
	&"coffee_table": "CB_CoffeeTable",
	&"rug": "CB_Rug",
	&"painting_a": "CB_PaintingA",
	&"painting_b": "CB_PaintingB",
	&"painting_c": "CB_PaintingC",
	&"clock": "CB_WallClock",
	&"mirror": "CB_Mirror",
	&"plant": "CB_Plant",
	&"doormat": "CB_Doormat",
	&"crate": "CB_Crate",
	&"toolbox": "CB_Toolbox",
	&"tools": "CB_Tools",
	&"cardboard_box": "CB_CardboardBox",
	&"bottle": "CB_Bottle",
	&"bucket": "CB_Bucket",
	&"basketball": "CB_Basketball",
	&"basket_hoop": "CB_BasketHoop",
	&"fish_net": "CB_FishNet",
	&"cup": "CB_Cup",
	&"pot": "CB_Pot",
	&"pan": "CB_Pan",
	&"books": "CB_Books",
	&"table_worn": "CB_DiningTableWorn",
	&"chair_broken": "CB_ChairBroken",
	&"sofa_worn": "CB_SofaWorn",
	&"stove_dirty": "CB_KitchenStoveDirty",
	&"kitchen_base_worn": "CB_KitchenBaseWorn",
	&"fridge_broken": "CB_FridgeBroken",
	&"wall_peel": "CB_WallPeel",
	&"wall_mold": "CB_WallMold",
	&"wall_brick": "CB_WallBrickPatch",
	&"wall_crack": "CB_WallCrack",
	&"plaster_rubble": "CB_PlasterRubble",
	&"bottle_broken": "CB_BottleBroken",
}

## Àlies curt -> fitxer GLB del kit Brutalista de la Platja del Naufragi.
const PLATJA_MODELS := {
	&"ship": "PB_CSCLEuropa",
	&"container_blue": "PB_ContainerBlue",
	&"container_orange": "PB_ContainerOrange",
	&"container_green": "PB_ContainerGreen",
	&"container_white": "PB_ContainerWhite",
	&"lighthouse": "PB_Lighthouse",
	&"coast_station": "PB_CoastStation",
	&"jetty_slab": "PB_JettySlab",
	&"jetty_broken": "PB_JettyBroken",
	&"breakwater": "PB_BreakwaterBlock",
	&"seawall": "PB_SeaWallSegment",
	&"guardrail": "PB_GuardRail",
	&"fita": "PB_FitaMarker",
	&"lifeboat": "PB_Lifeboat",
	&"crate": "PB_CargoCrate",
	&"crate_open": "PB_CargoCrateOpen",
	&"barrel_blue": "PB_OilBarrelBlue",
	&"barrel_rust": "PB_OilBarrelRust",
	&"pallet": "PB_Pallet",
	&"rope_coil": "PB_RopeCoil",
	&"campfire": "PB_Campfire",
	&"scav_tent": "PB_ScavTent",
	&"drift_log_a": "PB_DriftLogA",
	&"drift_log_b": "PB_DriftLogB",
	&"hull_plate": "PB_HullPlate",
	&"buoy": "PB_WreckBuoy",
	&"pine_a": "PB_PineA",
	&"pine_b": "PB_PineB",
	&"shrub": "PB_Shrub",
	&"dune_grass": "PB_DuneGrass",
	&"dune_a": "PB_DuneA",
	&"dune_b": "PB_DuneB",
	&"rubble": "PB_RubblePile",
	&"kelp": "PB_KelpDebris",
}

static var _scene_cache: Dictionary = {}


static func path_for(asset: String) -> String:
	var key := StringName(asset)
	var file: String = MODELS.get(key, str(key))
	return ROOT + file + ".glb"


static func hospital_path_for(asset: String) -> String:
	var key := StringName(asset)
	var file: String = HOSPITAL_MODELS.get(key, str(key))
	return HOSPITAL_ROOT + file + ".glb"


static func church_path_for(asset: String) -> String:
	var key := StringName(asset)
	var file: String = CHURCH_MODELS.get(key, str(key))
	return CHURCH_ROOT + file + ".glb"


static func ajuntament_path_for(asset: String) -> String:
	var key := StringName(asset)
	var file: String = AJUNTAMENT_MODELS.get(key, str(key))
	return AJUNTAMENT_ROOT + file + ".glb"


static func casa_path_for(asset: String) -> String:
	var key := StringName(asset)
	var file: String = CASA_MODELS.get(key, str(key))
	return CASA_ROOT + file + ".glb"


static func platja_path_for(asset: String) -> String:
	var key := StringName(asset)
	var file: String = PLATJA_MODELS.get(key, str(key))
	return PLATJA_ROOT + file + ".glb"


static func _load_scene(path: String) -> PackedScene:
	if _scene_cache.has(path):
		return _scene_cache[path]
	if not ResourceLoader.exists(path):
		push_warning("MansionAssets: falta el model %s" % path)
		return null
	var ps := load(path) as PackedScene
	_scene_cache[path] = ps
	return ps


static func _display_name(models: Dictionary, asset: String) -> String:
	return String(models.get(StringName(asset), StringName(asset)))


## Instancia un asset de la mansió. `pos` és l'origen autoritzat (base o punt
## de muntatge). `collide`: true afegeix col·lisió automàtica des de l'AABB.
static func spawn(parent: Node, asset: String, pos: Vector3, yaw_deg: float = 0.0,
		scale_f: float = 1.0, collide: bool = false, node_name: String = "") -> Node3D:
	return _spawn_from(parent, path_for(asset), _display_name(MODELS, asset), pos,
		yaw_deg, scale_f, collide, node_name, &"mansion", asset)


## Instancia un asset del kit Brutalista de l'Hospital.
static func spawn_hospital(parent: Node, asset: String, pos: Vector3, yaw_deg: float = 0.0,
		scale_f: float = 1.0, collide: bool = false, node_name: String = "") -> Node3D:
	var file := String(HOSPITAL_MODELS.get(StringName(asset), str(asset)))
	var variant := variant_file_for("hospital", asset, pos)
	if not variant.is_empty():
		file = variant
	return _spawn_from(parent, HOSPITAL_ROOT + file + ".glb",
		_display_name(HOSPITAL_MODELS, asset), pos, yaw_deg, scale_f, collide, node_name,
		&"hospital", asset)


## Instancia un asset del kit Brutalista de l'Església de El Raso.
static func spawn_church(parent: Node, asset: String, pos: Vector3, yaw_deg: float = 0.0,
		scale_f: float = 1.0, collide: bool = false, node_name: String = "") -> Node3D:
	var file := String(CHURCH_MODELS.get(StringName(asset), str(asset)))
	var variant := variant_file_for("church", asset, pos)
	if not variant.is_empty():
		file = variant
	return _spawn_from(parent, CHURCH_ROOT + file + ".glb",
		_display_name(CHURCH_MODELS, asset), pos, yaw_deg, scale_f, collide, node_name,
		&"church", asset)


## Instancia un asset del kit Brutalista de l'Ajuntament.
static func spawn_ajuntament(parent: Node, asset: String, pos: Vector3, yaw_deg: float = 0.0,
		scale_f: float = 1.0, collide: bool = false, node_name: String = "") -> Node3D:
	return _spawn_from(parent, ajuntament_path_for(asset), _display_name(AJUNTAMENT_MODELS, asset),
		pos, yaw_deg, scale_f, collide, node_name, &"ajuntament", asset)


## Instancia un asset del kit Brutalista de les cases d'El Raso.
static func spawn_casa(parent: Node, asset: String, pos: Vector3, yaw_deg: float = 0.0,
		scale_f: float = 1.0, collide: bool = false, node_name: String = "") -> Node3D:
	return _spawn_from(parent, casa_path_for(asset), _display_name(CASA_MODELS, asset),
		pos, yaw_deg, scale_f, collide, node_name, &"casa", asset)


## Instancia un asset del kit Brutalista de la Platja del Naufragi.
static func spawn_platja(parent: Node, asset: String, pos: Vector3, yaw_deg: float = 0.0,
		scale_f: float = 1.0, collide: bool = false, node_name: String = "") -> Node3D:
	return _spawn_from(parent, platja_path_for(asset), _display_name(PLATJA_MODELS, asset),
		pos, yaw_deg, scale_f, collide, node_name, &"platja", asset)


static func _spawn_from(parent: Node, path: String, display_name: String, pos: Vector3,
		yaw_deg: float, scale_f: float, collide: bool, node_name: String,
		kit: StringName = &"", asset: String = "") -> Node3D:
	var ps := _load_scene(path)
	if ps == null:
		return null
	var inst := ps.instantiate() as Node3D
	if inst == null:
		return null
	inst.name = node_name if node_name != "" else "Hero_" + display_name
	_apply_hero_materials(inst)
	AnimatedScreens.attach(inst)
	# L'envolcall evita que l'AABB local inclogui el transform del node.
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
		var aabb := local_aabb(inst)
		if aabb.size.length_squared() > 0.0001:
			PropCollision.add_for_prop(wrapper, aabb, display_name)
	if kit != &"":
		LootPropCatalog.attach(wrapper, kit, asset)
	AMBIENT_FX.attach_piece(wrapper, display_name)
	return wrapper


## Recorre l'arbre i substitueix cada material MAT_* pel material hero.
static func _apply_hero_materials(node: Node) -> void:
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
				var hero := HeroMaterialLibrary.get_material(mat_name)
				if hero != null:
					mi.set_surface_override_material(i, hero)
	for child in node.get_children():
		_apply_hero_materials(child)


## AABB local de totes les malles de l'arbre (relativa a l'arrel).
static func local_aabb(root: Node) -> AABB:
	var boxes: Array[AABB] = []
	_collect_aabbs(root, Transform3D.IDENTITY, boxes)
	if boxes.is_empty():
		return AABB()
	var out := boxes[0]
	for i in range(1, boxes.size()):
		out = out.merge(boxes[i])
	return out


static func _collect_aabbs(node: Node, parent_xform: Transform3D, out: Array[AABB]) -> void:
	var xform := parent_xform
	if node is Node3D:
		xform = parent_xform * (node as Node3D).transform
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			out.append(_xform_aabb(mi.mesh.get_aabb(), xform))
	for child in node.get_children():
		_collect_aabbs(child, xform, out)


static func _xform_aabb(aabb: AABB, xform: Transform3D) -> AABB:
	var out := AABB()
	var started := false
	for x in [aabb.position.x, aabb.end.x]:
		for y in [aabb.position.y, aabb.end.y]:
			for z in [aabb.position.z, aabb.end.z]:
				var p: Vector3 = xform * Vector3(x, y, z)
				if not started:
					out = AABB(p, Vector3.ZERO)
					started = true
				else:
					out = out.expand(p)
	return out

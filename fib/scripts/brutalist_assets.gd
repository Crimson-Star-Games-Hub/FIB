class_name BrutalistAssets
extends RefCounted
## Carregador central dels kits Brutalista/Racionalista del clavegueram i del
## búnker, amb el mateix patró que `MansionAssets` per als assets de l'hospital
## i de la mansió. Instancia el GLB, substitueix cada material `MAT_*` pel
## material PBR de `BrutalistMaterialLibrary` (que alhora delega a
## `HeroMaterialLibrary` pels noms compartits) i afegeix col·lisió opcional.

const BURNT_DARKENING := 0.8
const CLAVEGUERAM_ROOT := "res://assets/models/clavegueram_brutalist/"
const BUNKER_ROOT := "res://assets/models/bunker_brutalist/"

const CLAVEGUERAM_MODELS := {
	&"sluice_gate": "CV_SluiceGate",
	&"pump": "CV_PumpUnit",
	&"valve_stand": "CV_ValveStand",
	&"pipe_manifold": "CV_PipeManifold",
	&"floor_grate": "CV_FloorGrate",
	&"ladder": "CV_SteelLadder",
	&"hatch_cover": "CV_HatchCover",
	&"bulkhead_light": "CV_BulkheadLight",
	&"hanging_lamp": "CV_HangingLamp",
	&"control_cabinet": "CV_ControlCabinet",
	&"junction_box": "CV_JunctionBox",
	&"tool_cart": "CV_ToolCart",
	&"barrier": "CV_Barrier",
	&"barrel": "CV_Barrel",
	&"crate": "CV_Crate",
	&"rubble": "CV_RubblePile",
	&"depth_gauge": "CV_DepthGauge",
	&"chain_hoist": "CV_ChainHoist",
	&"fan": "CV_FanUnit",
	&"beacon": "CV_EmergencyBeacon",
	&"cable_tray": "CV_CableTray",
	&"pipe_run": "CV_PipeRun",
}

const BUNKER_MODELS := {
	&"security_desk": "BK_SecurityDesk",
	&"locker": "BK_Locker",
	&"weapon_rack": "BK_WeaponRack",
	&"console": "BK_Console",
	&"operator_chair": "BK_OperatorChair",
	&"server_rack": "BK_ServerRack",
	&"status_board": "BK_StatusBoard",
	&"inhibitor": "BK_InhibitorMachine",
	&"generator": "BK_GeneratorUnit",
	&"fuel_tank": "BK_FuelTank",
	&"fuel_barrel": "BK_FuelBarrel",
	&"storage_rack": "BK_StorageRack",
	&"supply_crate": "BK_SupplyCrate",
	&"ammo_crate": "BK_AmmoCrate",
	&"bench": "BK_Bench",
	&"radio": "BK_RadioUnit",
	&"power_box": "BK_PowerBox",
	&"ceiling_lamp": "BK_CeilingLamp",
	&"emergency_light": "BK_EmergencyLight",
	&"vent_fan": "BK_VentilationFan",
	&"vent_duct": "BK_VentDuct",
	&"ladder": "BK_Ladder",
	&"cable_tray": "BK_CableTray",
	&"wall_pipe": "BK_WallPipe",
	&"rubble": "BK_RubblePile",
	&"terminal": "BK_ControlTerminal",
	&"sign_plate": "BK_SignPlate",
}

## Fase C: àlies amb un model HERO propi (fora del kit) que substitueix el
## GLB antic sense canviar l'àlies ni el nom del node.
const BUNKER_HERO_OVERRIDES := {
	&"terminal": "res://assets/models/hero_extra/HE_ControlTerminal.glb",
}

static var _scene_cache: Dictionary = {}


static func path_for(root: String, models: Dictionary, asset: String) -> String:
	var key := StringName(asset)
	var file: String = models.get(key, str(key))
	return root + file + ".glb"


static func clavegueram_path_for(asset: String) -> String:
	return path_for(CLAVEGUERAM_ROOT, CLAVEGUERAM_MODELS, asset)


static func bunker_path_for(asset: String) -> String:
	var key := StringName(asset)
	if BUNKER_HERO_OVERRIDES.has(key):
		return String(BUNKER_HERO_OVERRIDES[key])
	return path_for(BUNKER_ROOT, BUNKER_MODELS, asset)


static func _load_scene(path: String) -> PackedScene:
	if _scene_cache.has(path):
		return _scene_cache[path]
	if not ResourceLoader.exists(path):
		push_warning("BrutalistAssets: falta el model %s" % path)
		return null
	var ps := load(path) as PackedScene
	_scene_cache[path] = ps
	return ps


static func spawn_clavegueram(parent: Node, asset: String, pos: Vector3,
		yaw_deg: float = 0.0, scale_f: float = 1.0, collide: bool = false,
		node_name: String = "") -> Node3D:
	return _spawn(parent, clavegueram_path_for(asset), CLAVEGUERAM_MODELS, asset,
		pos, yaw_deg, scale_f, collide, node_name, &"clavegueram")


## Amb `loot` fals, la peça no es pot escorcollar.
static func spawn_bunker(parent: Node, asset: String, pos: Vector3,
		yaw_deg: float = 0.0, scale_f: float = 1.0, collide: bool = false,
		node_name: String = "", loot := true) -> Node3D:
	return _spawn(parent, bunker_path_for(asset), BUNKER_MODELS, asset,
		pos, yaw_deg, scale_f, collide, node_name, &"bunker" if loot else &"")


static func _spawn(parent: Node, path: String, models: Dictionary, asset: String,
		pos: Vector3, yaw_deg: float, scale_f: float, collide: bool,
		node_name: String, kit: StringName = &"") -> Node3D:
	var ps := _load_scene(path)
	if ps == null:
		return null
	var inst := ps.instantiate() as Node3D
	if inst == null:
		return null
	var display_name := String(models.get(StringName(asset), StringName(asset)))
	inst.name = node_name if node_name != "" else "Hero_" + display_name
	apply_brutalist_materials(inst)
	AnimatedScreens.attach(inst)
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
	if kit != &"":
		LootPropCatalog.attach(wrapper, kit, asset)
	return wrapper


## Substitueix cada material `MAT_*` del GLB pel de la biblioteca Brutalista
## (que alhora reutilitza els materials compartits de l'hospital).
static func apply_brutalist_materials(node: Node) -> void:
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
				var mat := BrutalistMaterialLibrary.get_material(mat_name)
				if mat != null:
					mi.set_surface_override_material(i, mat)
	for child in node.get_children():
		apply_brutalist_materials(child)


static func _collect_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node as MeshInstance3D)
	for child in node.get_children():
		_collect_meshes(child, out)


## Duplica la primera superfície que porta `mat_name` i en retorna el material
## duplicat (per poder encendre'l/apagar-lo sense afectar altres assets).
static func duplicate_named_material(root: Node, mat_name: String) -> StandardMaterial3D:
	return isolate_named_material(root, mat_name)


## Apaga i ennegreix una peça: cap superfície no emet llum. Duplica els
## materials perquè la resta d'instàncies no canviïn.
static func burn_out(root: Node) -> void:
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(root, meshes)
	var burnt := {}
	for mi in meshes:
		for i in range(mi.mesh.get_surface_count()):
			var mat := mi.get_active_material(i) as BaseMaterial3D
			if mat == null or not mat.emission_enabled:
				continue
			if not burnt.has(mat):
				var dup := mat.duplicate() as BaseMaterial3D
				dup.emission_enabled = false
				dup.albedo_color = mat.albedo_color.darkened(BURNT_DARKENING)
				burnt[mat] = dup
			mi.set_surface_override_material(i, burnt[mat])


## Duplica el material `mat_name` una sola vegada i el assigna a totes les
## superfícies de l'arbre que originalment el feien servir. Així es pot canviar
## l'emissió d'una instància concreta sense tocar la resta d'assets.
static func isolate_named_material(root: Node, mat_name: String) -> StandardMaterial3D:
	var meshes: Array[MeshInstance3D] = []
	_collect_meshes(root, meshes)
	var dup: StandardMaterial3D = null
	var matches: Array = []
	for mi in meshes:
		for i in range(mi.mesh.get_surface_count()):
			var mat := mi.get_surface_override_material(i)
			if mat == null:
				mat = mi.mesh.surface_get_material(i)
			if mat != null and String(mat.resource_name) == mat_name and mat is StandardMaterial3D:
				matches.append([mi, i])
				if dup == null:
					dup = (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
					dup.resource_name = mat_name
	if dup == null:
		return null
	for item in matches:
		var mi2: MeshInstance3D = item[0]
		mi2.set_surface_override_material(int(item[1]), dup)
	return dup

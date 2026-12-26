class_name RanchAssets
extends RefCounted
## Carregador únic del kit de la **casa ranchera** (`assets/models/ranch_austere/`,
## models fets amb Blender). Instància el GLB, aplica `RanchMaterialLibrary`
## per nom de superfície (`MAT_*`) i, si cal, afegeix col·lisió automàtica a
## partir de l'AABB. Les tanques, la parada i el cobert obert es munten amb
## col·lisió explícita als mòduls del món perquè quedin transitables.

const ROOT := "res://assets/models/ranch_austere/"

## Àlies curt -> nom del fitxer GLB (sense extensió).
const MODELS := {
	&"ranch_house": "RA_RanchHouse",
	&"ranch_shack": "RA_RanchShack",
	&"ranch_barn": "RA_RanchBarn",
	&"farm_stand": "RA_FarmStand",
	&"fence_segment": "RA_FenceSegment",
	&"fence_gate": "RA_FenceGate",
	&"trough": "RA_Trough",
	&"hay_bale": "RA_HayBale",
	&"water_pump": "RA_WaterPump",
	&"pump_rotor": "RA_PumpRotor",
	&"scarecrow": "RA_Scarecrow",
	&"crop_tomato": "RA_CropTomato",
	&"crop_cabbage": "RA_CropCabbage",
	&"crop_corn": "RA_CropCorn",
	&"crop_wheat": "RA_CropWheat",
	# Fruites i verdures soltes (parada, cistelles i decoració del ranxo).
	&"produce_tomato": "RA_ProduceTomato",
	&"produce_apple": "RA_ProduceApple",
	&"produce_melon": "RA_ProduceMelon",
	&"produce_pepper": "RA_ProducePepper",
	&"produce_cabbage": "RA_ProduceCabbage",
	&"produce_lettuce": "RA_ProduceLettuce",
	&"produce_corn": "RA_ProduceCorn",
	&"produce_carrot": "RA_ProduceCarrot",
	# Mòduls de casa reutilitzables per a futures cases (la casa bonica i la
	# xavola de Paco comparteixen aquests constructors).
	&"house_wall": "RA_HouseWall",
	&"house_window_shutter": "RA_HouseWindowShutter",
	&"house_door": "RA_HouseDoor",
	&"house_roof": "RA_HouseRoof",
	&"house_chimney": "RA_HouseChimney",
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
		push_warning("RanchAssets: falta el model %s" % path)
		return null
	var ps := load(path) as PackedScene
	_scene_cache[path] = ps
	return ps


## Instancia un asset de la casa ranchera. `pos` és l'origen autoritzat (base a
## Y=0). `collide` afegeix col·lisió automàtica des de l'AABB del model.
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
	inst.name = node_name if node_name != "" else "Ranch_" + display_name
	_apply_materials(inst)
	var wrapper := Node3D.new()
	wrapper.name = inst.name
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
	return wrapper


## Recorre l'arbre i substitueix cada material MAT_* pel material del projecte.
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
				var mat := RanchMaterialLibrary.get_material(mat_name)
				if mat != null:
					mi.set_surface_override_material(i, mat)
	for child in node.get_children():
		_apply_materials(child)

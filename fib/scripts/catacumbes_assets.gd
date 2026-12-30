class_name CatacumbesAssets
extends RefCounted
## Carregador central del kit Brutalista/Racionalista de les Catacumbes de
## l'Església de El Raso. Instancia el GLB de Blender, substitueix cada
## superfície `MAT_*` pel material PBR de `CatacumbaMaterialLibrary` (que
## reutilitza els catàlegs Brutalista i Hero per als noms compartits) i afegeix
## col·lisió opcional amb `PropCollision`.

const ROOT := "res://assets/models/catacumbes_brutalist/"

const MODELS := {
	&"loculus": "CT_LoculusNiche",
	&"loculus_broken": "CT_LoculusBroken",
	&"loculus_sealed": "CT_LoculusSealed",
	&"bone_stack": "CT_BoneStack",
	&"ossuary_pile": "CT_OssuaryPile",
	&"sarcophagus": "CT_Sarcophagus",
	&"sarcophagus_open": "CT_SarcophagusOpen",
	&"sarcophagus_worn": "CT_SarcophagusWorn",
	&"altar_reliquary": "CT_AltarReliquary",
	&"reliquary_box": "CT_ReliquaryBox",
	&"candle_cluster": "CT_CandleCluster",
	&"candle_stubs": "CT_CandleStubs",
	&"bone_scatter": "CT_BoneScatter",
	&"oil_lamp": "CT_OilLamp",
	&"stone_bench": "CT_StoneBench",
	&"plaque": "CT_FuneraryPlaque",
	&"urn": "CT_Urn",
	&"urn_broken": "CT_UrnBroken",
	&"grille": "CT_IronGrille",
	&"grille_bent": "CT_IronGrilleBent",
	&"rubble": "CT_RubblePile",
	&"floor_chips": "CT_FloorChips",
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
		push_warning("CatacumbesAssets: falta el model %s" % path)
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
	LootPropCatalog.attach(wrapper, &"catacumbes", asset)
	return wrapper


## Substitueix cada material `MAT_*` pel de la biblioteca de les catacumbes.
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
				var mat := CatacumbaMaterialLibrary.get_material(mat_name)
				if mat != null:
					mi.set_surface_override_material(i, mat)
	for child in node.get_children():
		apply_materials(child)

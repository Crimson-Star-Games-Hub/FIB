class_name PackPropDresser
extends PropDresser
## Vesteix una escena amb els packs nous (PSX Mega Pack i Survival_Full_Pack)
## segons la zona. Hereta de `PropDresser` el carregador d'assets, el càlcul
## d'AABB i el doble cara, i només afegeix la lectura de taules i el suport
## per extreure malles individuals del GLB del Survival Pack.
##
## Afegiu aquest node a una escena amb `zone` = mansion / hospital / raso /
## clavegueram / bunker / ajuntament.

const Tables := preload("res://scripts/pack_prop_tables.gd")

@export var zone: StringName = &"mansion"

var _survival_scene: PackedScene


func _ready() -> void:
	_refresh_support_cache()
	for entry in Tables.for_zone(zone):
		_spawn_entry(entry)
	preload("res://scripts/static_batcher.gd").apply_shadow_policy(self)


func _spawn_entry(entry: Dictionary) -> void:
	var pos: Vector3 = entry.get("pos", Vector3.ZERO)
	var scale: float = float(entry.get("scale", 1.0))
	var yaw: float = float(entry.get("yaw", 0.0))
	var path := String(entry.get("path", ""))
	var allow_snap := String(entry.get("snap", "floor")) != "none"
	# Els props de paret/sostre no s'han de deixar caure al terra.
	if not entry.has("snap") and _looks_wall_mounted(path, pos):
		allow_snap = false
	if String(entry.get("kind", "")) == "psx":
		_spawn(path, pos, scale, yaw, allow_snap)
	elif String(entry.get("kind", "")) == "surv":
		_spawn_survival(String(entry.get("mesh", "")), pos, scale, yaw, allow_snap)


func _looks_wall_mounted(path: String, pos: Vector3) -> bool:
	if pos.y <= 2.0:
		return false
	for token in ["painting", "clock", "cobweb", "ceiling_lamp", "vent", "pipe_1", "tv_mp"]:
		if path.contains(token):
			return true
	return false


## Carrega (una sola vegada) l'escena del Survival Pack i n'extreu la malla
## demanada; la posa a terra com la resta de props.
func _spawn_survival(mesh_name: String, pos: Vector3, scale: float, yaw: float, allow_snap := true) -> Node3D:
	if _survival_scene == null:
		var res: Resource = load(Tables.SURV)
		if res is PackedScene:
			_survival_scene = res as PackedScene
	if _survival_scene == null:
		return null
	var source: Node = _survival_scene.instantiate()
	if source == null:
		return null
	var node: Node = source.find_child(mesh_name, true, false)
	if node == null:
		source.queue_free()
		return null
	var dup: Node = node.duplicate()
	source.queue_free()
	if not (dup is Node3D):
		dup.queue_free()
		return null

	var wrapper := Node3D.new()
	wrapper.name = mesh_name
	add_child(wrapper)
	var body := dup as Node3D
	body.position = Vector3.ZERO
	body.rotation = Vector3.ZERO
	wrapper.add_child(body)
	_apply_double_sided(wrapper)

	var authored := _subtree_aabb(wrapper)
	wrapper.scale = Vector3.ONE * scale
	wrapper.rotation_degrees.y = yaw
	if authored.size.length_squared() > 0.0001:
		wrapper.position = Vector3(pos.x, pos.y - authored.position.y * scale, pos.z)
	else:
		wrapper.position = pos
	if allow_snap:
		_snap_node_to_support(wrapper, authored)
	if authored.size.length_squared() > 0.0001:
		PropCollision.add_for_prop(wrapper, authored, mesh_name)
	return wrapper

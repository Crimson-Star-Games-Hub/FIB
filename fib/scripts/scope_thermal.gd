class_name ScopeThermal
extends RefCounted
## Pinta de calor els cossos vius mentre es mira per una mira tèrmica i els torna
## com eren en acabar. Les parets continuen tapant: només canvia el material.

const SHADER := preload("res://shaders/thermal_body.gdshader")
## Qui fa calor. Les màquines en fan poca i els morts gens.
const GROUPS: Array[StringName] = [&"enemies", &"npcs", &"companions", &"livestock"]
const RANGE := 260.0
## Calor de la pell, de la roba i del motor d'una màquina.
const SKIN := 1.0
const CLOTH := 0.34
const MACHINE := 0.20
## Shaders que tapen la calor: el cabell queda fred.
const COLD_SHADERS: Array[String] = ["character_hair"]
const CLOTH_SHADERS: Array[String] = ["character_cloth", "character_gear"]
const REFRESH := 0.4

static var _materials: Dictionary = {}

## Malla → material que hi havia abans.
var _painted: Dictionary = {}
var _left := 0.0


func update(delta: float, camera: Camera3D) -> void:
	_left -= delta
	if _left > 0.0:
		return
	_left = REFRESH
	for group in GROUPS:
		for node in camera.get_tree().get_nodes_in_group(group):
			var body := node as Node3D
			if body == null or body.global_position.distance_to(camera.global_position) > RANGE:
				continue
			if body.has_method("is_dead") and bool(body.call("is_dead")):
				_cool(body)
			else:
				_warm(body, MACHINE if body is Sentinel else 0.0)


func clear() -> void:
	_left = 0.0
	for mesh in _painted:
		if is_instance_valid(mesh):
			(mesh as MeshInstance3D).material_override = _painted[mesh]
	_painted.clear()


func is_painted(mesh: MeshInstance3D) -> bool:
	return _painted.has(mesh)


func _warm(body: Node3D, flat_heat: float) -> void:
	for node in body.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		if _painted.has(mesh) or mesh.mesh == null or _is_weapon(mesh, body):
			continue
		var heat := flat_heat if flat_heat > 0.0 else _heat_of(mesh)
		if heat <= 0.0:
			continue
		_painted[mesh] = mesh.material_override
		mesh.material_override = _material(heat)


func _cool(body: Node3D) -> void:
	for node in body.find_children("*", "MeshInstance3D", true, false):
		if _painted.has(node):
			(node as MeshInstance3D).material_override = _painted[node]
			_painted.erase(node)


## L'arma que porta a la mà és freda.
static func _is_weapon(mesh: Node, body: Node) -> bool:
	var node := mesh.get_parent()
	while node != null and node != body:
		if String(node.name).begins_with("HeroWeaponModel"):
			return true
		node = node.get_parent()
	return false


static func _heat_of(mesh: MeshInstance3D) -> float:
	var mat := mesh.get_active_material(0) as ShaderMaterial
	if mat == null or mat.shader == null:
		return SKIN
	var file := mat.shader.resource_path.get_file().get_basename()
	if COLD_SHADERS.has(file):
		return 0.0
	return CLOTH if CLOTH_SHADERS.has(file) else SKIN


static func _material(heat: float) -> ShaderMaterial:
	if not _materials.has(heat):
		var mat := ShaderMaterial.new()
		mat.shader = SHADER
		mat.set_shader_parameter("heat", heat)
		_materials[heat] = mat
	return _materials[heat]

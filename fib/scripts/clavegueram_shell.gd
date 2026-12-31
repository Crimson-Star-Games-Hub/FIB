class_name ClavegueramShell
extends "res://scripts/world_builder.gd"
## Arquitectura del clavegueram d'El Raso: galeria de formigó encofrat amb
## pòrtics, voreres i canal, el ramal de les bombes i el de l'enderroc. El que es
## veu són els models `CV_*Gallery`, `CV_*Room` (`pilot_sewer_inside.py`); aquí
## hi ha les col·lisions, els paviments i l'aigua.

const ASSETS := preload("res://scripts/brutalist_assets.gd")

const MAIN_HALF := 5.0
const MAIN_Z0 := -30.0
const MAIN_Z1 := 32.0
const WALL_T := 0.5
const CEIL_H := 4.42
const WALK_H := 0.28
const WALK_X := 3.45
const WALK_W := 2.58
const BRANCH_HALF := 4.0
const BRANCH_LEN := 21.0
const BRANCH_CEIL_H := 4.26
const BRANCH_WALK_H := 0.22
const PLATFORM_H := 0.30
const PLATFORM_Z0 := 14.4

# Obertures de les sales laterals d'exploració (amplies des de la galeria
# principal). Les sales les construeix `clavegueram_chambers.gd`.
const EAST_DOOR_Z0 := 17.0
const EAST_DOOR_Z1 := 20.0
const WEST_DOOR_Z0 := 8.5
const WEST_DOOR_Z1 := 11.5
const NORTH_DOOR_X0 := -1.5
const NORTH_DOOR_X1 := 1.5
const SIDE_DOOR_H := 2.8

const WATER_Y := 0.06
## El canal continua més enllà de la reixa, dins la volta.
const CULVERT_Z1 := 37.85
const CANAL_HALF := 2.1
const BRANCH_CANAL_HALF := 1.56
const FLOW := 0.16
## Els paviments queden una mica per sobre de la seva col·lisió.
const PAVE_LIFT := 0.003


## Sala de Blender. No és un moble: les auditories la tracten com l'estructura.
func model(file: String, parent: Node3D) -> Node3D:
	var node := ASSETS.spawn_clavegueram(parent, file, Vector3.ZERO)
	if node == null:
		return null
	node.remove_meta(&"fib_asset")
	node.set_meta(&"fib_envelope", true)
	CasaRasoFinishes.apply(node, SewerFinishes.materials())
	return node


func _node(node_name: String, parent: Node3D = null) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	(parent if parent != null else scene_root).add_child(node)
	return node


## Mur sense malla que recolza a la cota `pos.y`.
func wall_box(parent: Node3D, size: Vector3, pos: Vector3) -> StaticBody3D:
	return solid(size, pos + Vector3.UP * size.y * 0.5, parent)


func pave(parent: Node3D, x0: float, x1: float, z0: float, z1: float, y: float, piece := Vector2(1.18, 1.0)) -> void:
	CasaRasoFinishes.pave(parent, x0, x1, z0, z1, y + PAVE_LIFT, SewerFinishes.floor_material(piece))


func _water(parent: Node3D, half: float, z0: float, z1: float, flow: Vector2) -> void:
	var sheet := CasaRasoFinishes.pave(parent, -half, half, z0, z1, WATER_Y, SewerFinishes.water(half * 2.0, flow))
	sheet.name = "Aigua"


func build_main_gallery() -> Node3D:
	var root := _node("GaleriaPrincipal")
	var z_mid := (MAIN_Z0 + MAIN_Z1) * 0.5
	var length := MAIN_Z1 - MAIN_Z0
	var top := CEIL_H + 0.45
	solid(Vector3(10.0, 0.4, length), Vector3(0.0, -0.2, z_mid), root)
	solid(Vector3(10.0, 0.5, length + 1.0), Vector3(0.0, CEIL_H + 0.25, z_mid), root)
	for side in [-1.0, 1.0]:
		solid(Vector3(WALK_W, WALK_H, length), Vector3(side * WALK_X, WALK_H * 0.5, z_mid), root)
		pave(root, minf(side * 2.30, side * 5.02), maxf(side * 2.30, side * 5.02), MAIN_Z0 + 0.02, MAIN_Z1, WALK_H)
	_water(root, CANAL_HALF, MAIN_Z0 + 0.1, CULVERT_Z1, Vector2(0.0, FLOW))
	# Murs amb les boques dels ramals i les portes de les sales.
	for seg in [[MAIN_Z0, -22.0], [-14.0, WEST_DOOR_Z0], [WEST_DOOR_Z1, MAIN_Z1]]:
		wall_box(root, Vector3(WALL_T, top, seg[1] - seg[0]), Vector3(-MAIN_HALF, 0.0, (seg[0] + seg[1]) * 0.5))
	for seg in [[MAIN_Z0, -4.0], [4.0, EAST_DOOR_Z0], [EAST_DOOR_Z1, MAIN_Z1]]:
		wall_box(root, Vector3(WALL_T, top, seg[1] - seg[0]), Vector3(MAIN_HALF, 0.0, (seg[0] + seg[1]) * 0.5))
	var lintel := top - SIDE_DOOR_H
	wall_box(root, Vector3(WALL_T, lintel, WEST_DOOR_Z1 - WEST_DOOR_Z0), Vector3(-MAIN_HALF, SIDE_DOOR_H, (WEST_DOOR_Z0 + WEST_DOOR_Z1) * 0.5))
	wall_box(root, Vector3(WALL_T, lintel, EAST_DOOR_Z1 - EAST_DOOR_Z0), Vector3(MAIN_HALF, SIDE_DOOR_H, (EAST_DOOR_Z0 + EAST_DOOR_Z1) * 0.5))
	wall_box(root, Vector3(10.5, top, WALL_T), Vector3(0.0, 0.0, MAIN_Z1 + 0.2))
	for side in [-1.0, 1.0]:
		wall_box(root, Vector3(5.25 - NORTH_DOOR_X1, top, WALL_T), Vector3(side * (5.25 + NORTH_DOOR_X1) * 0.5, 0.0, MAIN_Z0 - 0.2))
	wall_box(root, Vector3(NORTH_DOOR_X1 - NORTH_DOOR_X0, lintel, WALL_T), Vector3(0.0, SIDE_DOOR_H, MAIN_Z0 - 0.2))
	model("CV_GalleryRoom", root)
	return root


func build_branches() -> Node3D:
	var branches := _node("Galeries")
	_build_branch("GaleriaBombes", Vector3(MAIN_HALF, 0.0, 0.0), PI * 0.5, branches, "CV_PumpGallery", PLATFORM_Z0 + 0.1)
	_build_branch("GaleriaOest", Vector3(-MAIN_HALF, 0.0, -18.0), -PI * 0.5, branches, "CV_WestGallery", 17.6)
	return branches


func _build_branch(branch_name: String, root_pos: Vector3, yaw: float, parent: Node3D, file: String, water_z1: float) -> Node3D:
	var root := _node(branch_name, parent)
	root.position = root_pos
	root.rotation.y = yaw
	var top := BRANCH_CEIL_H + 0.45
	var length := BRANCH_LEN + 0.4
	var zc := length * 0.5
	solid(Vector3(7.5, 0.4, length), Vector3(0.0, -0.2, zc), root)
	solid(Vector3(7.5, 0.5, length), Vector3(0.0, BRANCH_CEIL_H + 0.25, zc), root)
	for side in [-1.0, 1.0]:
		wall_box(root, Vector3(WALL_T, top, length), Vector3(side * BRANCH_HALF, 0.0, zc))
		solid(Vector3(2.13, BRANCH_WALK_H, length), Vector3(side * 2.675, BRANCH_WALK_H * 0.5, zc), root)
		pave(root, minf(side * 1.76, side * 3.78), maxf(side * 1.76, side * 3.78), 0.2, water_z1 + 0.2, BRANCH_WALK_H, Vector2(1.0, 1.0))
	wall_box(root, Vector3(8.5, top, WALL_T), Vector3(0.0, 0.0, BRANCH_LEN + 0.2))
	# L'aigua dels ramals baixa cap a la galeria principal.
	var down := root.transform.basis * Vector3(0.0, 0.0, -FLOW * 0.6)
	_water(root, BRANCH_CANAL_HALF, 0.1, water_z1, Vector2(down.x, down.z))
	model(file, root)
	return root


## Plataforma de la sala de bombes (coordenades locals de GaleriaBombes).
func build_pump_platform(branch: Node3D) -> void:
	var depth := BRANCH_LEN - PLATFORM_Z0
	solid(Vector3(7.4, PLATFORM_H, depth), Vector3(0.0, PLATFORM_H * 0.5, PLATFORM_Z0 + depth * 0.5), branch)
	pave(branch, -3.78, 3.78, PLATFORM_Z0 + 0.28, BRANCH_LEN, PLATFORM_H, Vector2(1.26, 1.26))

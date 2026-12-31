class_name CasaRasoShell
extends RefCounted
## Arquitectura de l'**interior reutilitzable de les cases d'El Raso**: casa de
## poble murciana amb parets emblanquinades sobre maó, sòcol pintat o
## enrajolat, sostre de bigues amb revoltons, mosaic hidràulic i llar de foc.
##
## Tota la part visible és una sola peça de Blender (`RB_HouseInterior`); aquí
## s'hi afegeixen les col·lisions, el terra, la instal·lació i els llums. Els
## acabats de cada veí són a `CasaRasoFinishes`.
##
## La planta no canvia: X −7,2..+7,2, Z −6,2..+6,2, alçada 3,4, sense parets
## interiors, perquè el testimoni que entra darrere del jugador pugui caminar
## en línia recta fins a ell.

const MANSION_ASSETS := preload("res://scripts/mansion_assets.gd")

const WALL_H := CasaRasoLayout.FLOOR_H
const X0 := CasaRasoLayout.X0
const X1 := CasaRasoLayout.X1
const Z0 := CasaRasoLayout.Z0
const Z1 := CasaRasoLayout.Z1
const T := CasaRasoLayout.WALL_T
const DOOR_W := CasaRasoLayout.DOOR_W
const DOOR_H := CasaRasoLayout.DOOR_H
const INNER_X0 := X0 + T * 0.5
const INNER_X1 := X1 - T * 0.5
const INNER_Z0 := Z0 + T * 0.5
const INNER_Z1 := Z1 - T * 0.5
const TILE_TOP := 0.022
## Llar de foc de la paret est: mida del cos i centre al llarg de Z.
const HEARTH_SIZE := Vector3(0.60, 1.31, 1.74)
const HEARTH_Z := 1.2

const RUBBLE_SLOTS := [
	Vector3(-5.5, TILE_TOP, -5.5), Vector3(0.5, TILE_TOP, -5.5),
	Vector3(3.5, TILE_TOP, -5.5), Vector3(1.5, TILE_TOP, -4.5),
	Vector3(-5.5, TILE_TOP, 4.5), Vector3(5.5, TILE_TOP, 4.5),
	Vector3(1.5, TILE_TOP, 4.5),
]

var _world: Node3D
var _house_id: StringName
var _b: CasaRasoBuilder
var _flicker_lights: Array
var _flicker_base: Array
var _rng := RandomNumberGenerator.new()
var _wear_level := 0.5
var _house_index := 0


func _init(world: Node3D, house_id: StringName, builder: CasaRasoBuilder,
		flicker_lights: Array, flicker_base: Array) -> void:
	_world = world
	_house_id = house_id
	_b = builder
	_flicker_lights = flicker_lights
	_flicker_base = flicker_base
	_wear_level = CasaRasoWear.level(house_id)
	_house_index = maxi(0, HouseRegistry.house_ids().find(String(house_id)))
	_rng.seed = 20261219 + int(house_id.hash() & 0xFFFF)


func _group(node_name: String) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	_world.add_child(node)
	return node


func _box(size: Vector3, pos: Vector3, mat_name: String, rot := Vector3.ZERO,
		parent: Node = null) -> MeshInstance3D:
	return _b.mesh_box(size, pos, _b.mat(mat_name), rot, parent)


func _collider(root: Node3D, size: Vector3, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = "Collision"
	body.position = pos
	root.add_child(body)
	_b.add_collision(body, size)


## Terra de mosaic: un sol pla; el dibuix i la sanefa els fa el shader.
func build_floor() -> void:
	var root := _group("Terra")
	_collider(root, Vector3(X1 - X0, 0.4, Z1 - Z0), Vector3(0, -0.2, 0))
	var plane := PlaneMesh.new()
	plane.size = Vector2(X1 - X0, Z1 - Z0)
	var tiles := MeshInstance3D.new()
	tiles.name = "Mosaic"
	tiles.mesh = plane
	tiles.position.y = TILE_TOP
	tiles.material_override = CasaRasoFinishes.floor_material(_house_id)
	tiles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(tiles)
	# Papers escampats, més a les cases deixades.
	for i in range(3 + int(round(_wear_level * 6.0))):
		var x := _rng.randf_range(-6.0, 6.0)
		var z := _rng.randf_range(-5.2, 5.2)
		if absf(x) < 0.9 and z > 0.0:
			continue
		_box(Vector3(0.21, 0.003, 0.297), Vector3(x, TILE_TOP + 0.003 + 0.001 * i, z), "paper",
			Vector3(0, _rng.randf_range(0.0, TAU), 0), root)


## Parets, sostre, finestres i llar: la peça de Blender i les col·lisions.
func build_walls() -> void:
	var root := _group("Murs")
	var shell := RasoAssets.spawn(root, "house_interior", Vector3.ZERO)
	if shell != null:
		# És l'estructura de la sala, no un moble: les auditories l'han de tractar així.
		shell.remove_meta(&"fib_asset")
		shell.set_meta(&"fib_envelope", true)
		CasaRasoFinishes.apply(shell, CasaRasoFinishes.shell_materials(_house_id))
	var width := X1 - X0
	var depth := Z1 - Z0
	var mid := WALL_H * 0.5
	_collider(root, Vector3(width, WALL_H, T), Vector3(0, mid, Z0))
	_collider(root, Vector3(T, WALL_H, depth), Vector3(X0, mid, 0))
	_collider(root, Vector3(T, WALL_H, depth), Vector3(X1, mid, 0))
	var side_len := (width - DOOR_W) * 0.5
	for sx in [-1.0, 1.0]:
		_collider(root, Vector3(side_len, WALL_H, T),
			Vector3(float(sx) * (DOOR_W + side_len) * 0.5, mid, Z1))
		# Pilar que aguanta la jàssera
		_collider(root, Vector3(0.18, WALL_H, 0.36), Vector3(float(sx) * (INNER_X1 - 0.07), mid, 0.1))
	_collider(root, Vector3(DOOR_W, WALL_H - DOOR_H, T), Vector3(0.0, (WALL_H + DOOR_H) * 0.5, Z1))
	_collider(root, Vector3(width, 0.35, depth), Vector3(0, WALL_H + 0.24, 0))
	_collider(root, HEARTH_SIZE, Vector3(INNER_X1 - HEARTH_SIZE.x * 0.5, HEARTH_SIZE.y * 0.5, HEARTH_Z))


## Runa i ampolla trencada segons el perfil de desgast de la casa. El guix que
## salta i la humitat ja són al material de la paret.
func build_damage() -> void:
	var root := _group("Danys")
	for i in range(CasaRasoWear.count(_house_id, "rubble")):
		var pos: Vector3 = RUBBLE_SLOTS[(i * 2 + _house_index) % RUBBLE_SLOTS.size()]
		RasoAssets.spawn(root, "rubble_chunks", pos, float((_house_index * 47 + i * 73) % 360), 0.26)
	if CasaRasoWear.flag(_house_id, "bottle_broken"):
		MANSION_ASSETS.spawn_casa(root, "bottle_broken", Vector3(-5.5, TILE_TOP, -1.5), 40.0)


## Instal·lació vista, radiador i penja-robes.
func build_wall_details() -> void:
	var root := _group("Detalls de paret")
	var south := INNER_Z1
	# Quadre de llum i cable grapat fins al sostre.
	_box(Vector3(0.34, 0.46, 0.10), Vector3(2.65, 1.70, south - 0.05), "wood", Vector3.ZERO, root)
	_box(Vector3(0.26, 0.20, 0.03), Vector3(2.65, 1.76, south - 0.112), "dark", Vector3.ZERO, root)
	for i in range(2):
		_box(Vector3(0.05, 0.09, 0.03), Vector3(2.59 + float(i) * 0.12, 1.77, south - 0.135), "paper", Vector3.ZERO, root)
	_b.mesh_cylinder(0.009, 1.33, Vector3(2.65, 2.59, south - 0.012), _b.mat("dark"), Vector3.ZERO, root)
	_b.mesh_cylinder(0.038, 0.03, Vector3(1.35, 1.32, south - 0.015), _b.mat("paper"), Vector3(PI * 0.5, 0, 0), root)
	_box(Vector3(0.012, 0.03, 0.02), Vector3(1.35, 1.325, south - 0.037), "dark", Vector3(0.4, 0, 0), root)
	_b.mesh_cylinder(0.006, 1.9, Vector3(1.35, 2.29, south - 0.008), _b.mat("dark"), Vector3.ZERO, root)
	# Radiador de ferro a l'esquerra de la porta.
	var rad := Vector3(-2.7, 0.0, south - 0.13)
	for i in range(9):
		_b.mesh_cylinder(0.034, 0.56, rad + Vector3(-0.40 + float(i) * 0.10, 0.46, 0.035), _b.mat("cream"), Vector3.ZERO, root)
		_b.mesh_cylinder(0.034, 0.56, rad + Vector3(-0.40 + float(i) * 0.10, 0.46, -0.035), _b.mat("cream"), Vector3.ZERO, root)
	for y in [0.21, 0.71]:
		_b.mesh_cylinder(0.030, 0.94, rad + Vector3(0, y, 0), _b.mat("cream"), Vector3(0, 0, PI * 0.5), root)
	for sx in [-0.4, 0.4]:
		_b.mesh_cylinder(0.020, 0.20, rad + Vector3(sx, 0.10, 0), _b.mat("rust"), Vector3.ZERO, root)
	# Penja-robes de fusta a la paret est, prop de la porta.
	_box(Vector3(0.03, 0.12, 0.92), Vector3(INNER_X1 - 0.014, 1.74, 5.1), "wood", Vector3.ZERO, root)
	for i in range(4):
		var hook := Vector3(INNER_X1 - 0.06, 1.74, 4.77 + float(i) * 0.22)
		_b.mesh_cylinder(0.011, 0.09, hook, _b.mat("steel"), Vector3(0, 0, PI * 0.5 - 0.35), root)
		_b.mesh_sphere(0.018, hook + Vector3(-0.045, 0.018, 0), _b.mat("steel"), root)


## Llums: penjant del menjador, tub de la cuina, globus de l'habitació, brasa i
## la claror freda que entra per les finestres.
func build_lights() -> void:
	var root := _group("Llums")
	var pendant := Vector3(-1.0, 2.95, 2.6)
	_b.mesh_cylinder(0.006, 0.36, pendant + Vector3(0, 0.23, 0), _b.mat("dark"), Vector3.ZERO, root)
	_lamp_shade(pendant, 0.24, root)
	_add_light(pendant, Color(1.0, 0.76, 0.52), 2.7, 9.5, root, false)
	# Fluorescent de la cuina, penjat de les bigues.
	var kitchen := Vector3(-3.9, 3.12, -2.5)
	_box(Vector3(1.35, 0.06, 0.11), kitchen + Vector3(0, 0.05, 0), "paper", Vector3.ZERO, root)
	_b.mesh_cylinder(0.018, 1.22, kitchen, _b.mat("lamp_cool"), Vector3(0, 0, PI * 0.5), root)
	for sx in [-0.5, 0.5]:
		_b.mesh_cylinder(0.007, 0.34, kitchen + Vector3(sx, 0.22, 0), _b.mat("steel"), Vector3.ZERO, root)
	_add_light(kitchen + Vector3(0, -0.06, 0), Color(0.80, 0.90, 0.86), 2.0, 8.5, root, true)
	var bed := Vector3(4.5, 3.04, -3.5)
	_b.mesh_cylinder(0.006, 0.26, bed + Vector3(0, 0.18, 0), _b.mat("dark"), Vector3.ZERO, root)
	_lamp_shade(bed, 0.19, root)
	_add_light(bed + Vector3(0, -0.06, 0), Color(1.0, 0.79, 0.56), 2.2, 8.5, root, false)
	# Brases de la llar: escalfen el racó de l'est, que no té cap altre llum.
	var hearth := Vector3(INNER_X1 - 0.30, 0.13, HEARTH_Z)
	for i in range(7):
		_b.mesh_sphere(0.030 + 0.010 * float(i % 3), hearth + Vector3(0.05 * sin(i * 2.1), 0.012 * float(i % 2), -0.24 + 0.08 * float(i)), _b.mat("ember"), root, 0.6)
	_add_light(hearth + Vector3(-0.42, 0.42, 0), Color(1.0, 0.50, 0.22), 1.9, 5.5, root, true)
	var day := lerpf(0.15, 1.0, CasaRasoFinishes.daylight())
	_add_light(Vector3(INNER_X0 + 0.9, 1.9, 1.7), Color(0.68, 0.80, 0.96), 1.3 * day, 6.0, root, false)
	_add_light(Vector3(INNER_X1 - 0.9, 1.9, -2.6), Color(0.68, 0.80, 0.96), 1.0 * day, 5.5, root, false)
	_add_light(Vector3(5.35, 2.3, INNER_Z0 + 0.9), Color(0.68, 0.80, 0.96), 0.7 * day, 4.5, root, false)


## Pantalla d'esmalt amb la bombeta a sota.
func _lamp_shade(pos: Vector3, radius: float, root: Node3D) -> void:
	var shade := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.045
	cone.bottom_radius = radius
	cone.height = radius * 0.55
	cone.radial_segments = 24
	cone.rings = 1
	cone.cap_bottom = false
	shade.mesh = cone
	shade.position = pos + Vector3(0, 0.06, 0)
	shade.material_override = _b.mat("enamel")
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(shade)
	_b.mesh_cylinder(0.026, 0.07, pos + Vector3(0, 0.12, 0), _b.mat("dark"), Vector3.ZERO, root)
	_b.mesh_sphere(0.042, pos + Vector3(0, 0.035, 0), _b.mat("lamp"), root)


func _add_light(pos: Vector3, color: Color, energy: float, light_range: float,
		parent: Node3D, flicker: bool) -> OmniLight3D:
	var light := _b.add_light(pos, color, energy, light_range, parent, flicker)
	_flicker_lights.append_array(_b.flicker_lights)
	_flicker_base.append_array(_b.flicker_base)
	_b.flicker_lights.clear()
	_b.flicker_base.clear()
	return light

class_name AjuntamentShell
extends RefCounted
## Arquitectura de l'Ajuntament de El Raso: atri amb lluerna de ferro, escala
## de marbre amb barana de forja, arrambadors de fusta i de rajola i terres
## hidràulics. Les parets, sostres, finestres i portes de cada planta són un
## model (`RB_TownHallFloor*`, fet a `pilot_town_hall_inside.py`); aquí hi ha
## les col·lisions, els paviments, els llums i els rètols.

const HALF_X := 10.0
const HALF_Z := 9.0
const FLOORS := 4
const FLOOR_H := 3.8
const ROOF_Y := FLOORS * FLOOR_H
const WALL_H := FLOOR_H - 0.24
const WALL_T := 0.25
const DOOR_H := 2.6

# Cara superior del paviment respecte del terra de la planta. Les catifes i
# altres peces de terra s'hi han de recolzar per sobre amb marge.
const FLOOR_TILE_TOP := 0.024

const ATRIUM_X0 := -3.0
const ATRIUM_X1 := 3.0
const ATRIUM_Z0 := -4.0
const ATRIUM_Z1 := 4.0

const STAIR_X0 := -9.9
const STAIR_X1 := -5.9
const STAIR_Z0 := -4.4
const STAIR_Z1 := 0.6
const STAIR_STEPS := 10
const STAIR_RISE := FLOOR_H / float(STAIR_STEPS)

## Obertures dels envans per planta: [nord, sud, est].
const OPENINGS := [
	[[Vector2(-1.5, 1.5), Vector2(6.0, 8.0)], [Vector2(-2.0, 2.0)], [Vector2(-1.5, 1.5)]],
	[[Vector2(-5.5, -3.5), Vector2(5.0, 7.0)], [Vector2(-5.5, -3.5), Vector2(5.0, 7.0)], []],
	[[Vector2(-5.5, -3.5), Vector2(5.0, 7.0)], [Vector2(-5.5, -3.5), Vector2(5.0, 7.0)], []],
	[[Vector2(5.0, 7.0)], [Vector2(-5.5, -3.5), Vector2(5.0, 7.0)], []],
]
const FLOOR_MODELS: Array[StringName] = [&"town_hall_floor_a", &"town_hall_floor_b", &"town_hall_floor_b", &"town_hall_floor_c"]

## Llums de sostre de cada planta: posició, energia.
const GLOBES := [
	[Vector2(-5.0, -6.5), 2.0], [Vector2(5.0, -6.5), 2.0], [Vector2(-5.0, 6.5), 2.0],
	[Vector2(5.0, 6.5), 2.0], [Vector2(6.5, 0.0), 1.9], [Vector2(-4.45, 1.9), 1.7],
]
const GLOBE_DROP := 1.02
const WARM := Color(1.0, 0.88, 0.70)

var _world: Node3D
var _flicker_lights: Array
var _flicker_base: Array

var _wood_mat: Material
var _metal_mat: Material
var _steel_dark_mat: Material
var _dark_mat: StandardMaterial3D
var _red_mat: Material
var _ochre_mat: Material
var _glass_mat: ShaderMaterial


func _init(world: Node3D, flicker_lights: Array, flicker_base: Array) -> void:
	_world = world
	_flicker_lights = flicker_lights
	_flicker_base = flicker_base
	_wood_mat = HeroMaterialLibrary.get_material("MAT_FnWalnut")
	_metal_mat = HeroMaterialLibrary.get_material("MAT_FnBrass")
	_steel_dark_mat = HeroMaterialLibrary.get_material("MAT_FnIron")
	_ochre_mat = _metal_mat
	_red_mat = HeroMaterialLibrary.get_material("MAT_FnPaintRed")
	_glass_mat = MaterialFactory.make_glass(Color(0.24, 0.31, 0.30, 0.5), 78)
	_dark_mat = MaterialFactory.make_material(Color(0.035, 0.04, 0.04), 0.85, 0.0, 0.3, 1.0, 84)


# ============================================================================
#  Primitives i col·lisió
# ============================================================================

func mesh_box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = MeshFactory.box(size)
	instance.material_override = mat
	instance.position = pos
	instance.rotation = rot
	var target: Node = parent if parent != null else _world
	target.add_child(instance)
	if target is Node3D and not (target is CollisionObject3D):
		PropCollision.add_box(target as Node3D, size, pos, rot)
	return instance


func mesh_cylinder(radius: float, height: float, pos: Vector3, mat: Material, rot := Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = MeshFactory.cylinder(radius, height, 20)
	instance.material_override = mat
	instance.position = pos
	instance.rotation = rot
	var target: Node = parent if parent != null else _world
	target.add_child(instance)
	if target is Node3D and not (target is CollisionObject3D):
		PropCollision.add_cylinder(target as Node3D, radius, height, pos, rot)
	return instance


func add_collision(parent: Node3D, size: Vector3, pos := Vector3.ZERO) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = pos
	parent.add_child(collision)



func solid(size: Vector3, pos: Vector3, parent: Node, rot := Vector3.ZERO) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation = rot
	parent.add_child(body)
	add_collision(body, size)
	return body


func _group(node_name: String) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	_world.add_child(node)
	return node


func _model(alias: StringName, y: float, parent: Node3D, materials := {}) -> void:
	var shell := RasoAssets.spawn(parent, alias, Vector3(0, y, 0))
	if shell == null:
		return
	# És l'estructura de l'edifici, no un moble: les auditories l'han de tractar així.
	shell.remove_meta(&"fib_asset")
	shell.set_meta(&"fib_envelope", true)
	TownHallFinishes.apply(shell, materials)


# ============================================================================
#  Plantes, paviments i forjats
# ============================================================================

func build_visual_shell() -> void:
	for f in range(FLOORS):
		_model(FLOOR_MODELS[f], float(f) * FLOOR_H, _world)
	_model(&"town_hall_skylight", ROOF_Y - 0.24, _world)


func build_floor() -> void:
	var body := StaticBody3D.new()
	body.name = "Terra"
	_world.add_child(body)
	add_collision(body, Vector3(21.0, 0.4, 19.0), Vector3(0, -0.2, 0))


## Paviment de cada sala: marbre als espais comuns i mosaic a les sales.
func build_tiles() -> void:
	var tiles := _group("Rajoles")
	var lobby := TownHallFinishes.lobby_floor()
	var warm := TownHallFinishes.room_floor(true)
	var cool := TownHallFinishes.room_floor(false)
	for f in range(FLOORS):
		var y := float(f) * FLOOR_H
		tile_rect(-HALF_X, HALF_X, -HALF_Z, ATRIUM_Z0, y, warm if f in [0, 2, 3] else cool, tiles)
		tile_rect(-HALF_X, HALF_X, ATRIUM_Z1, HALF_Z, y, lobby if f == 0 else (warm if f == 1 else cool), tiles)
		tile_rect(ATRIUM_X1, HALF_X, ATRIUM_Z0, ATRIUM_Z1, y, cool if f in [0, 2] else warm, tiles)
		if f == 0:
			tile_rect(-HALF_X, ATRIUM_X1, ATRIUM_Z0, ATRIUM_Z1, y, lobby, tiles)
		else:
			tile_rect(STAIR_X1, ATRIUM_X0, ATRIUM_Z0, ATRIUM_Z1, y, lobby, tiles)
			tile_rect(-HALF_X, STAIR_X1, STAIR_Z1, ATRIUM_Z1, y, lobby, tiles)


func tile_rect(x0: float, x1: float, z0: float, z1: float, y: float, mat: Material, parent: Node3D) -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(x1 - x0, z1 - z0)
	var mi := MeshInstance3D.new()
	mi.name = "Paviment"
	mi.mesh = plane
	mi.material_override = mat
	mi.position = Vector3((x0 + x1) * 0.5, y + FLOOR_TILE_TOP, (z0 + z1) * 0.5)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


func build_upper_slabs() -> void:
	var slabs := _group("Forjats")
	for f in range(1, FLOORS + 1):
		var y := float(f) * FLOOR_H
		_slab(-HALF_X, HALF_X, -HALF_Z, ATRIUM_Z0, y, slabs)
		_slab(-HALF_X, HALF_X, ATRIUM_Z1, HALF_Z, y, slabs)
		_slab(ATRIUM_X1, HALF_X, ATRIUM_Z0, ATRIUM_Z1, y, slabs)
		if f == FLOORS:
			_slab(-HALF_X, ATRIUM_X0, ATRIUM_Z0, ATRIUM_Z1, y, slabs)
			continue
		_slab(STAIR_X1, ATRIUM_X0, ATRIUM_Z0, ATRIUM_Z1, y, slabs)
		_slab(-HALF_X, STAIR_X1, STAIR_Z1, ATRIUM_Z1, y, slabs)


func _slab(x0: float, x1: float, z0: float, z1: float, y: float, parent: Node3D) -> void:
	solid(Vector3(x1 - x0, 0.24, z1 - z0), Vector3((x0 + x1) * 0.5, y - 0.12, (z0 + z1) * 0.5), parent)


# ============================================================================
#  Murs
# ============================================================================

func build_outer_walls() -> void:
	var walls := _group("Murs exteriors")
	wall_along_z(-HALF_X - 0.2, -HALF_Z, HALF_Z, [], 0.0, ROOF_Y, 0.4, walls)
	wall_along_z(HALF_X + 0.2, -HALF_Z, HALF_Z, [], 0.0, ROOF_Y, 0.4, walls)
	wall_along_x(-HALF_Z - 0.2, -HALF_X - 0.4, HALF_X + 0.4, [], 0.0, ROOF_Y, 0.4, walls)
	wall_along_x(HALF_Z + 0.2, -HALF_X - 0.4, HALF_X + 0.4, [Vector2(-1.5, 1.5)], 0.0, ROOF_Y, 0.4, walls)


func build_interior_walls() -> void:
	var walls := _group("Parets interiors")
	for f in range(FLOORS):
		var y := float(f) * FLOOR_H
		wall_along_x(ATRIUM_Z0, STAIR_X1, HALF_X, OPENINGS[f][0], y, WALL_H, WALL_T, walls)
		wall_along_x(ATRIUM_Z1, -HALF_X, HALF_X, OPENINGS[f][1], y, WALL_H, WALL_T, walls)
		wall_along_z(ATRIUM_X1, ATRIUM_Z0, ATRIUM_Z1, OPENINGS[f][2], y, WALL_H, WALL_T, walls)
		for corner in [Vector2(ATRIUM_X1, ATRIUM_Z0), Vector2(ATRIUM_X1, ATRIUM_Z1),
				Vector2(STAIR_X1, ATRIUM_Z0), Vector2(STAIR_X1, ATRIUM_Z1)]:
			solid(Vector3(0.36, WALL_H, 0.36), Vector3(corner.x, y + WALL_H * 0.5, corner.y), walls)


func wall_along_x(z: float, x0: float, x1: float, gaps: Array, y_base: float,
		height: float, thickness: float, parent: Node3D) -> void:
	for seg in segments(x0, x1, gaps):
		solid(Vector3(seg.y - seg.x, height, thickness), Vector3((seg.x + seg.y) * 0.5, y_base + height * 0.5, z), parent)
	var over := height - DOOR_H
	for gap in gaps:
		solid(Vector3(gap.y - gap.x, over, thickness), Vector3((gap.x + gap.y) * 0.5, y_base + DOOR_H + over * 0.5, z), parent)


func wall_along_z(x: float, z0: float, z1: float, gaps: Array, y_base: float,
		height: float, thickness: float, parent: Node3D) -> void:
	for seg in segments(z0, z1, gaps):
		solid(Vector3(thickness, height, seg.y - seg.x), Vector3(x, y_base + height * 0.5, (seg.x + seg.y) * 0.5), parent)
	var over := height - DOOR_H
	for gap in gaps:
		solid(Vector3(thickness, over, gap.y - gap.x), Vector3(x, y_base + DOOR_H + over * 0.5, (gap.x + gap.y) * 0.5), parent)


func segments(a: float, b: float, gaps: Array) -> Array:
	var out: Array = []
	var sorted := gaps.duplicate()
	sorted.sort_custom(func(p, q): return p.x < q.x)
	var cursor := a
	for gap in sorted:
		var gs: float = maxf(a, gap.x)
		var ge: float = minf(b, gap.y)
		if ge <= cursor:
			continue
		if gs > cursor:
			out.append(Vector2(cursor, gs))
		cursor = maxf(cursor, ge)
	if cursor < b:
		out.append(Vector2(cursor, b))
	return out



# ============================================================================
#  Escala i baranes
# ============================================================================

func build_stairs() -> void:
	var stairs := _group("Escala")
	var x_center := (STAIR_X0 + STAIR_X1) * 0.5
	var width := STAIR_X1 - STAIR_X0
	var slope := atan(FLOOR_H / (STAIR_Z1 - STAIR_Z0))
	for f in range(FLOORS - 1):
		var base_y := float(f) * FLOOR_H
		_model(&"town_hall_stairs", base_y, _world, {"MAT_HallTile": TownHallFinishes.riser_tiles()})
		# El darrer esglaó és el forjat de dalt: nou graons i el tancament final.
		for i in range(STAIR_STEPS - 1):
			var z := 0.25 - 0.5 * float(i)
			solid(Vector3(width, STAIR_RISE, 0.5), Vector3(x_center, base_y + STAIR_RISE * (float(i) + 0.5), z), stairs)
		var riser_bottom := base_y + FLOOR_H - STAIR_RISE - 0.02
		var riser_top := base_y + FLOOR_H - 0.006
		solid(Vector3(width, riser_top - riser_bottom, 0.16),
			Vector3(x_center, (riser_bottom + riser_top) * 0.5, ATRIUM_Z0 - 0.05), stairs)
		# Barana del costat de la galeria.
		solid(Vector3(0.12, 1.2, 6.4), Vector3(STAIR_X1 - 0.05, base_y + FLOOR_H * 0.5 + 0.55, -2.0),
			stairs, Vector3(slope, 0.0, 0.0))
	solid(Vector3(0.25, FLOOR_H * 3.0, 5.0), Vector3(STAIR_X0 - 0.05, FLOOR_H * 1.5, -1.9), stairs)


func build_railings() -> void:
	var rails := _group("Baranes")
	for f in range(1, FLOORS):
		solid(Vector3(0.12, 1.1, 8.0), Vector3(ATRIUM_X0, float(f) * FLOOR_H + 0.55, 0.0), rails)
	# A dalt de tot no hi ha cap tram que tapi el forat de l'escala.
	solid(Vector3(STAIR_X1 + HALF_X, 1.1, 0.12),
		Vector3((STAIR_X1 - HALF_X) * 0.5, ROOF_Y - FLOOR_H + 0.55, STAIR_Z1), rails)


# ============================================================================
#  Detalls de paret
# ============================================================================

func build_wall_details() -> void:
	var details := _group("Detalls de paret")
	# El de la planta primera va al despatx de regidors, on s'hi pot arribar.
	wall_extinguisher(Vector3(-10.02, 1.1, 1.0), PI * 0.5, details)
	wall_extinguisher(Vector3(4.5, 1.1, 9.02), PI, details)
	wall_extinguisher(Vector3(8.2, FLOOR_H + 1.1, 3.895), PI, details)
	# Quadre elèctric i boca d'incendi.
	mesh_box(Vector3(0.10, 0.92, 0.68), Vector3(-9.96, 1.75, 8.1), _steel_dark_mat, Vector3.ZERO, details)
	mesh_box(Vector3(0.022, 0.84, 0.60), Vector3(-9.90, 1.75, 8.1), _steel_dark_mat, Vector3.ZERO, details)
	mesh_box(Vector3(0.024, 0.13, 0.024), Vector3(-9.885, 1.75, 7.86), _metal_mat, Vector3.ZERO, details)
	mesh_box(Vector3(0.14, 0.72, 0.62), Vector3(9.94, FLOOR_H + 1.62, -8.2), _red_mat, Vector3.ZERO, details)
	mesh_box(Vector3(0.02, 0.54, 0.46), Vector3(9.865, FLOOR_H + 1.62, -8.2), _glass_mat, Vector3.ZERO, details)


func wall_extinguisher(pos: Vector3, yaw: float, parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "Extintor"
	root.set_meta(&"fib_wall_extinguisher", true)
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)
	mesh_box(Vector3(0.30, 0.08, 0.12), Vector3(0, 0.26, 0.06), _steel_dark_mat, Vector3.ZERO, root)
	mesh_cylinder(0.11, 0.55, Vector3(0, 0, 0.2), _red_mat, Vector3.ZERO, root)
	mesh_cylinder(0.035, 0.12, Vector3(0, 0.33, 0.2), _dark_mat, Vector3.ZERO, root)
	mesh_box(Vector3(0.06, 0.28, 0.04), Vector3(0.11, 0.2, 0.24), _dark_mat,
		Vector3(0, 0, deg_to_rad(-20.0)), root)



# ============================================================================
#  Il·luminació i rètols
# ============================================================================

func build_lights() -> void:
	var lights := _group("Llums")
	for f in range(FLOORS):
		var ceil_y := float(f) * FLOOR_H + WALL_H
		for i in range(GLOBES.size()):
			var at: Vector2 = GLOBES[i][0]
			# Un parell de globus fosos deixen la sala mig a les fosques.
			var dead: bool = (f == 1 and i == 2) or (f == 2 and i == 4)
			var lamp := MansionAssets.spawn_ajuntament(lights, &"pendant_globe", Vector3(at.x, ceil_y, at.y))
			if dead:
				_switch_off(lamp)
				continue
			var light := _omni(Vector3(at.x, ceil_y - GLOBE_DROP - 0.22, at.y), WARM, float(GLOBES[i][1]), 12.5, lights)
			if (f == 1 and i == 1) or (f == 2 and i == 3):
				_flicker_lights.append(light)
				_flicker_base.append(light.light_energy)
	# Aranya de l'atri i claror de la lluerna.
	MansionAssets.spawn_ajuntament(lights, &"atrium_chandelier", Vector3(0, ROOF_Y + 0.55, 0))
	_omni(Vector3(0, ROOF_Y - 4.2, 0), Color(1.0, 0.86, 0.66), 2.4, 26.0, lights).shadow_enabled = true
	_omni(Vector3(0, ROOF_Y - 1.0, 0), Color(0.86, 0.91, 0.95),
		lerpf(0.15, 2.2, CasaRasoFinishes.daylight()), 20.0, lights)


func _omni(pos: Vector3, color: Color, energy: float, reach: float, parent: Node3D) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	light.shadow_enabled = false
	parent.add_child(light)
	return light


func _switch_off(node: Node) -> void:
	CasaRasoFinishes.apply(node, {"MAT_FnGlobe": HeroMaterialLibrary.get_material("MAT_FnPorcelain")})


func add_wall_label(text: String, pos: Vector3, yaw: float, size: int,
		color := Color(0.86, 0.84, 0.74)) -> void:
	# Placa d'acer fosca amb rivets i text pintat (sense daurats).
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	_world.add_child(root)
	var char_w := float(size) * 0.012 * 0.62
	var w := maxf(1.2, float(text.length()) * char_w + 0.5)
	var h := maxf(0.5, float(size) * 0.012 * 1.35 + 0.25)
	mesh_box(Vector3(w, h, 0.06), Vector3(0, 0, 0.02), _steel_dark_mat, Vector3.ZERO, root)
	mesh_box(Vector3(w - 0.10, h - 0.10, 0.02), Vector3(0, 0, 0.055), _dark_mat, Vector3.ZERO, root)
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			mesh_cylinder(0.03, 0.025, Vector3(sx * (w * 0.5 - 0.10), sy * (h * 0.5 - 0.10), 0.065), _metal_mat,
				Vector3(PI * 0.5, 0, 0), root)
	var style := "civic"
	if SignLibrary.make_face(root, text, Vector2(w, h), Vector3(0, 0, 0.079), style,
			{"name": "CaraRetol"}) != null:
		return
	var label := Label3D.new()
	label.shaded = true
	label.text = text
	label.font_size = size
	label.pixel_size = 0.012
	label.modulate = color
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.outline_size = 2
	label.outline_modulate = Color(0.02, 0.02, 0.02)
	label.position = Vector3(0, 0, 0.075)
	root.add_child(label)


func add_arrow_sign(pos: Vector3, yaw: float, text: String) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	_world.add_child(root)
	mesh_box(Vector3(2.4, 0.5, 0.08), Vector3(0, 0, 0.04), _steel_dark_mat, Vector3.ZERO, root)
	mesh_box(Vector3(2.3, 0.04, 0.02), Vector3(0, 0.18, 0.085), _ochre_mat, Vector3.ZERO, root)
	mesh_box(Vector3(2.3, 0.04, 0.02), Vector3(0, -0.18, 0.085), _ochre_mat, Vector3.ZERO, root)
	if SignLibrary.make_face(root, text, Vector2(2.4, 0.5), Vector3(0, 0, 0.09),
			"civic_way", {"name": "CaraFletxa"}) != null:
		return
	var label := Label3D.new()
	label.shaded = true
	label.text = text
	label.font_size = 44
	label.modulate = Color(0.88, 0.86, 0.76)
	label.position = Vector3(0, 0, 0.09)
	label.pixel_size = 0.006
	root.add_child(label)

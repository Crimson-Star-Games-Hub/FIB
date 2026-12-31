class_name ChurchShell
extends RefCounted
## Arquitectura interior de l'església d'El Raso: església de poble de la Vega,
## amb nau alta, arcades de pedra, sostre de parell i nuet, vitralls emplomats,
## rosetó i arrambador de taulells.
##
## Tota la part visible és una sola peça de Blender (`RB_ChurchInterior`) amb els
## materials de `ChurchFinishes`; aquí hi ha les col·lisions, el terra, els
## rètols i els llums. La planta és la de sempre.

const LIGHT_PROJECTOR := preload("res://scripts/light_projector_library.gd")

const X_HALF := 12.0
const NAVE_HALF := 8.0
const Z0 := -16.0
const Z1 := 16.0
const WALL_T := 0.5
const AISLE_H := 5.2
const NAVE_H := 10.6
const DOOR_H := 3.35
const SANCTUARY_Z := -10.0
const SANCTUARY_H := 0.60
const SANCTUARY_HALF := 5.6
const CATACOMB_DOOR_X := 4.0
const FLOOR_SIZE := Vector2(24.5, 32.5)
const TILE_STEP := 2.0
const STATION_Z := [-9.15, -6.1, -3.05, 0.0, 3.05, 6.1, 9.15]
const CLERESTORY_Z := [-12.0, -8.0, -4.0, 0.0, 4.0, 8.0, 12.0]

## Posició dels elements penjats i de paret (compartida amb `ChurchProps`).
const PENDANTS := [
	Vector3(-2.6, NAVE_H, -5.5), Vector3(2.6, NAVE_H, -5.5),
	Vector3(-2.6, NAVE_H, 1.5), Vector3(2.6, NAVE_H, 1.5),
	Vector3(-2.6, NAVE_H, 9.5), Vector3(2.6, NAVE_H, 9.5),
]
## Penombra: els llums que omplen la nau són fluixos (`InteriorLight` triplica els
## penjats) perquè manin l'altar, les espelmes, els aplics i els vitralls.
const PENDANT_ENERGY := 0.7
const SKYLIGHT_ENERGY := 0.9
const CHAPEL_FILL_ENERGY := 0.8
const SACRISTY_FILL_ENERGY := 1.0
const SANCTUARY_LAMP_POS := Vector3(2.2, NAVE_H, -13.4)
## [posició de muntatge, gir en graus]
const SCONCES := [
	[Vector3(-7.67, 2.85, -8.0), 90.0], [Vector3(-7.67, 2.85, -4.0), 90.0],
	[Vector3(-7.67, 2.85, 0.0), 90.0], [Vector3(-7.67, 2.85, 4.0), 90.0],
	[Vector3(-7.67, 2.85, 8.0), 90.0],
	[Vector3(7.67, 2.85, -8.0), -90.0], [Vector3(7.67, 2.85, -4.0), -90.0],
	[Vector3(7.67, 2.85, 0.0), -90.0], [Vector3(7.67, 2.85, 4.0), -90.0],
	[Vector3(7.67, 2.85, 8.0), -90.0],
	[Vector3(-2.9, 3.35, -15.78), 0.0], [Vector3(2.9, 3.35, -15.78), 0.0],
	[Vector3(-3.4, 3.25, 15.78), 180.0], [Vector3(3.4, 3.25, 15.78), 180.0],
	[Vector3(-11.78, 2.75, -13.0), 90.0],
	[Vector3(9.6, 2.55, -15.78), 0.0],
	[Vector3(-11.78, 2.85, 10.75), 90.0],
	[Vector3(11.78, 2.85, 10.75), -90.0],
	[Vector3(-8.28, 2.80, 10.55), -90.0],
	[Vector3(8.28, 2.80, 10.55), 90.0],
]

var _world: Node3D
var _flicker_lights: Array
var _flicker_base: Array
var _rng := RandomNumberGenerator.new()

var _wood_mat: Material
var _bronze_mat: Material
var _iron_mat: Material
var _dark_mat: Material


func _init(world: Node3D, flicker_lights: Array, flicker_base: Array) -> void:
	_world = world
	_flicker_lights = flicker_lights
	_flicker_base = flicker_base
	_rng.seed = 20261219
	_create_materials()


func _create_materials() -> void:
	_wood_mat = HeroMaterialLibrary.get_material("MAT_FnWalnut")
	_bronze_mat = HeroMaterialLibrary.get_material("MAT_FnBrass")
	_iron_mat = HeroMaterialLibrary.get_material("MAT_FnIron")
	_dark_mat = MaterialFactory.make_material(Color(0.03, 0.032, 0.032), 0.88, 0.0, 0.3, 1.0, 54)


# ============================================================================
#  Primitives i col·lisió
# ============================================================================

func mesh_box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.box(size)
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	(parent if parent != null else _world).add_child(mi)
	return mi


func mesh_cylinder(radius: float, height: float, pos: Vector3, mat: Material, rot := Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.cylinder(radius, height, 24)
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	(parent if parent != null else _world).add_child(mi)
	return mi


## Col·lisió d'una peça de l'estructura: la malla és a `RB_ChurchInterior`.
func _solid(size: Vector3, pos: Vector3, parent: Node3D) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	parent.add_child(body)
	add_collision(body, size)


func add_collision(parent: Node3D, size: Vector3, pos := Vector3.ZERO) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position = pos
	parent.add_child(col)


func _node(node_name: String) -> Node3D:
	var n := Node3D.new()
	n.name = node_name
	_world.add_child(n)
	return n


# ============================================================================
#  Terra d'escacs i closca
# ============================================================================

func build_floor() -> void:
	var body := StaticBody3D.new()
	body.name = "Terra"
	_world.add_child(body)
	add_collision(body, Vector3(FLOOR_SIZE.x, 0.40, FLOOR_SIZE.y), Vector3(0, -0.20, 0))
	var tiles := MeshInstance3D.new()
	tiles.name = "Lloses"
	var plane := PlaneMesh.new()
	plane.size = FLOOR_SIZE
	tiles.mesh = plane
	tiles.material_override = ChurchFinishes.floor_tiles()
	tiles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_world.add_child(tiles)


## Parets, arcs, sostre, vitralls i graons: una sola malla.
func build_visual_shell() -> void:
	var shell := RasoAssets.spawn(_world, "church_interior", Vector3.ZERO)
	if shell == null:
		return
	# És l'estructura de la sala, no un moble: les auditories l'han de tractar així.
	shell.remove_meta(&"fib_asset")
	shell.set_meta(&"fib_envelope", true)
	ChurchFinishes.apply(shell)


# ============================================================================
#  Murs exteriors
# ============================================================================

func build_outer_walls() -> void:
	var walls := _node("Murs exteriors")
	for sx in [-X_HALF, X_HALF]:
		_solid(Vector3(WALL_T, AISLE_H, Z1 - Z0 + 0.5),
			Vector3(sx, AISLE_H * 0.5, 0), walls)
	# Façana sud (Z=16): obertura de la porta a El Raso.
	for sx in [-10.0, 10.0]:
		_solid(Vector3(3.5, AISLE_H, WALL_T), Vector3(sx, AISLE_H * 0.5, Z1), walls)
	for sx in [-4.85, 4.85]:
		_solid(Vector3(6.8, NAVE_H, WALL_T), Vector3(sx, NAVE_H * 0.5, Z1), walls)
	_solid(Vector3(2.9, NAVE_H - DOOR_H, WALL_T),
		Vector3(0, DOOR_H + (NAVE_H - DOOR_H) * 0.5, Z1), walls)
	# Façana nord (Z=-16): obertura de les catacumbes a X=4, sobre la plataforma.
	for sx in [-10.0, 10.0]:
		_solid(Vector3(3.5, AISLE_H, WALL_T), Vector3(sx, AISLE_H * 0.5, Z0), walls)
	_solid(Vector3(11.1, NAVE_H, WALL_T), Vector3(-2.7, NAVE_H * 0.5, Z0), walls)
	_solid(Vector3(3.1, NAVE_H, WALL_T), Vector3(6.7, NAVE_H * 0.5, Z0), walls)
	_solid(Vector3(2.3, SANCTUARY_H, WALL_T), Vector3(CATACOMB_DOOR_X, SANCTUARY_H * 0.5, Z0), walls)
	var top_y := SANCTUARY_H + 2.7
	_solid(Vector3(2.3, NAVE_H - top_y, WALL_T), Vector3(CATACOMB_DOOR_X, top_y + (NAVE_H - top_y) * 0.5, Z0), walls)


# ============================================================================
#  Arcades, murs de les sales laterals i claristori
# ============================================================================

func build_arcades() -> void:
	var arcs := _node("Arcades")
	for sx in [-NAVE_HALF, NAVE_HALF]:
		for z in [-8.0, -4.0, 0.0, 4.0, 8.0]:
			var col_h := AISLE_H + 0.1 - 0.16
			_solid(Vector3(0.72, col_h, 0.72), Vector3(sx, 0.16 + col_h * 0.5, z), arcs)
		# Biga longitudinal que coronen els pòrtics.
		_solid(Vector3(0.56, 0.45, 20.0), Vector3(sx, AISLE_H - 0.225, 0.0), arcs)
		# Mur de claristori (de 5,2 a 10,6 m) en tota la llargada, encastat dins
		# les façanes perquè les cares dels extrems no coincideixin amb les exteriors.
		_solid(Vector3(WALL_T - 0.02, NAVE_H - AISLE_H, Z1 - Z0 - WALL_T),
			Vector3(sx, (NAVE_H + AISLE_H) * 0.5, 0), arcs)
	# Murs baixos de la capella (oest) i la sagristia (est). El sostre dels
	# laterals baixa fins a 5,2 m: els murs hi entren 2 cm per no compartir el pla
	# superior amb les bigues.
	var low_bot := -0.05
	var low_top := AISLE_H + 0.02
	var low_h := low_top - low_bot
	var low_cy := (low_top + low_bot) * 0.5
	var low_t := WALL_T + 0.02
	for sx in [-NAVE_HALF, NAVE_HALF]:
		_solid(Vector3(low_t, low_h, 5.56), Vector3(sx, low_cy, -13.03), arcs)
		# Costat sud: passadís lateral cap als confessionaris, amb obertura.
		_solid(Vector3(low_t, low_h, 1.65), Vector3(sx, low_cy, 10.575), arcs)
		_solid(Vector3(low_t, low_h, 1.78), Vector3(sx, low_cy, 14.89), arcs)
		_solid(Vector3(low_t, low_h - 3.3, 2.6), Vector3(sx, 3.3 + (low_h - 3.3) * 0.5 - 0.05, 12.7), arcs)
	# Tancament Z=-10 de la capella i la sagristia, amb portes obertes.
	for sx in [-1.0, 1.0]:
		var cx: float = sx * 10.0
		_solid(Vector3(1.1, low_h, WALL_T), Vector3(sx * 8.55, low_cy, -10.0), arcs)
		_solid(Vector3(0.85, low_h, WALL_T), Vector3(sx * 11.325, low_cy, -10.0), arcs)
		_solid(Vector3(1.8, low_h - 2.8, WALL_T), Vector3(cx, 2.8 + (low_h - 2.8) * 0.5 - 0.05, -10.0), arcs)


func build_roofs() -> void:
	var roofs := _node("Sostres")
	# Llosana de les naus laterals (a 5,2 m).
	for sx in [-10.0, 10.0]:
		_solid(Vector3(4.46, 0.32, Z1 - Z0 - WALL_T + 0.04), Vector3(sx, AISLE_H + 0.14, 0), roofs)
	# Llosana de la nau central (a 10,6 m).
	_solid(Vector3(16.9, 0.45, Z1 - Z0 - WALL_T + 0.04), Vector3(0, NAVE_H + 0.225, 0), roofs)


func build_sanctuary() -> void:
	var root := _node("Presbiteri")
	_solid(Vector3(SANCTUARY_HALF * 2.0, SANCTUARY_H, 5.75),
		Vector3(0, SANCTUARY_H * 0.5, -12.875), root)
	for i in range(3):
		var h := 0.15 * float(i + 1)
		var z := -9.10 - float(i) * 0.36
		_solid(Vector3(11.0, h, 0.36), Vector3(0, h * 0.5, z), root)


# ============================================================================
#  Rètols
# ============================================================================

func build_signs() -> void:
	# Rètols de placa d'acer (en castellà, com a la resta d'El Raso).
	# No hi ha rètol amb el nom de l'església: el temple és evident per si sol.
	add_wall_label("CAPILLA DEL SANTÍSIMO", Vector3(-10.0, 3.35, -9.73), 0.0, 18)
	add_wall_label("SACRISTÍA", Vector3(10.0, 3.35, -9.73), 0.0, 20)
	add_wall_label("CATACUMBAS", Vector3(CATACOMB_DOOR_X, 3.75, -15.73), 0.0, 22, Color(0.82, 0.62, 0.36))


func add_wall_label(text: String, pos: Vector3, yaw: float, size: int,
		color := Color(0.86, 0.84, 0.74)) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	_world.add_child(root)
	var char_w := float(size) * 0.012 * 0.50
	var w := maxf(1.2, float(text.length()) * char_w + 0.5)
	var h := maxf(0.45, float(size) * 0.012 * 1.35 + 0.22)
	mesh_box(Vector3(w, h, 0.06), Vector3(0, 0, 0.02), _wood_mat, Vector3.ZERO, root)
	mesh_box(Vector3(w - 0.10, h - 0.10, 0.02), Vector3(0, 0, 0.055), _dark_mat, Vector3.ZERO, root)
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			mesh_cylinder(0.03, 0.025, Vector3(sx * (w * 0.5 - 0.10), sy * (h * 0.5 - 0.10), 0.065),
				_bronze_mat, Vector3(PI * 0.5, 0, 0), root)
	if SignLibrary.make_face(root, text, Vector2(w, h), Vector3(0, 0, 0.079), "church",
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


# ============================================================================
#  Il·luminació: claraboia freda, llums penjats càlids, aplics i altar
# ============================================================================

func build_lights() -> void:
	var lights := _node("Llums")
	for p in PENDANTS:
		var pos: Vector3 = p
		var lamp := OmniLight3D.new()
		lamp.position = pos + Vector3(0, -2.55, 0)
		lamp.light_color = Color(1.0, 0.83, 0.62)
		lamp.light_energy = PENDANT_ENERGY
		lamp.omni_range = 16.0
		lamp.omni_attenuation = 1.1
		lights.add_child(lamp)
	for spec in SCONCES:
		var spos: Vector3 = spec[0]
		var syaw := deg_to_rad(float(spec[1]))
		var front := Vector3(sin(syaw), 0, cos(syaw))
		var s := OmniLight3D.new()
		s.position = spos + front * 0.24
		s.light_color = Color(1.0, 0.74, 0.45)
		s.light_energy = 1.0
		s.omni_range = 5.8
		s.omni_attenuation = 1.4
		lights.add_child(s)
	# Oculus: feix fred des del sud cap a la nau.
	var rose := SpotLight3D.new()
	rose.position = Vector3(0, 8.1, 14.9)
	rose.rotation.x = -0.34
	rose.light_color = Color(0.62, 0.74, 1.0)
	rose.light_energy = 4.6
	rose.spot_range = 28.0
	rose.spot_angle = 25.0
	rose.spot_angle_attenuation = 1.1
	rose.light_volumetric_fog_energy = 2.2
	LIGHT_PROJECTOR.apply(rose, &"rose")
	lights.add_child(rose)
	# Claraboia: quatre focus freds cap avall.
	for z in [-9.0, -3.0, 3.0, 9.0]:
		var sky := SpotLight3D.new()
		sky.position = Vector3(0, NAVE_H - 0.55, z)
		sky.rotation.x = -PI * 0.5
		sky.light_color = Color(0.72, 0.80, 0.90)
		sky.light_energy = SKYLIGHT_ENERGY
		sky.spot_range = 17.0
		sky.spot_angle = 36.0
		sky.spot_angle_attenuation = 1.2
		sky.light_volumetric_fog_energy = 1.2
		LIGHT_PROJECTOR.apply(sky, &"skylight")
		lights.add_child(sky)
	# Vitralls del claristori: quatre feixos laterals.
	for spec in [
		[Vector3(-7.2, 7.35, -6.0), Vector3(0.8, 0.4, -6.0)],
		[Vector3(7.2, 7.35, -6.0), Vector3(-0.8, 0.4, -6.0)],
		[Vector3(-7.2, 7.35, 6.0), Vector3(0.8, 0.4, 6.0)],
		[Vector3(7.2, 7.35, 6.0), Vector3(-0.8, 0.4, 6.0)],
	]:
		var from: Vector3 = spec[0]
		var target: Vector3 = spec[1]
		var shaft := SpotLight3D.new()
		shaft.position = from
		shaft.light_color = Color(0.66, 0.78, 0.96)
		shaft.light_energy = 2.4
		shaft.spot_range = 16.0
		shaft.spot_angle = 18.0
		shaft.spot_angle_attenuation = 1.4
		shaft.light_volumetric_fog_energy = 1.8
		LIGHT_PROJECTOR.apply(shaft, &"stained")
		lights.add_child(shaft)
		shaft.look_at(target, Vector3.UP)
	# Focus càlid sobre l'altar (amb ombra).
	var altar_spot := SpotLight3D.new()
	altar_spot.position = Vector3(0, 9.6, -10.4)
	altar_spot.light_color = Color(1.0, 0.84, 0.62)
	altar_spot.light_energy = 8.0
	altar_spot.spot_range = 18.0
	altar_spot.spot_angle = 28.0
	altar_spot.spot_angle_attenuation = 1.0
	altar_spot.light_volumetric_fog_energy = 2.0
	altar_spot.shadow_enabled = true
	LIGHT_PROJECTOR.apply(altar_spot, &"barn")
	lights.add_child(altar_spot)
	altar_spot.look_at(Vector3(0, 1.2, -12.9), Vector3.UP)
	# Cera de l'altar i llàntia vermella del Santíssim (parpelleig suau).
	var candle_fill := OmniLight3D.new()
	candle_fill.position = Vector3(0, 3.3, -12.9)
	candle_fill.light_color = Color(1.0, 0.68, 0.36)
	candle_fill.light_energy = 1.8
	candle_fill.omni_range = 9.0
	lights.add_child(candle_fill)
	_flicker_lights.append(candle_fill)
	_flicker_base.append(1.8)
	var sanctuary_light := OmniLight3D.new()
	sanctuary_light.position = SANCTUARY_LAMP_POS + Vector3(0, -6.36, 0)
	sanctuary_light.light_color = Color(1.0, 0.16, 0.09)
	sanctuary_light.light_energy = 0.8
	sanctuary_light.omni_range = 7.5
	lights.add_child(sanctuary_light)
	_flicker_lights.append(sanctuary_light)
	_flicker_base.append(0.8)
	# Llum tènue de l'entrada.
	var entry := OmniLight3D.new()
	entry.position = Vector3(0, 3.9, 14.5)
	entry.light_color = Color(1.0, 0.72, 0.42)
	entry.light_energy = 1.1
	entry.omni_range = 7.0
	lights.add_child(entry)
	_flicker_lights.append(entry)
	_flicker_base.append(1.1)
	# Ompliment càlid de la capella i la sagristia.
	for spec in [
		[Vector3(-10.0, 3.1, -13.0), CHAPEL_FILL_ENERGY],
		[Vector3(9.9, 2.4, -12.4), SACRISTY_FILL_ENERGY],
	]:
		var fp: Vector3 = spec[0]
		var fill := OmniLight3D.new()
		fill.position = fp
		fill.light_color = Color(1.0, 0.80, 0.54)
		fill.light_energy = float(spec[1])
		fill.omni_range = 7.2
		fill.omni_attenuation = 1.2
		lights.add_child(fill)

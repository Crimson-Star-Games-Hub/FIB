class_name ClavegueramProps
extends RefCounted
## Equipament i decoració del clavegueram amb els assets hero de Blender
## (`BrutalistAssets.spawn_clavegueram`) i llums d'atmosfera. Les coordenades
## de la galeria principal són món; les de les galeries secundàries són locals
## del node `GaleriaBombes` / `GaleriaOest`.

const ASSETS := preload("res://scripts/brutalist_assets.gd")
const LIGHT_PROJECTOR := preload("res://scripts/light_projector_library.gd")
const BRANCH_CEIL_H := 4.26
const BRANCH_WALK_H := 0.22
const MAIN_CEIL_H := 4.42
const MAIN_WALK_H := 0.28

var _world: Node3D
var _shell: ClavegueramShell
var _flicker_lights: Array
var _flicker_base: Array
var _rng := RandomNumberGenerator.new()


func _init(world: Node3D, shell: ClavegueramShell, flicker_lights: Array,
		flicker_base: Array) -> void:
	_world = world
	_shell = shell
	_flicker_lights = flicker_lights
	_flicker_base = flicker_base
	_rng.seed = 20261219


func _hero(parent: Node3D, asset: String, pos: Vector3, yaw_deg := 0.0,
		scale_f := 1.0, collide := false) -> Node3D:
	return ASSETS.spawn_clavegueram(parent, asset, pos, yaw_deg, scale_f, collide)


## Versions públiques perquè els mòduls de sales i encontres reutilitzin el
## mateix carregador d'assets i el mateix registre de llums intermitents.
func spawn_hero(parent: Node3D, asset: String, pos: Vector3, yaw_deg := 0.0,
		scale_f := 1.0, collide := false) -> Node3D:
	return _hero(parent, asset, pos, yaw_deg, scale_f, collide)


func add_flicker_light(parent: Node3D, pos: Vector3, color: Color, energy: float,
		light_range: float, flicker := false) -> OmniLight3D:
	return _add_light(parent, pos, color, energy, light_range, flicker)


func _add_light(parent: Node3D, pos: Vector3, color: Color, energy: float,
		light_range: float, flicker := false) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = light_range
	parent.add_child(light)
	if flicker:
		_flicker_lights.append(light)
		_flicker_base.append(energy)
	return light


func _paint_floor_strip(parent: Node3D, center: Vector3, width: float, length: float,
		along_z := true) -> void:
	var count := int(maxf(3.0, floor(width / 0.28)))
	var step := width / float(count)
	for i in range(count):
		if i % 2 != 0:
			continue
		var offset := -width * 0.5 + step * (float(i) + 0.5)
		if along_z:
			_shell.mesh_box(Vector3(step * 0.62, 0.012, length),
				center + Vector3(offset, 0.0, 0.0), _shell.hazard_yellow_mat, Vector3.ZERO, parent)
		else:
			_shell.mesh_box(Vector3(length, 0.012, step * 0.62),
				center + Vector3(0.0, 0.0, offset), _shell.hazard_yellow_mat, Vector3.ZERO, parent)


# ============================================================================
#  Galeria principal: boca d'entrada (escala i tapa) i objectes
# ============================================================================

func build_main_dressing() -> void:
	var root := Node3D.new()
	root.name = "ObjectesPrincipal"
	_world.add_child(root)

	# Boca d'entrada: escala de gat, tapa al sostre i doll de llum freda.
	var lx := 3.40
	var lz := 27.5
	_hero(root, "ladder", Vector3(lx, MAIN_WALK_H, lz), 0.0, 0.94, false)
	_hero(root, "hatch_cover", Vector3(lx, MAIN_CEIL_H, lz), 0.0, 1.0, false)
	var shaft := SpotLight3D.new()
	shaft.position = Vector3(lx, MAIN_CEIL_H - 0.22, lz)
	shaft.rotation.x = -PI * 0.5
	shaft.light_color = Color(0.72, 0.80, 0.96)
	shaft.light_energy = 2.6
	shaft.spot_range = 10.0
	shaft.spot_angle = 34.0
	shaft.light_volumetric_fog_energy = 1.6
	LIGHT_PROJECTOR.apply(shaft, &"grate")
	root.add_child(shaft)
	_paint_floor_strip(root, Vector3(lx, MAIN_WALK_H + 0.007, lz - 1.15), 1.5, 0.22, true)
	# Barana de seguretat al voltant de la boca (costat oest de l'escala).
	_shell.mesh_cylinder(0.03, 0.85, Vector3(lx - 0.55, MAIN_WALK_H + 0.425, lz + 0.6),
		_shell.rust_mat, Vector3.ZERO, root)
	_shell.mesh_cylinder(0.03, 0.85, Vector3(lx - 0.55, MAIN_WALK_H + 0.425, lz - 0.6),
		_shell.rust_mat, Vector3.ZERO, root)
	_shell.mesh_cylinder(0.028, 1.2, Vector3(lx - 0.55, MAIN_WALK_H + 0.85, lz),
		_shell.rust_mat, Vector3(PI * 0.5, 0, 0), root)

	# La sortida cap a El Raso és l'escala de gat i la tapa del sostre que hi
	# ha just aquí sobre; no s'hi afegeix cap portal de formigó ni porta.

	# Graelles de desguàs al fons del canal.
	_hero(root, "floor_grate", Vector3(0.0, 0.0, 8.5), 0.0, 1.0, false)
	_hero(root, "floor_grate", Vector3(0.0, 0.0, -9.5), 0.0, 1.0, false)
	_hero(root, "floor_grate", Vector3(0.0, 0.0, 22.0), 0.0, 1.0, false)

	# Peces grans sobre les voreres (deixen sempre el pas obert).
	_hero(root, "barrier", Vector3(3.45, MAIN_WALK_H, -17.2), 90.0, 1.0, true)
	_hero(root, "valve_stand", Vector3(-4.05, MAIN_WALK_H, 13.6), 0.0, 1.0, true)
	_hero(root, "valve_stand", Vector3(4.05, MAIN_WALK_H, -10.8), 180.0, 1.0, true)
	_hero(root, "tool_cart", Vector3(-3.95, MAIN_WALK_H, 1.5), 0.0, 1.0, true)
	_hero(root, "barrel", Vector3(4.05, MAIN_WALK_H, 6.4), 20.0, 1.0, true)
	_hero(root, "barrel", Vector3(3.92, MAIN_WALK_H, 7.22), -35.0, 1.0, true)
	_hero(root, "barrel", Vector3(-4.10, MAIN_WALK_H, 22.6), 70.0, 1.0, true)
	_hero(root, "crate", Vector3(-4.05, MAIN_WALK_H, -4.35), -18.0, 1.0, true)
	_hero(root, "crate", Vector3(4.04, MAIN_WALK_H, 24.5), 12.0, 1.0, true)
	_hero(root, "crate", Vector3(3.95, MAIN_WALK_H, 25.6), 70.0, 0.82, true)
	_hero(root, "rubble", Vector3(-3.85, MAIN_WALK_H, -26.9), 25.0, 0.72, true)
	_hero(root, "rubble", Vector3(3.75, MAIN_WALK_H, 30.3), 65.0, 0.62, true)

	# Equips de paret (yaw +90 a la paret oest, -90 a l'est).
	_hero(root, "junction_box", Vector3(-4.745, 1.95, 5.2), 90.0, 1.0, false)
	_hero(root, "junction_box", Vector3(4.745, 1.95, -14.5), -90.0, 1.0, false)
	_hero(root, "junction_box", Vector3(4.745, 1.95, 22.8), -90.0, 1.0, false)
	_hero(root, "depth_gauge", Vector3(-4.715, 1.35, -0.8), 90.0, 1.0, false)
	_hero(root, "cable_tray", Vector3(-4.745, 3.45, -26.2), 90.0, 1.0, false)
	_hero(root, "cable_tray", Vector3(-4.745, 3.45, 3.2), 90.0, 1.0, false)
	_hero(root, "cable_tray", Vector3(-4.745, 3.45, 26.0), 90.0, 1.0, false)
	_hero(root, "cable_tray", Vector3(4.745, 3.45, -12.8), -90.0, 1.0, false)
	_hero(root, "cable_tray", Vector3(4.745, 3.45, 12.2), -90.0, 1.0, false)
	_hero(root, "pipe_run", Vector3(-4.745, 2.62, 15.0), 90.0, 1.0, false)
	_hero(root, "pipe_run", Vector3(4.745, 2.62, 26.2), -90.0, 1.0, false)

	# Llums de paret, balises i claraboies.
	_hero(root, "bulkhead_light", Vector3(-4.74, 2.75, -8.0), 90.0)
	_add_light(root, Vector3(-4.45, 2.7, -8.0), Color(1.0, 0.72, 0.40), 1.0, 5.5, false)
	_hero(root, "bulkhead_light", Vector3(4.74, 2.75, 13.2), -90.0)
	_add_light(root, Vector3(4.45, 2.7, 13.2), Color(1.0, 0.72, 0.40), 1.0, 5.5, false)
	_hero(root, "bulkhead_light", Vector3(-4.74, 2.75, 30.2), 90.0)
	_hero(root, "bulkhead_light", Vector3(4.74, 2.75, -24.8), -90.0)
	_hero(root, "beacon", Vector3(4.74, 3.05, 29.2), -90.0)
	_add_light(root, Vector3(4.4, 3.0, 29.2), Color(1.0, 0.14, 0.08), 1.0, 5.0, true)
	_hero(root, "beacon", Vector3(-4.74, 3.05, -25.0), 90.0)
	_add_light(root, Vector3(-4.4, 3.0, -25.0), Color(1.0, 0.14, 0.08), 0.8, 5.0, true)



# ============================================================================
#  Sala de bombes (coordenades locals de GaleriaBombes)
# ============================================================================

func build_pump_room(branch: Node3D) -> void:
	var root := Node3D.new()
	root.name = "SalaBombes"
	branch.add_child(root)
	var y := 0.30
	# Dues motobombes sobre la plataforma, separades del passadís central.
	_hero(root, "pump", Vector3(-2.05, y, 16.4), 0.0, 1.0, true)
	_hero(root, "pump", Vector3(2.05, y, 16.4), 0.0, 1.0, true)
	# Col·lector de canonades a la paret dreta, quadre de control a l'esquerra.
	_hero(root, "pipe_manifold", Vector3(3.08, y, 18.8), -90.0, 1.0, true)
	_hero(root, "control_cabinet", Vector3(-3.05, y, 19.75), 90.0, 1.0, true)
	_hero(root, "valve_stand", Vector3(-3.0, y, 15.05), 0.0, 1.0, true)
	_hero(root, "junction_box", Vector3(-3.735, 2.05, 18.8), 90.0, 1.0, false)
	_hero(root, "crate", Vector3(3.05, y, 15.0), 0.0, 1.0, true)
	_hero(root, "barrel", Vector3(2.12, y, 14.85), 40.0, 1.0, true)
	# Polispast penjat sobre les bombes i llum de treball.
	_hero(root, "chain_hoist", Vector3(0.0, BRANCH_CEIL_H, 16.6), 0.0, 1.0, false)
	_hero(root, "bulkhead_light", Vector3(-3.73, 2.85, 19.2), 90.0)
	_add_light(root, Vector3(-3.35, 2.75, 19.0), Color(1.0, 0.72, 0.38), 1.25, 6.0, false)


# ============================================================================
#  Túnel de ventilació (coordenades locals de GaleriaBombes)
# ============================================================================

func build_vent_tunnel(branch: Node3D) -> void:
	var root := Node3D.new()
	root.name = "TunelVentilacio"
	branch.add_child(root)
	var z := 20.72
	# Marc metàl·lic pesat al voltant de la porta.
	for sx in [-1.03, 1.03]:
		_shell.mesh_box(Vector3(0.18, 2.86, 0.30), Vector3(sx, 1.43, z),
			_shell.steel_dark_mat, Vector3.ZERO, root)
		for i in range(5):
			_shell.mesh_box(Vector3(0.12, 0.18, 0.016), Vector3(sx, 0.35 + i * 0.32, z - 0.158),
				_shell.hazard_yellow_mat if i % 2 == 0 else _shell.dark_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(2.24, 0.18, 0.30), Vector3(0, 2.56, z),
		_shell.steel_dark_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(2.0, 0.10, 0.34), Vector3(0, 0.05, z),
		_shell.steel_dark_mat, Vector3.ZERO, root)
	# Fons fosc darrere la porta i reixa/ventilador superior.
	_shell.mesh_box(Vector3(1.84, 2.38, 0.04), Vector3(0, 1.24, 20.90),
		_shell.dark_mat, Vector3.ZERO, root)
	_hero(root, "fan", Vector3(0.0, 3.38, 20.92), 180.0, 1.0, false)
	# Llum verda d'advertència sobre la porta.
	var lamp_mat: Material = BrutalistMaterialLibrary.get_material("MAT_GreenLight")
	_shell.mesh_box(Vector3(0.42, 0.12, 0.08), Vector3(0, 2.74, 20.80),
		lamp_mat, Vector3.ZERO, root)
	_add_light(root, Vector3(0.0, 2.55, 20.25), Color(0.45, 1.0, 0.55), 1.3, 4.5, false)
	# Petit rètol físic de perill a la paret (sense text)
	_shell.mesh_box(Vector3(0.46, 0.22, 0.02), Vector3(1.52, 1.65, 20.93),
		_shell.hazard_yellow_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(0.34, 0.12, 0.02), Vector3(1.52, 1.65, 20.92),
		_shell.dark_mat, Vector3.ZERO, root)


# ============================================================================
#  Cul de sac oest ensorrat (coordenades locals de GaleriaOest)
# ============================================================================

func build_west_dead_end(branch: Node3D) -> void:
	var root := Node3D.new()
	root.name = "EnderrocOest"
	branch.add_child(root)
	# Bloqueig de col·lisió invisible sota l'enderroc.
	var blocker := StaticBody3D.new()
	blocker.position = Vector3(0, 1.3, 18.5)
	root.add_child(blocker)
	_shell.add_collision(blocker, Vector3(7.4, 2.6, 1.4))
	# Lloses de formigó caigudes i biga partida.
	_shell.mesh_box(Vector3(3.2, 0.42, 2.4), Vector3(-1.0, 1.55, 18.4),
		_shell.concrete_mat, Vector3(0.42, 0.12, 0.22), root)
	_shell.mesh_box(Vector3(2.8, 0.36, 2.2), Vector3(1.5, 1.25, 18.7),
		_shell.concrete_wet_mat, Vector3(-0.3, -0.2, -0.28), root)
	_shell.mesh_box(Vector3(2.6, 0.34, 1.9), Vector3(-0.4, 2.9, 19.4),
		_shell.concrete_dark_mat, Vector3(0.75, 0.15, 0.18), root)
	_shell.mesh_box(Vector3(2.2, 0.30, 1.6), Vector3(1.8, 2.75, 19.6),
		_shell.concrete_mat, Vector3(-0.62, 0.3, -0.2), root)
	# Ferros de reforç retorçats i bigues de formigó trencades.
	for i in range(5):
		var x := -1.6 + i * 0.8
		_shell.mesh_cylinder(0.025, 1.4, Vector3(x, 1.9 + (i % 2) * 0.35, 17.65),
			_shell.rust_mat, Vector3(0.45 + i * 0.12, 0.0, 0.25 + i * 0.1), root)
	_shell.mesh_box(Vector3(2.6, 0.22, 0.26), Vector3(-1.1, 0.72, 17.3),
		_shell.concrete_dark_mat, Vector3(0.1, 0.25, 0.55), root)
	_shell.mesh_box(Vector3(2.2, 0.18, 0.22), Vector3(1.2, 0.55, 17.25),
		_shell.concrete_mat, Vector3(-0.12, -0.30, -0.42), root)
	# Munt de runa amb els assets hero.
	_hero(root, "rubble", Vector3(0.2, 0.0, 18.6), 15.0, 1.12, false)
	_hero(root, "rubble", Vector3(-1.75, 0.0, 18.35), -40.0, 0.88, false)
	_hero(root, "rubble", Vector3(1.85, 0.0, 18.2), 85.0, 0.82, false)
	_hero(root, "rubble", Vector3(2.9, BRANCH_WALK_H, 12.6), 55.0, 0.62, true)
	# Cinta de perill i senyal de paret a prop de l'enfonsament.
	_hero(root, "junction_box", Vector3(3.735, 2.0, 11.2), -90.0, 1.0, false)
	_hero(root, "beacon", Vector3(-3.73, 3.05, 14.2), 90.0)
	_add_light(root, Vector3(-3.35, 3.0, 14.2), Color(1.0, 0.14, 0.08), 1.1, 5.5, true)
	_hero(root, "depth_gauge", Vector3(3.715, 1.35, 8.5), -90.0, 1.0, false)
	_hero(root, "valve_stand", Vector3(-2.95, BRANCH_WALK_H, 7.5), 0.0, 1.0, true)


# ============================================================================
#  Il·luminació de les galeries
# ============================================================================

func build_lights() -> void:
	var main := Node3D.new()
	main.name = "LlumsPrincipal"
	_world.add_child(main)
	var lamps := [
		[-26.8, 1.65, false], [-20.0, 1.85, true], [-12.0, 1.75, false],
		[-4.0, 1.85, true], [4.0, 1.85, false], [12.0, 1.85, true],
		[20.0, 1.85, false], [28.0, 1.95, false],
	]
	for entry in lamps:
		var z := float(entry[0])
		var energy := float(entry[1])
		var flicker := bool(entry[2])
		_hero(main, "hanging_lamp", Vector3(0, MAIN_CEIL_H, z), 0.0)
		_add_light(main, Vector3(0, MAIN_CEIL_H - 0.95, z), Color(1.0, 0.74, 0.42),
			energy, 12.5, flicker)
	# Llum càlida de la boca de sortida, vora l'escala de gat i la tapa.
	_add_light(main, Vector3(2.4, 2.55, 29.4), Color(1.0, 0.78, 0.48), 1.4, 7.0, true)
	# Claraboies fredes del sostre.
	_add_ceiling_vent(main, Vector3(-3.45, MAIN_CEIL_H, 14.0))
	_add_ceiling_vent(main, Vector3(3.45, MAIN_CEIL_H, -12.0))

	var east := _world.get_node_or_null("Galeries/GaleriaBombes") as Node3D
	if east != null:
		var east_lmps := [[12.0, 1.35, false], [6.0, 1.15, true]]
		for entry in east_lmps:
			_hero(east, "hanging_lamp", Vector3(0, BRANCH_CEIL_H, float(entry[0])), 0.0)
			_add_light(east, Vector3(0, BRANCH_CEIL_H - 0.95, float(entry[0])),
				Color(1.0, 0.72, 0.40), float(entry[1]), 11.0, bool(entry[2]))
	var west := _world.get_node_or_null("Galeries/GaleriaOest") as Node3D
	if west != null:
		var west_lmps := [[10.0, 1.2, true], [3.0, 0.95, false]]
		for entry in west_lmps:
			_hero(west, "hanging_lamp", Vector3(0, BRANCH_CEIL_H, float(entry[0])), 0.0)
			_add_light(west, Vector3(0, BRANCH_CEIL_H - 0.95, float(entry[0])),
				Color(1.0, 0.72, 0.40), float(entry[1]), 10.5, bool(entry[2]))


func _add_ceiling_vent(parent: Node3D, pos: Vector3) -> void:
	_shell.mesh_cylinder(0.50, 0.08, pos + Vector3(0, -0.04, 0), _shell.metal_mat,
		Vector3.ZERO, parent)
	_shell.mesh_cylinder(0.40, 0.09, pos + Vector3(0, -0.085, 0), _shell.dark_mat,
		Vector3.ZERO, parent)
	for i in range(4):
		_shell.mesh_box(Vector3(1.0, 0.035, 0.06),
			pos + Vector3(0, -0.12, -0.33 + float(i) * 0.22),
			_shell.rust_mat, Vector3.ZERO, parent)
	var light := SpotLight3D.new()
	light.position = pos + Vector3(0, -0.16, 0)
	light.rotation.x = -PI * 0.5
	light.light_color = Color(0.68, 0.78, 0.90)
	light.light_energy = 1.25
	light.spot_range = 7.0
	light.spot_angle = 26.0
	LIGHT_PROJECTOR.apply(light, &"vent")
	parent.add_child(light)

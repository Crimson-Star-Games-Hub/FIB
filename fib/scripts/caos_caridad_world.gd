extends Node3D
## Interior del **Hospital de la Caridad** (Jesuïtes), al Casco Viejo.
## Antiga església/convent barroc reconvertit en hospital de campanya: nau
## única de pedra i estuc, sostre de bigues de fusta, llits hospitalaris, un
## petit altar-presbiteri amb creu i espelmes, prestatgeries de medicines i
## llums càlides. Coordenades: X −7..7, Z −6..6; la porta de sortida al Casco
## és a la paret oest (X = −7, Z = 0) i el jugador apareix a (−5,6, 0,2, 0).

const BUILDER_SCRIPT := preload("res://scripts/caos_casco_builder.gd")
const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")
const DOOR_SCRIPT := preload("res://scripts/door.gd")
const FLICKER_OMNI := preload("res://scripts/flickering_omni.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const StaticBatcherScript := preload("res://scripts/static_batcher.gd")

const HALF_X := 7.0
const HALF_Z := 6.0
const WALL_H := 6.2
const WALL_T := 0.5
const DOOR_Z := 0.0
const DOOR_WIDTH := 2.1
const DOOR_HEIGHT := 2.8

var _b
var _flicker_lights: Array = []
var _flicker_base: Array = []


func _ready() -> void:
	_b = BUILDER_SCRIPT.new(self)
	_build_floor_and_walls()
	_build_ceiling()
	_build_altar()
	_build_wards()
	_build_lighting()
	_build_door()
	StaticBatcherScript.bake_deferred(self)


func _process(_delta: float) -> void:
	var t := float(Time.get_ticks_msec()) / 1000.0
	for i in range(_flicker_lights.size()):
		var light := _flicker_lights[i] as Light3D
		if light == null:
			continue
		var base: float = _flicker_base[i]
		var n := sin(t * (4.2 + float(i % 3)) + float(i) * 1.4) + sin(t * 11.0 + float(i)) * 0.4
		light.light_energy = base * clampf(0.84 + n * 0.11, 0.55, 1.0)


func _build_floor_and_walls() -> void:
	var floor_mat := PBR_LIBRARY.make(&"stone")
	floor_mat.albedo_color = Color(0.43, 0.38, 0.31)
	floor_mat.roughness = 0.74
	floor_mat.uv1_scale = Vector3.ONE * 0.38
	var plaster: Material = _b.mat("plaster_cream")
	var stone: Material = _b.mat("limestone")
	var stone_dark: Material = _b.mat("limestone_dark")
	var dark: Material = _b.mat("charcoal")
	# Solera de pedra (cara superior a Y = 0) i col·lisió.
	_b.add_mesh_box(Vector3(HALF_X * 2.0 + 1.0, 0.2, HALF_Z * 2.0 + 1.0),
		Vector3(0.0, -0.1, 0.0), floor_mat, Vector3.ZERO, self)
	_b.add_collision_box(self, Vector3(HALF_X * 2.0 + 1.0, 0.2, HALF_Z * 2.0 + 1.0),
		Vector3(0.0, -0.1, 0.0), 0.0, "ColisioTerraCaridad")
	# Parets nord, sud i est.
	var len_x := HALF_X * 2.0 + WALL_T * 2.0
	var len_z := HALF_Z * 2.0
	_b.add_mesh_box(Vector3(len_x, WALL_H, WALL_T),
		Vector3(0.0, WALL_H * 0.5, -HALF_Z - WALL_T * 0.5), plaster, Vector3.ZERO, self)
	_b.add_mesh_box(Vector3(len_x, WALL_H, WALL_T),
		Vector3(0.0, WALL_H * 0.5, HALF_Z + WALL_T * 0.5), plaster, Vector3.ZERO, self)
	_b.add_mesh_box(Vector3(WALL_T, WALL_H, HALF_Z * 2.0 + WALL_T * 2.0),
		Vector3(HALF_X + WALL_T * 0.5, WALL_H * 0.5, 0.0), plaster, Vector3.ZERO, self)
	_b.add_collision_box(self, Vector3(len_x, WALL_H, WALL_T),
		Vector3(0.0, WALL_H * 0.5, -HALF_Z - WALL_T * 0.5), 0.0, "ColisioParetNord")
	_b.add_collision_box(self, Vector3(len_x, WALL_H, WALL_T),
		Vector3(0.0, WALL_H * 0.5, HALF_Z + WALL_T * 0.5), 0.0, "ColisioParetSud")
	_b.add_collision_box(self, Vector3(WALL_T, WALL_H, HALF_Z * 2.0 + WALL_T * 2.0),
		Vector3(HALF_X + WALL_T * 0.5, WALL_H * 0.5, 0.0), 0.0, "ColisioParetEst")
	# Paret oest amb obertura per a la porta.
	var door_half := DOOR_WIDTH * 0.5
	var side_len := HALF_Z - door_half
	var west_x := -HALF_X - WALL_T * 0.5
	for side: float in [-1.0, 1.0]:
		var cz := side * (door_half + side_len * 0.5)
		_b.add_mesh_box(Vector3(WALL_T, WALL_H, side_len),
			Vector3(west_x, WALL_H * 0.5, cz), plaster, Vector3.ZERO, self)
		_b.add_collision_box(self, Vector3(WALL_T, WALL_H, side_len),
			Vector3(west_x, WALL_H * 0.5, cz), 0.0, "ColisioParetOest")
	var lintel_h := WALL_H - DOOR_HEIGHT
	_b.add_mesh_box(Vector3(WALL_T, lintel_h, DOOR_WIDTH + 0.1),
		Vector3(west_x, DOOR_HEIGHT + lintel_h * 0.5, DOOR_Z), plaster, Vector3.ZERO, self)
	_b.add_collision_box(self, Vector3(WALL_T, lintel_h, DOOR_WIDTH + 0.1),
		Vector3(west_x, DOOR_HEIGHT + lintel_h * 0.5, DOOR_Z), 0.0, "ColisioLlindaOest")
	# Sòcol de pedra a les parets (separat 1 cm de la cara del guix).
	var dado_h := 1.1
	_b.add_mesh_box(Vector3(HALF_X * 2.0, dado_h, 0.08),
		Vector3(0.0, dado_h * 0.5 + 0.02, -HALF_Z + 0.045), stone_dark, Vector3.ZERO, self)
	_b.add_mesh_box(Vector3(HALF_X * 2.0, dado_h, 0.08),
		Vector3(0.0, dado_h * 0.5 + 0.02, HALF_Z - 0.045), stone_dark, Vector3.ZERO, self)
	_b.add_mesh_box(Vector3(0.08, dado_h, HALF_Z * 2.0),
		Vector3(HALF_X - 0.045, dado_h * 0.5 + 0.02, 0.0), stone_dark, Vector3.ZERO, self)
	for side: float in [-1.0, 1.0]:
		var z0 := side * (door_half + 0.05)
		var z1 := side * HALF_Z
		var cz := (z0 + z1) * 0.5
		var l := absf(z1 - z0)
		_b.add_mesh_box(Vector3(0.08, dado_h, l),
			Vector3(-HALF_X + 0.045, dado_h * 0.5 + 0.02, cz), stone_dark, Vector3.ZERO, self)
	# Cornisa superior i pilastres de pedra.
	_b.add_mesh_box(Vector3(HALF_X * 2.0, 0.26, 0.26),
		Vector3(0.0, WALL_H - 0.32, -HALF_Z + 0.14), stone, Vector3.ZERO, self)
	_b.add_mesh_box(Vector3(HALF_X * 2.0, 0.26, 0.26),
		Vector3(0.0, WALL_H - 0.32, HALF_Z - 0.14), stone, Vector3.ZERO, self)
	for px: float in [-6.6, -2.2, 2.2, 6.6]:
		for side: float in [-1.0, 1.0]:
			_b.add_mesh_box(Vector3(0.3, WALL_H - 0.4, 0.18),
				Vector3(px, (WALL_H - 0.4) * 0.5, side * (HALF_Z - 0.12)), stone,
				Vector3.ZERO, self)
	# Obertura fosca darrere la porta oest (perquè no es vegi el buit).
	_b.add_mesh_box(Vector3(0.12, DOOR_HEIGHT, DOOR_WIDTH + 0.1),
		Vector3(west_x - 0.22, DOOR_HEIGHT * 0.5, DOOR_Z), dark, Vector3.ZERO, self)
	# Finestres altes a la paret nord (arcs amb vidre fosc i marc de pedra).
	var fac: Node3D = _b.facade(self, Vector3(0.0, 0.0, -HALF_Z + 0.04), 0.0, "FinestresNord")
	for wx: float in [-3.4, 0.0, 3.4]:
		_b.add_arched_opening(fac, wx, 3.45, 1.15, 2.0, stone_dark, dark, 0.02)
	# Porta interior de fusta al fons? No: només la sortida oest.


func _build_ceiling() -> void:
	var ceiling_mat := PBR_LIBRARY.make(&"concrete_dark")
	ceiling_mat.albedo_color = Color(0.22, 0.19, 0.16)
	_b.add_mesh_box(Vector3(HALF_X * 2.0 + WALL_T * 2.0, 0.2, HALF_Z * 2.0 + WALL_T * 2.0),
		Vector3(0.0, WALL_H + 0.1, 0.0), ceiling_mat, Vector3.ZERO, self)
	var wood: Material = _b.mat("wood_dark")
	for i in range(7):
		var z := -5.0 + float(i) * 1.67
		_b.add_mesh_box(Vector3(HALF_X * 2.0, 0.3, 0.24),
			Vector3(0.0, WALL_H - 0.16, z), wood, Vector3.ZERO, self)
	# Biga carenera longitudinal.
	_b.add_mesh_box(Vector3(0.32, 0.34, HALF_Z * 2.0),
		Vector3(0.0, WALL_H - 0.12, 0.0), wood, Vector3.ZERO, self)


func _build_altar() -> void:
	var node := Node3D.new()
	node.name = "PresbiteriCaritat"
	add_child(node)
	var stone_dark: Material = _b.mat("limestone_dark")
	# Tarima de pedra a l'extrem est (X 4,4..7,0).
	_b.add_mesh_box(Vector3(2.6, 0.18, 5.6), Vector3(5.7, 0.09, 0.0), stone_dark,
		Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(2.6, 0.18, 5.6), Vector3(5.7, 0.09, 0.0), 0.0,
		"ColisioTarimaCaritat")
	# Altar major i creu a la paret est.
	_b.mansion_church("altar", Vector3(6.05, 0.18, 0.0), 90.0, 1.0, true,
		"AltarCaritat", node)
	_b.mansion_church("crucifix", Vector3(6.95, 4.3, 0.0), -90.0, 0.7, false,
		"CrucifixCaritat", node)
	for sz: float in [-2.15, 2.15]:
		_b.mansion_church("candelabra", Vector3(5.5, 0.18, sz), 90.0, 1.0, true,
			"CanalobreCaritat", node)
	for sz: float in [-0.7, 0.7]:
		_b.mansion_church("altar_candlestick", Vector3(5.6, 1.28, sz), 0.0, 1.0, false,
			"CiriAltar", node)
	# Catifa curta davant l'altar.
	var runner := PBR_LIBRARY.make(&"concrete_dark")
	runner.albedo_color = Color(0.22, 0.08, 0.07)
	_b.add_mesh_box(Vector3(1.5, 0.02, 3.4), Vector3(4.3, 0.2, 0.0), runner, Vector3.ZERO, node)


func _build_wards() -> void:
	var node := Node3D.new()
	node.name = "ZonaLlits"
	add_child(node)
	# Llits hospitalaris al llarg de la paret nord.
	var beds := [[-2.3, -4.65, 0.0], [0.7, -4.65, 0.0], [3.7, -4.65, 0.0]]
	for i in range(beds.size()):
		var spec: Array = beds[i]
		var pos := Vector3(float(spec[0]), 0.0, float(spec[1]))
		_b.mansion_hospital("bed", pos, float(spec[2]), 1.0, true,
			"LlitCaritat%d" % i, node)
		_b.mansion_hospital("iv", pos + Vector3(1.35, 0.0, -0.15), 0.0, 1.0, true,
			"SueroCaritat%d" % i, node)
	_b.mansion_hospital("cabinet", Vector3(-3.55, 0.0, -4.9), 0.0, 1.0, true,
		"ArmariCostat", node)
	_b.mansion_hospital("privacy_screen", Vector3(2.4, 0.0, -2.6), 30.0, 1.0, true,
		"BiomboCaritat", node)
	# Farmàcia i rebost a la paret sud.
	_b.mansion_hospital("shelf", Vector3(-2.4, 0.0, 5.25), 180.0, 1.0, true,
		"PrestatgeMedicinesA", node)
	_b.mansion_hospital("shelf", Vector3(0.7, 0.0, 5.25), 180.0, 1.0, true,
		"PrestatgeMedicinesB", node)
	_b.mansion_hospital("med_cart", Vector3(2.9, 0.0, 3.4), 20.0, 1.0, true,
		"CarroMedicines", node)
	_b.mansion_hospital("wheelchair", Vector3(-5.6, 0.0, 3.6), -35.0, 1.0, false,
		"CadiraRodesCaritat", node)
	_b.raso("crate", Vector3(-6.0, 0.0, -4.75), 10.0, 0.95, true, "CaixaSubministraments",
		node)
	_b.raso("barrel", Vector3(-5.0, 0.0, -5.1), 0.0, 1.0, true, "BidóAiguaCaritat", node)
	_b.raso("bench", Vector3(-4.4, 0.0, 5.55), 0.0, 1.0, true, "BancEsperaCaritat", node)


func _build_lighting() -> void:
	# Llums càlids de les espelmes i de treball de la nau.
	var positions := [
		[Vector3(5.2, 2.7, 0.0), 2.1, 9.0, 0.2],
		[Vector3(-2.2, 3.6, 0.0), 1.6, 8.5, 1.5],
		[Vector3(1.4, 3.2, 2.6), 1.4, 7.5, 2.9],
	]
	for i in range(positions.size()):
		var spec: Array = positions[i]
		var light = FLICKER_OMNI.new()
		light.name = "LlumCaritat%d" % i
		light.position = spec[0] as Vector3
		light.light_color = Color(1.0, 0.72, 0.42)
		light.light_energy = float(spec[1])
		light.omni_range = float(spec[2])
		light.shadow_enabled = i == 0
		light.shadow_blur = 1.6
		light.base_energy = float(spec[1])
		light.flicker_speed = 0.75
		light.min_factor = 0.82
		light.deep_cuts = false
		light.seed_offset = float(spec[3])
		add_child(light)
		_flicker_lights.append(light)
		_flicker_base.append(float(spec[1]))
	# Una llum freda suau que entra per les finestres altes.
	var cold := OmniLight3D.new()
	cold.name = "LlumFinestresCaritat"
	cold.position = Vector3(0.0, 4.4, -4.6)
	cold.light_color = Color(0.72, 0.82, 0.9)
	cold.light_energy = 1.1
	cold.omni_range = 8.0
	cold.shadow_enabled = false
	add_child(cold)


func _build_door() -> void:
	var wood: Material = _b.mat("wood_dark")
	var door = DOOR_SCRIPT.new()
	door.name = "PortaSortidaCaridad"
	door.width = DOOR_WIDTH
	door.height = DOOR_HEIGHT
	door.position = Vector3(-HALF_X + 0.04, 1.4, DOOR_Z)
	door.rotation.y = PI * 0.5
	door.panel_material = wood
	door.scene_path = SceneTransitionsScript.scene_path("caos_casco")
	door.transition_title = "CASCO VIEJO"
	door.arrival_id = &"caos_casco_from_caridad"
	door.prompt_text = "Sortir al Casco Viejo [E]"
	add_child(door)

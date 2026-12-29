extends Node3D
## Interior del **Almacén de la Estación**: nau industrial de maó i formigó de
## 24 × 16 m (X −12..12, Z −8..8, altura 6,5 m) amb encavallades d'acer, sostre
## de xapa, finestres altes, prestatgeries, palets, caixes de botí, escriptori
## amb el registre del magatzem i una gàbia de ferro amb el Preso del Almacén.
## La porta de sortida a La Estación és al mur nord (Z = −8) i el jugador arriba
## a (0, 0,2, −6,0) mirant al sud.

const BUILDER_SCRIPT := preload("res://scripts/caos_estacion_builder.gd")
const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")
const DOOR_SCRIPT := preload("res://scripts/door.gd")
const ITEM_PICKUP_SCRIPT := preload("res://scripts/item_pickup.gd")
const FLICKER_OMNI := preload("res://scripts/flickering_omni.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const StaticBatcherScript := preload("res://scripts/static_batcher.gd")

const HALF_X := 12.0
const HALF_Z := 8.0
const WALL_H := 6.5
const WALL_T := 0.5
const DOOR_Z := -7.92
const DOOR_W := 2.6
const DOOR_H := 3.2
const CAGE_X0 := 7.2
const CAGE_X1 := 10.8
const CAGE_Z0 := 4.2
const CAGE_Z1 := 7.4
const LAMP_ENERGY := 5.0
const LAMP_RANGE := 12.5
## Maó més clar que el de l'exterior: aquí no li toca el sol.
const BRICK_TINT := Color(0.42, 0.33, 0.285)

var _b
var _flicker_lights: Array = []
var _lamp_positions: Array = []


func _ready() -> void:
	_b = BUILDER_SCRIPT.new(self)
	_build_shell()
	_build_ceiling_structure()
	_build_cage()
	_build_props()
	_build_lights()
	_build_door()
	_build_record_pickup()
	StaticBatcherScript.bake_deferred(self)


func _build_shell() -> void:
	var brick: StandardMaterial3D = _b.mat("brick_soot").duplicate()
	brick.albedo_color = BRICK_TINT
	var concrete: Material = _b.mat("concrete_soot")
	var dark: Material = _b.mat("charcoal")
	var glass: Material = _b.mat("glass")
	var floor_mat := PBR_LIBRARY.make(&"concrete")
	floor_mat.albedo_color = Color(0.27, 0.28, 0.29)
	floor_mat.roughness = 0.88
	floor_mat.uv1_scale = Vector3.ONE * 0.26
	# Solera de formigó (cara superior a Y = 0) i col·lisió.
	_b.add_mesh_box(Vector3(HALF_X * 2.0 + 1.0, 0.2, HALF_Z * 2.0 + 1.0),
		Vector3(0.0, -0.1, 0.0), floor_mat, Vector3.ZERO, self)
	_b.add_collision_box(self, Vector3(HALF_X * 2.0 + 1.0, 0.2, HALF_Z * 2.0 + 1.0),
		Vector3(0.0, -0.1, 0.0), 0.0, "ColisioTerraAlmacen")
	# Parets sud, est i oest.
	var len_x := HALF_X * 2.0 + WALL_T * 2.0
	var len_z := HALF_Z * 2.0
	_b.add_mesh_box(Vector3(len_x, WALL_H, WALL_T),
		Vector3(0.0, WALL_H * 0.5, HALF_Z + WALL_T * 0.5), brick, Vector3.ZERO, self)
	_b.add_mesh_box(Vector3(WALL_T, WALL_H, HALF_Z * 2.0 + WALL_T * 2.0),
		Vector3(HALF_X + WALL_T * 0.5, WALL_H * 0.5, 0.0), brick, Vector3.ZERO, self)
	_b.add_mesh_box(Vector3(WALL_T, WALL_H, HALF_Z * 2.0 + WALL_T * 2.0),
		Vector3(-HALF_X - WALL_T * 0.5, WALL_H * 0.5, 0.0), brick, Vector3.ZERO, self)
	_b.add_collision_box(self, Vector3(len_x, WALL_H, WALL_T),
		Vector3(0.0, WALL_H * 0.5, HALF_Z + WALL_T * 0.5), 0.0, "ColisioParetSudAlmacen")
	_b.add_collision_box(self, Vector3(WALL_T, WALL_H, HALF_Z * 2.0 + WALL_T * 2.0),
		Vector3(HALF_X + WALL_T * 0.5, WALL_H * 0.5, 0.0), 0.0, "ColisioParetEstAlmacen")
	_b.add_collision_box(self, Vector3(WALL_T, WALL_H, HALF_Z * 2.0 + WALL_T * 2.0),
		Vector3(-HALF_X - WALL_T * 0.5, WALL_H * 0.5, 0.0), 0.0, "ColisioParetOestAlmacen")
	# Paret nord amb obertura per a la porta.
	var side_w := HALF_X - DOOR_W * 0.5 + WALL_T * 0.5
	for side: float in [-1.0, 1.0]:
		var cx := side * (DOOR_W * 0.5 + side_w * 0.5)
		_b.add_mesh_box(Vector3(side_w, WALL_H, WALL_T),
			Vector3(cx, WALL_H * 0.5, -HALF_Z - WALL_T * 0.5), brick, Vector3.ZERO, self)
		_b.add_collision_box(self, Vector3(side_w, WALL_H, WALL_T),
			Vector3(cx, WALL_H * 0.5, -HALF_Z - WALL_T * 0.5), 0.0, "ColisioParetNordAlmacen")
	var lintel_h := WALL_H - DOOR_H
	_b.add_mesh_box(Vector3(DOOR_W + 0.2, lintel_h, WALL_T),
		Vector3(0.0, DOOR_H + lintel_h * 0.5, -HALF_Z - WALL_T * 0.5), brick,
		Vector3.ZERO, self)
	_b.add_collision_box(self, Vector3(DOOR_W + 0.2, lintel_h, WALL_T),
		Vector3(0.0, DOOR_H + lintel_h * 0.5, -HALF_Z - WALL_T * 0.5), 0.0,
		"ColisioLlindaNordAlmacen")
	_b.add_mesh_box(Vector3(DOOR_W + 0.2, DOOR_H + 0.1, 0.1),
		Vector3(0.0, DOOR_H * 0.5, -HALF_Z - 0.16), dark, Vector3.ZERO, self)
	# Sòcol de formigó a les parets i pilastres.
	for side: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(HALF_X * 2.0, 1.0, 0.1),
			Vector3(0.0, 0.5, side * (HALF_Z - 0.06)), concrete, Vector3.ZERO, self)
		_b.add_mesh_box(Vector3(0.1, 1.0, HALF_Z * 2.0),
			Vector3(side * (HALF_X - 0.06), 0.5, 0.0), concrete, Vector3.ZERO, self)
		# Finestres altes a les parets laterals (vidre brut i marc d'acer).
		for wz: float in [-5.0, -1.5, 2.0, 5.2]:
			var wx := side * (HALF_X - 0.12)
			_b.add_mesh_box(Vector3(0.12, 1.25, 2.0),
				Vector3(wx, 4.85, wz), glass, Vector3.ZERO, self)
			_b.add_mesh_box(Vector3(0.18, 0.12, 2.2),
				Vector3(wx - side * 0.04, 5.52, wz), _b.mat("steel"), Vector3.ZERO, self)
			_b.add_mesh_box(Vector3(0.18, 0.12, 2.2),
				Vector3(wx - side * 0.04, 4.18, wz), _b.mat("steel"), Vector3.ZERO, self)
			_b.add_mesh_box(Vector3(0.18, 1.45, 0.1),
				Vector3(wx - side * 0.04, 4.85, wz), _b.mat("steel"), Vector3.ZERO, self)
	# Encavallades i pilastres interiors d'acer.
	for px: float in [-10.8, -5.6, 0.0, 5.6, 10.8]:
		for pz: float in [-7.4, 7.4]:
			_b.add_mesh_box(Vector3(0.34, WALL_H - 0.4, 0.34),
				Vector3(px, (WALL_H - 0.4) * 0.5, pz), _b.mat("steel"), Vector3.ZERO, self)


func _build_ceiling_structure() -> void:
	var steel: Material = _b.mat("steel")
	var corrugated: Material = _b.mat("corrugated")
	var soot: Material = _b.mat("soot")
	# Sostre de xapa (cara inferior a 6,5) i bigues creuades.
	_b.add_mesh_box(Vector3(HALF_X * 2.0 + 1.2, 0.22, HALF_Z * 2.0 + 1.2),
		Vector3(0.0, WALL_H + 0.11, 0.0), corrugated, Vector3.ZERO, self)
	for pz: float in [-6.0, -2.0, 2.0, 6.0]:
		_b.add_mesh_box(Vector3(HALF_X * 2.0, 0.26, 0.26),
			Vector3(0.0, WALL_H - 0.3, pz), steel, Vector3.ZERO, self)
		_b.add_mesh_box(Vector3(HALF_X * 2.0, 0.08, 0.48),
			Vector3(0.0, WALL_H - 0.52, pz), soot, Vector3.ZERO, self)
	for px: float in [-9.0, -4.5, 0.0, 4.5, 9.0]:
		_b.add_mesh_box(Vector3(0.22, 0.32, HALF_Z * 2.0),
			Vector3(px, WALL_H - 0.62, 0.0), steel, Vector3.ZERO, self)
	# Tirants diagonals en dues encavallades.
	for pz: float in [-6.0, 6.0]:
		for i in range(2):
			var x0 := -11.0 + float(i) * 11.0
			_b.add_mesh_box(Vector3(11.4, 0.12, 0.12),
				Vector3(x0 + 5.5, WALL_H - 1.15, pz), steel,
				Vector3(0.0, 0.0, 0.12 if i == 0 else -0.12), self)


func _build_cage() -> void:
	var node := Node3D.new()
	node.name = "JaulaAlmacen"
	add_child(node)
	var steel: Material = _b.mat("steel")
	var concrete: Material = _b.mat("concrete_soot")
	var cx := (CAGE_X0 + CAGE_X1) * 0.5
	var cz := (CAGE_Z0 + CAGE_Z1) * 0.5
	var w := CAGE_X1 - CAGE_X0
	var d := CAGE_Z1 - CAGE_Z0
	# Base de formigó i barrots verticals.
	_b.add_mesh_box(Vector3(w + 0.2, 0.18, d + 0.2), Vector3(cx, 0.09, cz),
		concrete, Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(w + 0.2, 3.2, d + 0.2),
		Vector3(cx, 1.6, cz), 0.0, "ColisioJaulaAlmacen")
	# Barrots a les cares oest i nord (visibles des del passadís).
	for i in range(8):
		var bz := CAGE_Z0 + 0.2 + float(i) * ((d - 0.4) / 7.0)
		_b.add_mesh_cylinder(0.045, 3.1, Vector3(CAGE_X0, 1.73, bz), steel,
			Vector3.ZERO, node)
	for i in range(8):
		var bx := CAGE_X0 + 0.2 + float(i) * ((w - 0.4) / 7.0)
		_b.add_mesh_cylinder(0.045, 3.1, Vector3(bx, 1.73, CAGE_Z0), steel,
			Vector3.ZERO, node)
	for side: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(w, 0.1, 0.1),
			Vector3(cx, 0.35, CAGE_Z0), steel, Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(w, 0.1, 0.1),
			Vector3(cx, 3.25, CAGE_Z0), steel, Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(0.1, 0.1, d),
			Vector3(CAGE_X0, 0.35, cz), steel, Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(0.1, 0.1, d),
			Vector3(CAGE_X0, 3.25, cz), steel, Vector3.ZERO, node)
		break
	# Porta de barrots (tancada) a la cara oest.
	_b.add_mesh_box(Vector3(0.08, 2.4, 1.25),
		Vector3(CAGE_X0 - 0.02, 1.85, cz + 0.65), _b.mat("charcoal"), Vector3.ZERO, node)


func _build_props() -> void:
	var props := Node3D.new()
	props.name = "ExistenciesAlmacen"
	add_child(props)
	# Prestatgeries i palets a la banda oest.
	_b.brutalist("storage_rack", Vector3(-9.8, 0.0, -4.8), 90.0, 1.0, true,
		"PrestatgeAlmacenA", props)
	_b.brutalist("storage_rack", Vector3(-9.8, 0.0, 0.4), 90.0, 1.0, true,
		"PrestatgeAlmacenB", props)
	_b.brutalist("storage_rack", Vector3(-9.8, 0.0, 5.4), 90.0, 1.0, true,
		"PrestatgeAlmacenC", props)
	_b.factory("pallet_crates", Vector3(-6.4, 0.0, -5.0), 10.0, 1.0, true,
		"PaletAlmacenA", props)
	_b.factory("pallet_crates", Vector3(-6.6, 0.0, -1.2), -12.0, 1.0, true,
		"PaletAlmacenB", props)
	_b.factory("office_desk", Vector3(-6.4, 0.0, 5.8), 0.0, 1.0, true,
		"EscriptoriAlmacen", props)
	_b.raso("crate", Vector3(-3.8, 0.0, 6.9), 12.0, 0.95, true,
		"CaixaAlmacenA", props)
	_b.raso("barrel", Vector3(-9.3, 0.0, 7.2), 0.0, 1.0, true, "BarrilAlmacen", props)
	_b.factory("scrap_pile", Vector3(-4.9, 0.0, 2.2), 20.0, 0.9, true,
		"FerrallaAlmacen", props)
	_b.factory("cardboard_collapsed", Vector3(-4.8, 0.0, 4.2), 25.0, 1.0, false,
		"CartroAlmacen", props)
	# Banda est (fora de la gàbia): caixes de botí i generador.
	_b.factory("pallet_crates", Vector3(8.6, 0.0, -5.8), 6.0, 1.0, true,
		"PaletAlmacenC", props)
	_b.brutalist("supply_crate", Vector3(7.4, 0.0, -2.6), 12.0, 1.0, true,
		"CaixaBotiAlmacenA", props)
	_b.brutalist("ammo_crate", Vector3(9.2, 0.0, -3.6), -10.0, 1.0, true,
		"CaixaBotiAlmacenB", props)
	_b.brutalist("storage_rack", Vector3(10.4, 0.0, 0.4), 90.0, 1.0, true,
		"PrestatgeAlmacenD", props)
	_b.brutalist("generator", Vector3(4.0, 0.0, 0.6), 15.0, 0.85, true,
		"GeneradorAlmacen", props)
	_b.factory("crate_open_parts", Vector3(5.8, 0.0, -6.2), 18.0, 1.0, true,
		"CaixaObertaAlmacen", props)
	_b.factory("scrap_pile", Vector3(9.6, 0.0, 2.8), -15.0, 0.85, false,
		"FerrallaAlmacenB", props)
	# Interior de la gàbia: llitera i galleda.
	_b.raso("bench", Vector3(9.6, 0.18, 6.4), 0.0, 0.9, false, "LliteraJaula", props)
	_b.raso("barrel", Vector3(8.0, 0.18, 6.6), 0.0, 0.75, false, "GalledaJaula", props)


func _build_lights() -> void:
	var fixture_mat: Material = _b.mat("cold_lamp")
	for i in range(4):
		var p: Vector3 = [Vector3(-6.0, 5.3, -3.0), Vector3(5.0, 5.3, -3.0),
			Vector3(-5.0, 5.3, 3.4), Vector3(5.0, 5.3, 3.8)][i]
		_b.add_mesh_cylinder(0.04, 0.9, p + Vector3(0.0, 0.55, 0.0),
			_b.mat("steel"), Vector3.ZERO, self)
		_b.add_mesh_cylinder(0.42, 0.22, p + Vector3(0.0, 0.1, 0.0),
			_b.mat("soot"), Vector3.ZERO, self)
		_b.add_mesh_box(Vector3(0.22, 0.12, 0.22), p + Vector3(0.0, -0.08, 0.0),
			fixture_mat, Vector3.ZERO, self)
		var light := FLICKER_OMNI.new()
		light.name = "LlumAlmacen%d" % i
		light.position = p + Vector3(0.0, -0.2, 0.0)
		light.light_color = Color(0.78, 0.86, 1.0) if i % 2 == 0 else Color(1.0, 0.78, 0.5)
		light.light_energy = LAMP_ENERGY
		light.omni_range = LAMP_RANGE
		light.shadow_enabled = i == 1
		light.shadow_blur = 1.7
		light.base_energy = LAMP_ENERGY
		light.flicker_speed = 0.8
		light.min_factor = 0.86
		light.seed_offset = float(i) * 1.41
		add_child(light)
		_flicker_lights.append(light)
		_lamp_positions.append(p)


func _build_door() -> void:
	var door = DOOR_SCRIPT.new()
	door.name = "PortaSortidaAlmacen"
	door.width = DOOR_W
	door.height = DOOR_H
	door.position = Vector3(0.0, 1.6, DOOR_Z)
	door.panel_material = _b.mat("rust")
	door.metal_door = true
	door.scene_path = SceneTransitionsScript.scene_path("caos_estacion")
	door.transition_title = "LA ESTACIÓN"
	door.arrival_id = &"caos_estacion_from_almacen"
	door.prompt_text = "Sortir a La Estación [E]"
	add_child(door)


func _build_record_pickup() -> void:
	var pickup = ITEM_PICKUP_SCRIPT.new()
	pickup.name = "RegistreEstacion"
	pickup.item_id = &"registre_estacion"
	pickup.count = 1
	pickup.persistent_id = &"estacion_registre_almacen"
	pickup.position = Vector3(-6.4, 1.02, 5.8)
	add_child(pickup)

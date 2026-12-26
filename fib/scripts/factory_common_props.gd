extends RefCounted
## Detalls comuns de les tres fàbriques bessones: oficina d'entrada, vestidor,
## moll de càrrega i nau de producció. El mobiliari i els fanals són assets de
## Blender de `FactoryAssets` (i de l'Hospital/Ajuntament reutilitzats);
## l'estructura viu a `factory_shell.gd`.

const ASSETS := preload("res://scripts/factory_assets.gd")
const MANSION := preload("res://scripts/mansion_assets.gd")

const X_HALF := FactoryLayout.X_HALF
const Z_HALF := FactoryLayout.Z_HALF
const FLOOR_H := FactoryLayout.FLOOR_H
const SERVICE_Z := FactoryLayout.SERVICE_Z
const WALL_T := FactoryLayout.WALL_T
const DOCK_W := FactoryLayout.DOCK_W
const OFFICE_DOOR_X := FactoryLayout.OFFICE_DOOR_X
const VESTIDOR_DOOR_X := FactoryLayout.VESTIDOR_DOOR_X

var _b: FactoryBuilder


func _init(builder: FactoryBuilder) -> void:
	_b = builder


func _hero(parent: Node3D, asset: String, pos: Vector3, yaw_deg := 0.0,
		collide := false, scale_f := 1.0, node_name := "") -> Node3D:
	return ASSETS.spawn(parent, asset, pos, yaw_deg, scale_f, collide, node_name)


func build(parent: Node3D) -> void:
	_build_office(parent)
	_build_changing_room(parent)
	_build_loading_dock(parent)
	_build_hall_details(parent)


# ============================================================================
#  Oficina d'entrada
# ============================================================================

func _build_office(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "Oficina"
	parent.add_child(root)
	# Escriptori d'acer i formica, cadira i arxivador reutilitzat de l'hospital.
	_hero(root, "office_desk", Vector3(-14.05, 0.0, -7.3), 90.0, true)
	MANSION.spawn_hospital(root, "office_chair", Vector3(-13.05, 0.0, -7.3), -90.0, 1.0, true)
	MANSION.spawn_hospital(root, "file_cabinet", Vector3(-14.28, 0.0, -9.13), 0.0, 1.0, true)
	MANSION.spawn_ajuntament(root, "safe", Vector3(-14.25, 0.0, -5.85), 90.0, 0.78, true)
	# Suro d'anuncis amb fulls i xinxetes a la paret oest.
	var wall_x := -X_HALF + WALL_T * 0.5
	_b.mesh_box(Vector3(0.08, 1.15, 1.60), Vector3(wall_x + 0.04, 2.05, -7.25),
		_b.mat("cardboard"), Vector3.ZERO, root)
	_b.mesh_box(Vector3(0.03, 1.05, 1.50), Vector3(wall_x + 0.085, 2.05, -7.25),
		_b.mat("wood"), Vector3.ZERO, root)
	for i in range(5):
		var py := 1.62 + float(i % 2) * 0.42 + float(i / 4) * 0.28
		var pz := -7.80 + float(i % 4) * 0.38
		_b.mesh_box(Vector3(0.018, 0.24, 0.30), Vector3(wall_x + 0.108, py, pz),
			_b.mat("paper"), Vector3(0.06 * float(i % 3 - 1), 0.0, 0.0), root)
		_b.mesh_cylinder(0.022, 0.03, Vector3(wall_x + 0.125, py + 0.09, pz),
			_b.mat("red"), Vector3(0.0, 0.0, PI * 0.5), root)
	# Rellotge de paret reutilitzat de l'Ajuntament (encastat a la paret).
	MANSION.spawn_ajuntament(root, "clock", Vector3(wall_x - 0.01, 3.05, -7.25), 90.0, 0.85, false)
	# Paperera, cartró xafat al racó i llum lineal de sostre amb el seu punt de llum.
	MANSION.spawn_hospital(root, "bin", Vector3(-12.7, 0.0, -5.65), 0.0, 0.72, true)
	_hero(root, "cardboard_collapsed", Vector3(-12.9, 0.0, -9.15), 15.0, false, 0.75)
	_hero(root, "linear_light", Vector3(-12.0, 3.60, -7.4), 0.0, false)
	_b.add_light(Vector3(-12.0, 3.15, -7.4), Color(1.0, 0.72, 0.42), 1.9, 8.0, root, true)


# ============================================================================
#  Vestidor
# ============================================================================

func _build_changing_room(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "Vestidor"
	parent.add_child(root)
	_hero(root, "locker_row", Vector3(-6.83, 0.0, -9.46), 0.0, true)
	_hero(root, "changing_bench", Vector3(-6.55, 0.0, -6.35), 0.0, true)
	# Penjadors amb granota i pica a la partició est del vestidor, encastats
	# fins que el dors de l'asset toqui la cara de la paret.
	var partition_face := FactoryLayout.VESTIDOR_X - WALL_T * 0.5
	_hero(root, "peg_rail", Vector3(partition_face, 1.72, -7.9), -90.0, false)
	_hero(root, "wash_basin", Vector3(partition_face + 0.002, 1.0, -5.75), -90.0, false)
	# Llum lineal de sostre.
	_hero(root, "linear_light", Vector3(-6.3, 3.60, -7.5), 0.0, false)
	_b.add_light(Vector3(-6.3, 3.15, -7.5), Color(1.0, 0.76, 0.48), 1.4, 7.0, root, false)


# ============================================================================
#  Moll de càrrega
# ============================================================================

func _build_loading_dock(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "MollCarrega"
	parent.add_child(root)
	_b.hazard_stripes(Vector3(0.0, 0.0, SERVICE_Z + 0.55), DOCK_W, 0.50, 0.0, root)
	# Palets amb caixes de fusta a banda i banda, deixant el pas central lliure.
	_hero(root, "pallet_crates", Vector3(-3.0, 0.0, -8.65), 8.0, true)
	_hero(root, "pallet_crates", Vector3(3.05, 0.0, -8.6), -6.0, true)
	_hero(root, "hand_truck", Vector3(-1.85, 0.0, -6.05), 25.0, false)
	_hero(root, "crate_open_cans", Vector3(1.5, 0.0, -7.35), -12.0, true)
	_hero(root, "cardboard_collapsed", Vector3(-3.0, 0.0, -6.3), 15.0, false, 0.8)
	# Biga de suport amb dos llums lineals suspesos al moll.
	for sx in [-1.5, 1.5]:
		_hero(root, "linear_light", Vector3(sx, 6.28, -6.5), 0.0, false)
	_b.add_light(Vector3(0.0, 6.05, -6.7), Color(1.0, 0.74, 0.44), 1.25, 10.0, root, false)


# ============================================================================
#  Detalls de la nau: fanals, extintor, cons, runa i rellotge
# ============================================================================

func _build_hall_details(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "Nau"
	parent.add_child(root)
	# Sis fanals industrials penjats de les corretges de la coberta.
	var lamp_positions := [
		Vector3(-8.0, 0.0, -4.0), Vector3(0.0, 0.0, -4.0), Vector3(8.0, 0.0, -4.0),
		Vector3(-8.0, 0.0, 4.0), Vector3(0.0, 0.0, 4.0), Vector3(8.0, 0.0, 4.0),
	]
	for lp in lamp_positions:
		var p: Vector3 = lp
		_hero(root, "hanging_lamp", Vector3(p.x, FLOOR_H - 0.36, p.z), 0.0, false)
		_b.add_light(Vector3(p.x, 6.85, p.z), Color(1.0, 0.72, 0.42), 2.2, 15.0, root, true)
	# Dos llums lineals i un punt de llum neutre a la sala tècnica.
	for x in [6.6, 11.4]:
		_hero(root, "linear_light", Vector3(float(x), 3.60, -7.2), 0.0, false)
	_b.add_light(Vector3(9.0, 3.2, -7.0), Color(0.72, 0.82, 0.82), 1.35, 9.5, root, false)
	# Extintor, mànega d'incendi i escombraries.
	_b.mesh_cylinder(0.14, 0.62, Vector3(X_HALF - 0.55, 0.31, Z_HALF - 0.65),
		_b.mat("red"), Vector3.ZERO, root)
	_b.mesh_box(Vector3(0.36, 0.28, 0.10), Vector3(X_HALF - 0.55, 0.72, Z_HALF - 0.65),
		_b.mat("dark"), Vector3.ZERO, root)
	_b.mesh_cylinder(0.30, 0.10, Vector3(X_HALF - 0.35, 1.25, 7.8),
		_b.mat("red"), Vector3(PI * 0.5, 0.0, 0.0), root)
	MANSION.spawn_hospital(root, "bin", Vector3(-14.0, 0.0, 9.1), 0.0, 0.80, true)
	# Cons de seguretat.
	for pos in [Vector3(-2.3, 0.0, -6.3), Vector3(2.4, 0.0, -6.4)]:
		_b.mesh_cylinder(0.10, 0.08, Vector3(pos.x, 0.04, pos.z), _b.mat("dark"), Vector3.ZERO, root)
		_b.mesh_cylinder(0.035, 0.48, Vector3(pos.x, 0.30, pos.z), _b.mat("hazard"), Vector3.ZERO, root)
	# Runa de racó, petita i enganxada a la cantonada per no entrar dins dels
	# assets dels temes (piles, telers o barrils).
	_b.rubble(Vector3(-12.75, 0.0, 8.8), 0.35, 8, root)
	_b.rubble(Vector3(13.0, 0.0, -2.0), 0.5, 6, root)
	# Rellotge industrial de la nau reutilitzat de l'Ajuntament.
	MANSION.spawn_ajuntament(root, "clock", Vector3(-X_HALF + WALL_T * 0.5 - 0.01, 5.6, 3.0), 90.0, 1.0, false)

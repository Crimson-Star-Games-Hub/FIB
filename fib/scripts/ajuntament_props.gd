class_name AjuntamentProps
extends RefCounted
## Mobiliari i equipament de l'Ajuntament de El Raso amb el kit Brutalista de
## Blender (`MansionAssets.spawn_ajuntament`), repartit per les quatre plantes
## respectant les posicions dels NPCs i les circulacions de l'edifici.

const ASSETS := preload("res://scripts/mansion_assets.gd")
const FLAG_SCRIPT := preload("res://scripts/town_hall_flag.gd")

## Separació entre la cara superior de les rajoles de terratzo
## (`AjuntamentShell.FLOOR_TILE_TOP`) i la base de les catifes, perquè la catifa
## i els seus motius quedin sencers per sobre del terra sense cares coplanars
## ni z-fighting.
const RUG_FLOOR_CLEARANCE := 0.004

var _world: Node3D
var _shell: AjuntamentShell


func _init(world: Node3D, shell: AjuntamentShell) -> void:
	_world = world
	_shell = shell


func _group(node_name: String) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	_world.add_child(node)
	return node


func _hero(asset: String, pos: Vector3, yaw_deg: float = 0.0, collide: bool = false) -> Node3D:
	return ASSETS.spawn_ajuntament(_world, asset, pos, yaw_deg, 1.0, collide)


func _rug(pos: Vector3, w: float, d: float, yaw_deg: float = 0.0) -> void:
	# La catifa es recolza clarament per sobre les rajoles de terratzo (que
	# arriben fins a y + FLOOR_TILE_TOP) perquè no quedi enterrada ni parpellegi.
	var rug := _hero("rug", pos + Vector3(0.0, AjuntamentShell.FLOOR_TILE_TOP + RUG_FLOOR_CLEARANCE, 0.0), yaw_deg)
	if rug != null:
		rug.scale = Vector3(w / 8.0, 1.0, d / 4.2)


## Tauler petit, on el gran trepitjaria una pilastra.
func _board(pos: Vector3, yaw_deg: float, factor: float) -> void:
	var board := _hero("notice_board", pos, yaw_deg)
	if board != null:
		board.scale = Vector3(factor, factor, 1.0)


## `id` és el fitxer de `terminals/` amb el que hi ha escrit.
func _computer(pos: Vector3, yaw_deg: float, id: StringName) -> void:
	_hero("computer", pos, yaw_deg, false)
	ComputerTerminal.attach(_world, id, pos, yaw_deg)


## Banderer institucional amb la tela esquinçada caiguda fins al terra i mig
## enrotllada al voltant del pal. El script s'adjunta a l'embolcall perquè
## `StaticBatcher` no fusioni la malla i el vèrtex shader (només a les
## superfícies de tela) es mantingui actiu.
func _flag(pos: Vector3, yaw_deg: float) -> Node3D:
	var flag := _hero("flag", pos, yaw_deg)
	if flag != null:
		flag.set_script(FLAG_SCRIPT)
		flag.call("apply_interior_sway")
	return flag


# ============================================================================
#  Totes les plantes
# ============================================================================

func build_floor_contents() -> void:
	var contents := _group("Mobiliari")
	for f in range(AjuntamentShell.FLOORS):
		var floor_node := Node3D.new()
		floor_node.name = "Planta%d" % f
		contents.add_child(floor_node)
		var y := float(f) * AjuntamentShell.FLOOR_H
		match f:
			0:
				_build_ground_floor(y, floor_node)
			1:
				_build_first_floor(y, floor_node)
			2:
				_build_second_floor(y, floor_node)
			_:
				_build_top_floor(y, floor_node)
		_build_gallery(y, floor_node)


# ============================================================================
#  Planta baixa
# ============================================================================

func _build_ground_floor(y: float, parent: Node3D) -> void:
	# --- Vestíbul (ala sud) ------------------------------------------------
	_rug(Vector3(0.0, y, 6.4), 8.0, 4.2)
	_hero("notice_board", Vector3(5.0, y + 1.7, 4.13), 0.0)
	_hero("bench", Vector3(-5.8, y, 6.6), 90.0, true)
	_hero("bench", Vector3(5.8, y, 6.6), -90.0, true)
	_hero("planter", Vector3(-8.7, y, 8.35), 0.0, true)
	_hero("planter", Vector3(8.7, y, 8.35), 0.0, true)
	_hero("portrait", Vector3(-8.75, y + 2.25, 8.99), 180.0)
	_hero("portrait_b", Vector3(8.75, y + 2.25, 8.99), 180.0)
	_hero("bin", Vector3(-2.0, y, 8.55), 0.0, true)

	# --- Hall central (sota l'atri) ----------------------------------------
	_rug(Vector3(0.0, y, 1.3), 4.4, 4.0)
	_hero("reception", Vector3(0.0, y, -1.15), 0.0, true)
	_hero("bench", Vector3(-2.25, y, 1.6), 90.0, true)
	_hero("bench", Vector3(2.25, y, 1.6), -90.0, true)
	_hero("planter", Vector3(-2.25, y, -3.35), 0.0, true)
	_hero("planter", Vector3(2.25, y, -3.35), 0.0, true)
	_board(Vector3(2.86, y + 1.7, -2.72), -90.0, 0.80)
	_hero("portrait", Vector3(2.86, y + 2.05, 2.35), -90.0)
	_hero("clock", Vector3(2.25, y + 2.55, -3.865), 0.0)

	# --- Oficina de registre (ala est) -------------------------------------
	_hero("registry", Vector3(8.35, y, -0.2), -90.0, true)
	_hero("chair", Vector3(9.12, y, -1.35), -90.0, true)
	_hero("chair", Vector3(9.12, y, 0.95), -90.0, true)
	_hero("bookshelf", Vector3(4.55, y, -3.635), 0.0, true)
	_hero("bench", Vector3(4.6, y, 3.55), 180.0, true)
	_hero("file_cabinet", Vector3(7.4, y, 3.555), 180.0, true)
	_hero("file_cabinet", Vector3(8.1, y, 3.555), 180.0, true)
	_hero("file_cabinet", Vector3(8.8, y, 3.555), 180.0, true)
	_hero("map_board", Vector3(4.55, y + 2.35, -3.865), 0.0)
	_hero("portrait_b", Vector3(7.1, y + 2.35, 3.865), 180.0)
	_hero("clock", Vector3(9.0, y + 2.50, -3.865), 0.0)
	_hero("planter", Vector3(8.65, y, -3.38), 0.0, true)

	# --- Sala de plens (ala nord) ------------------------------------------
	_hero("emblem", Vector3(0.0, y + 2.25, -8.99), 0.0)
	_hero("podium", Vector3(0.0, y, -8.35), 0.0, true)
	for mx in [-4.3125, -1.4375, 1.4375, 4.3125]:
		_hero("plenum_table", Vector3(mx, y, -6.4), 0.0, true)
	var seat_xs := [-4.14, -2.07, 0.0, 2.07, 4.14]
	for sx in seat_xs:
		if absf(sx) > 0.01:
			_hero("chair", Vector3(sx, y, -7.57), 0.0, true)
		_hero("chair", Vector3(sx, y, -5.23), 180.0, true)
	_flag(Vector3(-7.7, y, -7.75), 0.0)
	_flag(Vector3(7.7, y, -7.75), 180.0)
	_hero("bench", Vector3(-9.0, y, -6.0), 90.0, true)
	_hero("bench", Vector3(9.0, y, -6.0), -90.0, true)
	_hero("planter", Vector3(-9.35, y, -8.4), 0.0, true)
	_hero("planter", Vector3(9.35, y, -8.4), 0.0, true)


# ============================================================================
#  Primera planta
# ============================================================================

func _build_first_floor(y: float, parent: Node3D) -> void:
	# --- Secretaria (ala nord) ---------------------------------------------
	_rug(Vector3(0.0, y, -6.3), 6.0, 3.4)
	var secretaries := [-6.5, -3.6, 3.6, 6.5]
	for i in secretaries.size():
		var dx: float = secretaries[i]
		_hero("desk", Vector3(dx, y, -6.55), 0.0, true)
		_hero("chair", Vector3(dx, y, -7.33), 0.0, true)
		_computer(Vector3(dx + 0.35, y + 0.778, -6.55), 180.0, "ajuntament_secretaria_%d" % (i + 1))
	_hero("bookshelf", Vector3(-1.2, y, -4.365), 180.0, true)
	_hero("bookshelf", Vector3(1.25, y, -4.365), 180.0, true)
	_board(Vector3(4.02, y + 1.72, -4.13), 180.0, 0.62)
	_hero("file_cabinet", Vector3(-9.25, y, -8.68), 0.0, true)
	_hero("file_cabinet", Vector3(9.25, y, -8.68), 0.0, true)
	_hero("clock", Vector3(0.0, y + 2.75, -8.99), 0.0)
	_hero("planter", Vector3(9.30, y, -4.72), 0.0, true)

	# --- Sala de reunions (ala sud) ----------------------------------------
	for mx in [-2.875, 0.0, 2.875]:
		_hero("plenum_table", Vector3(mx, y, 6.55), 0.0, true)
	for sx in [-3.105, -1.035, 1.035, 3.105]:
		_hero("chair", Vector3(sx, y, 5.38), 0.0, true)
		_hero("chair", Vector3(sx, y, 7.72), 180.0, true)
	_hero("sideboard", Vector3(-8.4, y, 6.55), 90.0, true)
	_hero("notice_board", Vector3(0.0, y + 1.75, 8.99), 180.0)
	_hero("clock", Vector3(-1.95, y + 2.55, 8.99), 180.0)
	_hero("planter", Vector3(-8.65, y, 8.35), 0.0, true)
	_hero("planter", Vector3(8.65, y, 8.35), 0.0, true)

	# --- Despatx de regidors (ala est) -------------------------------------
	var councillors := [-1.6, 1.6]
	for i in councillors.size():
		var dz: float = councillors[i]
		_hero("desk", Vector3(7.3, y, dz), 0.0, true)
		_hero("chair", Vector3(7.3, y, dz - 1.0), 0.0, true)
		_computer(Vector3(7.65, y + 0.778, dz - 0.15), 180.0, "ajuntament_regidors_%d" % (i + 1))
	_hero("bookshelf", Vector3(3.365, y, -1.25), 90.0, true)
	_hero("bookshelf", Vector3(3.365, y, 1.35), 90.0, true)
	_hero("file_cabinet", Vector3(3.75, y, -3.555), 0.0, true)
	_hero("map_board", Vector3(9.99, y + 1.95, 0.0), -90.0)
	_hero("planter", Vector3(3.75, y, 3.35), 0.0, true)


# ============================================================================
#  Segona planta
# ============================================================================

func _build_second_floor(y: float, parent: Node3D) -> void:
	# --- Biblioteca municipal (ala nord) -----------------------------------
	_rug(Vector3(0.0, y, -6.4), 6.0, 3.0)
	for mx in [-1.25, 1.25]:
		_hero("library_table", Vector3(mx, y, -6.5), 0.0, true)
	for sx in [-1.8, 0.0, 1.8]:
		_hero("chair", Vector3(sx, y, -7.515), 0.0, true)
		_hero("chair", Vector3(sx, y, -5.485), 180.0, true)
	_hero("bookshelf", Vector3(-1.2, y, -4.365), 180.0, true)
	_hero("bookshelf", Vector3(1.25, y, -4.365), 180.0, true)
	_hero("bookshelf", Vector3(3.72, y, -4.365), 180.0, true)
	_hero("bookshelf", Vector3(8.5, y, -4.365), 180.0, true)
	_hero("bookshelf", Vector3(-8.6, y, -6.6), 90.0, true)
	_hero("bookshelf", Vector3(8.6, y, -6.6), -90.0, true)
	_hero("clock", Vector3(0.0, y + 2.65, -8.99), 0.0)
	_hero("planter", Vector3(-9.35, y, -8.4), 0.0, true)
	_hero("planter", Vector3(9.35, y, -8.4), 0.0, true)

	# --- Sala d'exposicions (ala sud) --------------------------------------
	for dx in [-5.2, 0.0, 5.2]:
		_hero("display_case", Vector3(dx, y, 6.4), 0.0, true)
	for sx in [-1.6, 0.0, 1.6]:
		_hero("portrait", Vector3(sx, y + 2.1, 8.99), 180.0)
	_hero("bench", Vector3(-2.2, y, 4.46), 0.0, true)
	_hero("bench", Vector3(2.2, y, 4.46), 0.0, true)
	_hero("planter", Vector3(-9.0, y, 8.35), 0.0, true)
	_hero("planter", Vector3(9.0, y, 8.35), 0.0, true)

	# --- Oficina d'urbanisme (ala est) -------------------------------------
	_hero("drafting_table", Vector3(7.9, y, -1.9), -90.0, true)
	_hero("drafting_table", Vector3(7.9, y, 1.7), -90.0, true)
	_hero("chair", Vector3(6.55, y, -1.6), 90.0, true)
	_hero("chair", Vector3(6.55, y, 1.8), 90.0, true)
	_hero("bookshelf", Vector3(3.365, y, -2.4), 90.0, true)
	_hero("file_cabinet", Vector3(4.1, y, 3.555), 180.0, true)
	_hero("map_board", Vector3(9.99, y + 1.95, 0.0), -90.0)
	_hero("planter", Vector3(4.35, y, -3.35), 0.0, true)


# ============================================================================
#  Tercera planta (la de dalt de tot)
# ============================================================================

func _build_top_floor(y: float, parent: Node3D) -> void:
	# --- Despatx de l'Alcalde (ala nord) -----------------------------------
	_rug(Vector3(2.0, y, -6.5), 8.0, 4.2)
	_hero("mayor_desk", Vector3(2.0, y, -7.42), 0.0, true)
	_hero("chair", Vector3(1.0, y, -6.25), 180.0, true)
	_hero("chair", Vector3(3.0, y, -6.25), 180.0, true)
	_computer(Vector3(1.75, y + 0.94, -7.55), 180.0, &"ajuntament_alcalde")
	_hero("desk_lamp", Vector3(2.45, y + 0.835, -7.80), 180.0)
	_flag(Vector3(-4.2, y, -7.75), 0.0)
	_flag(Vector3(6.2, y, -7.75), 180.0)
	_hero("portrait", Vector3(0.0, y + 2.2, -8.99), 0.0)
	_hero("clock", Vector3(-5.25, y + 2.65, -8.99), 0.0)
	_hero("safe", Vector3(-9.25, y, -8.45), 0.0, true)
	_hero("file_cabinet", Vector3(8.0, y, -4.44), 180.0, true)
	_hero("bookshelf", Vector3(-3.6, y, -4.365), 180.0, true)
	_hero("bookshelf", Vector3(3.7, y, -4.365), 180.0, true)
	_hero("sofa", Vector3(8.85, y, -6.05), -90.0, true)
	_hero("coffee_table", Vector3(7.35, y, -6.05), 90.0, true)
	_hero("floor_lamp", Vector3(9.3, y, -8.45), 0.0, false)
	_hero("planter", Vector3(-1.85, y, -8.4), 0.0, true)

	# --- Antesala de l'Alcalde (ala est) -----------------------------------
	_hero("desk", Vector3(8.0, y, 2.2), 180.0, true)
	_hero("mayor_chair", Vector3(8.0, y, 3.15), 180.0, true)
	_computer(Vector3(7.9, y + 0.778, 2.05), 0.0, &"ajuntament_antesala")
	_hero("sofa", Vector3(3.8, y, -1.6), 90.0, true)
	_hero("coffee_table", Vector3(5.45, y, -1.6), 90.0, true)
	_hero("portrait_b", Vector3(9.99, y + 2.1, 0.0), -90.0)
	_hero("clock", Vector3(3.14, y + 2.55, -1.6), 90.0)
	_hero("planter", Vector3(3.75, y, 3.35), 0.0, true)

	# --- Sala de descans (ala sud) -----------------------------------------
	_hero("sofa", Vector3(-2.4, y, 6.8), 90.0, true)
	_hero("sofa", Vector3(2.4, y, 6.8), -90.0, true)
	_hero("coffee_table", Vector3(0.0, y, 6.8), 0.0, true)
	_hero("sideboard", Vector3(0.0, y, 8.665), 180.0, true)
	_hero("desk_lamp", Vector3(0.15, y + 0.91, 8.66), 180.0)
	_hero("clock", Vector3(-9.99, y + 2.65, 4.8), 90.0)
	_hero("planter", Vector3(-8.65, y, 8.35), 0.0, true)
	_hero("planter", Vector3(8.65, y, 8.35), 0.0, true)
	_hero("bin", Vector3(1.9, y, 8.5), 0.0, true)


# ============================================================================
#  Galeria oest (plantes 1, 2 i 3)
# ============================================================================

func _build_gallery(y: float, parent: Node3D) -> void:
	if y <= 0.01:
		return
	_hero("bench", Vector3(-3.42, y, 1.9), -90.0, true)
	_hero("planter", Vector3(-3.62, y, -1.5), 0.0, true)

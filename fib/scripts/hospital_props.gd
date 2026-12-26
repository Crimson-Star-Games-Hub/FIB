class_name HospitalProps
extends RefCounted
## Mobiliari i equipament de l'Hospital Central amb el kit Brutalista de
## Blender (`MansionAssets.spawn_hospital`) i peces funcionals senzilles.

const MISSION_ASSETS := preload("res://scripts/mansion_assets.gd")
const LIGHT_PROJECTOR := preload("res://scripts/light_projector_library.gd")

var _world: Node3D
var _shell: HospitalShell
var _rng := RandomNumberGenerator.new()


func _init(world: Node3D, shell: HospitalShell) -> void:
	_world = world
	_shell = shell
	_rng.seed = 20261218


func _hero(asset: String, pos: Vector3, yaw_deg := 0.0, collide := false) -> Node3D:
	return MISSION_ASSETS.spawn_hospital(_world, asset, pos, yaw_deg, 1.0, collide)


func _group(node_name: String) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	_world.add_child(node)
	return node


# ============================================================================
#  Sala de recuperació (ala oest)
# ============================================================================

func build_recovery_ward() -> void:
	var ward := _group("Sala de recuperacio")
	# Tres llits a la sala principal amb tauletes, sueros i cortines.
	for i in range(3):
		var z := -2.0 + float(i) * 6.0
		_hero("bed", Vector3(-29.0, 0.0, z), 0.0, true)
		_hero("cabinet", Vector3(-27.45, 0.0, z - 0.72), 90.0, true)
		_hero("iv", Vector3(-27.25, 0.0, z + 0.72), 0.0, false)
		# L'oxigen va a un costat del panell de gasos, sense trepitjar-lo.
		var oxygen_z := z - 0.6 if i == 0 else z + 1.5
		wall_oxygen(Vector3(-31.74, 1.35, oxygen_z), PI * 0.5)
	for z in [1.0, 7.0]:
		curtain_bay(-28.8, z, 5.4)
	# Sala sud: tres llits més.
	for i in range(3):
		var z := 16.0 + float(i) * 4.2
		_hero("bed", Vector3(-13.0, 0.0, z), 180.0, true)
		_hero("cabinet", Vector3(-14.45, 0.0, z + 0.65), 90.0, true)
	for z in [18.1, 22.3]:
		curtain_bay(-13.0, z, 4.8)
	# Llit del jugador (despertar) i tauleta al costat.
	_hero("bed", Vector3(-21.0, 0.0, 7.5), 0.0, true)
	_hero("cabinet", Vector3(-22.55, 0.0, 8.45), 0.0, true)
	_hero("cabinet", Vector3(-19.2, 0.0, 10.6), 180.0, true)
	# Monitor de constants, carro de medicació, cadira de rodes i oxigen.
	_hero("monitor", Vector3(-17.8, 0.0, 9.6), -28.0, false)
	_hero("med_cart", Vector3(-23.5, 0.0, 2.0), 0.0, true)
	_hero("wheelchair", Vector3(-18.2, 0.0, 11.8), 90.0, true)
	_hero("oxygen", Vector3(-30.75, 0.0, -4.2), 20.0, false)
	_hero("oxygen", Vector3(-30.2, 0.0, -4.5), -15.0, false)
	# Post de control d'infermeria i radiador.
	nurse_station(Vector3(-21.0, 0.0, 12.0), PI)
	radiator(Vector3(-31.74, 0.55, 4.0), PI * 0.5, 3.0)
	_hero("office_chair", Vector3(-21.0, 0.0, 10.75), 0.0, true)
	# Faristol de cures amb safata i papers.
	_hero("cabinet", Vector3(-24.2, 0.0, 8.6), 90.0, true)
	# Segona passada: panells de gasos, desfibril·lador, taquilles, mampara i oxigen
	_hero("gas_panel", Vector3(-31.78, 1.62, 4.0), 90.0)
	_hero("gas_panel", Vector3(-31.78, 1.62, 10.0), 90.0)
	_hero("defib_cart", Vector3(-17.9, 0.0, 13.0), 195.0, true)
	# Taquilles fora del pas de la porta a la consulta externa (buit z 18..22
	# de la paret z = 14), enganxades al tram de paret lliure a l'oest.
	_hero("locker", Vector3(-30.30, 0.0, 13.50), 180.0, true)
	_hero("locker", Vector3(-29.35, 0.0, 13.50), 180.0, true)
	_hero("oxygen", Vector3(-29.2, 0.0, -4.65), -10.0, false)
	_hero("privacy_screen", Vector3(-22.5, 0.0, 24.5), 70.0, true)
	_hero("caution_sign", Vector3(-23.6, 0.0, 15.0), 30.0)
	ward.name = "Sala de recuperacio"


func curtain_bay(cx: float, cz: float, width: float) -> void:
	var height := 3.6
	for sx in [-width * 0.5 + 0.22, width * 0.5 - 0.22]:
		_shell.mesh_box(Vector3(0.05, (HospitalShell.WALL_HEIGHT - 0.4 - height), 0.05),
			Vector3(cx + sx, (HospitalShell.WALL_HEIGHT - 0.4 + height) * 0.5, cz), _shell._steel_dark_mat)
	_shell.mesh_box(Vector3(width, 0.06, 0.06), Vector3(cx, height, cz), _shell._metal_mat)
	var panels := 4
	var panel_w := (width - 0.24) / float(panels)
	var panel_h := height - 0.02
	for i in range(panels):
		var px := cx - width * 0.5 + 0.12 + panel_w * (float(i) + 0.5)
		var pz := cz + (0.035 if i % 2 == 0 else -0.035)
		_shell.mesh_box(Vector3(panel_w - 0.03, panel_h, 0.03), Vector3(px, panel_h * 0.5, pz), _shell._curtain_mat)


func wall_oxygen(pos: Vector3, yaw: float) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	_world.add_child(root)
	_shell.mesh_box(Vector3(0.48, 0.34, 0.10), Vector3(0, 0, 0.05), _shell._white_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(0.50, 0.04, 0.12), Vector3(0, 0.18, 0.066), _shell._steel_dark_mat, Vector3.ZERO, root)
	for sx in [-0.12, 0.08]:
		_shell.mesh_cylinder(0.035, 0.12, Vector3(sx, 0.02, 0.13), _shell._metal_mat, Vector3(PI * 0.5, 0, 0), root)
		_shell.mesh_box(Vector3(0.05, 0.05, 0.04), Vector3(sx, 0.12, 0.13), _shell._green_paint_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(0.30, 0.03, 0.02), Vector3(0, -0.11, 0.11), _shell._red_paint_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(0.06, 0.20, 0.03), Vector3(0.20, -0.06, 0.12), _shell._green_paint_mat, Vector3.ZERO, root)


func nurse_station(pos: Vector3, yaw: float) -> void:
	var station := Node3D.new()
	station.name = "PostInfermeria"
	station.position = pos
	station.rotation.y = yaw
	_world.add_child(station)
	_shell.mesh_box(Vector3(2.80, 0.07, 0.90), Vector3(0, 1.0, 0), _shell._plywood_mat, Vector3.ZERO, station)
	_shell.mesh_box(Vector3(2.86, 0.035, 0.94), Vector3(0, 0.955, 0), _shell._steel_dark_mat, Vector3.ZERO, station)
	for sx in [-1.25, 1.25]:
		for sz in [-0.35, 0.35]:
			_shell.mesh_box(Vector3(0.06, 0.96, 0.06), Vector3(sx, 0.48, sz), _shell._metal_mat, Vector3.ZERO, station)
	_shell.mesh_box(Vector3(2.62, 0.72, 0.04), Vector3(0, 0.56, 0.38), _shell._paint_green_mat, Vector3.ZERO, station)
	_shell.mesh_box(Vector3(2.64, 0.05, 0.05), Vector3(0, 0.94, 0.39), _shell._steel_dark_mat, Vector3.ZERO, station)
	# Monitor orientat al personal, teclat i papers
	_shell.mesh_box(Vector3(0.52, 0.36, 0.14), Vector3(-0.7, 1.24, 0.10), _shell._steel_dark_mat, Vector3.ZERO, station)
	_shell.mesh_box(Vector3(0.42, 0.26, 0.02), Vector3(-0.7, 1.24, 0.025), _shell._screen_mat, Vector3.ZERO, station)
	_shell.mesh_box(Vector3(0.15, 0.04, 0.12), Vector3(-0.7, 1.05, 0.10), _shell._dark_mat, Vector3.ZERO, station)
	_shell.mesh_box(Vector3(0.42, 0.025, 0.15), Vector3(-0.65, 1.05, -0.20), _shell._dark_mat, Vector3.ZERO, station)
	_shell.mesh_box(Vector3(0.25, 0.02, 0.33), Vector3(0.45, 1.045, -0.05), _shell._paper_mat, Vector3(0, 0.25, 0), station)
	_shell.mesh_box(Vector3(0.28, 0.07, 0.20), Vector3(0.95, 1.07, 0.15), _shell._dark_mat, Vector3.ZERO, station)
	_shell.mesh_box(Vector3(0.32, 0.19, 0.11), Vector3(0.95, 1.18, 0.15), _shell._dark_mat, Vector3.ZERO, station)
	PropCollision.add_box(station, Vector3(2.86, 1.0, 0.94), Vector3(0, 0.5, 0))


# ============================================================================
#  Recepció i sala d'espera (ala est)
# ============================================================================

func build_reception() -> void:
	var reception := _group("Recepcio")
	# Taulell monolític de formigó i laminat amb mampara de vidre brut.
	_hero("reception", Vector3(17.3, 0.0, 10.2), 0.0, true)
	_hero("office_chair", Vector3(16.6, 0.0, 8.9), 0.0, true)
	_hero("office_chair", Vector3(18.8, 0.0, 9.0), 0.0, true)
	_hero("file_cabinet", Vector3(21.0, 0.0, 13.42), 180.0, true)
	_hero("file_cabinet", Vector3(21.75, 0.0, 13.42), 180.0, true)
	# Sala d'espera: bancs de fibra de vidre mirant al televisor.
	_hero("bench", Vector3(12.3, 0.0, 19.2), 0.0, true)
	_hero("bench", Vector3(14.78, 0.0, 19.2), 0.0, true)
	_hero("bench", Vector3(12.3, 0.0, 23.3), 0.0, true)
	_hero("bench", Vector3(14.78, 0.0, 23.3), 0.0, true)
	wall_tv(Vector3(13.2, 2.75, 27.78))
	_hero("vending", Vector3(19.30, 0.0, 26.35), -90.0, true)
	water_dispenser(Vector3(10.0, 0.0, 27.42), PI)
	_hero("wheelchair", Vector3(15.8, 0.0, 16.65), 0.0, true)
	bin(Vector3(20.5, 0.0, 16.5))
	directory_board(Vector3(31.76, 2.0, 5.0), -PI * 0.5)
	# Tauler d'informació d'urgències al tram lliure del mur est, separat de
	# les finestres de cinta (z = -2 i z = 24) i del directori.
	_shell.mesh_box(Vector3(2.2, 0.9, 0.08), Vector3(31.74, 3.6, 9.0), _shell._steel_dark_mat, Vector3(0, -PI * 0.5, 0), reception)
	_shell.mesh_box(Vector3(1.95, 0.65, 0.02), Vector3(31.68, 3.6, 9.0), _shell._dark_mat, Vector3(0, -PI * 0.5, 0), reception)
	_shell.mesh_box(Vector3(1.70, 0.12, 0.02), Vector3(31.66, 3.72, 9.0), _shell._red_paint_mat, Vector3(0, -PI * 0.5, 0), reception)
	_shell.mesh_box(Vector3(1.40, 0.07, 0.02), Vector3(31.66, 3.45, 9.0), _shell._paper_mat, Vector3(0, -PI * 0.5, 0), reception)
	# Papers a terra
	for i in range(12):
		var x := 10.5 + float((i * 5) % 18)
		var z := 15.0 + float((i * 7) % 11)
		_shell.mesh_box(Vector3(0.25, 0.012, 0.35), Vector3(x, 0.052, z), _shell._paper_mat,
			Vector3(0, float(i) * 0.7, 0), reception)


func wall_tv(pos: Vector3) -> void:
	# Televisor de tub penjat a la paret sud, mirant cap al nord (interior).
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = PI
	_world.add_child(root)
	_shell.mesh_box(Vector3(1.90, 1.15, 0.12), Vector3(0, 0, 0.06), _shell._steel_dark_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(1.68, 0.94, 0.02), Vector3(0, 0, 0.13), _shell._screen_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(0.55, 0.10, 0.18), Vector3(0, -0.32, 0.18), _shell._dark_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(0.45, 0.35, 0.06), Vector3(-0.55, 0.05, 0.04), _shell._metal_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(0.45, 0.35, 0.06), Vector3(0.55, 0.05, 0.04), _shell._metal_mat, Vector3.ZERO, root)


func water_dispenser(pos: Vector3, yaw: float) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	_world.add_child(root)
	_shell.mesh_box(Vector3(0.55, 0.95, 0.50), Vector3(0, 0.48, 0), _shell._white_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(0.60, 0.062, 0.56), Vector3(0, 0.037, 0), _shell._steel_dark_mat, Vector3.ZERO, root)
	_shell.mesh_cylinder(0.17, 0.36, Vector3(0, 1.15, 0.02), _shell._glass_mat, Vector3.ZERO, root)
	_shell.mesh_cylinder(0.07, 0.06, Vector3(0, 1.35, 0.02), _shell._steel_dark_mat, Vector3.ZERO, root)
	for sx in [-0.11, 0.11]:
		_shell.mesh_box(Vector3(0.06, 0.10, 0.12), Vector3(sx, 0.78, 0.30), _shell._red_paint_mat if sx < 0 else _shell._green_paint_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(0.40, 0.16, 0.05), Vector3(0, 0.42, 0.28), _shell._dark_mat, Vector3.ZERO, root)
	PropCollision.add_box(root, Vector3(0.6, 1.3, 0.55), Vector3(0, 0.65, 0))


func bin(pos: Vector3) -> void:
	# Paperera metàl·lica sanitària feta a Blender (BH_WasteBin).
	_hero("bin", pos, 0.0, true)


func directory_board(pos: Vector3, yaw: float) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	_world.add_child(root)
	_shell.mesh_box(Vector3(2.60, 1.70, 0.07), Vector3(0, 0, 0.035), _shell._steel_dark_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(2.36, 1.46, 0.02), Vector3(0, 0, 0.08), _shell._paper_mat, Vector3.ZERO, root)
	for i in range(5):
		_shell.mesh_box(Vector3(1.80, 0.025, 0.012), Vector3(-0.12, 0.50 - float(i) * 0.26, 0.098), _shell._dark_mat, Vector3.ZERO, root)
		_shell.mesh_box(Vector3(0.34, 0.12, 0.012), Vector3(0.76, 0.50 - float(i) * 0.26, 0.102), _shell._green_paint_mat, Vector3.ZERO, root)


# ============================================================================
#  Quiròfan (ala est, nord)
# ============================================================================

func build_operating_room() -> void:
	var theatre := _group("Quirofan")
	_hero("op_table", Vector3(20.0, 0.0, -16.0), 0.0, true)
	# Focus quirúrgic penjat del sostre amb spotlight real.
	var lamp := _hero("surgery_lamp", Vector3(20.0, 6.78, -16.0), 0.0, false)
	if lamp != null:
		var spot := SpotLight3D.new()
		spot.position = Vector3(0.0, -2.86, 0.0)
		spot.rotation = Vector3(deg_to_rad(-90.0), 0.0, 0.0)
		spot.light_color = Color(0.82, 0.94, 1.0)
		spot.light_energy = 5.2
		spot.spot_range = 10.0
		spot.spot_angle = 34.0
		spot.shadow_enabled = true
		LIGHT_PROJECTOR.apply(spot, &"surgical")
		lamp.add_child(spot)
	_hero("anesthesia", Vector3(16.5, 0.0, -17.6), 90.0, true)
	_hero("monitor", Vector3(23.5, 0.0, -17.0), -90.0, false)
	_hero("inst_cabinet", Vector3(31.35, 0.0, -24.0), -90.0, true)
	_hero("inst_cabinet", Vector3(31.35, 0.0, -20.2), -90.0, true)
	_hero("med_cart", Vector3(23.0, 0.0, -21.0), 0.0, true)
	_hero("scrub_sink", Vector3(12.0, 0.0, -6.52), 180.0, true)
	_hero("iv", Vector3(17.0, 0.0, -14.0), 0.0, false)
	bin(Vector3(24.0, 0.0, -24.5))
	_hero("oxygen", Vector3(29.9, 0.0, -27.2), 0.0, false)
	_hero("oxygen", Vector3(29.3, 0.0, -27.35), 0.0, false)
	_hero("oxygen", Vector3(29.6, 0.0, -26.3), 15.0, false)
	stool(Vector3(20.9, 0.0, -14.3))
	_hero("cleaning_cart", Vector3(25.8, 0.0, -25.0), -25.0, true)
	# Caixes de material quirúrgic
	_hero("crate", Vector3(28.0, 0.0, -25.6), 12.0, true)
	_hero("crate", Vector3(15.3, 0.0, -24.8), 18.0, true)
	_hero("crate", Vector3(14.35, 0.0, -26.1), -14.0, true)
	# Segona passada: carros d'instrumental, desfibril·lador, aspiració, mampara,
	# taquilles, panell de gasos, palets i bidons
	_hero("gas_panel", Vector3(20.0, 1.62, -27.78), 0.0)
	_hero("instrument_trolley", Vector3(21.75, 0.0, -16.15), 15.0, true)
	_hero("defib_cart", Vector3(22.4, 0.0, -14.2), -30.0, true)
	_hero("suction", Vector3(18.8, 0.0, -18.4), 20.0, true)
	_hero("privacy_screen", Vector3(21.9, 0.0, -8.6), 80.0, true)
	_hero("locker", Vector3(8.49, 0.0, -26.65), 90.0, true)
	_hero("locker", Vector3(8.49, 0.0, -25.65), 90.0, true)
	_hero("locker", Vector3(8.49, 0.0, -24.65), 90.0, true)
	_hero("locker", Vector3(8.49, 0.0, -13.6), 90.0, true)
	_hero("locker", Vector3(8.49, 0.0, -12.6), 90.0, true)
	_hero("drum", Vector3(30.55, 0.0, -17.9), 15.0, true)
	_hero("drum", Vector3(30.55, 0.0, -17.2), 80.0, true)
	_hero("pallet", Vector3(28.0, 0.0, -22.6), 8.0, true)
	_hero("pallet", Vector3(29.0, 0.0, -9.2), -6.0, true)
	_hero("caution_sign", Vector3(24.2, 0.0, -10.2), -25.0)
	# Visualitzador de raigs X encastat a la paret est, entre la finestra i el rètol.
	_shell.mesh_box(Vector3(1.40, 1.10, 0.06), Vector3(31.74, 2.8, -8.0), _shell._steel_dark_mat, Vector3(0, -PI * 0.5, 0))
	_shell.mesh_box(Vector3(1.16, 0.88, 0.02), Vector3(31.68, 2.8, -8.0), _shell._screen_mat, Vector3(0, -PI * 0.5, 0))
	_shell.mesh_box(Vector3(0.70, 0.06, 0.02), Vector3(31.66, 2.55, -8.0), _shell._dark_mat, Vector3(0, -PI * 0.5, 0))
	# Bossa d'IV i papers
	_shell.mesh_box(Vector3(0.22, 0.30, 0.05), Vector3(17.2, 1.42, -14.0), _shell._glass_mat)


func stool(pos: Vector3) -> void:
	var root := Node3D.new()
	root.position = pos
	_world.add_child(root)
	_shell.mesh_cylinder(0.24, 0.07, Vector3(0, 0.56, 0), _shell._green_paint_mat, Vector3.ZERO, root)
	_shell.mesh_cylinder(0.035, 0.55, Vector3(0, 0.275, 0), _shell._metal_mat, Vector3.ZERO, root)
	for i in range(5):
		var a := TAU * float(i) / 5.0
		_shell.mesh_box(Vector3(0.28, 0.04, 0.04), Vector3(cos(a) * 0.17, 0.04, sin(a) * 0.17), _shell._metal_mat, Vector3(0, a, 0), root)
		_shell.mesh_cylinder(0.035, 0.04, Vector3(cos(a) * 0.31, 0.04, sin(a) * 0.31), _shell._dark_mat, Vector3(0, 0, PI * 0.5), root)
	_shell.mesh_cylinder(0.20, 0.03, Vector3(0, 0.26, 0), _shell._metal_mat, Vector3.ZERO, root)


# ============================================================================
#  Passadís, runa i magatzems
# ============================================================================

func build_corridor_details() -> void:
	var corridor := _group("Passadis")
	for spec in [[Vector3(-2.5, 0.0, -20.0), 17.0], [Vector3(3.0, 0.0, 20.0), -29.0], [Vector3(1.0, 0.0, 3.0), 63.0]]:
		_hero("stretcher", spec[0], float(spec[1]), true)
	_hero("bench", Vector3(-7.46, 0.0, 15.0), 90.0, true)
	_hero("cleaning_cart", Vector3(4.8, 0.0, -12.0), 0.0, true)
	_hero("crate", Vector3(-6.55, 0.0, -12.6), 90.0, true)
	bin(Vector3(-7.05, 0.0, 17.3))
	bin(Vector3(6.8, 0.0, -24.0))
	_hero("oxygen", Vector3(6.9, 0.0, -7.0), 0.0, false)
	_shell.add_arrow_sign(Vector3(7.76, 3.4, 8.5), -PI * 0.5, "URGENCIAS")
	_shell.add_arrow_sign(Vector3(-7.76, 3.4, -8.0), PI * 0.5, "QUIRÓFANO")
	_shell.add_ceiling_sign(Vector3(0.0, 5.2, 18.0), "URGENCIAS  >>")
	corridor.name = "Passadis"


func build_storage_rooms() -> void:
	var storage := _group("Magatzems")
	# Magatzem nord-oest (prestatgeries separades 6 cm de la paret perquè no
	# travessin el sòcol pintat)
	_hero("shelf", Vector3(-31.37, 0.0, -25.6), 90.0, true)
	_hero("shelf", Vector3(-31.37, 0.0, -23.3), 90.0, true)
	_hero("shelf", Vector3(-31.37, 0.0, -9.5), 90.0, true)
	_hero("shelf", Vector3(-18.0, 0.0, -27.37), 0.0, true)
	_hero("shelf", Vector3(-15.6, 0.0, -27.37), 0.0, true)
	_hero("crate", Vector3(-14.9, 0.0, -23.5), 11.0, true)
	_hero("crate", Vector3(-13.55, 0.0, -24.6), -24.0, true)
	_hero("crate", Vector3(-14.95, 0.0, -21.95), -9.0, true)
	_hero("cleaning_cart", Vector3(-10.4, 0.0, -8.6), 20.0, true)
	_hero("oxygen", Vector3(-29.9, 0.0, -8.5), 0.0, false)
	# Segona passada magatzem nord-oest: prestatgeria, taquilles, palets, bidons,
	# oxigen, mampara i senyal de bassal
	_hero("shelf", Vector3(-31.37, 0.0, -19.6), 90.0, true)
	_hero("locker", Vector3(-13.25, 0.0, -27.32), 0.0, true)
	_hero("locker", Vector3(-12.3, 0.0, -27.32), 0.0, true)
	_hero("locker", Vector3(-11.35, 0.0, -27.32), 0.0, true)
	_hero("pallet", Vector3(-29.3, 0.0, -20.8), 6.0, true)
	_hero("pallet", Vector3(-25.9, 0.0, -23.4), -8.0, true)
	_hero("drum", Vector3(-30.2, 0.0, -14.2), 20.0, true)
	_hero("drum", Vector3(-29.4, 0.0, -14.5), -30.0, true)
	_hero("oxygen", Vector3(-31.0, 0.0, -17.5), 0.0, false)
	_hero("oxygen", Vector3(-30.4, 0.0, -17.8), 15.0, false)
	_hero("privacy_screen", Vector3(-27.8, 0.0, -16.5), 75.0, true)
	_hero("crate", Vector3(-26.3, 0.0, -19.8), -14.0, true)
	_hero("crate", Vector3(-11.0, 0.0, -22.0), 25.0, true)
	_hero("caution_sign", Vector3(-19.5, 0.0, -18.0), 40.0)
	# Magatzem sud-est
	_hero("shelf", Vector3(31.37, 0.0, 24.3), -90.0, true)
	_hero("shelf", Vector3(31.37, 0.0, 20.7), -90.0, true)
	_hero("shelf", Vector3(31.37, 0.0, 16.6), -90.0, true)
	_hero("crate", Vector3(24.2, 0.0, 25.1), 22.0, true)
	_hero("crate", Vector3(25.75, 0.0, 24.3), -18.0, true)
	_hero("crate", Vector3(26.6, 0.0, 22.2), 8.0, true)
	_hero("crate", Vector3(27.4, 0.0, 20.2), 18.0, true)
	_hero("crate", Vector3(23.4, 0.0, 17.0), -12.0, true)
	_hero("cleaning_cart", Vector3(25.8, 0.0, 19.4), -20.0, true)
	_hero("oxygen", Vector3(30.6, 0.0, 18.2), 0.0, false)
	# Segona passada magatzem sud-est: taquilles, palets, bidons i mampara
	_hero("locker", Vector3(22.8, 0.0, 14.49), 0.0, true)
	_hero("locker", Vector3(23.77, 0.0, 14.49), 0.0, true)
	_hero("locker", Vector3(24.74, 0.0, 14.49), 0.0, true)
	_hero("pallet", Vector3(30.4, 0.0, 25.6), 0.0, true)
	_hero("pallet", Vector3(28.7, 0.0, 17.5), -8.0, true)
	_hero("drum", Vector3(21.2, 0.0, 24.6), 10.0, true)
	_hero("drum", Vector3(21.85, 0.0, 24.2), 55.0, true)
	_hero("privacy_screen", Vector3(29.2, 0.0, 22.2), 80.0, true)
	# Punts de botí històrics preservats, ara amb models de Blender: el catàleg
	# de props saquejables hi adjunta el LootContainer invisible.
	_hero("crate", Vector3(-27.5, 0.0, -26.2), rad_to_deg(0.15), true)
	_hero("crate", Vector3(-22.5, 0.0, -26.4), rad_to_deg(-0.3), true)
	_hero("locker", Vector3(-8.55, 0.0, -26.0), -90.0, true)
	_hero("crate", Vector3(28.5, 0.0, 26.5), rad_to_deg(0.25), true)
	_hero("locker", Vector3(21.5, 0.0, 27.3), 180.0, true)


func radiator(pos: Vector3, yaw: float, width: float) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	_world.add_child(root)
	for i in range(8):
		_shell.mesh_box(Vector3(0.055, 0.62, 0.09), Vector3(-width * 0.45 + float(i) * width / 7.0, 0, 0.05),
			_shell._metal_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(width, 0.06, 0.08), Vector3(0, 0.29, 0.05), _shell._metal_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(width, 0.06, 0.08), Vector3(0, -0.29, 0.05), _shell._metal_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(0.18, 0.10, 0.05), Vector3(width * 0.5 - 0.1, 0.22, 0.05), _shell._rust_mat, Vector3.ZERO, root)


func build_rubble() -> void:
	var rubble := _group("Runa")
	var piles := [
		Vector3(-27.0, 0.0, 23.0), Vector3(-4.0, 0.0, -24.0),
		Vector3(4.0, 0.0, 25.0), Vector3(11.5, 0.0, -21.5),
		Vector3(27.5, 0.0, 2.0), Vector3(-21.0, 0.0, -18.5),
		Vector3(11.0, 0.0, 3.0), Vector3(-13.0, 0.0, -12.0),
	]
	for center in piles:
		for i in range(14):
			# El radi es manté dins del marge de les parets (el centre de cada
			# pila ja és a >= 2,8 m de la cara interior del mur més proper).
			var offset := Vector3(_rng.randf_range(-2.0, 2.0), 0.0, _rng.randf_range(-2.0, 2.0))
			var size := Vector3(_rng.randf_range(0.12, 0.75), _rng.randf_range(0.08, 0.35), _rng.randf_range(0.12, 0.75))
			var rot := Vector3(_rng.randf_range(-0.8, 0.8), _rng.randf_range(0.0, TAU), _rng.randf_range(-0.8, 0.8))
			var y := _shell.half_extent_y(size, rot) - 0.01
			var mat: Material = _shell._concrete_light_mat if i % 3 != 0 else _shell._rust_mat
			_shell.mesh_box(size, center + offset + Vector3(0, y, 0), mat, rot, rubble)
		var big_size := Vector3(1.8, 0.22, 1.2)
		var big_rot := Vector3(0, _rng.randf_range(0, TAU), deg_to_rad(_rng.randf_range(-8, 8)))
		var big_y := _shell.half_extent_y(big_size, big_rot) - 0.01
		_shell.mesh_box(big_size, center + Vector3(0, big_y, 0), _shell._concrete_light_mat, big_rot, rubble)
	for i in range(24):
		var x := _rng.randf_range(-30.0, 30.0)
		var z := _rng.randf_range(-26.0, 26.0)
		var size := Vector3(_rng.randf_range(0.15, 0.5), 0.03, _rng.randf_range(0.15, 0.5))
		_shell.mesh_box(size, Vector3(x, 0.05, z), _shell._concrete_light_mat, Vector3(0, _rng.randf_range(0, TAU), 0), rubble)

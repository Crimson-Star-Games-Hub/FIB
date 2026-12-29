class_name HospitalFacade
extends RefCounted
## Façana principal, torre, porxo i coberta de l'Hospital General (El Raso).
##
## El volum és arrebossat clar amb faixes de formigó. La torre de gresite, el
## porxo, la faixa del rètol i les viseres són models propis (`RB_Hospital*`) i
## les finestres, les de cinta del kit d'hospital. `HospitalExterior` hi afegeix
## les façanes nord i est.

const MANSION_ASSETS := preload("res://scripts/mansion_assets.gd")
const RASO_ASSETS := preload("res://scripts/raso_assets.gd")

const WALL := "MAT_HospitalRender"
const TRIM := "MAT_TrimConcrete"
## Alçada del centre de les finestres de cada planta i de les faixes de forjat.
const ROWS: Array[float] = [2.75, 6.35, 9.95, 13.55]
const BANDS: Array[float] = [4.70, 8.30, 11.90]
## Eixos de les finestres i dels pilars de la façana sud, des del centre.
const BAYS: Array[float] = [-23.1, -16.5, -9.9, -3.3, 3.3, 9.9, 16.5]
const FINS: Array[float] = [-26.4, -19.8, -13.2, 13.2, 19.8]
## La finestra surt 2 cm del mur i la visera l'abraça des del pla de façana.
const WINDOW_OUT := 0.02
const TOWER_OFFSET := Vector2(25.2, 8.5)
const TOWER_SIZE := Vector3(8.4, 21.0, 10.0)
const SIGN_Y := 6.80
## Pilars del porxo: només els blocs invisibles; el model ja els dibuixa.
const PORCH_COLUMN_X := 5.2
const PORCH_COLUMN_Z: Array[float] = [1.6, 4.0]
const PORCH_COLUMN_SIZE := Vector3(0.40, 4.3, 0.40)


static func build(host: Node, hospital: Node3D, cx: float, cz: float,
		w: float, d: float, h: float, gy: float) -> void:
	var front_z := cz + d * 0.5
	var conc := RasoMaterialLibrary.get_material(WALL)
	var conc_dark := RasoMaterialLibrary.get_material(TRIM)
	host._solid_box(Vector3(w, h, d), Vector3(cx, h * 0.5, cz), conc, Vector3.ZERO, hospital)
	_south_front(host, hospital, cx, front_z, w, h, conc_dark)
	RASO_ASSETS.spawn(hospital, "hospital_sign", Vector3(cx, SIGN_Y, front_z))
	_tower(host, hospital, cx + TOWER_OFFSET.x, cz + TOWER_OFFSET.y, conc_dark)
	RASO_ASSETS.spawn(hospital, "hospital_porch", Vector3(cx, 0.0, front_z))
	for side: float in [-1.0, 1.0]:
		for out in PORCH_COLUMN_Z:
			PropCollision.add_box(hospital, PORCH_COLUMN_SIZE,
				Vector3(cx + side * PORCH_COLUMN_X, PORCH_COLUMN_SIZE.y * 0.5, front_z + out))
	host._add_sign("URGENCIAS", Vector3(cx, gy + 4.65, front_z + 5.18), 0.0, 30, Color(0.92, 0.30, 0.20))
	_west_front(hospital, cx, cz, w)
	_roof(host, hospital, cx, cz, w, d, h, conc, conc_dark)


## Finestra de cinta amb la seva visera de formigó.
static func _window(hospital: Node3D, on_wall: Vector3, yaw: float, hooded := true) -> void:
	var out := Vector3(0.0, 0.0, 1.0).rotated(Vector3.UP, deg_to_rad(yaw))
	MANSION_ASSETS.spawn_hospital(hospital, "strip_window", on_wall + out * WINDOW_OUT, yaw)
	if hooded:
		RASO_ASSETS.spawn(hospital, "hospital_hood", on_wall, yaw)


static func _south_front(host: Node, hospital: Node3D, cx: float, front_z: float,
		w: float, h: float, trim: Material) -> void:
	for floor in range(ROWS.size()):
		for off in BAYS:
			if floor == 0 and absf(off) < 5.0:
				continue  # portal d'entrada
			if floor == 1 and absf(off) <= 10.0:
				continue  # faixa del rètol
			_window(hospital, Vector3(cx + off, ROWS[floor], front_z), 0.0)
	for band_y in BANDS:
		host._mesh_box(Vector3(w + 0.55, 0.34, 0.55), Vector3(cx, band_y, front_z + 0.24), trim, Vector3.ZERO, hospital)
	for off in FINS:
		host._mesh_box(Vector3(0.55, h + 0.5, 0.90), Vector3(cx + off, (h + 0.5) * 0.5 + 0.02, front_z + 0.25),
			trim, Vector3.ZERO, hospital)


static func _tower(host: Node, hospital: Node3D, tx: float, tz: float, trim: Material) -> void:
	RASO_ASSETS.spawn(hospital, "hospital_tower", Vector3(tx, 0.0, tz))
	host._collision_box(TOWER_SIZE, Vector3(tx, TOWER_SIZE.y * 0.5, tz), hospital)
	var steel: Material = host._mat("brut_steel")
	host._mesh_box(Vector3(0.90, 0.90, 1.4), Vector3(tx + 2.3, 21.4, tz - 1.5), trim, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(0.10, 4.2, 0.10), Vector3(tx + 2.3, 23.6, tz - 1.5), steel, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(0.90, 0.08, 0.08), Vector3(tx + 2.3, 24.4, tz - 1.5), steel, Vector3.ZERO, hospital)


static func _west_front(hospital: Node3D, cx: float, cz: float, w: float) -> void:
	# Finestres de cinta a la façana oest. La primera columna va al tram de
	# paret lliure al nord del cos baix (cz - 8). La segona comparteix el pla
	# amb el cos baix (centrat a cz + 2): el vidre arrenca de la coberta del
	# cos baix i el marc inferior queda encaixat dins la llosa. Abans era a
	# cz - 18, sis metres fora de l'edifici, i flotava al buit.
	for win_z in [cz - 8.0, cz + 2.0]:
		for floor in [1, 2, 3]:
			_window(hospital, Vector3(cx - w * 0.5, ROWS[floor], win_z), -90.0, win_z < cz)


static func _roof(host: Node, hospital: Node3D, cx: float, cz: float, w: float, d: float,
		h: float, conc: Material, conc_dark: Material) -> void:
	var front_z := cz + d * 0.5
	var conc_light := conc_dark
	var steel: Material = host._mat("brut_steel")
	var rust: Material = host._mat("brut_rust")
	# Coberta: petita sala de màquines, dipòsit d'aigua, xemeneies i antena
	for edge in [[Vector3(w + 0.4, 0.75, 0.45), Vector3(cx, h + 0.375, front_z - 0.1)],
			[Vector3(w + 0.4, 0.75, 0.45), Vector3(cx, h + 0.375, cz - d * 0.5 + 0.1)],
			[Vector3(0.45, 0.75, d), Vector3(cx - w * 0.5 + 0.1, h + 0.375, cz)],
			[Vector3(0.45, 0.75, d), Vector3(cx + w * 0.5 - 0.1, h + 0.375, cz)]]:
		host._mesh_box(edge[0], edge[1], conc_dark, Vector3.ZERO, hospital)
	host._solid_box(Vector3(11.0, 2.8, 7.0), Vector3(cx - 9.0, h + 1.41, cz + 0.5), conc, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(11.6, 0.22, 7.6), Vector3(cx - 9.0, h + 2.89, cz + 0.5), conc_dark, Vector3.ZERO, hospital)
	for lx in [-3.5, 0.0, 3.5]:
		host._mesh_box(Vector3(1.2, 0.8, 0.08), Vector3(cx - 9.0 + lx, h + 1.9, cz + 4.05), steel, Vector3.ZERO, hospital)
	for i in range(2):
		var sx := cx - 2.0 + float(i) * 5.6
		host._mesh_cylinder(0.65, 2.2, Vector3(sx, h + 1.1, cz - 5.0), rust, Vector3.ZERO, hospital)
		host._mesh_cylinder(0.72, 0.14, Vector3(sx, h + 2.25, cz - 5.0), steel, Vector3.ZERO, hospital)
	# Dipòsit d'aigua sobre potes d'acer
	var tank_x := cx + 4.0
	var tank_z := cz - 4.5
	for lx in [-1.15, 1.15]:
		for lz in [-1.15, 1.15]:
			host._mesh_cylinder(0.12, 2.6, Vector3(tank_x + lx, h + 1.3, tank_z + lz), steel, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(2.9, 0.16, 0.16), Vector3(tank_x, h + 2.45, tank_z - 1.15), steel, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(2.9, 0.16, 0.16), Vector3(tank_x, h + 2.45, tank_z + 1.15), steel, Vector3.ZERO, hospital)
	host._mesh_cylinder(1.85, 3.3, Vector3(tank_x, h + 4.25, tank_z), conc_light, Vector3.ZERO, hospital)
	host._mesh_cylinder(1.95, 0.18, Vector3(tank_x, h + 5.95, tank_z), steel, Vector3.ZERO, hospital)
	# Antena i parallamps
	host._mesh_box(Vector3(0.9, 0.5, 0.9), Vector3(cx - 20.0, h + 0.25, cz - 7.5), conc_dark, Vector3.ZERO, hospital)
	host._mesh_cylinder(0.06, 6.4, Vector3(cx - 20.0, h + 3.7, cz - 7.5), steel, Vector3.ZERO, hospital)
	for ay in [3.2, 4.4, 5.6]:
		host._mesh_box(Vector3(1.6, 0.06, 0.06), Vector3(cx - 20.0, h + ay, cz - 7.5), steel, Vector3.ZERO, hospital)
		host._mesh_box(Vector3(0.06, 0.06, 1.2), Vector3(cx - 20.0, h + ay + 0.25, cz - 7.5), steel, Vector3.ZERO, hospital)

	# Cos baix adossat a l'oest (bugaderia/morgue) amb porta de servei
	host._solid_box(Vector3(8.0, 5.2, 13.0), Vector3(cx - w * 0.5 - 3.8, 2.61, cz + 2.0), conc_dark, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(8.5, 0.24, 13.5), Vector3(cx - w * 0.5 - 3.8, 5.32, cz + 2.0), conc, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(3.8, 3.0, 0.14), Vector3(cx - w * 0.5 - 3.8, 1.5, cz + 8.56), steel, Vector3.ZERO, hospital)
	for i in range(6):
		host._mesh_box(Vector3(3.6, 0.06, 0.06), Vector3(cx - w * 0.5 - 3.8, 0.35 + float(i) * 0.5, cz + 8.64), conc_dark, Vector3.ZERO, hospital)

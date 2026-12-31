class_name HospitalGroundFloor
extends RefCounted
## Programa complet de la **planta baixa** de l'Hospital Central: a més de les
## sales existents (recuperació, quiròfan, recepció, espera i magatzems), hi
## afegeix una consulta externa, el triatge d'urgències i la farmaciola, amb
## rètols en castellà. La segona planta no es construeix: queda suggerida per
## l'escala tallada i els ascensors espatllats de `HospitalCore`.

const MANSION_ASSETS := preload("res://scripts/mansion_assets.gd")
const CONSULTA_WALL_X := -20.0
const CONSULTA_DOOR_Z0 := 18.0
const CONSULTA_DOOR_Z1 := 22.0
const WAITING_WALL_X := 8.0
const STORAGE_WALL_X := 20.0
const TRIAGE_DESK_X := WAITING_WALL_X + 1.95
const PHARMACY_Z := 16.0


static func build(host: Node3D, shell: HospitalShell) -> Node3D:
	var root := Node3D.new()
	root.name = "ServeisPlanta0"
	host.add_child(root)
	_build_consulta_wall(shell, root)
	_build_consulta(shell, root)
	_build_triage(shell, root)
	_build_pharmacy(shell, root)
	return root


# ============================================================================
#  Consulta externa (antic racó sud-oest de la sala de recuperació sud)
# ============================================================================

static func _build_consulta_wall(shell: HospitalShell, root: Node3D) -> void:
	var part := Node3D.new()
	part.name = "MurConsultaExterna"
	root.add_child(part)
	shell.wall_x(CONSULTA_WALL_X, 14.0, 28.0,
		[Vector2(CONSULTA_DOOR_Z0, CONSULTA_DOOR_Z1)], part, HospitalShell.WALL_HEIGHT - 0.04)
	shell.door_jamb_x(CONSULTA_WALL_X, CONSULTA_DOOR_Z0 + 0.05, HospitalShell.DOOR_HEIGHT, part)
	shell.door_jamb_x(CONSULTA_WALL_X, CONSULTA_DOOR_Z1 - 0.05, HospitalShell.DOOR_HEIGHT, part)
	shell.mesh_box(Vector3(0.54, 0.14, (CONSULTA_DOOR_Z1 - CONSULTA_DOOR_Z0) + 0.08),
		Vector3(CONSULTA_WALL_X, HospitalShell.DOOR_HEIGHT - 0.03,
			(CONSULTA_DOOR_Z0 + CONSULTA_DOOR_Z1) * 0.5),
		shell._frame_mat, Vector3.ZERO, part)


static func _build_consulta(shell: HospitalShell, root: Node3D) -> void:
	var room := Node3D.new()
	room.name = "ConsultaExterna"
	root.add_child(room)
	var wood: Material = shell._plywood_mat
	var steel: Material = shell._steel_dark_mat
	var metal: Material = shell._metal_mat
	# Llitera d'exploració.
	MANSION_ASSETS.spawn_hospital(room, "bed", Vector3(-27.9, 0.0, 16.1), 0.0, 1.0, true)
	# Taula del metge allunyada de la paret perquè la cadira hi cap al darrere.
	var desk_x := -30.35
	var desk_z := 16.05
	shell.mesh_box(Vector3(0.78, 0.06, 1.95), Vector3(desk_x, 0.77, desk_z), wood, Vector3.ZERO, room)
	for dz in [-0.92, 0.92]:
		shell.mesh_box(Vector3(0.72, 0.72, 0.06), Vector3(desk_x, 0.36, desk_z + float(dz)),
			steel, Vector3.ZERO, room)
	shell.mesh_box(Vector3(0.58, 0.58, 0.42), Vector3(desk_x + 0.03, 0.30, desk_z + 0.62),
		shell._paint_green_mat, Vector3.ZERO, room)
	# Monitor, teclat i papers sobre la taula (orientats cap a la cadira).
	shell.mesh_box(Vector3(0.07, 0.38, 0.62), Vector3(desk_x + 0.14, 1.08, desk_z), steel,
		Vector3.ZERO, room)
	shell.mesh_box(Vector3(0.012, 0.30, 0.52), Vector3(desk_x + 0.10, 1.08, desk_z),
		shell._dark_mat, Vector3.ZERO, room)
	AnimatedScreens.panel(room, Vector2(0.50, 0.28), Vector3(desk_x + 0.091, 1.08, desk_z), -PI * 0.5,
		AnimatedScreens.Kind.TERMINAL, ScreenPages.Page.ADMISSIONS)
	shell.mesh_box(Vector3(0.16, 0.04, 0.14), Vector3(desk_x + 0.14, 0.82, desk_z), steel,
		Vector3.ZERO, room)
	shell.mesh_box(Vector3(0.16, 0.025, 0.50), Vector3(desk_x - 0.12, 0.815, desk_z), shell._dark_mat,
		Vector3.ZERO, room)
	shell.mesh_box(Vector3(0.30, 0.015, 0.42), Vector3(desk_x - 0.16, 0.81, desk_z - 0.55),
		shell._paper_mat, Vector3(0.0, 0.20, 0.0), room)
	shell.mesh_box(Vector3(0.20, 0.025, 0.28), Vector3(desk_x + 0.18, 0.81, desk_z + 0.7),
		shell._paper_mat, Vector3(0.0, -0.25, 0.0), room)
	MANSION_ASSETS.spawn_hospital(room, "office_chair", Vector3(-31.38, 0.0, desk_z), 90.0, 1.0, true)
	MANSION_ASSETS.spawn_hospital(room, "file_cabinet", Vector3(-31.30, 0.0, 18.72), 90.0, 1.0, true)
	# Bàscula de consulta feta amb peces simples.
	var scale := Node3D.new()
	scale.name = "BasculaConsulta"
	scale.position = Vector3(-31.28, 0.0, 20.15)
	room.add_child(scale)
	shell.mesh_box(Vector3(0.46, 0.07, 0.42), Vector3(0.0, 0.035, 0.0), metal, Vector3.ZERO, scale)
	shell.mesh_box(Vector3(0.06, 1.62, 0.07), Vector3(-0.16, 0.86, -0.17), steel, Vector3.ZERO, scale)
	shell.mesh_box(Vector3(0.20, 0.10, 0.09), Vector3(-0.06, 1.50, -0.17), metal, Vector3.ZERO, scale)
	shell.mesh_box(Vector3(0.10, 0.05, 0.06), Vector3(-0.13, 1.32, -0.17), shell._dark_mat,
		Vector3.ZERO, scale)
	MANSION_ASSETS.spawn_hospital(room, "bin", Vector3(-29.55, 0.0, 17.55), 0.0, 1.0, true)
	# Rètol de la consulta a la paret oest.
	shell.add_wall_label("CONSULTA EXTERNA", Vector3(-31.78, 3.60, 18.85), PI * 0.5, 30)


# ============================================================================
#  Triatge d'urgències (sala d'espera)
# ============================================================================

static func _build_triage(shell: HospitalShell, root: Node3D) -> void:
	var triage := Node3D.new()
	triage.name = "Triage"
	root.add_child(triage)
	var wood: Material = shell._plywood_mat
	var steel: Material = shell._steel_dark_mat
	var metal: Material = shell._metal_mat
	# Taulell de triatge a la sala d'espera, separat de la paret oest perquè
	# el personal pugui seure al darrere (fa de recepció d'urgències).
	var cx := TRIAGE_DESK_X
	var cz := PHARMACY_Z
	shell.mesh_box(Vector3(0.82, 0.07, 2.10), Vector3(cx, 1.02, cz), wood, Vector3.ZERO, triage)
	shell.mesh_box(Vector3(0.04, 0.14, 2.10), Vector3(cx + 0.41, 1.14, cz), steel, Vector3.ZERO, triage)
	shell.mesh_box(Vector3(0.70, 0.92, 0.06), Vector3(cx + 0.02, 0.50, cz - 1.02), shell._paint_green_mat,
		Vector3.ZERO, triage)
	shell.mesh_box(Vector3(0.70, 0.92, 0.06), Vector3(cx + 0.02, 0.50, cz + 1.02), shell._paint_green_mat,
		Vector3.ZERO, triage)
	shell.mesh_box(Vector3(0.06, 0.92, 1.98), Vector3(cx + 0.38, 0.50, cz), shell._paint_green_mat,
		Vector3.ZERO, triage)
	# Monitor sobre la taula (encarat al personal, a l'oest), teclat, papers.
	shell.mesh_box(Vector3(0.06, 0.36, 0.56), Vector3(cx + 0.02, 1.34, cz - 0.35), steel,
		Vector3.ZERO, triage)
	shell.mesh_box(Vector3(0.012, 0.28, 0.46), Vector3(cx - 0.016, 1.34, cz - 0.35),
		shell._dark_mat, Vector3.ZERO, triage)
	AnimatedScreens.panel(triage, Vector2(0.44, 0.26), Vector3(cx - 0.025, 1.34, cz - 0.35), -PI * 0.5,
		AnimatedScreens.Kind.TERMINAL, ScreenPages.Page.ADMISSIONS)
	shell.mesh_box(Vector3(0.07, 0.16, 0.10), Vector3(cx + 0.03, 1.15, cz - 0.35), steel,
		Vector3.ZERO, triage)
	shell.mesh_box(Vector3(0.24, 0.025, 0.32), Vector3(cx + 0.03, 1.068, cz - 0.35), shell._dark_mat,
		Vector3.ZERO, triage)
	shell.mesh_box(Vector3(0.18, 0.025, 0.46), Vector3(cx - 0.22, 1.07, cz - 0.35), shell._dark_mat,
		Vector3.ZERO, triage)
	shell.mesh_box(Vector3(0.30, 0.015, 0.40), Vector3(cx - 0.08, 1.065, cz + 0.42), shell._paper_mat,
		Vector3(0.0, 0.18, 0.0), triage)
	shell.mesh_box(Vector3(0.16, 0.10, 0.22), Vector3(cx + 0.12, 1.11, cz + 0.78), shell._white_mat,
		Vector3.ZERO, triage)
	MANSION_ASSETS.spawn_hospital(triage, "office_chair", Vector3(cx - 1.03, 0.0, cz), 90.0, 1.0, true)
	# Bàscula de triatge entre la paret i el taulell.
	var scale := Node3D.new()
	scale.name = "BasculaTriage"
	scale.position = Vector3(8.72, 0.0, 18.05)
	triage.add_child(scale)
	shell.mesh_box(Vector3(0.50, 0.07, 0.42), Vector3(0.0, 0.035, 0.0), metal, Vector3.ZERO, scale)
	shell.mesh_box(Vector3(0.07, 1.62, 0.08), Vector3(-0.17, 0.86, -0.16), steel, Vector3.ZERO, scale)
	shell.mesh_box(Vector3(0.20, 0.10, 0.09), Vector3(-0.06, 1.50, -0.16), metal, Vector3.ZERO, scale)


# ============================================================================
#  Farmàcia / farmaciola (finestreta a la sala d'espera cap al magatzem est)
# ============================================================================

static func _build_pharmacy(shell: HospitalShell, root: Node3D) -> void:
	var pharmacy := Node3D.new()
	pharmacy.name = "Farmacia"
	root.add_child(pharmacy)
	# La finestreta és al mur est de la sala d'espera (x = 20), que comparteix
	# amb el magatzem est: darrere del portell hi ha una sala real i no el
	# passadís central. El tram lliure és entre la cantonada z = 14 i la porta
	# z = 18..22.
	var wall_x := STORAGE_WALL_X - 0.21
	var inward := -1.0
	var cz := PHARMACY_Z
	var steel: Material = shell._steel_dark_mat
	var metal: Material = shell._metal_mat
	# Taulell i marc de la finestreta.
	shell.mesh_box(Vector3(0.56, 0.08, 2.26), Vector3(wall_x + inward * 0.32, 0.97, cz), shell._plywood_mat,
		Vector3.ZERO, pharmacy)
	shell.mesh_box(Vector3(0.62, 0.06, 2.30), Vector3(wall_x + inward * 0.305, 0.90, cz), steel, Vector3.ZERO, pharmacy)
	# El forat del mur (x = 20, z 15,05..16,95, y 0,93..2,18) travessa tot el
	# gruix: la persiana metàl·lica el tapa per la cara de la sala d'espera i
	# darrere hi ha el magatzem est. Les mides coincideixen amb
	# `HospitalShell.PHARMACY_WINDOW_GAP`.
	for dz in [-1.02, 1.02]:
		shell.mesh_box(Vector3(0.16, 1.17, 0.12), Vector3(wall_x + inward * 0.08, 1.595, cz + float(dz)),
			steel, Vector3.ZERO, pharmacy)
	shell.mesh_box(Vector3(0.16, 0.14, 2.16), Vector3(wall_x + inward * 0.08, 2.25, cz), steel, Vector3.ZERO, pharmacy)
	# Persiana metàl·lica tancada amb lamelles, de la mida exacta del forat.
	shell.mesh_box(Vector3(0.05, 1.25, 1.90), Vector3(wall_x + inward * 0.025, 1.555, cz), shell._metal_mat,
		Vector3.ZERO, pharmacy)
	for i in range(10):
		shell.mesh_box(Vector3(0.025, 0.055, 1.60), Vector3(wall_x + inward * 0.10, 1.045 + float(i) * 0.12, cz),
			steel, Vector3.ZERO, pharmacy)
	for dz in [-0.82, 0.82]:
		shell.mesh_box(Vector3(0.04, 1.25, 0.05), Vector3(wall_x + inward * 0.10, 1.555, cz + float(dz)),
			metal, Vector3.ZERO, pharmacy)
	# Rètol de servei i creu verda apagada sobre el rètol (un pèl més avançada
	# perquè les cares no comparteixin pla).
	shell.add_wall_label("FARMACIA", Vector3(wall_x + inward * 0.01, 2.74, cz), -PI * 0.5, 30)
	var cross_z := cz + 1.38
	for spec in [[Vector3(0.05, 0.34, 0.10), Vector3(wall_x + inward * 0.03, 3.16, cross_z)],
			[Vector3(0.035, 0.10, 0.351), Vector3(wall_x + inward * 0.033, 3.16, cross_z)]]:
		shell.mesh_box(spec[0], spec[1], shell._green_paint_mat, Vector3.ZERO, pharmacy)

class_name HospitalCore
extends RefCounted
## Nucli vertical de l'Hospital Central (planta baixa accessible).
##
## L'exterior de l'edifici mostra diverses plantes, però l'interior només té la
## planta baixa. Per mantenir la coherència sense construir més pisos, aquí hi
## ha una **caixa d'escales tallada per un desprendiment** que puja cap a la
## planta 1 (forat real a la llosa del sostre, replà i tram superior visibles) i
## una **bateria de dos ascensors espatllats** amb les portes obertes o
## encallades. La caixa dels ascensors travessa la paret x=8 i s'allarga una
## mica dins l'ala est perquè les cabines tinguin prou fondària. El directori
## i els rètols (en castellà, com tots els cartells físics d'El Raso) donen a
## entendre la resta de plantes.

const STAIR_OPENING := Rect2(-8.0, -2.3, 3.55, 9.8)
const STAIR_WALL_X := -4.45
const STAIR_Z0 := -2.3
const STAIR_Z1 := 7.5
const STAIR_ENTRY_Z0 := 5.0
const STAIR_ENTRY_Z1 := 7.25
const STAIR_LANE_WEST := Vector2(-7.50, -6.30)
const STAIR_LANE_EAST := Vector2(-6.10, -4.90)
const STAIR_RISE := 0.175
const STAIR_RUN := 0.33
const STAIR_BOTTOM_Z := 6.85
const STAIR_LANDING_Y := 3.5
const STAIR_LANDING_Z0 := -2.19
const STAIR_LANDING_Z1 := 0.30
const STAIR_LOWER_STEPS := 5
const STAIR_UPPER_STEPS := 19
const SHAFT_TOP_Y := 10.7
const ELEV_X := 6.95
const ELEV_THICK := 0.26
const ELEV_Z0 := 0.5
const ELEV_Z1 := 7.0
const ELEV_TOP_Y := 6.92
const ELEV_DOOR_H := 2.35
const ELEV_GAPS := [Vector2(1.0, 2.5), Vector2(4.9, 6.4)]
## Fons de la caixa d'ascensors: el panell fosc interior és a x = 8,78, la
## paret de formigó darrere seu ocupa 0,26 m més i la caixa sobreïx 0,86 m de
## la cara est de la paret x=8 (8,21) dins l'ala est. Així la fossa té 1,67 m
## de fondària útil en comptes dels 0,40 m de la versió antiga.
const ELEV_BACK_X := 8.78
const ELEV_BACK_PANEL := 0.06
const ELEV_BACK_WALL := 0.26


static func build(host: Node3D, shell: HospitalShell, flicker_lights: Array = [],
		flicker_base: Array = []) -> Node3D:
	var root := Node3D.new()
	root.name = "NucliVertical"
	host.add_child(root)
	_build_stairs(shell, root, flicker_lights, flicker_base)
	_build_elevators(shell, root)
	return root


# ============================================================================
#  Caixa d'escales tallada (planta baixa -> planta 1)
# ============================================================================

static func _build_stairs(shell: HospitalShell, root: Node3D,
		flicker_lights: Array, flicker_base: Array) -> void:
	var stairs := Node3D.new()
	stairs.name = "EscaleraPlanta1"
	root.add_child(stairs)
	var conc: Material = shell._concrete_mat
	var conc_dark: Material = shell._concrete_dark_mat
	var conc_light: Material = shell._concrete_light_mat
	var steel: Material = shell._steel_dark_mat
	var rust: Material = shell._rust_mat
	# Tancat de planta baixa: paret nord, paret sud i paret del passadís amb
	# l'obertura d'accés. La paret oest existent (x = -8) tanca l'altre costat.
	shell.wall_z(STAIR_Z0, -7.83, -4.20, [], stairs, HospitalShell.WALL_HEIGHT - 0.06)
	shell.wall_z(STAIR_Z1, -7.83, -4.20, [], stairs, HospitalShell.WALL_HEIGHT - 0.06)
	# Els extrems del mur del passadís queden dins dels murs nord/sud (no en
	# el mateix pla que el forat de la llosa) per no fer z-fighting.
	shell.wall_x(STAIR_WALL_X, STAIR_Z0 - 0.15, STAIR_Z1 - 0.05,
		[Vector2(STAIR_ENTRY_Z0, STAIR_ENTRY_Z1)], stairs, HospitalShell.WALL_HEIGHT - 0.04)
	var entry_mid := (STAIR_ENTRY_Z0 + STAIR_ENTRY_Z1) * 0.5
	shell.door_jamb_x(STAIR_WALL_X, STAIR_ENTRY_Z0 + 0.05, HospitalShell.DOOR_HEIGHT, stairs)
	shell.door_jamb_x(STAIR_WALL_X, STAIR_ENTRY_Z1 - 0.05, HospitalShell.DOOR_HEIGHT, stairs)
	shell.mesh_box(Vector3(0.54, 0.14, (STAIR_ENTRY_Z1 - STAIR_ENTRY_Z0) + 0.08),
		Vector3(STAIR_WALL_X, HospitalShell.DOOR_HEIGHT - 0.03, entry_mid), steel, Vector3.ZERO, stairs)
	# Pany d'acer a l'entrada.
	shell.mesh_box(Vector3(0.10, 0.18, 0.08),
		Vector3(STAIR_WALL_X + 0.24, 1.25, STAIR_ENTRY_Z0 + 0.22), steel, Vector3.ZERO, stairs)
	shell.mesh_box(Vector3(0.08, 0.14, 0.16),
		Vector3(STAIR_WALL_X + 0.25, 1.25, STAIR_ENTRY_Z0 + 0.34), rust, Vector3.ZERO, stairs)
	# Rètols de senyalització de l'edifici (castellà). No n'hi ha cap que
	# expliqui el desprendiment: el veu el jugador a la llossissa caiguda.
	shell.add_wall_label("ESCALERA PLANTA 1", Vector3(-4.23, 3.55, 6.05), PI * 0.5, 16)
	shell.add_wall_label("PLANTA 1", Vector3(-6.23, 4.68, -2.08), 0.0, 26)

	# --- Graons del tram inferior (1..5), trencats pel desprendiment ---
	# El tram inferior puja per la banda est (davant de l'entrada); el superior,
	# per la banda oest, ben visible des del passadís.
	var step_x0: float = STAIR_LANE_EAST.x
	var step_x1: float = STAIR_LANE_EAST.y
	for n in range(1, STAIR_LOWER_STEPS + 1):
		var top_y := float(n) * STAIR_RISE
		var zc := STAIR_BOTTOM_Z - (float(n) - 0.5) * STAIR_RUN
		shell.mesh_box(Vector3(step_x1 - step_x0, top_y, STAIR_RUN),
			Vector3((step_x0 + step_x1) * 0.5, top_y * 0.5, zc), conc_light, Vector3.ZERO, stairs)
		# Cantell antilliscant d'acer a cada graó intacte.
		shell.mesh_box(Vector3(step_x1 - step_x0 - 0.06, 0.025, 0.05),
			Vector3((step_x0 + step_x1) * 0.5, top_y + 0.01, zc - STAIR_RUN * 0.5 + 0.04),
			steel, Vector3.ZERO, stairs)
	# Graons solts i trencats a la zona del col·lapse.
	for spec in [
		[Vector3(1.05, 0.16, 0.30), Vector3(-7.10, 0.13, 5.86), Vector3(0.1, 0.25, 0.14)],
		[Vector3(0.52, 0.15, 0.32), Vector3(-5.85, 0.12, 5.55), Vector3(-0.2, -0.35, 0.2)],
		[Vector3(0.70, 0.16, 0.28), Vector3(-6.75, 0.14, 5.62), Vector3(0.16, 0.5, -0.2)],
		[Vector3(0.44, 0.13, 0.30), Vector3(-5.35, 0.11, 5.86), Vector3(-0.1, 0.6, 0.28)],
	]:
		shell.mesh_box(spec[0], spec[1], conc_dark, spec[2], stairs)

	# --- Gran llossissa caiguda que segella el pas (collisió inclosa) ---
	# Inclinada 50° (per sobre del límit de pujada del jugador) i de poc més
	# de 2 m a dalt: barrera infranquejable que deixa veure el replà i el tram
	# superior que puja cap a la planta 1.
	var slab_size := Vector3(3.08, 0.26, 2.20)
	var slab_pos := Vector3(-6.225, 1.047, 4.70)
	var slab_rot := Vector3(deg_to_rad(50.0), 0.0, 0.0)
	shell.solid_box(slab_size, slab_pos, conc, slab_rot, stairs)
	# Ferralla retorçada que surt de la llossissa (orientada amb la seva normal).
	var slab_basis := Basis.from_euler(slab_rot)
	for spec in [
		[Vector3(-0.95, 0.30, -0.70), 1.20, 0.10],
		[Vector3(-0.20, 0.30, -0.10), 1.00, -0.14],
		[Vector3(0.72, 0.30, 0.48), 1.10, 0.06],
	]:
		var local: Vector3 = spec[0]
		var rod_pos: Vector3 = slab_pos + slab_basis * local
		shell.mesh_cylinder(0.028, float(spec[1]), rod_pos, rust,
			Vector3(slab_rot.x, 0.0, float(spec[2])), stairs)
	for spec in [
		[Vector3(0.42, 0.30, 0.38), Vector3(-7.15, 0.16, 5.28), Vector3(0.3, 0.4, 0.2)],
		[Vector3(0.36, 0.28, 0.44), Vector3(-5.62, 0.15, 5.12), Vector3(-0.25, 0.7, 0.15)],
		[Vector3(0.50, 0.24, 0.32), Vector3(-6.55, 0.12, 5.86), Vector3(0.12, 1.0, -0.1)],
		[Vector3(0.32, 0.22, 0.30), Vector3(-5.20, 0.12, 4.92), Vector3(-0.15, 0.2, 0.4)],
	]:
		shell.mesh_box(spec[0], spec[1], conc_light if float(spec[1].y) < 0.2 else conc_dark,
			spec[2], stairs)

	# --- Replà intermedi (y = 3,5) i tram superior cap a la planta 1 ---
	var land_z0 := STAIR_LANDING_Z0
	var land_z1 := STAIR_LANDING_Z1
	shell.solid_box(Vector3(3.30, 0.24, land_z1 - land_z0),
		Vector3(-6.23, STAIR_LANDING_Y - 0.12, (land_z0 + land_z1) * 0.5),
		conc, Vector3.ZERO, stairs)
	# Feralla del replà on s'ha trencat el tram inferior.
	for rx in [-7.35, -6.95, -6.55]:
		shell.mesh_cylinder(0.026, 0.72, Vector3(float(rx), STAIR_LANDING_Y - 0.08, land_z1 + 0.25),
			rust, Vector3(deg_to_rad(78.0), 0.10 * float(int(absf(float(rx)) * 10.0) % 3), 0.0), stairs)
	# Tram superior (19 graons) del replà fins a la planta 1, per la banda oest.
	var up_x0: float = STAIR_LANE_WEST.x
	var up_x1: float = STAIR_LANE_WEST.y
	var upper_base := STAIR_LANDING_Y - 0.12
	for n in range(1, STAIR_UPPER_STEPS + 1):
		var top_y := STAIR_LANDING_Y + float(n) * STAIR_RISE
		var zc := land_z1 + (float(n) - 0.5) * STAIR_RUN
		shell.mesh_box(Vector3(up_x1 - up_x0, top_y - upper_base, STAIR_RUN),
			Vector3((up_x0 + up_x1) * 0.5, (top_y + upper_base) * 0.5, zc), conc_light, Vector3.ZERO, stairs)
		shell.mesh_box(Vector3(up_x1 - up_x0 - 0.06, 0.025, 0.05),
			Vector3((up_x0 + up_x1) * 0.5, top_y + 0.01, zc + STAIR_RUN * 0.5 - 0.04),
			steel, Vector3.ZERO, stairs)
	# Barana d'acer del tram superior (costat del passadís).
	var rail_x := up_x1 + 0.04
	for n in range(3, STAIR_UPPER_STEPS + 1, 4):
		var top_post := STAIR_LANDING_Y + float(n) * STAIR_RISE
		var zc := land_z1 + (float(n) - 0.5) * STAIR_RUN
		shell.mesh_box(Vector3(0.05, 0.92, 0.05), Vector3(rail_x, top_post + 0.46, zc), steel,
			Vector3.ZERO, stairs)
	var rail_mid_z := land_z1 + float(STAIR_UPPER_STEPS) * STAIR_RUN * 0.5
	var rail_mid_y := STAIR_LANDING_Y + float(STAIR_UPPER_STEPS) * 0.5 * STAIR_RISE + 0.86
	shell.mesh_box(Vector3(0.06, 0.06, float(STAIR_UPPER_STEPS) * STAIR_RUN + 0.18),
		Vector3(rail_x, rail_mid_y, rail_mid_z), steel,
		Vector3(deg_to_rad(-27.9), 0.0, 0.0), stairs)
	# Replà superior a y = 7,0, que dona al portal fosc del pis (banda oest).
	shell.solid_box(Vector3(1.56, 0.24, 0.82),
		Vector3((STAIR_LANE_WEST.x + STAIR_LANE_WEST.y) * 0.5, 6.88, 6.95),
		conc, Vector3.ZERO, stairs)

	# --- Fossa i paret de la planta 1 per sobre de la llosa (y 7..10,7) ---
	_build_shaft(shell, stairs, conc_dark)
	# Llum d'emergència vermella i freda dins la caixa d'escales.
	var emerg := OmniLight3D.new()
	emerg.position = Vector3(-5.55, 5.25, 2.2)
	emerg.light_color = Color(1.0, 0.26, 0.16)
	emerg.light_energy = 1.45
	emerg.omni_range = 9.5
	stairs.add_child(emerg)
	if flicker_lights != null and flicker_base != null:
		flicker_lights.append(emerg)
		flicker_base.append(1.85)
	shell.mesh_box(Vector3(0.26, 0.10, 0.26), Vector3(-5.55, 6.2, 2.2), shell._emergency_mat, Vector3.ZERO, stairs)
	shell.mesh_box(Vector3(0.05, 1.0, 0.05), Vector3(-5.55, 6.75, 2.2), steel, Vector3.ZERO, stairs)
	# Llum freda de replà a la paret nord perquè es vegi el tram superior.
	shell.mesh_box(Vector3(0.90, 0.12, 0.08), Vector3(-6.23, 4.12, -2.04), shell._metal_mat, Vector3.ZERO, stairs)
	shell.mesh_box(Vector3(0.78, 0.07, 0.05), Vector3(-6.23, 4.12, -1.98), shell._cold_light_mat, Vector3.ZERO, stairs)
	var landing_light := OmniLight3D.new()
	landing_light.position = Vector3(-6.23, 3.95, -1.2)
	landing_light.light_color = Color(0.78, 0.89, 0.85)
	landing_light.light_energy = 2.6
	landing_light.omni_range = 9.0
	stairs.add_child(landing_light)


static func _build_shaft(shell: HospitalShell, parent: Node3D, mat: Material) -> void:
	var y0 := 6.96
	var h := SHAFT_TOP_Y - y0
	var cy := y0 + h * 0.5
	# Paret oest i est de la fossa per sobre de la llosa (de x -8,07 a -7,79 i
	# de -4,66 a -4,38). Nord i sud tanquen l'ample interior per no compartir
	# cares als cantons.
	shell.solid_box(Vector3(0.28, h, 9.94), Vector3(-7.93, cy, 2.60), mat, Vector3.ZERO, parent)
	shell.solid_box(Vector3(0.28, h, 9.94), Vector3(-4.52, cy, 2.60), mat, Vector3.ZERO, parent)
	# Paret nord (interior z -2,09..-2,37), entre les cares interiors est-oest.
	shell.solid_box(Vector3(3.13, h, 0.28), Vector3(-6.225, cy, -2.23), mat, Vector3.ZERO, parent)
	# Paret sud amb el portal fosc de la planta 1 (banda oest, y 7..9,2).
	var portal_x0 := -7.45
	var portal_x1 := -6.20
	var portal_top := 9.2
	var south_z := 7.43
	shell.solid_box(Vector3(portal_x0 - (-7.79), h, 0.28),
		Vector3((-7.79 + portal_x0) * 0.5, cy, south_z), mat, Vector3.ZERO, parent)
	shell.solid_box(Vector3(-4.66 - portal_x1, h, 0.28),
		Vector3((portal_x1 - 4.66) * 0.5, cy, south_z), mat, Vector3.ZERO, parent)
	shell.solid_box(Vector3(portal_x1 - portal_x0, SHAFT_TOP_Y - portal_top, 0.28),
		Vector3((portal_x0 + portal_x1) * 0.5, (portal_top + SHAFT_TOP_Y) * 0.5, south_z),
		mat, Vector3.ZERO, parent)
	# Fons fosc del portal (la planta 1 no es construeix) i tap de la fossa.
	var portal_x := (portal_x0 + portal_x1) * 0.5
	shell.mesh_box(Vector3(1.34, 2.18, 0.08), Vector3(portal_x, 8.1, 7.60), shell._dark_mat, Vector3.ZERO, parent)
	shell.mesh_box(Vector3(3.86, 0.24, 10.02), Vector3(-6.23, SHAFT_TOP_Y + 0.12, 2.60),
		mat, Vector3.ZERO, parent)
	# Mà d'acer i llinda de l'obertura superior.
	shell.mesh_box(Vector3(1.34, 0.06, 0.06), Vector3(portal_x, portal_top, 7.28), shell._steel_dark_mat, Vector3.ZERO, parent)


# ============================================================================
#  Bateria de dos ascensors espatllats
# ============================================================================

static func _build_elevators(shell: HospitalShell, root: Node3D) -> void:
	var bank := Node3D.new()
	bank.name = "Ascensores"
	root.add_child(bank)
	var conc: Material = shell._concrete_dark_mat
	var conc_wall: Material = shell._concrete_mat
	var steel: Material = shell._steel_dark_mat
	var metal: Material = shell._metal_mat
	var rust: Material = shell._rust_mat
	var dark: Material = shell._dark_mat
	var front_x := ELEV_X
	var half := ELEV_THICK * 0.5
	var top := ELEV_TOP_Y
	var door_h := ELEV_DOOR_H
	# Frontissa del bloc: permòdols sencers i llindes sobre les dues portes.
	for span in [[ELEV_Z0, ELEV_GAPS[0].x], [ELEV_GAPS[0].y, ELEV_GAPS[1].x], [ELEV_GAPS[1].y, ELEV_Z1]]:
		var z0: float = span[0]
		var z1: float = span[1]
		shell.solid_box(Vector3(ELEV_THICK, top, z1 - z0),
			Vector3(front_x, top * 0.5, (z0 + z1) * 0.5), conc, Vector3.ZERO, bank)
	for gap in ELEV_GAPS:
		var g: Vector2 = gap
		var header_h := top - door_h
		shell.solid_box(Vector3(ELEV_THICK, header_h, g.y - g.x),
			Vector3(front_x, door_h + header_h * 0.5, (g.x + g.y) * 0.5), conc, Vector3.ZERO, bank)
		# Brancals i llinda d'acer de la porta, per davant del formigó.
		var frame_x := front_x - half - 0.045
		for zj in [g.x + 0.04, g.y - 0.04]:
			shell.mesh_box(Vector3(0.08, 2.33, 0.08),
				Vector3(frame_x, 1.165, float(zj)), steel, Vector3.ZERO, bank)
		shell.mesh_box(Vector3(0.08, 0.09, g.y - g.x + 0.14),
			Vector3(frame_x, door_h + 0.025, (g.x + g.y) * 0.5), steel, Vector3.ZERO, bank)
	# Tancaments laterals i fons de la fossa: la caixa sobreïx la paret x=8
	# (que `HospitalShell` obre al tram ELEVATOR_SHAFT_GAP) cap a l'ala est. Així
	# el fons fosc queda enrere i les cabines no es veuen estretes de dins.
	var cavity_x0 := front_x + half
	var dark_x := ELEV_BACK_X
	var panel_t := ELEV_BACK_PANEL
	var back_wall_x := dark_x + panel_t * 0.5
	var outer_back_x := back_wall_x + ELEV_BACK_WALL
	var corner_z := half
	for zside in [ELEV_Z0 + corner_z, ELEV_Z1 - corner_z]:
		shell.solid_box(Vector3(outer_back_x - cavity_x0, top, ELEV_THICK),
			Vector3((cavity_x0 + outer_back_x) * 0.5, top * 0.5, float(zside)),
			conc_wall, Vector3.ZERO, bank)
	var inner_z0 := ELEV_Z0 + ELEV_THICK
	var inner_z1 := ELEV_Z1 - ELEV_THICK
	shell.solid_box(Vector3(ELEV_BACK_WALL, top, inner_z1 - inner_z0),
		Vector3(back_wall_x + ELEV_BACK_WALL * 0.5, top * 0.5, (inner_z0 + inner_z1) * 0.5),
		conc_wall, Vector3.ZERO, bank)
	# Fons fosc interior, en un pla propi per darrere dels cables i portes.
	var back_h := 6.80 - 0.06
	shell.mesh_box(Vector3(panel_t, back_h, inner_z1 - inner_z0 - 0.04),
		Vector3(dark_x, 0.06 + back_h * 0.5, (inner_z0 + inner_z1) * 0.5),
		dark, Vector3.ZERO, bank)
	# Llosa fosca alta que tanca la part superior de la fossa (sostre de cabina).
	shell.mesh_box(Vector3(ELEV_BACK_X - cavity_x0 - 0.08, 0.08, inner_z1 - inner_z0 - 0.10),
		Vector3((cavity_x0 + ELEV_BACK_X) * 0.5, 4.2, (inner_z0 + inner_z1) * 0.5),
		dark, Vector3.ZERO, bank)
	# Portes i interiors de cada ascensor.
	_build_elevator_doors(shell, bank, 0, ELEV_GAPS[0], metal, steel, rust, dark)
	_build_elevator_doors(shell, bank, 1, ELEV_GAPS[1], metal, steel, rust, dark)
	# Placa de comandament entre les dues portes.
	var mid_z := (ELEV_GAPS[0].y + ELEV_GAPS[1].x) * 0.5
	var panel_x := front_x - half - 0.03
	shell.mesh_box(Vector3(0.05, 0.82, 0.42), Vector3(panel_x, 1.26, mid_z), steel, Vector3.ZERO, bank)
	shell.mesh_box(Vector3(0.025, 0.16, 0.26), Vector3(panel_x - 0.035, 1.50, mid_z), dark, Vector3.ZERO, bank)
	for dz in [-0.10, 0.10]:
		shell.mesh_cylinder(0.038, 0.035, Vector3(panel_x - 0.025, 1.32, mid_z + float(dz)),
			rust, Vector3(0.0, 0.0, deg_to_rad(90.0)), bank)
	shell.mesh_box(Vector3(0.02, 0.10, 0.09), Vector3(panel_x - 0.042, 1.72, mid_z),
		shell._emergency_mat, Vector3.ZERO, bank)
	# Cable despenjat de la placa.
	shell.mesh_cylinder(0.012, 0.62, Vector3(panel_x - 0.03, 0.64, mid_z + 0.12), dark,
		Vector3(0.18, 0.0, 0.10), bank)
	# Rètols de senyalització de l'edifici (castellà). L'estat espatllat dels
	# ascensors es veu a les portes, als cables i a la placa morta; no cal
	# cap cartell que ho digui.
	shell.add_wall_label("ASCENSOR 1", Vector3(6.81, 2.64, 1.75), -PI * 0.5, 12)
	shell.add_wall_label("ASCENSOR 2", Vector3(6.81, 2.64, 5.65), -PI * 0.5, 12)
	shell.add_wall_label("PLANTA 0", Vector3(6.81, 1.98, mid_z), -PI * 0.5, 12)
	_build_directory(shell, bank)


static func _build_elevator_doors(shell: HospitalShell, bank: Node3D, index: int,
		gap: Vector2, metal: Material, steel: Material, rust: Material, dark: Material) -> void:
	var x := ELEV_X - 0.07
	var door_y := 0.02
	var door_h := ELEV_DOOR_H - 0.02
	var zc := (gap.x + gap.y) * 0.5
	var cable_x := ELEV_BACK_X - 0.16
	if index == 0:
		# Portes forçades: fulla esquerra recollida i fulla dreta a mitges, amb
		# la fossa fosca i els cables a la vista.
		var left_w := 0.27
		var right_w := 0.72
		shell.mesh_box(Vector3(0.07, door_h, left_w),
			Vector3(x, door_y + door_h * 0.5, gap.x + 0.03 + left_w * 0.5), metal, Vector3.ZERO, bank)
		shell.mesh_box(Vector3(0.07, door_h, right_w),
			Vector3(x, door_y + door_h * 0.5, gap.y - 0.03 - right_w * 0.5), metal, Vector3.ZERO, bank)
		shell.mesh_box(Vector3(0.02, 0.09, 0.52), Vector3(x - 0.04, 1.18, zc - 0.05),
			shell._paint_yellow_mat, Vector3(deg_to_rad(12.0), 0.0, 0.0), bank)
		for dz in [-0.20, 0.0, 0.20]:
			shell.mesh_cylinder(0.025, 4.18, Vector3(cable_x, 2.13, zc + float(dz)),
				rust, Vector3.ZERO, bank)
		shell.mesh_box(Vector3(0.24, 0.85, 0.42), Vector3(cable_x - 0.10, 1.72, zc + 0.42),
			metal, Vector3.ZERO, bank)
	else:
		# Portes encallades gairebé tancades (una fulla desplaçada uns cm).
		var left_w := 0.72
		var right_w := 0.70
		var tilt := deg_to_rad(0.8)
		shell.mesh_box(Vector3(0.07, door_h, left_w),
			Vector3(x, door_y + door_h * 0.5, gap.x + 0.03 + left_w * 0.5), metal,
			Vector3(0.0, 0.0, tilt), bank)
		shell.mesh_box(Vector3(0.07, door_h, right_w),
			Vector3(x + 0.015, door_y + door_h * 0.5, gap.y - 0.03 - right_w * 0.5), metal,
			Vector3(0.0, 0.0, -tilt), bank)
		# Dues tires grogues disposades en aspa, en plans x diferents perquè no
		# coincideixin les cares.
		var tape_specs := [[x - 0.050, 0.36], [x - 0.056, -0.36]]
		for spec in tape_specs:
			shell.mesh_box(Vector3(0.02, 0.10, 1.55), Vector3(float(spec[0]), 1.22, zc),
				shell._paint_yellow_mat, Vector3(deg_to_rad(float(spec[1]) * 55.0), 0.0, 0.0), bank)
		shell.mesh_box(Vector3(0.02, 0.16, 0.10), Vector3(x - 0.045, 1.80, zc - 0.20), dark, Vector3.ZERO, bank)


static func _build_directory(shell: HospitalShell, bank: Node3D) -> void:
	var plaque := Node3D.new()
	plaque.name = "DirectorioPlantas"
	plaque.position = Vector3(6.79, 4.86, 3.75)
	plaque.rotation.y = -PI * 0.5
	bank.add_child(plaque)
	shell.mesh_box(Vector3(3.50, 1.26, 0.06), Vector3(0.0, 0.0, 0.0), shell._steel_dark_mat, Vector3.ZERO, plaque)
	shell.mesh_box(Vector3(3.38, 1.14, 0.02), Vector3(0.0, 0.0, 0.04), shell._dark_mat, Vector3.ZERO, plaque)
	for sx in [-1.62, 1.62]:
		for sy in [-0.50, 0.50]:
			shell.mesh_cylinder(0.028, 0.02, Vector3(sx, sy, 0.06), shell._metal_mat,
				Vector3(PI * 0.5, 0.0, 0.0), plaque)
	if SignLibrary.make_face(plaque, "DIRECTORIO", Vector2(3.38, 1.14), Vector3(0.0, 0.0, 0.072),
			"hospital_dir", {"name": "CaraDirectori"}) != null:
		return
	var label := Label3D.new()
	label.shaded = true
	label.text = "DIRECTORIO\nPLANTA 0  URGENCIAS · QUIRÓFANO · CONSULTAS · FARMACIA\nPLANTA 1  LABORATORIOS · RADIOLOGÍA\nPLANTA 2  HOSPITALIZACIÓN\nPLANTA 3  ADMINISTRACIÓN"
	label.font_size = 24
	label.pixel_size = 0.0042
	label.modulate = Color(0.90, 0.86, 0.72)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.outline_size = 2
	label.outline_modulate = Color(0.02, 0.02, 0.02)
	label.position = Vector3(0.0, 0.0, 0.07)
	plaque.add_child(label)

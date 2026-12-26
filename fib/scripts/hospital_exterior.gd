class_name HospitalExterior
extends RefCounted
## Segona passada de l'exterior Brutalista de l'Hospital General (El Raso):
## façanes nord i est més treballades (finestres de cinta, brise-soleil,
## franges de forjat, moll de càrrega, conductes, reixes, baixants i canonades)
## i equip de coberta (climatitzadores, conductes i ventiladors).

const MANSION_ASSETS := preload("res://scripts/mansion_assets.gd")


static func build_north_east(host: Node, hospital: Node3D, cx: float, cz: float,
		w: float, d: float, h: float, gy: float) -> void:
	var conc: Material = host._mat("brut_concrete")
	var conc_dark: Material = host._mat("brut_concrete_dark")
	var conc_light: Material = host._mat("brut_concrete_light")
	var steel: Material = host._mat("brut_steel")
	var rust: Material = host._mat("brut_rust")
	var dark: Material = host._mat("dark")
	var red: Material = host._mat("red")
	var z_n: float = cz - d * 0.5
	var x_e: float = cx + w * 0.5
	var rows := [2.75, 6.35, 9.95, 13.55]

	# --- FAÇANA NORD: finestres de cinta, bandes de forjat i brise-soleil ---
	var offsets := [-23.1, -16.5, -9.9, -3.3, 3.3, 9.9, 16.5, 23.1]
	for floor in range(4):
		var y: float = rows[floor]
		for off in offsets:
			if (floor == 0 or floor == 1) and (off == -9.9 or off == -3.3):
				continue  # moll de càrrega i rètol de serveis
			if floor == 0 and off == 9.9:
				continue  # porta de servei de la façana nord
			MANSION_ASSETS.spawn_hospital(hospital, "strip_window",
				Vector3(cx + float(off), y, z_n - 0.02), 180.0)
	for band_y in [4.70, 8.30, 11.90]:
		host._mesh_box(Vector3(w + 0.55, 0.34, 0.55),
			Vector3(cx, band_y, z_n - 0.24), conc_dark, Vector3.ZERO, hospital)
	for off in [-26.4, -19.8, -13.2, 6.6, 13.2, 19.8, 26.4]:
		host._mesh_box(Vector3(0.55, h + 0.5, 0.90),
			Vector3(cx + float(off), (h + 0.5) * 0.5 + 0.02, z_n - 0.25), conc_dark, Vector3.ZERO, hospital)

	# Moll de càrrega (nord-oest): plataforma, escala, porxo, persiana i rètol
	var dock_x := cx - 7.0
	host._solid_box(Vector3(10.0, 1.10, 4.0), Vector3(dock_x, 0.53, z_n - 1.98), conc,
		Vector3.ZERO, hospital)
	host._mesh_box(Vector3(10.4, 0.12, 4.2), Vector3(dock_x, 1.09, z_n - 1.98), conc_dark,
		Vector3.ZERO, hospital)
	for i in range(2):
		var sh := 0.37 * float(i + 1)
		host._solid_box(Vector3(0.95, sh, 2.4), Vector3(cx - 12.25 - float(i) * 0.85, sh * 0.5 - 0.01, z_n - 2.1),
			conc_light, Vector3.ZERO, hospital)
	# Persiana metàl·lica enrollable
	host._mesh_box(Vector3(5.6, 3.7, 0.18), Vector3(dock_x, 1.84, z_n - 0.04), dark, Vector3.ZERO, hospital)
	for i in range(11):
		host._mesh_box(Vector3(5.35, 0.07, 0.07), Vector3(dock_x, 0.28 + float(i) * 0.31, z_n - 0.15),
			steel, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(5.95, 0.40, 0.34), Vector3(dock_x, 3.92, z_n - 0.13), steel, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(9.2, 0.36, 2.7), Vector3(dock_x, 4.28, z_n - 1.20), conc, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(9.5, 0.10, 2.9), Vector3(dock_x, 4.51, z_n - 1.20), conc_dark, Vector3.ZERO, hospital)
	for px in [dock_x - 4.25, dock_x + 4.25]:
		host._solid_box(Vector3(0.46, 2.98, 0.46), Vector3(px, 2.59, z_n - 2.25), conc_dark,
			Vector3.ZERO, hospital)
		host._mesh_box(Vector3(0.58, 0.10, 0.58), Vector3(px, 1.14, z_n - 2.25), conc_light, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(1.3, 0.18, 0.10), Vector3(dock_x - 2.0, 5.25, z_n - 0.06), red, Vector3.ZERO, hospital)
	host._add_sign("SERVICIOS GENERALES", Vector3(dock_x, gy + 5.8, z_n - 0.005), PI, 26,
		Color(0.86, 0.84, 0.74))
	# Càrrega al moll: palets, caixa i bidons
	MANSION_ASSETS.spawn_hospital(hospital, "pallet", Vector3(dock_x - 3.0, 1.10, z_n - 2.0), 4.0)
	MANSION_ASSETS.spawn_hospital(hospital, "pallet", Vector3(dock_x + 1.8, 1.10, z_n - 1.9), -76.0)
	MANSION_ASSETS.spawn_hospital(hospital, "crate", Vector3(dock_x + 3.7, 1.10, z_n - 2.4), 14.0)
	MANSION_ASSETS.spawn_hospital(hospital, "drum", Vector3(cx - 0.9, 0.0, z_n - 1.5), 20.0)
	MANSION_ASSETS.spawn_hospital(hospital, "drum", Vector3(cx - 0.2, 0.0, z_n - 2.4), -35.0)
	MANSION_ASSETS.spawn_hospital(hospital, "pallet", Vector3(cx - 15.6, 0.0, z_n - 2.1), -12.0)

	# Porta de servei i porxo a la banda est de la façana nord
	var sd_x := cx + 10.0
	host._mesh_box(Vector3(1.6, 2.5, 0.16), Vector3(sd_x, 1.24, z_n - 0.04), steel, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(1.75, 0.08, 0.20), Vector3(sd_x, 2.56, z_n - 0.10), conc_dark, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(0.10, 0.22, 0.10), Vector3(sd_x + 0.55, 1.2, z_n - 0.15), rust, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(2.6, 0.26, 1.7), Vector3(sd_x, 2.95, z_n - 0.78), conc, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(2.8, 0.09, 1.85), Vector3(sd_x, 3.12, z_n - 0.78), conc_dark, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(2.0, 0.18, 1.3), Vector3(sd_x, 0.07, z_n - 0.62), conc_light, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(0.16, 0.16, 0.10), Vector3(sd_x, 3.34, z_n - 0.84), host._mat("emissive"), Vector3.ZERO, hospital)

	# Serveis exposats a la façana nord: conducte rectangular, reixes i baixants
	host._mesh_box(Vector3(22.0, 0.72, 0.50), Vector3(cx + 12.0, 8.05, z_n - 0.22), steel, Vector3.ZERO, hospital)
	for bx in range(-22, 23, 3):
		host._mesh_box(Vector3(0.08, 0.82, 0.56), Vector3(cx + 12.0 + float(bx), 8.05, z_n - 0.24),
			conc_dark, Vector3.ZERO, hospital)
	for lx in [cx - 16.5, cx + 9.9]:
		host._mesh_box(Vector3(3.2, 1.35, 0.06), Vector3(lx, 15.15, z_n - 0.05), dark, Vector3.ZERO, hospital)
		for i in range(6):
			host._mesh_box(Vector3(3.0, 0.09, 0.05), Vector3(lx, 14.62 + float(i) * 0.2, z_n - 0.10),
				steel, Vector3.ZERO, hospital)
	for dx in [cx - 29.2, cx + 22.6]:
		host._mesh_cylinder(0.11, 15.6, Vector3(dx, 7.78, z_n - 0.06), steel, Vector3.ZERO, hospital)
		for by in [2.2, 5.6, 9.0, 12.4]:
			host._mesh_box(Vector3(0.34, 0.08, 0.08), Vector3(dx, by, z_n - 0.05), conc_dark, Vector3.ZERO, hospital)
	# Taques de formigó despellofat i humitat a la base de la façana nord
	for wx in [cx - 26.0, cx - 1.0, cx + 16.0]:
		host._mesh_box(Vector3(2.1, 1.5, 0.04), Vector3(wx, 1.55, z_n - 0.03), conc_dark, Vector3.ZERO, hospital)
		host._mesh_box(Vector3(1.2, 0.85, 0.045), Vector3(wx + 0.3, 1.1, z_n - 0.04), conc_light, Vector3.ZERO, hospital)
		for k in range(2):
			host._mesh_box(Vector3(0.07, 1.5, 0.035), Vector3(wx - 0.5 + float(k) * 0.9, 0.85, z_n - 0.05),
				rust, Vector3.ZERO, hospital)

	# --- FAÇANA EST: finestres, brise-soleil, franges, conductes i porta ---
	var ez := [-91.0, -84.9]
	for floor in range(4):
		if floor == 0:
			MANSION_ASSETS.spawn_hospital(hospital, "strip_window",
				Vector3(x_e + 0.02, rows[floor], ez[0]), 90.0)
			continue
		for zc in ez:
			MANSION_ASSETS.spawn_hospital(hospital, "strip_window",
				Vector3(x_e + 0.02, rows[floor], zc), 90.0)
	for band_y in [4.70, 8.30, 11.90]:
		host._mesh_box(Vector3(0.55, 0.34, d + 0.55), Vector3(x_e + 0.24, band_y, cz),
			conc_dark, Vector3.ZERO, hospital)
	for fz in [-95.6, -88.0, -81.55]:
		host._mesh_box(Vector3(0.90, h + 0.5, 0.55),
			Vector3(x_e + 0.20, (h + 0.5) * 0.5 + 0.02, fz),
			conc_dark, Vector3.ZERO, hospital)
	# Conducte vertical galvanitzat i baixants
	host._mesh_box(Vector3(0.70, h - 0.4, 0.90), Vector3(x_e + 0.26, h * 0.5, -82.05), steel, Vector3.ZERO, hospital)
	for by in [1.4, 4.4, 7.4, 10.4, 13.4]:
		host._mesh_box(Vector3(0.74, 0.09, 1.0), Vector3(x_e + 0.32, by, -82.05), conc_dark, Vector3.ZERO, hospital)
	for dz in [-95.0, -89.6]:
		host._mesh_cylinder(0.11, 15.6, Vector3(x_e + 0.06, 7.78, dz), steel, Vector3.ZERO, hospital)
		for by in [2.4, 6.0, 9.6, 13.2]:
			host._mesh_box(Vector3(0.30, 0.08, 0.08), Vector3(x_e + 0.05, by, dz), conc_dark, Vector3.ZERO, hospital)
	# Porta de servei est i petita marquesina
	var edz := -85.0
	host._mesh_box(Vector3(0.16, 2.5, 1.5), Vector3(x_e + 0.04, 1.24, edz), steel, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(0.20, 0.08, 1.65), Vector3(x_e + 0.08, 2.56, edz), conc_dark, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(1.5, 0.24, 2.4), Vector3(x_e + 0.75, 2.92, edz), conc, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(0.10, 0.18, 1.2), Vector3(x_e + 0.08, 3.30, edz), host._mat("emissive"), Vector3.ZERO, hospital)
	# Reixa de ventilació alta i taques de formigó despellofat
	host._mesh_box(Vector3(0.06, 1.35, 3.2), Vector3(x_e + 0.05, 15.15, -88.0), dark, Vector3.ZERO, hospital)
	for i in range(6):
		host._mesh_box(Vector3(0.05, 0.09, 3.0), Vector3(x_e + 0.10, 14.62 + float(i) * 0.2, -88.0),
			steel, Vector3.ZERO, hospital)
	for wz in [-93.5, -82.5]:
		host._mesh_box(Vector3(0.04, 1.5, 2.1), Vector3(x_e + 0.02, 1.55, wz), conc_dark, Vector3.ZERO, hospital)
		host._mesh_box(Vector3(0.045, 0.85, 1.2), Vector3(x_e + 0.03, 1.1, wz), conc_light, Vector3.ZERO, hospital)
		host._mesh_box(Vector3(0.035, 1.5, 0.07), Vector3(x_e + 0.04, 0.85, wz + 0.4), rust, Vector3.ZERO, hospital)
	# Muntacàrregues/escales d'acer exterior a l'angle nord-est (silueta)
	for by in range(1, 16, 2):
		host._mesh_box(Vector3(0.75, 0.05, 0.05), Vector3(x_e + 0.35, float(by), -95.0), steel, Vector3.ZERO, hospital)
	for rz in [-95.5, -94.5]:
		host._mesh_box(Vector3(0.05, 15.8, 0.05), Vector3(x_e + 0.62, 7.9, rz), steel, Vector3.ZERO, hospital)

	# --- COBERTA: climatitzadors, conductes i ventiladors addicionals ---
	for spec in [
		[Vector3(cx - 24.5, h + 0.90, cz - 4.2), 4.5, 1.8, 2.7],
		[Vector3(cx - 24.5, h + 0.90, cz - 8.8), 4.5, 1.8, 2.7],
		[Vector3(cx + 10.2, h + 0.85, cz - 8.4), 3.8, 1.7, 2.4],
	]:
		var cpos: Vector3 = spec[0]
		var cw: float = spec[1]
		var ch: float = spec[2]
		var cd: float = spec[3]
		host._mesh_box(Vector3(cw, ch, cd), cpos, conc, Vector3.ZERO, hospital)
		host._mesh_box(Vector3(cw + 0.18, 0.12, cd + 0.18), cpos + Vector3(0, ch * 0.5 + 0.02, 0),
			conc_dark, Vector3.ZERO, hospital)
		for fx in [-cw * 0.25, cw * 0.25]:
			host._mesh_cylinder(cw * 0.19, 0.20, cpos + Vector3(fx, ch * 0.5 + 0.16, 0),
				steel, Vector3.ZERO, hospital)
			host._mesh_cylinder(cw * 0.15, 0.06, cpos + Vector3(fx, ch * 0.5 + 0.27, 0),
				dark, Vector3.ZERO, hospital)
		for gy_i in range(3):
			host._mesh_box(Vector3(cw * 0.7, 0.05, 0.05),
				cpos + Vector3(0, -ch * 0.2 + float(gy_i) * 0.18, -cd * 0.5 - 0.04), conc_dark, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(11.5, 0.55, 0.85), Vector3(cx - 20.5, h + 0.28, cz - 1.2), steel, Vector3.ZERO, hospital)
	host._mesh_box(Vector3(0.85, 0.55, 5.0), Vector3(cx - 14.8, h + 0.28, cz - 3.5), steel, Vector3.ZERO, hospital)
	for bx in range(0, 6):
		host._mesh_box(Vector3(0.10, 0.62, 0.92), Vector3(cx - 25.5 + float(bx) * 2.0, h + 0.28, cz - 1.2),
			conc_dark, Vector3.ZERO, hospital)

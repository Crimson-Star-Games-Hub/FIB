class_name FactoryShell
extends FactoryBuilder
## Arquitectura Brutalista/Racionalista de les tres fàbriques bessones d'El
## Raso: nau de formigó i totxo amb coberta en dent de serra, encavallades i
## corretges d'acer, finestres altes amb fusteria metàl·lica, sòcol pintat
## escrostonat, sostres tècnics a la franja de serveis, conductes i canonades
## exposades, persiana metàl·lica al moll i rètols de placa d'acer.

const X_HALF := FactoryLayout.X_HALF
const Z_HALF := FactoryLayout.Z_HALF
const FLOOR_H := FactoryLayout.FLOOR_H
const WALL_T := FactoryLayout.WALL_T
const SERVICE_Z := FactoryLayout.SERVICE_Z
const ENTRANCE_X := FactoryLayout.ENTRANCE_X
const DOOR_W := FactoryLayout.DOOR_W
const DOOR_H := FactoryLayout.DOOR_H
const DOCK_W := FactoryLayout.DOCK_W
const DOCK_H := FactoryLayout.DOCK_H
const INNER_DOOR_W := FactoryLayout.INNER_DOOR_W
const INNER_DOOR_H := FactoryLayout.INNER_DOOR_H
const OFFICE_X := FactoryLayout.OFFICE_X
const VESTIDOR_X := FactoryLayout.VESTIDOR_X
const TECH_X := FactoryLayout.TECH_X
const OFFICE_DOOR_X := FactoryLayout.OFFICE_DOOR_X
const VESTIDOR_DOOR_X := FactoryLayout.VESTIDOR_DOOR_X
const TECH_DOOR_X := FactoryLayout.TECH_DOOR_X

const SERVICE_H := 3.6
const BAYS := 5
const ROOF_ANGLE_DEG := 18.0
## Marge al voltant dels marcs de porta perquè el sòcol i les juntes no els
## trepitgin ni quedin flotant dins de les obertures.
const DOOR_FRAME_CLEARANCE := 0.16
const DOCK_FRAME_CLEARANCE := 0.20

var theme: String = "conserves"


func _init(root: Node3D = null, theme_name: String = "conserves") -> void:
	super._init(root)
	theme = theme_name


# ============================================================================
#  Solera de formigó
# ============================================================================

func build_floor() -> void:
	var root := Node3D.new()
	root.name = "Terra"
	scene_root.add_child(root)
	solid_box(Vector3(X_HALF * 2.0, 0.4, Z_HALF * 2.0), Vector3(0.0, -0.2, 0.0),
		mat("concrete"), Vector3.ZERO, root)
	# Juntes de dilatació formant lloses de 5 m (cotes diferents perquè no
	# coincideixin als creuaments).
	for z in [-5.0, 0.0, 5.0]:
		mesh_box(Vector3(X_HALF * 2.0 - 0.4, 0.012, 0.07),
			Vector3(0.0, 0.0065, z), mat("concrete_dark"), Vector3.ZERO, root)
	for x in [-10.0, -5.0, 0.0, 5.0, 10.0]:
		mesh_box(Vector3(0.07, 0.010, Z_HALF * 2.0 - 0.4),
			Vector3(x, 0.006, 0.0), mat("concrete_dark"), Vector3.ZERO, root)
	# Pegats humits, formigó fosc i olis.
	for spec in [
		[Vector3(-9.0, 0.0, 4.0), Vector3(4.0, 0.012, 3.0), "concrete_dark"],
		[Vector3(5.0, 0.0, 7.0), Vector3(5.0, 0.012, 2.2), "concrete_wet"],
		[Vector3(11.0, 0.0, -1.0), Vector3(2.4, 0.012, 4.0), "concrete_dark"],
		[Vector3(-11.5, 0.0, -7.2), Vector3(2.2, 0.012, 1.4), "concrete_dark"],
		[Vector3(-5.8, 0.0, 1.0), Vector3(3.2, 0.012, 2.0), "concrete_wet"],
	]:
		mesh_box(spec[1], spec[0] + Vector3(0, 0.008, 0), mat(String(spec[2])),
			Vector3.ZERO, root)
	# Canaleta de desguàs de la nau amb reixes metàl·liques.
	for i in range(8):
		var z := -3.4 + float(i) * 1.65
		mesh_box(Vector3(0.34, 0.012, 1.35), Vector3(11.6, 0.01, z), mat("iron"), Vector3.ZERO, root)
		for k in range(4):
			mesh_box(Vector3(0.26, 0.01, 0.035), Vector3(11.6, 0.022, z - 0.48 + float(k) * 0.32),
				mat("dark"), Vector3.ZERO, root)
	# Franja groga de circulació i línies del moll.
	for spec in [
		[Vector3(X_HALF - 1.3, 0.014, 2.4), Vector3(0.12, 0.012, 13.6)],
		[Vector3(-3.6, 0.014, -7.2), Vector3(0.10, 0.012, 4.2)],
		[Vector3(3.6, 0.014, -7.2), Vector3(0.10, 0.012, 4.2)],
	]:
		mesh_box(spec[1], spec[0], mat("hazard"), Vector3.ZERO, root)
	# Tolls d'oli i aigua.
	puddle(Vector3(-9.0, 0.0, 4.2), Vector3(2.6, 0.012, 1.5), root, "puddle")
	puddle(Vector3(6.5, 0.0, 8.1), Vector3(1.9, 0.012, 1.1), root, "concrete_wet")
	puddle(Vector3(8.0, 0.0, -1.2), Vector3(1.7, 0.012, 1.0), root, "puddle")
	puddle(Vector3(-9.8, 0.0, 7.6), Vector3(1.4, 0.012, 0.9), root, "puddle")


# ============================================================================
#  Murs exteriors amb obertures, persiana del moll i finestres altes
# ============================================================================

func build_outer_walls() -> void:
	var root := Node3D.new()
	root.name = "MursExteriors"
	scene_root.add_child(root)
	# Mur oest de totxo, est de formigó, sud de formigó fosc.
	solid_box(Vector3(WALL_T, FLOOR_H, Z_HALF * 2.0),
		Vector3(-X_HALF, FLOOR_H * 0.5, 0.0), mat("brick"), Vector3.ZERO, root)
	solid_box(Vector3(WALL_T, FLOOR_H + 2.2, Z_HALF * 2.0),
		Vector3(X_HALF, (FLOOR_H + 2.2) * 0.5, 0.0), mat("concrete"), Vector3.ZERO, root)
	solid_box(Vector3(X_HALF * 2.0 - WALL_T, FLOOR_H, WALL_T),
		Vector3(0.0, FLOOR_H * 0.5, Z_HALF), mat("concrete_dark"), Vector3.ZERO, root)
	# Mur nord amb l'obertura de la porta i la del moll de càrrega.
	var entrance_lo := ENTRANCE_X - DOOR_W * 0.5
	var entrance_hi := ENTRANCE_X + DOOR_W * 0.5
	var dock_lo := -DOCK_W * 0.5
	var dock_hi := DOCK_W * 0.5
	for seg in [
		Vector2(-X_HALF + WALL_T * 0.5, entrance_lo),
		Vector2(entrance_hi, dock_lo),
		Vector2(dock_hi, X_HALF - WALL_T * 0.5),
	]:
		var width: float = seg.y - seg.x
		if width <= 0.01:
			continue
		solid_box(Vector3(width, FLOOR_H, WALL_T),
			Vector3((seg.x + seg.y) * 0.5, FLOOR_H * 0.5, -Z_HALF),
			mat("brick_dark"), Vector3.ZERO, root)
	# Llindes de formigó.
	solid_box(Vector3(DOOR_W, FLOOR_H - DOOR_H, WALL_T),
		Vector3(ENTRANCE_X, DOOR_H + (FLOOR_H - DOOR_H) * 0.5, -Z_HALF),
		mat("concrete_dark"), Vector3.ZERO, root)
	solid_box(Vector3(DOCK_W, FLOOR_H - DOCK_H, WALL_T),
		Vector3(0.0, DOCK_H + (FLOOR_H - DOCK_H) * 0.5, -Z_HALF),
		mat("concrete_dark"), Vector3.ZERO, root)
	# Persiana metàl·lica tancada del moll amb guies, slats i capçal.
	var door_z := -Z_HALF + 0.16
	solid_box(Vector3(DOCK_W, DOCK_H, 0.18), Vector3(0.0, DOCK_H * 0.5, door_z),
		mat("metal"), Vector3.ZERO, root)
	for i in range(16):
		var y := 0.22 + float(i) * 0.36
		mesh_box(Vector3(DOCK_W - 0.16, 0.045, 0.035),
			Vector3(0.0, y, door_z + 0.11), mat("rust") if i % 3 == 0 else mat("galvanized"),
			Vector3.ZERO, root)
	for sx in [-DOCK_W * 0.5 + 0.05, DOCK_W * 0.5 - 0.05]:
		mesh_box(Vector3(0.16, DOCK_H + 0.10, 0.24), Vector3(sx, DOCK_H * 0.5, door_z + 0.08),
			mat("galvanized"), Vector3.ZERO, root)
	mesh_box(Vector3(DOCK_W + 0.30, 0.34, 0.34), Vector3(0.0, DOCK_H + 0.18, door_z + 0.05),
		mat("metal"), Vector3.ZERO, root)
	mesh_box(Vector3(DOCK_W, 0.16, 0.04), Vector3(0.0, 0.12, door_z + 0.14),
		mat("hazard"), Vector3.ZERO, root)
	# Marc d'acer de la porta d'entrada (llinda entre els brancals).
	var entrance_post_h := DOOR_H + 0.2
	for sx in [ENTRANCE_X - DOOR_W * 0.5 - 0.12, ENTRANCE_X + DOOR_W * 0.5 + 0.12]:
		mesh_box(Vector3(0.18, entrance_post_h - 0.005, 0.26),
			Vector3(sx, 0.005 + (entrance_post_h - 0.005) * 0.5, -Z_HALF + 0.18),
			mat("galvanized"), Vector3.ZERO, root)
	mesh_box(Vector3(DOOR_W + 0.06, 0.18, 0.26),
		Vector3(ENTRANCE_X, DOOR_H + 0.1, -Z_HALF + 0.18),
		mat("galvanized"), Vector3.ZERO, root)
	# Finestres altes de la façana nord, amb fusteria d'acer i vidres bruts.
	for i in range(4):
		var x: float = [-11.5, -7.5, 7.5, 11.5][i]
		high_window(Vector3(x, 7.3, -Z_HALF + 0.26), 0.0, 1.85, 2.05, i)
	# Finestres altes de la paret sud i dels murs est/oest.
	for i in range(3):
		var x: float = [-8.0, 0.0, 8.0][i]
		high_window(Vector3(x, 7.85, Z_HALF - 0.26), PI, 3.8, 1.75, i + 4)
	for i in range(2):
		var z: float = [-0.5, 4.8][i]
		high_window(Vector3(X_HALF - 0.26, 7.6, z), -PI * 0.5, 3.0, 1.8, i + 2)
		high_window(Vector3(-X_HALF + 0.26, 7.6, z), PI * 0.5, 3.0, 1.8, i + 1)


## Finestra alta industrial amb marc d'acer, travesses i vidres (algun de trencat).
func high_window(pos: Vector3, yaw: float, width: float, height: float, broken_seed: int) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	scene_root.add_child(root)
	var hw := width * 0.5
	var hh := height * 0.5
	# Marc exterior i vidre de fons
	mesh_box(Vector3(width + 0.26, height + 0.26, 0.14), Vector3(0, 0, -0.02), mat("concrete_dark"),
		Vector3.ZERO, root)
	mesh_box(Vector3(width + 0.10, height + 0.10, 0.16), Vector3(0, 0, 0.02), mat("iron"),
		Vector3.ZERO, root)
	for sy in [-hh, 0.0, hh]:
		mesh_box(Vector3(width + 0.06, 0.07, 0.19), Vector3(0, sy, 0.045), mat("iron"), Vector3.ZERO, root)
	for sx in [-hw, 0.0, hw]:
		mesh_box(Vector3(0.07, height + 0.04, 0.20), Vector3(sx, 0, 0.055), mat("iron"), Vector3.ZERO, root)
	var cols := 2
	var rows := 2
	var cw := width / float(cols)
	var ch := height / float(rows)
	for ix in range(cols):
		for iy in range(rows):
			var cx := -hw + cw * (float(ix) + 0.5)
			var cy := -hh + ch * (float(iy) + 0.5)
			if (ix * 5 + iy * 3 + broken_seed * 7) % 11 == 0:
				# Vidre trencat: només un tros de vidre a la cantonada
				mesh_box(Vector3(cw * 0.46, ch * 0.34, 0.025), Vector3(cx - cw * 0.2, cy - ch * 0.24, 0.055),
					mat("glass"), Vector3(0.0, 0.0, 0.28), root)
			else:
				mesh_box(Vector3(cw - 0.08, ch - 0.08, 0.025), Vector3(cx, cy, 0.055),
					mat("glass"), Vector3.ZERO, root)


# ============================================================================
#  Franja de serveis: particions, portes i sostres tècnics
# ============================================================================

func build_service_walls() -> void:
	var root := Node3D.new()
	root.name = "Serveis"
	scene_root.add_child(root)
	# Paret de serveis (z = -5) amb tres portes i l'obertura del moll.
	var gaps: Array = [
		Vector2(OFFICE_DOOR_X - INNER_DOOR_W * 0.5, OFFICE_DOOR_X + INNER_DOOR_W * 0.5),
		Vector2(VESTIDOR_DOOR_X - INNER_DOOR_W * 0.5, VESTIDOR_DOOR_X + INNER_DOOR_W * 0.5),
		Vector2(-DOCK_W * 0.5, DOCK_W * 0.5),
		Vector2(TECH_DOOR_X - INNER_DOOR_W * 0.5, TECH_DOOR_X + INNER_DOOR_W * 0.5),
	]
	var lo := -FactoryLayout.INNER_X + 0.002
	for gap in gaps:
		var width: float = gap.x - lo
		if width > 0.01:
			solid_box(Vector3(width, FLOOR_H, WALL_T),
				Vector3((lo + gap.x) * 0.5, FLOOR_H * 0.5, SERVICE_Z),
				mat("concrete"), Vector3.ZERO, root)
		lo = gap.y
	var tail: float = FactoryLayout.INNER_X - 0.002 - lo
	if tail > 0.01:
		solid_box(Vector3(tail, FLOOR_H, WALL_T),
			Vector3(lo + tail * 0.5, FLOOR_H * 0.5, SERVICE_Z),
			mat("concrete"), Vector3.ZERO, root)
	for x in [OFFICE_DOOR_X, VESTIDOR_DOOR_X, TECH_DOOR_X]:
		solid_box(Vector3(INNER_DOOR_W, FLOOR_H - INNER_DOOR_H, WALL_T),
			Vector3(x, INNER_DOOR_H + (FLOOR_H - INNER_DOOR_H) * 0.5, SERVICE_Z),
			mat("concrete"), Vector3.ZERO, root)
		add_door_frame(x, SERVICE_Z, INNER_DOOR_W, INNER_DOOR_H, root)
	solid_box(Vector3(DOCK_W, FLOOR_H - DOCK_H, WALL_T),
		Vector3(0.0, DOCK_H + (FLOOR_H - DOCK_H) * 0.5, SERVICE_Z),
		mat("concrete"), Vector3.ZERO, root)
	# Marc d'acer de la gran obertura del moll a la paret de serveis.
	var dock_post_h := DOCK_H - 0.005
	for sx in [-DOCK_W * 0.5 - 0.08, DOCK_W * 0.5 + 0.08]:
		mesh_box(Vector3(0.20, dock_post_h, 0.34), Vector3(sx, 0.005 + dock_post_h * 0.5, SERVICE_Z),
			mat("galvanized"), Vector3.ZERO, root)
	mesh_box(Vector3(DOCK_W - 0.04, 0.24, 0.34), Vector3(0.0, DOCK_H + 0.02, SERVICE_Z),
		mat("galvanized"), Vector3.ZERO, root)
	# Particions entre oficina, vestidor, moll i sala tècnica.
	var partition_lo := -Z_HALF + WALL_T * 0.5
	var partition_hi := SERVICE_Z - WALL_T * 0.5
	var partition_len := partition_hi - partition_lo
	for x in [OFFICE_X, VESTIDOR_X, TECH_X]:
		solid_box(Vector3(WALL_T, FLOOR_H, partition_len),
			Vector3(x, FLOOR_H * 0.5, partition_lo + partition_len * 0.5),
			mat("concrete_dark"), Vector3.ZERO, root)


func add_door_frame(x: float, z: float, width: float, height: float, parent: Node3D) -> void:
	var post_h := height + 0.14
	for sx in [-width * 0.5 - 0.08, width * 0.5 + 0.08]:
		mesh_box(Vector3(0.12, post_h - 0.005, 0.56),
			Vector3(x + sx, 0.005 + (post_h - 0.005) * 0.5, z), mat("galvanized"), Vector3.ZERO, parent)
	mesh_box(Vector3(width + 0.04, 0.12, 0.56),
		Vector3(x, height + 0.065, z), mat("galvanized"), Vector3.ZERO, parent)
	# Llinda d'acer interior, a una fondària diferent de la fusteria.
	mesh_box(Vector3(width - 0.06, 0.05, 0.40), Vector3(x, height + 0.01, z),
		mat("iron"), Vector3.ZERO, parent)


func build_service_ceilings() -> void:
	var root := Node3D.new()
	root.name = "SostresServeis"
	scene_root.add_child(root)
	# Lloses tècniques a 3,6 m sobre oficina, vestidor i sala tècnica.
	var slabs := [
		[Vector3(-12.0, 3.8, -7.5), Vector3(5.5, 0.4, 4.5)],
		[Vector3(-6.5, 3.8, -7.5), Vector3(4.5, 0.4, 4.5)],
		[Vector3(9.5, 3.8, -7.5), Vector3(10.5, 0.4, 4.5)],
	]
	for spec in slabs:
		solid_box(spec[1], spec[0], mat("concrete"), Vector3.ZERO, root)
	# Bigues i nervis sota les lloses.
	for spec in [
		[Vector3(-12.0, 3.50, -6.2), Vector3(5.3, 0.20, 0.26)],
		[Vector3(-12.0, 3.50, -8.8), Vector3(5.3, 0.20, 0.26)],
		[Vector3(-6.5, 3.50, -6.2), Vector3(4.3, 0.20, 0.26)],
		[Vector3(-6.5, 3.50, -8.8), Vector3(4.3, 0.20, 0.26)],
		[Vector3(9.5, 3.50, -5.9), Vector3(10.3, 0.20, 0.26)],
		[Vector3(9.5, 3.50, -9.1), Vector3(10.3, 0.20, 0.26)],
	]:
		mesh_box(spec[1], spec[0], mat("concrete_light"), Vector3.ZERO, root)
	# Conductes rectangulars i canonades dins la franja de serveis (amb tirants).
	duct(Vector3(-11.8, 3.28, -7.5), Vector3(1.4, 0.26, 0.34), PI * 0.5, root)
	duct(Vector3(-6.4, 3.30, -7.5), Vector3(1.4, 0.22, 0.30), PI * 0.5, root)
	duct(Vector3(9.5, 3.26, -8.4), Vector3(9.6, 0.28, 0.36), 0.0, root)
	mesh_cylinder(0.065, 9.8, Vector3(9.5, 3.34, -6.15), mat("rust"), Vector3(0.0, 0.0, PI * 0.5), root)
	for hpos in [Vector3(-11.8, 3.47, -8.15), Vector3(-11.8, 3.47, -6.85),
			Vector3(-6.4, 3.49, -8.15), Vector3(-6.4, 3.49, -6.85),
			Vector3(5.2, 3.47, -8.4), Vector3(9.5, 3.47, -8.4), Vector3(13.8, 3.47, -8.4),
			Vector3(6.0, 3.46, -6.15), Vector3(9.5, 3.46, -6.15), Vector3(13.0, 3.46, -6.15)]:
		mesh_box(Vector3(0.06, 0.25, 0.06), hpos, mat("iron"), Vector3.ZERO, root)
	# Biga de suport dels llums del moll (sense fals sostre, obert fins a la coberta).
	mesh_box(Vector3(8.2, 0.28, 0.26), Vector3(0.0, 6.42, -6.5), mat("galvanized"), Vector3.ZERO, root)
	for sx in [-3.9, 3.9]:
		mesh_box(Vector3(0.20, 0.50, 0.30), Vector3(sx, 6.42, -6.5), mat("iron"), Vector3.ZERO, root)


# ============================================================================
#  Coberta en dent de serra, encavallades i corretges
# ============================================================================

func build_roof() -> void:
	var root := Node3D.new()
	root.name = "Coberta"
	scene_root.add_child(root)
	var bay_w := X_HALF * 2.0 / float(BAYS)
	var angle := deg_to_rad(ROOF_ANGLE_DEG)
	var rise := bay_w * tan(angle)
	var panel_len := bay_w / cos(angle)
	var ruined_bay := 3 if theme == "textiles" else -1
	for i in range(BAYS):
		var x := -X_HALF + bay_w * (float(i) + 0.5)
		if i == ruined_bay:
			# Forat de la teulada: bigues de fusta trencades i perfils caiguts.
			for z in [-6.0, -2.0, 2.0, 6.0]:
				mesh_box(Vector3(bay_w * 0.72, 0.16, 0.22),
					Vector3(x, FLOOR_H + 0.05, z), mat("wood_dark"),
					Vector3(deg_to_rad(6), 0.0, deg_to_rad(8.0)), root)
			mesh_box(Vector3(0.24, 0.24, Z_HALF * 1.2),
				Vector3(x - bay_w * 0.35, FLOOR_H + 0.35, 0.0),
				mat("metal"), Vector3(deg_to_rad(-13.0), 0.0, 0.0), root)
			continue
		var m: Material = mat("metal") if i % 2 == 0 else mat("concrete_dark")
		mesh_box(Vector3(panel_len + 0.08, 0.18, Z_HALF * 2.0 + 0.6),
			Vector3(x, FLOOR_H + rise * 0.5, 0.0), m,
			Vector3(0.0, 0.0, angle), root)
		var high_x := x + bay_w * 0.5 - 0.05
		var glazing_h := rise * 0.72
		mesh_box(Vector3(0.10, glazing_h, Z_HALF * 2.0 + 0.4),
			Vector3(high_x, FLOOR_H + rise * 0.55, 0.0), mat("glass_clear"),
			Vector3.ZERO, root)
		# Muntants de la claraboia nord
		for z in [-8.0, -4.0, 0.0, 4.0, 8.0]:
			mesh_box(Vector3(0.14, glazing_h + 0.06, 0.08),
				Vector3(high_x, FLOOR_H + rise * 0.55, z), mat("iron"), Vector3.ZERO, root)
		# Tancament de capçalera de la dent de serra (perfil esglaonat de formigó)
		if ruined_bay >= 0:
			for k in range(4):
				var t := (float(k) + 0.5) / 4.0
				var top_y := FLOOR_H + rise * t
				var bx := x - bay_w * 0.5 + bay_w * (float(k) + 0.5) / 4.0
				for sz in [-Z_HALF + WALL_T * 0.5 + 0.15, Z_HALF - WALL_T * 0.5 - 0.15]:
					mesh_box(Vector3(bay_w / 4.0, top_y - (FLOOR_H - 0.08), 0.24),
						Vector3(bx, (top_y + FLOOR_H - 0.08) * 0.5, sz),
						mat("brick_dark") if sz < 0 else mat("concrete_dark"), Vector3.ZERO, root)
	# Corretges i encavallades d'acer sota la coberta.
	for z in [-8.0, -6.0, -4.0, -2.0, 0.0, 2.0, 4.0, 6.0, 8.0]:
		mesh_box(Vector3(X_HALF * 2.0 - 0.2, 0.16, 0.16),
			Vector3(0.0, FLOOR_H - 0.28, z), mat("metal"), Vector3.ZERO, root)
	# Bigues mestres longitudinals i diagonals de rigidització.
	for x in [-X_HALF + 0.6, -5.4, 0.0, 5.4, X_HALF - 0.6]:
		mesh_box(Vector3(0.18, 0.30, Z_HALF * 2.0 + 0.4),
			Vector3(x, FLOOR_H - 0.37, 0.0), mat("iron"), Vector3.ZERO, root)
	for sx in [-X_HALF + 1.5, X_HALF - 1.5]:
		mesh_box(Vector3(0.18, 0.18, 9.0), Vector3(sx, FLOOR_H - 1.1, 0.0),
			mat("iron"), Vector3(deg_to_rad(12.0), 0.0, 0.0), root)
	# Tirants creuats entre encavallades.
	for z in [-8.0, 0.0, 8.0]:
		for sx in [-1.0, 1.0]:
			mesh_cylinder(0.035, 8.6, Vector3(sx * 5.4, FLOOR_H - 0.85, z + 1.6),
				mat("iron"), Vector3(deg_to_rad(11.0 * sx), 0.0, deg_to_rad(90.0)), root)


# ============================================================================
#  Detalls de paret: encofrat, pilastres, sòcol pintat i serveis exposats
# ============================================================================

func build_wall_details() -> void:
	var root := Node3D.new()
	root.name = "DetallsParets"
	scene_root.add_child(root)
	# Mur oest de totxo: pilastres de formigó, faixes i tirants.
	var west_face := -X_HALF + WALL_T * 0.5
	var east_face := X_HALF - WALL_T * 0.5
	var south_face_wall := Z_HALF - WALL_T * 0.5
	var north_face := -Z_HALF + WALL_T * 0.5
	for z in [-8.0, -4.0, 0.0, 4.0, 8.0]:
		mesh_box(Vector3(0.34, FLOOR_H + 0.04, 0.42), Vector3(west_face + 0.15, FLOOR_H * 0.5, z),
			mat("concrete"), Vector3.ZERO, root)
		mesh_box(Vector3(0.40, 0.22, 0.48), Vector3(west_face + 0.19, 0.115, z),
			mat("concrete_dark"), Vector3.ZERO, root)
	for y in [3.2, 5.6, 8.2]:
		for z in [-8.0, -4.0, 0.0, 4.0, 8.0]:
			mesh_cylinder(0.045, 0.05, Vector3(west_face + 0.34, y, z), mat("iron"),
				Vector3(0.0, 0.0, PI * 0.5), root)
	mesh_box(Vector3(0.08, 0.26, Z_HALF * 2.0 - 0.4), Vector3(west_face + 0.03, 6.55, 0.0),
		mat("concrete_dark"), Vector3.ZERO, root)
	# Mur est de formigó: juntes d'encofrat, forats de tirant i sòcol fosc.
	for y in [2.2, 4.2, 6.2, 8.2]:
		mesh_box(Vector3(0.02, 0.03, Z_HALF * 2.0 - 0.4), Vector3(east_face - 0.005, y, 0.0),
			mat("concrete_dark"), Vector3.ZERO, root)
	for z in range(-8, 9, 2):
		for y in [3.2, 5.2, 7.2, 9.0]:
			mesh_cylinder(0.055, 0.03, Vector3(east_face + 0.002, float(y), float(z)), mat("dark"),
				Vector3(0.0, 0.0, PI * 0.5), root)
	for z in [-4.0, 0.0, 4.0, 8.0]:
		# El tram z = -8 és dins la cambra freda i queda tapat pels panells.
		mesh_box(Vector3(0.30, FLOOR_H + 2.04, 0.42), Vector3(east_face - 0.14, (FLOOR_H + 2.0) * 0.5, z),
			mat("concrete_dark"), Vector3.ZERO, root)
	# Mur sud: encofrat, tirants, pilastres i sòcol escrostonat.
	for y in [2.2, 4.1, 6.0, 6.65]:
		mesh_box(Vector3(X_HALF * 2.0 - 0.6, 0.03, 0.02), Vector3(0.0, y, south_face_wall - 0.005),
			mat("concrete_dark"), Vector3.ZERO, root)
	for x in range(-13, 14, 2):
		for y in [3.1, 5.1, 6.9, 9.1]:
			if absf(float(x)) < 1.2 and y > 6.0 and y < 8.8:
				continue
			if absf(absf(float(x)) - 8.0) < 2.2 and y > 6.0 and y < 8.8:
				continue
			mesh_cylinder(0.055, 0.03, Vector3(float(x), float(y), south_face_wall + 0.002), mat("dark"),
				Vector3(PI * 0.5, 0.0, 0.0), root)
	for x in [-10.0, -5.0, 5.0, 10.0]:
		mesh_box(Vector3(0.42, FLOOR_H + 0.04, 0.30), Vector3(x, FLOOR_H * 0.5, south_face_wall - 0.14),
			mat("concrete_dark"), Vector3.ZERO, root)
	# Sòcol de pintura verda industrial escrostonada a les parets de la nau.
	wainscot_x(east_face - 0.02, -Z_HALF + WALL_T * 0.5, Z_HALF - WALL_T * 0.5, -1.0, root, false)
	wainscot_x(west_face + 0.02, -Z_HALF + WALL_T * 0.5, Z_HALF - WALL_T * 0.5, 1.0, root, false)
	wainscot_z(south_face_wall - 0.02, -(X_HALF - 0.29), X_HALF - 0.29, -1.0, root, false)
	wainscot_z(SERVICE_Z + WALL_T * 0.5 + 0.02, -(X_HALF - 0.29), X_HALF - 0.29, 1.0,
		root, false, service_wall_gaps())
	# Paret de serveis cara a la nau: juntes d'encofrat i forats de tirant,
	# retallats a les obertures de les portes i del moll.
	var south_face := SERVICE_Z + WALL_T * 0.5
	for y in [1.9, 3.4, 4.9, 6.4, 7.9]:
		for seg in wall_segments(-(X_HALF - 0.2), X_HALF - 0.2, _service_gaps_at_y(float(y))):
			var width: float = seg.y - seg.x
			if width <= 0.05:
				continue
			mesh_box(Vector3(width, 0.03, 0.02),
				Vector3((seg.x + seg.y) * 0.5, float(y), south_face + 0.01),
				mat("concrete_dark"), Vector3.ZERO, root)
	for x in range(-13, 14, 2):
		for y in [2.4, 4.1, 5.7, 7.2, 8.8]:
			if _in_gaps(float(x), _service_gaps_at_y(float(y)), 0.05):
				continue
			mesh_cylinder(0.05, 0.03, Vector3(float(x), float(y), south_face + 0.01), mat("dark"),
				Vector3(PI * 0.5, 0.0, 0.0), root)
	# Faixes de formigó i juntes a la paret nord de totxo, fora de l'entrada
	# i del moll de càrrega.
	for y in [2.4, 5.2]:
		for seg in wall_segments(-(X_HALF - 0.3), X_HALF - 0.3, _north_gaps_at_y(float(y))):
			var width: float = seg.y - seg.x
			if width <= 0.05:
				continue
			mesh_box(Vector3(width, 0.28, 0.10),
				Vector3((seg.x + seg.y) * 0.5, float(y), north_face + 0.04),
				mat("concrete_dark"), Vector3.ZERO, root)
	# Pilastres de la paret nord: només on no tapen els armaris del vestidor
	# ni els panells de la cambra freda.
	for x in [-13.0, 5.0]:
		mesh_box(Vector3(0.36, FLOOR_H + 0.04, 0.28), Vector3(x, FLOOR_H * 0.5, north_face + 0.12),
			mat("concrete"), Vector3.ZERO, root)
	# Conductes i canonades exposades sota la coberta.
	duct(Vector3(0.0, 9.15, Z_HALF - 0.55), Vector3(24.0, 0.38, 0.38), 0.0, root)
	for x in range(-10, 11, 4):
		mesh_box(Vector3(0.10, 0.10, 0.42), Vector3(float(x), 9.15, Z_HALF - 0.32),
			mat("iron"), Vector3.ZERO, root)
	duct(Vector3(-X_HALF + 0.42, 9.0, 2.0), Vector3(12.0, 0.34, 0.34), PI * 0.5, root)
	for z in [-3.0, 1.0, 5.0]:
		mesh_box(Vector3(0.46, 0.09, 0.10), Vector3(-X_HALF + 0.25, 9.0, float(z)),
			mat("iron"), Vector3.ZERO, root)
	# Canonades de servei al llarg de la paret de serveis, per damunt del
	# capçal del moll perquè no creuin l'obertura.
	for spec in [
		[Vector3(-6.0, 6.25, south_face + 0.12), 18.0, 0.07, "rust"],
		[Vector3(4.0, 6.45, south_face + 0.14), 14.0, 0.05, "iron"],
	]:
		mesh_cylinder(spec[2], spec[1], spec[0], mat(String(spec[3])),
			Vector3(0.0, 0.0, PI * 0.5), root)
	for x in range(-12, 13, 4):
		mesh_box(Vector3(0.09, 0.45, 0.30), Vector3(float(x), 6.30, south_face + 0.13),
			mat("iron"), Vector3.ZERO, root)
	# Humitats i esquerdes de formigó (franges estretes, no taulons foscos).
	for spec in [
		[Vector3(east_face - 0.007, 2.9, -3.0), Vector3(0.03, 2.6, 0.85)],
		[Vector3(east_face - 0.007, 4.4, 6.1), Vector3(0.03, 2.0, 0.7)],
		[Vector3(5.0, 4.7, south_face_wall - 0.007), Vector3(0.9, 2.2, 0.03)],
		[Vector3(-8.0, 3.4, south_face_wall - 0.007), Vector3(0.75, 2.6, 0.03)],
		[Vector3(5.6, 5.0, south_face + 0.025), Vector3(1.1, 1.5, 0.03)],
		[Vector3(8.5, 3.9, south_face + 0.025), Vector3(0.8, 2.2, 0.03)],
	]:
		mesh_box(spec[1], spec[0], mat("concrete_dark"), Vector3.ZERO, root)


func wainscot_x(x: float, z0: float, z1: float, inward: float, parent: Node3D, _skip: bool) -> void:
	var length := z1 - z0
	var mid := (z0 + z1) * 0.5
	mesh_box(Vector3(0.04, 1.15, length), Vector3(x, 0.60, mid), mat("green"), Vector3.ZERO, parent)
	mesh_box(Vector3(0.075, 0.06, length - 0.03), Vector3(x + inward * 0.022, 1.20, mid),
		mat("iron"), Vector3.ZERO, parent)
	var chips := maxi(2, int(length / 2.6))
	for c in range(chips):
		var cz := z0 + (float(c) + 0.5) * length / float(chips)
		mesh_box(Vector3(0.012, 0.30 + 0.14 * float(c % 2), 0.85),
			Vector3(x + inward * 0.022, 0.48, cz), mat("brick") if c % 2 == 0 else mat("concrete"),
			Vector3.ZERO, parent)


func wainscot_z(z: float, x0: float, x1: float, inward: float, parent: Node3D,
		_skip: bool, gaps: Array = []) -> void:
	for seg in wall_segments(x0, x1, gaps):
		_wainscot_z_run(z, seg.x, seg.y, inward, parent)


func _wainscot_z_run(z: float, x0: float, x1: float, inward: float, parent: Node3D) -> void:
	var length := x1 - x0
	if length < 0.12:
		return
	var mid := (x0 + x1) * 0.5
	mesh_box(Vector3(length, 1.15, 0.04), Vector3(mid, 0.60, z), mat("green"), Vector3.ZERO, parent)
	mesh_box(Vector3(length - 0.10, 0.06, 0.07), Vector3(mid, 1.20, z + inward * 0.022),
		mat("iron"), Vector3.ZERO, parent)
	var chips := maxi(1, int(ceil(length / 2.6)))
	for c in range(chips):
		var cx := x0 + (float(c) + 0.5) * length / float(chips)
		mesh_box(Vector3(minf(0.85, length * 0.42), 0.30 + 0.14 * float(c % 2), 0.012),
			Vector3(cx, 0.48, z + inward * 0.022),
			mat("concrete") if c % 2 == 0 else mat("brick"),
			Vector3.ZERO, parent)


## Trams d'una línia de paret [lo, hi] sense els buits indicats.
func wall_segments(lo: float, hi: float, gaps: Array) -> Array:
	var sorted := gaps.duplicate()
	sorted.sort_custom(func(a, b): return float(a.x) < float(b.x))
	var out: Array = []
	var cursor := lo
	for gap in sorted:
		var g0: float = maxf(float(gap.x), lo)
		var g1: float = minf(float(gap.y), hi)
		if g1 <= cursor:
			continue
		if g0 > cursor:
			out.append(Vector2(cursor, g0))
		cursor = maxf(cursor, g1)
	if cursor < hi:
		out.append(Vector2(cursor, hi))
	return out


func _in_gaps(value: float, gaps: Array, margin := 0.0) -> bool:
	for gap in gaps:
		if value > float(gap.x) - margin and value < float(gap.y) + margin:
			return true
	return false


## Buids de la paret de serveis (x) amb marge per als marcs de porta.
func service_wall_gaps() -> Array:
	var door_half := INNER_DOOR_W * 0.5 + DOOR_FRAME_CLEARANCE
	var dock_half := DOCK_W * 0.5 + DOCK_FRAME_CLEARANCE
	return [
		Vector2(OFFICE_DOOR_X - door_half, OFFICE_DOOR_X + door_half),
		Vector2(VESTIDOR_DOOR_X - door_half, VESTIDOR_DOOR_X + door_half),
		Vector2(-dock_half, dock_half),
		Vector2(TECH_DOOR_X - door_half, TECH_DOOR_X + door_half),
	]


func _service_gaps_at_y(y: float) -> Array:
	var gaps: Array = []
	if y < INNER_DOOR_H + 0.2:
		var door_half := INNER_DOOR_W * 0.5 + DOOR_FRAME_CLEARANCE
		for x in [OFFICE_DOOR_X, VESTIDOR_DOOR_X, TECH_DOOR_X]:
			gaps.append(Vector2(x - door_half, x + door_half))
	if y < DOCK_H + 0.2:
		var dock_half := DOCK_W * 0.5 + DOCK_FRAME_CLEARANCE
		gaps.append(Vector2(-dock_half, dock_half))
	return gaps


func _north_gaps_at_y(y: float) -> Array:
	var gaps: Array = []
	if y < DOOR_H + 0.2:
		var entrance_half := DOOR_W * 0.5 + 0.21
		gaps.append(Vector2(ENTRANCE_X - entrance_half, ENTRANCE_X + entrance_half))
	if y < DOCK_H + 0.2:
		var dock_half := DOCK_W * 0.5 + DOCK_FRAME_CLEARANCE
		gaps.append(Vector2(-dock_half, dock_half))
	return gaps


# ============================================================================
#  Rètols de placa d'acer
# ============================================================================

func build_signs() -> void:
	var root := Node3D.new()
	root.name = "Retols"
	scene_root.add_child(root)
	# Títol de la fàbrica a la paret sud de la nau.
	var title := String(FactoryLayout.THEMES[theme]["title"])
	var south_face := Z_HALF - WALL_T * 0.5
	sign_plate(title, Vector3(0.0, 5.95, south_face - 0.01), PI, 42, root)
	# Placa de càrrega al mur nord, damunt del capçal de la persiana.
	var north_face := -Z_HALF + WALL_T * 0.5
	sign_plate("MUELLE DE CARGA", Vector3(0.0, 6.90, north_face + 0.01), 0.0, 22, root,
		Color(0.88, 0.80, 0.62))
	# Rètols de les portes de serveis (cara a la nau, z = -4,75).
	var hall_wall_face := SERVICE_Z + WALL_T * 0.5
	sign_plate("OFICINA", Vector3(OFFICE_DOOR_X, 3.05, hall_wall_face + 0.01), 0.0, 20, root)
	sign_plate("VESTUARIO", Vector3(VESTIDOR_DOOR_X, 3.05, hall_wall_face + 0.01), 0.0, 20, root)


func _node(parent: Node3D, node_name: String) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	parent.add_child(node)
	return node

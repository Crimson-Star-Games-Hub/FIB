extends "res://scripts/caos_arrabal_builder.gd"
## Paleta i ajudants del **Casco Viejo** (barroc/neoclàssic murcià en ruïnes).
## Afegeix al builder d'El Arrabal els materials de pedra calcària, estuc,
## terracota i metall antic i els ajudants d'arquitectura clàssica (columnes,
## finestres d'arc, fronts, cornises i murs en ruïnes). Els materials són PBR
## de `PbrMaterialLibrary`/`RasoMaterialLibrary`; no hi ha colors plans.

var _column_cache: Dictionary = {}


func _init(root: Node3D = null) -> void:
	super(root)
	rng.seed = 2026122502
	_add_casco_materials()


func _add_casco_materials() -> void:
	var stone := PBR.make(&"stone")
	stone.albedo_color = Color(0.52, 0.47, 0.39)
	stone.roughness = 0.86
	mats["limestone"] = stone
	var stone_dark := PBR.make(&"concrete")
	stone_dark.albedo_color = Color(0.34, 0.31, 0.27)
	stone_dark.roughness = 0.9
	mats["limestone_dark"] = stone_dark
	var plaster := PBR.make(&"paint_white")
	plaster.albedo_color = Color(0.62, 0.56, 0.44)
	plaster.roughness = 0.88
	mats["plaster_cream"] = plaster
	var plaster_ochre := PBR.make(&"paint_white")
	plaster_ochre.albedo_color = Color(0.58, 0.45, 0.28)
	plaster_ochre.roughness = 0.9
	mats["plaster_ochre"] = plaster_ochre
	var terracotta := PBR.make(&"concrete_dark")
	terracotta.albedo_color = Color(0.43, 0.22, 0.15)
	terracotta.roughness = 0.9
	mats["terracotta"] = terracotta
	var iron := PBR.make(&"rust")
	iron.albedo_color = PBR.tint_for(&"rust", Color(0.2, 0.16, 0.12))
	mats["wrought_iron"] = iron
	var bronze := PBR.make(&"gold")
	bronze.albedo_color = PBR.tint_for(&"gold", Color(0.42, 0.32, 0.16))
	mats["old_bronze"] = bronze


## Node d'una façana orientada amb +Z local cap enfora (el pla és XY).
func facade(parent: Node3D, pos: Vector3, yaw_deg: float, node_name: String = "Facana") -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	node.position = pos
	node.rotation_degrees.y = yaw_deg
	parent.add_child(node)
	return node


## Columna clàssica amb base, fust acanalat/llis, capitell i àbac.
func add_column(parent: Node3D, local_pos: Vector3, height: float, radius: float = 0.32,
		material: Material = null) -> void:
	var mat: Material = material if material != null else mat("limestone")
	add_mesh_box(Vector3(radius * 2.7, 0.22, radius * 2.7),
		local_pos + Vector3(0.0, 0.11, 0.0), mat, Vector3.ZERO, parent)
	add_mesh_box(Vector3(radius * 2.35, 0.18, radius * 2.35),
		local_pos + Vector3(0.0, 0.31, 0.0), mat, Vector3.ZERO, parent)
	add_mesh_cylinder(radius, height - 0.72, local_pos + Vector3(0.0, 0.40 + (height - 0.72) * 0.5, 0.0),
		mat, Vector3.ZERO, parent)
	add_mesh_box(Vector3(radius * 2.45, 0.2, radius * 2.45),
		local_pos + Vector3(0.0, height - 0.26, 0.0), mat, Vector3.ZERO, parent)
	add_mesh_box(Vector3(radius * 2.9, 0.16, radius * 2.9),
		local_pos + Vector3(0.0, height - 0.08, 0.0), mat, Vector3.ZERO, parent)


## Finestra o portal d'arc de mig punt en una façana local (pla XY, +Z enfora).
func add_arched_opening(parent: Node3D, x: float, y_base: float, width: float,
		height: float, frame_mat: Material, fill_mat: Material, recess: float = 0.08) -> void:
	var hw := width * 0.5
	var arch_r := hw
	var rect_h := maxf(0.2, height - arch_r)
	# Fons fosc (buit o vidre) lleugerament endarrerit.
	add_mesh_box(Vector3(width, rect_h, 0.06),
		Vector3(x, y_base + rect_h * 0.5, -recess), fill_mat, Vector3.ZERO, parent)
	add_mesh_box(Vector3(width, arch_r, 0.06),
		Vector3(x, y_base + rect_h + arch_r * 0.5, -recess), fill_mat, Vector3.ZERO, parent)
	# Brancals i llinda.
	var fw := 0.2
	for side: float in [-1.0, 1.0]:
		add_mesh_box(Vector3(fw + 0.02, rect_h + arch_r * 0.5, 0.22),
			Vector3(x + side * (hw + fw * 0.5), y_base + (rect_h + arch_r * 0.5) * 0.5, 0.03),
			frame_mat, Vector3.ZERO, parent)
	# Arc de mig punt amb 7 dovelles (lleugerament més endavant que els brancals
	# perquè cap cara frontal no quedi coplanar).
	var segs := 7
	var seg_len := (PI * arch_r) / float(segs) * 0.96
	for i in range(segs):
		var a := PI * (float(i) + 0.5) / float(segs)
		var p := Vector3(x + cos(a) * (arch_r + fw * 0.5),
			y_base + rect_h + sin(a) * (arch_r + fw * 0.5), 0.045)
		add_mesh_box(Vector3(seg_len, fw + 0.02, 0.26), p, frame_mat,
			Vector3(0.0, 0.0, a + PI * 0.5), parent)
	add_mesh_box(Vector3(width + fw * 2.0 + 0.22, 0.16, 0.29),
		Vector3(x, y_base - 0.08, 0.085), frame_mat, Vector3.ZERO, parent)


## Rosassa / òcul circular a la façana local (pla XY).
func add_round_window(parent: Node3D, x: float, y: float, radius: float,
		rim_mat: Material, fill_mat: Material) -> void:
	var ring := MeshInstance3D.new()
	ring.mesh = MeshFactory.torus(radius * 0.78, radius, 28, 8)
	ring.material_override = rim_mat
	ring.position = Vector3(x, y, 0.05)
	ring.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	parent.add_child(ring)
	var disc := MeshInstance3D.new()
	disc.mesh = MeshFactory.cylinder(radius * 0.8, 0.05, 28)
	disc.material_override = fill_mat
	disc.position = Vector3(x, y, -0.01)
	disc.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	parent.add_child(disc)
	# Quatre radis de pedra.
	for i in range(4):
		var a := PI * 0.25 * float(i)
		add_mesh_box(Vector3(radius * 1.5, 0.07, 0.06 + 0.004 * float(i)),
			Vector3(x, y, 0.035 + 0.004 * float(i)), rim_mat, Vector3(0.0, 0.0, a), parent)


## Frontó clàssic amb dues cornises inclinades i timpà fosc.
func add_pediment(parent: Node3D, x: float, y_base: float, width: float,
		height: float, mat: Material, tympanum_mat: Material = null) -> void:
	var half := width * 0.5
	var slope := atan2(height, half)
	var len := sqrt(half * half + height * height) + 0.12
	for side: float in [-1.0, 1.0]:
		var cx := x + side * half * 0.5
		var cy := y_base + height * 0.5
		add_mesh_box(Vector3(len, 0.2, 0.26), Vector3(cx, cy, 0.06 + side * 0.015), mat,
			Vector3(0.0, 0.0, -side * slope), parent)
	if tympanum_mat != null:
		add_mesh_box(Vector3(width * 0.88, height * 0.78, 0.08),
			Vector3(x, y_base + height * 0.34, 0.0), tympanum_mat, Vector3.ZERO, parent)
	add_mesh_box(Vector3(width + 0.3, 0.18, 0.32), Vector3(x, y_base - 0.04, 0.10),
		mat, Vector3.ZERO, parent)


## Paret de pedra en ruïnes: blocs esglaonats d'alçada decreixent cap a un extrem.
func add_ruined_wall(parent: Node3D, start: Vector3, end: Vector3, max_height: float,
		thickness: float, mat: Material, seed: int = 1, block_len: float = 1.4) -> void:
	var dir := end - start
	var length := dir.length()
	if length < 0.5:
		return
	var yaw := atan2(dir.x, dir.z)
	var blocks := maxi(1, int(round(length / block_len)))
	var rng2 := RandomNumberGenerator.new()
	rng2.seed = seed
	for i in range(blocks):
		var t := (float(i) + 0.5) / float(blocks)
		var p := start.lerp(end, t)
		var taper := 1.0 - 0.55 * t
		var h := maxf(0.7, max_height * taper * rng2.randf_range(0.78, 1.05))
		# Petita junta entre blocs: evita cares laterals coplanars.
		var w := block_len * rng2.randf_range(0.88, 0.95)
		var z_off := rng2.randf_range(-0.03, 0.03)
		var perp := Vector3(-dir.z, 0.0, dir.x).normalized()
		var off_v: Vector3 = perp * z_off
		add_mesh_box(Vector3(thickness, h, w),
			Vector3(p.x + off_v.x, h * 0.5, p.z + off_v.z), mat, Vector3(0.0, yaw, 0.0), parent)


## Cornisa / motllura correguda en una façana local.
func add_cornice(parent: Node3D, x: float, y: float, width: float, depth: float,
		mat: Material, z: float = 0.06) -> void:
	add_mesh_box(Vector3(width, 0.24, depth), Vector3(x, y, z), mat, Vector3.ZERO, parent)
	add_mesh_box(Vector3(width + 0.2, 0.12, depth + 0.12),
		Vector3(x, y + 0.18, z + 0.03), mat, Vector3.ZERO, parent)

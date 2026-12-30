class_name CatacumbesShell
extends "res://scripts/world_builder.gd"
## Arquitectura de les catacumbes de l'església d'El Raso: galeria i cambres
## amb volta de maó, arcs i pilastres de carreus i murs de calç amb els nínxols
## excavats a dins. El que es veu són els models `CT_*Room`
## (`pilot_catacumbes_inside.py`); aquí hi ha les col·lisions i els paviments.

const PBR := preload("res://scripts/pbr_material_library.gd")
const ASSETS := preload("res://scripts/catacumbes_assets.gd")

const X_HALF := 13.0
const Z0 := -21.0
const Z1 := 29.0
const GALLERY_HALF := 3.0
const GALLERY_Z0 := -8.0
const GALLERY_Z1 := 20.0
const ENTRY_Z1 := 28.0
const WALL_T := 0.5
## Alçades a la clau de cada volta.
const GALLERY_H := 4.6
const CHAMBER_H := 4.6
const ENTRY_H := 4.2
const MARTYRS_H := 5.4
const ENTRY_Z_WALL := ENTRY_Z1 + 0.3
const ENTRY_WALL_FRONT := ENTRY_Z_WALL - WALL_T * 0.5
## Alçada de l'aterrissament de l'escala (i del llindar de la porta).
const ENTRY_TOP_H := 0.64
const ENTRY_RISER := 0.16
const ENTRY_TREAD_DEPTH := 0.62
const ENTRY_LANDING_DEPTH := 0.75
const ENTRY_DOOR_H := 2.8
const ENTRY_DOOR_W := 2.2
const ENTRY_STAIR_HALF_W := 1.4
const MARTYRS_Z0 := -20.0
const MARTYRS_Z1 := -8.0
const MARTYRS_HALF := 8.0
## Mitja amplada i arrencada de l'arc que dona a la cambra dels màrtirs.
const MARTYRS_ARCH_HALF := 2.8
## Obertura (Z) de la galeria cap a la cripta i l'osari.
const CHAMBER_OPEN := Vector2(4.0, 8.0)
const FLOOR_TOP := 0.004


func _init(root: Node3D = null) -> void:
	super._init(root)
	mats["oak"] = PBR.make(&"church_oak")
	mats["iron"] = HeroMaterialLibrary.get_material("MAT_FnIron")


func build_all() -> void:
	build_floor()
	build_walls()
	build_ceilings()
	build_entry()


func _node(node_name: String) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	scene_root.add_child(node)
	return node


## Sala de Blender. No és un moble: les auditories la tracten com l'estructura.
func _model(file: String, parent: Node3D) -> void:
	var node := ASSETS.spawn(parent, file, Vector3.ZERO)
	if node == null:
		return
	node.remove_meta(&"fib_asset")
	node.set_meta(&"fib_envelope", true)


## Enllosat de pedra gastada, amb tolls on degota la volta.
static func floor_material() -> ShaderMaterial:
	return CasaRasoFinishes.tiles("concrete034", Vector2(0.92, 0.62), [Color(0.42, 0.37, 0.295), Color(0.38, 0.335, 0.265), Color(0.34, 0.30, 0.245)],
		{"grain_amount": 0.95, "tex_scale": 0.55, "gloss": 0.42, "wear": 0.8, "joint": 0.005, "joint_color": Color(0.11, 0.092, 0.07),
		"dirt_amount": 0.85, "broken_amount": 0.02, "puddle_amount": 0.42, "bond": 0.5})


func build_floor() -> void:
	var root := _node("Terra")
	var slab := solid(Vector3(X_HALF * 2.0 + 1.0, 0.4, Z1 - Z0 + 1.0), Vector3(0.0, -0.2, (Z0 + Z1) * 0.5), root)
	slab.name = "Llosa"
	var stone := floor_material()
	CasaRasoFinishes.pave(root, -GALLERY_HALF, GALLERY_HALF, GALLERY_Z0, ENTRY_WALL_FRONT, FLOOR_TOP, stone)
	CasaRasoFinishes.pave(root, -MARTYRS_HALF, MARTYRS_HALF, MARTYRS_Z0, GALLERY_Z0, FLOOR_TOP, stone)
	for side in [-1.0, 1.0]:
		var a: float = side * GALLERY_HALF
		var b: float = side * X_HALF
		CasaRasoFinishes.pave(root, minf(a, b), maxf(a, b), 2.0, 12.0, FLOOR_TOP, stone)


## Mur sense malla que recolza a la cota `pos.y`.
func wall_box(parent: Node3D, size: Vector3, pos: Vector3) -> StaticBody3D:
	return solid(size, pos + Vector3.UP * size.y * 0.5, parent)


func build_walls() -> void:
	var root := _node("Murs")
	for side in [-1.0, 1.0]:
		var gx: float = side * (GALLERY_HALF + WALL_T * 0.5)
		wall_box(root, Vector3(WALL_T, GALLERY_H, CHAMBER_OPEN.x - GALLERY_Z0), Vector3(gx, 0.0, (GALLERY_Z0 + CHAMBER_OPEN.x) * 0.5))
		wall_box(root, Vector3(WALL_T, GALLERY_H, ENTRY_Z1 - CHAMBER_OPEN.y), Vector3(gx, 0.0, (CHAMBER_OPEN.y + ENTRY_Z1) * 0.5))
		wall_box(root, Vector3(WALL_T, 1.4, CHAMBER_OPEN.y - CHAMBER_OPEN.x), Vector3(gx, 3.0, 6.0))
		# Cripta i osari
		for z in [1.75, 12.25]:
			wall_box(root, Vector3(9.5, CHAMBER_H, WALL_T), Vector3(side * 8.25, 0.0, z))
		wall_box(root, Vector3(WALL_T, CHAMBER_H, 10.5), Vector3(side * (X_HALF + WALL_T * 0.5), 0.0, 7.0))
		# Cambra dels màrtirs, amb els brancals de l'arc
		wall_box(root, Vector3(WALL_T, MARTYRS_H, 12.5), Vector3(side * (MARTYRS_HALF + WALL_T * 0.5), 0.0, -14.0))
		var jamb := MARTYRS_HALF + WALL_T - MARTYRS_ARCH_HALF
		wall_box(root, Vector3(jamb, MARTYRS_H, WALL_T), Vector3(side * (MARTYRS_ARCH_HALF + jamb * 0.5), 0.0, MARTYRS_Z1))
	wall_box(root, Vector3(MARTYRS_ARCH_HALF * 2.0, 2.0, WALL_T), Vector3(0.0, 3.3, MARTYRS_Z1))
	wall_box(root, Vector3(17.0, MARTYRS_H, WALL_T), Vector3(0.0, 0.0, MARTYRS_Z0 - WALL_T * 0.5))
	# Paret de la porta de l'església
	var side_w := GALLERY_HALF + WALL_T - ENTRY_DOOR_W * 0.5
	for side in [-1.0, 1.0]:
		wall_box(root, Vector3(side_w, ENTRY_H, WALL_T), Vector3(side * (ENTRY_DOOR_W + side_w) * 0.5, 0.0, ENTRY_Z_WALL))
	wall_box(root, Vector3(ENTRY_DOOR_W, ENTRY_TOP_H, WALL_T), Vector3(0.0, 0.0, ENTRY_Z_WALL))
	wall_box(root, Vector3(ENTRY_DOOR_W, 0.8, WALL_T), Vector3(0.0, ENTRY_TOP_H + ENTRY_DOOR_H, ENTRY_Z_WALL))
	for file in ["CT_Gallery", "CT_CryptRoom", "CT_OssuaryRoom", "CT_MartyrsRoom", "CT_StairRoom"]:
		_model(file, root)


## Les voltes formen part dels models; aquí només es tanca el pas per dalt.
func build_ceilings() -> void:
	var root := _node("Sostres")
	for spec in [[Vector3(7.0, 0.4, ENTRY_Z1 - GALLERY_Z0), Vector3(0.0, GALLERY_H + 0.2, 10.0)], [Vector3(10.0, 0.4, 11.0), Vector3(-8.25, CHAMBER_H + 0.2, 7.0)],
			[Vector3(10.0, 0.4, 11.0), Vector3(8.25, CHAMBER_H + 0.2, 7.0)], [Vector3(17.0, 0.4, 12.5), Vector3(0.0, MARTYRS_H + 0.2, -14.0)]]:
		solid(spec[0], spec[1], root)


## Graons que PUGEN cap a la porta de l'església, murets i brancals.
func build_entry() -> void:
	var root := _node("Entrada")
	var landing_z0 := ENTRY_WALL_FRONT - ENTRY_LANDING_DEPTH
	var landing := solid(Vector3(ENTRY_STAIR_HALF_W * 2.0, ENTRY_TOP_H, ENTRY_LANDING_DEPTH),
		Vector3(0.0, ENTRY_TOP_H * 0.5, landing_z0 + ENTRY_LANDING_DEPTH * 0.5), root)
	landing.name = "Repla"
	var risers := int(round(ENTRY_TOP_H / ENTRY_RISER)) - 1
	for i in range(risers):
		var h := float(i + 1) * ENTRY_RISER
		var z1 := landing_z0 - float(risers - 1 - i) * ENTRY_TREAD_DEPTH
		var step := solid(Vector3(ENTRY_STAIR_HALF_W * 2.0, h, ENTRY_TREAD_DEPTH), Vector3(0.0, h * 0.5, z1 - ENTRY_TREAD_DEPTH * 0.5), root)
		step.name = "Grao_%d" % i
	var stair_z0 := landing_z0 - float(risers) * ENTRY_TREAD_DEPTH
	var length := ENTRY_WALL_FRONT - stair_z0
	for side in [-1.0, 1.0]:
		solid(Vector3(0.22, 0.70, length), Vector3(side * 1.5, 0.35, stair_z0 + length * 0.5), root)
		solid(Vector3(0.32, ENTRY_DOOR_H, 0.36), Vector3(side * 1.27, ENTRY_TOP_H + ENTRY_DOOR_H * 0.5, ENTRY_Z1 - 0.11), root)
		# Bancs de pedra adossats
		solid(Vector3(0.62, 0.47, 1.8), Vector3(side * 2.55, 0.235, 22.4), root)
	# Fosca darrere la porta
	mesh_box(Vector3(2.24, ENTRY_DOOR_H + 0.04, 0.06), Vector3(0.0, ENTRY_TOP_H + ENTRY_DOOR_H * 0.5, ENTRY_Z_WALL - 0.05),
		CatacumbaMaterialLibrary.get_material("MAT_CryptEngraved"), Vector3.ZERO, root)

class_name FactoryBuilder
extends "res://scripts/world_builder.gd"
## Paleta PBR i peces procedurales compartides de les tres fàbriques bessones
## d'El Raso. Els objectes i maquinària són assets de Blender
## (`FactoryAssets`); aquí només queden els materials de l'arquitectura, els
## rètols de placa d'acer, les franges de perill i la runa de farciment.

const PBR := preload("res://scripts/pbr_material_library.gd")

const CONCRETE := Color(0.52, 0.51, 0.47)
const CONCRETE_DARK := Color(0.26, 0.27, 0.25)
const CONCRETE_WET := Color(0.17, 0.19, 0.18)
const BRICK := Color(0.46, 0.27, 0.19)
const BRICK_DARK := Color(0.32, 0.18, 0.13)
const METAL := Color(0.14, 0.15, 0.16)
const GALVANIZED := Color(0.55, 0.56, 0.53)
const RUST := Color(0.36, 0.18, 0.10)
const IRON := Color(0.10, 0.10, 0.11)
const DARK := Color(0.035, 0.038, 0.038)
const WOOD := Color(0.30, 0.20, 0.12)
const WOOD_DARK := Color(0.15, 0.10, 0.06)
const GLASS := Color(0.14, 0.20, 0.21)
const HAZARD := Color(0.68, 0.52, 0.12)
const GREEN := Color(0.17, 0.34, 0.22)
const BLUE := Color(0.14, 0.26, 0.38)
const RED := Color(0.50, 0.12, 0.09)
const CREAM := Color(0.62, 0.59, 0.46)
const FABRIC_RED := Color(0.38, 0.09, 0.09)
const FABRIC_BLUE := Color(0.10, 0.17, 0.29)
const FABRIC_CREAM := Color(0.62, 0.57, 0.45)
const COLD_PANEL := Color(0.62, 0.66, 0.63)
const WARM_LIGHT := Color(1.0, 0.72, 0.40)
const COLD_LIGHT := Color(0.68, 0.82, 0.84)
const FORGE_LIGHT := Color(1.0, 0.36, 0.10)
const PAPER := Color(0.70, 0.67, 0.56)
const CARDBOARD := Color(0.46, 0.35, 0.22)

var rng := RandomNumberGenerator.new()
var _stain_index := 0


func _init(root: Node3D = null) -> void:
	super._init(root)
	rng.seed = 20261114
	_create_materials()


func _create_materials() -> void:
	var concrete := PBR.make(&"concrete")
	concrete.albedo_color = CONCRETE
	mats["concrete"] = concrete
	var concrete_dark := PBR.make(&"concrete_dark")
	concrete_dark.albedo_color = CONCRETE_DARK
	mats["concrete_dark"] = concrete_dark
	var concrete_light := PBR.make(&"concrete")
	concrete_light.albedo_color = Color(0.66, 0.64, 0.58)
	mats["concrete_light"] = concrete_light
	var wet := PBR.make(&"concrete_dark")
	wet.albedo_color = CONCRETE_WET
	wet.roughness = 0.5
	wet.clearcoat_enabled = true
	wet.clearcoat = 0.35
	wet.clearcoat_roughness = 0.18
	mats["concrete_wet"] = wet
	mats["brick"] = MaterialFactory.make_material(BRICK, 0.92, 0.0, 1.15, 3.6, 1404)
	mats["brick_dark"] = MaterialFactory.make_material(BRICK_DARK, 0.94, 0.0, 1.05, 3.4, 1405)
	var steel := PBR.make(&"steel")
	mats["steel"] = steel
	mats["metal"] = MaterialFactory.make_metal(METAL, 0.52, 1406)
	mats["galvanized"] = MaterialFactory.make_metal(GALVANIZED, 0.56, 1408)
	var rust := PBR.make(&"rust")
	mats["rust"] = rust
	mats["iron"] = MaterialFactory.make_metal(IRON, 0.62, 1410)
	mats["dark"] = MaterialFactory.make_material(DARK, 0.86, 0.0, 0.35, 1.5, 1411)
	var wood := PBR.make(&"plywood")
	wood.albedo_color = PBR.tint_for(&"plywood", WOOD)
	mats["wood"] = wood
	var wood_dark := PBR.make(&"church_oak")
	wood_dark.albedo_color = PBR.tint_for(&"church_oak", WOOD_DARK)
	mats["wood_dark"] = wood_dark
	mats["glass"] = MaterialFactory.make_glass(GLASS, 1414)
	var glass_clear := MaterialFactory.make_glass(Color(0.28, 0.36, 0.37, 0.36), 1435)
	mats["glass_clear"] = glass_clear
	mats["hazard"] = MaterialFactory.make_material(HAZARD, 0.72, 0.0, 0.5, 2.0, 1418)
	mats["green"] = MaterialFactory.make_material(GREEN, 0.55, 0.15, 0.5, 2.2, 1420)
	mats["blue"] = MaterialFactory.make_material(BLUE, 0.52, 0.2, 0.5, 2.2, 1421)
	mats["red"] = MaterialFactory.make_material(RED, 0.58, 0.1, 0.45, 2.0, 1419)
	mats["cream"] = MaterialFactory.make_material(CREAM, 0.5, 0.15, 0.4, 1.8, 1428)
	mats["paper"] = MaterialFactory.make_material(PAPER, 0.94, 0.0, 0.2, 1.2, 1425)
	mats["cardboard"] = MaterialFactory.make_material(CARDBOARD, 0.94, 0.0, 0.3, 2.0, 1426)
	mats["cold_panel"] = MaterialFactory.make_material(COLD_PANEL, 0.58, 0.05, 0.8, 2.4, 1436)
	mats["fabric_red"] = MaterialFactory.make_fabric(FABRIC_RED, 1422)
	mats["fabric_blue"] = MaterialFactory.make_fabric(FABRIC_BLUE, 1423)
	mats["fabric_cream"] = MaterialFactory.make_fabric(FABRIC_CREAM, 1424)
	mats["dye_red"] = MaterialFactory.make_material(Color(0.26, 0.04, 0.06), 0.12, 0.0, 0.25, 1.2, 1433)
	mats["dye_blue"] = MaterialFactory.make_material(Color(0.05, 0.09, 0.22), 0.12, 0.0, 0.25, 1.2, 1434)
	mats["puddle"] = MaterialFactory.make_material(Color(0.075, 0.085, 0.08), 0.12, 0.0, 0.15, 1.0, 1437)
	mats["lamp"] = emissive(WARM_LIGHT, 2.1, 1429)
	mats["lamp_cold"] = emissive(COLD_LIGHT, 2.0, 1430)
	mats["forge"] = emissive(FORGE_LIGHT, 2.6, 1431)
	mats["screen"] = emissive(Color(0.18, 0.62, 0.48), 1.0, 1432)
	# Materials de desgast (pintura escrostonada, humitat, rovell, oli i sutge)
	mats["rust_wash"] = MaterialFactory.make_material(Color(0.34, 0.17, 0.08), 0.92, 0.0, 0.9, 2.8, 1440)
	mats["oil_stain"] = MaterialFactory.make_material(Color(0.055, 0.042, 0.03), 0.32, 0.0, 0.35, 1.6, 1441)
	mats["mould"] = MaterialFactory.make_material(Color(0.075, 0.12, 0.065), 0.96, 0.0, 1.0, 3.0, 1442)
	mats["bare_plaster"] = MaterialFactory.make_material(Color(0.52, 0.50, 0.44), 0.93, 0.0, 1.0, 2.8, 1443)
	mats["chipped_green"] = MaterialFactory.make_material(Color(0.17, 0.33, 0.21), 0.72, 0.0, 0.7, 2.4, 1444)
	mats["damp_dark"] = MaterialFactory.make_material(Color(0.10, 0.12, 0.11), 0.55, 0.0, 0.8, 2.4, 1445)
	mats["burn_mark"] = MaterialFactory.make_material(Color(0.025, 0.022, 0.02), 0.9, 0.0, 0.6, 2.0, 1446)
	var frost := MaterialFactory.make_material(Color(0.42, 0.48, 0.50), 0.18, 0.0, 0.3, 1.8, 1447)
	frost.clearcoat_enabled = true
	frost.clearcoat = 0.55
	frost.clearcoat_roughness = 0.12
	mats["frost"] = frost


# ============================================================================
#  Rètols de placa d'acer, franges de perill, runa i tolls
# ============================================================================

## Rètol de placa d'acer amb rivets i text pintat. `pos` és el centre del text;
## el front local mira cap a +Z (Godot), de manera que yaw=0 es veu des del sud.
func sign_plate(text: String, pos: Vector3, yaw: float, size: int, parent: Node,
		color := Color(0.90, 0.84, 0.68)) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)
	var char_w := float(size) * 0.012 * 0.62
	var w := maxf(1.2, float(text.length()) * char_w + 0.5)
	var h := maxf(0.5, float(size) * 0.012 * 1.35 + 0.25)
	mesh_box(Vector3(w, h, 0.06), Vector3(0.0, 0.0, 0.045), mat("dark"),
		Vector3.ZERO, root)
	for sy in [-1.0, 1.0]:
		mesh_box(Vector3(w + 0.06, 0.05, 0.035), Vector3(0.0, sy * (h * 0.5 - 0.02), 0.075),
			mat("hazard"), Vector3.ZERO, root)
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			mesh_cylinder(0.028, 0.03, Vector3(sx * (w * 0.5 - 0.07), sy * (h * 0.5 - 0.07), 0.085),
				mat("galvanized"), Vector3(PI * 0.5, 0.0, 0.0), root)
	if SignLibrary.make_face(root, text, Vector2(w, h), Vector3(0.0, 0.0, 0.094),
			"factory", {"name": "CaraRetol"}) != null:
		return
	var label := Label3D.new()
	label.shaded = true
	label.text = text
	label.font_size = size
	label.pixel_size = 0.012
	label.modulate = color
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.outline_size = 2
	label.outline_modulate = Color(0.02, 0.02, 0.02)
	label.position = Vector3(0.0, 0.0, 0.09)
	root.add_child(label)


## Franges grogues i negres de seguretat, planes a terra.
func hazard_stripes(center: Vector3, length: float, depth: float, yaw: float,
		parent: Node) -> void:
	var root := Node3D.new()
	root.position = center
	root.rotation.y = yaw
	parent.add_child(root)
	var step := 0.46
	var count := maxi(2, int(length / step))
	for i in range(count):
		var x := -length * 0.5 + step * (float(i) + 0.5)
		var m: Material = mat("hazard") if i % 2 == 0 else mat("dark")
		mesh_box(Vector3(step * 0.94, 0.012, depth), Vector3(x, 0.012, 0.0),
			m, Vector3.ZERO, root)


## Munt de runa i enderrocs amb peces PBR.
func rubble(pos: Vector3, radius: float, count: int, parent: Node) -> void:
	for i in range(count):
		var offset := Vector3(rng.randf_range(-radius, radius), 0.0,
			rng.randf_range(-radius, radius))
		var size := Vector3(rng.randf_range(0.18, 0.72), rng.randf_range(0.08, 0.34),
			rng.randf_range(0.18, 0.72))
		var rot := Vector3(rng.randf_range(-0.4, 0.4), rng.randf_range(0.0, TAU),
			rng.randf_range(-0.4, 0.4))
		var y := size.y * 0.5 + 0.01
		var m: Material = mat("concrete_dark") if i % 3 != 0 else mat("brick_dark")
		mesh_box(size, pos + offset + Vector3(0.0, y, 0.0), m, rot, parent)


## Toll o taca de líquid a terra, pràcticament pla.
func puddle(pos: Vector3, size: Vector3, parent: Node, material_name := "puddle") -> void:
	mesh_box(Vector3(size.x, 0.012, size.z), pos + Vector3(0.0, 0.012, 0.0),
		mat(material_name), Vector3.ZERO, parent)


## Taca plana d'oli, rovell o líquid a terra, ovalada per no semblar un tauló.
## Cada taca puja unes micres respecte l'anterior perquè les taques que es
## trepitgen no comparteixin el pla superior (z-fighting).
func floor_stain(pos: Vector3, size: Vector3, material_name: String, yaw := 0.0,
		parent: Node = null) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.cylinder(1.0, 0.012, 20)
	mi.material_override = mat(material_name)
	mi.scale = Vector3(size.x * 0.5, 1.0, size.z * 0.5)
	var lift := 0.0009 + float(_stain_index % 9) * 0.0015
	_stain_index += 1
	mi.position = pos + Vector3(0.0, 0.01 + lift, 0.0)
	mi.rotation.y = yaw
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(parent if parent != null else scene_root).add_child(mi)


## Conducte rectangular amb brides, per a parets i sostres.
func duct(pos: Vector3, size: Vector3, yaw: float, parent: Node) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)
	mesh_box(size, Vector3.ZERO, mat("galvanized"), Vector3.ZERO, root)
	var count := maxi(1, int(size.x / 2.2))
	for i in range(count + 1):
		var x := -size.x * 0.5 + float(i) * size.x / float(maxi(1, count))
		mesh_box(Vector3(0.07, size.y + 0.05, size.z + 0.05),
			Vector3(x, 0.0, 0.0), mat("metal"), Vector3.ZERO, root)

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

## Metalls, pintures, papers i teles que surten de la biblioteca de mobles.
const FURNITURE := {"metal": "Iron", "iron": "Iron", "galvanized": "Zinc", "rust": "Rust", "dark": "Black", "hazard": "Yellow",
	"green": "SafeGreen", "blue": "EnamelBlue", "red": "PaintRed", "cream": "Enamel", "paper": "Paper", "cardboard": "Card",
	"cold_panel": "Enamel", "fabric_red": "FeltRed", "fabric_blue": "BookBlue", "fabric_cream": "Linen"}
## Taques de terra i de paret: textura del decal, to i quant tapa.
## Els decals s'esvaeixen cap a la vora: ocupen més que la taca que es veu.
const STAIN_SPREAD := 1.35
const STAINS := {
	"oil_stain": ["oil_stain", Color(0.9, 0.9, 0.95), 0.86], "puddle": ["damp_stain", Color(0.10, 0.10, 0.09), 0.72],
	"concrete_wet": ["damp_stain", Color(0.13, 0.135, 0.12), 0.66], "rust_wash": ["damp_stain", Color(0.42, 0.20, 0.09), 0.62],
	"burn_mark": ["damp_stain", Color(0.03, 0.026, 0.024), 0.90], "frost": ["damp_stain", Color(0.72, 0.80, 0.84), 0.72],
	"dye_red": ["damp_stain", Color(0.30, 0.03, 0.05), 0.86], "dye_blue": ["damp_stain", Color(0.04, 0.08, 0.26), 0.86],
	"mould": ["moss_patch", Color(0.55, 0.62, 0.46), 0.85], "damp_dark": ["damp_stain", Color(0.13, 0.13, 0.11), 0.66],
}

var rng := RandomNumberGenerator.new()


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
	var steel := PBR.make(&"steel")
	mats["steel"] = steel
	for key in FURNITURE:
		mats[key] = HeroMaterialLibrary.get_material("MAT_Fn" + String(FURNITURE[key]))
	mats["brick"] = FactoryFinishes.brick_rubble(BRICK)
	mats["brick_dark"] = FactoryFinishes.brick_rubble(BRICK_DARK)
	var wood := PBR.make(&"plywood")
	wood.albedo_color = PBR.tint_for(&"plywood", WOOD)
	mats["wood"] = wood
	var wood_dark := PBR.make(&"church_oak")
	wood_dark.albedo_color = PBR.tint_for(&"church_oak", WOOD_DARK)
	mats["wood_dark"] = wood_dark
	mats["glass"] = MaterialFactory.make_glass(GLASS, 1414)
	var glass_clear := MaterialFactory.make_glass(Color(0.28, 0.36, 0.37, 0.36), 1435)
	mats["glass_clear"] = glass_clear
	mats["lamp"] = emissive(WARM_LIGHT, 2.1, 1429)
	mats["lamp_cold"] = emissive(COLD_LIGHT, 2.0, 1430)
	mats["forge"] = emissive(FORGE_LIGHT, 2.6, 1431)
	mats["screen"] = emissive(Color(0.18, 0.62, 0.48), 1.0, 1432)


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
		mesh_box(Vector3(step * 0.94, 0.006, depth), Vector3(x, 0.0055, 0.0),
			m, Vector3.ZERO, root)


## Toll o taca de líquid a terra, pràcticament pla.
func puddle(pos: Vector3, size: Vector3, parent: Node, material_name := "puddle") -> void:
	floor_stain(pos, size, material_name, 0.0, parent)


## Taca d'oli, rovell, gel o tint a terra: un decal que es fon amb el paviment.
func floor_stain(pos: Vector3, size: Vector3, material_name: String, yaw := 0.0,
		parent: Node = null) -> void:
	var spec: Array = STAINS.get(material_name, STAINS["puddle"])
	var stain := DecalDresser.make_floor(spec[0], pos, Vector2(size.x, size.z) * STAIN_SPREAD, yaw, {"tint": spec[1], "mix": spec[2]})
	stain.name = "Taca_%s" % material_name
	(parent if parent != null else scene_root).add_child(stain)

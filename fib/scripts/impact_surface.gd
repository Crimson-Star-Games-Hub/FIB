class_name ImpactSurface
extends RefCounted
## De quin material és una cosa que rep un cop, i com reacciona.
##
## El material surt del nom dels materials del joc (`MAT_BrickRaw`, `MAT_FnOak`...).
## Si no es coneix, mana la metadada `surface` del terra i, si no, és pedra.

const DEFAULT := &"stone"

## Trossos de nom, del més específic al més general.
const NAMES := [
	["CH_", &"flesh"], ["CowHide", &"flesh"],
	["Glass", &"glass"], ["Window", &"glass"], ["Mirror", &"glass"], ["Lens", &"glass"],
	["Bulb", &"glass"], ["Globe", &"glass"], ["Stained", &"glass"], ["Screen", &"glass"],
	["Brick", &"brick"], ["RoofTile", &"brick"], ["Terracotta", &"brick"],
	["Plaster", &"plaster"], ["TownWall", &"plaster"], ["Render", &"plaster"], ["ManPaint", &"plaster"],
	["ManPaper", &"plaster"], ["HospitalPaint", &"plaster"], ["HospitalWhite", &"plaster"],
	["MotelWall", &"plaster"], ["ChurchWall", &"plaster"],
	["WindowGlow", &"glass"], ["WoodenSign", &"wood"], ["Wood", &"wood"], ["Oak", &"wood"],
	["Pine", &"wood"], ["Walnut", &"wood"], ["Burl", &"wood"], ["Lacquer", &"wood"], ["Plywood", &"wood"],
	["Parquet", &"wood"], ["Bark", &"wood"], ["Joinery", &"wood"], ["Rush", &"wood"], ["Book", &"wood"],
	["Paper", &"wood"], ["Card", &"wood"],
	["ground_blend", &"dirt"], ["Soil", &"dirt"], ["Sand", &"dirt"], ["Dirt", &"dirt"], ["Hay", &"dirt"],
	["Gravel", &"dirt"], ["Grass", &"dirt"], ["Crop", &"dirt"], ["Leaf", &"dirt"], ["Needles", &"dirt"],
	["Velvet", &"cloth"], ["Linen", &"cloth"], ["Cloth", &"cloth"], ["Blanket", &"cloth"], ["Vinyl", &"cloth"],
	["Leather", &"cloth"], ["Curtain", &"cloth"], ["Rug", &"cloth"], ["Runner", &"cloth"], ["Tarp", &"cloth"],
	["Awning", &"cloth"], ["Ticking", &"cloth"], ["Crochet", &"cloth"], ["Rubber", &"cloth"],
	["TrashBag", &"cloth"], ["Seat", &"cloth"], ["Felt", &"cloth"],
	["CarPaint", &"metal"], ["Paint", &"metal"], ["Iron", &"metal"], ["Steel", &"metal"], ["Rust", &"metal"],
	["Chrome", &"metal"], ["Brass", &"metal"], ["Bronze", &"metal"], ["Copper", &"metal"], ["Metal", &"metal"],
	["Zinc", &"metal"], ["Sheet", &"metal"], ["Corrugated", &"metal"], ["Enamel", &"metal"], ["Gilt", &"metal"],
	["Sign", &"metal"], ["Yard", &"metal"], ["Frame", &"metal"], ["Weapon", &"metal"], ["OilCan", &"metal"],
]
## Superfícies de les passes (`surface`) que tenen un altre nom aquí.
const FLOORS := {"wood": &"wood", "metal": &"metal", "grass": &"dirt", "dirt": &"dirt", "sand": &"dirt",
	"gravel": &"dirt", "carpet": &"cloth"}

## Reacció de cada material: color de la pols i dels trossos, quantitat de pols, trossos
## i espurnes (1 = un tret normal), marca que hi queda i mida en metres.
const REACTIONS := {
	&"stone": {"dust": Color(0.60, 0.57, 0.52), "chip": Color(0.46, 0.44, 0.40),
		"puffs": 1.0, "chips": 1.0, "sparks": 0.12, "mark": "impact_stone", "size": 0.11,
		"tint": Color(0.80, 0.78, 0.74)},
	&"brick": {"dust": Color(0.58, 0.38, 0.28), "chip": Color(0.42, 0.20, 0.13),
		"puffs": 1.0, "chips": 1.1, "sparks": 0.1, "mark": "impact_stone", "size": 0.12,
		"tint": Color(0.82, 0.52, 0.40)},
	&"plaster": {"dust": Color(0.76, 0.72, 0.64), "chip": Color(0.62, 0.58, 0.50),
		"puffs": 1.1, "chips": 0.9, "sparks": 0.0, "mark": "impact_stone", "size": 0.13},
	&"wood": {"dust": Color(0.48, 0.38, 0.27), "chip": Color(0.45, 0.30, 0.17),
		"puffs": 0.5, "chips": 1.2, "sparks": 0.0, "mark": "impact_wood", "size": 0.10, "long": true},
	&"metal": {"dust": Color(0.42, 0.41, 0.40), "chip": Color(0.2, 0.2, 0.2),
		"puffs": 0.25, "chips": 0.0, "sparks": 1.0, "mark": "impact_metal", "size": 0.055},
	&"glass": {"dust": Color(0.75, 0.80, 0.80), "chip": Color(0.62, 0.72, 0.72),
		"puffs": 0.2, "chips": 1.6, "sparks": 0.0, "mark": "impact_glass", "size": 0.28},
	&"dirt": {"dust": Color(0.44, 0.35, 0.25), "chip": Color(0.25, 0.18, 0.11),
		"puffs": 1.5, "chips": 1.3, "sparks": 0.0, "mark": "", "size": 0.0},
	&"cloth": {"dust": Color(0.55, 0.52, 0.47), "chip": Color(0.4, 0.38, 0.35),
		"puffs": 0.6, "chips": 0.0, "sparks": 0.0, "mark": "impact_metal", "size": 0.035,
		"tint": Color(0.25, 0.23, 0.21)},
	&"flesh": {"dust": Color(0.13, 0.008, 0.007), "puff_size": 0.55, "chip": Color(0.2, 0.01, 0.01),
		"puffs": 0.6, "chips": 0.0, "sparks": 0.0, "mark": "", "size": 0.0},
}


static func from_name(material_name: String) -> StringName:
	for entry in NAMES:
		if material_name.contains(String(entry[0])):
			return entry[1]
	return DEFAULT


static func of_material(material: Material) -> StringName:
	if material == null:
		return DEFAULT
	var label := material.resource_name
	if label.is_empty() and material is ShaderMaterial and (material as ShaderMaterial).shader != null:
		label = (material as ShaderMaterial).shader.resource_path.get_file()
	return from_name(label)


## Què és una col·lisió quan encara no se sap quin material s'hi veu.
static func of_collider(collider: Object) -> StringName:
	if collider != null and collider.has_meta("surface"):
		return FLOORS.get(String(collider.get_meta("surface")), DEFAULT)
	return DEFAULT


## So de `AudioDirector.play_impact()` que li correspon.
static func sound(surface: StringName) -> StringName:
	match surface:
		&"flesh", &"metal", &"wood", &"glass":
			return surface
	return &"stone"

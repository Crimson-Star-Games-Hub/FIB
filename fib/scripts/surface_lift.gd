class_name SurfaceLift
extends RefCounted
## Separació mínima entre materials perquè dues cares coplanars no parpellegin.
##
## Un ribet de llautó a ras d'un moble, o una pota a ras del terra, comparteixen
## pla i la targeta gràfica no sap quina cara va davant. Cada material es pinta una
## mica més a prop de la càmera, sempre en una mesura diferent: primer per família
## (formigó, marbre, fusta, metall, ribets) i dins de la família per torns: els
## materials que es toquen en algun lloc en tenen un de fix (`surface_lift_orders.gd`)
## i la resta, per ordre d'aparició. Així el ribet sempre guanya la base i no cal refer cap malla.
##
## Només canvia la profunditat, no la forma: el shader propi (`hero_pbr`) acosta cada
## punt a la càmera per la seva mateixa línia de visió, i els `StandardMaterial3D` fan
## servir `z_clip_scale`. Aquest no és cap fracció de la distància: el que desplaça
## creix amb el quadrat (`d² × (1 - escala) / near`), i per això es calibra a
## `CLIP_REFERENCE`. Inflar la malla per les normals obria escletxes a les arestes.
##
## No substitueix la norma de separar els volums nous 1 mm (`ZfightGuard`): és la
## xarxa per al que ja està construït.

## Fraccions de la distància a la càmera: a 5 m, el màxim són uns 3 mm.
const FAMILY_STEP := 0.0001
const ORDER_STEP := 0.000008
const ORDERS := 12
## Pla proper de la càmera i distància on `z_clip_scale` separa el mateix que el shader.
const CAMERA_NEAR := 0.05
const CLIP_REFERENCE := 3.0
## Per sota d'això dues cares es continuen considerant al mateix pla.
const MIN_SEPARATION := 0.0000035
const META := &"surface_lift"
## "família/nom" del material: amb això `audit_zfight.gd` sap quins materials es toquen.
const META_ID := &"surface_lift_id"
const SHADER_PARAM := &"surface_lift"

enum Family { BASE, POLISHED, WOOD, CLOTH, METAL, TRIM }

## Trossos de nom que decideixen la família, del més específic al més general.
const NAME_FAMILIES := [
	["Brass", Family.TRIM], ["Bronze", Family.TRIM], ["Chrome", Family.METAL],
	["Paper", Family.TRIM], ["Yellow", Family.TRIM], ["Glow", Family.TRIM],
	["Light", Family.TRIM], ["Lamp", Family.TRIM], ["Screen", Family.TRIM],
	["Wax", Family.TRIM], ["Hardware", Family.TRIM],
	# Acer pintat: capa entre la fusta i el metall nu, perquè no empati amb el ferro.
	["GreenSteel", Family.CLOTH],
	["Steel", Family.METAL], ["Iron", Family.METAL], ["Gunmetal", Family.METAL],
	["Rust", Family.METAL], ["Metal", Family.METAL], ["Paint", Family.METAL],
	["Wood", Family.WOOD], ["Oak", Family.WOOD], ["Plywood", Family.WOOD],
	["Bark", Family.WOOD],
	["Fabric", Family.CLOTH], ["Linen", Family.CLOTH], ["Leather", Family.CLOTH],
	["Cloth", Family.CLOTH], ["Tarp", Family.CLOTH],
	["Wet", Family.POLISHED], ["Marble", Family.POLISHED], ["Terrazzo", Family.POLISHED],
	["Ceramic", Family.POLISHED], ["Tile", Family.POLISHED],
]

const FIXED := preload("res://scripts/surface_lift_orders.gd").ORDERS

static var _order := {}
static var _count := {}
static var _made := {}


static func family_of(mat_name: String) -> Family:
	for entry in NAME_FAMILIES:
		if mat_name.contains(String(entry[0])):
			return entry[1]
	return Family.BASE


## Separació d'una superfície: sempre la mateixa per al mateix `key`.
static func amount(family: Family, key: String) -> float:
	var id := "%d/%s" % [family, key]
	if FIXED.has(id):
		return family * FAMILY_STEP + int(FIXED[id]) * ORDER_STEP
	if not _order.has(id):
		var n := int(_count.get(family, 0))
		# El torn 0 de la primera família seria no separar gens, com un material sense tractar.
		_order[id] = 1 + n % (ORDERS - 1)
		_count[family] = n + 1
	return family * FAMILY_STEP + int(_order[id]) * ORDER_STEP


static func apply_named(mat: Material, mat_name: String) -> void:
	apply(mat, family_of(mat_name), mat_name)


static func apply(mat: Material, family: Family, key: String) -> void:
	_set_lift(mat, amount(family, key))
	mat.set_meta(META_ID, "%d/%s" % [family, key])


static func _set_lift(mat: Material, lift: float) -> void:
	if mat is BaseMaterial3D:
		var base := mat as BaseMaterial3D
		if base.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			return
		base.use_z_clip_scale = true
		base.z_clip_scale = 1.0 - lift * CAMERA_NEAR / CLIP_REFERENCE
	elif mat is ShaderMaterial:
		(mat as ShaderMaterial).set_shader_parameter(SHADER_PARAM, lift)
	else:
		return
	mat.set_meta(META, lift)


## Per als materials que cada món es fa i retinta: en lloc d'un nom fix, cada un
## agafa el torn següent de la família, a mig pas dels que sí que tenen nom.
static func apply_next(mat: Material, family: Family) -> void:
	var n := int(_made.get(family, 0))
	_made[family] = n + 1
	_set_lift(mat, family * FAMILY_STEP + (n % ORDERS + 0.5) * ORDER_STEP)


## Per a una cara impresa separada mil·límetres de la seva base (rètols): s'avança
## tant com el ribet més avançat. Sense això, de lluny la base tapa el text.
static func apply_over(mat: BaseMaterial3D) -> void:
	var lift := Family.TRIM * FAMILY_STEP + ORDERS * ORDER_STEP
	mat.use_z_clip_scale = true
	mat.z_clip_scale = 1.0 - lift * CAMERA_NEAR / CLIP_REFERENCE
	mat.set_meta(META, lift)


static func of(mat: Material) -> float:
	return float(mat.get_meta(META, 0.0)) if mat != null else 0.0

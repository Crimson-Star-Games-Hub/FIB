class_name SurfaceLift
extends RefCounted
## Separació mínima entre materials perquè dues cares coplanars no parpellegin.
##
## Un ribet de llautó a ras d'un moble, o una pota a ras del terra, comparteixen
## pla i la targeta gràfica no sap quina cara va davant. Cada família de materials
## (formigó, marbre i maó, fusta, tela, metall, ribets, paper) es pinta una mica més
## a prop de la càmera que l'anterior: el ribet sempre guanya la base i no cal
## refer cap malla.
##
## Només canvia la profunditat, i només als materials `hero_pbr`. Els
## `StandardMaterial3D` no en porten: el seu `z_clip_scale` creix amb el quadrat de
## la distància (26 cm a 5 m) i feia veure peces a través de les parets.
##
## No substitueix la norma de separar els volums nous 1 mm (`ZfightGuard`): és la
## xarxa per al que ja està construït.

## Fracció de la distància a la càmera: el paper, el màxim, avança 1,2 mm a
## 5 m. Mesurat en imatge: amb 0,00003 encara es perd algun píxel, i amb 0,00004 cap.
const FAMILY_STEP := 0.00004
const META := &"surface_lift"
const SHADER_PARAM := &"surface_lift"

enum Family { BASE, POLISHED, WOOD, CLOTH, METAL, TRIM, PAPER }

## Trossos de nom que decideixen la família, del més específic al més general.
const NAME_FAMILIES := [
	["Brass", Family.TRIM], ["Bronze", Family.TRIM], ["Chrome", Family.METAL],
	# Etiquetes: van enganxades a sobre de tot, també de les franges grogues.
	["Paper", Family.PAPER], ["Yellow", Family.TRIM], ["Glow", Family.TRIM],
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
	# El maó, davant del formigó que l'emmarca.
	["Brick", Family.POLISHED],
]

static func family_of(mat_name: String) -> Family:
	for entry in NAME_FAMILIES:
		if mat_name.contains(String(entry[0])):
			return entry[1]
	return Family.BASE


static func amount(family: Family) -> float:
	return family * FAMILY_STEP


static func apply_named(mat: Material, mat_name: String) -> void:
	var shaded := mat as ShaderMaterial
	if shaded == null:
		return
	var lift := amount(family_of(mat_name))
	shaded.set_shader_parameter(SHADER_PARAM, lift)
	mat.set_meta(META, lift)


static func of(mat: Material) -> float:
	return float(mat.get_meta(META, 0.0)) if mat != null else 0.0

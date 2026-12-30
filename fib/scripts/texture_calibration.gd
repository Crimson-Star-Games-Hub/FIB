class_name TextureCalibration
extends RefCounted
## Calibratge dels sets de textures CC0, compartit per `PbrMaterialLibrary`
## (StandardMaterial3D) i `PbrShaderMaterial` (`hero_pbr`).
##
## Els sets no arriben igualats: el relleu del `concrete034`, per exemple, és
## tan marcat que a mida real sembla paper d'alumini arrugat, i la rugositat
## mitjana de molts guixos és de 0,5 (satinat) quan el material vol ser mat.

## Rugositat mitjana mesurada de cada textura (canal G de l'ORM).
const MEAN_ROUGHNESS := {
	"asphalt026c": 0.46, "paintedplaster016": 0.65, "paintedplaster017": 0.51,
	"plaster001": 0.79, "plaster003": 0.84, "plaster007": 0.50,
	"tiles043": 0.57, "concrete034": 0.51, "concrete036": 0.53,
	"concrete042a": 0.70, "wood060": 0.67, "leather037": 0.39,
	"fabric019": 0.90, "rust009": 0.78, "carpet015": 0.69,
	"gravel043": 0.58, "ground054": 0.66, "ground080": 0.66,
	"wood051": 0.54, "wood066": 0.33, "woodsiding005": 0.72,
	"brass048a": 0.086, "corrugatedsteel009": 0.47, "metal009": 0.47,
	"metal046a": 0.20, "metal053c": 0.59, "steel032": 0.41,
}
## Color lineal mitjà de fustes i metalls. Són textures ja acolorides i, si només
## es multipliquen pel `tint`, la fusta queda gairebé negra i l'acer reflecteix
## un 3 %. Es divideixen per la mitjana: així el `tint` és el color que es veu.
const MEAN_COLOR := {
	"wood051": Vector3(0.052, 0.034, 0.027), "wood060": Vector3(0.131, 0.057, 0.030),
	"wood066": Vector3(0.100, 0.033, 0.018), "woodsiding005": Vector3(0.077, 0.037, 0.030),
	"brass048a": Vector3(0.99, 0.77, 0.33), "corrugatedsteel009": Vector3(0.22, 0.22, 0.22),
	"metal009": Vector3(0.29, 0.30, 0.31), "metal046a": Vector3(0.107, 0.107, 0.110),
	"metal053c": Vector3(0.62, 0.62, 0.62), "rust009": Vector3(0.26, 0.072, 0.025),
	"steel032": Vector3(0.20, 0.25, 0.29),
}
## Xapa escrostonada: el canal de metall diu on queda pintura i on hi ha rovell.
const PEELING: Array[String] = ["metal053c"]
## Quant es veu el rovell natural de la textura: pintura escrostonada o ferro nu.
const RUST_ON_PAINT := 0.75
const RUST_ON_IRON := 0.22
## La fusta vella és més fosca que el seu `tint`; els metalls, no.
const WOOD_LEVEL := 0.6
## Guany del mapa de normals per set (1 = tal com ve).
const NORMAL_GAIN := {
	"concrete034": 0.38, "paintedplaster017": 0.7, "plaster003": 0.7,
	"wood060": 0.5, "woodsiding005": 0.75,
}
## Només es corregeixen els materials mats: marbres, metalls i vernissos
## treuen el seu caràcter de la variació original de la textura.
const MATTE_FROM := 0.55
const MAX_GAIN := 1.9
## A fustes i metalls també es corregeix la rugositat setinada.
const MAX_GAIN_COLORED := 4.0
## Un material a mig camí entre metall i no-metall és metall pintat.
const PAINT_RANGE := Vector2(0.2, 0.65)
const BARE_METALS: Array[String] = ["Iron", "Scrap", "Pump", "Sheet"]


## Factor que porta la rugositat mitjana de la textura a `target`.
static func roughness_gain(folder: String, target: float) -> float:
	if MEAN_COLOR.has(folder):
		return clampf(target / float(MEAN_ROUGHNESS[folder]), 0.6, MAX_GAIN_COLORED)
	if target < MATTE_FROM or not MEAN_ROUGHNESS.has(folder):
		return 1.0
	return clampf(target / float(MEAN_ROUGHNESS[folder]), 1.0, MAX_GAIN)


static func normal_gain(folder: String) -> float:
	return float(NORMAL_GAIN.get(folder, 1.0))


## `tint` corregit pel color mitjà de la textura (pot passar d'1).
static func tint_for(folder: String, tint: Color) -> Color:
	if not MEAN_COLOR.has(folder):
		return tint
	var mean: Vector3 = MEAN_COLOR[folder]
	var level := WOOD_LEVEL if folder.begins_with("wood") else 1.0
	var c := tint.srgb_to_linear()
	return Color(c.r * level / mean.x, c.g * level / mean.y, c.b * level / mean.z, tint.a).linear_to_srgb()


static func is_painted_metal(mat_name: String, metallic: float) -> bool:
	if metallic <= PAINT_RANGE.x or metallic >= PAINT_RANGE.y:
		return false
	for bare in BARE_METALS:
		if mat_name.contains(bare):
			return false
	return true

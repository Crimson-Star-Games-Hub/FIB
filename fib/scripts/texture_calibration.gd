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
}
## Guany del mapa de normals per set (1 = tal com ve).
const NORMAL_GAIN := {
	"concrete034": 0.38, "paintedplaster017": 0.7, "plaster003": 0.7,
}
## Només es corregeixen els materials mats: marbres, metalls i vernissos
## treuen el seu caràcter de la variació original de la textura.
const MATTE_FROM := 0.55
const MAX_GAIN := 1.9


## Factor que porta la rugositat mitjana de la textura a `target`.
static func roughness_gain(folder: String, target: float) -> float:
	if target < MATTE_FROM or not MEAN_ROUGHNESS.has(folder):
		return 1.0
	return clampf(target / float(MEAN_ROUGHNESS[folder]), 1.0, MAX_GAIN)


static func normal_gain(folder: String) -> float:
	return float(NORMAL_GAIN.get(folder, 1.0))

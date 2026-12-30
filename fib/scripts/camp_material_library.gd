class_name CampMaterialLibrary
extends RefCounted
## Materials del **Camp dels Vàndalos** que no són a `HeroMaterialLibrary.DEFS`
## (hi té les fustes, teles, ossos i ferros `MAT_Camp*` / `MAT_Vandal*`).

const DEFS := {
	"MAT_CampStone": {
		"folder": "concrete034", "tint": Color(0.33, 0.315, 0.28), "roughness": 0.93, "uv_scale": 0.9, "normal": 1.5,
		"edge_strength": 0.25, "edge_color": Color(0.44, 0.42, 0.37), "streak": 0.0,
		"grime_color": Color(0.10, 0.085, 0.06), "grime_amount": 0.85, "variation": 0.3, "low_damp": 0.4,
	},
	"MAT_CampChar": {
		"folder": "wood051", "tint": Color(0.050, 0.046, 0.043), "roughness": 0.95, "uv_scale": 1.6, "normal": 1.8,
		"edge_strength": 0.5, "edge_color": Color(0.30, 0.29, 0.28), "streak": 0.0,
		"grime_color": Color(0.012, 0.011, 0.010), "grime_amount": 0.6, "variation": 0.35, "low_damp": 0.0,
	},
}
## Conques de les calaveres: el mateix material que a les catacumbes.
const FROM_CRYPT: Array[String] = ["MAT_CryptCavity"]


static func has_material(mat_name: String) -> bool:
	return DEFS.has(mat_name) or FROM_CRYPT.has(mat_name)


static func make(mat_name: String) -> Material:
	if FROM_CRYPT.has(mat_name):
		return preload("res://scripts/catacumbes_material_library.gd").get_material(mat_name)
	return PbrShaderMaterial.make(mat_name, DEFS[mat_name])

extends "res://scripts/caos_casco_builder.gd"
## Paleta i ajudants d'**El Ensanche**. Reutilitza el builder del Casco (pedra,
## estuc, arcs, columnes) i hi afegeix el formigó fred de la reconstrucció
## fallida. Els assets del búnquer (generadors, barreres, ràdios) es carreguen
## amb `BrutalistAssets.spawn_bunker`.

const BRUTALIST_ASSETS := preload("res://scripts/brutalist_assets.gd")


func _init(root: Node3D = null) -> void:
	super(root)
	rng.seed = 2026122603
	_add_ensanche_materials()


func _add_ensanche_materials() -> void:
	var conc := PBR.make(&"concrete")
	conc.albedo_color = Color(0.42, 0.44, 0.46)
	conc.roughness = 0.9
	mats["concrete_cold"] = conc
	var conc_pale := PBR.make(&"concrete")
	conc_pale.albedo_color = Color(0.56, 0.57, 0.56)
	conc_pale.roughness = 0.86
	mats["concrete_pale"] = conc_pale
	var steel := PBR.make(&"steel")
	steel.albedo_color = PBR.tint_for(&"steel", Color(0.34, 0.36, 0.39))
	mats["steel_cold"] = steel
	# Reixes i lletres de la Casa de Canvi.
	var gold := PBR.make(&"gold")
	gold.albedo_color = PBR.tint_for(&"gold", Color(0.9, 0.69, 0.29))
	gold.roughness = 0.25
	mats["deco_gold"] = gold


## Asset del kit del búnker per a la reconstrucció (generador, barreres, ràdios).
func brutalist(asset: String, pos: Vector3, yaw_deg: float = 0.0, scale_f: float = 1.0,
		collide: bool = false, node_name: String = "", parent: Node3D = null) -> Node3D:
	return BRUTALIST_ASSETS.spawn_bunker(parent if parent != null else scene_root, asset,
		pos, yaw_deg, scale_f, collide, node_name)


## A l'Ensanche tots els fanals són de columna.
func street_lamp(pos: Vector3, yaw_deg: float = 0.0, energy: float = 2.2,
		light_range: float = 12.0, parent: Node3D = null) -> Node3D:
	return column_lamp(pos, yaw_deg, energy, light_range, parent)

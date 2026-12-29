extends "res://scripts/caos_casco_builder.gd"
## Paleta i ajudants de **La Estación** (Ciudad Caos): maó i formigó amb sutge,
## acer de via, coure verd, balast i llums vermelles de senyal. Reutilitza els
## carregadors dels kits existents (`RasoAssets`, `CampAssets`, `FactoryAssets`,
## `BrutalistAssets`, `MansionAssets.spawn_platja`) i els materials PBR.

const FACTORY_ASSETS := preload("res://scripts/factory_assets.gd")
const BRUTALIST_ASSETS := preload("res://scripts/brutalist_assets.gd")


func _init(root: Node3D = null) -> void:
	super(root)
	rng.seed = 2026122704
	_add_estacion_materials()


func _add_estacion_materials() -> void:
	var soot := PBR.make(&"concrete_dark")
	soot.albedo_color = Color(0.085, 0.085, 0.09)
	soot.roughness = 0.94
	mats["soot"] = soot
	var ballast := PBR.make(&"concrete")
	ballast.albedo_color = Color(0.22, 0.22, 0.21)
	ballast.roughness = 0.97
	mats["ballast"] = ballast
	var rail := PBR.make(&"steel")
	rail.albedo_color = PBR.tint_for(&"steel", Color(0.28, 0.3, 0.32))
	rail.roughness = 0.42
	rail.metallic = 0.85
	mats["rail_steel"] = rail
	var verdigris := PBR.make(&"rust")
	verdigris.albedo_color = PBR.tint_for(&"rust", Color(0.24, 0.45, 0.37))
	verdigris.roughness = 0.82
	mats["verdigris"] = verdigris
	var brick_soot := PBR.make(&"concrete_dark")
	brick_soot.albedo_color = Color(0.26, 0.16, 0.12)
	brick_soot.roughness = 0.92
	mats["brick_soot"] = brick_soot
	var concrete_soot := PBR.make(&"concrete")
	concrete_soot.albedo_color = Color(0.38, 0.39, 0.39)
	concrete_soot.roughness = 0.9
	mats["concrete_soot"] = concrete_soot
	var planks := PBR.make(&"wood")
	planks.albedo_color = PBR.tint_for(&"wood", Color(0.21, 0.16, 0.12))
	planks.roughness = 0.9
	mats["planks"] = planks
	mats["signal_red"] = PBR.make_emissive(&"steel", Color(1.0, 0.14, 0.09), 2.6)
	mats["signal_amber"] = PBR.make_emissive(&"gold", Color(1.0, 0.62, 0.18), 2.0)


## Asset del kit de les fàbriques (treball, cintes, palets, ferralla...).
func factory(asset: String, pos: Vector3, yaw_deg: float = 0.0, scale_f: float = 1.0,
		collide: bool = false, node_name: String = "", parent: Node3D = null) -> Node3D:
	return FACTORY_ASSETS.spawn(parent if parent != null else scene_root, asset, pos,
		yaw_deg, scale_f, collide, node_name)


## Asset del kit del búnker (generador, armaris, caixes, barreres, ràdios...).
func brutalist(asset: String, pos: Vector3, yaw_deg: float = 0.0, scale_f: float = 1.0,
		collide: bool = false, node_name: String = "", parent: Node3D = null) -> Node3D:
	return BRUTALIST_ASSETS.spawn_bunker(parent if parent != null else scene_root, asset,
		pos, yaw_deg, scale_f, collide, node_name)

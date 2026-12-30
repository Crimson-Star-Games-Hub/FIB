extends "res://scripts/caos_casco_builder.gd"
## Paleta i ajudants d'**El Ensanche** i de l'**Embaixada de la CdE**.
## Reutilitza el builder del Casco (pedra, estuc, arcs, columnes) i hi afegeix
## el formigó fred de la reconstrucció fallida i els materials Art Deco de
## l'Embaixada (marbre negre i clar, llautó daurat, laca negra, vellut i verda
## maragda). Els assets de la mansió (Art Deco) i del búnquer (generadors,
## barreres, ràdios) es carreguen amb `MansionAssets.spawn` i
## `BrutalistAssets.spawn_bunker`.

const BRUTALIST_ASSETS := preload("res://scripts/brutalist_assets.gd")
## Lluminària del fanal de columna respecte del peu.
const LAMP_OFFSET := preload("res://scripts/raso_pilot_zone.gd").LAMP_LIGHT_OFFSET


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
	# Art Deco: marbre negre, marbre clar, llautó, laca i teles.
	var black_marble := PBR.make(&"marble")
	black_marble.albedo_color = Color(0.11, 0.11, 0.14)
	black_marble.roughness = 0.32
	mats["deco_marble"] = black_marble
	var light_marble := PBR.make(&"marble")
	light_marble.albedo_color = Color(0.74, 0.70, 0.62)
	light_marble.roughness = 0.36
	mats["deco_marble_light"] = light_marble
	var gold := PBR.make(&"gold")
	gold.albedo_color = PBR.tint_for(&"gold", Color(0.9, 0.69, 0.29))
	gold.roughness = 0.25
	mats["deco_gold"] = gold
	mats["deco_gold_glow"] = PBR.make_emissive(&"gold", Color(0.98, 0.74, 0.32), 1.35)
	var lacquer := PBR.make(&"concrete_dark")
	lacquer.albedo_color = Color(0.035, 0.033, 0.038)
	lacquer.roughness = 0.32
	lacquer.metallic = 0.12
	mats["deco_lacquer"] = lacquer
	var velvet := PBR.make(&"fabric")
	velvet.albedo_color = Color(0.26, 0.06, 0.07)
	velvet.roughness = 0.92
	mats["deco_velvet"] = velvet
	var emerald := PBR.make(&"fabric")
	emerald.albedo_color = Color(0.08, 0.22, 0.16)
	emerald.roughness = 0.88
	mats["deco_emerald"] = emerald


## Asset Art Deco de la mansió (només per a l'Embaixada, illa daurada).
func mansion(asset: String, pos: Vector3, yaw_deg: float = 0.0, scale_f: float = 1.0,
		collide: bool = false, node_name: String = "", parent: Node3D = null) -> Node3D:
	return MANSION_ASSETS.spawn(parent if parent != null else scene_root, asset, pos,
		yaw_deg, scale_f, collide, node_name)


## Asset del kit del búnker per a la reconstrucció (generador, barreres, ràdios).
func brutalist(asset: String, pos: Vector3, yaw_deg: float = 0.0, scale_f: float = 1.0,
		collide: bool = false, node_name: String = "", parent: Node3D = null) -> Node3D:
	return BRUTALIST_ASSETS.spawn_bunker(parent if parent != null else scene_root, asset,
		pos, yaw_deg, scale_f, collide, node_name)


## Fanal de columna dels carrers nous, amb la llum sota la lluminària.
func street_lamp(pos: Vector3, yaw_deg: float = 0.0, energy: float = 2.2,
		light_range: float = 12.0, parent: Node3D = null) -> Node3D:
	var target := parent if parent != null else scene_root
	var lamp := raso("lamp_column", pos, yaw_deg, 1.0, false, "Fanal", target)
	var light := OmniLight3D.new()
	light.name = "LlumFanal"
	light.position = pos + LAMP_OFFSET.rotated(Vector3.UP, deg_to_rad(yaw_deg))
	light.light_color = WARM_LIGHT
	light.light_energy = energy
	light.omni_range = light_range
	light.shadow_enabled = false
	target.add_child(light)
	night_lights.append({"light": light, "energy": energy, "range": light_range})
	add_collision_box(target, Vector3(0.42, 5.0, 0.42), pos + Vector3(0.0, 2.5, 0.0), 0.0, "ColisioFanal")
	return lamp

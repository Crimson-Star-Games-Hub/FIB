extends FactoryBuilder
## Paleta, primitives i ajudants del **Camp dels Vàndalos**.
##
## Hereta de `FactoryBuilder` (i, per tant, de `WorldBuilder`) les caixes,
## cilindres, llums i parpelleig, i de `FactoryBuilder` els rètols de placa i
## les taques. Els materials del terreny i de la fusta són PBR reals
## (`PbrMaterialLibrary` / `HeroMaterialLibrary`). Els assets del camp es
## carreguen amb `CampAssets`; els dels kits de la Platja i d'El Raso es
## reutilitzen amb `MansionAssets.spawn_platja` i `RasoAssets.spawn`.

const CAMP_ASSETS := preload("res://scripts/camp_assets.gd")
const TERRAIN_SCRIPT := preload("res://scripts/camp_terrain.gd")

const SEED := 20261220
const WARM_FIRE := Color(1.0, 0.56, 0.26)
const WARM_LANTERN := Color(1.0, 0.70, 0.38)
const DRUG_GREEN := Color(0.38, 0.95, 0.32)
const BLOOD_RED := Color(0.95, 0.16, 0.10)

func _init(root: Node3D = null) -> void:
	super(root)
	rng.seed = SEED


func _create_materials() -> void:
	super._create_materials()
	mats["dirt"] = PBR.make(&"camp_clearing")
	mats["mud"] = PBR.make(&"camp_mud")
	mats["soil"] = PBR.make(&"camp_forest_soil")
	var rough := PBR.make(&"wood")
	rough.albedo_color = PBR.tint_for(&"wood", Color(0.54, 0.40, 0.26))
	mats["wood_rough"] = rough
	mats["tarp_red"] = HeroMaterialLibrary.get_material("MAT_VandalRed")
	mats["tarp_olive"] = HeroMaterialLibrary.get_material("MAT_TarpPatch")
	mats["bone"] = HeroMaterialLibrary.get_material("MAT_VandalBone")
	mats["drug_glow"] = HeroMaterialLibrary.get_material("MAT_DrugResidue")
	mats["drug_glass"] = HeroMaterialLibrary.get_material("MAT_DrugGlass")
	mats["rope"] = MaterialFactory.make_material(Color(0.38, 0.31, 0.20), 0.95, 0.0, 0.8, 2.0, 6101)
	mats["ember"] = emissive(Color(1.0, 0.32, 0.07), 2.6, 6102)
	mats["flame"] = emissive(Color(1.0, 0.52, 0.16), 2.9, 6103)


# ============================================================================
#  Assets
# ============================================================================

func camp(asset: String, pos: Vector3, yaw_deg: float = 0.0, scale_f: float = 1.0,
		collide: bool = false, node_name: String = "", parent: Node3D = null) -> Node3D:
	return CAMP_ASSETS.spawn(parent if parent != null else scene_root, asset, pos,
		yaw_deg, scale_f, collide, node_name)


func platja(alias: String, pos: Vector3, yaw_deg: float = 0.0, scale_f: float = 1.0,
		collide: bool = false, node_name: String = "", parent: Node3D = null) -> Node3D:
	return MansionAssets.spawn_platja(parent if parent != null else scene_root, alias,
		pos, yaw_deg, scale_f, collide, node_name)


func raso(alias: String, pos: Vector3, yaw_deg: float = 0.0, scale_f: float = 1.0,
		collide: bool = false, node_name: String = "", parent: Node3D = null) -> Node3D:
	return RasoAssets.spawn(parent if parent != null else scene_root, alias, pos,
		yaw_deg, scale_f, collide, node_name)


# ============================================================================
#  Col·lisions explícites
# ============================================================================

func add_box_collision(parent: Node3D, size: Vector3, center: Vector3,
		yaw: float = 0.0, node_name: String = "Colisio") -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = center
	body.rotation.y = yaw
	parent.add_child(body, true)
	add_collision(body, size)
	return body


## Paret de col·lisió entre dos punts del pla XZ (gruix, alçada i cota base).
func add_wall_collision(parent: Node3D, a: Vector3, b: Vector3, thickness: float,
		height: float, base_y: float, node_name: String = "Muro") -> StaticBody3D:
	var dx := b.x - a.x
	var dz := b.z - a.z
	var length := sqrt(dx * dx + dz * dz)
	var yaw := atan2(dx, dz)
	var center := Vector3((a.x + b.x) * 0.5, base_y + height * 0.5, (a.z + b.z) * 0.5)
	return add_box_collision(parent, Vector3(thickness, height, length + 0.08),
		center, yaw, node_name)


func add_cylinder_collision(parent: Node3D, pos: Vector3, radius: float,
		height: float, node_name: String = "ColisioCilindre") -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos + Vector3(0.0, height * 0.5, 0.0)
	parent.add_child(body, true)
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = radius
	cyl.height = height
	shape.shape = cyl
	body.add_child(shape)
	return body


func floor_decal(kind: String, pos: Vector3, size: Vector2, rot_y: float = 0.0,
		parent: Node3D = null, opts: Dictionary = {}) -> Decal:
	var decal := DecalDresser.make_floor(kind, pos, size, rot_y, opts)
	(parent if parent != null else scene_root).add_child(decal)
	return decal


func ground(x: float, z: float) -> float:
	return TERRAIN_SCRIPT.height(x, z)

extends "res://scripts/world_builder.gd"
## Paleta, primitives i ajudants d'**El Arrabal** (Ciudad Caos).
##
## Els materials són PBR reals: `PbrMaterialLibrary` per al terra i els
## volums grans, i els materials del kit Brutalista d'El Raso
## (`RasoMaterialLibrary` / `HeroMaterialLibrary`) per a formigó, totxo,
## pintura escrostonada, xapa i fusteria. Els assets hero es col·loquen amb
## `RasoAssets`, `CampAssets` i `MansionAssets.spawn_platja`.

const PBR := preload("res://scripts/pbr_material_library.gd")
const RASO_ASSETS := preload("res://scripts/raso_assets.gd")
const CAMP_ASSETS := preload("res://scripts/camp_assets.gd")
const MANSION_ASSETS := preload("res://scripts/mansion_assets.gd")
const RASO_MATS := preload("res://scripts/raso_material_library.gd")
const SIGN_LIBRARY := preload("res://scripts/sign_library.gd")

const WARM_LIGHT := Color(1.0, 0.72, 0.4)
const FIRE_LIGHT := Color(1.0, 0.56, 0.26)
const COLD_LIGHT := Color(0.72, 0.82, 0.86)
## Lluminària del fanal de columna respecte del peu.
const LAMP_OFFSET := preload("res://scripts/raso_pilot_zone.gd").LAMP_LIGHT_OFFSET
const STEEL_GREY := Color(0.23, 0.25, 0.27)

var rng := RandomNumberGenerator.new()
## Llums de fanals que el món encén i apaga segons el factor de nit de
## `DayNight`: cada entrada {light, energy, range}.
var night_lights: Array[Dictionary] = []
## Si el districte es munta mentre es juga, cedeix el fotograma entre peça i peça (`district_world.gd`).
var pausa: Callable


func _init(root: Node3D = null) -> void:
	super(root)
	rng.seed = 20261224
	_create_materials()


func respira() -> void:
	if pausa.is_valid():
		await pausa.call()


func _create_materials() -> void:
	var conc := PBR.make(&"concrete_dark")
	conc.albedo_color = Color(0.3, 0.3, 0.27)
	mats["concrete_raw"] = conc
	var conc_mid := PBR.make(&"concrete")
	conc_mid.albedo_color = Color(0.48, 0.46, 0.41)
	mats["concrete"] = conc_mid
	var conc_light := PBR.make(&"concrete")
	conc_light.albedo_color = Color(0.62, 0.59, 0.52)
	mats["concrete_light"] = conc_light
	var board := RASO_MATS.get_material("MAT_BoardConcrete")
	mats["board"] = board if board != null else conc_mid
	var brick := RASO_MATS.get_material("MAT_BrickRaw")
	mats["brick"] = brick if brick != null else conc
	var ochre := RASO_MATS.get_material("MAT_PaintOchre")
	mats["ochre"] = ochre if ochre != null else conc_mid
	var teal := RASO_MATS.get_material("MAT_PaintTeal")
	mats["teal"] = teal if teal != null else conc_mid
	var red := RASO_MATS.get_material("MAT_PaintRedFaded")
	mats["red"] = red if red != null else conc_mid
	var white := RASO_MATS.get_material("MAT_SignWhite")
	mats["white"] = white if white != null else conc_light
	var charcoal := RASO_MATS.get_material("MAT_Charcoal")
	mats["charcoal"] = charcoal if charcoal != null else conc
	var roof := RASO_MATS.get_material("MAT_AsphaltRoof")
	mats["roof"] = roof if roof != null else conc
	var corrugated := RASO_MATS.get_material("MAT_ScrapCorrugated")
	mats["corrugated"] = corrugated if corrugated != null else roof
	var steel := PBR.make(&"steel")
	steel.albedo_color = PBR.tint_for(&"steel", STEEL_GREY)
	mats["steel"] = steel
	var rust := PBR.make(&"rust")
	mats["rust"] = rust
	var wood := PBR.make(&"plywood")
	wood.albedo_color = PBR.tint_for(&"plywood", Color(0.34, 0.24, 0.16))
	mats["wood"] = wood
	var wood_dark := PBR.make(&"church_oak")
	wood_dark.albedo_color = PBR.tint_for(&"church_oak", Color(0.15, 0.1, 0.06))
	mats["wood_dark"] = wood_dark
	var glass := RASO_MATS.get_material("MAT_GlassWindow")
	if glass == null:
		glass = RASO_MATS.get_material("MAT_GlassDirty")
	mats["glass"] = glass
	mats["lamp"] = emissive(WARM_LIGHT, 2.2, 20261224)
	mats["cold_lamp"] = emissive(COLD_LIGHT, 1.8, 20261225)
	mats["red_lamp"] = emissive(Color(1.0, 0.28, 0.16), 2.0, 20261226)


func mat(name: String) -> Material:
	if mats.has(name):
		return mats[name] as Material
	return mats["concrete"] as Material


# --- Assets hero ---------------------------------------------------------------

func raso(asset: String, pos: Vector3, yaw_deg: float = 0.0, scale_f: float = 1.0,
		collide: bool = false, node_name: String = "", parent: Node3D = null) -> Node3D:
	return RASO_ASSETS.spawn(parent if parent != null else scene_root, asset, pos,
		yaw_deg, scale_f, collide, node_name)


func camp(asset: String, pos: Vector3, yaw_deg: float = 0.0, scale_f: float = 1.0,
		collide: bool = false, node_name: String = "", parent: Node3D = null) -> Node3D:
	return CAMP_ASSETS.spawn(parent if parent != null else scene_root, asset, pos,
		yaw_deg, scale_f, collide, node_name)


func platja(asset: String, pos: Vector3, yaw_deg: float = 0.0, scale_f: float = 1.0,
		collide: bool = false, node_name: String = "", parent: Node3D = null) -> Node3D:
	return MANSION_ASSETS.spawn_platja(parent if parent != null else scene_root, asset,
		pos, yaw_deg, scale_f, collide, node_name)


func mansion_church(asset: String, pos: Vector3, yaw_deg: float = 0.0,
		scale_f: float = 1.0, collide: bool = false, node_name: String = "",
		parent: Node3D = null) -> Node3D:
	return MANSION_ASSETS.spawn_church(parent if parent != null else scene_root, asset,
		pos, yaw_deg, scale_f, collide, node_name)


func mansion_hospital(asset: String, pos: Vector3, yaw_deg: float = 0.0,
		scale_f: float = 1.0, collide: bool = false, node_name: String = "",
		parent: Node3D = null) -> Node3D:
	return MANSION_ASSETS.spawn_hospital(parent if parent != null else scene_root, asset,
		pos, yaw_deg, scale_f, collide, node_name)


# --- Primitives PBR ------------------------------------------------------------

func add_mesh_box(size: Vector3, pos: Vector3, material: Material, rot := Vector3.ZERO,
		parent: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.box(size)
	mi.material_override = material
	mi.position = pos
	mi.rotation = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	(parent if parent != null else scene_root).add_child(mi)
	return mi


func add_mesh_cylinder(radius: float, height: float, pos: Vector3, material: Material,
		rot := Vector3.ZERO, parent: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.cylinder(radius, height, 20)
	mi.material_override = material
	mi.position = pos
	mi.rotation = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	(parent if parent != null else scene_root).add_child(mi)
	return mi


func add_collision_box(parent: Node3D, size: Vector3, pos: Vector3, yaw: float = 0.0,
		node_name: String = "Colisio") -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.rotation.y = yaw
	parent.add_child(body)
	add_collision(body, size)
	return body


func add_cylinder_collision(parent: Node3D, pos: Vector3, radius: float, height: float,
		node_name: String = "ColisioCilindre") -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos + Vector3(0.0, height * 0.5, 0.0)
	parent.add_child(body)
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = radius
	cyl.height = height
	shape.shape = cyl
	body.add_child(shape)
	return body


## Fanal racionalista del kit d'El Raso amb un focus càlid que s'encén de nit.
func street_lamp(pos: Vector3, yaw_deg: float = 0.0, energy: float = 2.2,
		light_range: float = 12.0, parent: Node3D = null) -> Node3D:
	var target := parent if parent != null else scene_root
	var lamp := raso("street_lamp", pos, yaw_deg, 1.0, false, "Fanal", target)
	var a := deg_to_rad(yaw_deg)
	var off := Vector3(cos(a) * 0.95, 4.9, -sin(a) * 0.95)
	var light := OmniLight3D.new()
	light.name = "LlumFanal"
	light.position = pos + off
	light.light_color = WARM_LIGHT
	light.light_energy = energy
	light.omni_range = light_range
	light.shadow_enabled = false
	target.add_child(light)
	night_lights.append({"light": light, "energy": energy, "range": light_range})
	add_collision_box(target, Vector3(0.42, 5.0, 0.42), pos + Vector3(0.0, 2.5, 0.0),
		0.0, "ColisioFanal")
	return lamp


## Fanal de columna dels carrers de Ciudad Caos 2.0, amb la llum sota la lluminària.
func column_lamp(pos: Vector3, yaw_deg: float = 0.0, energy: float = 2.2,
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


# --- Rètols en castellà --------------------------------------------------------

## Rètol físic (planxa PBR + text pintat o Label3D shaded) mirant cap a +Z
## local girat per `yaw_deg`. El pla de la cara queda 3 mm per davant de la
## planxa perquè no comparteixin cares.
func add_sign(text: String, pos: Vector3, yaw_deg: float = 0.0, size: int = 26,
		color: Color = Color(0.92, 0.86, 0.72), parent: Node3D = null) -> Node3D:
	var root := Node3D.new()
	root.name = "Retol_" + text.replace(" ", "_")
	root.position = pos
	root.rotation_degrees.y = yaw_deg
	(parent if parent != null else scene_root).add_child(root)
	var char_w := float(size) * 0.012 * 0.62
	var w := maxf(1.0, float(text.length()) * char_w + 0.4)
	var h := maxf(0.42, float(size) * 0.012 * 1.35 + 0.2)
	var style := "factory"
	var aspect := maxf(0.2, SIGN_LIBRARY.aspect_for(text, style))
	var face_h := w / aspect
	add_mesh_box(Vector3(w, h, 0.06), Vector3(0, 0, 0), mat("charcoal"), Vector3.ZERO, root)
	var face_pos := Vector3(0, 0, 0.031)
	if SIGN_LIBRARY.make_face(root, text, Vector2(w, face_h), face_pos, style,
			{"name": "CaraRetol"}) != null:
		return root
	var label := Label3D.new()
	label.name = "CaraRetol"
	label.shaded = true
	label.text = text
	label.font_size = size
	label.pixel_size = 0.012
	label.modulate = color
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.outline_size = 2
	label.outline_modulate = Color(0.03, 0.03, 0.03)
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	label.position = face_pos
	root.add_child(label)
	return root

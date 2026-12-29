extends Node3D

const ItemPickupScript := preload("res://scripts/item_pickup.gd")
const LootContainerScript := preload("res://scripts/loot_container.gd")
const DoorScript := preload("res://scripts/door.gd")
const MaterialFactoryScript := preload("res://scripts/material_factory.gd")
const MeshFactoryScript := preload("res://scripts/mesh_factory.gd")
const PbrMaterialLibraryScript := preload("res://scripts/pbr_material_library.gd")
const ArtDecoVestibuleScript := preload("res://scripts/art_deco_vestibule.gd")
const MansionAssetsScript := preload("res://scripts/mansion_assets.gd")
const PropCollisionScript := preload("res://scripts/prop_collision.gd")
const LightProjectorLibraryScript := preload("res://scripts/light_projector_library.gd")
## Genera la mansiÃ³ de luxe Art DÃ©co (negre i daurat) de dues plantes,
## proceduralment. Estructura tancada: planta baixa social (vestÃ­bul central,
## sala de banquets, salÃ³ de ball i cuina/serveis) i planta primera noble
## (galeria superior amb barana, despatx privat amb caixa forta, habitacions
## de convidats i balcons exteriors). S'executa en arrencar l'escena.
##
## ConvenciÃ³ de coordenades: X cap a l'est, Z cap al sud, Y amunt. Les sales
## es defineixen per parets amb eixos alineats i els seus buits (portes,
## arcades i finestres) es retallen com a obertures per garantir que cap
## habitaciÃ³ quedi amb parets o sostres oberts a l'exterior.

# --- Materials (colors) ------------------------------------------------------
const MARBLE := Color(0.11, 0.11, 0.13)
const GOLD := Color(0.83, 0.65, 0.25)
const STONE := Color(0.15, 0.14, 0.12)
const METAL := Color(0.06, 0.06, 0.08)

# --- Dimensions de les plantes ----------------------------------------------
const F0 := 0.0    # sÃ²l de la planta baixa
const C0 := 6.0    # sostre de la planta baixa
const F1 := 7.0    # sÃ²l de la planta primera
const C1 := 13.0   # coberta / sostre de la planta primera
const WALL_T := 1.0
## El marc daurat de les portes (`_door_frame_*`) fa 0,4 m de gruix i entra
## 0,2 m dins l'obertura per cada banda i per dalt: les fulles de les portes
## interactives s'hi han de recolzar amb un petit marge per no encastar-s'hi
## quan giren.
const DOOR_FRAME_TRIM := 0.20
const DOOR_EDGE_MARGIN := 0.01

# --- Empremta exterior ------------------------------------------------------
const XW := -34.0  # mur oest
const XE := 34.0   # mur est
const ZN := -33.0  # mur nord
const ZS := 28.0   # mur sud

# --- Buit del vestÃ­bul (doble alÃ§ada) ---------------------------------------
const VX0 := -14.0
const VX1 := 14.0
const VZ0 := -5.0
const VZ1 := 22.0

var _marble_mat: StandardMaterial3D
var _gold_mat: StandardMaterial3D
var _glow_mat: StandardMaterial3D
var _stone_mat: StandardMaterial3D
var _stone_light_mat: StandardMaterial3D
var _metal_mat: StandardMaterial3D
var _glass_mat: ShaderMaterial
var _wood_mat: StandardMaterial3D
var _floor_wood_mat: StandardMaterial3D
var _leather_mat: StandardMaterial3D
var _fabric_mat: StandardMaterial3D


func _ready() -> void:
	_create_materials()
	# Sonda de reflexions global per a metalls i vidres realistes.
	var rp := ReflectionProbe.new()
	rp.size = Vector3(80, 20, 80)
	rp.position = Vector3(0, 6, -2)
	rp.update_mode = ReflectionProbe.UPDATE_ONCE
	rp.intensity = 0.8
	add_child(rp)
	_build_floors()
	_build_exterior_walls()
	_build_facade_details()
	_build_interior_ground()
	_build_interior_first()
	_build_staircase()
	_build_central_hall()
	_build_vestibule_details()
	_build_banquet_hall()
	_build_ballroom()
	_build_kitchen_services()
	_build_office_vip()
	_build_guest_rooms()
	_build_interactables()
	_build_railings()
	_build_balconies()
	_build_exterior_protests()
	_place_lights()
	# Fusiona les milers de peces estÃ tiques en una malla per material, un cop
	# el PropDresser ja ha llegit les malles originals.
	preload("res://scripts/static_batcher.gd").bake_deferred(self)


# ============================================================================
#  Materials i primitives
# ============================================================================

func _create_materials() -> void:
	# Textures PBR reals (CC0 d'AmbientCG) per als materials protagonistes.
	# Si els assets no s'han importat, la biblioteca cau al MaterialFactory
	# procedural i l'escena continua funcionant.
	_marble_mat = PbrMaterialLibraryScript.make(&"marble")
	_marble_mat.albedo_color = Color(0.43, 0.44, 0.49)
	_gold_mat = PbrMaterialLibraryScript.make(&"gold")
	# Or emissiu amb la mateixa textura de llautÃ³ que la resta de daurats.
	_glow_mat = PbrMaterialLibraryScript.make_emissive(&"gold", GOLD, 2.2)
	_stone_mat = PbrMaterialLibraryScript.make(&"stone")
	_stone_mat.albedo_color = Color(0.52, 0.50, 0.46)
	# Variant mÃ©s clara per als plafons de paret (contrast amb el mur fosc).
	_stone_light_mat = PbrMaterialLibraryScript.make(&"stone")
	_stone_light_mat.albedo_color = Color(0.74, 0.71, 0.65)
	_metal_mat = PbrMaterialLibraryScript.make(&"steel")
	_glass_mat = MaterialFactoryScript.make_glass(Color(0.28, 0.34, 0.36, 0.48), 50)
	# Materials addicionals per diversificar la paleta (fusta, cuir, tela).
	_wood_mat = PbrMaterialLibraryScript.make(&"wood")
	_floor_wood_mat = PbrMaterialLibraryScript.make(&"wood")
	_floor_wood_mat.albedo_color = PbrMaterialLibraryScript.tint_for(&"wood", Color(0.36, 0.23, 0.14))
	_floor_wood_mat.uv1_scale = Vector3(0.55, 0.55, 0.55)
	_leather_mat = PbrMaterialLibraryScript.make(&"leather")
	_fabric_mat = PbrMaterialLibraryScript.make(&"fabric")


func _bevel_for(size: Vector3) -> float:
	return clampf(minf(size.x, minf(size.y, size.z)) * 0.16, 0.003, 0.045)


func _add_mesh_to(parent: Node3D, size: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactoryScript.beveled_box(size, _bevel_for(size))
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _add_collision_box(parent: Node3D, size: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	parent.add_child(body)


func _add_collision_cylinder(parent: Node3D, radius: float, height: float) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = radius
	cylinder.height = height
	shape.shape = cylinder
	body.add_child(shape)
	parent.add_child(body)


func _add_sphere_to(parent: Node3D, radius: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.sphere(radius, radius * 2.0, 16, 8)
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _add_torus_to(parent: Node3D, radius: float, thickness: float, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.torus(radius - thickness * 0.5, radius + thickness * 0.5, 48, 8)
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


func _box(size: Vector3, pos: Vector3, mat: Material, collide := true) -> Node3D:
	var root := Node3D.new()
	root.name = "Box"
	root.position = pos
	add_child(root)
	_add_mesh_to(root, size, mat)
	if collide:
		_add_collision_box(root, size)
	return root


func _cylinder(radius: float, height: float, pos: Vector3, mat: Material, collide := true) -> Node3D:
	var root := Node3D.new()
	root.name = "Cylinder"
	root.position = pos
	add_child(root)
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactoryScript.smooth_cylinder(radius, height)
	mi.material_override = mat
	root.add_child(mi)
	if collide:
		_add_collision_cylinder(root, radius, height)
	return root


func _add_box_to(parent: Node, size: Vector3, pos: Vector3, mat: Material, collide := true) -> Node3D:
	var root := Node3D.new()
	root.name = "Box"
	root.position = pos
	parent.add_child(root)
	_add_mesh_to(root, size, mat)
	if collide:
		_add_collision_box(root, size)
	return root


## Llosa horitzontal (terra o sostre) entre les coordenades donades.
func _slab(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, mat: Material) -> void:
	var cx := (x0 + x1) * 0.5
	var cz := (z0 + z1) * 0.5
	_box(Vector3(x1 - x0, y1 - y0, z1 - z0), Vector3(cx, (y0 + y1) * 0.5, cz), mat)


## Retorna els trams de [lo, hi] que queden fora de les obertures donades
## (llista de parells [inici, final], en la mateixa unitat de l'eix).
func _segments(lo: float, hi: float, openings: Array) -> Array:
	var gaps: Array = []
	for o in openings:
		gaps.append([float(o[0]), float(o[1])])
	gaps.sort_custom(func(a, b): return a[0] < b[0])
	var result: Array = []
	var cur := lo
	for g in gaps:
		var a: float = clampf(g[0], lo, hi)
		var b: float = clampf(g[1], lo, hi)
		if b <= a:
			continue
		if a > cur:
			result.append([cur, a])
		cur = maxf(cur, b)
	if cur < hi:
		result.append([cur, hi])
	return result


## Paret al llarg de l'eix X (z fixa), amb obertures en coordenades X.
func _wall_x(z: float, x0: float, x1: float, y0: float, y1: float, mat: Material, openings: Array = [], thickness := WALL_T) -> void:
	for s in _segments(x0, x1, openings):
		var a: float = s[0]
		var b: float = s[1]
		_box(Vector3(b - a, y1 - y0, thickness), Vector3((a + b) * 0.5, (y0 + y1) * 0.5, z), mat)


## Paret al llarg de l'eix Z (x fixa), amb obertures en coordenades Z.
func _wall_z(x: float, z0: float, z1: float, y0: float, y1: float, mat: Material, openings: Array = [], thickness := WALL_T) -> void:
	for s in _segments(z0, z1, openings):
		var a: float = s[0]
		var b: float = s[1]
		_box(Vector3(thickness, y1 - y0, b - a), Vector3(x, (y0 + y1) * 0.5, (a + b) * 0.5), mat)


# ============================================================================
#  Finestres, marcs i frises
# ============================================================================

## Finestra amb vidre lluminÃ³s (colÂ·lisionable, per tancar l'exterior), marc
## daurat, ampit i massissos de tancament a sota i a sobre (perquÃ¨ el buit de
## la paret quedi tancat). `normal` apunta cap a l'interior de la sala.
func _window(center: Vector3, normal: Vector3, width: float, height: float) -> void:
	# La planta es dedueix de l'alÃ§ada del centre de la finestra
	var floor_y := 0.0
	var ceil_y := C0
	if center.y >= F1:
		floor_y = F1
		ceil_y = C1
	var sill_top := center.y - height * 0.5
	var header_bottom := center.y + height * 0.5

	if absf(normal.x) > 0.5:
		_box(Vector3(0.6, height, width), center, _glass_mat)
		_box(Vector3(1.2, 0.18, width + 0.2), center + Vector3(0.0, height * 0.5, 0.0), _gold_mat, false)
		_box(Vector3(1.2, 0.18, width + 0.2), center + Vector3(0.0, -height * 0.5, 0.0), _gold_mat, false)
		_box(Vector3(1.2, height, 0.18), center + Vector3(0.0, 0.0, width * 0.5), _gold_mat, false)
		_box(Vector3(1.2, height, 0.18), center + Vector3(0.0, 0.0, -width * 0.5), _gold_mat, false)
		_box(Vector3(1.4, 0.12, width + 0.4), center + Vector3(0.0, -height * 0.5 - 0.06, 0.0), _gold_mat, false)
		if sill_top > floor_y:
			_box(Vector3(1.0, sill_top - floor_y, width), Vector3(center.x, (floor_y + sill_top) * 0.5, center.z), _stone_mat)
		if header_bottom < ceil_y:
			_box(Vector3(1.0, ceil_y - header_bottom, width), Vector3(center.x, (header_bottom + ceil_y) * 0.5, center.z), _stone_mat)
	else:
		_box(Vector3(width, height, 0.6), center, _glass_mat)
		_box(Vector3(width + 0.2, 0.18, 1.2), center + Vector3(0.0, height * 0.5, 0.0), _gold_mat, false)
		_box(Vector3(width + 0.2, 0.18, 1.2), center + Vector3(0.0, -height * 0.5, 0.0), _gold_mat, false)
		_box(Vector3(0.18, height, 1.2), center + Vector3(width * 0.5, 0.0, 0.0), _gold_mat, false)
		_box(Vector3(0.18, height, 1.2), center + Vector3(-width * 0.5, 0.0, 0.0), _gold_mat, false)
		_box(Vector3(width + 0.4, 0.12, 1.4), center + Vector3(0.0, -height * 0.5 - 0.06, 0.0), _gold_mat, false)
		if sill_top > floor_y:
			_box(Vector3(width, sill_top - floor_y, 1.0), Vector3(center.x, (floor_y + sill_top) * 0.5, center.z), _stone_mat)
		if header_bottom < ceil_y:
			_box(Vector3(width, ceil_y - header_bottom, 1.0), Vector3(center.x, (header_bottom + ceil_y) * 0.5, center.z), _stone_mat)

	# Muntants i travesses de llautÃ³ (llenguatge Art Deco de ferro i vidre)
	if absf(normal.x) > 0.5:
		_box(Vector3(0.74, height, 0.09), center, _gold_mat, false)
		_box(Vector3(0.72, height, 0.045), center + Vector3(0.0, 0.0, width * 0.24), _gold_mat, false)
		_box(Vector3(0.72, height, 0.045), center + Vector3(0.0, 0.0, -width * 0.24), _gold_mat, false)
		_box(Vector3(0.74, 0.075, width), center + Vector3(0.0, height * 0.12, 0.0), _gold_mat, false)
		_box(Vector3(0.72, 0.05, width), center + Vector3(0.0, -height * 0.28, 0.0), _gold_mat, false)
	else:
		_box(Vector3(0.09, height, 0.74), center, _gold_mat, false)
		_box(Vector3(0.045, height, 0.72), center + Vector3(width * 0.24, 0.0, 0.0), _gold_mat, false)
		_box(Vector3(0.045, height, 0.72), center + Vector3(-width * 0.24, 0.0, 0.0), _gold_mat, false)
		_box(Vector3(width, 0.075, 0.74), center + Vector3(0.0, height * 0.12, 0.0), _gold_mat, false)
		_box(Vector3(width, 0.05, 0.72), center + Vector3(0.0, -height * 0.28, 0.0), _gold_mat, false)


## Marc daurat d'una porta oberta en una paret que discorre al llarg de Z
## (x fixa); l'obertura va de z0 a z1.
func _door_frame_z(x: float, z0: float, z1: float, y0: float, y1: float) -> void:
	var hw := 0.4
	# ColÂ·lisionables: els muntants i la llinda daurats sÃ³n contorns reals de
	# l'obertura i no s'han de poder travessar.
	_box(Vector3(1.4, y1 - y0, hw), Vector3(x, (y0 + y1) * 0.5, z0), _gold_mat)
	_box(Vector3(1.4, y1 - y0, hw), Vector3(x, (y0 + y1) * 0.5, z1), _gold_mat)
	_box(Vector3(1.4, hw, z1 - z0), Vector3(x, y1, (z0 + z1) * 0.5), _gold_mat)


## Marc daurat d'una porta oberta en una paret que discorre al llarg de X
## (z fixa); l'obertura va de x0 a x1.
func _door_frame_x(z: float, x0: float, x1: float, y0: float, y1: float) -> void:
	var hw := 0.4
	# ColÂ·lisionables: els muntants i la llinda daurats sÃ³n contorns reals de
	# l'obertura i no s'han de poder travessar.
	_box(Vector3(hw, y1 - y0, 1.4), Vector3(x0, (y0 + y1) * 0.5, z), _gold_mat)
	_box(Vector3(hw, y1 - y0, 1.4), Vector3(x1, (y0 + y1) * 0.5, z), _gold_mat)
	_box(Vector3(x1 - x0, hw, 1.4), Vector3((x0 + x1) * 0.5, y1, z), _gold_mat)


## Frisa daurada decorativa al llarg de l'eix X (paret amb z fixa).
## ColÂ·lisionable: Ã©s un contorn arquitectÃ²nic que no s'ha de poder travessar.
func _frieze_x(z: float, x0: float, x1: float, y: float) -> void:
	_box(Vector3(x1 - x0, 0.4, 1.4), Vector3((x0 + x1) * 0.5, y, z), _gold_mat)


## Frisa daurada decorativa al llarg de l'eix Z (paret amb x fixa).
## ColÂ·lisionable: Ã©s un contorn arquitectÃ²nic que no s'ha de poder travessar.
func _frieze_z(x: float, z0: float, z1: float, y: float) -> void:
	_box(Vector3(1.4, 0.4, z1 - z0), Vector3(x, y, (z0 + z1) * 0.5), _gold_mat)


## Punt de la cara interior d'una paret on penjar-hi decoraciÃ³ (aplics o
## quadres). `axis` Ã©s "x" (mur oest/est) o "z" (mur nord/sud); `wall_pos` Ã©s
## la coordenada central del mur; `side` Ã©s +1 si la sala Ã©s al costat positiu
## de l'eix i -1 si al negatiu; `along` i `height` sÃ³n les altres coordenades.
func _wall_point(axis: String, wall_pos: float, side: float, along: float, height: float) -> Vector3:
	var face := wall_pos + side * 0.7  # 0.5 de mig gruix + 0.2 de marge
	if axis == "x":
		return Vector3(face, height, along)
	return Vector3(along, height, face)


## OrientaciÃ³ (yaw) d'un quadre perquÃ¨ miri cap a l'interior de la sala.
func _wall_yaw(axis: String, side: float) -> float:
	if axis == "x":
		return PI / 2.0 * side
	return 0.0 if side > 0.0 else PI


# ============================================================================
#  Sols i sostres
# ============================================================================

func _build_floors() -> void:
	# Terra de marbre de la planta baixa
	_slab(XW, XE, ZN, ZS, -0.6, F0, _marble_mat)
	# Graella daurada incrustada al terra
	# Incrustacions planes (gruix 6 mm): queden per sota de catifes i mobles,
	# sense z-fighting ni travessar els props recolzats al terra.
	for i in range(-6, 7):
		_box(Vector3(XE - XW, 0.006, 0.15), Vector3(0.0, 0.0005, float(i) * 5.0), _gold_mat, false)
		_box(Vector3(0.15, 0.006, ZS - ZN), Vector3(float(i) * 5.0, 0.0015, (ZN + ZS) * 0.5), _gold_mat, false)

	# Sol de la planta primera: un anell al voltant del buit del vestÃ­bul.
	# Nord i sud cobreixen tota l'amplada; oest i est cobreixen la franja
	# entre el buit i els murs exteriors. Les cantonades queden cobertes.
	_slab(XW, XE, ZN, VZ0, 6.0, F1, _floor_wood_mat)     # franja nord
	_slab(XW, XE, VZ1, ZS, 6.0, F1, _floor_wood_mat)     # franja sud
	_slab(XW, VX0, VZ0, VZ1, 6.0, F1, _floor_wood_mat)   # franja oest
	_slab(VX1, XE, VZ0, VZ1, 6.0, F1, _floor_wood_mat)   # franja est

	# Coberta sobre tota l'empremta (tambÃ© tanca el buit del vestÃ­bul)
	_slab(XW, XE, ZN, ZS, C1, C1 + 0.6, _stone_mat)


# ============================================================================
#  Murs exteriors
# ============================================================================

func _build_exterior_walls() -> void:
	# --- Mur nord (planta baixa i primera) ---------------------------------
	_wall_x(ZN, XW, XE, F0, C0, _stone_mat, [[-26, -20], [-1, 1], [20, 26]])
	_wall_x(ZN, XW, XE, F1, C1, _stone_mat, [[-26, -20], [20, 26]])
	_window(Vector3(-23.0, 3.2, ZN), Vector3(0, 0, 1), 6.0, 4.0)   # cuina
	_window(Vector3(23.0, 3.2, ZN), Vector3(0, 0, 1), 6.0, 4.0)    # rebost
	_window(Vector3(-23.0, 10.0, ZN), Vector3(0, 0, 1), 6.0, 4.0)  # despatx
	_window(Vector3(23.0, 10.0, ZN), Vector3(0, 0, 1), 6.0, 4.0)   # habitaciÃ³
	_door_frame_x(ZN, -1.0, 1.0, F0, C0 - 1.5)                     # porta de servei

	# --- Mur sud (planta baixa i primera) ---------------------------------
	_wall_x(ZS, XW, XE, F0, C0, _stone_mat, [[-28, -20], [-12, -5], [5, 12], [20, 28]])
	_wall_x(ZS, XW, XE, F1, C1, _stone_mat, [[-26, -20], [-8, 8], [20, 26]])
	_window(Vector3(-24.0, 3.2, ZS), Vector3(0, 0, -1), 8.0, 4.0)   # banquet
	_window(Vector3(-8.5, 3.2, ZS), Vector3(0, 0, -1), 7.0, 4.0)    # rebedor
	_window(Vector3(8.5, 3.2, ZS), Vector3(0, 0, -1), 7.0, 4.0)     # rebedor
	_window(Vector3(24.0, 3.2, ZS), Vector3(0, 0, -1), 8.0, 4.0)    # salÃ³
	_window(Vector3(-23.0, 10.0, ZS), Vector3(0, 0, -1), 6.0, 4.0)
	_window(Vector3(0.0, 10.0, ZS), Vector3(0, 0, -1), 16.0, 4.0)   # galeria sud
	_window(Vector3(23.0, 10.0, ZS), Vector3(0, 0, -1), 6.0, 4.0)

	# --- Mur oest (planta baixa i primera) --------------------------------
	_wall_z(XW, ZN, ZS, F0, C0, _stone_mat, [[-28, -22], [-3, 3], [7, 13], [17, 23]])
	_wall_z(XW, ZN, ZS, F1, C1, _stone_mat, [[-24, -18], [-4, 0], [1, 3], [12, 14], [18, 22]])
	_window(Vector3(XW, 3.8, -25.0), Vector3(1, 0, 0), 6.0, 2.4)     # finestra alta de cuina
	_window(Vector3(XW, 3.2, 0.0), Vector3(1, 0, 0), 6.0, 4.0)       # banquet (finestrals)
	_window(Vector3(XW, 3.2, 10.0), Vector3(1, 0, 0), 6.0, 4.0)
	_window(Vector3(XW, 3.2, 20.0), Vector3(1, 0, 0), 6.0, 4.0)
	_window(Vector3(XW, 10.0, -21.0), Vector3(1, 0, 0), 6.0, 4.0)   # despatx
	_window(Vector3(XW, 10.0, -2.0), Vector3(1, 0, 0), 4.0, 4.0)    # habitaciÃ³ oest
	_window(Vector3(XW, 10.0, 20.0), Vector3(1, 0, 0), 4.0, 4.0)
	_door_frame_z(XW, 1.0, 3.0, F1, C1 - 1.5)                        # porta balcÃ³
	_door_frame_z(XW, 12.0, 14.0, F1, C1 - 1.5)

	# --- Mur est (planta baixa i primera) --------------------------------
	_wall_z(XE, ZN, ZS, F0, C0, _stone_mat, [[-28, -22], [-3, 3], [7, 13], [17, 23]])
	_wall_z(XE, ZN, ZS, F1, C1, _stone_mat, [[-24, -18], [-4, 0], [1, 3], [12, 14], [18, 22]])
	_window(Vector3(XE, 3.8, -25.0), Vector3(-1, 0, 0), 6.0, 2.4)
	_window(Vector3(XE, 3.2, 0.0), Vector3(-1, 0, 0), 6.0, 4.0)      # salÃ³ de ball
	_window(Vector3(XE, 3.2, 10.0), Vector3(-1, 0, 0), 6.0, 4.0)
	_window(Vector3(XE, 3.2, 20.0), Vector3(-1, 0, 0), 6.0, 4.0)
	_window(Vector3(XE, 10.0, -21.0), Vector3(-1, 0, 0), 6.0, 4.0)
	_window(Vector3(XE, 10.0, -2.0), Vector3(-1, 0, 0), 4.0, 4.0)
	_window(Vector3(XE, 10.0, 20.0), Vector3(-1, 0, 0), 4.0, 4.0)
	_door_frame_z(XE, 1.0, 3.0, F1, C1 - 1.5)
	_door_frame_z(XE, 12.0, 14.0, F1, C1 - 1.5)


# ============================================================================
#  FaÃ§ana Art Deco: portal, pilastres, cornises, timpÃ  i escales
# ============================================================================

func _build_facade_details() -> void:
	var zf := 28.5  # cara exterior del mur sud
	_build_entry_portal(zf)
	# Pilastres verticals estriats entre les finestres del sud
	for x in [-16.5, 16.5, -29.3, 29.3]:
		_box(Vector3(0.84, 0.46, 0.44), Vector3(x, 0.23, zf + 0.15), _stone_mat)
		_box(Vector3(0.68, 11.15, 0.36), Vector3(x, 6.03, zf + 0.16), _stone_mat)
		_box(Vector3(0.78, 0.18, 0.44), Vector3(x, 11.68, zf + 0.16), _gold_mat, false)
		_box(Vector3(0.52, 0.34, 0.40), Vector3(x, 11.94, zf + 0.16), _stone_light_mat, false)
		_box(Vector3(0.66, 0.14, 0.44), Vector3(x, 12.18, zf + 0.16), _gold_mat, false)
		for k in range(3):
			_box(Vector3(0.05, 10.5, 0.05), Vector3(x + float(k - 1) * 0.15, 6.0, zf + 0.35),
				_stone_light_mat, false)
	# Cornises perimetrals a les dues plantes
	for z in [zf + 0.02, -28.5 - 0.02]:
		_box(Vector3(69.7, 0.24, 0.58), Vector3(0.0, 6.08, z), _stone_mat)
		_box(Vector3(69.8, 0.07, 0.64), Vector3(0.0, 5.91, z), _gold_mat, false)
		_box(Vector3(69.9, 0.30, 0.66), Vector3(0.0, 13.25, z), _stone_mat)
		_box(Vector3(70.0, 0.09, 0.72), Vector3(0.0, 13.06, z), _gold_mat, false)
	for x in [34.5, -34.5]:
		_box(Vector3(0.58, 0.24, 58.6), Vector3(x, 6.08, -2.5), _stone_mat)
		_box(Vector3(0.64, 0.07, 58.7), Vector3(x, 5.91, -2.5), _gold_mat, false)
		_box(Vector3(0.66, 0.30, 58.8), Vector3(x, 13.25, -2.5), _stone_mat)
		_box(Vector3(0.72, 0.09, 58.9), Vector3(x, 13.06, -2.5), _gold_mat, false)
	# Coronament esglaonat de la faÃ§ana sud
	for x in [-32.0, -16.5, 16.5, 32.0]:
		_box(Vector3(1.05, 0.85, 0.30), Vector3(x, 13.75, zf - 0.05), _stone_mat)
		_box(Vector3(0.72, 0.38, 0.26), Vector3(x, 14.36, zf - 0.05), _stone_light_mat)
		_box(Vector3(0.82, 0.09, 0.30), Vector3(x, 14.12, zf - 0.05), _gold_mat, false)
	for x in [-22.0, -11.0, 11.0, 22.0]:
		_box(Vector3(4.0, 0.42, 0.26), Vector3(x, 13.56, zf - 0.05), _stone_light_mat)
	# Aplics Art Deco a la faÃ§ana (entre portes i finestres)
	for p in [Vector3(-4.35, 4.05, zf + 0.46), Vector3(4.35, 4.05, zf + 0.46),
			Vector3(-16.5, 3.95, zf + 0.37), Vector3(16.5, 3.95, zf + 0.37),
			Vector3(-29.3, 3.95, zf + 0.37), Vector3(29.3, 3.95, zf + 0.37)]:
		var wrapper: Node3D = MansionAssetsScript.spawn(self, "sconce", p, 0.0)
		if wrapper != null:
			var o := OmniLight3D.new()
			o.light_color = Color(1.0, 0.72, 0.40)
			o.light_energy = 1.35
			o.omni_range = 10.0
			o.omni_attenuation = 1.3
			o.position = Vector3(0.0, 0.13, 0.46)
			wrapper.add_child(o)


func _build_entry_portal(zf: float) -> void:
	# Pilastres bessones flanquejant la porta
	for sx in [-1.0, 1.0]:
		var px: float = sx * 4.35
		_box(Vector3(0.96, 0.50, 0.56), Vector3(px, 0.25, zf + 0.18), _stone_mat)
		_box(Vector3(0.80, 4.92, 0.46), Vector3(px, 2.96, zf + 0.20), _stone_mat)
		_box(Vector3(0.86, 0.22, 0.52), Vector3(px, 5.50, zf + 0.20), _gold_mat, false)
		_box(Vector3(0.62, 0.34, 0.48), Vector3(px, 5.78, zf + 0.20), _stone_light_mat, false)
		_box(Vector3(0.72, 0.16, 0.52), Vector3(px, 5.98, zf + 0.20), _gold_mat, false)
		for k in range(3):
			_box(Vector3(0.06, 4.55, 0.05), Vector3(px + float(k - 1) * 0.17, 2.96, zf + 0.44),
				_stone_light_mat, false)
		_box(Vector3(0.13, 4.62, 0.32), Vector3(sx * 2.86, 2.44, zf + 0.16), _gold_mat, false)
	# Entaulament esglaonat sobre la porta
	_box(Vector3(9.9, 0.44, 0.64), Vector3(0.0, 5.82, zf + 0.18), _stone_mat)
	_box(Vector3(10.1, 0.11, 0.70), Vector3(0.0, 5.55, zf + 0.18), _gold_mat, false)
	_box(Vector3(7.7, 0.40, 0.58), Vector3(0.0, 6.26, zf + 0.16), _stone_light_mat)
	_box(Vector3(8.4, 0.13, 0.64), Vector3(0.0, 6.51, zf + 0.16), _gold_mat, false)
	_box(Vector3(4.9, 0.50, 0.54), Vector3(0.0, 6.82, zf + 0.14), _stone_mat)
	_box(Vector3(5.4, 0.12, 0.60), Vector3(0.0, 7.11, zf + 0.14), _gold_mat, false)
	# Porta de doble fulla amb panells, reedes i tiradors de llautÃ³
	for sx in [-1.0, 1.0]:
		var dx: float = sx * 1.33
		_box(Vector3(2.50, 4.25, 0.20), Vector3(dx, 2.15, zf + 0.02), _wood_mat)
		_box(Vector3(1.82, 2.52, 0.035), Vector3(dx, 2.02, zf + 0.125), _marble_mat, false)
		# Marc del plafÃ³
		for sy in [-1.0, 1.0]:
			_box(Vector3(1.92, 0.07, 0.07), Vector3(dx, 2.02 + sy * 1.29, zf + 0.16), _gold_mat, false)
		for sx2 in [-1.0, 1.0]:
			_box(Vector3(0.07, 2.60, 0.07), Vector3(dx + sx2 * 0.94, 2.02, zf + 0.16), _gold_mat, false)
		# Reedures verticals daurades
		for k in range(3):
			var rx: float = dx + float(k - 1) * 0.34
			_box(Vector3(0.055, 2.28, 0.045), Vector3(rx, 2.02, zf + 0.165), _gold_mat, false)
		_box(Vector3(1.70, 0.05, 0.045), Vector3(dx, 2.02, zf + 0.165), _gold_mat, false)
		# Escut escalonat sota el plafÃ³
		_box(Vector3(1.55, 0.10, 0.06), Vector3(dx, 3.55, zf + 0.15), _gold_mat, false)
		_box(Vector3(1.10, 0.10, 0.06), Vector3(dx, 3.74, zf + 0.15), _gold_mat, false)
		_box(Vector3(0.60, 0.10, 0.06), Vector3(dx, 3.93, zf + 0.15), _gold_mat, false)
		# Tirador
		_box(Vector3(0.07, 0.95, 0.12), Vector3(dx - sx * 0.96, 2.05, zf + 0.22), _gold_mat, false)
		_box(Vector3(0.18, 0.12, 0.12), Vector3(dx - sx * 0.96, 2.48, zf + 0.18), _gold_mat, false)
		_box(Vector3(0.18, 0.12, 0.12), Vector3(dx - sx * 0.96, 1.62, zf + 0.18), _gold_mat, false)
	# TimpÃ : sol radiant de llautÃ³
	_build_entry_sunburst(Vector3(0.0, 5.34, zf + 0.54))
	for lx in [-0.9, 0.9]:
		var dl := OmniLight3D.new()
		dl.light_color = Color(1.0, 0.78, 0.50)
		dl.light_energy = 1.1
		dl.omni_range = 7.5
		dl.omni_attenuation = 1.3
		dl.position = Vector3(lx, 3.1, zf + 1.7)
		add_child(dl)
	# Graons de pedra
	_box(Vector3(8.8, 0.12, 0.9), Vector3(0.0, 0.06, zf + 0.55), _stone_mat, false)
	_box(Vector3(9.6, 0.12, 0.85), Vector3(0.0, 0.03, zf + 1.30), _stone_light_mat, false)
	_box(Vector3(10.4, 0.08, 0.8), Vector3(0.0, 0.02, zf + 2.05), _stone_mat, false)


func _build_entry_sunburst(center: Vector3) -> void:
	var pivot := Node3D.new()
	pivot.position = center
	add_child(pivot)
	var disc := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.20
	cm.bottom_radius = 0.20
	cm.height = 0.09
	cm.radial_segments = 32
	disc.mesh = cm
	disc.material_override = _gold_mat
	disc.rotation_degrees.x = 90.0
	pivot.add_child(disc)
	var disc_core := MeshInstance3D.new()
	var cm2 := CylinderMesh.new()
	cm2.top_radius = 0.10
	cm2.bottom_radius = 0.10
	cm2.height = 0.11
	cm2.radial_segments = 24
	disc_core.mesh = cm2
	disc_core.material_override = _glow_mat
	disc_core.rotation_degrees.x = 90.0
	disc_core.position = Vector3(0.0, 0.0, 0.02)
	pivot.add_child(disc_core)
	for i in range(11):
		var ray := Node3D.new()
		ray.rotation.z = deg_to_rad(-70.0 + float(i) * 14.0)
		pivot.add_child(ray)
		var mi := MeshInstance3D.new()
		var length := 0.40 if i % 2 == 0 else 0.28
		mi.mesh = MeshFactoryScript.beveled_box(Vector3(0.055, length, 0.075), 0.012)
		mi.material_override = _gold_mat
		mi.position = Vector3(0.0, 0.22 + length * 0.5, 0.0)
		ray.add_child(mi)


# ============================================================================
#  Murs interiors â€” planta baixa
# ============================================================================

func _build_interior_ground() -> void:
	# Paret nord de la zona noble (separa cuina/serveis de les sales principals)
	_wall_x(VZ0, XW, XE, F0, C0, _stone_mat, [[-27, -24], [24, 27]])
	_frieze_x(VZ0, XW, XE, 5.6)
	_door_frame_x(VZ0, -27.0, -24.0, F0, C0 - 1.5)   # cuina â†’ banquet
	_door_frame_x(VZ0, 24.0, 27.0, F0, C0 - 1.5)     # rebost â†’ salÃ³

	# Paret oest del vestÃ­bul (arcades cap a la sala de banquets)
	_wall_z(VX0, VZ0, ZS, F0, C0, _stone_mat, [[-1.5, 3.5], [11, 16]])
	_frieze_z(VX0, VZ0, ZS, 5.6)
	_door_frame_z(VX0, -1.5, 3.5, F0, C0 - 1.0)
	_door_frame_z(VX0, 11.0, 16.0, F0, C0 - 1.0)

	# Paret est del vestÃ­bul (arcades cap al salÃ³ de ball)
	_wall_z(VX1, VZ0, ZS, F0, C0, _stone_mat, [[-1.5, 3.5], [11, 16]])
	_frieze_z(VX1, VZ0, ZS, 5.6)
	_door_frame_z(VX1, -1.5, 3.5, F0, C0 - 1.0)
	_door_frame_z(VX1, 11.0, 16.0, F0, C0 - 1.0)

	# Paret sud del vestÃ­bul (pas cap al rebedor)
	_wall_x(VZ1, VX0, VX1, F0, C0, _stone_mat, [[-8, 8]])
	_frieze_x(VZ1, VX0, VX1, 5.6)
	_door_frame_x(VZ1, -8.0, 8.0, F0, C0 - 1.0)

	# PassadÃ­s de servei (entre cuina i rebost)
	_wall_z(-3.0, ZN, VZ0, F0, C0, _stone_mat, [[-24, -22]])
	_wall_z(3.0, ZN, VZ0, F0, C0, _stone_mat, [[-24, -22]])
	_door_frame_z(-3.0, -24.0, -22.0, F0, C0 - 1.5)
	_door_frame_z(3.0, -24.0, -22.0, F0, C0 - 1.5)


# ============================================================================
#  Murs interiors â€” planta primera
# ============================================================================

func _build_interior_first() -> void:
	# Paret que tanca la galeria nord i separa l'ala nord (despatx, convidats)
	_wall_x(-8.0, XW, XE, F1, C1, _stone_mat, [[-3, 3]])
	_frieze_x(-8.0, XW, XE, 12.6)
	_door_frame_x(-8.0, -3.0, 3.0, F1, C1 - 1.5)

	# Parets de les habitacions de l'ala oest i est
	_wall_z(-17.0, -8.0, ZS, F1, C1, _stone_mat, [[1, 3], [12, 14]])
	_wall_z(17.0, -8.0, ZS, F1, C1, _stone_mat, [[1, 3], [12, 14]])
	_frieze_z(-17.0, -8.0, ZS, 12.6)
	_frieze_z(17.0, -8.0, ZS, 12.6)
	_door_frame_z(-17.0, 1.0, 3.0, F1, C1 - 1.5)
	_door_frame_z(-17.0, 12.0, 14.0, F1, C1 - 1.5)
	_door_frame_z(17.0, 1.0, 3.0, F1, C1 - 1.5)
	_door_frame_z(17.0, 12.0, 14.0, F1, C1 - 1.5)

	# SeparaciÃ³ entre les dues habitacions de cada ala lateral
	_wall_x(9.0, XW, -17.0, F1, C1, _stone_mat)
	_wall_x(9.0, 17.0, XE, F1, C1, _stone_mat)

	# Ala nord: passadÃ­s central, despatx i habitacions de convidats
	_wall_z(-3.0, ZN, -8.0, F1, C1, _stone_mat, [[-22, -20]])
	_wall_z(3.0, ZN, -8.0, F1, C1, _stone_mat, [[-22, -20]])
	_wall_z(18.0, ZN, -8.0, F1, C1, _stone_mat, [[-22, -20]])
	_door_frame_z(-3.0, -22.0, -20.0, F1, C1 - 1.5)
	_door_frame_z(3.0, -22.0, -20.0, F1, C1 - 1.5)
	_door_frame_z(18.0, -22.0, -20.0, F1, C1 - 1.5)


# ============================================================================
#  Escala monumental
# ============================================================================

func _build_staircase() -> void:
	# Escala de 14 graons (0.5 d'alt i de petjada) des del vestÃ­bul fins a la
	# galeria nord. Cada graÃ³ Ã©s sÃ²lid (des de terra) per formar una rampa.
	for i in range(14):
		var top_y := 0.5 * float(i + 1)
		var z_center := 1.75 - 0.5 * float(i)
		_box(Vector3(10.0, top_y, 0.5), Vector3(0.0, top_y * 0.5, z_center), _marble_mat)
		_box(Vector3(10.4, 0.06, 0.5), Vector3(0.0, top_y + 0.03, z_center), _gold_mat, false)
		# Catifa central de la noblesa, amb rivets daurats.
		_box(Vector3(2.8, 0.025, 0.46), Vector3(0.0, top_y + 0.012, z_center), _fabric_mat, false)
		_box(Vector3(0.07, 0.035, 0.46), Vector3(-1.45, top_y + 0.018, z_center), _gold_mat, false)
		_box(Vector3(0.07, 0.035, 0.46), Vector3(1.45, top_y + 0.018, z_center), _gold_mat, false)


# ============================================================================
#  VestÃ­bul central (monument, columnes i llums)
# ============================================================================

func _build_central_hall() -> void:
	_build_monument(Vector3(0.0, 0.0, 9.0))

	# Columnes que flanquegen el monument i l'eix del vestÃ­bul
	for z in [-3.0, 9.0, 21.0]:
		_build_column(Vector3(-11.0, 0.0, z), 11.0)
		_build_column(Vector3(11.0, 0.0, z), 11.0)
	_build_column(Vector3(-6.0, 0.0, 21.0), 11.0)
	_build_column(Vector3(6.0, 0.0, 21.0), 11.0)

	# Llums d'aranya grans penjades de la coberta
	_build_chandelier(Vector3(-6.0, 0.0, 6.0), C1)
	_build_chandelier(Vector3(6.0, 0.0, 6.0), C1)
	_build_chandelier(Vector3(0.0, 0.0, 16.0), C1)

	# Aplics que emmarquen l'escala i l'entrada sud.
	_build_wall_sconce(Vector3(-7.0, 3.4, VZ0 + 0.7), 0.0)
	_build_wall_sconce(Vector3(7.0, 3.4, VZ0 + 0.7), 0.0)
	# Allunyats de les columnes de la cantonada sud (x = Â±11).
	_build_wall_sconce(Vector3(-12.85, 3.2, VZ1 - 0.7), PI)
	_build_wall_sconce(Vector3(12.85, 3.2, VZ1 - 0.7), PI)

	# La llum principal del vestÃ­bul viu a `_place_lights()` (amb ombres); no
	# n'hi ha d'haver una segona sense ombres al mateix punt.


## SÃ²cols, cornises, plafons, cassetons i medallÃ³ del vestÃ­bul. Viu a
## `art_deco_vestibule.gd` perquÃ¨ aquest builder ja Ã©s prou gran.
func _build_vestibule_details() -> void:
	var details := ArtDecoVestibuleScript.new()
	details.build(self, {
		"gold": _gold_mat,
		"marble": _marble_mat,
		"stone": _stone_mat,
		"stone_light": _stone_light_mat,
		"glow": _glow_mat,
	})


## Monument central: escalinat tronc piramidal amb bandes daurades i un
## obelisc lluminÃ³s coronat.
func _build_monument(center: Vector3) -> void:
	# Obelisc Art Deco amb graons, incrustacions i llanterna (asset Blender).
	MansionAssetsScript.spawn(self, "monument", Vector3(center.x, 0.0, center.z))
	# ColÂ·lisiÃ³ dels graons i del cos (la malla hero Ã©s decorativa).
	PropCollisionScript.add_box(self, Vector3(8.5, 0.38, 8.5), Vector3(center.x, 0.19, center.z))
	PropCollisionScript.add_box(self, Vector3(6.5, 0.38, 6.5), Vector3(center.x, 0.57, center.z))
	PropCollisionScript.add_box(self, Vector3(4.5, 0.38, 4.5), Vector3(center.x, 0.95, center.z))
	PropCollisionScript.add_box(self, Vector3(2.6, 1.95, 2.6), Vector3(center.x, 2.12, center.z))
	PropCollisionScript.add_box(self, Vector3(1.5, 10.2, 1.5), Vector3(center.x, 7.25, center.z))

## Columna art decÃ³: basament escalonat, fust de marbre amb estries reals,
## anells daurats, capitell i coronament lluminÃ³s.
func _build_column(pos: Vector3, height: float) -> void:
	# Columna de marbre estriat amb capitell escalonat i llanterna (11 m).
	# Per a les columnes de 5,5 m del salÃ³ de ball s'escala uniformement.
	var s := height / 11.0
	MansionAssetsScript.spawn(self, "column", pos, 0.0, s)
	PropCollisionScript.add_box(self, Vector3(2.4 * s, 0.64 * s, 2.4 * s), pos + Vector3(0.0, 0.32 * s, 0.0))
	var shaft_h := maxf(height - 1.6 * s, 0.2)
	PropCollisionScript.add_cylinder(self, 0.70 * s, shaft_h,
		pos + Vector3(0.0, 0.64 * s + shaft_h * 0.5, 0.0))

# ============================================================================
#  Sala de banquets (oest)
# ============================================================================

func _build_banquet_hall() -> void:
	var cx := -24.0
	# Terra polit (la llosa ja hi Ã©s); dues taules llargues simÃ¨triques
	_build_banquet_table(Vector3(-21.0, 0.0, 4.0), 12.0)
	_build_banquet_table(Vector3(-21.0, 0.0, 17.0), 12.0)
	_build_chandelier(Vector3(-21.0, 0.0, 4.0), C0)
	_build_chandelier(Vector3(-21.0, 0.0, 17.0), C0)

	# Aplics i obres d'art a les parets (enganxats a la cara interior)
	_build_wall_sconce(_wall_point("x", XW, 1.0, 5.0, 3.2), PI * 0.5)      # mur oest
	_build_wall_sconce(_wall_point("x", XW, 1.0, 15.0, 3.2), PI * 0.5)
	_build_wall_sconce(_wall_point("x", -14.0, -1.0, 7.0, 3.2), -PI * 0.5)  # mur est (vestÃ­bul)
	_build_wall_sconce(_wall_point("x", -14.0, -1.0, 20.0, 3.2), -PI * 0.5)
	_build_wall_art(_wall_point("z", VZ0, 1.0, -18.0, 4.5), _wall_yaw("z", 1.0))   # mur nord
	_build_wall_art(_wall_point("z", ZS, -1.0, -17.0, 4.5), _wall_yaw("z", -1.0)) # mur sud (paret sÃ²lida, fora de la finestra)

	# Llum de farciment
	var fill := OmniLight3D.new()
	fill.light_color = Color(1.0, 0.75, 0.35)
	fill.light_energy = 2.0
	fill.omni_range = 22.0
	fill.position = Vector3(cx, 4.5, 9.0)
	add_child(fill)


# ============================================================================
#  SalÃ³ de ball (est)
# ============================================================================

func _build_ballroom() -> void:
	# Terra polit amb incrustacions daurades planes (per sota de catifes i mobles)
	_box(Vector3(12.0, 0.006, 12.0), Vector3(24.0, 0.0005, 9.0), _gold_mat, false)
	_box(Vector3(0.3, 0.006, 24.0), Vector3(24.0, 0.0008, 9.0), _gold_mat, false)
	_box(Vector3(24.0, 0.006, 0.3), Vector3(24.0, 0.0012, 9.0), _gold_mat, false)

	# Una gran aranya central, aplics i columnes decoratives
	_build_chandelier(Vector3(24.0, 0.0, 9.0), C0)
	_build_wall_sconce(_wall_point("x", 14.0, 1.0, 7.0, 3.2), PI * 0.5)    # mur oest (vestÃ­bul)
	_build_wall_sconce(_wall_point("x", 14.0, 1.0, 20.0, 3.2), PI * 0.5)
	_build_wall_sconce(_wall_point("x", XE, -1.0, 5.0, 3.2), -PI * 0.5)     # mur est
	_build_wall_sconce(_wall_point("x", XE, -1.0, 15.0, 3.2), -PI * 0.5)
	_build_wall_art(_wall_point("z", VZ0, 1.0, 18.0, 4.5), _wall_yaw("z", 1.0))   # mur nord
	_build_wall_art(_wall_point("z", ZS, -1.0, 31.0, 4.5), _wall_yaw("z", -1.0)) # mur sud (paret sÃ²lida, fora de la finestra)
	for c in [Vector3(18.0, 0.0, 4.0), Vector3(18.0, 0.0, 14.0), Vector3(30.0, 0.0, 4.0), Vector3(30.0, 0.0, 14.0)]:
		_build_column(c, 5.5)

	var fill := OmniLight3D.new()
	fill.light_color = Color(1.0, 0.75, 0.35)
	fill.light_energy = 2.0
	fill.omni_range = 22.0
	fill.position = Vector3(24.0, 4.5, 9.0)
	add_child(fill)


# ============================================================================
#  Cuina i serveis (nord)
# ============================================================================

func _build_kitchen_services() -> void:
	# Les bancades, la pica, la cuina econÃ²mica, la nevera i el rebost sÃ³n
	# assets hero colÂ·locats per `PropDresser`; aquÃ­ nomÃ©s queda la llum de servei.
	for p in [Vector3(-18.0, 3.6, -20.0), Vector3(-5.0, 3.6, -24.0),
			Vector3(12.0, 3.6, -24.0), Vector3(0.0, 3.6, -14.0),
			Vector3(-26.0, 3.6, -28.0), Vector3(-18.0, 3.4, -26.5),
			Vector3(26.0, 3.6, -26.0), Vector3(12.0, 3.4, -30.5),
			Vector3(24.0, 3.6, -14.0), Vector3(12.0, 3.6, -18.0)]:
		var o := OmniLight3D.new()
		o.light_color = Color(1.0, 0.80, 0.58)
		o.light_energy = 2.6
		o.omni_range = 15.0
		o.omni_attenuation = 1.1
		o.position = p
		add_child(o)

# ============================================================================
#  Despatx privat / Sala VIP (ala nord-oest)
# ============================================================================

func _build_office_vip() -> void:
	# L'escriptori i el PC del despatx vÃ©nen del pack (table_large_2 + ordinador
	# a `pack_prop_tables.gd`); el procedimental s'ha retirat per no duplicar-lo.
	# Caixa forta corporativa
	_build_safe(Vector3(-8.0, F1, -14.0), PI)
	# Llum de sostre del despatx (la taula i el tapÃ­s quedaven massa foscos).
	for p in [Vector3(-24.0, F1 + 3.1, -23.5), Vector3(-28.0, F1 + 3.1, -14.0)]:
		var o := OmniLight3D.new()
		o.light_color = Color(1.0, 0.78, 0.50)
		o.light_energy = 2.1
		o.omni_range = 16.0
		o.omni_attenuation = 1.2
		o.position = p
		add_child(o)
	# Llum de peu i aplics (a la paret sud de l'ala nord, mirant al despatx)
	_build_lamp(Vector3(-33.0, F1, -16.0))
	_build_wall_sconce(_wall_point("z", -8.0, -1.0, -24.0, 10.0), PI)
	_build_wall_sconce(_wall_point("z", -8.0, -1.0, -12.0, 10.0), PI)
	_build_wall_art(_wall_point("z", -8.0, -1.0, -20.0, 10.0), _wall_yaw("z", -1.0))


# ============================================================================
#  Habitacions de convidats
# ============================================================================

func _build_guest_rooms() -> void:
	# Ala nord-est (dues habitacions connectades)
	_build_bed(Vector3(10.0, F1, -31.0), 0.0)
	_build_bed(Vector3(26.0, F1, -31.0), 0.0)
	_build_lamp(Vector3(8.0, F1, -9.0))
	_build_lamp(Vector3(24.0, F1, -9.0))

	# Ala oest (dues habitacions)
	_build_bed(Vector3(-32.0, F1, -2.0), PI / 2.0)
	_build_bed(Vector3(-32.0, F1, 15.0), PI / 2.0)
	_build_lamp(Vector3(-33.0, F1, -7.0))
	_build_lamp(Vector3(-33.0, F1, 23.0))

	# Ala est (dues habitacions)
	_build_bed(Vector3(32.0, F1, -2.0), -PI / 2.0)
	_build_bed(Vector3(32.0, F1, 15.0), -PI / 2.0)
	_build_lamp(Vector3(33.0, F1, -7.0))
	_build_lamp(Vector3(33.0, F1, 23.0))

	# Llum de sostre de les habitacions (les llums de taula sÃ³n focus locals).
	var room_lights := [
		Vector3(10.0, 11.0, -21.0), Vector3(26.0, 11.0, -21.0),
		Vector3(-25.0, 10.2, -1.5), Vector3(-25.0, 10.2, 17.5),
		Vector3(25.0, 10.2, -1.5), Vector3(25.0, 10.2, 17.5),
	]
	for p in room_lights:
		var rl := OmniLight3D.new()
		rl.light_color = Color(1.0, 0.78, 0.52)
		rl.light_energy = 1.45
		rl.omni_range = 13.0
		rl.omni_attenuation = 1.2
		rl.position = p
		add_child(rl)

	# Aplics a les parets interiors de la galeria superior
	_build_wall_sconce(_wall_point("z", -8.0, 1.0, -8.0, 10.0), 0.0)   # galeria nord
	_build_wall_sconce(_wall_point("z", -8.0, 1.0, 8.0, 10.0), 0.0)
	_build_wall_sconce(_wall_point("x", -17.0, 1.0, 6.0, 10.0), PI * 0.5)   # galeria oest
	_build_wall_sconce(_wall_point("x", -17.0, 1.0, 20.0, 10.0), PI * 0.5)
	_build_wall_sconce(_wall_point("x", 17.0, -1.0, 6.0, 10.0), -PI * 0.5)   # galeria est
	_build_wall_sconce(_wall_point("x", 17.0, -1.0, 20.0, 10.0), -PI * 0.5)


# ============================================================================
#  Objectes interactuables: luxes col.locats i armaris amb boti aleatori
# ============================================================================

func _build_interactables() -> void:
	# Luxes col.locats en llocs amb sentit (banquet, cuina, rebost, despatx).
	# Banquet: 2 vi blanc i 2 vi negre al llarg de cada taula, centrats (fora de les espelmes).
	_place_pickup(&"vi_blanc", 1, Vector3(-20.2, 0.92, -3.0))
	_place_pickup(&"vi_blanc", 1, Vector3(-20.2, 0.92, 5.25))
	_place_pickup(&"vi_negre", 1, Vector3(-21.8, 0.92, -3.0))
	_place_pickup(&"vi_negre", 1, Vector3(-21.8, 0.92, 5.25))
	_place_pickup(&"champagne", 1, Vector3(-20.2, 0.92, 2.75))
	_place_pickup(&"champagne", 1, Vector3(-21.8, 0.92, 7.75))
	_place_pickup(&"caviar", 1, Vector3(-20.2, 0.92, 7.75))
	_place_pickup(&"filets", 3, Vector3(-21.0, 0.92, 8.0))

	# Segona taula (z ~ 16).
	_place_pickup(&"vi_blanc", 1, Vector3(-20.2, 0.92, 12.25))
	_place_pickup(&"vi_blanc", 1, Vector3(-20.2, 0.92, 17.25))
	_place_pickup(&"vi_negre", 1, Vector3(-21.8, 0.92, 12.25))
	_place_pickup(&"vi_negre", 1, Vector3(-21.8, 0.92, 17.25))
	_place_pickup(&"champagne", 1, Vector3(-20.2, 0.92, 14.75))
	_place_pickup(&"caviar", 1, Vector3(-21.8, 0.92, 19.75))

	# Cuina de serveis.
	_place_pickup(&"cervesa", 4, Vector3(-17.0, 1.0, -26.0))
	_place_pickup(&"vodka", 1, Vector3(-8.0, 1.0, -20.0))
	_place_pickup(&"filets", 2, Vector3(-24.0, 1.0, -26.0))

	# Rebost (prestatgeries): sobre la part superior del bloc (y=2.25).
	_place_pickup(&"vi_negre", 2, Vector3(6.0, 0.02, -18.8))
	_place_pickup(&"xocolates", 3, Vector3(12.0, 0.02, -18.8))
	_place_pickup(&"cognac", 1, Vector3(18.0, 0.02, -18.8))
	_place_pickup(&"vi_blanc", 2, Vector3(9.0, 0.02, -18.8))

	# Despatx privat.
	_place_pickup(&"whiskey", 1, Vector3(-20.0, F1 + 0.85, -28.0))
	_place_pickup(&"cognac", 1, Vector3(-8.0, F1 + 1.9, -14.0))

	# Habitacions de convidats.
	_place_pickup(&"xocolates", 1, Vector3(10.0, F1, -28.0))
	_place_pickup(&"champagne", 1, Vector3(26.0, F1, -28.0))

	# Armaris amb boti aleatori (cuina, rebost, despatx, habitacions).
	var luxury_table: Array = [
		&"vi_blanc", &"vi_negre", &"cervesa", &"caviar",
		&"filets", &"champagne", &"cognac", &"whiskey",
		&"vodka", &"xocolates",
	]
	_place_container(luxury_table, Vector3(-12.0, 0.0, -32.1), 0.0)
	_place_container(luxury_table, Vector3(0.0, 0.0, -26.0), 0.0)
	_place_container(luxury_table, Vector3(15.0, 0.0, -22.0), PI / 2.0)
	_place_container(luxury_table, Vector3(-28.0, F1, -10.0), -PI / 2.0)
	_place_container(luxury_table, Vector3(24.0, F1, 6.0), PI / 2.0)

	# Portes interactives als marcs de porta de 2 u (alguns frames). Es poden
	# obrir i tancar amb la tecla E; quan sÃ³n tancades bloquegen el pas.
	# Porta de servei (exterior nord).
	_place_door_x(ZN, -1.0, 1.0, F0, C0 - 1.5)
	# PassadÃ­s de servei (portes entre cuina i rebost).
	_place_door_z(-3.0, -24.0, -22.0, F0, C0 - 1.5)
	_place_door_z(3.0, -24.0, -22.0, F0, C0 - 1.5)
	# Portes balcÃ³ (planta primera).
	_place_door_z(XW, 1.0, 3.0, F1, C1 - 1.5)
	_place_door_z(XW, 12.0, 14.0, F1, C1 - 1.5)
	_place_door_z(XE, 1.0, 3.0, F1, C1 - 1.5)
	_place_door_z(XE, 12.0, 14.0, F1, C1 - 1.5)
	# Portes de les habitacions (planta primera, ales oest i est).
	_place_door_z(-17.0, 1.0, 3.0, F1, C1 - 1.5)
	_place_door_z(-17.0, 12.0, 14.0, F1, C1 - 1.5)
	_place_door_z(17.0, 1.0, 3.0, F1, C1 - 1.5)
	_place_door_z(17.0, 12.0, 14.0, F1, C1 - 1.5)
	# Portes de les habitacions de l'ala nord.
	_place_door_z(-3.0, -22.0, -20.0, F1, C1 - 1.5, &"vip_room_access_granted")
	_place_door_z(3.0, -22.0, -20.0, F1, C1 - 1.5)
	_place_door_z(18.0, -22.0, -20.0, F1, C1 - 1.5)


func _place_pickup(id: StringName, count: int, pos: Vector3) -> void:
	var p := ItemPickupScript.new()
	p.item_id = id
	p.count = count
	p.position = pos
	add_child(p)


func _place_container(_table: Array, pos: Vector3, yaw: float) -> void:
	# Armari Art Deco de Blender: el catàleg de props saquejables hi adjunta el
	# LootContainer invisible amb el botí de l'antic `_place_container`.
	MansionAssetsScript.spawn(self, "wardrobe", pos, rad_to_deg(yaw), 1.0, true)


func _place_door_x(z: float, x0: float, x1: float, y0: float, y1: float, lock_flag: StringName = &"") -> void:
	var d := DoorScript.new()
	var w := maxf(0.3, (x1 - x0) - 2.0 * (DOOR_FRAME_TRIM + DOOR_EDGE_MARGIN))
	var h := maxf(0.3, (y1 - y0) - DOOR_FRAME_TRIM - DOOR_EDGE_MARGIN)
	d.width = w
	d.height = h
	d.position = Vector3((x0 + x1) * 0.5, y0 + h * 0.5, z)
	d.rotation.y = 0.0
	if lock_flag != &"":
		d.lock_flag = lock_flag
	add_child(d)


func _place_door_z(x: float, z0: float, z1: float, y0: float, y1: float, lock_flag: StringName = &"") -> void:
	var d := DoorScript.new()
	var w := maxf(0.3, (z1 - z0) - 2.0 * (DOOR_FRAME_TRIM + DOOR_EDGE_MARGIN))
	var h := maxf(0.3, (y1 - y0) - DOOR_FRAME_TRIM - DOOR_EDGE_MARGIN)
	d.width = w
	d.height = h
	d.position = Vector3(x, y0 + h * 0.5, (z0 + z1) * 0.5)
	d.rotation.y = PI / 2.0
	if lock_flag != &"":
		d.lock_flag = lock_flag
	add_child(d)


# ============================================================================
#  Baranes de la galeria interior
# ============================================================================


func _build_railings() -> void:
	# Galeria nord: barana amb un buit on desemboca l'escala
	_railing_x(VZ0, VX0, -5.0, F1)
	_railing_x(VZ0, 5.0, VX1, F1)
	# Galeria sud
	_railing_x(VZ1, VX0, VX1, F1)
	# Galeries oest i est
	_railing_z(VX0, VZ0, VZ1, F1)
	_railing_z(VX1, VZ0, VZ1, F1)


## Barana de ferro forjat al llarg de l'eix X (a z fixa), amb el peu a y0.
func _railing_x(z: float, x0: float, x1: float, y0: float) -> void:
	var h := 0.9
	var cx := (x0 + x1) * 0.5
	var length := x1 - x0
	_box(Vector3(length, 0.08, 0.12), Vector3(cx, y0 + h, z), _metal_mat)
	_box(Vector3(length, 0.08, 0.12), Vector3(cx, y0 + 0.1, z), _metal_mat)
	var n := int(length / 0.5)
	for i in range(n + 1):
		var x := x0 + float(i) * (length / float(n))
		_box(Vector3(0.06, h, 0.06), Vector3(x, y0 + h * 0.5, z), _metal_mat)


## Barana de ferro forjat al llarg de l'eix Z (a x fixa), amb el peu a y0.
func _railing_z(x: float, z0: float, z1: float, y0: float) -> void:
	var h := 0.9
	var cz := (z0 + z1) * 0.5
	var length := z1 - z0
	_box(Vector3(0.12, 0.08, length), Vector3(x, y0 + h, cz), _metal_mat)
	_box(Vector3(0.12, 0.08, length), Vector3(x, y0 + 0.1, cz), _metal_mat)
	var n := int(length / 0.5)
	for i in range(n + 1):
		var z := z0 + float(i) * (length / float(n))
		_box(Vector3(0.06, h, 0.06), Vector3(x, y0 + h * 0.5, z), _metal_mat)


# ============================================================================
#  Balcons exteriors
# ============================================================================

func _build_balconies() -> void:
	# BalcÃ³ oest (cantilever) a l'altura de la planta primera
	_slab(XW - 3.0, XW, VZ0, VZ1, F1 - 0.3, F1, _stone_mat)
	_railing_z(XW - 3.0, VZ0, VZ1, F1)
	_box(Vector3(3.0, 0.9, 0.1), Vector3(XW - 1.5, F1 + 0.45, VZ0), _metal_mat)
	_box(Vector3(3.0, 0.9, 0.1), Vector3(XW - 1.5, F1 + 0.45, VZ1), _metal_mat)

	# BalcÃ³ est
	_slab(XE, XE + 3.0, VZ0, VZ1, F1 - 0.3, F1, _stone_mat)
	_railing_z(XE + 3.0, VZ0, VZ1, F1)
	_box(Vector3(3.0, 0.9, 0.1), Vector3(XE + 1.5, F1 + 0.45, VZ0), _metal_mat)
	_box(Vector3(3.0, 0.9, 0.1), Vector3(XE + 1.5, F1 + 0.45, VZ1), _metal_mat)


# ============================================================================
#  Exterior: protestes del carrer (llum cÃ lida tremolosa)
# ============================================================================

func _build_exterior_protests() -> void:
	for p in [
		Vector3(XW - 6.0, 2.0, -6.0),
		Vector3(XW - 6.0, 2.0, 8.0),
		Vector3(XW - 6.0, 2.0, 20.0),
		Vector3(XE + 6.0, 2.0, 4.0),
		Vector3(XE + 6.0, 2.0, 16.0),
	]:
		var o := OmniLight3D.new()
		o.light_color = Color(1.0, 0.45, 0.2)
		o.light_energy = 3.0
		o.omni_range = 16.0
		o.position = p
		add_child(o)


# ============================================================================
#  Elements decoratius i d'ilÂ·luminaciÃ³
# ============================================================================

## Llum d'aranya penjada del sostre a l'altura `ceiling_y`. Dues corones de
## llautÃ³, braÃ§os i bombetes de vidre; la llum projecta ombres suaus.
func _build_chandelier(pos: Vector3, ceiling_y: float) -> void:
	# Aranya de dues corones amb globus de vidre glaÃ§at (asset Blender).
	MansionAssetsScript.spawn(self, "chandelier", Vector3(pos.x, ceiling_y, pos.z))
	var o := OmniLight3D.new()
	o.light_color = Color(1.0, 0.74, 0.38)
	o.light_energy = 3.8
	o.omni_range = 19.0
	o.omni_attenuation = 1.2
	o.shadow_enabled = false
	o.position = Vector3(pos.x, ceiling_y - 1.95, pos.z)
	add_child(o)

## Aplic de paret: base escalonada de llautÃ³, braÃ§, pantalla de vidre i llum.
func _build_wall_sconce(pos: Vector3, yaw := 0.0) -> void:
	# Aplic de paret en ventall: placa escalonada, braÃ§ i ventall de vidre.
	var wrapper := MansionAssetsScript.spawn(self, "sconce", pos, rad_to_deg(yaw))
	if wrapper != null:
		var o := OmniLight3D.new()
		o.light_color = Color(1.0, 0.74, 0.38)
		o.light_energy = 1.5
		o.omni_range = 9.0
		o.omni_attenuation = 1.3
		o.position = Vector3(0.0, 0.13, 0.46)
		wrapper.add_child(o)

## Quadre art decÃ³: sol radiant de 13 raigs, disc central i marc daurat gruixut.
func _build_wall_art(pos: Vector3, yaw: float) -> void:
	# Relleu Art Deco de sol radiant amb marc escalonat de llautÃ³ (asset Blender).
	MansionAssetsScript.spawn(self, "relief", pos, rad_to_deg(yaw), 0.8)

## Taula llarga de banquet amb vora daurada, potes de columna, canelobres i
## cadires a banda i banda.
func _build_banquet_table(center: Vector3, length: float) -> void:
	# Taula de banquet feta amb mÃ²duls hero de 4 m, serveis individuals,
	# canelobres de tres braÃ§os i cadires Art Deco encoixinades.
	var module_len := 4.0
	var count := maxi(1, int(round(length / module_len)))
	var total := module_len * float(count)
	var z0 := center.z - total * 0.5 + module_len * 0.5
	for i in range(count):
		MansionAssetsScript.spawn(self, "table", Vector3(center.x, 0.0, z0 + float(i) * module_len), 90.0)
	PropCollisionScript.add_box(self, Vector3(3.1, 0.86, total), Vector3(center.x, 0.43, center.z))
	# Els serveis, canelobres i cadires s'escalen amb la llargada per no
	# quedar penjats més enllà de la taula.
	var ratio := total / 16.0
	for z_off in [-5.0, -2.5, 0.0, 2.5, 5.0]:
		_build_candle(center + Vector3(0.0, 0.88, z_off * ratio))
	for sx in [-1.0, 1.0]:
		for z_off in [-6.0, -4.0, -2.0, 2.0, 4.0, 6.0]:
			MansionAssetsScript.spawn(self, "plate", center + Vector3(sx * 0.62, 0.884, z_off * ratio),
				0.0 if sx > 0.0 else 180.0)
	for z_off in [-6.5, -4.0, -1.5, 1.5, 4.0, 6.5]:
		for sx in [-1.0, 1.0]:
			_build_chair(center + Vector3(sx * 2.2, 0.0, z_off * ratio), sx)

## Cadira art decÃ³. La faixa daurada Ã©s mÃ©s estreta en Z i una mica mÃ©s
## gruixuda que el respatller, perquÃ¨ no comparteixi cares amb ell (evita el
## z-fighting als dos laterals).
func _build_chair(pos: Vector3, side: float) -> void:
	MansionAssetsScript.spawn(self, "chair", pos, -90.0 if side > 0.0 else 90.0, 1.0, true)

## Canelobre daurat amb flama lluminosa.
func _build_candle(pos: Vector3) -> void:
	MansionAssetsScript.spawn(self, "candelabra", pos)

## Llit de convidat amb capÃ§al daurat.
func _build_bed(pos: Vector3, yaw: float) -> void:
	MansionAssetsScript.spawn(self, "bed", pos, rad_to_deg(yaw), 1.0, true)

## Escriptori sumptuÃ³s amb sobre de marbre i potes de columna.
func _build_desk(pos: Vector3, yaw: float) -> void:
	MansionAssetsScript.spawn(self, "desk", pos, rad_to_deg(yaw), 1.0, true)

## Caixa forta corporativa metÃ lÂ·lica amb marc daurat i dial lluminÃ³s.
func _build_safe(pos: Vector3, yaw: float) -> void:
	# Caixa forta corporativa: cos metÃ lÂ·lic pintat, porta amb sol radiant i volant.
	# L'orientaciÃ³ antiga tenia el frontal a -Z; l'asset hero el tÃ© a +Z.
	MansionAssetsScript.spawn(self, "safe", pos, rad_to_deg(yaw) + 180.0, 1.0, true)

## Llum de peu.
func _build_lamp(pos: Vector3) -> void:
	# Llum de peu Art Deco (pantalla escalonada de vidre glaÃ§at).
	MansionAssetsScript.spawn(self, "table_lamp", pos, 0.0, 2.35)
	var o := OmniLight3D.new()
	o.light_color = Color(1.0, 0.75, 0.38)
	o.light_energy = 2.0
	o.omni_range = 8.0
	o.position = pos + Vector3(0.0, 1.55, 0.0)
	add_child(o)

# ============================================================================
#  Llums d'ambient
# ============================================================================

func _place_lights() -> void:
	var warm := Color(1.0, 0.75, 0.35)
	# Llum principal del vestÃ­bul
	var main_light := OmniLight3D.new()
	main_light.light_color = warm
	main_light.light_energy = 2.2
	main_light.omni_range = 24.0
	main_light.shadow_enabled = true
	main_light.shadow_blur = 1.8
	main_light.light_size = 0.3
	main_light.position = Vector3(0.0, 9.0, 9.0)
	add_child(main_light)
	# Focus dramÃ tic sobre el monument (una llum amb ombra real).
	var key := SpotLight3D.new()
	key.light_color = Color(1.0, 0.82, 0.58)
	key.light_energy = 2.6
	key.spot_range = 26.0
	key.spot_angle = 48.0
	key.spot_attenuation = 1.2
	key.shadow_enabled = true
	key.shadow_blur = 2.0
	key.light_size = 0.4
	key.position = Vector3(0.0, 11.8, 9.0)
	key.rotation_degrees.x = -90.0
	LightProjectorLibraryScript.apply(key, &"deco")
	add_child(key)
	# Focus sobre l'escala monumental (la zona quedava massa fosca).
	var stair_key := SpotLight3D.new()
	stair_key.light_color = Color(1.0, 0.84, 0.62)
	stair_key.light_energy = 4.0
	stair_key.spot_range = 25.0
	stair_key.spot_angle = 62.0
	stair_key.spot_attenuation = 1.2
	stair_key.shadow_enabled = true
	stair_key.shadow_blur = 2.0
	stair_key.light_size = 0.4
	stair_key.position = Vector3(0.0, 11.5, -1.0)
	stair_key.rotation_degrees.x = -90.0
	LightProjectorLibraryScript.apply(stair_key, &"window")
	add_child(stair_key)
	var stair_fill := OmniLight3D.new()
	stair_fill.light_color = Color(1.0, 0.80, 0.56)
	stair_fill.light_energy = 3.2
	stair_fill.omni_range = 13.0
	stair_fill.position = Vector3(0.0, 2.8, 1.8)
	add_child(stair_fill)
	var stair_top := OmniLight3D.new()
	stair_top.light_color = Color(1.0, 0.82, 0.60)
	stair_top.light_energy = 2.0
	stair_top.omni_range = 12.0
	stair_top.position = Vector3(0.0, 7.6, -1.0)
	add_child(stair_top)
	# Contrallums freds des de les dues entrades: trenquen la paleta monocolor.
	var cool := OmniLight3D.new()
	cool.light_color = Color(0.55, 0.66, 0.88)
	cool.light_energy = 0.85
	cool.omni_range = 26.0
	cool.position = Vector3(0.0, 7.5, 20.0)
	add_child(cool)
	var cool_north := OmniLight3D.new()
	cool_north.light_color = Color(0.55, 0.66, 0.88)
	cool_north.light_energy = 0.55
	cool_north.omni_range = 20.0
	cool_north.position = Vector3(0.0, 7.5, -2.0)
	add_child(cool_north)
	# Rentat suau a les parets laterals perquÃ¨ els plafons i les cornises es
	# llegeixin sense pujar la llum global.
	for x in [-12.6, 12.6]:
		for z in [4.0, 14.0]:
			var side := OmniLight3D.new()
			side.light_color = Color(1.0, 0.82, 0.62)
			side.light_energy = 1.05
			side.omni_range = 13.0
			side.position = Vector3(x, 4.2, z)
			add_child(side)
	# Suport a les cantonades de la zona noble
	for p in [
		Vector3(-24.0, 4.0, 2.0),
		Vector3(24.0, 4.0, 2.0),
		Vector3(-24.0, 4.0, 18.0),
		Vector3(24.0, 4.0, 18.0),
		Vector3(0.0, 4.0, 25.0),
	]:
		var o := OmniLight3D.new()
		o.light_color = warm
		o.light_energy = 1.6
		o.omni_range = 14.0
		o.position = p
		add_child(o)
	# Llum de la galeria superior
	var gal := OmniLight3D.new()
	gal.light_color = warm
	gal.light_energy = 2.0
	gal.omni_range = 20.0
	gal.position = Vector3(0.0, 10.0, 8.0)
	add_child(gal)

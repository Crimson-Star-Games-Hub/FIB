class_name RasoRanch
extends RefCounted
## **Casa ranchera de Paco**, una casa de camp als afores de llevant d'El Raso.
##
## Viu fora de `raso_world.gd` (que ja supera de molt el límit recomanat) i en
## reutilitza els constructors i els materials. Es munta a l'extrem est del
## poble, passat el mercat: la xavola post-apocalíptica de Paco (`RA_RanchShack`),
## un cobert obert (`RA_RanchBarn`), la parada de productes de Paco
## (`RA_FarmStand`), nou parcel·les de cultiu (tomàquet, col, blat de moro i
## blat), un clos de fusta amb la vaca (`RanchCow`), el molí de vent
## (`RanchWindpump`), un espantaocells, bales de palla i una bassa d'aigua.
##
## Les posicions clau (Paco, la parada, el clos...) viuen aquí com a constants
## perquè `raso_npc_spawner.gd`, el mapa i les proves les comparteixin.

const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")
const TERRAIN_SCRIPT := preload("res://scripts/raso_terrain.gd")

# --- Posicions i orientacions del conjunt ------------------------------------
const HOUSE_POSITION := Vector3(74.0, 0.0, 21.0)
## El front del GLB mira cap a +Z; -90° el fa mirar cap a ponent (el poble).
const HOUSE_YAW := -90.0
const BARN_POSITION := Vector3(75.5, 0.0, 9.2)
const STAND_POSITION := Vector3(66.4, 0.0, 23.5)
const STAND_YAW := -90.0
const STAND_SIGN_TEXT := "FRUTAS Y VERDURAS"
const STAND_SIGN_LOCAL := Vector3(0.0, 2.57, 0.988)
## Fruites i verdures GLB de Blender col·locades a la parada (coordenades
## locals de la parada; la parada té gir −90° i escala 1). Les posicions de
## les caixes es corresponen amb `RA_FarmStand` (fons de caixa a y ≈ 0,945).
const STAND_PRODUCE := [
	# Caixa de tomàquets (centre local x −0,95, z −0,12).
	["produce_tomato", Vector3(-1.17, 0.975, -0.215), 12.0, 1.05],
	["produce_tomato", Vector3(-0.95, 0.975, -0.215), -28.0, 1.05],
	["produce_tomato", Vector3(-0.73, 0.975, -0.215), 46.0, 1.00],
	["produce_tomato", Vector3(-1.17, 0.975, -0.025), 154.0, 1.02],
	["produce_tomato", Vector3(-0.95, 0.975, -0.025), 88.0, 1.08],
	["produce_tomato", Vector3(-0.73, 0.975, -0.025), -72.0, 1.03],
	# Caixa de cols (centre local x −0,12, z −0,12).
	["produce_cabbage", Vector3(-0.29, 0.955, -0.23), 12.0, 0.88],
	["produce_cabbage", Vector3(0.05, 0.955, -0.23), 74.0, 0.88],
	["produce_cabbage", Vector3(-0.29, 0.955, -0.01), 132.0, 0.86],
	["produce_cabbage", Vector3(0.05, 0.955, -0.01), 205.0, 0.88],
	# Caixa de panotxes de blat de moro (centre local x 0,71, z −0,12).
	["produce_corn", Vector3(0.49, 0.96, -0.22), 4.0, 0.80],
	["produce_corn", Vector3(0.71, 0.96, -0.22), -7.0, 0.80],
	["produce_corn", Vector3(0.93, 0.96, -0.22), 6.0, 0.78],
	["produce_corn", Vector3(0.49, 0.96, -0.02), 178.0, 0.79],
	["produce_corn", Vector3(0.71, 0.96, -0.02), 188.0, 0.80],
	["produce_corn", Vector3(0.93, 0.96, -0.02), 171.0, 0.78],
	# Cistella de vímet (centre local x −1,85, z +0,20): pomes.
	["produce_apple", Vector3(-1.97, 0.135, 0.06), 18.0, 1.0],
	["produce_apple", Vector3(-1.72, 0.135, 0.08), 102.0, 0.98],
	["produce_apple", Vector3(-1.96, 0.135, 0.32), 166.0, 1.0],
	["produce_apple", Vector3(-1.71, 0.135, 0.34), 244.0, 0.98],
	["produce_apple", Vector3(-1.84, 0.245, 0.20), 70.0, 0.96],
	# Verdura i hortalisses al davant de la taula i vora la llauna de llet.
	["produce_lettuce", Vector3(-1.02, 0.0, 0.74), 15.0, 1.10],
	["produce_lettuce", Vector3(-0.54, 0.0, 0.79), -36.0, 1.00],
	["produce_pepper", Vector3(-1.48, 0.0, 0.80), 22.0, 1.10],
	["produce_pepper", Vector3(-0.08, 0.0, 0.75), 74.0, 1.05],
	["produce_carrot", Vector3(1.32, 0.0, 0.73), 14.0, 1.0],
	["produce_carrot", Vector3(1.57, 0.0, 0.61), -34.0, 0.95],
	["produce_melon", Vector3(2.02, 0.0, 0.36), 18.0, 1.05],
]
const PACO_POSITION := Vector3(67.65, 0.1, 23.2)
## En mirar cap a -Z, 90° el fa mirar cap a ponent (darrere la parada).
const PACO_YAW := PI * 0.5
## Punt del porxo de la casa ranxera on en Paco va a dormir de nit.
const PACO_HOME_POSITION := Vector3(70.4, 0.1, 20.8)
const WINDPUMP_POSITION := Vector3(79.5, 0.0, 30.0)
const SCARECROW_POSITION := Vector3(67.85, 0.0, 32.7)
## La cara de l'espantaocells mira cap a ponent (el poble i els cultius).
const SCARECROW_YAW := -90.0
const YARD_CENTER := Vector3(73.8, 0.0, 30.2)
const YARD_HALF := Vector2(6.6, 2.4)
const YARD_Y := 0.035

# --- Clos de la vaca --------------------------------------------------------
const CORRAL_GATE_CENTER := Vector3(70.35, 0.0, 34.0)
const CORRAL_WEST_X := 68.75
const CORRAL_EAST_X := 80.75
const CORRAL_NORTH_Z := 34.0
const CORRAL_SOUTH_Z := 52.0
const CORRAL_EDGE_Z_CENTERS: Array[float] = [35.55, 38.55, 41.55, 44.55, 47.55, 50.55]
## Separació 2,88 m entre centres: els trams de 2,98 m queden enllaçats amb
## un solapament mínim (< 0,11 m, per sota del llindar de l'auditoria).
const CORRAL_NORTH_SEGMENT_XS: Array[float] = [73.37, 76.25, 79.13]
const CORRAL_SOUTH_SEGMENT_XS: Array[float] = [70.39, 73.27, 76.15, 79.03]
const COW_START_POSITION := Vector3(74.0, 0.25, 42.6)
const COW_PEN_CENTER := Vector3(74.6, 0.0, 43.0)
const COW_PEN_HALF := Vector2(4.4, 7.6)
const TROUGH_POSITION := Vector3(79.85, 0.0, 43.0)
const TROUGH_YAW := 90.0
const CORRAL_HAY_POSITION := Vector3(79.35, 0.0, 49.2)
const CORRAL_HAY_YAW := 25.0

# --- Cultius: 2 columnes x 5 files de parcel·les de 2,2 x 3,0 m -------------
const CROP_COLUMN_XS: Array[float] = [62.8, 65.85]
## Files separades 3,50 m perquè les fulles del blat de moro (3,47 m de fons)
## i del blat no encavalquin les parcel·les veïnes.
const CROP_ROW_ZS: Array[float] = [35.0, 38.5, 42.0, 45.5, 49.0]
const CROP_GRID: Array[String] = [
	"crop_tomato", "crop_cabbage",
	"crop_corn", "crop_wheat",
	"crop_wheat", "crop_tomato",
	"crop_cabbage", "crop_corn",
	"crop_corn", "crop_wheat",
]

# --- Bales y camí de terra ---------------------------------------------------
const OUTER_HAY_BALES := [
	[Vector3(72.9, 0.0, 12.8), 15.0],
	[Vector3(74.7, 0.0, 12.6), -22.0],
]
const PATH_POINTS: Array[Vector2] = [
	Vector2(54.0, 19.2), Vector2(57.6, 20.6), Vector2(60.8, 23.4),
	Vector2(63.4, 26.6), Vector2(65.8, 28.9), Vector2(68.4, 30.2),
]
const PATH_WIDTH := 3.0
const PATH_Y := 0.055
const PATH_STEP := 1.4

var _w
var _corral


func _init(world) -> void:
	_w = world


func build() -> void:
	var root := Node3D.new()
	root.name = "CasaRanchera"
	_w.add_child(root)
	_build_ground_marks(root)
	_build_house(root)
	_build_barn(root)
	_build_farm_stand(root)
	_build_crops(root)
	_build_corral(root)
	_build_cow(root)
	_build_windpump(root)
	_build_props(root)


# ============================================================================
#  Camí de terra i esplanada del pati
# ============================================================================

func _build_ground_marks(root: Node3D) -> void:
	var path_root := Node3D.new()
	path_root.name = "CamiIEsplanada"
	root.add_child(path_root)
	_add_yard_patch(path_root)
	_add_path_ribbon(path_root)


## Esplanada de terra premsada del pati, amb forma ovalada i normals cap amunt
## (com les cintes del camí, perquè no quedi un rectangle fosc de costat).
func _add_yard_patch(parent: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := 20
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	for i in range(steps + 1):
		var t := -1.0 + 2.0 * float(i) / float(steps)
		var x := YARD_CENTER.x + t * YARD_HALF.x
		var width := YARD_HALF.y * sqrt(maxf(0.03, 1.0 - t * t))
		var y := TERRAIN_SCRIPT.height(x, YARD_CENTER.z) + YARD_Y
		var l := Vector3(x, y, YARD_CENTER.z + width)
		var r := Vector3(x, y, YARD_CENTER.z - width)
		if i > 0:
			for tri in [[prev_l, r, l], [prev_l, prev_r, r]]:
				for v in tri:
					st.set_normal(Vector3.UP)
					st.set_uv(Vector2(v.x, v.z) * 0.25)
					st.add_vertex(v)
		prev_l = l
		prev_r = r
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = "EsplanadaTerra"
	mi.mesh = st.commit()
	mi.material_override = PBR_LIBRARY.make(&"camp_path")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


func _add_path_ribbon(parent: Node3D) -> void:
	var pts: Array[Vector2] = []
	for i in range(PATH_POINTS.size() - 1):
		var a: Vector2 = PATH_POINTS[i]
		var b: Vector2 = PATH_POINTS[i + 1]
		var steps := maxi(1, int(ceil(a.distance_to(b) / PATH_STEP)))
		for k in range(steps):
			pts.append(a.lerp(b, float(k) / float(steps)))
	pts.append(PATH_POINTS[PATH_POINTS.size() - 1])
	var half := PATH_WIDTH * 0.5
	var left: Array[Vector3] = []
	var right: Array[Vector3] = []
	for i in range(pts.size()):
		var p: Vector2 = pts[i]
		var dir := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var perp := Vector2(-dir.y, dir.x)
		var l := p + perp * half
		var r := p - perp * half
		left.append(Vector3(l.x, TERRAIN_SCRIPT.ground_y(l.x, l.y) + PATH_Y, l.y))
		right.append(Vector3(r.x, TERRAIN_SCRIPT.ground_y(r.x, r.y) + PATH_Y, r.y))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(pts.size() - 1):
		var a0 := left[i]
		var a1 := right[i]
		var b0 := left[i + 1]
		var b1 := right[i + 1]
		for tri in [[a0, b1, b0], [a0, a1, b1]]:
			for v in tri:
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(v.x, v.z) * 0.25)
				st.add_vertex(v)
	st.generate_normals()
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = "CamiDeTerraRanchera"
	mi.mesh = st.commit()
	mi.material_override = PBR_LIBRARY.make(&"camp_path")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


# ============================================================================
#  Casa, cobert i parada
# ============================================================================

func _build_house(root: Node3D) -> void:
	# En Paco viu en una xavola post-apocalíptica (RA_RanchShack) feta amb
	# xapa, taulons i peces reaprofitades; la casa bonica (RA_RanchHouse) i
	# els seus mòduls queden al kit per a altres cases.
	var house := RanchAssets.spawn(root, "ranch_shack", HOUSE_POSITION, HOUSE_YAW,
		1.0, false, "CasaRancheraEdifici")
	if house == null:
		return
	# Cos principal i cobert lateral sòlids; el porxo queda accessible.
	_add_box_collider(house, Vector3(8.70, 3.05, 5.42), Vector3(0.0, 1.55, 0.0))
	_add_box_collider(house, Vector3(1.92, 2.28, 3.42), Vector3(5.16, 1.14, -0.75))


func _build_barn(root: Node3D) -> void:
	var barn := RanchAssets.spawn(root, "ranch_barn", BARN_POSITION, 0.0, 1.0,
		false, "CobertRanchero")
	if barn == null:
		return
	# Paret del darrere, laterals baixos i posts davanters: el frontal queda obert.
	_add_box_collider(barn, Vector3(5.55, 2.4, 0.14), Vector3(0.0, 1.2, -1.86))
	for sx in [-2.76, 2.76]:
		_add_box_collider(barn, Vector3(0.14, 1.1, 3.55), Vector3(sx, 0.6, 0.05))
	for sx in [-2.72, 2.72]:
		_add_box_collider(barn, Vector3(0.17, 2.4, 0.17), Vector3(sx, 1.2, 1.82))


func _build_farm_stand(root: Node3D) -> void:
	var stand := RanchAssets.spawn(root, "farm_stand", STAND_POSITION, STAND_YAW,
		1.0, false, "ParadaProductes")
	if stand == null:
		return
	# Taulell sòlid (caixes, formatges i gerres són decoració).
	_add_box_collider(stand, Vector3(2.95, 0.95, 1.2), Vector3(0.0, 0.48, 0.0))
	# Cartell físic de la parada, en castellà (som a Múrcia), pintat a mà
	# sobre fusta envellida amb dibuix de fruita.
	var sign_w := 1.85
	var sign_h := sign_w / maxf(0.2, SignLibrary.aspect_for(STAND_SIGN_TEXT, "ranch"))
	if SignLibrary.make_face(stand, STAND_SIGN_TEXT, Vector2(sign_w, sign_h),
			STAND_SIGN_LOCAL, "ranch", {"name": "RetolParada"}) == null:
		var label := Label3D.new()
		label.shaded = true
		label.name = "RetolParada"
		label.text = STAND_SIGN_TEXT
		label.font_size = 32
		label.pixel_size = 0.0068
		label.modulate = Color(0.93, 0.86, 0.68)
		label.outline_size = 2
		label.outline_modulate = Color(0.05, 0.04, 0.03)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.position = STAND_SIGN_LOCAL
		stand.add_child(label)
	_spawn_stand_produce(stand)


## Munta les fruites i verdures de Blender (GLB propis) a les caixes, la
## cistella i el voltant de la parada. Com que pengen de l'embolcall de la
## parada (gir −90°), les coordenades són locals i es mouen amb ella.
func _spawn_stand_produce(stand: Node3D) -> void:
	for raw in STAND_PRODUCE:
		var spec: Array = raw
		RanchAssets.spawn(stand, String(spec[0]), spec[1] as Vector3,
			float(spec[2]), float(spec[3]), false)


func _build_crops(root: Node3D) -> void:
	var crops := Node3D.new()
	crops.name = "Cultius"
	root.add_child(crops)
	var cols := CROP_COLUMN_XS.size()
	for i in range(CROP_GRID.size()):
		var row := int(i / cols)
		var col := i % cols
		if row >= CROP_ROW_ZS.size():
			break
		var x: float = CROP_COLUMN_XS[col]
		var z: float = CROP_ROW_ZS[row]
		var yaw := 180.0 if (row + col) % 2 == 1 else 0.0
		var pos := Vector3(x, TERRAIN_SCRIPT.height(x, z), z)
		RanchAssets.spawn(crops, CROP_GRID[i], pos, yaw, 1.0, false)


# ============================================================================
#  Clos, vaca i molí de vent
# ============================================================================

func _build_corral(root: Node3D) -> void:
	_corral = Node3D.new()
	_corral.name = "Clos"
	root.add_child(_corral)
	# Porta oberta cap al pati (gir 0°): el pas de 2,6 m queda lliure i la
	# fulla oberta no envaeix el clos ni toca el tram oest de la tanca.
	var gate := RanchAssets.spawn(_corral, "fence_gate", CORRAL_GATE_CENTER, 0.0,
		1.0, false, "PortaClos")
	if gate != null:
		for sx in [-1.42, 1.42]:
			_add_box_collider(gate, Vector3(0.22, 1.5, 0.24), Vector3(sx, 0.75, 0.0))
		_add_box_collider(gate, Vector3(0.12, 1.08, 1.88), Vector3(-1.28, 0.56, -1.04))
	# Costat nord (a l'est de la porta).
	for x in CORRAL_NORTH_SEGMENT_XS:
		_spawn_fence_segment(Vector3(x, 0.0, CORRAL_NORTH_Z), 0.0)
	# Costats oest i est.
	for z in CORRAL_EDGE_Z_CENTERS:
		_spawn_fence_segment(Vector3(CORRAL_WEST_X, 0.0, z), 90.0)
		_spawn_fence_segment(Vector3(CORRAL_EAST_X, 0.0, z), 90.0)
	# Costat sud.
	for x in CORRAL_SOUTH_SEGMENT_XS:
		_spawn_fence_segment(Vector3(x, 0.0, CORRAL_SOUTH_Z), 180.0)
	# Bassa d'aigua i bales dins el clos.
	RanchAssets.spawn(_corral, "trough", TROUGH_POSITION, TROUGH_YAW, 1.0, true, "BassaAigua")
	RanchAssets.spawn(_corral, "hay_bale", CORRAL_HAY_POSITION, CORRAL_HAY_YAW, 1.0, true, "BalaPallaClos")


func _spawn_fence_segment(pos: Vector3, yaw: float) -> void:
	RanchAssets.spawn(_corral, "fence_segment", pos, yaw, 1.0, true)


func _build_cow(root: Node3D) -> void:
	var cow = preload("res://scripts/ranch_cow.gd").new()
	cow.name = "Vaca"
	cow.position = COW_START_POSITION
	cow.rotation.y = 0.6
	cow.pen_center = COW_PEN_CENTER
	cow.pen_half = COW_PEN_HALF
	root.add_child(cow)


func _build_windpump(root: Node3D) -> void:
	var pump = preload("res://scripts/ranch_windpump.gd").new()
	pump.name = "MoliDeVent"
	pump.position = WINDPUMP_POSITION
	root.add_child(pump)
	_add_box_collider(pump, Vector3(2.8, 1.5, 2.8), Vector3(0.0, 0.75, 0.0))


func _build_props(root: Node3D) -> void:
	var props := Node3D.new()
	props.name = "Estris"
	root.add_child(props)
	for raw in OUTER_HAY_BALES:
		var spec: Array = raw
		RanchAssets.spawn(props, "hay_bale", spec[0], float(spec[1]), 1.0, true)
	props.add_child(CoveredCar.new())
	var scare := RanchAssets.spawn(props, "scarecrow", SCARECROW_POSITION, SCARECROW_YAW,
		1.0, false, "Espantaocells")
	if scare != null:
		_add_box_collider(scare, Vector3(0.26, 2.25, 0.26), Vector3(0.0, 1.12, 0.0))


# ============================================================================
#  Utilitat de col·lisió local
# ============================================================================

func _add_box_collider(parent: Node3D, size: Vector3, local_pos: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = "Colisio"
	parent.add_child(body)
	var shape := BoxShape3D.new()
	shape.size = size
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position = local_pos
	body.add_child(col)
	return body

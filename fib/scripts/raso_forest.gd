class_name RasoForest
extends RefCounted
## Bosc perimetral d'El Raso: substitueix el vell cinturó de pins low-poly per
## un bosc dens d'arbres realistes (pi mediterrani, alzina, xiprer i matolls)
## amb targetes de fulla/agulla alfa (textures CC0 de Poly Haven) i geometria
## de baix polígon instanciada amb MultiMesh.
##
## També construeix el terra de bosc de la zona no transitable i les dues
## carreteres asfaltades que travessen el bosc: la del nord (fins al pàrquing
## de l'Hospital General) i la del sud (de l'esplanada de les fàbriques fins a
## la boira), amb vorals de grava, marques viàries gastades i cotxes abandonats.

const TERRAIN_SCRIPT := preload("res://scripts/raso_terrain.gd")
## Els models porten l'escorça estirada 2,5 cops en vertical. L'escala horitzontal
## ha de ser entera perquè la textura tanqui al voltant del tronc.
const PINE_BARK_UV := Vector3(2.0, 5.0, 1.0)
const OAK_BARK_UV := Vector3(2.0, 4.0, 1.0)
const BARK_NORMAL := 2.0
const LEAF_SHADER := preload("res://shaders/foliage.gdshader")
const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")

const MODEL_ROOT := "res://assets/models/raso_forest/"
const TEX_ROOT := "res://assets/models/raso_forest/textures/"

# Límits del poble jugable (coincideixen amb `raso_world.gd`).
const BOUND_HALF_X := 82.0
const BOUND_Z0 := -102.0
const BOUND_Z1 := 104.0
## Límit interior del bosc (una mica fora de les parets invisibles).
const INNER_X := 84.0
const INNER_Z0 := -104.0
const INNER_Z1 := 106.0
## Límit exterior del bosc, just abans de les pantalles de boira.
const FOREST_X := 157.0
const FOREST_Z0 := -191.0
const FOREST_Z1 := 206.0

## Cota del terra de bosc fora de la malla de terreny (coincideix amb el faldó
## de `raso_perimeter.gd`).
const FOREST_EDGE_Y := -0.01

# --- Bosc ----------------------------------------------------------------
## Objectiu d'arbres a la corona propera (fins a `NEAR_DEPTH` m de la vora) i a
## la resta del bosc fins a la boira. Es reparteixen amb mostreig aleatori i
## distància mínima per evitar files de graella.
const NEAR_TREES_TARGET := 820
const OUTER_TREES_TARGET := 860
const NEAR_DEPTH := 36.0
const NEAR_MIN_DISTANCE := 2.05
const OUTER_MIN_DISTANCE := 2.75
## Només els arbres a tocar del poble projecten ombra direccional.
const NEAR_SHADOW_DEPTH := 21.0
const BUSH_TARGET := 1900
const BUSH_DEPTH := 58.0
## Nombre de peus morts (RB_DeadTree) escampats pel bosc.
const DEAD_TREE_COUNT := 22

## Models per espècie en ordre de detall (LOD0 = complet, LOD1, LOD2).
## Els models reduïts es generen amb `build_forest_assets.py` (mateixes
## textures i silueta, menys targetes i tubs). Els matolls només tenen LOD1.
const LOD_MODELS := {
	&"pine": ["RF_Pine", "RF_Pine_LOD1", "RF_Pine_LOD2"],
	&"oak": ["RF_Oak", "RF_Oak_LOD1", "RF_Oak_LOD2"],
	&"cypress": ["RF_Cypress", "RF_Cypress_LOD1", "RF_Cypress_LOD2"],
	&"bush": ["RF_Bush", "RF_Bush_LOD1"],
}

## Lots espacials i distàncies de canvi de LOD (metres des de la càmera).
## El marge de solapament evita forats en el canvi; el cost extra només és
## una franja de pocs metres. Els rangs es mesuren des del centre de la cel·la
## (mig costat = 20 m als arbres, 16 m als matolls), per això el LOD0 arriba
## molt més enllà que l'abast de les ombres.
const CHUNKED_MULTIMESH := preload("res://scripts/chunked_multimesh.gd")
const TREE_CHUNK_SIZE := 40.0
const TREE_LOD0_END := 58.0
const TREE_LOD1_BEGIN := 50.0
const TREE_LOD1_END := 118.0
const TREE_LOD2_BEGIN := 110.0
const BUSH_CHUNK_SIZE := 32.0
const BUSH_LOD0_END := 34.0
const BUSH_LOD1_BEGIN := 26.0
const BUSH_LOD1_END := 76.0

## El terra de bosc surt de la segona superfície de `raso_terrain.gd` i del
## faldó de `raso_perimeter.gd`; aquí no cal cap planxa extra.
const FOREST_GROUND_Y := 0.0

# --- Carreteres del bosc (nord i sud) -----------------------------------
## Carretera del nord: ve de la boira i baixa recta per ponent (X −70) fins a
## Z −62,5, on enllaça amb l'enllaç oest del poble (que puja fins al Carrer
## Major sud i a la branca de les fàbriques) i amb l'accés al pàrquing de
## l'Hospital. Així és una travessia contínua de nord a sud sense dead ends.
const ROAD_START_Z := -196.0
const ROAD_LINE_X := -70.0
const ROAD_JOIN_Z := -62.5
## Els vorals de grava s'aturen abans d'entrar al poble (límit Z −102).
const SHOULDER_END_Z := -104.0
## Carretera del sud: surt de l'esplanada sud de les fàbriques (X 24, Z 104)
## i travessa el bosc del sud fins a la boira (Z 207) amb una corba suau.
const SOUTH_ROAD_X := 24.0
const SOUTH_ROAD_START_Z := 104.0
const SOUTH_ROAD_END_Z := 207.0
const SOUTH_ROAD_CURVE_START_Z := 116.0
const SOUTH_ROAD_CURVE_AMP := 3.2
const SOUTH_ROAD_CURVE_FREQ := 0.04
const ROAD_WIDTH := 8.0
const SHOULDER_WIDTH := 1.8
const ROAD_TREE_CLEAR := 8.6
const ROAD_BUSH_CLEAR := 7.0
const ROAD_RIBBON_STEP := 2.5
const ROAD_DASH_PERIOD := 12.0
const ROAD_DASH_LEN := 3.2

# --- Camí de la Platja del Naufragi ------------------------------------
const GATE_Z := -31.0
const GATE_PATH_CLEAR := 6.5
## El camí de grava continua fins a la pantalla de boira: el bosc li deixa
## lliure el passadís fins al final del bosc (X 160), no només fins al poble.
const GATE_PATH_OUTER_X := 160.0

# --- Portal de ponent: camí de terra cap al Camp dels Vàndalos -----------
## El bosc deixa un passadís lliure a ponent del poble (x < -INNER_X) a
## l'altura del camí de terra que surt de la vora de l'esplanada.
const VANDAL_GATE_Z := 64.5
const VANDAL_GATE_CLEAR := 6.6
const VANDAL_GATE_OUTER_X := 112.0

var _w: Node3D
var _rng := RandomNumberGenerator.new()
var _materials: Dictionary = {}
var _meshes: Dictionary = {}
var _lod_meshes: Dictionary = {}
var _placed_trees: Array[Vector2] = []
var _road_routes: Array[Dictionary] = []


func _init(world: Node3D) -> void:
	_w = world
	_rng.seed = 20261220


func build(parent: Node3D) -> void:
	_prepare_assets()
	_build_road(parent)
	_build_forest(parent)


## Retalla els models LOD del bosc perquè altres escenes (com el Camp dels
## Vàndalos) puguin instanciar el mateix bosc realista sense duplicar
## càrrega ni materials. Les claus són `pine`, `oak`, `cypress` i `bush`.
func forest_lod_meshes() -> Dictionary:
	_prepare_assets()
	return _lod_meshes


# ============================================================================
#  Assets i materials
# ============================================================================

func _prepare_assets() -> void:
	_materials[&"MAT_ForestPineBark"] = _make_bark_material("RF_PineBark", Color(1.25, 1.08, 0.95), PINE_BARK_UV)
	# `RF_OakBark` és l'atles d'una soca escanejada: repetit, se'n veuen les
	# costures. L'alzina fa servir l'escorça clivellada del pi, més grisa.
	_materials[&"MAT_ForestOakBark"] = _make_bark_material("RF_PineBark", Color(1.05, 1.06, 1.02), OAK_BARK_UV)
	_materials[&"MAT_ForestCypressBark"] = _make_bark_material("RF_CypressBark", Color(0.95, 0.92, 0.86), PINE_BARK_UV)
	_materials[&"MAT_ForestPineNeedles"] = _make_leaf_material(
		"RF_PineNeedles", Color(0.66, 0.90, 0.56), 0.80)
	_materials[&"MAT_ForestOakLeaves"] = _make_leaf_material(
		"RF_OakLeaves", Color(0.66, 0.74, 0.46), 0.86)
	_materials[&"MAT_ForestCypressTwigs"] = _make_leaf_material(
		"RF_CypressTwigs", Color(0.56, 0.72, 0.48), 0.84)
	_meshes[&"pine"] = _load_tree_mesh("RF_Pine", "MAT_ForestPineBark", "MAT_ForestPineNeedles")
	_meshes[&"oak"] = _load_tree_mesh("RF_Oak", "MAT_ForestOakBark", "MAT_ForestOakLeaves")
	_meshes[&"cypress"] = _load_tree_mesh("RF_Cypress", "MAT_ForestCypressBark", "MAT_ForestCypressTwigs")
	_meshes[&"bush"] = _load_tree_mesh("RF_Bush", "MAT_ForestOakBark", "MAT_ForestOakLeaves")
	for species in LOD_MODELS.keys():
		var lods: Array = []
		var bark_name := "MAT_ForestOakBark"
		var leaf_name := "MAT_ForestOakLeaves"
		match species:
			&"pine":
				bark_name = "MAT_ForestPineBark"
				leaf_name = "MAT_ForestPineNeedles"
			&"cypress":
				bark_name = "MAT_ForestCypressBark"
				leaf_name = "MAT_ForestCypressTwigs"
		for model_name in LOD_MODELS[species]:
			var mesh := _load_tree_mesh(String(model_name), bark_name, leaf_name)
			if mesh != null:
				lods.append(mesh)
		if not lods.is_empty():
			_lod_meshes[species] = lods


func _make_bark_material(prefix: String, tint: Color, uv_scale: Vector3) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(TEX_ROOT + prefix + "_Albedo.jpg") as Texture2D
	m.albedo_color = tint
	m.uv1_scale = uv_scale
	var norm := load(TEX_ROOT + prefix + "_Normal.jpg") as Texture2D
	if norm != null:
		m.normal_enabled = true
		m.normal_texture = norm
		m.normal_scale = BARK_NORMAL
	var orm := load(TEX_ROOT + prefix + "_ORM.jpg") as Texture2D
	if orm != null:
		m.roughness_texture = orm
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		m.metallic_texture = orm
		m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
		m.metallic = 1.0
		m.ao_enabled = true
		m.ao_texture = orm
		m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.roughness = 1.0
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.vertex_color_use_as_albedo = true
	return m


func _make_leaf_material(prefix: String, tint: Color, roughness: float) -> ShaderMaterial:
	# Sense normal map ni filtre anisotròpic: amb centenars de capes de fulles
	# solapades aquests dos costos es notaven molt.
	var m := ShaderMaterial.new()
	m.shader = LEAF_SHADER
	m.set_shader_parameter("albedo_tex", load(TEX_ROOT + prefix + "_Albedo.png") as Texture2D)
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("roughness", roughness)
	return m


func _load_tree_mesh(model_name: String, bark_name: String, leaf_name: String) -> ArrayMesh:
	var path := MODEL_ROOT + model_name + ".glb"
	if not ResourceLoader.exists(path):
		push_warning("RasoForest: falta el model %s" % path)
		return null
	var ps := load(path) as PackedScene
	if ps == null:
		return null
	var inst := ps.instantiate()
	var mi := _find_mesh_instance(inst)
	if mi == null or mi.mesh == null:
		inst.free()
		return null
	var out := mi.mesh.duplicate() as ArrayMesh
	inst.free()
	if out == null:
		return null
	for s in range(out.get_surface_count()):
		var src := out.surface_get_material(s)
		var mname := String(src.resource_name) if src != null else ""
		var target: Material = _materials.get(StringName(mname))
		if target == null:
			var lower := mname.to_lower()
			if lower.contains("bark"):
				target = _materials.get(StringName(bark_name))
			elif lower.contains("needle") or lower.contains("leaves") or lower.contains("twig"):
				target = _materials.get(StringName(leaf_name))
		if target != null:
			out.surface_set_material(s, target)
	return out


func _find_mesh_instance(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		return node as MeshInstance3D
	for c in node.get_children():
		var found := _find_mesh_instance(c)
		if found != null:
			return found
	return null


# ============================================================================
#  Carreteres que travessen el bosc
# ============================================================================

## Carretera del nord: baixa recta pel bosc i per ponent del poble (X −70)
## fins a Z −62,5, on l'enllaç oest del món continua cap al Carrer Major sud
## i l'accés al pàrquing connecta amb el pàrquing de l'Hospital.
func _build_road_path() -> Array[Vector2]:
	var pts: Array[Vector2] = []
	var step := ROAD_RIBBON_STEP
	var z := ROAD_START_Z
	while z < ROAD_JOIN_Z - 0.001:
		pts.append(Vector2(ROAD_LINE_X, z))
		z += step
	pts.append(Vector2(ROAD_LINE_X, ROAD_JOIN_Z))
	return pts


## Carretera del sud: surt de l'esplanada sud de les fàbriques (X 24, Z 104),
## travessa el bosc del sud i arriba fins a la boira (Z 207). La corba és
## suau i arrenca amb derivada nul·la per enllaçar recta amb la del nord.
func _south_road_x(z: float) -> float:
	if z <= SOUTH_ROAD_CURVE_START_Z:
		return SOUTH_ROAD_X
	var t := z - SOUTH_ROAD_CURVE_START_Z
	return SOUTH_ROAD_X + SOUTH_ROAD_CURVE_AMP * 0.5 * (1.0 - cos(t * SOUTH_ROAD_CURVE_FREQ))


func _build_south_road_path() -> Array[Vector2]:
	var pts: Array[Vector2] = []
	var step := ROAD_RIBBON_STEP
	var z := SOUTH_ROAD_START_Z
	while z < SOUTH_ROAD_END_Z - 0.001:
		pts.append(Vector2(_south_road_x(z), z))
		z += step
	pts.append(Vector2(_south_road_x(SOUTH_ROAD_END_Z), SOUTH_ROAD_END_Z))
	return pts


func _build_route_marks(road: Node3D, pts: Array[Vector2], cum: PackedFloat32Array,
		paint_faded: Material, paint_worn: Material, crack: Material, crack_count: int) -> void:
	var total := cum[cum.size() - 1] if cum.size() > 0 else 0.0
	# Marques centrals discontínues gastades i línies de vora.
	var dash_s := 4.0
	while dash_s < total - 3.0:
		if int(round((dash_s - 4.0) / ROAD_DASH_PERIOD)) % 3 != 2:
			RasoRoadBuilder.place_mark(road, pts, cum, dash_s, 0.0,
				Vector3(0.20, 0.008, ROAD_DASH_LEN + 0.4), paint_faded)
		dash_s += ROAD_DASH_PERIOD
	var edge_s := 7.0
	var edge_i := 0
	while edge_s < total - 4.0:
		for side_f in [-1.0, 1.0]:
			var side := float(side_f)
			if (edge_i * 13 + int(side * 3)) % 7 == 0:
				continue  # trams esborrats
			RasoRoadBuilder.place_mark(road, pts, cum, edge_s,
				side * (ROAD_WIDTH * 0.5 - 0.40), Vector3(0.11, 0.007, 7.4), paint_worn)
		edge_s += 9.0
		edge_i += 1
	# Esquerdes i pegats de quitrà a l'asfalt.
	for i in range(crack_count):
		var cs := _rng.randf_range(3.0, maxf(4.0, total - 3.0))
		var sample := RasoRoadBuilder.path_sample(pts, cum, cs)
		var fwd: Vector2 = sample["dir"]
		var pos: Vector2 = sample["pos"]
		var lateral := _rng.randf_range(-ROAD_WIDTH * 0.42, ROAD_WIDTH * 0.42)
		RasoRoadBuilder.place_box(road, pos + RasoRoadBuilder.path_right(fwd) * lateral,
			fwd, _rng.randf_range(-0.55, 0.55),
			Vector3(_rng.randf_range(0.10, 0.24), 0.006, _rng.randf_range(0.6, 2.0)), crack)


func _build_road(parent: Node3D) -> void:
	var road := Node3D.new()
	road.name = "CarreteraDelBosc"
	parent.add_child(road)
	var asphalt: Material = RasoRoadBuilder.asphalt_material()
	var gravel: Material = RasoRoadBuilder.gravel_material()
	var paint: StandardMaterial3D = PBR_LIBRARY.make(&"paint_white")
	var paint_faded := paint.duplicate() as StandardMaterial3D
	if paint_faded != null:
		paint_faded.albedo_color = Color(0.80, 0.78, 0.66)
	var paint_worn := paint.duplicate() as StandardMaterial3D
	if paint_worn != null:
		paint_worn.albedo_color = Color(0.52, 0.50, 0.42)
	var crack: Material = _w._mat("dark")

	_road_routes.clear()
	var north_pts := _build_road_path()
	var north_cum := RasoRoadBuilder.path_cumulative(north_pts)
	_road_routes.append({"pts": north_pts, "cum": north_cum})
	var south_pts := _build_south_road_path()
	var south_cum := RasoRoadBuilder.path_cumulative(south_pts)
	_road_routes.append({"pts": south_pts, "cum": south_cum})

	# Carretera del nord: calçada i vorals en cintes contínues. Els vorals de
	# grava s'aturen abans d'entrar al poble; la resta fins al creuament ja és
	# la calçada urbana de la carretera de l'Hospital.
	var north_shoulder_pts := RasoRoadBuilder.path_prefix_z(north_pts, SHOULDER_END_Z)
	RasoRoadBuilder.build_ribbon(parent, "AsfaltDelBosc", north_pts,
		-ROAD_WIDTH * 0.5, ROAD_WIDTH * 0.5, RasoRoadBuilder.ROAD_TOP_OFFSET, asphalt)
	RasoRoadBuilder.build_ribbon(parent, "VoralOest", north_shoulder_pts,
		-ROAD_WIDTH * 0.5 - SHOULDER_WIDTH, -ROAD_WIDTH * 0.5,
		RasoRoadBuilder.SHOULDER_TOP_OFFSET, gravel)
	RasoRoadBuilder.build_ribbon(parent, "VoralEst", north_shoulder_pts,
		ROAD_WIDTH * 0.5, ROAD_WIDTH * 0.5 + SHOULDER_WIDTH,
		RasoRoadBuilder.SHOULDER_TOP_OFFSET, gravel)
	_build_route_marks(road, north_pts, north_cum, paint_faded, paint_worn, crack, 14)

	# Carretera del sud fins a la boira, amb els seus vorals i marques.
	RasoRoadBuilder.build_ribbon(parent, "AsfaltDelSud", south_pts,
		-ROAD_WIDTH * 0.5, ROAD_WIDTH * 0.5, RasoRoadBuilder.ROAD_TOP_OFFSET, asphalt)
	RasoRoadBuilder.build_ribbon(parent, "VoralOestSud", south_pts,
		-ROAD_WIDTH * 0.5 - SHOULDER_WIDTH, -ROAD_WIDTH * 0.5,
		RasoRoadBuilder.SHOULDER_TOP_OFFSET, gravel)
	RasoRoadBuilder.build_ribbon(parent, "VoralEstSud", south_pts,
		ROAD_WIDTH * 0.5, ROAD_WIDTH * 0.5 + SHOULDER_WIDTH,
		RasoRoadBuilder.SHOULDER_TOP_OFFSET, gravel)
	_build_route_marks(road, south_pts, south_cum, paint_faded, paint_worn, crack, 10)

	# Dos cotxes abandonats als vorals de cada carretera del bosc.
	var car_z := -142.0
	var car_x := ROAD_LINE_X + ROAD_WIDTH * 0.5 + 1.05
	_w._build_car(Vector3(car_x, TERRAIN_SCRIPT.ground_y(car_x, car_z) + 0.02, car_z),
		0.04, true, road)
	var car2_z := -112.0
	var car2_x := ROAD_LINE_X - ROAD_WIDTH * 0.5 - 1.05
	_w._build_car(Vector3(car2_x, TERRAIN_SCRIPT.ground_y(car2_x, car2_z) + 0.02, car2_z),
		PI - 0.03, false, road)
	var south_car_z := 137.0
	var south_car_x := _south_road_x(south_car_z) + ROAD_WIDTH * 0.5 + 1.05
	_w._build_car(Vector3(south_car_x, TERRAIN_SCRIPT.ground_y(south_car_x, south_car_z) + 0.02,
		south_car_z), 0.03, true, road)
	var south_car2_z := 174.0
	var south_car2_x := _south_road_x(south_car2_z) - ROAD_WIDTH * 0.5 - 1.05
	_w._build_car(Vector3(south_car2_x,
		TERRAIN_SCRIPT.ground_y(south_car2_x, south_car2_z) + 0.02, south_car2_z),
		PI - 0.035, false, road)


# ============================================================================
#  Bosc
# ============================================================================

func _build_forest(parent: Node3D) -> void:
	var forest := Node3D.new()
	forest.name = "BoscPerimetral"
	parent.add_child(forest)
	var tree_entries := {
		&"pine": {"near": [], "far": []},
		&"oak": {"near": [], "far": []},
		&"cypress": {"near": [], "far": []},
	}
	var bush_entries: Array = []
	var dead_positions: Array[Vector3] = []
	_placed_trees.clear()

	# Corona propera: arbres densos i grans que tapen la vora del poble.
	_scatter_trees_zone(tree_entries, dead_positions, NEAR_TREES_TARGET,
		0.0, NEAR_DEPTH, NEAR_MIN_DISTANCE, true)
	# Resta del bosc fins a la boira.
	_scatter_trees_zone(tree_entries, dead_positions, OUTER_TREES_TARGET,
		NEAR_DEPTH, 999.0, OUTER_MIN_DISTANCE, false)
	_scatter_bushes(bush_entries)

	# Arbres d'accent al camí del portal de la Platja del Naufragi (dins els
	# límits, a banda i banda del camí, com feia el perímetre anterior).
	_add_accent_tree(tree_entries, &"oak", Vector3(62.0, 0.0, GATE_Z - 7.8), 0.82, 1.0)
	_add_accent_tree(tree_entries, &"pine", Vector3(66.5, 0.0, GATE_Z + 8.2), 0.86, 2.4)
	_add_accent_tree(tree_entries, &"cypress", Vector3(71.0, 0.0, GATE_Z - 8.4), 0.82, 0.0)
	_add_accent_tree(tree_entries, &"pine", Vector3(73.5, 0.0, GATE_Z + 8.8), 0.80, 4.1)
	_add_accent_tree(tree_entries, &"oak", Vector3(57.0, 0.0, GATE_Z + 8.6), 0.78, 2.0)
	_add_accent_tree(tree_entries, &"pine", Vector3(51.5, 0.0, GATE_Z - 8.0), 0.82, 5.2)

	_flush_multimeshes(forest, tree_entries, &"Arbres")
	_flush_bushes(forest, bush_entries)
	_scatter_dead_trees(forest, dead_positions)


func _rect_distance(x: float, z: float) -> float:
	# Distància al rectangle interior [-INNER_X, INNER_X] x [INNER_Z0, INNER_Z1].
	var dx := maxf(maxf(INNER_X - x, x - INNER_X), 0.0)
	var az0 := INNER_Z0 - z
	var az1 := z - INNER_Z1
	var dz := maxf(maxf(az0, az1), 0.0)
	return sqrt(dx * dx + dz * dz)


func _inside_town(x: float, z: float) -> bool:
	return absf(x) < INNER_X and z > INNER_Z0 and z < INNER_Z1


func _ground_height(x: float, z: float) -> float:
	return TERRAIN_SCRIPT.ground_y(x, z)


func _road_clear(x: float, z: float, clearance: float) -> bool:
	if _road_routes.is_empty():
		return false
	var probe := Vector2(x, z)
	var clear_sq := clearance * clearance
	for route in _road_routes:
		var pts: Array[Vector2] = route["pts"]
		for i in range(pts.size() - 1):
			var a := pts[i]
			var ab := pts[i + 1] - a
			var len_sq := ab.length_squared()
			var t := 0.0
			if len_sq > 0.000001:
				t = clampf((probe - a).dot(ab) / len_sq, 0.0, 1.0)
			if (a + ab * t).distance_squared_to(probe) < clear_sq:
				return true
	return false

func _gate_clear(x: float, z: float) -> bool:
	if x > INNER_X and x < GATE_PATH_OUTER_X and absf(z - GATE_Z) < GATE_PATH_CLEAR:
		return true
	# Passadís del camí de terra cap al Camp dels Vàndalos (ponent).
	return x < -INNER_X and x > -VANDAL_GATE_OUTER_X \
		and absf(z - VANDAL_GATE_Z) < VANDAL_GATE_CLEAR


func _can_place(x: float, z: float, road_clearance: float, min_dist: float) -> bool:
	if _inside_town(x, z):
		return false
	if _road_clear(x, z, road_clearance):
		return false
	if _gate_clear(x, z):
		return false
	if min_dist <= 0.0:
		return true
	var min_sq := min_dist * min_dist
	for p in _placed_trees:
		var dx := p.x - x
		var dz := p.y - z
		if dx * dx + dz * dz < min_sq:
			return false
	return true


## Reparteix `target` arbres amb mostreig aleatori dins la corona de profunditat
## `min_depth..max_depth`, respectant la distància mínima i els passadissos.
func _scatter_trees_zone(tree_entries: Dictionary, dead_positions: Array[Vector3],
		target: int, min_depth: float, max_depth: float, min_dist: float,
		near_belt: bool) -> void:
	var placed := 0
	var attempts := 0
	var max_attempts := target * 16
	while placed < target and attempts < max_attempts:
		attempts += 1
		var x := _rng.randf_range(-FOREST_X, FOREST_X)
		var z := _rng.randf_range(FOREST_Z0, FOREST_Z1)
		if _inside_town(x, z):
			continue
		var depth := _rect_distance(x, z)
		if depth <= 0.5 or depth <= min_depth or depth > max_depth:
			continue
		if not _can_place(x, z, ROAD_TREE_CLEAR, min_dist):
			continue
		var species := _pick_species(near_belt)
		_add_tree(tree_entries, species, x, z, near_belt)
		_placed_trees.append(Vector2(x, z))
		placed += 1
		if _rng.randf() < 0.02 and dead_positions.size() < DEAD_TREE_COUNT:
			var px := x + _rng.randf_range(1.2, 2.6)
			var pz := z + _rng.randf_range(-1.5, 1.5)
			if not _inside_town(px, pz) and not _road_clear(px, pz, ROAD_TREE_CLEAR):
				dead_positions.append(Vector3(px, _ground_height(px, pz), pz))


func _scatter_bushes(bush_entries: Array) -> void:
	if not _meshes.has(&"bush") or _meshes[&"bush"] == null:
		return
	var placed := 0
	var attempts := 0
	var max_attempts := BUSH_TARGET * 12
	while placed < BUSH_TARGET and attempts < max_attempts:
		attempts += 1
		var bx := _rng.randf_range(-FOREST_X, FOREST_X)
		var bz := _rng.randf_range(FOREST_Z0, FOREST_Z1)
		if _inside_town(bx, bz) or _rect_distance(bx, bz) > BUSH_DEPTH:
			continue
		if _road_clear(bx, bz, ROAD_BUSH_CLEAR) or _gate_clear(bx, bz):
			continue
		_add_bush(bush_entries, bx, bz)
		placed += 1


func _pick_species(near_belt: bool) -> StringName:
	var roll := _rng.randf()
	if near_belt:
		if roll < 0.46:
			return &"pine"
		if roll < 0.78:
			return &"oak"
		if roll < 0.90:
			return &"cypress"
		return &"pine"
	if roll < 0.44:
		return &"pine"
	if roll < 0.76:
		return &"oak"
	if roll < 0.88:
		return &"cypress"
	return &"oak"


func _add_tree(tree_entries: Dictionary, species: StringName, x: float, z: float,
		near_belt: bool) -> void:
	if not _meshes.has(species) or _meshes[species] == null:
		return
	var y := _ground_height(x, z)
	var scale_f: float
	var color: Color
	match species:
		&"pine":
			scale_f = _rng.randf_range(0.95, 1.45) if near_belt else _rng.randf_range(0.88, 1.35)
			color = Color(_rng.randf_range(0.78, 1.02), _rng.randf_range(0.84, 1.04),
				_rng.randf_range(0.70, 0.94))
		&"oak":
			scale_f = _rng.randf_range(0.90, 1.34) if near_belt else _rng.randf_range(0.84, 1.26)
			color = Color(_rng.randf_range(0.74, 1.0), _rng.randf_range(0.82, 1.04),
				_rng.randf_range(0.64, 0.90))
		_:
			scale_f = _rng.randf_range(0.90, 1.36) if near_belt else _rng.randf_range(0.82, 1.24)
			color = Color(_rng.randf_range(0.72, 0.98), _rng.randf_range(0.80, 1.04),
				_rng.randf_range(0.68, 0.94))
	var yaw := _rng.randf_range(0.0, TAU)
	var xz_scale := scale_f * _rng.randf_range(0.9, 1.08)
	var basis := Basis.from_euler(Vector3(_rng.randf_range(-0.025, 0.025), yaw,
		_rng.randf_range(-0.025, 0.025))).scaled(Vector3(xz_scale, scale_f, xz_scale))
	var xform := Transform3D(basis, Vector3(x, y, z))
	var bucket := "near" if _rect_distance(x, z) <= NEAR_SHADOW_DEPTH else "far"
	(tree_entries[species][bucket] as Array).append([xform, color])


func _add_accent_tree(tree_entries: Dictionary, species: StringName, pos: Vector3,
		scale_f: float, yaw: float) -> void:
	if not _meshes.has(species) or _meshes[species] == null:
		return
	var y := TERRAIN_SCRIPT.height(pos.x, pos.z)
	var basis := Basis.from_euler(Vector3(0.0, yaw, 0.0)).scaled(Vector3.ONE * scale_f)
	var xform := Transform3D(basis, Vector3(pos.x, y, pos.z))
	(tree_entries[species]["near"] as Array).append([xform, Color(0.92, 0.94, 0.84)])


func _add_bush(bush_entries: Array, x: float, z: float) -> void:
	if not _meshes.has(&"bush") or _meshes[&"bush"] == null:
		return
	var y := _ground_height(x, z)
	var scale_f := _rng.randf_range(0.85, 1.70)
	var yaw := _rng.randf_range(0.0, TAU)
	var basis := Basis.from_euler(Vector3(0.0, yaw, 0.0)).scaled(Vector3(scale_f, scale_f, scale_f))
	var color := Color(_rng.randf_range(0.72, 1.0), _rng.randf_range(0.78, 1.02),
		_rng.randf_range(0.60, 0.88))
	bush_entries.append([Transform3D(basis, Vector3(x, y, z)), color])


func _flush_multimeshes(parent: Node3D, tree_entries: Dictionary, prefix: StringName) -> void:
	for species in tree_entries.keys():
		var lods: Array = _lod_meshes.get(species, [])
		if lods.is_empty():
			continue
		var buckets: Dictionary = tree_entries[species]
		var entries: Array = []
		entries.append_array(buckets["near"])
		entries.append_array(buckets["far"])
		if entries.is_empty():
			continue
		var levels: Array = []
		levels.append({
			"mesh": lods[0],
			"suffix": "Proper",
			"range_begin": 0.0,
			"range_end": TREE_LOD0_END,
			# L'ombra es delega a la malla reduïda `Ombra`: així la passada
			# d'ombra no dibuixa les 400 targetes de fulla del LOD0.
			"cast_shadow": GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		})
		if lods.size() > 1:
			levels.append({
				"mesh": lods[1],
				"suffix": "Mig",
				"range_begin": TREE_LOD1_BEGIN,
				"range_end": TREE_LOD1_END,
				"cast_shadow": GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			})
		var shadow_lod: Mesh = lods[min(2, lods.size() - 1)]
		levels.append({
			"mesh": shadow_lod,
			"suffix": "Ombra",
			"range_begin": 0.0,
			"range_end": TREE_LOD0_END,
			"cast_shadow": GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY,
		})
		if lods.size() > 2:
			levels.append({
				"mesh": lods[2],
				"suffix": "Llunya",
				"range_begin": TREE_LOD2_BEGIN,
				"range_end": 0.0,
				"cast_shadow": GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			})
		CHUNKED_MULTIMESH.build(parent, "%s_%s" % [String(prefix), String(species)],
			entries, TREE_CHUNK_SIZE, levels, {"species": String(species)})


func _flush_bushes(parent: Node3D, bush_entries: Array) -> void:
	var lods: Array = _lod_meshes.get(&"bush", [])
	if lods.is_empty():
		return
	var levels: Array = [{
		"mesh": lods[0],
		"suffix": "Proper",
		"range_begin": 0.0,
		"range_end": BUSH_LOD0_END,
		"cast_shadow": false,
	}]
	if lods.size() > 1:
		levels.append({
			"mesh": lods[1],
			"suffix": "Llunya",
			"range_begin": BUSH_LOD1_BEGIN,
			"range_end": BUSH_LOD1_END,
			"cast_shadow": false,
		})
	CHUNKED_MULTIMESH.build(parent, "Matolls", bush_entries, BUSH_CHUNK_SIZE, levels,
		{"species": "bush"})


func _scatter_dead_trees(parent: Node3D, positions: Array[Vector3]) -> void:
	var dead := Node3D.new()
	dead.name = "ArbresMorts"
	parent.add_child(dead)
	for p in positions:
		_w._build_dead_tree(p, dead)

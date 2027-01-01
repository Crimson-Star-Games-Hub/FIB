extends McpTestSuite
## Proves dels **acabats de Ciudad Caos 2.0** (fases 2 a 5): estils de façana,
## aspecte de cada edifici de cada districte, rètols, murals, mida de les malles i cotes del carrer.
## El que només té La Estación és a `test_caos_estacion_acabats.gd`.
## Que s'hi pugui caminar ho comprova `test_caos_volums.gd`.

const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const FACE := preload("res://scripts/caos_facade_face.gd")
const DETAIL := preload("res://scripts/caos_facade_detail.gd")
const KIT := preload("res://scripts/caos_facade_kit.gd")
const ENSANCHE_LOOKS := preload("res://scripts/caos_ensanche_looks.gd")
const ENSANCHE_STREET := preload("res://scripts/caos_ensanche_street.gd")
const ARRABAL_LOOKS := preload("res://scripts/caos_arrabal_looks.gd")
const ARRABAL_STREET := preload("res://scripts/caos_arrabal_street.gd")
const ARRABAL_BUILDINGS := preload("res://scripts/caos_arrabal_buildings.gd")
const ARRABAL_BLOCKS := preload("res://scripts/caos_arrabal_blocks.gd")
const CASCO_LOOKS := preload("res://scripts/caos_casco_looks.gd")
const CASCO_BLOCKS := preload("res://scripts/caos_casco_blocks.gd")
const CASCO_STREET := preload("res://scripts/caos_casco_street.gd")
const ESTACION_LOOKS := preload("res://scripts/caos_estacion_looks.gd")
const ESTACION_BLOCKS := preload("res://scripts/caos_estacion_blocks.gd")
const ESTACION_STREET := preload("res://scripts/caos_estacion_street.gd")
const CATHEDRAL := preload("res://scripts/caos_casco_cathedral.gd")
const TOWER := preload("res://scripts/caos_casco_tower.gd")
const LANDMARKS := preload("res://scripts/caos_landmarks.gd")
const RIVER := preload("res://scripts/caos_river.gd")
const BRIDGE := preload("res://scripts/caos_river_bridge.gd")
const SIGNS := preload("res://scripts/caos_signs.gd")
const BUILDER := preload("res://scripts/caos_ensanche_builder.gd")
const SKYLINE := preload("res://scripts/caos_skyline.gd")

## Mida de les taules `uniform vec4 ...[N]` de `caos_facade.gdshader`.
const SHADER_ROWS := 20
const FINISHED := {
	"caos_ensanche": [ENSANCHE_LOOKS.LOOKS, preload("res://scripts/caos_ensanche_blocks.gd").BLOCKS],
	"caos_arrabal": [ARRABAL_LOOKS.LOOKS, ARRABAL_BLOCKS.BLOCKS],
	"caos_casco": [CASCO_LOOKS.LOOKS, CASCO_BLOCKS.BLOCKS + CASCO_BLOCKS.SOUTH_BANK],
	"caos_estacion": [ESTACION_LOOKS.LOOKS, ESTACION_BLOCKS.BLOCKS],
}
## Baixos sota els blocs aixecats d'El Arrabal: [volum, cares amb aparadors].
const PLINTHS := {
	"BaixosPonent": [ARRABAL_BLOCKS.BASEMENT, "e"],
	"CobertizoModel": [ARRABAL_BUILDINGS.COBERTIZO_BOX, "e"],
	"PosadaModel": [ARRABAL_BUILDINGS.POSADA_BOX, "swe"],
}
## Un bloc sencer: per damunt d'això el districte no aniria fi al nivell Mitjà.
const MAX_BUILDING_TRIS := 32000
const PUDDLE_Y := 0.05


func suite_name() -> String:
	return "caos_facanes"


func test_styles_fit_the_shader() -> void:
	assert_true(MATERIALS.STYLES.size() <= SHADER_ROWS, "Massa estils per a les taules del shader")
	assert_contains(FileAccess.get_file_as_string("res://shaders/caos_facade_body.gdshaderinc"), "STYLES = %d" % SHADER_ROWS, "La mida de la taula ha canviat")
	for id: StringName in MATERIALS.STYLES:
		var s: Dictionary = MATERIALS.STYLES[id]
		for field: String in ["opening", "joinery", "life", "wall"]:
			assert_eq((s[field] as Array).size(), 4, "%s.%s ha de tenir quatre valors" % [id, field])
		var o: Array = s["opening"]
		assert_true(float(o[1]) < float(s["cell"]), "%s: la finestra no hi cap d'amplada" % id)
		assert_true(float(o[2]) + float(o[3]) < float(o[0]) or float(o[2]) == 0.0, "%s: la finestra no hi cap d'alçada" % id)


func test_every_finished_building_has_a_look() -> void:
	for district: String in FINISHED:
		var looks: Dictionary = FINISHED[district][0]
		var names: Array = PLINTHS.keys() if district == "caos_arrabal" else []
		for spec: Dictionary in FINISHED[district][1]:
			if spec.get("estat", &"habitat") == &"esquelet":
				continue
			var id := String(spec["n"])
			names.append(id)
			assert_true(looks.has(id), "%s no té aspecte" % id)
			assert_true(MATERIALS.STYLES.has(looks.get(id, {}).get("style")), "%s té un estil desconegut" % id)
		for id: String in looks:
			assert_true(id in names, "L'aspecte %s no és de cap edifici" % id)


func test_signs_are_in_the_atlas() -> void:
	for district: String in FINISHED:
		var looks: Dictionary = FINISHED[district][0]
		for id: String in looks:
			if looks[id].has("name"):
				assert_true(SIGNS.rect_of(looks[id]["name"]).has_area(), "El rètol «%s» no és a l'atles" % looks[id]["name"])
			var shops: Variant = looks[id].get("shops", [])
			var rows: Array = (shops as Dictionary).values() if shops is Dictionary else [shops]
			for row: Array in rows:
				for text: String in row:
					if text.is_empty() or text == "portal":
						continue
					assert_true(SIGNS.rect_of(text).size.x > 0.0, "El rètol «%s» no és a l'atles" % text)
	for plate: Array in ARRABAL_BLOCKS.PLATES + CASCO_BLOCKS.PLATES + ESTACION_BLOCKS.PLATES:
		assert_true(SIGNS.rect_of(plate[0]).size.x > 0.0, "La placa «%s» no és a l'atles" % plate[0])
	for folder: String in [MATERIALS.TEX, MATERIALS.TEX_ARRABAL, MATERIALS.TEX_CASCO, MATERIALS.TEX_ESTACION]:
		var atlas := load(folder + "signs.png") as Texture2D
		assert_eq(atlas.get_width(), int(SIGNS.SIZE), "L'atles %s ha canviat de mida" % folder)


## Cap comerç no surt dues vegades al mateix barri.
func test_shops_are_unique() -> void:
	_check_shops(ARRABAL_LOOKS.LOOKS)
	_check_shops(CASCO_LOOKS.LOOKS)
	_check_shops(ESTACION_LOOKS.LOOKS)


func _check_shops(looks: Dictionary) -> void:
	var seen := {}
	for id: String in looks:
		for row: Array in (looks[id].get("shops", {}) as Dictionary).values():
			for text: String in row:
				if text.is_empty() or text == "portal":
					continue
				assert_false(seen.has(text), "«%s» surt a %s i a %s" % [text, id, seen.get(text)])
				seen[text] = id


## Els murals van en mitgeres sense finestres i hi caben sencers.
func test_murals_fit_on_blind_walls() -> void:
	for spec: Dictionary in ARRABAL_BLOCKS.BLOCKS:
		var murals: Dictionary = ARRABAL_LOOKS.LOOKS[spec["n"]].get("mural", {})
		for side: String in murals:
			var width := float(murals[side][1])
			var axis: Array = spec["x"] if side in "ns" else spec["z"]
			assert_true(SIGNS.MURALS.has(murals[side][0]), "El mural «%s» no existeix" % murals[side][0])
			assert_false(side in String(spec["cares"]), "El mural de %s taparia finestres" % spec["n"])
			assert_true(width < float(axis[1]) - float(axis[0]), "El mural de %s no hi cap" % spec["n"])


## Els baixos queden sota el bloc que aguanten, amb col·lisió i sense tocar-lo.
func test_plinths_sit_under_their_blocks() -> void:
	var world := _world()
	var kit = DETAIL.new(BUILDER.new(world), ARRABAL_LOOKS.LOOKS)
	for id: String in PLINTHS:
		var box: AABB = PLINTHS[id][0]
		var under := ARRABAL_BLOCKS.BLOCKS.any(func(spec: Dictionary) -> bool:
			return box.end.y < float(spec.get("y", 0.0)) and box.position.x >= float(spec["x"][0]) - 0.01 and box.position.z >= float(spec["z"][0]) - 0.01)
		assert_true(under, "%s no és sota cap bloc" % id)
		var node: Node3D = kit.plinth(world, id, box, PLINTHS[id][1])
		assert_eq(node.find_children("Colisio*", "", true, false).size(), 1, "%s no té col·lisió" % id)


## Els quatre districtes porten acabats, i el fons també.
func test_no_district_is_left_grey() -> void:
	assert_eq(FINISHED.size(), 4, "Ciudad Caos té quatre districtes")
	for id: String in FINISHED:
		var consts: Dictionary = (load("res://scripts/%s_blocks.gd" % id) as Script).get_script_constant_map()
		assert_true(consts.has("DETAIL"), "%s encara és gris" % id)
		assert_true((consts["SKYLINE_CFG"] as Dictionary).get("acabat", false), "%s té el fons gris" % id)


## Cada edifici: malles que es poden fusionar, materials del conjunt i cap obra nova
## a l'alçada de la gent tret de les torres d'escala.
func test_finished_buildings_are_light_and_solid() -> void:
	for district: String in FINISHED:
		_check_buildings(FINISHED[district][0], FINISHED[district][1])


func _world() -> Node3D:
	var world := Node3D.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(world)
	track(world)
	return world


func _check_buildings(looks: Dictionary, blocks: Array) -> void:
	var world := _world()
	var kit = DETAIL.new(BUILDER.new(world), looks)
	var known: Array = MATERIALS.pieces().values() + [MATERIALS.arrabal_signs(), MATERIALS.casco_signs(), MATERIALS.estacion_signs(), MATERIALS.murals(), CityMaterialLibrary.get_material(load("res://scripts/caos_ferida.gd").HEAP)]
	for spec: Dictionary in blocks:
		var node: Node3D = await kit.build(world, spec)
		var total := 0
		for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
			if mi.owner != null or String(mi.name).begins_with("RV_"):
				continue  # Mobles i runa del catàleg de reserva: ja tenen les seves proves.
			var arrays := mi.mesh.surface_get_arrays(0)
			var tris := (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
			total += tris
			assert_true(tris <= StaticBatcher.HEAVY_MESH_TRIS, "%s/%s no es fusionaria" % [spec["n"], mi.name])
			var wounded: bool = mi.material_override is ShaderMaterial and (mi.material_override as ShaderMaterial).shader == MATERIALS.WOUNDED_SHADER
			assert_true(wounded or mi.material_override in known, "%s/%s té un material solt" % [spec["n"], mi.name])
		assert_true(total > 0 and total <= MAX_BUILDING_TRIS, "%s fa %d triangles" % [spec["n"], total])
		if not spec.get("fons", false):
			assert_true(node.find_children("Colisio*", "", true, false).size() > 0, "%s no té col·lisió" % spec["n"])


func test_rich_and_poor_do_not_look_alike() -> void:
	for id: String in ENSANCHE_LOOKS.LOOKS:
		var life: Array = MATERIALS.STYLES[ENSANCHE_LOOKS.LOOKS[id]["style"]]["life"]
		if id.begins_with("Colonia"):
			assert_eq(float(life[3]), 0.0, "A La Colonia no hi ha vidres trencats")
		elif id.begins_with("Popular"):
			assert_gt(float(life[3]), 0.05, "%s hauria de tenir vidres trencats" % id)
	for spec: Dictionary in ARRABAL_BLOCKS.BLOCKS:
		assert_eq(spec["fam"], &"popular", "A El Arrabal tot són blocs populars")


func test_every_pavement_has_its_own_level() -> void:
	var seen := {}
	for kind: StringName in ENSANCHE_STREET.Y:
		var y: float = ENSANCHE_STREET.Y[kind]
		assert_false(seen.has(y), "%s comparteix cota amb %s" % [kind, seen.get(y)])
		assert_true(y > 0.0 and y < PUDDLE_Y, "%s queda per sobre dels bassals" % kind)
		seen[y] = kind
	assert_true(ENSANCHE_STREET.RAIL_TOP > float(ENSANCHE_STREET.Y[&"llambordins"]), "Els carrils han de sortir dels llambordins")
	assert_true(ARRABAL_STREET.LINE_Y > float(ARRABAL_STREET.Y[&"pista"]) and ARRABAL_STREET.LINE_Y < PUDDLE_Y, "Les línies van pintades sobre la pista")


## Paviments del mateix barri que no es trepitgen.
func test_pavements_do_not_overlap() -> void:
	_check_pavements(ARRABAL_STREET.SURFACES + [[&"pista"] + ARRABAL_STREET.COURT])
	_check_pavements(CASCO_STREET.SURFACES)
	_check_pavements(ESTACION_STREET.SURFACES)
	assert_true(CASCO_STREET.RIBBON_Y > float(CASCO_STREET.Y[&"llambordins"]) and CASCO_STREET.LONG_Y > CASCO_STREET.RIBBON_Y and CASCO_STREET.LONG_Y < PUDDLE_Y,
		"Les cintes de la plaça han d'anar cadascuna a la seva cota")


func _check_pavements(surfaces: Array) -> void:
	var rects: Array[Rect2] = []
	for s: Array in surfaces:
		var r := Rect2(s[1], s[2], float(s[3]) - float(s[1]), float(s[4]) - float(s[2])).grow(-0.01)
		for other in rects:
			assert_false(r.intersects(other), "%s %s trepitja un altre paviment" % [s[0], r])
		rects.append(r)


func test_trees_stay_out_of_arrivals() -> void:
	_check_trees("caos_ensanche", ENSANCHE_STREET.PALMS + ENSANCHE_STREET.ORANGE_TREES)
	_check_trees("caos_arrabal", ARRABAL_STREET.PALMS + ARRABAL_STREET.MULBERRIES)
	_check_trees("caos_casco", CASCO_STREET.PALMS + CASCO_STREET.ORANGES + CASCO_STREET.LANTERNS)
	_check_trees("caos_estacion", ESTACION_STREET.PALMS + ESTACION_STREET.MULBERRIES + ESTACION_STREET.LANTERNS)


func _check_trees(id: String, trees: Array) -> void:
	var def = load("res://scripts/locations/location_registry.gd").by_id(id)
	for tree: Array in trees:
		for key in def.arrivals:
			var p: Vector3 = def.arrivals[key]["position"]
			assert_gt(Vector2(p.x - tree[0], p.z - tree[1]).length(), 2.0, "Un arbre de %s tapa l'arribada %s" % [id, key])


## El nom de la ciutat es llegeix de cara des de dins i des de fora.
func test_the_gate_signs_face_both_ways() -> void:
	var world := _world()
	load("res://scripts/caos_arrabal_gate.gd").new(load("res://scripts/caos_arrabal_builder.gd").new(world)).build(world)
	var inside: Node3D = world.find_child("Retol_CIUDAD_CAOS", true, false)
	var outside: Node3D = world.find_child("Retol_ARRABAL", true, false)
	assert_true(inside.global_basis.z.dot(Vector3.FORWARD) > 0.99, "CIUDAD CAOS ha de mirar cap al nord")
	assert_true(outside.global_basis.z.dot(Vector3.BACK) > 0.99, "ARRABAL ha de mirar cap al sud")


## La torre acabada fa la mateixa alçada i amplada que la que es veu de lluny.
func test_the_near_tower_matches_the_far_one() -> void:
	var world := _world()
	var builder = load("res://scripts/caos_casco_builder.gd").new(world)
	var near := _bounds(await TOWER.build(builder, world, Vector3.ZERO))
	assert_true(near.end.y > 60.0 and near.end.y < 64.0, "La torre fa %.1f m" % near.end.y)
	assert_true(near.size.x > LANDMARKS.CATHEDRAL_TOWER_WIDTH and near.size.x < LANDMARKS.CATHEDRAL_TOWER_WIDTH + 2.5, "La torre fa %.1f m d'ample" % near.size.x)


## La façana de la catedral és corba, i la banda dreta és més baixa que l'esquerra.
func test_the_cathedral_front_is_curved_and_broken() -> void:
	assert_true(CATHEDRAL.plan_z(0.0) < -1.0, "El carrer central ha de ser còncau")
	assert_true(absf(CATHEDRAL.plan_z(CATHEDRAL.CENTER)) < 0.01, "La corba s'ha de tancar al carrer central")
	var front = CATHEDRAL.new(load("res://scripts/caos_casco_builder.gd").new(_world()))
	for x: float in [6.0, 7.5, 9.0]:
		assert_true(front._top(x) < front._top(-x) - 1.0, "A la dreta la façana ha d'haver caigut")


## El pont omple el buit entre les dues ribes i ningú no hi pot caure.
func test_the_bridge_reaches_both_banks() -> void:
	assert_eq([BRIDGE.Z0, BRIDGE.Z1, BRIDGE.BED_Y], [RIVER.Z0, RIVER.Z1, RIVER.BED_Y], "El pont i el riu no fan la mateixa mida")
	var world := _world()
	await RIVER.new(load("res://scripts/caos_casco_builder.gd").new(world)).build(world)
	for id: String in ["ColisioPont", "ColisioBaranaPont", "ColisioAmpitRiu", "ColisioCapella"]:
		assert_true(world.find_child(id, true, false) != null, "Falta %s" % id)
	assert_gt(RIVER.WATER_Y, RIVER.bed_height(67.0), "L'aigua ha de cobrir el fons")


static func _bounds(node: Node3D) -> AABB:
	var out := AABB()
	for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		var box: AABB = mi.transform * mi.get_aabb()
		out = box if out.size == Vector3.ZERO else out.merge(box)
	return out

extends McpTestSuite
## Proves dels **acabats de Ciudad Caos 2.0** (fase 2): estils de façana, aspecte
## de cada edifici d'El Ensanche, rètols, mida de les malles i cotes del carrer.
## Que s'hi pugui caminar ho comprova `test_caos_volums.gd`.

const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const FACE := preload("res://scripts/caos_facade_face.gd")
const DETAIL := preload("res://scripts/caos_facade_detail.gd")
const KIT := preload("res://scripts/caos_facade_kit.gd")
const LOOKS := preload("res://scripts/caos_ensanche_looks.gd")
const BLOCKS := preload("res://scripts/caos_ensanche_blocks.gd")
const STREET := preload("res://scripts/caos_ensanche_street.gd")
const SIGNS := preload("res://scripts/caos_signs.gd")
const BUILDER := preload("res://scripts/caos_ensanche_builder.gd")
const SKYLINE := preload("res://scripts/caos_skyline.gd")

## Mida de les taules `uniform vec4 ...[N]` de `caos_facade.gdshader`.
const SHADER_ROWS := 20
const GREY_DISTRICTS := ["caos_arrabal", "caos_casco", "caos_estacion"]
## Un bloc sencer: per damunt d'això el districte no aniria fi al nivell Mitjà.
const MAX_BUILDING_TRIS := 32000
const PUDDLE_Y := 0.05


func suite_name() -> String:
	return "caos_facanes"


func test_styles_fit_the_shader() -> void:
	assert_true(MATERIALS.STYLES.size() <= SHADER_ROWS, "Massa estils per a les taules del shader")
	assert_contains(MATERIALS.SHADER.code, "STYLES = %d" % SHADER_ROWS, "La mida de la taula ha canviat")
	for id: StringName in MATERIALS.STYLES:
		var s: Dictionary = MATERIALS.STYLES[id]
		for field: String in ["opening", "joinery", "life", "wall"]:
			assert_eq((s[field] as Array).size(), 4, "%s.%s ha de tenir quatre valors" % [id, field])
		var o: Array = s["opening"]
		assert_true(float(o[1]) < float(s["cell"]), "%s: la finestra no hi cap d'amplada" % id)
		assert_true(float(o[2]) + float(o[3]) < float(o[0]) or float(o[2]) == 0.0, "%s: la finestra no hi cap d'alçada" % id)


func test_every_ensanche_building_has_a_look() -> void:
	for spec: Dictionary in BLOCKS.BLOCKS:
		if spec.get("estat", &"habitat") == &"esquelet":
			continue
		var id := String(spec["n"])
		assert_true(LOOKS.LOOKS.has(id), "%s no té aspecte" % id)
		var look: Dictionary = LOOKS.LOOKS.get(id, {})
		assert_true(MATERIALS.STYLES.has(look.get("style")), "%s té un estil desconegut" % id)
	for id: String in LOOKS.LOOKS:
		var found := BLOCKS.BLOCKS.any(func(spec: Dictionary) -> bool: return spec["n"] == id)
		assert_true(found, "L'aspecte %s no és de cap edifici" % id)


func test_signs_are_in_the_atlas() -> void:
	for id: String in LOOKS.LOOKS:
		var shops: Variant = LOOKS.LOOKS[id].get("shops", [])
		var rows: Array = (shops as Dictionary).values() if shops is Dictionary else [shops]
		for row: Array in rows:
			for text: String in row:
				if text.is_empty() or text == "portal":
					continue
				assert_true(SIGNS.rect_of(text).size.x > 0.0, "El rètol «%s» no és a l'atles" % text)
	var atlas := load(MATERIALS.TEX + "signs.png") as Texture2D
	assert_eq(atlas.get_width(), int(SIGNS.SIZE), "L'atles de rètols ha canviat de mida")


func test_other_districts_are_still_grey() -> void:
	for id: String in GREY_DISTRICTS:
		var path := "res://scripts/%s_blocks.gd" % id
		var consts: Dictionary = (load(path) as Script).get_script_constant_map()
		assert_false(consts.has("DETAIL"), "%s encara no toca acabar-lo" % id)
		assert_false((consts["SKYLINE_CFG"] as Dictionary).get("acabat", false), "%s té el fons acabat" % id)


## Cada edifici: malles que es poden fusionar, materials del conjunt i cap obra nova
## a l'alçada de la gent tret de les torres d'escala.
func test_finished_buildings_are_light_and_solid() -> void:
	var world := Node3D.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(world)
	track(world)
	var builder = BUILDER.new(world)
	var kit = DETAIL.new(builder, LOOKS.LOOKS)
	var known: Array = MATERIALS.pieces().values()
	for spec: Dictionary in BLOCKS.BLOCKS:
		var node: Node3D = kit.build(world, spec)
		var total := 0
		for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
			var arrays := mi.mesh.surface_get_arrays(0)
			var tris := (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
			total += tris
			assert_true(tris <= StaticBatcher.HEAVY_MESH_TRIS, "%s/%s no es fusionaria" % [spec["n"], mi.name])
			assert_true(mi.material_override in known, "%s/%s té un material solt" % [spec["n"], mi.name])
		assert_true(total > 0 and total <= MAX_BUILDING_TRIS, "%s fa %d triangles" % [spec["n"], total])
		if not spec.get("fons", false):
			assert_true(node.find_children("Colisio*", "", true, false).size() > 0, "%s no té col·lisió" % spec["n"])


func test_rich_and_poor_do_not_look_alike() -> void:
	for id: String in LOOKS.LOOKS:
		var life: Array = MATERIALS.STYLES[LOOKS.LOOKS[id]["style"]]["life"]
		if id.begins_with("Colonia"):
			assert_eq(float(life[3]), 0.0, "A La Colonia no hi ha vidres trencats")
		elif id.begins_with("Popular"):
			assert_gt(float(life[3]), 0.05, "%s hauria de tenir vidres trencats" % id)


func test_every_pavement_has_its_own_level() -> void:
	var seen := {}
	for kind: StringName in STREET.Y:
		var y: float = STREET.Y[kind]
		assert_false(seen.has(y), "%s comparteix cota amb %s" % [kind, seen.get(y)])
		assert_true(y > 0.0 and y < PUDDLE_Y, "%s queda per sobre dels bassals" % kind)
		seen[y] = kind
	assert_true(STREET.RAIL_TOP > float(STREET.Y[&"llambordins"]), "Els carrils han de sortir dels llambordins")


func test_trees_stay_out_of_arrivals() -> void:
	var def = load("res://scripts/locations/location_registry.gd").by_id("caos_ensanche")
	for tree: Array in STREET.PALMS + STREET.ORANGE_TREES:
		for key in def.arrivals:
			var p: Vector3 = def.arrivals[key]["position"]
			assert_gt(Vector2(p.x - tree[0], p.z - tree[1]).length(), 2.0, "Un arbre tapa l'arribada %s" % key)

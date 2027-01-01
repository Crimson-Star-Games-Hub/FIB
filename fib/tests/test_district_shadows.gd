extends McpTestSuite
## Proves de les **ombres conjuntes** (`DistrictShadows`) dels districtes acabats de
## Ciudad Caos: menys crides de dibuix sense perdre cap ombra.

const PROXY := preload("res://scripts/district_shadows.gd")
const JOINED := ["caos_arrabal", "caos_ensanche", "caos_casco", "caos_estacion"]


func suite_name() -> String:
	return "district_shadows"


func _root() -> Node3D:
	var root := Node3D.new()
	Engine.get_main_loop().root.add_child(root)
	track(root)
	return root


func _box(root: Node3D, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = BoxMesh.new()
	mi.material_override = mat
	mi.position = pos
	root.add_child(mi)
	return mi


func _build(root: Node3D) -> Array[Node]:
	var roots: Array[Node] = [root]
	PROXY.build(root, roots)
	var holder := root.get_node_or_null(PROXY.NODE_NAME)
	return holder.get_children() if holder != null else ([] as Array[Node])


func test_shadows_of_many_materials_become_one_mesh() -> void:
	var root := _root()
	var a := _box(root, Vector3(4, 1, 4), StandardMaterial3D.new())
	var b := _box(root, Vector3(9, 3, 9), StandardMaterial3D.new())
	var made := _build(root)
	assert_eq(made.size(), 1, "Dues peces de la mateixa cel·la han de fer una sola ombra")
	var out := made[0] as MeshInstance3D
	assert_eq(out.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY, "La malla d'ombra no s'ha de veure")
	assert_eq(out.mesh.get_faces().size() / 3, 24, "Hi han de ser tots els triangles")
	assert_true(out.mesh.get_aabb().is_equal_approx(AABB(Vector3(3.5, 0.5, 3.5), Vector3(6, 3, 6))), "L'ombra s'ha mogut de lloc")
	for piece: MeshInstance3D in [a, b]:
		assert_eq(piece.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "La peça no pot fer l'ombra dues vegades")
		assert_true(piece.visible, "La peça s'ha de continuar veient")


## El que retalla, es mou o ja no feia ombra es queda com estava.
func test_cutouts_and_scripts_keep_their_own_shadow() -> void:
	var root := _root()
	var cut := StandardMaterial3D.new()
	cut.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	var leaves := _box(root, Vector3.ZERO, cut)
	var scripted := _box(root, Vector3.ZERO, StandardMaterial3D.new())
	scripted.set_script(_mesh_script())
	var silent := _box(root, Vector3.ZERO, StandardMaterial3D.new())
	silent.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	assert_eq(_build(root).size(), 0, "Cap d'aquestes peces no s'ha d'ajuntar")
	for piece: MeshInstance3D in [leaves, scripted]:
		assert_eq(piece.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_ON, "La peça ha perdut l'ombra")


func _mesh_script() -> GDScript:
	var script := GDScript.new()
	script.source_code = "extends MeshInstance3D\n"
	script.reload()
	return script


func test_shaders_are_sorted_by_what_they_do() -> void:
	var expected := {
		"hero_pbr": PROXY.Kind.ONE_SIDED,
		"caos_facade": PROXY.Kind.ONE_SIDED,
		"caos_facade_ferida": PROXY.Kind.SKIP,
		"foliage": PROXY.Kind.SKIP,
	}
	for id: String in expected:
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/%s.gdshader" % id)
		assert_eq(PROXY.kind_of(mat), expected[id], "Shader mal classificat: %s" % id)


func test_finished_districts_join_their_shadows() -> void:
	for id: String in JOINED:
		var source := FileAccess.get_file_as_string("res://scripts/%s_world.gd" % id)
		assert_contains(source, "_munta_districte(\"%s\"" % id, "%s s'ha de muntar com els altres" % id)
	var base := FileAccess.get_file_as_string("res://scripts/district_world.gd")
	var baked := base.find("StaticBatcher.bake_deferred(self)")
	assert_true(baked >= 0 and base.find("DistrictShadows.build_deferred(self") > baked, "S'han d'ajuntar les ombres després de fusionar")


func test_fire_shadows_stop_far_away() -> void:
	var light := OmniLight3D.new()
	track(light)
	PROXY.limit_light(light)
	assert_true(light.distance_fade_enabled, "El llum no té límit de distància")
	assert_true(light.distance_fade_shadow < light.distance_fade_begin, "L'ombra s'ha d'apagar abans que el llum")


## El focus de l'andana refeia l'ombra de tota l'estació des de qualsevol lloc.
func test_exterior_focal_shadows_have_a_reach() -> void:
	for id in ["caos_arrabal", "caos_casco", "caos_ensanche", "caos_estacion"]:
		for spec: Dictionary in preload("res://scripts/locations/location_registry.gd").by_id(id).focal_lights:
			if bool(spec.get("shadow", false)):
				assert_true(float(spec.get("shadow_reach", INF)) < 40.0, "%s: el focus %s fa ombra sempre" % [id, spec["name"]])
	var spot := SpotLight3D.new()
	track(spot)
	PROXY.limit_light(spot, 26.0)
	assert_eq(spot.distance_fade_shadow, 26.0, "L'abast de l'ombra es pot triar")


## Al districte, `StaticBatcher` no ha de fer també l'ombra peça per peça.
func test_joined_worlds_skip_the_piece_by_piece_shadow() -> void:
	var root := _root()
	var group := Node3D.new()
	root.add_child(group)
	assert_false(PROXY.covers(group), "Un món normal fa servir ShadowProxy")
	root.set_meta(PROXY.JOIN_META, true)
	assert_true(PROXY.covers(group), "Els grups d'un districte ja tenen l'ombra ajuntada")

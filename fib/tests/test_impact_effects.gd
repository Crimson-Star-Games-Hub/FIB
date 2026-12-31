@tool
extends McpTestSuite
## Impactes per superfície, sang i fum: què reacciona i com, i que no s'acumuli res.


func suite_name() -> String:
	return "impact_effects"


func test_material_names_give_the_right_surface() -> void:
	var expected := {
		"MAT_BrickRaw": &"brick", "MAT_ConcreteRaw": &"stone", "MAT_HospitalPaint": &"plaster",
		"MAT_TownWallCream": &"plaster", "MAT_FnOak": &"wood", "MAT_WoodWarm": &"wood", "MAT_ManBurl": &"wood",
		"MAT_CarPaintRed": &"metal", "MAT_FnEnamelBlue": &"metal", "MAT_Rust": &"metal",
		"MAT_GlassWindow": &"glass", "ground_blend.gdshader": &"dirt", "MAT_RanchSoil": &"dirt",
		"MAT_FnVelvetRed": &"cloth", "CH_Skin_m_0": &"flesh", "": &"stone",
	}
	for label in expected:
		assert_eq(ImpactSurface.from_name(label), expected[label], "'%s'" % label)


func test_every_surface_has_reaction_sound_and_mark() -> void:
	for entry in ImpactSurface.NAMES:
		assert_true(ImpactSurface.REACTIONS.has(entry[1]), "Falta la reacció de '%s'" % entry[1])
	for surface in ImpactSurface.REACTIONS:
		assert_true(AudioDirector.COMBAT_PATHS.has(String(ImpactSurface.sound(surface))), "So de '%s'" % surface)
		assert_true(ResourceLoader.exists(AudioDirector.COMBAT_PATHS[String(ImpactSurface.sound(surface))]),
			"El fitxer de so de '%s' existeix" % surface)
		var mark: String = ImpactSurface.REACTIONS[surface]["mark"]
		if not mark.is_empty():
			assert_true(ImpactEffects.MARKS.has(mark), "'%s' es carrega en entrar" % mark)
			assert_true(DecalLibrary.texture(mark) != null, "Falta la textura '%s'" % mark)
			assert_true(DecalLibrary.texture(mark + "_n") != null, "Falta el relleu '%s'" % mark)


func test_floor_metadata_is_used_when_the_material_is_unknown() -> void:
	var body := StaticBody3D.new()
	assert_eq(ImpactSurface.of_collider(body), ImpactSurface.DEFAULT)
	body.set_meta("surface", "wood")
	assert_eq(ImpactSurface.of_collider(body), &"wood")
	body.free()


func test_only_gunpowder_makes_smoke() -> void:
	assert_eq(ShotModel.smoke(null), 0.0, "Els punys no fan fum")
	assert_eq(ShotModel.smoke(ItemDB.by_id(&"taser_x26")), 0.0, "El tàser tampoc")
	assert_gt(ShotModel.smoke(ItemDB.by_id(&"glock_17")), 0.0)
	assert_gt(ShotModel.smoke(ItemDB.by_id(&"remington_870")), ShotModel.smoke(ItemDB.by_id(&"glock_17")),
		"Una escopeta en fa més que una pistola")


func test_one_emitter_per_kind_and_idle_when_nothing_happens() -> void:
	var fx := ImpactEffects.new()
	var emitters := fx.find_children("*", "GPUParticles3D", true, false)
	assert_eq(emitters.size(), ImpactEffects.EMITTERS.size())
	for emitter in emitters:
		assert_false((emitter as GPUParticles3D).emitting, "En repòs no emet res")
		assert_false((emitter as GPUParticles3D).local_coords, "Les partícules es queden on han sortit")
	fx.free()


func test_marks_are_limited() -> void:
	var fx := ImpactEffects.new()
	_root().add_child(fx)
	for i in range(ImpactEffects.MAX_MARKS + 12):
		fx._mark("impact_stone", Vector3(i, 0, 0), Vector3.UP, 0.1, Color.WHITE, null, 0.0, true)
	assert_true(fx.mark_count() <= ImpactEffects.MAX_MARKS, "Hi ha %d marques" % fx.mark_count())
	fx.queue_free()


## El forat ha de mirar cap enfora i girar amb la porta que l'ha rebut.
func test_mark_sticks_to_what_was_hit() -> void:
	var fx := ImpactEffects.new()
	var door := StaticBody3D.new()
	_root().add_child(fx)
	_root().add_child(door)
	for normal in [Vector3.UP, Vector3.DOWN, Vector3.RIGHT, Vector3.BACK, Vector3(0.6, 0.8, 0.0)]:
		fx._mark("impact_wood", Vector3.ONE, normal, 0.1, Color.WHITE, door, 0.7, true)
		var decal := door.get_child(door.get_child_count() - 1) as Decal
		assert_true(decal != null, "La marca penja de la porta")
		assert_gt(decal.global_basis.y.normalized().dot(normal), 0.999, "Mira cap a %s" % normal)
		assert_gt(decal.global_basis.determinant(), 0.0, "No surt en mirall")
	door.free()
	assert_eq(fx._marks.filter(func(m: Variant) -> bool: return is_instance_valid(m)).size(), 0,
		"Si la porta desapareix, la marca també")
	fx._mark("impact_wood", Vector3.ONE, Vector3.UP, 0.1, Color.WHITE, null, 0.0, true)
	assert_eq(fx.mark_count(), 1, "I no deixa rastre a la llista")
	fx.queue_free()


func test_shotgun_raises_dust_only_for_some_pellets() -> void:
	var fx := ImpactEffects.new()
	var bursts := 0
	for i in range(8):
		if fx._take_burst():
			bursts += 1
	assert_eq(bursts, ImpactEffects.MAX_BURSTS)
	fx.free()


func test_visible_mesh_gives_the_material_of_each_surface() -> void:
	var mesh := ArrayMesh.new()
	for i in range(2):
		var plane := PlaneMesh.new()
		plane.size = Vector2.ONE
		plane.center_offset = Vector3(i * 2.0, 0, 0)
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, plane.get_mesh_arrays())
		var material := StandardMaterial3D.new()
		material.resource_name = ["MAT_BrickRaw", "MAT_FnOak"][i]
		mesh.surface_set_material(i, material)
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	_root().add_child(instance)
	instance.global_position = Vector3(5, 1, 0)
	var visible := VisibleMeshes.new()
	assert_true(visible.hit(instance, Vector3(5, 2, 0.1), Vector3(5, 0, 0.1)).is_empty(), "Encara no està a punt")
	VisibleMeshes.store_triangles(mesh, mesh.generate_triangle_mesh())
	for i in range(2):
		var x := 5.0 + i * 2.0
		var hit := visible.hit(instance, Vector3(x, 2, 0.1), Vector3(x, 0, 0.1))
		assert_true(not hit.is_empty(), "Hi ha de tocar")
		assert_true(absf((hit["position"] as Vector3).y - 1.0) < 0.001)
		assert_eq(ImpactSurface.of_material(hit["material"]), [&"brick", &"wood"][i])
	instance.free()
	VisibleMeshes.clear_cache()


## Dues instàncies (ImpactEffects i SpentCasings) comparteixen cua i triangles:
## generar la mateixa malla dos cops feia petar el motor.
func test_visible_meshes_share_queue_and_triangles() -> void:
	VisibleMeshes.clear_cache()
	var mesh := ArrayMesh.new()
	var plane := PlaneMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, plane.get_mesh_arrays())
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	_root().add_child(instance)
	var first := VisibleMeshes.new()
	var second := VisibleMeshes.new()
	var list: Array[MeshInstance3D] = [instance]
	first.prepare(list)
	second.prepare(list)
	assert_eq(VisibleMeshes._queue.size(), 1, "La mateixa malla només s'encola un cop")
	assert_true(VisibleMeshes._queue.has(mesh))
	VisibleMeshes.store_triangles(mesh, mesh.generate_triangle_mesh())
	assert_true(first.is_ready(mesh) and second.is_ready(mesh), "Tothom veu els mateixos triangles")
	assert_true(not first.hit(instance, Vector3(0, 2, 0), Vector3(0, 0, 0)).is_empty())
	VisibleMeshes.clear_cache()
	assert_false(first.is_ready(mesh), "En buidar la memòria compartida ja no hi és")
	instance.free()


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root

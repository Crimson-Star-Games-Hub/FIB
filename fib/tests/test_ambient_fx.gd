@tool
extends McpTestSuite
## Animació ambiental automàtica: focs amb flama i partícules (sense la flama
## bakejada al costat) i banderes on l'emblema es mou amb la tela.


func suite_name() -> String:
	return "ambient_fx"


func _spawn(parent: Node3D, asset: String) -> Node3D:
	if asset.begins_with("RV_"):
		return ReservaAssets.spawn(parent, asset, Vector3.ZERO)
	if asset == "PB_Campfire":
		return MansionAssets.spawn_platja(parent, "campfire", Vector3.ZERO)
	return CityKit.spawn(parent, asset, Vector3.ZERO, 0.0, false)


## Tots els focs del joc que abans portaven la flama modelada a sobre: la flama
## animada n'agafa el relleu i la malla estàtica no hi pot quedar barrejada.
func test_fires_have_one_animated_flame_and_no_baked_one() -> void:
	for asset: String in ["HOR_HogueraBidon", "HOR_CocinaAsador", "PB_Campfire", "RV_BarrelFire"]:
		var parent := Node3D.new()
		Engine.get_main_loop().root.add_child(parent)
		track(parent)
		var node := _spawn(parent, asset)
		assert_true(node != null, "%s no s'ha pogut crear" % asset)
		if node == null:
			continue
		assert_true(node.find_child("Flama", true, false) != null, "%s no té flama animada" % asset)
		assert_true(node.find_child("LlumFlama", true, false) != null, "%s no té llum de flama" % asset)
		assert_true(node.find_child("Brases", true, false) != null, "%s no té brases" % asset)
		var baked := 0
		for raw in node.find_children("*", "MeshInstance3D", true, false):
			var mi := raw as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			for i in mi.mesh.get_surface_count():
				var mat := mi.get_active_material(i)
				if mat == null:
					continue
				var mat_name := String(mat.resource_name)
				if "Flame" in mat_name or "LampFire" in mat_name:
					baked += 1
		assert_eq(baked, 0, "%s encara dibuixa la flama estàtica a més de l'animada" % asset)


## La bandera negra de la Horda porta el cap de toro pintat en `MAT_KcHordeRed`:
## ha de viatjar dins del mateix drap que el fons i amb el mateix vent.
func test_horde_flag_bull_mark_waves_with_the_black_flag() -> void:
	var parent := Node3D.new()
	Engine.get_main_loop().root.add_child(parent)
	track(parent)
	var node := CityKit.spawn(parent, "HOR_BanderaCapote", Vector3.ZERO, 0.0, false)
	assert_true(node != null, "No s'ha pogut crear HOR_BanderaCapote")
	if node == null:
		return
	var mark_mode := -1
	var mark_strength := 0.0
	var cloth_strength := 0.0
	var static_mark := false
	for raw in node.find_children("*", "MeshInstance3D", true, false):
		var mi := raw as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(i) as ShaderMaterial
			if mat == null:
				continue
			var mat_name := String(mat.resource_name)
			var strength := float(mat.get_shader_parameter("sway_strength") if mat.get_shader_parameter("sway_strength") != null else 0.0)
			if mat_name == "MAT_KcHordeRed":
				if strength <= 0.0:
					static_mark = true
				else:
					mark_mode = int(mat.get_shader_parameter("sway_mode"))
					mark_strength = strength
			elif mat_name == "MAT_KcClothBlack" and strength > 0.0:
				cloth_strength = strength
	assert_false(static_mark, "El cap de toro de la bandera ha quedat estàtic")
	assert_gt(mark_strength, 0.0, "El cap de toro de la bandera no oneja")
	assert_eq(mark_mode, 4, "El cap de toro ha d'onejar penjat del pal com el fons negre")
	assert_true(absf(mark_strength - cloth_strength) < 0.001, "El cap de toro i el fons negre han de moure's junts")

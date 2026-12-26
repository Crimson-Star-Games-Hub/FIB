@tool
extends McpTestSuite
## Proves de regressió de la regla de col·locació d'assets: res no s'encavalca
## dins d'un altre asset, les portes/obertures queden transitables i els
## elements de paret mai no es pengen sobre finestres, pilastres o portes.


func suite_name() -> String:
	return "asset_placement"


func _read(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func test_placement_rule_is_documented() -> void:
	var agents := _read("res://../AGENTS.md")
	if agents.is_empty():
		agents = _read("..\\AGENTS.md")
	assert_contains(agents, "## Col·locació d'assets (obligatori)",
		"AGENTS.md ha de tenir la secció de col·locació d'assets")
	assert_contains(agents, "Mai no se superposen assets dins d'altres assets",
		"La norma ha de prohibir explícitament els assets dins d'altres assets")
	assert_contains(agents, "Les portes i obertures sempre han de ser transitables",
		"La norma ha d'exigir portes transitables")
	assert_contains(agents, "Res no es penja de les finestres",
		"La norma ha de prohibir penjar elements a les finestres")
	var mechanics := _read("res://documentation/FIB/Mecàniques del joc.md")
	assert_contains(mechanics, "## Col·locació d'assets i pas lliure",
		"Mecàniques del joc ha de recollir la norma de col·locació")
	assert_true(ResourceLoader.exists("res://tests/audit_overlaps_all.gd"),
		"Ha d'existir l'auditoria d'encavalcaments i portes")


func test_kit_loaders_mark_props_for_audits() -> void:
	for path in [
		"res://scripts/mansion_assets.gd", "res://scripts/raso_assets.gd",
		"res://scripts/brutalist_assets.gd", "res://scripts/factory_assets.gd",
		"res://scripts/catacumbes_assets.gd", "res://scripts/hero_extra_assets.gd",
	]:
		assert_contains(_read(path), "set_meta(&\"fib_asset\", true)",
			"%s ha de marcar els props amb fib_asset per a l'auditoria" % path)


func test_hospital_assets_are_not_inside_pillars_or_windows() -> void:
	var shell := _read("res://scripts/hospital_shell.gd")
	assert_contains(shell, "wall_clock(Vector3(-7.76, 3.2, -10.0)",
		"El rellotge ha d'anar a un tram de paret lliure, no dins la pilastra del passadís")
	assert_false(shell.contains("wall_clock(Vector3(-7.76, 3.2, 0)"),
		"El rellotge no pot tornar dins la pilastra de z=0")
	assert_contains(shell, "wall_first_aid(Vector3(7.76, 1.7, 16.0)",
		"La farmaciola no pot quedar dins la pilastra de z=18")
	var props := _read("res://scripts/hospital_props.gd")
	assert_contains(props, "wall_tv(Vector3(13.2, 2.75, 27.78))",
		"El televisor s'ha de muntar a la paret lliure entre la finestra i el rètol")
	assert_false(props.contains("wall_tv(Vector3(11.45, 2.75"),
		"El televisor no pot quedar penjat sobre la finestra de la paret sud")
	assert_contains(props, "_hero(\"bench\", Vector3(-7.46, 0.0, 15.0)",
		"El banc s'ha de separar de l'obertura del passadís")
	assert_false(props.contains("_hero(\"bench\", Vector3(-7.46, 0.0, -4.0)"),
		"El banc no pot tapar l'obertura de la paret oest")
	assert_contains(props, "Vector3(31.74, 2.8, -8.0)",
		"El visualitzador de raigs X ha de quedar entre la finestra i el rètol")
	var world := _read("res://scripts/game_world.gd")
	assert_contains(world, "add_wall_label(\"RECEPCIÓN\", Vector3(10.1, 3.6, 14.21), 0.0, 42)",
		"El rètol RECEPCIÓN s'ha d'ajustar per no tocar la paret perpendicular")
	assert_contains(world, "add_wall_label(\"LÁVESE LAS MANOS\", Vector3(-7.71, 2.3, -9.0)",
		"El rètol LÁVESE LAS MANOS no pot trepitjar la pilastra")


func test_light_and_sign_rule_is_documented_and_audited() -> void:
	var agents := _read("res://../AGENTS.md")
	if agents.is_empty():
		agents = _read("..\\AGENTS.md")
	assert_contains(agents, "Llums i rètols",
		"AGENTS.md ha de tenir la regla de llums i rètols separats")
	assert_contains(agents, "audit_light_signs_all.gd",
		"La regla ha de citar l'auditoria de llums i rètols")
	var mechanics := _read("res://documentation/FIB/Mecàniques del joc.md")
	assert_contains(mechanics, "Llums i rètols no es poden tocar",
		"Mecàniques del joc ha de recollir la regla de llums i rètols")
	assert_true(ResourceLoader.exists("res://tests/audit_light_signs_all.gd"),
		"Ha d'existir l'auditoria de llums contra rètols")
	var audit := _read("res://tests/audit_light_signs_all.gd")
	assert_contains(audit, "LLUM-DINS-RETOL",
		"L'auditoria ha de denunciar les llums dins d'un rètol")
	assert_contains(audit, "_collect_light_fixture_groups",
		"L'auditoria ha de reconèixer les peces d'enllumenat amb Light3D")


func test_motel_casa_and_mansion_fixes() -> void:
	var motel_room := _read("res://scripts/motel_room_props.gd")
	assert_contains(motel_room, "1.95 if upper else 2.2",
		"Les finestres altes del Motel s'han de pujar per no tocar el radiador")
	assert_contains(motel_room, "Vector3(x0 + 0.85, base_y, z_in",
		"El cavallet de maletes ha d'anar a l'altre racó, separat de l'escriptori")
	var motel_upper := _read("res://scripts/motel_upper_floor.gd")
	assert_contains(motel_upper, "UPPER_FLOOR_Y + 1.95",
		"Les finestres altes de la façana oest del Motel també s'han d'alinear a 6,35 m")
	var motel_props := _read("res://scripts/motel_props.gd")
	assert_false(motel_props.contains("_hero(\"ceiling_lamp\", Vector3(11.5, FLOOR_H - 0.02, 8.5)"),
		"No s'ha de duplicar el llum de sostre de l'habitació d'en Jonatan")
	var casa := _read("res://scripts/casa_raso_props.gd")
	assert_contains(casa, "WALL_N + 0.45",
		"La filera de cuina s'ha de separar de la pilastra de la cantonada")
	assert_contains(casa, "var fridge_z := -5.30",
		"La nevera no pot tocar la pilastra de la cantonada")
	var prop_dresser := _read("res://scripts/prop_dresser.gd")
	assert_false(prop_dresser.contains("_hero(\"safe\""),
		"La caixa forta no s'ha d'instanciar dues vegades")
	var art_deco := _read("res://scripts/art_deco_builder.gd")
	assert_contains(art_deco, "_build_banquet_table(Vector3(-21.0, 0.0, 17.0), 12.0)",
		"Les dues taules de banquet s'han de separar i no compartir mòduls")


func test_town_hall_facade_clock_is_not_split_by_a_rib() -> void:
	var builder := _read("res://assets/models/raso_brutalist_source/build_raso_assets.py")
	assert_contains(builder, "box((0.34, 0.85, 6.4), (x, fy - 0.42, 10.0)",
		"El brise-soleil central de l'Ajuntament s'ha d'aturar sota el rellotge perquè no el travessi")
	assert_contains(builder, "mat_name=\"MAT_SignWhite\"",
		"El rellotge de la façana de l'Ajuntament ha de conservar l'esfera blanca")
	var glb := load("res://assets/models/raso_brutalist/RB_TownHall.glb") as PackedScene
	assert_true(glb != null, "Ha de carregar RB_TownHall.glb")
	if glb == null:
		return
	var inst := glb.instantiate()
	var found_face := false
	for node in _all_nodes(inst):
		if node is MeshInstance3D and node.mesh != null:
			var mesh := (node as MeshInstance3D).mesh
			for s in range(mesh.get_surface_count()):
				var mat := mesh.surface_get_material(s)
				if mat != null and String(mat.resource_name) == "MAT_SignWhite":
					found_face = true
	inst.free()
	assert_true(found_face, "El GLB de l'Ajuntament ha de tenir l'esfera del rellotge a la façana")


func _all_nodes(node: Node) -> Array:
	var out: Array = [node]
	for c in node.get_children():
		out.append_array(_all_nodes(c))
	return out


func test_factories_and_other_zones_avoid_overlaps() -> void:
	var conserves := _read("res://scripts/factory_theme_conserves.gd")
	assert_contains(conserves, "for i in range(5):",
		"La línia d'enllaunat ha d'acabar abans dels dipòsits de salmorra")
	assert_true(conserves.contains("Vector3(11.35, 0.0, z + 0.5)"),
		"Els dipòsits de salmorra han de conservar les taques de terra")
	assert_contains(conserves, "var zs := [1.7, 4.75, 7.95]",
		"Els dipòsits de salmorra s'han de separar entre ells i de la paret")
	var hierros := _read("res://scripts/factory_theme_hierros.gd")
	assert_contains(hierros, "Vector3(-8.0, 0.0, 8.85)",
		"Les prestatgeries de barres s'han de separar de la paret sud")
	var textiles := _read("res://scripts/factory_theme_textiles.gd")
	assert_contains(textiles, "Vector3(-14.41, 0.0, float(z))",
		"Les prestatgeries de bobines han d'anar encastades al sòcol oest")
	assert_contains(textiles, "Vector3(11.6, 0.0, 8.0)",
		"El teler ensorrat s'ha de situar fora de les bigues i la runa")
	var church := _read("res://scripts/church_props.gd")
	assert_contains(church, "Vector3(-10.7, 0.0, 14.7)",
		"Les piles de runa de l'església no poden tocar les parets exteriors")
	var catacumbes := _read("res://scripts/catacumbes_props.gd")
	assert_contains(catacumbes, "Vector3(10.4, 0.0, 10.5)",
		"El munt d'ossos no pot quedar dins la runa del nínxol trencat")
	assert_contains(catacumbes, "Vector3(-4.0, 0.0, 5.4)",
		"L'urna no pot quedar dins la runa de la cripta")
	var raso := _read("res://scripts/raso_world.gd")
	assert_contains(raso, "_rubble_pile(Vector3(3.3, 0.0, 7.4), 1.2, 8, house)",
		"La runa de les cases esfondrades ha d'anar a la façana, no dins la casa")
	assert_contains(raso, "var chimney_x := 17.2",
		"Les xemeneies de les fàbriques han de quedar fora del volum de la nau")
	assert_contains(raso, "Vector3(45.0, 0.0, 22.0)",
		"La piscina del Motel s'ha d'allunyar de la façana del bloc")

extends McpTestSuite
## Proves de la Fase D de qualitat d'assets (vida ambiental):
## partícules, vent per vèrtex/codi, llums que parpelleguen, calaixeres
## animades, àudio posicional i nodes `AmbientLife` a totes les escenes.

const AMBIENT_LIFE_PATH := "res://scripts/ambient_life.gd"
const SHADER_PATH := "res://shaders/hero_pbr_body.gdshaderinc"
const SCENES := {
	"res://scenes/main.tscn": "mansion",
	"res://scenes/game.tscn": "hospital",
	"res://scenes/raso.tscn": "raso",
	"res://scenes/platja_naufragi.tscn": "platja",
	"res://scenes/camp_vandals.tscn": "camp_vandals",
	"res://scenes/esglesia.tscn": "esglesia",
	"res://scenes/ajuntament.tscn": "ajuntament",
	"res://scenes/motel.tscn": "motel",
	"res://scenes/casa_raso.tscn": "casa_raso",
	"res://scenes/catacumbes.tscn": "catacumbes",
	"res://scenes/clavegueram.tscn": "clavegueram",
	"res://scenes/bunker.tscn": "bunker",
	"res://scenes/fabrica_conserves.tscn": "fabrica_conserves",
	"res://scenes/fabrica_hierros.tscn": "fabrica_hierros",
	"res://scenes/fabrica_textiles.tscn": "fabrica_textiles",
	"res://scenes/caos_casco.tscn": "caos_casco",
	"res://scenes/caos_caridad.tscn": "caos_caridad",
	"res://scenes/caos_coso.tscn": "caos_coso",
	"res://scenes/caos_ensanche.tscn": "caos_ensanche",
	"res://scenes/granada.tscn": "granada",
	"res://scenes/granada_vega.tscn": "granada_vega",
	"res://scenes/granada_sacromonte.tscn": "granada_sacromonte",
	"res://scenes/zaragoza.tscn": "zaragoza",
	"res://scenes/zaragoza_aljaferia.tscn": "zaragoza_aljaferia",
	"res://scenes/zaragoza_asamblea.tscn": "zaragoza_asamblea",
	"res://scenes/puerto_hundido.tscn": "puerto_hundido",
	"res://scenes/puerto_hundido_cauce.tscn": "puerto_hundido_cauce",
	"res://scenes/puerto_hundido_dique.tscn": "puerto_hundido_dique",
	"res://scenes/puerto_hundido_llotja.tscn": "puerto_hundido_llotja",
	"res://scenes/m_zero.tscn": "m_zero",
	"res://scenes/m_zero_monumental.tscn": "m_zero_monumental",
	"res://scenes/m_zero_metro.tscn": "m_zero_metro",
	"res://scenes/barcelona.tscn": "barcelona",
	"res://scenes/barcelona_vella.tscn": "barcelona_vella",
	"res://scenes/barcelona_port.tscn": "barcelona_port",
	"res://scenes/barcelona_montjuic.tscn": "barcelona_montjuic",
	"res://scenes/barcelona_metro.tscn": "barcelona_metro",
	"res://scenes/hospital_universitari.tscn": "hospital_universitari",
	"res://scenes/hospital_universitari_interior.tscn": "hospital_universitari_interior",
	"res://scenes/caos_estacion.tscn": "caos_estacion",
	"res://scenes/caos_almacen.tscn": "caos_almacen",
}


func suite_name() -> String:
	return "asset_phase_d"


func _text(path: String) -> String:
	return FileAccess.get_file_as_string(path)


func _zone_config() -> Dictionary:
	var script = load(AMBIENT_LIFE_PATH)
	if script == null:
		return {}
	return script.get("ZONE_CONFIG")


func test_flicker_pattern_is_deterministic_and_bounded() -> void:
	for i in range(40):
		var t := float(i) * 0.37
		var seed_v := float(i) * 1.91
		var f := FlickerPattern.factor(t, seed_v, 1.0, 0.3, true)
		assert_true(f >= 0.05 and f <= 1.0, "Factor de pampallugues fora de rang: %.3f" % f)
		assert_true(is_equal_approx(f, FlickerPattern.factor(t, seed_v, 1.0, 0.3, true)),
			"El patró de pampallugues ha de ser determinista")
		var gentle := FlickerPattern.factor(t, seed_v, 0.8, 0.3, false)
		assert_true(gentle >= 0.3 and gentle <= 1.0,
			"El mode suau ha de respectar el mínim (%.3f)" % gentle)
	assert_false(is_equal_approx(
		FlickerPattern.factor(2.4, 1.0, 1.0, 0.2, true),
		FlickerPattern.factor(2.4, 9.0, 1.0, 0.2, true)),
		"Dues llavors diferents no han de parpellejar idènticament")
	for path in ["res://scripts/flicker_pattern.gd", "res://scripts/flickering_omni.gd"]:
		assert_true(ResourceLoader.exists(path), "Falta %s" % path)
	var omni_src := _text("res://scripts/flickering_omni.gd")
	assert_contains(omni_src, "FlickerPattern.factor", "FlickeringOmni ha de reutilitzar FlickerPattern")
	assert_contains(omni_src, "lamp_material.emission_energy_multiplier",
		"FlickeringOmni ha de sincronitzar el material emissiu")


func test_positional_audio_registry_and_loops() -> void:
	var keys: Array = [
		&"water", &"drip", &"steam", &"fire", &"insects", &"crickets", &"wind", &"hum", &"machine",
	]
	for k in keys:
		assert_true(AmbienceSoundLibrary.POSITIONAL_LOOPS.has(k), "Falta el bucle posicional '%s'" % k)
		var path := AmbienceSoundLibrary.positional_loop_path(k)
		assert_true(path.begins_with("res://assets"), "Ruta invàlida per '%s': %s" % [k, path])
		assert_true(ResourceLoader.exists(path), "Falta el fitxer de so '%s': %s" % [k, path])
		var stream := AmbienceSoundLibrary.positional_loop_stream(k)
		assert_true(stream != null, "El bucle '%s' ha de carregar" % k)
		if stream is AudioStreamWAV:
			var wav := stream as AudioStreamWAV
			assert_eq(wav.loop_mode, AudioStreamWAV.LOOP_FORWARD, "'%s' ha de quedar en bucle" % k)
			assert_gt(wav.loop_end, 0, "'%s' ha de tenir loop_end > 0" % k)
	assert_true(AmbienceSoundLibrary.positional_loop_stream(&"no_existeix") == null,
		"Un bucle desconegut ha de retornar null")
	# No s'ha de trencar el flux de passos de cursa existent.
	assert_true(AmbienceSoundLibrary.running_stream() != null, "running_stream ha de continuar funcionant")


func test_ambient_life_nodes_in_all_scenes() -> void:
	assert_true(ResourceLoader.exists(AMBIENT_LIFE_PATH), "Ha d'existir ambient_life.gd")
	var cfg := _zone_config()
	assert_eq(cfg.size(), 43, "ZONE_CONFIG ha de tenir les 43 zones (disset són de les cinc ciutats)")
	for scene in SCENES:
		var text := _text(scene)
		assert_contains(text, '[node name="AmbientLife" type="Node3D" parent="."]',
			"%s ha de tenir el node AmbientLife" % scene)
		assert_contains(text, "res://scripts/ambient_life.gd", "%s ha de carregar ambient_life.gd" % scene)
		assert_contains(text, 'zone = "%s"' % SCENES[scene],
			"%s ha de declarar zone = %s" % [scene, SCENES[scene]])
		assert_true(cfg.has(SCENES[scene]), "ZONE_CONFIG ha de tenir '%s'" % SCENES[scene])
		if bool(cfg.get(SCENES[scene], {}).get("exterior", false)):
			assert_gt((cfg[SCENES[scene]].get("dust_centers", []) as Array).size(), 0,
				"L'exterior '%s' ha de tenir dust_centers" % SCENES[scene])


func test_zone_configs_cover_every_ambient_feature() -> void:
	var cfg := _zone_config()
	# Hospital: pols, gotes del sostre, llums fredes intermitents, calaixera i brunzit.
	var h: Dictionary = cfg["hospital"]
	assert_true(int(h.get("dust", 0)) >= 3 and int(h.get("drips", 0)) >= 2, "Hospital: pols i gotes")
	assert_true(int(h.get("lamps", 0)) >= 2 and String(h.get("lamp_kind", "")) == "cold", "Hospital: llums fredes")
	assert_true(int(h.get("drawers", 0)) >= 1 and bool(h.get("hum_lamps", false)), "Hospital: calaixera i hum")
	# Clavegueram: vapor, gotes, cables, llum vermella d'emergència i aigua.
	var c: Dictionary = cfg["clavegueram"]
	assert_true(int(c.get("steam", 0)) >= 3 and int(c.get("drips", 0)) >= 4, "Clavegueram: vapor i gotes")
	assert_true(int(c.get("cables", 0)) >= 2 and int(c.get("water_loop", 0)) >= 1, "Clavegueram: cables i aigua")
	assert_eq(String(c.get("lamp_kind", "")), "red", "Clavegueram: llum d'emergència vermella")
	# Búnquer: màquina en marxa i cables.
	var b: Dictionary = cfg["bunker"]
	assert_true(int(b.get("machine_loop", 0)) >= 1 and int(b.get("cables", 0)) >= 2, "Búnquer: màquina i cables")
	assert_true(int(b.get("steam", 0)) >= 2, "Búnquer: vapor de refrigeració")
	# Fàbriques: pols, vapor, gotes, llum i màquina.
	for f in ["fabrica_conserves", "fabrica_hierros", "fabrica_textiles"]:
		assert_true(int(cfg[f].get("dust", 0)) >= 3, "%s: pols" % f)
		assert_true(int(cfg[f].get("machine_loop", 0)) >= 1, "%s: màquina" % f)
		assert_true(int(cfg[f].get("lamps", 0)) >= 1, "%s: llums" % f)
	# Coves i catacumbes: gotes i aigua.
	assert_true(int(cfg["catacumbes"].get("drips", 0)) >= 3, "Catacumbes: gotes")
	assert_true(int(cfg["catacumbes"].get("water_loop", 0)) >= 1, "Catacumbes: aigua")
	# Mansió: llar amb brases i so de foc.
	assert_true(bool(cfg["mansion"].get("hearth", false)), "Mansió: llar encesa")
	# Platja: insectes amb centres i so d'insectes/vent.
	var p: Dictionary = cfg["platja"]
	assert_true(int(p.get("insects", 0)) >= 3, "Platja: insectes")
	assert_true((p.get("insect_centers", []) as Array).size() >= int(p.get("insects", 0)),
		"Platja: un centre per a cada focus d'insectes")
	var kinds := []
	for entry in p.get("audio_focus", []):
		kinds.append(String(entry[0]))
	assert_true(kinds.has("insects") and kinds.has("crickets") and kinds.has("wind"),
		"Platja: àudio d'insectes, grills i vent")
	# El Raso: pols i vent.
	var r: Dictionary = cfg["raso"]
	assert_true(int(r.get("dust", 0)) >= 3 and (r.get("audio_focus", []) as Array).size() >= 1, "El Raso: pols i vent")


func test_ambient_life_implements_particles_sway_lights_audio() -> void:
	var src := _text(AMBIENT_LIFE_PATH)
	for needle in ["GPUParticles3D", "draw_pass_1", "process_material", "ParticleProcessMaterial",
			"EMISSION_SHAPE_SPHERE", "EMISSION_SHAPE_BOX", "turbulence_enabled", "scale_curve",
			"color_ramp", "GradientTexture2D", "FILL_RADIAL"]:
		assert_contains(src, needle, "ambient_life.gd ha de fer servir '%s'" % needle)
	for fn in ["func _add_dust(", "func _add_steam(", "func _add_drips(", "func _add_insects(",
			"func _add_embers(", "func _add_flicker_lamp(", "func _add_hanging_cable(",
			"func _place_drawers(", "func _add_audio(", "func _apply_hero_sway(", "func _tick_sway(",
			"func _try_attach_hearth("]:
		assert_contains(src, fn, "Falta %s a ambient_life.gd" % fn)
	assert_contains(src, "positional_loop_stream", "L'àudio ha de sortir del registre únic")
	assert_contains(src, "&\"Ambience\"", "Els reproductors han d'anar al bus d'àudio")
	assert_contains(src, "AudioStreamPlayer3D", "L'àudio ha de ser posicional 3D")
	assert_contains(src, "distance", "Els sons posicionals han de tenir atenuació per distància")
	assert_contains(src, "Dress_cloth_drape", "Les cortines s'han de buscar entre els props vestits")
	assert_contains(src, "Dress_weeds", "Les males herbes s'han de buscar entre els props vestits")


func test_shader_and_tree_support_vertex_sway() -> void:
	var shader := _text(SHADER_PATH)
	assert_contains(shader, "uniform float sway_strength = 0.0;", "El shader ha de tenir sway_strength")
	assert_contains(shader, "uniform int sway_mode = 0;", "El shader ha de tenir sway_mode")
	assert_contains(shader, "vec3 sway_origin = MODEL_MATRIX[3].xyz;", "El vent ha de variar per instància")
	assert_contains(shader, "if (sway_mode == 1)", "Mode 1: cortina penjada (-Y)")
	assert_contains(shader, "else if (sway_mode == 2)", "Mode 2: herba arrelada (+Y)")
	assert_contains(shader, "TIME * sway_speed", "El vent ha de dependre del temps")
	assert_contains(shader, "VERTEX.x += sway_x * sway_strength * weight;", "Desplaçament X per vèrtex")
	assert_contains(shader, "VERTEX.z += sway_z * sway_strength * 0.7 * weight;", "Desplaçament Z per vèrtex")
	var tree_src := _text("res://scripts/tree_asset.gd")
	assert_contains(tree_src, 'node.add_to_group("wind_sway")', "Els arbres s'han de registrar per al vent")
	var al := _text(AMBIENT_LIFE_PATH)
	assert_contains(al, 'get_nodes_in_group("wind_sway")', "AmbientLife ha de moure els arbres registrats")
	assert_contains(al, "n.rotation = Vector3(", "El vent dels arbres ha de ser rotació suau per codi")


func test_drawer_unit_builds_visual_and_tweens_opening() -> void:
	var script = load("res://scripts/drawer_unit.gd")
	assert_true(script != null, "drawer_unit.gd ha de carregar")
	if script == null:
		return
	var tree := Engine.get_main_loop() as SceneTree
	assert_true(tree != null, "Cal un SceneTree per provar DrawerUnit")
	if tree == null:
		return
	var unit = script.new()
	tree.root.add_child(unit)
	track(unit)
	assert_true(unit is DrawerUnit, "El node ha de ser DrawerUnit")
	var meshes: Array = []
	_collect_meshes(unit, meshes)
	assert_gt(meshes.size(), 8, "La calaixera ha de tenir cos, sobre, calaixos, tiradors i caixa interior")
	var drawer: Node3D = unit.drawer_node()
	assert_true(drawer != null, "El calaix superior mòbil ha de existir")
	var prompt := unit.get_node_or_null("Prompt") as Label3D
	assert_true(prompt != null, "La calaixera ha de tenir un prompt Label3D")
	if prompt != null:
		assert_contains(prompt.text, "[E]", "El prompt ha d'indicar la tecla [E]")
		assert_false(prompt.visible, "El prompt ha d'estar amagat fins que el jugador s'hi acosti")
	var rest := drawer.position.z
	unit.set_open(true)
	assert_true(unit.is_open(), "set_open(true) ha d'obrir el calaix")
	assert_true(unit.drawer_target_z() > rest + 0.2, "El calaix ha de lliscar cap endavant (+Z local)")
	if prompt != null:
		assert_contains(prompt.text, "Tancar", "El prompt ha de canviar a Tancar quan és obert")
	unit.set_open(false)
	assert_false(unit.is_open(), "set_open(false) ha de tancar el calaix")
	assert_true(is_equal_approx(unit.drawer_target_z(), rest), "Tancat ha de tornar a la posició de repòs")
	# Col·lisió sòlida del cos.
	var body := unit.get_node_or_null("Collision") as StaticBody3D
	assert_true(body != null, "La calaixera ha de tenir cos de col·lisió")
	if body != null:
		var shape := body.get_child(0) as CollisionShape3D
		assert_true(shape != null and shape.shape is BoxShape3D, "La col·lisió ha de ser una caixa")
		if shape != null and shape.shape is BoxShape3D:
			assert_true(is_equal_approx((shape.shape as BoxShape3D).size.x, unit.body_width),
				"La col·lisió ha de coincidir amb l'amplada del cos")


func _collect_meshes(node: Node, out: Array) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node)
	for c in node.get_children():
		_collect_meshes(c, out)

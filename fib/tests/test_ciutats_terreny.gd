@tool
extends McpTestSuite
## Terreny de les ciutats: desnivells, fons de l'aigua, vores a la vista, esglaons, banderes i camps.

const TABLE := "res://scripts/ciutats/maqueta_%s.gd"
const SaveScript := preload("res://scripts/save_game.gd")
const Perimetre := preload("res://scripts/ciutats/ciutat_perimetre.gd")
const Camps := preload("res://scripts/ciutats/maqueta_camps.gd")
const OUTDOORS := ["barcelona", "barcelona_montjuic", "barcelona_port", "barcelona_vella", "granada", "granada_sacromonte",
	"granada_vega", "m_zero", "m_zero_monumental", "puerto_hundido", "puerto_hundido_cauce", "puerto_hundido_dique",
	"zaragoza", "zaragoza_aljaferia"]
const HILLY := ["barcelona", "barcelona_vella", "m_zero", "m_zero_monumental", "zaragoza"]
const FLOODED := ["puerto_hundido", "puerto_hundido_cauce", "puerto_hundido_dique"]
## Pendent màxim dels turons abans de les esplanades de les cases.
const MAX_SLOPE := 0.35


func suite_name() -> String:
	return "ciutats_terreny"


func _relleu(id: String) -> CiutatRelleu:
	return CiutatRelleu.de(load(TABLE % id))


func test_every_outdoor_place_shows_its_edge() -> void:
	for id: String in OUTDOORS:
		var edge: Dictionary = (load(TABLE % id) as Script).get_script_constant_map().get("PERIMETRE", {})
		assert_gt(edge.size(), 0, "%s no diu què tanca el lloc" % id)
		for side: String in edge:
			assert_contains(Perimetre.SIDES, side, id)


## La porta de la Ciutat Vella és a x 49,6, a 7,4 m de la vora est: com que el buit automàtic
## de `ciutat_perimetre.gd` només s'obre a menys de 6 m, el llevant va en trams perquè la
## carena no tapi el pas sense tall.
func test_the_barcelona_vella_gate_is_open_in_the_ridge() -> void:
	var table := (load(TABLE % "barcelona") as Script).get_script_constant_map()
	var exit_row: Array = table["SORTIDES"].filter(func(r: Array) -> bool: return r[0] == "barcelona_vella")[0]
	var half := float(exit_row[7]) * 0.5
	var trams: Array = table["PERIMETRE"]["llevant"]
	assert_gt(trams.size(), 1, "el llevant de Barcelona ha d'anar en trams amb el pas obert")
	for tram: Array in trams:
		assert_true(float(tram[2]) <= -half or float(tram[1]) >= half,
			"la carena de llevant tapa la sortida a la Ciutat Vella: %s" % str(tram))


func test_hills_rise_and_meet_the_exits_level() -> void:
	for id: String in HILLY:
		var relleu := _relleu(id)
		var table := (load(TABLE % id) as Script).get_script_constant_map()
		var top := 0.0
		for v in relleu.land:
			top = maxf(top, absf(v))
		assert_gt(top, 1.2, "%s continua pla" % id)
		for row: Array in table["SORTIDES"]:
			assert_true(absf(relleu.alcada(row[3], row[5])) < 0.05, "%s: la sortida a %s no encaixa amb el veí" % [id, row[0]])
		var start: Array = table["ARRIBADA"]
		assert_true(absf(relleu.alcada(start[0], start[2])) < 0.05, "%s: l'arribada ha de ser plana" % id)


func test_hills_can_be_walked() -> void:
	for id: String in HILLY:
		var relleu := _relleu(id)
		var worst := 0.0
		for j in range(2, relleu.rows - 2, 3):
			for i in range(2, relleu.columns - 2, 3):
				var p := relleu.origin + Vector2(i, j) * CiutatRelleu.CELL
				worst = maxf(worst, absf(relleu._hills(p.x + 1.0, p.y) - relleu._hills(p.x, p.y)))
				worst = maxf(worst, absf(relleu._hills(p.x, p.y + 1.0) - relleu._hills(p.x, p.y)))
		assert_true(worst < MAX_SLOPE, "%s té un pendent de %.2f" % [id, worst])


func test_flooded_streets_are_deep_enough_to_swim() -> void:
	for id: String in FLOODED:
		var relleu := _relleu(id)
		var level := float((load(TABLE % id) as Script).get_script_constant_map()["AIGUA"][0][4])
		var deep := 0
		var shallow := 0
		for v in relleu.bed:
			if level - v > WaterLevel.SWIM_DEPTH:
				deep += 1
			elif v < level:
				shallow += 1
		assert_gt(deep, 400, "%s: no s'hi pot nedar" % id)
		assert_gt(shallow, 100, "%s: la riba cau de cop" % id)


func test_the_mud_bank_is_dry_and_slopes_into_the_water() -> void:
	var relleu := _relleu("puerto_hundido_cauce")
	var level := 0.38
	assert_gt(relleu.fons(-29.0, 5.0), level, "El banc ha de sortir de l'aigua")
	assert_gt(relleu.fons(-21.0, 3.4), level, "En Vicent ha de tenir els peus secs")
	assert_true(relleu.fons(-29.0, 30.0) < level - WaterLevel.SWIM_DEPTH, "Al voltant hi ha aigua fonda")


func test_water_slows_then_floats() -> void:
	var world := Node3D.new()
	Engine.get_main_loop().root.add_child(world)
	WaterLevel.add(world, Rect2(-5, -5, 10, 10), 0.4)
	assert_true(absf(WaterLevel.depth(world, Vector3(0, -1.2, 0)) - 1.6) < 0.001)
	assert_eq(WaterLevel.depth(world, Vector3(9, -1.2, 0)), 0.0, "Fora de la làmina és sec")
	assert_eq(WaterLevel.depth(world, Vector3(0, 2.0, 0)), 0.0, "Dalt d'un pont també")
	world.free()
	assert_eq(WaterLevel.speed_factor(0.1), 1.0)
	assert_eq(WaterLevel.speed_factor(3.0), WaterLevel.SWIM_SPEED)
	assert_gt(WaterLevel.float_speed(2.0), 0.0, "Un cos enfonsat puja")
	assert_true(WaterLevel.float_speed(0.9) < 0.0, "I un de massa alt baixa")


func test_low_and_high_kerbs_need_no_jump() -> void:
	for tall: float in [0.06, 0.12, 0.3, 0.55]:
		assert_gt(_step_over(tall), tall, "Un graó de %.2f m s'ha de pujar caminant" % tall)
	assert_eq(_step_over(1.1), 0.0, "Un mur no es puja caminant")


## Posa una càpsula davant d'un graó i en demana l'alçada.
func _step_over(tall: float) -> float:
	var world := SubViewport.new()
	world.own_world_3d = true
	Engine.get_main_loop().root.add_child(world)
	for box: Array in [[Vector3(0, -0.5, 0), Vector3(8, 1, 8)], [Vector3(0, tall * 0.5, -2.36), Vector3(8, tall, 4)]]:
		var solid := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		(shape.shape as BoxShape3D).size = box[1]
		solid.add_child(shape)
		solid.position = box[0]
		world.add_child(solid)
	var body := CharacterBody3D.new()
	var capsule := CollisionShape3D.new()
	capsule.shape = CapsuleShape3D.new()
	(capsule.shape as CapsuleShape3D).radius = 0.35
	(capsule.shape as CapsuleShape3D).height = 1.8
	capsule.position.y = 0.9
	body.add_child(capsule)
	body.position = Vector3(0, 0.01, 0)
	world.add_child(body)
	var out := PlayerStep.height(body, Vector3.FORWARD, 0.6)
	world.free()
	return out


func test_flags_are_cut_out_and_move() -> void:
	for nom: String in ["CDE_Bandera", "HOR_BanderaCapote", "SCO_Bandera", "TEC_Bandera"]:
		var parent := Node3D.new()
		Engine.get_main_loop().root.add_child(parent)
		var node := CityKit.spawn(parent, nom, Vector3.ZERO)
		FlagWind.animate(node)
		var moving := 0
		for raw in node.find_children("*", "MeshInstance3D", true, false):
			var mi := raw as MeshInstance3D
			for i in mi.mesh.get_surface_count():
				var mat := mi.get_active_material(i) as ShaderMaterial
				if mat != null and float(mat.get_shader_parameter("sway_strength") if mat.get_shader_parameter("sway_strength") != null else 0.0) > 0.0:
					moving += 1
		assert_gt(moving, 0, "%s està quieta" % nom)
		parent.free()


func test_crops_have_leaves_on_both_detail_levels() -> void:
	for crop: String in Camps.CROPS:
		var near := Camps.plant(crop, false)
		var far := Camps.plant(crop, true)
		assert_gt(near.get_surface_count(), 0, crop)
		assert_gt(near.surface_get_array_len(0), far.surface_get_array_len(0) - 1, "%s: de lluny ha de ser més lleugera" % crop)


func test_saves_in_removed_places_open_somewhere_else() -> void:
	for old: String in SaveScript.RETIRED_SCENES:
		assert_false(ResourceLoader.exists("res://scenes/" + old), "%s encara existeix" % old)
		assert_true(ResourceLoader.exists(SceneTransitions.scene_path(SaveScript.RETIRED_SCENES[old])))

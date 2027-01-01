@tool
extends McpTestSuite
## L'ós mutat: el model ve amb textures, moviments i pelatge; menja fins que et troba, no hi veu per
## l'esquerra, i tot el que fa en combat s'anuncia abans de fer mal.

const FIGHT := preload("res://scripts/bear_fight.gd")
const GLB := "res://assets/models/creatures/bear_mutant.glb"
const STEP := 1.0 / 60.0
const MAX_TRIS := 35000


func suite_name() -> String:
	return "mutant_bear"


func setup() -> void:
	GameState.start_new_character("Prova ós", GameState.GENDER_MALE, {})
	GameState.first_mission = false


func teardown() -> void:
	setup()


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _bear() -> MutantBear:
	var bear := MutantBear.spawn(_root() as Node3D if _root() is Node3D else _stage(), Vector3.ZERO, 0.0, &"os_de_prova")
	track(bear)
	return bear


func _stage() -> Node3D:
	var stage := Node3D.new()
	track(stage)
	_root().add_child(stage)
	return stage


## Fa passar temps de combat sense física de debò: només les decisions.
func _run(fight: FIGHT, seconds: float, dist: float) -> void:
	for i in ceili(seconds / STEP):
		fight.tick(STEP, Vector3.FORWARD, dist, true)


func test_model_has_moves_textures_and_fur() -> void:
	var model := BearModel.new()
	track(model)
	_root().add_child(model)
	model.setup()
	assert_true(model.has_all_animations(), "Hi falten moviments")
	var tris := 0
	var layered := false
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			tris += (mi.mesh.surface_get_arrays(i)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
			var mat := mi.get_active_material(i)
			assert_true(mat != null, mi.name)
			if mat is ShaderMaterial:
				# La llengua i les ungles no en porten.
				layered = layered or (mat as ShaderMaterial).next_pass != null
				# La projecció sobre els tres eixos es diu `tri()`.
				assert_contains((mat as ShaderMaterial).shader.code, "vec4 tri(")
	assert_true(layered, "La pell ha de dur pelatge")
	assert_true(tris > 15000 and tris <= MAX_TRIS, "%d triangles" % tris)
	assert_contains(FileAccess.get_file_as_string(GLB + ".import"), "gltf/embedded_image_handling=2")


func test_blind_on_its_left_until_it_fights() -> void:
	var bear := _bear()
	assert_true(bear.is_on_blind_side(Vector3(-8.0, 0.0, -3.0)), "L'esquerra d'un ós que mira al nord és l'oest")
	assert_false(bear.is_on_blind_side(Vector3(8.0, 0.0, -3.0)))
	assert_false(bear.is_on_blind_side(Vector3(0.0, 0.0, -8.0)), "De cara hi veu")


func test_it_roars_before_anything_else() -> void:
	var bear := _bear()
	var fight: FIGHT = bear._fight
	fight.tick(STEP, Vector3.FORWARD, 10.0, true)
	assert_eq(fight.state, FIGHT.State.ROAR)
	_run(fight, FIGHT.ROAR_TIME - 0.2, 10.0)
	assert_eq(fight.state, FIGHT.State.ROAR, "Tens tot el rugit per triar")
	fight.leave()
	fight.tick(STEP, Vector3.FORWARD, 10.0, true)
	assert_eq(fight.state, FIGHT.State.ROAR, "Si et perd, torna a avisar")


func test_swipe_is_announced_and_then_it_rests() -> void:
	var bear := _bear()
	var fight: FIGHT = bear._fight
	fight.begin_swipe()
	_run(fight, FIGHT.SWIPE_TIME - 0.1, 40.0)
	assert_eq(fight.state, FIGHT.State.SWIPE, "Encara alça la pota")
	_run(fight, 0.2, 40.0)
	assert_eq(fight.state, FIGHT.State.SPENT)
	assert_true(FIGHT.SWIPE_TIME >= 0.4, "Hi ha d'haver temps d'apartar-se")


func test_a_dodged_charge_leaves_it_open() -> void:
	var bear := _bear()
	var fight: FIGHT = bear._fight
	fight._way = Vector3.FORWARD
	fight._enter(FIGHT.State.CHARGE, FIGHT.CHARGE_MAX_TIME)
	for i in 60:
		if fight.state == FIGHT.State.CHARGE:
			fight.tick(STEP, Vector3.BACK, 5.0, true)
	assert_eq(fight.state, FIGHT.State.SPENT)
	assert_true(fight._charge_wait > 3.0)


## Ni de cop en cop ni amb una càrrega no mata algú sa i estalvi.
func test_no_single_blow_kills() -> void:
	var worst := MutantBear.SWIPE_DAMAGE * FIGHT.CHARGE_DAMAGE
	assert_true(worst < GameState.health.max_hp() * 0.5, "%.0f de %.0f" % [worst, GameState.health.max_hp()])


func test_a_dead_bear_stays_dead_and_gives_meat() -> void:
	var bear := _bear()
	var sure := bear.corpse_sure_loot().map(func(row: Dictionary) -> StringName: return row["id"])
	assert_true(&"cuir" in sure and &"filets" in sure)
	bear.take_damage(Attribute.PLOM, 9999.0)
	assert_true(bear.is_dead())
	assert_false(GameState.get_dead_enemy(&"os_de_prova").is_empty())
	assert_true(_bear().is_dead(), "En tornar-hi encara és mort")

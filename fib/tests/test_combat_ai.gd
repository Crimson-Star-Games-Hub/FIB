extends McpTestSuite
## Combat amb preavís, torns de grup, recàrrega a cobert, mans enlaire, avisos
## entre companys, canilla de gossos i caiguda amb física.

const Director := preload("res://scripts/combat_director.gd")
const Barks := preload("res://scripts/combat_barks.gd")
const HumanRagdoll := preload("res://scripts/human_ragdoll.gd")
const STEP := 1.0 / 60.0


class FakePlayer:
	extends CharacterBody3D
	var aiming := false

	func is_aiming() -> bool:
		return aiming

	func is_crouching() -> bool:
		return false


func suite_name() -> String:
	return "combat_ai"


var _nodes: Array[Node] = []


func _setup() -> FakePlayer:
	Director.reset()
	GameState.start_new_character("Prova de combat", GameState.GENDER_MALE, {})
	GameState.modal_open = false
	_box(Vector3(60, 1, 60), Vector3(0, -0.5, 0))
	var player := FakePlayer.new()
	player.add_to_group("player")
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.7
	shape.shape = capsule
	shape.position.y = 0.85
	player.add_child(shape)
	_add(player, Vector3.ZERO)
	return player


func _add(node: Node3D, where: Vector3) -> void:
	node.position = where
	(Engine.get_main_loop() as SceneTree).root.add_child(node)
	_nodes.append(node)


func _box(size: Vector3, where: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	_add(body, where)


func _npc(where: Vector3, weapon: StringName = &"") -> NPC:
	var npc := NPC.new()
	npc.display_name = "Lluitador"
	npc.model_id = &"raso_vei"
	npc.combat_weapon = weapon
	npc.use_default_weapon = false
	npc.attack_damage = 5.0
	npc.chase_speed = 4.0
	_add(npc, where)
	return npc


func _clean() -> void:
	for i in range(_nodes.size() - 1, -1, -1):
		if is_instance_valid(_nodes[i]):
			_nodes[i].get_parent().remove_child(_nodes[i])
			_nodes[i].free()
	_nodes.clear()
	Director.reset()


func _hostile_ticks(npc: NPC, count: int) -> void:
	for i in count:
		npc._hostility.hostile_tick(STEP)


func test_melee_strike_is_telegraphed_and_can_be_dodged() -> void:
	var player := _setup()
	var npc := _npc(Vector3(0, 0, -1.2))
	npc.rotation.y = PI
	npc.make_hostile()
	npc._hostility.npc_attack_timer = 0.0
	npc._awareness.senses.enter_combat(player.global_position)
	_hostile_ticks(npc, 2)
	assert_true(npc._tactics.is_striking(), "Ha d'armar el cop")
	var hp := GameState.health.current_hp()
	player.position = Vector3(0, 0, 5)
	_hostile_ticks(npc, 40)
	assert_eq(GameState.health.current_hp(), hp, "Si t'apartes a temps, el cop falla")
	_clean()


func test_strong_hit_interrupts_the_strike() -> void:
	var player := _setup()
	var npc := _npc(Vector3(0, 0, -1.2))
	npc.rotation.y = PI
	npc.make_hostile()
	npc._hostility.npc_attack_timer = 0.0
	npc._awareness.senses.enter_combat(player.global_position)
	_hostile_ticks(npc, 2)
	assert_true(npc._tactics.is_striking(), "Ha d'armar el cop")
	npc.take_damage(Attribute.VIOLENCIA, npc.max_hp * 0.3)
	assert_false(npc._tactics.is_striking(), "Un cop fort li ha de tallar l'atac")
	_clean()


func test_only_two_strike_at_once() -> void:
	var player := _setup()
	var actors: Array[Node3D] = []
	for i in 4:
		var actor := Node3D.new()
		_add(actor, Vector3(i, 0, 2))
		actors.append(actor)
	var still := func(_who: Node3D) -> bool: return true
	var given := 0
	for actor in actors:
		given += int(Director.claim(Director.STRIKE, player, actor, still))
	assert_eq(given, Director.MAX_STRIKERS, "La resta ha d'esperar torn")
	Director.release(Director.STRIKE, player, actors[0])
	assert_true(Director.claim(Director.STRIKE, player, actors[3], still),
		"Un torn alliberat passa al següent")
	_clean()


func test_turn_of_someone_who_gave_up_is_recovered() -> void:
	var player := _setup()
	var a := Node3D.new()
	var b := Node3D.new()
	_add(a, Vector3(1, 0, 0))
	_add(b, Vector3(2, 0, 0))
	assert_true(Director.claim(&"prova", player, a, func(_w: Node3D) -> bool: return false, 1), "Té torn")
	assert_true(Director.claim(&"prova", player, b, func(_w: Node3D) -> bool: return true, 1),
		"Qui ja no lluita no pot retenir el torn")
	_clean()


func test_shooter_empties_magazine_and_reloads_behind_cover() -> void:
	_setup()
	_box(Vector3(2.4, 1.8, 0.4), Vector3(0, 0.9, -9))
	var npc := _npc(Vector3(2.2, 0, -10), &"pistola_plom")
	var player := _nodes[1] as Node3D
	var cover: Variant = npc._tactics.find_cover(player)
	assert_true(cover is Vector3, "Hi ha un mur al costat: ha de trobar-hi coberta")
	if cover is Vector3:
		assert_true(absf(cover.x) < 1.6 and cover.z < -9.2, "La coberta ha de ser darrere el mur")
	npc.make_hostile()
	npc._tactics.rounds = 0
	npc._tactics.fight(player, STEP)
	assert_true(npc._tactics.is_reloading(), "Sense munició ha de recarregar")
	assert_true(npc.animator().is_reloading(), "La recàrrega s'ha de veure")
	for i in 200:
		npc._tactics.fight(player, STEP)
	assert_gt(npc._tactics.rounds, 0, "En acabar torna a tenir munició")
	_clean()


func test_first_shot_needs_time_to_aim() -> void:
	var player := _setup()
	var npc := _npc(Vector3(0, 0, -8), &"pistola_plom")
	npc.rotation.y = PI
	npc.ranged_attack_range = 20.0
	npc._hostility.npc_attack_timer = 0.0
	npc._tactics.fight(player, STEP)
	var full: int = npc._tactics.rounds
	for i in 10:
		npc._tactics.fight(player, STEP)
	assert_eq(npc._tactics.rounds, full, "No pot disparar tot just veure't")
	for i in 40:
		npc._tactics.fight(player, STEP)
	assert_eq(npc._tactics.rounds, full - 1, "Un cop ha apuntat, dispara")
	_clean()


func test_finding_the_player_alerts_nearby_allies() -> void:
	var player := _setup()
	var finder := _npc(Vector3(0, 0, -6))
	var ally := _npc(Vector3(6, 0, -8))
	var stranger := _npc(Vector3(-6, 0, -8))
	finder.faction = &"vandals"
	ally.faction = &"vandals"
	stranger.faction = &"altres"
	for npc: NPC in [finder, ally, stranger]:
		npc._hostile = true
		npc._awareness.senses.reset()
	finder._awareness.call_for_help(player.global_position)
	assert_true(ally._awareness.senses.is_alerted(), "El company ha de venir")
	assert_false(stranger._awareness.senses.is_alerted(), "El d'un altre bàndol, no")
	_clean()


## Qui s'amagava amb les mans al cap i rep un cop es redreça per lluitar: no pot
## perseguir ningú encongit.
func test_hiding_civilian_stands_up_to_fight() -> void:
	var player := _setup()
	var npc := _npc(Vector3(0, 0, -6))
	npc.flee_from_threat(player.global_position)
	npc._fear._begin_hiding()
	assert_eq(npc.animator().current_stance(), &"cower", "Amagat, s'encongeix")
	npc.take_damage(Attribute.VIOLENCIA, 1.0)
	assert_true(npc.is_hostile(), "Si li pegues, planta cara")
	assert_eq(npc.animator().current_stance(), &"", "I s'ha de redreçar")
	assert_eq(npc.animator().current_gesture(), &"", "Sense l'ensurt a mitges")
	for i in 30:
		npc.animator().advance(STEP)
	assert_eq(npc.animator().motion.stance_blend(), 0.0, "Del tot dret al cap de mig segon")
	_clean()


func test_held_up_civilian_lowers_hands_to_fight() -> void:
	_setup()
	var npc := _npc(Vector3(0, 0, -3))
	npc._fear.held_up = true
	npc.animator().set_stance(&"hands_up")
	npc.make_hostile()
	assert_false(npc.is_held_up(), "Ja no es rendeix")
	assert_eq(npc.animator().current_stance(), &"", "No pot lluitar amb les mans enlaire")
	_clean()


## Tornar a fugir des de l'amagatall: corre dret, no encongit.
func test_fleeing_again_stands_up() -> void:
	var player := _setup()
	var npc := _npc(Vector3(0, 0, -6))
	npc.flee_from_threat(player.global_position)
	npc._fear._begin_hiding()
	npc.flee_from_threat(player.global_position)
	assert_false(npc.is_hiding(), "Torna a córrer")
	assert_eq(npc.animator().current_stance(), &"", "Dret")
	_clean()


func test_civilian_raises_hands_at_gunpoint() -> void:
	var player := _setup()
	var camera := Camera3D.new()
	player.add_child(camera)
	camera.position.y = 1.6
	var npc := _npc(Vector3(0, 0, -3))
	camera.look_at_from_position(Vector3(0, 1.6, 0), Vector3(0, 1.2, -3))
	camera.make_current()
	for i in 40:
		npc._fear.held_up_tick(STEP)
	assert_false(npc.is_held_up(), "Sense arma apuntant no s'espanta")
	player.aiming = true
	for i in 40:
		npc._fear.held_up_tick(STEP)
	assert_true(npc.is_held_up(), "Encanonat, mans enlaire")
	assert_eq(npc.animator().current_stance(), &"hands_up", "S'ha de veure")
	player.aiming = false
	for i in 120:
		npc._fear.held_up_tick(STEP)
	assert_false(npc.is_held_up(), "Quan abaixes l'arma es refà")
	npc.faction_guard = true
	player.aiming = true
	for i in 40:
		npc._fear.held_up_tick(STEP)
	assert_false(npc.is_held_up(), "Un guàrdia no aixeca les mans")
	_clean()


func test_dog_bite_is_telegraphed_and_pack_shares_turns() -> void:
	var player := _setup()
	var dogs: Array[MutantDog] = []
	for i in 4:
		var dog := MutantDog.new()
		dog.setup("Gos", 55.0, 5.0, Attribute.VIOLENCIA, 0, 0)
		dog.chase_speed = 6.2
		dog.aggro_range = 30.0
		dog.attack_range = 1.8
		dog.attack_cooldown = 1.1
		dog.rotation.y = PI
		_add(dog, Vector3(-3 + 2 * i, 0, -5))
		dog.aggro_needs_sight = false
		dogs.append(dog)
	var full := GameState.health.current_hp()
	var first_bite := -1
	var first_harm := -1
	var most := 0
	for i in 420:
		var biting := 0
		for dog in dogs:
			dog._physics_process(STEP)
			biting += int(dog._pack.is_biting())
		most = maxi(most, biting)
		if first_bite < 0 and biting > 0:
			first_bite = i
		if first_harm < 0 and GameState.health.current_hp() < full:
			first_harm = i
	assert_true(first_bite >= 0 and first_harm > first_bite + 10,
		"El salt s'ha de veure abans de la mossegada (%d, %d)" % [first_bite, first_harm])
	assert_true(most <= Director.MAX_STRIKERS, "No poden mossegar tots alhora (%d)" % most)
	var sides := {}
	for dog in dogs:
		var to := dog.global_position - player.global_position
		sides[Vector2i(signi(roundi(to.x)), signi(roundi(to.z)))] = true
	assert_gt(sides.size(), 1, "La canilla ha de rodejar la presa")
	_clean()


func test_dog_head_follows_target_without_breaking_neck() -> void:
	_setup()
	var dog := MutantDog.new()
	_add(dog, Vector3(0, 0, -5))
	var look = dog.dog_model()._look
	assert_true(look != null, "El gos ha de tenir mirada")
	var skel := dog.dog_model().skeleton()
	var left: Vector2 = look._angles_to(skel, dog.global_position + Vector3(-3, 0.7, -3))
	var right: Vector2 = look._angles_to(skel, dog.global_position + Vector3(3, 0.7, -3))
	assert_true(left.x * right.x < 0.0, "Ha de mirar als dos costats")
	assert_true(absf(left.x) <= look.MAX_YAW + 0.001, "El gir té límit")
	assert_eq(look._angles_to(skel, dog.global_position + Vector3(0, 0.7, 5)), Vector2.ZERO,
		"El que té al darrere no el segueix")
	_clean()


## La simulació no avança dins d'una prova; el que es comprova és que els cossos
## agafen l'esquelet tal com era (cap salt en morir) i que en acabar no en queda cap.
func test_ragdoll_takes_over_without_a_jump() -> void:
	_setup()
	var npc := _npc(Vector3(2, 0, -3))
	npc.rotation.y = 0.7
	var skel := npc.modular_character().skeleton()
	assert_true(HumanRagdoll.has_bones(skel), "L'esquelet ha de tenir els ossos que cal")
	npc.animator().go_limp()
	var names := ["pelvis", "head", "hand_l", "hand_r", "foot_l", "foot_r"]
	var before := {}
	for bone: String in names:
		before[bone] = skel.get_bone_global_pose(skel.find_bone(bone)).origin
	var ragdoll := HumanRagdoll.new()
	npc.add_child(ragdoll)
	var settled := [false]
	ragdoll.settled.connect(func(_where: Vector3) -> void: settled[0] = true)
	ragdoll.begin(skel, Vector3.ZERO, Vector3(0, 0, -1.7))
	assert_eq(ragdoll.find_children("*", "RigidBody3D", true, false).size(),
		HumanRagdoll.PARTS.size(), "Un cos per peça")
	ragdoll._pose()
	for bone: String in names:
		var now := skel.get_bone_global_pose(skel.find_bone(bone)).origin
		assert_true(now.distance_to(before[bone]) < 0.02,
			"%s no pot fer cap salt (%.3f)" % [bone, now.distance_to(before[bone])])
	ragdoll.finish()
	assert_true(settled[0], "En aturar-se ha d'avisar on ha quedat")
	assert_true(ragdoll.is_queued_for_deletion(), "Els cossos físics no es queden")
	_clean()


## El cadàver ha de quedar on ha caigut: ni l'impuls de la persecució ni una
## rodolada llarga no l'han de deixar a uns quants metres de qui l'ha abatut
## (en Jonatan es va trobar el cos a ~15 m de la mort).
func test_ragdoll_corpse_stays_near_where_it_fell() -> void:
	_setup()
	var npc := _npc(Vector3(2, 0, -3))
	npc.animator().go_limp()
	var ragdoll := HumanRagdoll.new()
	npc.add_child(ragdoll)
	# Mor perseguint (4,5 m/s) i rep un cop fort (2,7 m/s): ambdós impulsos junts.
	ragdoll.begin(npc.modular_character().skeleton(), Vector3(4.5, 0, 0), Vector3(2.7, 0, 0))
	for bone: String in ragdoll._bodies:
		var body := ragdoll._bodies[bone][0] as RigidBody3D
		var flat := Vector2(body.linear_velocity.x, body.linear_velocity.z).length()
		assert_true(flat <= HumanRagdoll.MAX_INIT_SPEED + 0.001,
			"La peça %s no surt disparada (%.2f m/s)" % [bone, flat])
	# I si el cos ha rodat lluny del lloc de la mort, se'l frena.
	var pelvis := ragdoll._bodies["pelvis"][0] as RigidBody3D
	pelvis.global_position += Vector3(5, 0, 0)
	pelvis.linear_velocity = Vector3(3, 0, 0)
	ragdoll._physics_process(STEP)
	assert_true(pelvis.linear_velocity.x < 3.0 * 0.9,
		"Lluny del lloc de la mort el cos es frena (%.2f m/s)" % pelvis.linear_velocity.x)
	ragdoll.finish()
	_clean()


func test_barks_have_no_lore_and_fit_a_subtitle() -> void:
	for table: Dictionary in [Barks.LINES, Barks.VANDAL_LINES]:
		for kind in table:
			for line: String in table[kind]:
				assert_true(line.length() <= 42, "Massa llarg: %s" % line)
	var npc := _npc_for_line(&"raso_vei")
	assert_true(Barks.LINES[Barks.RELOAD].has(Barks.line_for(npc, Barks.RELOAD)), "Frase comuna")
	npc.model_id = &"vandalo_1"
	assert_true(Barks.VANDAL_LINES[Barks.RELOAD].has(Barks.line_for(npc, Barks.RELOAD)),
		"Els Vàndalos tenen veu pròpia")
	npc.free()


func _npc_for_line(model: StringName) -> NPC:
	var npc := NPC.new()
	npc.model_id = model
	return npc

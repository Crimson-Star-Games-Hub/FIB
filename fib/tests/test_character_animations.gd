@tool
extends McpTestSuite
## Animacions i combat armat dels personatges humans modulars:
##   - armes d'NPC (punys, cos a cos, a distància) i arma per defecte del rol;
##   - capa procedural: parlar, apuntar, guarda, puny, brandament, tret, rebre
##     mal i caure mort;
##   - reaccions de l'NPC en rebre mal, en morir i en atacar segons l'arma;
##   - la roba modular segueix les poses procedurals.

## Separació mínima entre canells en moviment i en guàrdia (metres).
const MIN_HAND_GAP := 0.32
## Graus que es pot doblegar un canell amb pistola agafada amb dues mans.
const WRIST_LIMIT := 82.0
const WEAPON_LIB := "res://scripts/npc_weapon_library.gd"
const Grip := preload("res://scripts/character_grip.gd")
const ClubPoses := preload("res://scripts/character_club_poses.gd")
const ANIMATOR_SCRIPT := "res://scripts/character_animator.gd"


func suite_name() -> String:
	return "character_animations"


func _spawn_npc(model_id: StringName, dialogue_id: StringName, weapon_id: StringName = &"",
		use_default: bool = true) -> NPC:
	var tree := Engine.get_main_loop() as SceneTree
	var npc := NPC.new()
	track(npc)
	npc.display_name = "Prova"
	npc.model_id = model_id
	npc.dialogue_id = dialogue_id
	npc.combat_weapon = weapon_id
	npc.use_default_weapon = use_default
	npc.sleeps_at_night = false
	npc.patrol_route = []
	npc.patrol_speed = 0.0
	tree.root.add_child(npc)
	return npc


func _free_npc(npc: NPC) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if npc.get_parent() == tree.root:
		tree.root.remove_child(npc)
	npc.queue_free()


func _bone(skel: Skeleton3D, bone_name: String) -> int:
	if skel == null:
		return -1
	for i in range(skel.get_bone_count()):
		if skel.get_bone_name(i) == bone_name:
			return i
	return -1


func _step(animator, seconds: float, skel: Skeleton3D) -> void:
	var steps := maxi(1, int(ceil(seconds * 60.0)))
	for i in range(steps):
		animator.advance(1.0 / 60.0)
	animator.apply_to(skel)


func test_weapon_library_classifies_and_assigns_defaults() -> void:
	var lib = load(WEAPON_LIB)
	assert_true(lib != null, "npc_weapon_library.gd ha de compilar")
	if lib == null:
		return
	assert_eq(lib.mode_for(&""), &"fists", "Sense arma l'NPC ataca amb els punys")
	assert_eq(lib.mode_for(&"bat_violencia"), &"melee", "El bat és una arma cos a cos")
	assert_eq(lib.mode_for(&"barra_ferro"), &"melee", "La barra de ferro és cos a cos")
	assert_eq(lib.mode_for(&"ganivet"), &"melee", "El ganivet és cos a cos")
	assert_eq(lib.mode_for(&"pistola_plom"), &"ranged", "La pistola és a distància")
	assert_eq(lib.mode_for(&"escopeta_rovell"), &"ranged", "L'escopeta és a distància")
	assert_eq(lib.damage_type_for(&"pistola_plom"), Attribute.PLOM, "La pistola fa mal de Plom")
	assert_eq(lib.damage_type_for(&"bat_violencia"), Attribute.VIOLENCIA, "El bat fa Violència")
	assert_eq(lib.default_for(&"guarda", &"guarda_ajuntament"), &"barra_ferro",
		"Els guàrdies porten la barra de ferro per defecte")
	assert_eq(lib.default_for(&"alcalde", &"alcalde"), &"arc_voltage",
		"L'Alcalde lluita amb l'Arc Voltage")
	assert_eq(lib.default_for(&"carlos", &"carlos"), &"pistola_casolana",
		"En Carlos porta la pistola cassolana")
	assert_eq(lib.default_for(&"vandalo_lider", &"vandal_lider"), &"pistola_casolana",
		"En Javier porta la pistola cassolana")
	assert_eq(lib.default_for(&"raso_vei", &"raso_vei"), &"",
		"Els veïns sense arma assignada ataquen amb els punys")
	var bat = lib.build_model(&"bat_violencia")
	assert_true(bat != null, "El model del bat s'ha de poder construir")
	if bat != null:
		bat.free()
	var knife = lib.build_model(&"ganivet")
	assert_true(knife != null, "El model del ganivet d'NPC s'ha de poder construir")
	if knife != null:
		knife.free()


func test_animator_aims_with_ranged_weapon_and_garment_follows() -> void:
	var npc := _spawn_npc(&"guarda", &"guarda_ajuntament", &"pistola_plom")
	var animator = npc.animator()
	assert_true(animator != null, "El personatge modular ha de tenir animador procedural")
	if animator == null:
		_free_npc(npc)
		return
	assert_true(npc.combat_helper() != null, "L'NPC ha de tenir l'auxiliar de combat armat")
	var skel := npc.modular_character().skeleton()
	var hand_r := _bone(skel, "hand_r")
	assert_true(hand_r >= 0, "Cal l'os hand_r")
	var idle_z: float = skel.get_bone_global_pose(hand_r).origin.z
	npc.make_hostile()
	assert_true(animator.is_combat_ready(), "En tornar-se hostil ha de posar-se en guarda")
	assert_true(animator.is_aiming(), "Amb pistola ha d'apuntar")
	assert_eq(animator.weapon_mode(), &"ranged", "L'arma equipada ha de ser a distància")
	assert_eq(animator.equipped_weapon_id(), &"pistola_plom", "Ha d'equipar la pistola")
	assert_true(animator.weapon_node() != null, "El model de la pistola ha de penjar de l'esquelet")
	_step(animator, 0.5, skel)
	var aim_z: float = skel.get_bone_global_pose(hand_r).origin.z
	assert_true(aim_z > idle_z + 0.25,
		"Apuntant, la mà dreta ha d'estar estesa endavant (idle z=%.2f, aim z=%.2f)" % [idle_z, aim_z])
	assert_true(animator.muzzle_world_position().distance_to(animator.hand_world_position(true)) > 0.15,
		"La boca del canó ha de quedar separada de la mà")
	# La roba modular ha de rebre la mateixa pose procedural.
	npc.modular_character().refresh_pose_now()
	var garment := npc.modular_character().garment_node(ModularCharacter.SLOT_TOP)
	assert_true(garment != null, "L'NPC ha de portar roba de dalt")
	if garment != null:
		assert_true(_garment_skeleton(garment) == skel,
			"La roba ha de seguir la mà apuntant amb l'esquelet del cos")
	# Deixar de ser hostil ha de guardar l'arma.
	npc._hostile_by_faction = true
	npc.calm_from_faction()
	assert_false(animator.is_aiming(), "En calmar-se deixa d'apuntar")
	assert_eq(animator.equipped_weapon_id(), &"", "En calmar-se guarda l'arma")
	_free_npc(npc)


## La roba ha de nèixer amb la mateixa pose Idle que el cos: si copia la pose
## de repòs abans que s'apliqui el clip, el personatge es veu un instant en
## T-pose (braços oberts) en entrar a l'escena.
func test_garment_starts_in_idle_pose_not_t_pose() -> void:
	var npc := _spawn_npc(&"doctor_garcia", &"doctor_garcia", &"", false)
	var mc := npc.modular_character()
	assert_true(mc != null, "El Doctor Garcia ha de tenir personatge modular")
	if mc == null:
		_free_npc(npc)
		return
	var base_skel := mc.skeleton()
	var garment := mc.garment_node(ModularCharacter.SLOT_TOP)
	assert_true(base_skel != null and garment != null, "Cal esquelet base i peça de roba de dalt")
	if base_skel == null or garment == null:
		_free_npc(npc)
		return
	assert_true(_garment_skeleton(garment) == base_skel,
		"La roba ha de fer servir l'esquelet del cos")
	var hand := _bone(base_skel, "hand_r")
	var rest := base_skel.get_bone_global_rest(hand).origin
	assert_true(base_skel.get_bone_global_pose(hand).origin.distance_to(rest) > 0.05,
		"El cos ha de nèixer en la pose Idle, no en T-pose")
	_free_npc(npc)


## El primer fotograma encara no té sincronitzats l'esquelet ni la roba al
## motor: el model no s'ha de dibuixar fins que no s'hagi mostrat un cop.
func test_npc_model_stays_hidden_until_first_frame_is_synced() -> void:
	var npc := _spawn_npc(&"doctor_garcia", &"doctor_garcia", &"", false)
	assert_true(npc._body._model_root != null, "Cal el node arrel del model")
	assert_false(npc._body._model_root.visible,
		"El model no es pot dibuixar abans que el motor sincronitzi la pose i la roba")
	npc._body._show_model()
	assert_true(npc._body._model_root.visible,
		"Un cop sincronitzat el fotograma, el model s'ha de mostrar")
	_free_npc(npc)


func test_animator_talk_attack_hit_and_death_poses() -> void:
	var npc := _spawn_npc(&"guarda", &"guarda_ajuntament", &"")
	var animator = npc.animator()
	if animator == null:
		_free_npc(npc)
		return
	var skel := npc.modular_character().skeleton()
	var head := _bone(skel, "head")
	var hand_r := _bone(skel, "hand_r")
	# Parlar: el cap i el braç dret es mouen respecte del repòs.
	var idle_head: Quaternion = skel.get_bone_global_pose(head).basis.get_rotation_quaternion()
	animator.set_talking(true)
	_step(animator, 0.4, skel)
	var talk_head: Quaternion = skel.get_bone_global_pose(head).basis.get_rotation_quaternion()
	assert_true(idle_head.angle_to(talk_head) > 0.03, "Parlant, el cap ha d'animar-se")
	assert_true(animator.is_talking(), "L'animador ha d'estar en estat de parlar")
	animator.set_talking(false)
	# Cops de puny alternats.
	npc.set_combat_weapon(&"")
	animator.set_combat_ready(true)
	animator.play_attack(&"punch")
	assert_eq(animator.current_attack(), &"punch_left", "El primer puny és l'esquerre")
	_step(animator, 0.14, skel)
	animator.play_attack(&"punch")
	assert_eq(animator.current_attack(), &"punch_right", "El segon puny és el dret")
	_step(animator, 0.5, skel)
	assert_eq(animator.current_attack(), &"", "El cop de puny acaba sol")
	# Arma cos a cos.
	animator.equip_weapon(&"bat_violencia", &"melee")
	animator.set_combat_ready(true)
	animator.play_attack(&"melee")
	assert_eq(animator.current_attack(), &"melee", "L'atac amb bat ha de ser cos a cos")
	_step(animator, 0.5, skel)
	assert_true(animator.weapon_node() != null, "El bat ha d'estar a la mà")
	# Tret a distància.
	animator.equip_weapon(&"pistola_plom", &"ranged")
	animator.set_aiming(true)
	_step(animator, 0.3, skel)
	var before_shoot: Quaternion = skel.get_bone_global_pose(hand_r).basis.get_rotation_quaternion()
	animator.play_attack(&"shoot")
	assert_eq(animator.current_attack(), &"shoot", "El tret ha de reproduir l'animació de disparar")
	_step(animator, 0.05, skel)
	var after_shoot: Quaternion = skel.get_bone_global_pose(hand_r).basis.get_rotation_quaternion()
	assert_true(before_shoot.angle_to(after_shoot) > 0.02, "El tret ha de fer retrocedir l'arma")
	# Rebre mal segons el tipus.
	animator.play_hit(Attribute.VIOLENCIA, Vector3(0.0, 0.0, 1.0), 1.0)
	assert_true(animator.is_reacting_to_hit(), "El cop ha d'activar la reacció de mal")
	assert_eq(animator.current_hit(), &"blunt", "Un cop cos a cos fa la reacció contundent")
	_step(animator, 0.5, skel)
	assert_false(animator.is_reacting_to_hit(), "La reacció de mal s'ha d'acabar")
	animator.play_hit(Attribute.VOLTAGE, Vector3(0.0, 0.0, 1.0), 1.0)
	assert_eq(animator.current_hit(), &"voltage", "El Voltage fa la reacció elèctrica")
	_step(animator, 0.6, skel)
	# Mort progressiva i pose final.
	var hand_before: Vector3 = skel.get_bone_global_pose(hand_r).origin
	animator.play_death(false, 0)
	assert_true(animator.is_dead(), "L'animador ha de quedar mort")
	_step(animator, 0.3, skel)
	var mid_progress: float = animator.death_progress()
	assert_true(mid_progress > 0.1 and mid_progress < 1.0, "La mort ha de ser progressiva")
	_step(animator, 1.0, skel)
	assert_true(animator.death_progress() >= 1.0, "La mort ha d'arribar a la pose final")
	var hand_after: Vector3 = skel.get_bone_global_pose(hand_r).origin
	assert_true(hand_before.distance_to(hand_after) > 0.08, "Els braços han de canviar de posició en caure")
	_free_npc(npc)


## Cap postura no pot fer el «T-Rex»: colzes enganxats al cos i mans juntes al
## davant del pit. Es mira al llarg d'uns quants segons de moviment.
func test_arms_never_fold_into_t_rex_pose() -> void:
	# Cas: [postura diària, hostil, arma, velocitat].
	var cases := {
		"treballant": [&"work", false, &"", 0.0], "en guàrdia": [&"", true, &"", 0.0],
		"amb barra": [&"", true, &"barra_ferro", 0.0], "corrent": [&"", false, &"", 4.6],
		"perseguint": [&"", true, &"", 4.6], "perseguint amb barra": [&"", true, &"barra_ferro", 4.6],
		"acostant-se": [&"", true, &"", 1.9]}
	for label: String in cases:
		var info: Array = cases[label]
		var npc := _spawn_npc(&"raso_vei", &"guarda_ajuntament", info[2], false)
		var animator = npc.animator()
		if info[1]:
			npc.make_hostile()
		animator.set_pose(info[0])
		var skel: Skeleton3D = animator.skeleton()
		animator.motion.gait.drive(Vector3(0.0, 0.0, info[3]), 0.0)
		_step(animator, 1.5, skel)
		var hands := INF
		var elbows := INF
		for i in 30:
			animator.motion.gait.phase = fposmod(i / 15.0, 1.0)
			_step(animator, 0.1, skel)
			hands = minf(hands, _bone_gap(skel, "hand_l", "hand_r"))
			elbows = minf(elbows, _bone_gap(skel, "lowerarm_l", "lowerarm_r"))
		var shoulders := _bone_gap(skel, "upperarm_l", "upperarm_r")
		assert_true(elbows > shoulders * 1.1, "%s: colzes massa junts (%.2f m)" % [label, elbows])
		assert_true(hands > MIN_HAND_GAP, "%s: mans massa juntes (%.2f m)" % [label, hands])
		_free_npc(npc)


func _bone_gap(skel: Skeleton3D, left: String, right: String) -> float:
	return skel.get_bone_global_pose(_bone(skel, left)).origin.distance_to(
		skel.get_bone_global_pose(_bone(skel, right)).origin)


func test_npc_hostile_equips_melee_and_fists() -> void:
	var npc := _spawn_npc(&"guarda", &"guarda_ajuntament")
	assert_eq(npc.combat_weapon, &"barra_ferro", "El guàrdia ha de rebre l'arma per defecte del rol")
	npc.make_hostile()
	var animator = npc.animator()
	if animator == null:
		_free_npc(npc)
		return
	assert_eq(animator.equipped_weapon_id(), &"barra_ferro", "En combat ha d'equipar la barra de ferro")
	assert_eq(animator.weapon_mode(), &"melee", "La barra és una arma cos a cos")
	assert_false(animator.is_aiming(), "Una arma cos a cos no apunta")
	npc._hostility.npc_attack_timer = 0.0
	npc._hostility.perform_combat_attack()
	assert_eq(animator.current_attack(), &"melee", "L'atac del guàrdia ha de ser un brandament")
	# Canviar a punys: sense arma però amb la guarda de boxa i cops de puny.
	npc.set_combat_weapon(&"")
	assert_eq(animator.equipped_weapon_id(), &"", "Sense arma no ha de quedar cap model a la mà")
	animator.set_combat_ready(true)
	animator.set_aiming(false)
	npc._hostility.perform_combat_attack()
	assert_eq(animator.current_attack(), &"punch_left", "Amb els punys ha de fer un cop de puny")
	_free_npc(npc)


func test_npc_ranged_attack_shoots_and_applies_weapon_damage_type() -> void:
	var npc := _spawn_npc(&"guarda", &"guarda_ajuntament", &"pistola_plom")
	npc.make_hostile()
	var animator = npc.animator()
	if animator == null:
		_free_npc(npc)
		return
	assert_true(animator.is_aiming(), "Amb pistola ha d'apuntar")
	assert_eq(animator.weapon_mode(), &"ranged", "La pistola és a distància")
	assert_eq(npc.combat_helper().attack_reach(1.7, 12.0, &"pistola_plom"), 12.0,
		"L'abast d'un tret ha de ser el d'arma a distància")
	npc.ranged_hit_chance = 1.0
	npc.attack_damage = 10.0
	GameState.blocking = false
	GameState.health.revive(1.0)
	var before: float = GameState.health.current_hp()
	npc._hostility.perform_combat_attack()
	assert_eq(animator.current_attack(), &"shoot", "El tret ha de reproduir l'animació de disparar")
	var after: float = GameState.health.current_hp()
	assert_true(after < before, "Un tret encertat ha de fer mal al jugador (%.1f -> %.1f)" % [before, after])
	assert_eq(npc.combat_helper().damage_type_for(&"pistola_plom"), Attribute.PLOM,
		"El tret de pistola ha de fer mal de Plom")
	GameState.health.revive(1.0)
	# Un tret fallat no fa mal però igualment sona i s'anima.
	npc.ranged_hit_chance = 0.0
	var hp_before_miss: float = GameState.health.current_hp()
	npc._hostility.npc_attack_timer = 0.0
	npc._hostility.perform_combat_attack()
	assert_eq(GameState.health.current_hp(), hp_before_miss, "Un tret fallat no ha de fer mal")
	_free_npc(npc)


func test_npc_take_damage_reacts_and_death_animates() -> void:
	var npc := _spawn_npc(&"raso_vei", &"raso_vei")
	var animator = npc.animator()
	if animator == null:
		_free_npc(npc)
		return
	var applied := npc.take_damage(Attribute.VIOLENCIA, 5.0)
	assert_true(applied > 0.0, "L'NPC ha de rebre el cop")
	assert_true(animator.is_reacting_to_hit(), "En rebre mal ha de reaccionar")
	assert_eq(animator.current_hit(), &"blunt", "El cop de Violència ha de ser contundent")
	assert_true(npc.is_hostile(), "En ser atacat s'ha de tornar hostil")
	var skel := npc.modular_character().skeleton()
	_step(animator, 0.5, skel)
	assert_false(animator.is_reacting_to_hit(), "La reacció de mal ha d'acabar")
	# Un cop letal dispara l'animació de mort.
	var lethal := npc.take_damage(Attribute.VIOLENCIA, 999.0)
	assert_true(lethal > 0.0, "El cop letal ha de fer mal")
	assert_true(npc.is_dead(), "L'NPC ha de morir")
	assert_true(animator.is_dead(), "La mort ha de començar l'animació de caiguda")
	for i in range(80):
		npc.modular_character()._process(1.0 / 60.0)
	assert_true(animator.death_progress() >= 1.0, "L'animació de mort ha d'acabar")
	# Ajagut, cap membre no pot quedar alçat ni travessar el terra: tots han de
	# ser al pla del cos (l'eix Z de l'esquelet és el que mira a terra).
	for limb in ["hand_l", "hand_r", "foot_l", "foot_r", "calf_l", "calf_r"]:
		var end: Vector3 = skel.get_bone_global_pose(_bone(skel, limb)).origin
		assert_true(absf(end.z) < 0.25, "%s ha de quedar pla a terra (%.2f)" % [limb, end.z])
	_free_npc(npc)


func test_npc_dialogue_and_proximity_trigger_talking() -> void:
	var npc := _spawn_npc(&"guarda", &"guarda_ajuntament")
	var animator = npc.animator()
	if animator == null:
		_free_npc(npc)
		return
	assert_false(npc.is_speaking(), "D'entrada no parla")
	npc._interaction._on_dialogue_started(&"guarda_ajuntament", "Prova")
	assert_true(npc.is_speaking(), "Quan s'obre el seu diàleg ha de parlar")
	assert_true(animator.is_talking(), "L'animador ha de rebre l'estat de parlar")
	npc._interaction._on_dialogue_ended()
	assert_false(npc.is_speaking(), "En tancar el diàleg deixa de parlar")
	assert_false(animator.is_talking(), "L'animador ha de deixar de parlar")
	# Un diàleg d'un altre NPC no l'activa.
	npc._interaction._on_dialogue_started(&"alcalde", "Alcalde")
	assert_false(npc.is_speaking(), "El diàleg d'un altre NPC no l'ha de fer parlar")
	# La línia de proximitat també fa el gest uns segons.
	npc._interaction._proximity_line_spoken = false
	npc.proximity_line = "Què vols?"
	npc._interaction.maybe_say_proximity_line()
	assert_true(animator.is_talking(), "La frase de proximitat ha d'animar la parla")
	animator.advance(4.5)
	assert_false(animator.is_talking(), "El gest de proximitat s'ha d'acabar sol")
	_free_npc(npc)


func test_director_alternates_speakers_in_ambient_conversation() -> void:
	var text := FileAccess.get_file_as_string("res://scripts/npc_conversation_director.gd")
	assert_contains(text, "set_speaking(who == \"a\")",
		"El director de converses ha de fer parlar l'NPC que té el torn")
	assert_contains(text, "set_speaking(who == \"b\")",
		"El director de converses ha de fer parlar l'altre NPC quan li toca")


func _garment_skeleton(garment: Node) -> Node:
	var mesh := garment.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	return mesh.get_node_or_null(mesh.skeleton)


## En guàrdia, les dues mans han de ser punys: cada punta de dit torna cap al
## palmell i no es torça de costat (abans els dits giraven sobre l'eix equivocat).
func test_unarmed_guard_closes_both_fists() -> void:
	for role: StringName in [&"doctor_garcia", &"infermera"]:
		var npc := _spawn_npc(role, role, &"")
		var animator = npc.animator()
		if animator == null:
			_free_npc(npc)
			continue
		var skel := npc.modular_character().skeleton()
		animator.set_combat_ready(true)
		_step(animator, 1.0, skel)
		for side: String in ["_r", "_l"]:
			var hand := skel.get_bone_global_pose(_bone(skel, "hand" + side)).origin
			var index := skel.get_bone_global_pose(_bone(skel, "index_01" + side)).origin
			var pinky := skel.get_bone_global_pose(_bone(skel, "pinky_01" + side)).origin
			var across := (pinky - index).normalized()
			for finger: String in ["index", "middle", "ring", "pinky"]:
				var base := skel.get_bone_global_pose(_bone(skel, finger + "_01" + side)).origin
				var middle := skel.get_bone_global_pose(_bone(skel, finger + "_02" + side)).origin
				var tip := skel.get_bone_global_pose(_bone(skel, finger + "_03" + side)).origin
				var what := "%s: %s%s" % [role, finger, side]
				var palm := (base - hand).cross(across) * (1.0 if side == "_r" else -1.0)
				assert_true((middle - base).normalized().dot(palm.normalized()) > 0.6,
					"%s es plega cap al palmell" % what)
				assert_true((tip - middle).dot(base - hand) < 0.0, "%s torna enrere" % what)
				assert_true((tip - base).dot(palm.normalized()) > 0.0,
					"%s no travessa la mà fins al dors" % what)
				assert_true(absf((tip - base).normalized().dot(across)) < 0.5,
					"%s no es torça de costat" % what)
		_free_npc(npc)


## Quant s'aparta el canell del lloc que li dona la taula de postures, en espai de l'arma.
func _wrist_miss(animator, skel: Skeleton3D, side: String, hand: Dictionary) -> Vector3:
	var held: Vector3 = animator.weapon_node().transform.affine_inverse() \
		* skel.get_bone_global_pose(_bone(skel, "hand" + side)).origin
	return held - (hand["pos"] as Vector3)


## Graus que es doblega el canell.
func _wrist_bend(skel: Skeleton3D, side: String) -> float:
	var elbow := skel.get_bone_global_pose(_bone(skel, "lowerarm" + side)).origin
	var wrist := skel.get_bone_global_pose(_bone(skel, "hand" + side)).origin
	var knuckle := skel.get_bone_global_pose(_bone(skel, "middle_01" + side)).origin
	return rad_to_deg((wrist - elbow).angle_to(knuckle - wrist))


## Apuntant, les dues mans han de ser a l'arma, el canó ha de mirar endavant i, amb
## pistola, la mira ha de quedar a l'alçada dels ulls. Val per a totes les armes de foc.
func test_guns_are_held_with_both_hands() -> void:
	for role: StringName in [&"vandalo_guarda", &"infermera"]:
		var npc := _spawn_npc(role, role, &"pistola_plom")
		var animator = npc.animator()
		var skel := npc.modular_character().skeleton()
		animator.set_combat_ready(true)
		for weapon: StringName in Grip.grip_ids():
			if not load(WEAPON_LIB).is_ranged(weapon) or not Grip.hands(weapon).has("left"):
				continue
			animator.equip_weapon(weapon, &"ranged")
			for aiming: bool in [true, false]:
				animator.set_aiming(aiming)
				_step(animator, 1.5, skel)
				var what := "%s amb %s (apunta: %s)" % [role, weapon, aiming]
				var grip := Grip.hands(weapon)
				assert_true(_wrist_miss(animator, skel, "_r", grip["right"]).length() < 0.01, "%s: mà dreta al puny" % what)
				var miss := _wrist_miss(animator, skel, "_l", grip["left"])
				# A les armes llargues pot recular pel guardamà, però no apartar-se'n.
				var back := Grip.SLIDE_MAX + 0.02 if Grip.is_long(weapon) else 0.02
				assert_true(Vector2(miss.x, miss.y).length() < 0.02 and miss.z > -0.02 and miss.z < back,
					"%s: la mà esquerra no és a l'arma (%s)" % [what, miss])
				if not Grip.is_long(weapon):
					for side: String in ["_r", "_l"]:
						var bend := _wrist_bend(skel, side)
						assert_true(bend < WRIST_LIMIT, "%s: canell%s doblegat %d graus" % [what, side, bend])
				if aiming:
					var barrel: Vector3 = -animator.weapon_node().transform.basis.z
					assert_true(barrel.z > 0.99, "%s: el canó mira endavant" % what)
					if not Grip.is_long(weapon):
						var eyes := skel.get_bone_global_pose(_bone(skel, "head")).origin.y
						var sights: float = animator.weapon_node().transform.origin.y + 0.06
						assert_true(absf(sights - eyes) < 0.09, "%s: la mira és a %.2f m dels ulls" % [what, sights - eyes])
		_free_npc(npc)


## El bat i la katana s'agafen amb dues mans, en guàrdia i durant tot el cop.
func test_bat_is_swung_with_both_hands() -> void:
	for role: StringName in [&"vandalo_bruto", &"infermera"]:
		var npc := _spawn_npc(role, role, &"bat_violencia")
		var animator = npc.animator()
		var skel := npc.modular_character().skeleton()
		animator.set_combat_ready(true)
		for weapon: StringName in ClubPoses.TWO_HANDED:
			animator.equip_weapon(weapon, &"melee")
			_step(animator, 1.0, skel)
			var grip := ClubPoses.grip(weapon)
			for swing in 3:
				# El primer tram és la guàrdia; els altres dos, un cop de cada mena.
				if swing > 0:
					animator.play_attack(&"melee", 1.0)
				for i in 19:
					_step(animator, 0.05, skel)
					var what := "%s amb %s (%d, %.2f)" % [role, weapon, swing, i * 0.05]
					for side: String in ["_r", "_l"]:
						var miss := _wrist_miss(animator, skel, side, grip["right" if side == "_r" else "left"]).length()
						assert_true(miss < 0.03, "%s: mà%s fora del mànec (%.3f m)" % [what, side, miss])
				_step(animator, 0.3, skel)
			var gap := _bone_gap(skel, "hand_l", "hand_r")
			assert_true(gap > 0.07 and gap < 0.16, "%s: una mà sobre l'altra (%.2f m)" % [weapon, gap])
		_free_npc(npc)


## La mà esquerra ha d'arribar al guardamà de les armes llargues, apuntant o no:
## abans el punt era massa lluny, el braç s'estirava del tot i quedava a l'aire.
func test_left_hand_holds_long_weapons() -> void:
	# Base del guardamà de cada model, en espai de l'arma.
	var undersides := {&"escopeta_rovell": 0.010, &"arc_voltage": -0.014}
	for role: StringName in [&"vandalo_guarda", &"infermera"]:
		for weapon: StringName in undersides:
			var npc := _spawn_npc(role, role, weapon)
			var animator = npc.animator()
			if animator == null:
				_free_npc(npc)
				continue
			var skel := npc.modular_character().skeleton()
			animator.equip_weapon(weapon, &"ranged")
			animator.set_combat_ready(true)
			for aiming: bool in [true, false]:
				animator.set_aiming(aiming)
				_step(animator, 1.5, skel)
				var inverse: Transform3D = animator.weapon_node().transform.affine_inverse()
				var what := "%s amb %s (apunta: %s)" % [role, weapon, aiming]
				var knuckles: Vector3 = inverse * skel.get_bone_global_pose(_bone(skel, "middle_01_l")).origin
				var gap: float = undersides[weapon] - knuckles.y
				assert_true(gap > 0.0 and gap < 0.05,
					"%s: el palmell toca la base del guardamà (%.3f m)" % [what, gap])
				assert_true(knuckles.z < -0.10 and knuckles.z > -0.22,
					"%s: la mà és sota el guardamà, no més enllà" % what)
				var tip: Vector3 = inverse * skel.get_bone_global_pose(_bone(skel, "middle_03_l")).origin
				assert_true(tip.y > undersides[weapon], "%s: els dits pugen pel costat" % what)
			_free_npc(npc)

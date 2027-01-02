extends SceneTree
## Simula la batalla de la Presa de debò, a l'escena de Zaragoza i sense ningú
## als comandaments: el jugador fa la ronda pels tres llocs i no mor. Amb
## `heroi=1` també abat l'enemic més proper cada pocs segons; sense, no dispara. Serveix per veure que tothom hi arriba, que ningú no s'encalla i que
## s'acaba. Cada 30 s de joc escriu on és cadascú.
##
##   godot --headless --fixed-fps 60 --path . --script res://tools/presa_batalla_check.gd -- cde|horda [flag=valor...] [segons=150] [heroi=1] [epica=1]
## Amb `epica=1`, el simulador també crida el tret orbital quan pot i obre les comportes defensant.

const TOUR: Array[Vector3] = [Vector3(46, 5.2, -20), Vector3(46, 5.2, -3), Vector3(10, 5.2, 7), Vector3(-15, 5.2, 6),
	Vector3(-28, 5.2, 5), Vector3(-42, 5.2, 4), Vector3(-45.3, 5.2, -6), Vector3(-45.3, 5.2, -15)]
const STOP_SECONDS := 15
const REPORT_SECONDS := 30
const GAME_LIMIT := 900
## Segons de rellotge: així no es queda mai penjada.
const REAL_LIMIT := 50.0
const LIMIT_KEY := "segons"
const HP := 100.0
const HERO_KEY := "heroi"
const HERO_SECONDS := 6
const HERO_RANGE := 16.0
## El que treu a un cap cada vegada: uns quaranta punts per segon.
const HERO_DUEL := 240.0

var _winner := ""


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var dialogue: Node = root.get_node("DialogueManager")
	var state: Node = root.get_node("GameState")
	state.start_new_character("Simulació", state.GENDER_MALE, {})
	state.first_mission = false
	dialogue.flags.clear()
	var limit := REAL_LIMIT
	var hero := false
	var epica := false
	var side := args[0] if not args.is_empty() else "cde"
	for flag in ["marxa_costat_fet", "marxa_costat_" + side, "marxa_riba_caigut", "marxa_riba_feta", "escaramussa_armada", "escaramussa_guanyada"]:
		dialogue.flags[flag] = true
	for pair in args.slice(1):
		var bits := pair.split("=")
		if bits[0] == HERO_KEY:
			hero = true
			continue
		if bits[0] == "epica":
			epica = true
			continue
		if bits[0] == LIMIT_KEY:
			limit = float(bits[1])
			continue
		dialogue.flags[bits[0]] = true if bits[1] == "1" else bits[1]
	var scene: Node = load("res://scenes/zaragoza.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	for i in 30:
		await physics_frame
	dialogue.set_flag("batalla_presa_armada", true)
	for i in 5:
		await physics_frame
	var battle: Node = scene.get_node("Gent").battle
	battle.finished.connect(func(winner: String) -> void: _winner = winner)
	var player := get_first_node_in_group("player") as Node3D
	var started := Time.get_ticks_msec()
	var t := 0
	# Mal que hauria rebut el jugador: serveix per comparar la dificultat dels dos bàndols.
	var hurt := 0.0
	while _winner.is_empty() and t < GAME_LIMIT and Time.get_ticks_msec() - started < limit * 1000.0:
		if t % STOP_SECONDS == 0:
			player.global_position = TOUR[(t / STOP_SECONDS) % TOUR.size()]
		for i in 60:
			await physics_frame
		t += 1
		if hero and t % HERO_SECONDS == 0:
			_hero_kill(player, side)
		if epica:
			# Def custom: the player calls it. At custom, el mirall el dispara sol en prendre el segon lloc.
			if t == 40 and side == "cde" and battle.has_method("orbital_ready") and battle.orbital_ready():
				battle.call_orbital()
				print("   EPICA: tret orbital cridat a t=%d" % t)
			if battle.has_method("gates_ready") and battle.gates_ready():
				battle.open_gates()
				print("   EPICA: comportes obertes a t=%d" % t)
		hurt += maxf(0.0, HP - state.health.current_hp())
		state.health.set_current_hp(HP)
		if t % REPORT_SECONDS == 0:
			_report(t, battle)
			print("   mal al jugador: %d (%.1f per minut)" % [hurt, hurt * 60.0 / t])
	print("FI: ", "guanya " + _winner if not _winner.is_empty() else "sense acabar", " · ", t, " s · mal al jugador ", int(hurt), " · baixes ",
		dialogue.flags.get("presa_baixes", 0), " · decisió ", dialogue.flags.get("presa_decisio", "pendent"),
		" · orbital ", dialogue.flags.get("orbital_tret_fet", false), " · comportes ", dialogue.flags.get("presa_comporta_oberta", false))
	quit()


func _hero_kill(player: Node3D, side: String) -> void:
	var target: Node3D = null
	for npc in get_nodes_in_group("npcs"):
		if npc.is_dead() or not npc.is_hostile() or npc.is_companion:
			continue
		var gap: float = npc.global_position.distance_to(player.global_position)
		if gap < (HERO_RANGE if target == null else target.global_position.distance_to(player.global_position)):
			target = npc
	if target != null:
		target.take_damage(Attribute.PLOM, HERO_DUEL if target.champion else 9999.0)


func _report(t: int, battle: Node) -> void:
	var boss := ""
	if battle.champion != null and is_instance_valid(battle.champion.npc):
		boss = " · cap %d %s" % [battle.champion.npc.health.current_hp(), _spot(battle.champion.npc)]
	print("t=%d onada=%s resistència=%s · amics %d (+%d) enemics %d (+%d) · baixes %s/%s%s" % [t, battle.get("wave_index"),
		battle.front.integrity.values().map(func(v: float) -> int: return int(v)), battle.friends.size(),
		battle.reserve.size() + battle.friend_queue.size(), battle.foes.size(), battle.foe_queue.size(),
		root.get_node("DialogueManager").flags.get("presa_baixes", 0), root.get_node("DialogueManager").flags.get("presa_baixes_enemigues", 0), boss])
	print("   metralladora: ràfegues ", battle.works.gun._bursts, " servida ", battle.works.gun.is_manned())
	print("   enemics ", " ".join(battle.foes.map(func(row: Dictionary) -> String: return String(row["post"]).left(1) + _spot(row["npc"]) if is_instance_valid(row["npc"]) else "")))
	print("   amics ", " ".join(battle.friends.map(func(row: Dictionary) -> String: return String(row["post"]).left(1) + _spot(row["npc"]) if is_instance_valid(row["npc"]) else "")))


func _spot(npc: Node3D) -> String:
	return "(%d,%.1f,%d)" % [npc.global_position.x, npc.global_position.y, npc.global_position.z]

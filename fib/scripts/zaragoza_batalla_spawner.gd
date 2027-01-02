extends Node3D
## La guerra de l'Ebre a Zaragoza: la inspecció de la presa, la riba nord (`RibaNord`) i el campament de la
## Horda (`HordaCamp`), l'escaramussa del Puente de Piedra, la riba enemiga (`WarOccupation`), la batalla i el que en queda. Aquí només es decideix què
## hi ha segons els flags; la batalla la porta `PresaBattle` i les
## escaramusses, `WarSkirmish`. Tot reacciona en calent: quan l'oficial dona
## el senyal, la batalla comença allà mateix. Vegeu [[Missions principals]].

const NpcFactoryScript := preload("res://scripts/npc_factory.gd")

const ARMED_FLAG := "batalla_presa_armada"
const RESOLVED_FLAG := "batalla_presa_resolta"
const SABOTAGE_FLAG := "comporta_sabotejada"
const DECISION_FLAG := "presa_decisio"
const DECISION_DONE_FLAG := "presa_decisio_feta"
const BROKEN := "trencada"
## Relació que es perd amb tots dos quan la presa peta.
const BROKEN_RELATION := -40
## El que es guanya amb els teus i es perd amb els altres per haver-hi lluitat i guanyat.
const VICTORY_RELATION := 25
const ENEMY_RELATION := -25
const FACTIONS := {"cde": Faction.CONFEDERACIO_EBRE, "horda": Faction.SEGONA_GRAN_HORDA}
## Decisions que pren qui guanya sense el jugador.
const WINNER_DECISION := {"cde": "assemblea", "horda": "tribut"}
const CHRONICLES := {"assemblea": &"presa_cde", "tribut": &"presa_horda", "trencada": &"presa_trencada",
	"comuna": &"presa_comuna", "purga": &"presa_purga"}
## Destí de la Capitana, si l'has vençut: `executada`, `presonera` o `lliure`.
const CAPTAIN_FLAG := "gascon_desti"
const CAPTAIN_SPEED := 2.2
const SIEGE_BRIDGE := [
	[Vector3(44.0, 5.1, -12.5), Vector3(48.0, 5.1, -13.5)],
	[Vector3(48.2, 5.1, -20.0)],
	[Vector3(44.0, 5.1, -21.5)],
	[Vector3(44.5, 5.1, -29.0), Vector3(47.5, 5.1, -29.5)],
	[Vector3(48.0, 5.1, -36.5)],
	[Vector3(44.0, 5.1, -37.0)],
	[Vector3(46.0, 5.1, -41.0), Vector3(46.0, 5.1, -47.0)],
	[Vector3(48.0, 5.1, -44.0)],
]
const SKIRMISH_FRIENDS := {"cde": [Vector3(44.6, 5.1, 9.2), Vector3(47.4, 5.1, 8.8), Vector3(49.6, 5.1, 7.6), Vector3(41.0, 5.1, 9.2)],
	"horda": [Vector3(46.0, 5.1, -62.0), Vector3(48.4, 5.1, -63.5), Vector3(44.0, 5.1, -64.5), Vector3(46.6, 5.1, -66.0)]}

var a_poc_a_poc := false
var terreny: Node
var battle: PresaBattle
var works: PresaFieldworks
var officer: NPC
var wall: NorthWall
var riba: RibaNord
var camp: HordaCamp
var occupation: WarOccupation
var _north_gun: WarMachineGun
var _skirmish: WarSkirmish


static func supports_for(flags: Dictionary, side: String) -> int:
	return PresaForces.supports_for(flags, side)


func _ready() -> void:
	DialogueManager.flag_changed.connect(_on_flag_changed)
	_place_panels()
	wall = NorthWall.new()
	add_child(wall)
	_place_works()
	_place_riba()
	_place_camp()
	_place_skirmish()
	_refresh_officer()
	_place_gangway()
	_occupy(false)
	_rescue_vehicles()
	if _on(RESOLVED_FLAG):
		_aftermath()
	elif _on(ARMED_FLAG):
		_start_battle.call_deferred()


func _on(flag: String) -> bool:
	return bool(DialogueManager.get_flag(flag, false))


func _side() -> String:
	return PresaForces.player_side(DialogueManager.flags)


func _on_flag_changed(flag: String, _value: Variant) -> void:
	match flag:
		"marxa_costat_fet":
			_place_works()
			_place_riba.call_deferred()
			_refresh_officer.call_deferred()
		EbreFront.FALLEN:
			_rescue_vehicles.call_deferred()
			_occupy.call_deferred(true)
		EbreFront.SKIRMISH_ARMED:
			_settle_in.call_deferred()
		EbreFront.SKIRMISH_WON:
			_place_gangway.call_deferred()
			_occupy.call_deferred(true)
			if camp != null and _side() == PresaForces.SIDE_HORDA:
				camp.muster.call_deferred(true)
		CAPTAIN_FLAG:
			_settle_captain.call_deferred()
		ARMED_FLAG:
			_start_battle.call_deferred()
		DECISION_DONE_FLAG:
			_aftermath.call_deferred()


## Els quadres de les comportes i el de la sala de turbines: s'hi inspecciona,
## s'hi sabota i, al final, s'hi decideix.
func _place_panels() -> void:
	for i in PresaGround.GATE_PANELS.size():
		DialoguePoint.place(self, PresaGround.GATE_PANELS[i], "Quadre de comportes [E]",
			&"presa_comportes", {"flag": DECISION_DONE_FLAG, "value": false})
	DialoguePoint.place(self, PresaGround.MAIN_PANEL, "Quadre general de la presa [E]", &"presa_quadre")


## Des que hi ha bàndols, la Confederació fortifica la riba; quan cau el control, la Horda fa el mateix a l'altra.
func _place_works() -> void:
	if works == null and (_on("marxa_costat_fet") or _on(ARMED_FLAG)):
		works = PresaFieldworks.new()
		add_child(works)
	if works != null and EbreFront.camp_raised(DialogueManager.flags) and not _on(RESOLVED_FLAG):
		works.raise_camp()


# --- La riba nord ------------------------------------------------------------

func _place_riba() -> void:
	if riba != null or not _on(EbreFront.ARMED) or EbreFront.control_fallen(DialogueManager.flags):
		return
	riba = RibaNord.new()
	riba.wall = wall
	riba.horda = _side() == PresaForces.SIDE_HORDA
	add_child(riba)


func _place_camp() -> void:
	if camp != null or not EbreFront.camp_raised(DialogueManager.flags):
		return
	camp = HordaCamp.new()
	add_child(camp)
	if _side() == PresaForces.SIDE_HORDA and _on(EbreFront.SKIRMISH_WON) and not _on(RESOLVED_FLAG):
		camp.muster(false)


## Han passat unes hores (amb la pantalla en negre): el campament ja és dret i els uns i els altres són al pont.
func _settle_in() -> void:
	if riba != null:
		riba.queue_free()
		riba = null
	if occupation != null:
		occupation.dismiss()
		occupation.queue_free()
		occupation = null
	wall.open()
	_place_works()
	_place_camp()
	_place_skirmish()
	if officer != null and not officer.is_dead() and _side() == PresaForces.SIDE_HORDA:
		officer.global_position = PresaGround.OFFICER_HORDA
		officer.patrol_route = [PresaGround.OFFICER_HORDA]
	_occupy(false)
	_rescue_vehicles()


## Posa a cada riba qui la guarda segons el moment. Amb `walking`, els nous hi arriben a peu, des del campament o
## de la ciutat. Un cop sona la sirena, tot això passa a mans de `PresaBattle`.
func _occupy(walking: bool) -> void:
	var flags: Dictionary = DialogueManager.flags
	if not _on("marxa_costat_fet") or not EbreFront.control_fallen(flags) or _on(ARMED_FLAG) or _on(RESOLVED_FLAG):
		return
	var defends := _side() == PresaForces.SIDE_CDE
	var early := not EbreFront.camp_raised(flags)
	# Amb la Horda, fins que no hi ha campament la ciutat encara no s'ha mogut.
	if early and not defends:
		return
	var won := _on(EbreFront.SKIRMISH_WON)
	if occupation == null:
		occupation = WarOccupation.new()
		occupation.team = &"horda" if defends else &"cde"
		occupation.field = WarBanks.NORTH_FIELD if defends else WarBanks.SOUTH_FIELD
		occupation.ground = WarBanks.NORTH_GROUND if defends else WarBanks.SOUTH_GROUND
		occupation.sources = WarBanks.north_sources(early) if defends else WarBanks.south_sources()
		add_child(occupation)
		if early:
			occupation.hold(WarBanks.north_bank_early(), walking)
			if riba != null:
				occupation.adopt(riba.raiders())
			return
		if defends:
			occupation.hold(WarBanks.north_camp(), false)
			_north_gun = WarMachineGun.place(works, WarBanks.NORTH_GUN, 0.0)
			occupation.add_gun(_north_gun, &"pistola_plom")
			occupation.add_gun(WarSniper.perch(works, PresaGround.NORTH_TOWER, 0.0, PresaGround.NORTH_DECK), &"mauser_m43")
			occupation.add_gun(WarSniper.perch(works, WarBanks.NORTH_TOWER_WEST, 0.0, PresaGround.NORTH_DECK), &"mauser_m43")
		else:
			occupation.hold(WarBanks.south_bank(flags, PresaForces.POST_HALL), false)
			occupation.add_gun(works.gun, &"pistola_plom")
			for post: StringName in works.towers:
				occupation.add_gun(works.towers[post], &"mauser_m43")
	if won:
		if defends:
			occupation.hold(WarBanks.north_bank(), walking)
		else:
			for post: StringName in [PresaForces.POST_BRIDGE, PresaForces.POST_GATES]:
				occupation.hold(WarBanks.south_bank(flags, post), walking)
		occupation.open_fire(WarOccupation.GRACE if walking else WarOccupation.GRACE_LOADED)


## Sona la sirena: qui guardava la riba passa a l'atac, o deixa el lloc a la guarnició, que són els mateixos.
func _hand_over() -> void:
	if occupation == null:
		return
	var left := occupation.dismiss()
	if battle is PresaDefence:
		if is_instance_valid(_north_gun):
			_north_gun.queue_free()
		for npc in left:
			# Els de dins del campament són els mateixos que hi posa `PresaRaids`.
			if npc.global_position.z < WarBanks.CAMP_Z:
				npc.queue_free()
			else:
				(battle as PresaDefence).vanguard.append(npc)
	else:
		for npc in left:
			npc.queue_free()


func _rescue_vehicles() -> void:
	if EbreVehicles.rescue() > 0:
		_tell("HAN PORTAT EL TEU VEHICLE A L'ALJAFERÍA", "quest")


func _place_skirmish() -> void:
	if not _on(EbreFront.SKIRMISH_ARMED) or has_node("Escaramussa_escaramussa_pont"):
		return
	var cde := _side() == PresaForces.SIDE_CDE
	var enemy: StringName = &"horda" if cde else &"cde"
	var rows: Array = []
	for route: Array in SIEGE_BRIDGE:
		rows.append({"kind": enemy, "ruta": route, "gir": PI})
	var friends: Array = (SKIRMISH_FRIENDS[_side()] as Array).map(func(at: Vector3) -> Dictionary:
		return {"kind": &"cde" if cde else &"horda", "pos": at})
	_skirmish = WarSkirmish.place(self, {
		"id": "escaramussa_pont", "arma": "escaramussa_armada", "guanyada": "escaramussa_guanyada",
		"enemics": rows, "aliats": friends,
	}, terreny)


## Un cop perdut o guanyat el pont, la Horda busca l'altre pas: l'endemà hi ha un empostissat a la resclosa.
func _place_gangway() -> void:
	if _on("escaramussa_guanyada") and not has_node("Empostissat"):
		add_child(SiegeGangway.new())


# --- L'oficial ---------------------------------------------------------------

func _refresh_officer() -> void:
	if officer != null or not _on("marxa_costat_fet"):
		return
	var cde := _side() == PresaForces.SIDE_CDE
	officer = NpcFactoryScript.spawn(self, {
		"id": "OficialPresa",
		"display_name": "Capitana Gascón" if cde else "Capatàs Rejón",
		"model_id": &"capitana_presa" if cde else &"capatas_horda",
		"dialogue_id": &"presa_oficial" if cde else &"presa_capatas",
		"persistent_id": &"presa_oficial" if cde else &"presa_capatas",
		"death_flag": &"presa_oficial_mort",
		"position": PresaGround.OFFICER_CDE if cde else (PresaGround.OFFICER_HORDA if EbreFront.camp_raised(DialogueManager.flags)
			else PresaGround.OFFICER_HORDA_ROAD),
		"yaw": PI, "sleeps_at_night": false, "panic_immune": true,
		"combat_weapon": &"pistola_plom" if cde else &"bat_violencia", "max_hp": 220.0,
	})


# --- La batalla --------------------------------------------------------------

func _start_battle() -> void:
	if battle != null or _on(RESOLVED_FLAG) or not is_inside_tree():
		return
	if officer != null and not officer.is_dead():
		officer.make_companion(&"player", true)
		if _side() == PresaForces.SIDE_CDE:
			officer.companion_post = PresaGround.stand(PresaForces.POST_HALL, 5)
	_place_works()
	battle = PresaDefence.new() if _side() == PresaForces.SIDE_CDE else PresaAssault.new()
	battle.name = "BatallaPresa"
	battle.setup(DialogueManager.flags, officer, works)
	battle.finished.connect(_on_battle_finished)
	if battle is PresaAssault:
		(battle as PresaAssault).camp = camp
	_hand_over()
	add_child(battle)
	# Els que van guanyar el pont amb el jugador també hi lluiten: cap no es queda mirant.
	if _skirmish != null:
		for npc in _skirmish.allies:
			if is_instance_valid(npc) and not npc.is_dead():
				battle.enlist(npc)


func _on_battle_finished(winner: String) -> void:
	var won := winner == _side()
	DialogueManager.set_flag("batalla_%s_guanyada" % winner, true)
	DialogueManager.set_flag("batalla_presa_guanyada" if won else "batalla_presa_perduda", true)
	DialogueManager.set_flag(RESOLVED_FLAG, true)
	if won:
		for side: String in FACTIONS:
			GameState.change_faction_relation(FACTIONS[side], VICTORY_RELATION if side == winner else ENEMY_RELATION)
	_tell("LA PRESA ÉS VOSTRA" if won else "S'HA PERDUT LA PRESA", "quest" if won else "damage")
	if won and _on("presa_turbines_rebentades"):
		# L'últim recurs té preu: sense turbines no hi ha res a repartir.
		_tell("LES TURBINES HAN PETAT: NO QUEDA RES A DECIDIR.", "damage")
		_break_dam()
	elif _on(SABOTAGE_FLAG):
		_break_dam()
	elif not won:
		# Ho decideix qui ha guanyat, i el jugador se n'assabenta.
		_decide(WINNER_DECISION[winner])


## Les càrregues dels quadres fan la seva feina quan algú vol fer anar l'aigua.
func _break_dam() -> void:
	SoundCues.notify(self, "Les comportes peten", PresaGround.centre(PresaForces.POST_GATES))
	AudioDirector.play_impact(&"metal", PresaGround.centre(PresaForces.POST_GATES))
	for faction: StringName in [Faction.CONFEDERACIO_EBRE, Faction.SEGONA_GRAN_HORDA]:
		GameState.change_faction_relation(faction, BROKEN_RELATION)
	_decide(BROKEN)


func _decide(decision: String) -> void:
	DialogueManager.set_flag(DECISION_FLAG, decision)
	DialogueManager.set_flag(DECISION_DONE_FLAG, true)
	DialogueManager.request_epilogue(CHRONICLES[decision])


## Què se n'ha fet, de la Capitana. Ho tria el jugador quan la té agenollada davant.
func _settle_captain() -> void:
	var captain: NPC = battle.captain if battle is PresaAssault else null
	if captain == null or not is_instance_valid(captain) or captain.is_dead():
		return
	match String(DialogueManager.get_flag(CAPTAIN_FLAG, "")):
		"executada":
			captain.die()
		"lliure":
			captain.animator().set_stance(&"")
			captain.dialogue_id = &""
			captain.gather_at(PresaGround.CITY_ROAD[PresaForces.POST_HALL][0], [], CAPTAIN_SPEED, 2.0)
		"presonera":
			captain.dialogue_id = &"gascon_presonera"


func _aftermath() -> void:
	if not _on(DECISION_DONE_FLAG) or has_node("Despres"):
		return
	var after := PresaAftermath.new()
	after.name = "Despres"
	after.decision = String(DialogueManager.get_flag(DECISION_FLAG, ""))
	after.winner = PresaForces.SIDE_CDE if _on("batalla_cde_guanyada") else PresaForces.SIDE_HORDA
	add_child(after)


func _tell(text: String, kind: String) -> void:
	var hud := get_tree().get_first_node_in_group("hud") if is_inside_tree() else null
	if hud != null and hud.has_method("show_feedback"):
		hud.call("show_feedback", text, kind)

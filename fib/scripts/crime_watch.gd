class_name CrimeWatch
extends RefCounted
## Qui ha vist què: decideix si una agressió del jugador té testimonis i, si en
## té, l'apunta a `GameState.crimes` i abaixa la relació amb la facció.
##
## La víctima d'una agressió és testimoni mentre visqui: si mor sense que ningú
## més ho hagi vist, ningú no ho sabrà mai.

## Distància a què un membre de la facció pot veure el crim.
const WITNESS_RANGE := 30.0


## El jugador ataca `victim`, que no l'havia atacat abans.
static func report_assault(victim: NPC) -> void:
	if not _counts(victim) or victim.crime_victim:
		return
	victim.crime_victim = true
	var authority := victim.faction_guard or victim.attack_flag != &""
	var points := CrimeLog.GUARD_ASSAULT_POINTS if authority else CrimeLog.ASSAULT_POINTS
	victim.crime_untold = 0.0 if has_witness(victim) else points
	_record(victim, points, CrimeLog.ASSAULT_RELATION)


## El jugador ha matat `victim`.
static func report_death(victim: NPC) -> void:
	# Matar algú que t'ha atacat pel seu compte és defensa pròpia; un guàrdia
	# que et busca, no.
	if not _counts(victim) or not (victim.crime_victim or victim._hostile_by_faction):
		return
	if has_witness(victim):
		_record(victim, CrimeLog.MURDER_POINTS, CrimeLog.MURDER_RELATION)
	elif victim.crime_untold > 0.0:
		GameState.crimes.add(victim.faction, -victim.crime_untold)
		GameState.change_faction_relation(victim.faction, -CrimeLog.ASSAULT_RELATION)


## Cert si algú altre de la facció veu el jugador ara mateix.
static func has_witness(victim: NPC) -> bool:
	for node in victim.get_tree().get_nodes_in_group("npcs"):
		var npc := node as NPC
		if npc == null or npc == victim or npc.faction != victim.faction or npc.is_dead() \
				or npc.is_away() or npc.is_sleeping() or npc.is_companion:
			continue
		if npc.global_position.distance_to(victim.global_position) <= WITNESS_RANGE \
				and npc.has_line_of_sight_to_player():
			return true
	return false


## Ha complert un encàrrec per a algú de la facció: li ho tenen en compte.
static func report_favour(faction: StringName) -> void:
	if faction == &"":
		return
	GameState.change_faction_relation(faction, CrimeLog.FAVOUR_RELATION)
	if GameState.crimes.points(faction) > 0.0:
		GameState.crimes.add(faction, -minf(CrimeLog.FAVOUR_POINTS,
			GameState.crimes.points(faction)))


static func _counts(victim: NPC) -> bool:
	# Les batalles de missió i un poble sense llei no deixen crims a perseguir.
	return victim.faction != &"" and not victim.relentless and not victim.is_companion \
		and victim.is_inside_tree() and not GameState.first_mission \
		and not (victim.faction == &"raso" and bool(DialogueManager.get_flag("anarquia_raso", false)))


static func _record(victim: NPC, points: float, relation: int) -> void:
	var was_wanted: bool = GameState.crimes.is_wanted(victim.faction)
	GameState.crimes.add(victim.faction, points)
	GameState.change_faction_relation(victim.faction, relation)
	var hud := victim.get_tree().get_first_node_in_group("hud")
	if hud == null or not hud.has_method("show_feedback"):
		return
	var place := Faction.display_name(victim.faction).to_upper()
	if GameState.crimes.is_wanted(victim.faction) and not was_wanted:
		hud.show_feedback("ET BUSQUEN · %s" % place, "damage")
	elif not was_wanted:
		hud.show_feedback("HO RECORDARAN · %s" % place, "damage")

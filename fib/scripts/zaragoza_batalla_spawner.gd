extends Node3D
## La guerra a Zaragoza: l'escaramussa del Puente de Piedra i la batalla de
## la Presa. Els bàndols i els suports surten dels flags de les trames
## anteriors (govern d'El Raso, peça orbital, audiències, gesta): el jugador
## hi és una peça més, no el general. Vegeu [[Missions principals]].

var a_poc_a_poc := false
var terreny: Node

const NpcFactoryScript := preload("res://scripts/npc_factory.gd")
const EncounterScript := preload("res://scripts/assault_encounter.gd")

const BRIDGE_POS := Vector3(46.0, 3.0, -26.0)
const PRESA_POS := Vector3(-48.0, 5.0, -26.0)


static func supports_for(flags: Dictionary, side: String) -> int:
	var n := 2
	var govern := String(flags.get("govern_raso", ""))
	if side == "cde":
		if govern == "carlos":
			n += 2
		elif govern == "garcia":
			n += 1
		if bool(flags.get("orbital_tecnat_actiu", false)):
			n += 2
		elif bool(flags.get("tecnat_audiencia_feta", false)):
			n += 1
		if bool(flags.get("terra_lliure_exposada", false)):
			n += 1
		if bool(flags.get("barons_compte_gran", false)):
			n += 1
	else:
		if govern == "vandalo":
			n += 2
		if bool(flags.get("audiencia_gran_matador", false)):
			n += 2
		if bool(flags.get("audiencia_vicari", false)):
			n += 1
		if bool(flags.get("matador_domina_vicari", false)) \
				or bool(flags.get("vicari_domina_matador", false)):
			n += 1
	return n


func _flag(flag: String) -> Variant:
	var dm := get_node_or_null("/root/DialogueManager")
	return dm.call("get_flag", flag, false) if dm != null else false


func _ready() -> void:
	var side := "horda" if bool(_flag("marxa_costat_horda")) else "cde"
	if bool(_flag("escaramussa_armada")) and not bool(_flag("escaramussa_guanyada")):
		_spawn_fight(&"escaramussa_pont", side, BRIDGE_POS, 3, 1,
			"escaramussa_en_curs", "escaramussa_guanyada")
	if bool(_flag("batalla_presa_armada")) and not bool(_flag("batalla_presa_guanyada")):
		var flags := {}
		var dm := get_node_or_null("/root/DialogueManager")
		if dm != null:
			flags = (dm.get("flags") as Dictionary).duplicate()
		_spawn_fight(&"batalla_presa", side, PRESA_POS, 4,
			supports_for(flags, side), "batalla_presa_en_curs",
			"batalla_presa_guanyada", true)
	elif bool(_flag("marxa_costat_fet")) or bool(_flag("batalla_presa_guanyada")):
		_spawn_oficial()


func _spawn_oficial() -> NPC:
	var npc: NPC = NpcFactoryScript.spawn(self, {
		"id": "OficialPresa", "display_name": "Oficial de la Presa",
		"model_id": &"guarda", "dialogue_id": &"presa_oficial",
		"faction": &"confederacio_ebre" if not bool(_flag("marxa_costat_horda")) else &"segona_gran_horda",
		"persistent_id": &"presa_oficial", "death_flag": &"presa_oficial_mort",
		"position": PRESA_POS, "yaw": PI, "sleeps_at_night": false,
		"patrol_route": [], "patrol_speed": 0.0,
	})
	_settle(npc)
	return npc


func _spawn_fight(encounter_id: StringName, side: String, center: Vector3,
		enemy_count: int, companion_count: int, in_progress: String,
		victory: String, with_oficial := false) -> void:
	var encounter: AssaultEncounter = EncounterScript.new()
	encounter.configure(encounter_id, &"player", &"enemy",
		StringName(in_progress), StringName(victory))
	add_child(encounter)
	var enemy_side := "horda" if side == "cde" else "cde"
	for i in range(enemy_count):
		var pos := center + Vector3(float(i % 2) * 8.0 - 4.0, 0.0,
			float(i - enemy_count / 2) * 6.0)
		var npc := _spawn_fighter(encounter_id, i, enemy_side, pos, false)
		if npc != null and not npc.spawn_as_corpse:
			encounter.track_enemy(npc)
	for i in range(companion_count):
		var pos := center + Vector3(float(i % 3) * 3.0 - 3.0, 0.0, 4.0)
		var npc := _spawn_fighter(encounter_id, 10 + i, side, pos, true)
		if npc != null and not npc.spawn_as_corpse:
			encounter.track_companion(npc, false)
	if with_oficial:
		var oficial := _spawn_oficial()
		if oficial != null and not oficial.spawn_as_corpse:
			encounter.track_companion(oficial, true)
			encounter.set_primary_companion(oficial, PRESA_POS, PI)
	encounter.connect("victory", _on_fight_victory.bind(side, victory))
	encounter.begin()


func _spawn_fighter(prefix: StringName, index: int, side: String,
		pos: Vector3, friendly: bool) -> NPC:
	var is_cde := side == "cde"
	var npc: NPC = NpcFactoryScript.spawn(self, {
		"id": "%s_%d" % [prefix, index],
		"display_name": "Guàrdia de la CdE" if is_cde else "Raider de la Horda",
		"model_id": &"guarda" if is_cde else &"vandalo_bruto",
		"dialogue_id": &"" if friendly else &"",
		"faction": &"confederacio_ebre" if is_cde else &"segona_gran_horda",
		"persistent_id": StringName("%s_%s_%d" % [prefix, side, index]),
		"death_flag": StringName("%s_%s_%d_mort" % [prefix, side, index]),
		"max_hp": 140.0, "attack_damage": 12.0, "attack_cooldown": 1.3,
		"chase_speed": 4.2, "sleeps_at_night": false,
		"patrol_route": [], "patrol_speed": 0.0,
		"position": pos, "yaw": float(index) * 0.7,
	})
	_settle(npc)
	return npc


func _settle(npc: Node) -> void:
	if terreny != null and npc != null and terreny.has_method("assenta_un"):
		terreny.call("assenta_un", npc)


func _on_fight_victory(_encounter, side: String, victory_flag: String) -> void:
	if victory_flag != "batalla_presa_guanyada":
		return
	var dm := get_node_or_null("/root/DialogueManager")
	if dm == null:
		return
	dm.call("set_flag", "batalla_cde_guanyada" if side == "cde" else "batalla_horda_guanyada", true)

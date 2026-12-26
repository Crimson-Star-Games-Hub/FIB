extends Node3D
## Els **quatre vàndalos vius** del camp: el vigilant de la torre, en Javier
## (el líder), el brètol del clos i el químic del tugurio.
##
## Tots són `NPC` modulars amb perfils propis (`vandalo_guarda`,
## `vandalo_lider`, `vandalo_bruto`, `vandalo_quimic`). El vigilant de la torre
## i en Javier tenen diàleg (`vandal_guarda` i `vandal_lider`); el vigilant dona
## el permís de pas (`camp_permis_pas`) que obre la porta de fusta del camp i,
## quan el jugador s'hi acosta amb la porta tancada, el seu diàleg s'inicia
## automàticament (`camp_gate.gd`). El brètol i el químic encara no tenen diàleg.
##
## Durant l'assalt del camí d'en Carlos (`assalt_camp_en_curs`), els quatre
## vàndalos es tornen hostils i el jugador rep tres guàrdies del Raso com a
## acompanyants (`AssaultEncounter`). En guanyar-se'l camp queda buit
## (`assalt_camp_guanyat`).

const TERRAIN_SCRIPT := preload("res://scripts/camp_terrain.gd")
const INTERIOR := preload("res://scripts/camp_interior.gd")
const PERIMETER := preload("res://scripts/camp_perimeter.gd")
const AssaultEncounterScript := preload("res://scripts/assault_encounter.gd")
const NpcPersistenceScript := preload("res://scripts/npc_persistence.gd")

const FACTION := &"vandalo"
const GUARD_ROLE := &"vandalo_guarda"
const LEADER_ROLE := &"vandalo_lider"
const BRUTE_ROLE := &"vandalo_bruto"
const CHEMIST_ROLE := &"vandalo_quimic"
const EXPECTED_COUNT := 4

const ASSAULT_IN_PROGRESS_FLAG := &"assalt_camp_en_curs"
const ASSAULT_VICTORY_FLAG := &"assalt_camp_guanyat"

const TOWER_GUARD_XZ := Vector2(6.15, 12.95)
const TOWER_GUARD_Y := 4.595
const LEADER_XZ := Vector2(-0.5, -24.95)
const LEADER_Y := 0.275
const BRUTE_POS := Vector3(6.4, 0.0, -7.0)
const PIT_FACE_TARGET := Vector3(11.5, 0.0, -7.0)

## Zones de l'entrada on apareixen els guàrdies del Raso durant l'assalt.
const ASSAULT_COMPANION_SPAWNS := [
	Vector3(-2.1, 0.0, 49.5), Vector3(-4.2, 0.0, 49.9), Vector3(-1.9, 0.0, 47.8),
]
## Durant l'assalt el vigilant baixa de la torre i defensa la porta des del
## terra, perquè el combat cos a cos no quedi encallat a la plataforma.
const ASSAULT_TOWER_GUARD_POS := Vector3(4.5, 0.0, 14.5)

## Perfils dels quatre vàndalos.
const ROSTER := [
	{
		"id": "GuardaTorre", "role": GUARD_ROLE, "name": "Vàndal vigilant",
		"max_hp": 150.0, "kind": &"guarda", "dialogue": &"vandal_guarda",
		"damage": 10.0, "cooldown": 1.2, "speed": 3.0,
		"persistent_id": &"camp_vigilant", "death_flag": &"vandal_vigilant_mort",
	},
	{
		"id": "Lider", "role": LEADER_ROLE, "name": "Javier",
		"max_hp": 200.0, "kind": &"lider", "dialogue": &"vandal_lider",
		"damage": 14.0, "cooldown": 1.0, "speed": 3.4,
		"persistent_id": &"javier", "death_flag": &"javier_mort",
	},
	{
		"id": "Bruto", "role": BRUTE_ROLE, "name": "Vàndal brètol",
		"max_hp": 170.0, "kind": &"bruto", "dialogue": &"",
		"damage": 16.0, "cooldown": 1.1, "speed": 3.3,
		"persistent_id": &"camp_bruto", "death_flag": &"vandal_bruto_mort",
	},
	{
		"id": "Quimic", "role": CHEMIST_ROLE, "name": "Vàndal químic",
		"max_hp": 115.0, "kind": &"quimic", "dialogue": &"",
		"damage": 9.0, "cooldown": 1.2, "speed": 3.1,
		"persistent_id": &"camp_quimic", "death_flag": &"vandal_quimic_mort",
	},
]

var _npcs: Array[NPC] = []
var _assault_active := false


func _ready() -> void:
	add_to_group("vandal_spawner")
	var dm := _dialogue_manager()
	var assault_won := dm != null and bool(dm.get_flag(String(ASSAULT_VICTORY_FLAG), false))
	var assault_active := dm != null \
		and bool(dm.get_flag(String(ASSAULT_IN_PROGRESS_FLAG), false)) \
		and not assault_won
	_assault_active = assault_active
	var javier_is_leader := dm != null and String(dm.get_flag("govern_raso", "")) == "vandalo"
	var encounter = null
	if assault_active:
		encounter = AssaultEncounterScript.new()
		encounter.name = "AssaultCampEncounter"
		encounter.configure(&"assalt_camp", &"raso", &"vandalo",
			ASSAULT_IN_PROGRESS_FLAG, ASSAULT_VICTORY_FLAG)
		add_child(encounter)
	var gs := get_node_or_null("/root/GameState")
	for cfg in ROSTER:
		if javier_is_leader and String(cfg["kind"]) == "lider":
			continue
		# Si el camp ja ha estat destruït però no hi ha registre de mort (p.
		# ex. final automàtic de Carlos), no s'ha de recrear ningú viu.
		if assault_won and gs != null and gs.has_method("is_enemy_dead"):
			var pid: StringName = cfg.get("persistent_id", &"")
			if not bool(gs.call("is_enemy_dead", pid)):
				continue
		var npc := _spawn_vandal(cfg)
		if npc == null:
			continue
		if assault_won and not npc.spawn_as_corpse:
			continue
		if assault_active and encounter != null and not npc.spawn_as_corpse:
			encounter.track_enemy(npc)
	if assault_active and encounter != null:
		_spawn_assault_companions(encounter)
		encounter.begin()


static func _face_yaw(from: Vector3, to: Vector3) -> float:
	# Els NPC miren cap a -Z local: per encarar-se a `to` cal girar el vector
	# (from - to) amb atan2(x, z).
	return atan2(from.x - to.x, from.z - to.z)


func _spawn_vandal(cfg: Dictionary) -> NPC:
	var kind := StringName(String(cfg["kind"]))
	var pos := Vector3.ZERO
	var yaw := 0.0
	match kind:
		&"guarda":
			if _assault_active:
				pos = Vector3(ASSAULT_TOWER_GUARD_POS.x,
					TERRAIN_SCRIPT.height(ASSAULT_TOWER_GUARD_POS.x, ASSAULT_TOWER_GUARD_POS.z) + 0.05,
					ASSAULT_TOWER_GUARD_POS.z)
			else:
				pos = Vector3(TOWER_GUARD_XZ.x, TERRAIN_SCRIPT.height(TOWER_GUARD_XZ.x, TOWER_GUARD_XZ.y)
					+ TOWER_GUARD_Y, TOWER_GUARD_XZ.y)
			yaw = PI  # mira cap al sud, per on arriba el jugador
		&"lider":
			pos = Vector3(LEADER_XZ.x, TERRAIN_SCRIPT.height(LEADER_XZ.x, LEADER_XZ.y) + LEADER_Y,
				LEADER_XZ.y)
			yaw = PI  # mira cap al sud, des de la tarima
		&"bruto":
			pos = BRUTE_POS
			pos.y = TERRAIN_SCRIPT.height(pos.x, pos.z) + 0.02
			yaw = _face_yaw(pos, PIT_FACE_TARGET)
		&"quimic":
			var p := INTERIOR.local_to_world(INTERIOR.DRUG_SHACK_POS, INTERIOR.DRUG_SHACK_YAW,
				INTERIOR.DRUG_NPC_LOCAL)
			pos = Vector3(p.x, TERRAIN_SCRIPT.height(p.x, p.z) + 0.02, p.z)
			var table := INTERIOR.local_to_world(INTERIOR.DRUG_SHACK_POS, INTERIOR.DRUG_SHACK_YAW,
				INTERIOR.DRUG_TABLE_LOCAL)
			yaw = _face_yaw(pos, table)
	var npc := NPC.new()
	npc.name = String(cfg["id"])
	npc.display_name = String(cfg["name"])
	npc.model_id = StringName(String(cfg["role"]))
	npc.dialogue_id = StringName(String(cfg["dialogue"]))
	npc.faction = FACTION
	npc.faction_guard = true
	npc.max_hp = float(cfg["max_hp"])
	npc.attack_damage = float(cfg["damage"])
	npc.attack_cooldown = float(cfg["cooldown"])
	npc.chase_speed = float(cfg["speed"])
	npc.sleeps_at_night = false
	npc.patrol_route = []
	npc.patrol_speed = 0.0
	npc.patrol_wait = 999.0
	# El vigilant és dalt la torre: ha de poder parlar amb el jugador des de
	# la porta (a uns 7-8 m horitzontals) per donar-li el permís de pas.
	npc.detection_radius = 8.5 if kind == &"guarda" else 4.0
	if kind == &"guarda":
		npc.ranged_hit_chance = 0.72
	npc.position = pos
	npc.rotation.y = yaw
	npc.persistent_id = cfg.get("persistent_id", &"")
	npc.death_flag = cfg.get("death_flag", &"")
	npc.add_to_group("vandals")
	npc.set_meta(&"camp_role", kind)
	npc.set_meta(&"tower_guard", kind == &"guarda")
	npc.set_meta(&"leader", kind == &"lider")
	var gs := get_node_or_null("/root/GameState")
	var scene_path := NpcPersistenceScript.scene_path_for(self)
	if NpcPersistenceScript.apply(npc, gs, scene_path) == "absent":
		npc.free()
		return null
	add_child(npc)
	_npcs.append(npc)
	return npc


## Crea els tres guàrdies del Raso que acompanyen el jugador a l'assalt del
## camp (reutilitzant exactament el mateix sistema que l'assalt de l'Ajuntament,
## però amb els papers intercanviats).
func _spawn_assault_companions(encounter) -> void:
	var specs := [
		{
			"id": "GuardaRasoA", "role": &"guarda_vip", "name": "Guàrdia del Raso",
			"hp": 145.0, "dmg": 12.0, "cooldown": 1.1, "speed": 3.6,
			"weapon": &"pistola_plom",
		},
		{
			"id": "GuardaRasoB", "role": &"guarda", "name": "Guàrdia del Raso",
			"hp": 140.0, "dmg": 13.0, "cooldown": 1.05, "speed": 3.6,
			"weapon": &"bat_violencia",
		},
		{
			"id": "GuardaRasoC", "role": &"guarda_despatx", "name": "Guàrdia del Raso",
			"hp": 135.0, "dmg": 10.0, "cooldown": 1.2, "speed": 3.5,
			"weapon": &"pistola_casolana",
		},
	]
	for i in range(specs.size()):
		var spec: Dictionary = specs[i] as Dictionary
		var spawn: Vector3 = ASSAULT_COMPANION_SPAWNS[i % ASSAULT_COMPANION_SPAWNS.size()]
		var npc := NPC.new()
		npc.name = String(spec["id"])
		npc.display_name = String(spec["name"])
		npc.model_id = StringName(String(spec["role"]))
		npc.faction = &"raso"
		npc.combat_weapon = StringName(String(spec["weapon"]))
		npc.max_hp = float(spec["hp"])
		npc.attack_damage = float(spec["dmg"])
		npc.attack_cooldown = float(spec["cooldown"])
		npc.chase_speed = float(spec["speed"])
		npc.sleeps_at_night = false
		npc.patrol_route = []
		npc.patrol_speed = 0.0
		npc.position = Vector3(spawn.x, TERRAIN_SCRIPT.height(spawn.x, spawn.z) + 0.05, spawn.z)
		npc.rotation.y = 0.0
		add_child(npc)
		encounter.track_companion(npc, false)


## Nombre de vàndalos vius instanciats (4 en mode normal).
func spawned_count() -> int:
	return _npcs.size()


func vandal_nodes() -> Array[NPC]:
	return _npcs.duplicate()


func _dialogue_manager() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("DialogueManager")

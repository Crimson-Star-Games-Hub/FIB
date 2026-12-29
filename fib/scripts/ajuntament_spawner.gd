extends Node3D
## NPCs de l'Ajuntament de El Raso.
##
## A la planta baixa hi ha un guàrdia que vigila el vestíbul; a la planta de
## dalt de tot (3a planta, Y = 11,4) hi ha:
##   - **L'Alcalde**, dret darrere del seu despatx, presidint la sala.
##   - **Carlos**, el seu guardaespaldes personal, custodiant l'escala que hi
##     puja. Quan el jugador s'hi acosta li diu que l'Alcalde l'està esperant.
##   - Un **guàrdia del despatx**, a l'entrada de la sala de l'Alcalde.
##
## Tots pertanyen a la facció **El Raso**: si el jugador n'ataca un, els
## guàrdies de la facció que el vegin es tornen hostils (vegeu
## `scripts/faction_alert.gd`). A més, atacar l'Alcalde o qualsevol dels seus
## guàrdies activa el flag persistent `alcalde_atacat`, que fa que el sergent
## de la façana exigeixi deixar les armes abans de deixar entrar al jugador
## (vegeu `scripts/door.gd` i `dialogues/sargento.json`).

## Posició de la planta tercera: 3 * FLOOR_H.
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const TOP_FLOOR_Y := 11.4
const AssaultEncounterScript := preload("res://scripts/assault_encounter.gd")
const NpcPersistenceScript := preload("res://scripts/npc_persistence.gd")
## Flags de l'assalt de Successió (camí d'en Javier).
const ASSAULT_IN_PROGRESS_FLAG := &"assalt_ajuntament_en_curs"
const ASSAULT_VICTORY_FLAG := &"assalt_ajuntament_guanyat"
## Suport opcional del Doctor Garcia al camí d'en Javier: en guanyar l'assalt
## et cura les ferides (a més dels dos kits que dona al diàleg).
const DOCTOR_SUPPORT_FLAG := &"successio_garcia_suport_vandals"
const DOCTOR_SUPPORT_HEAL := 40.0
## Conseqüència de l'assalt dels Vàndalos: el Sargento que custodiava la façana
## de l'Ajuntament hi cau mort. Es desa com a enemic persistent a l'escena
## d'El Raso (on és el seu lloc) perquè el seu cadàver hi sigui saquejable.
const SARGENTO_PERSISTENT_ID := &"sargento"
const SARGENTO_DEATH_FLAG := &"sargento_mort"
static var RASO_SCENE_PATH: String = SceneTransitionsScript.scene_path("raso")
const SARGENTO_POST_POSITION := Vector3(16.5, 0.1, -29.5)
const SARGENTO_POST_YAW := PI
## Posicions d'arribada dels acompanyants vàndalos a la planta baixa.
const ASSAULT_COMPANION_SPAWNS := [
	Vector3(0.0, 0.2, 6.4), Vector3(-1.4, 0.2, 6.6), Vector3(1.4, 0.2, 6.6),
]

const FACTION := &"raso"
const FACTION_GUARDS: Array[String] = [
	"Carlos",
	"Guàrdia del vestíbul",
	"Guàrdia del despatx",
]
## Flag persistent que marca que el jugador ha agredit l'Alcalde o un dels
## seus homes. El sergent de la façana el consulta abans de deixar entrar.
const ATTACK_FLAG := &"alcalde_atacat"
## Flag persistent que marca que el jugador s'ha enfrontat al sergent. En
## entrar a l'Ajuntament, tots els seus ocupants el reben com a hostil.
const HOSTILE_FLAG := &"sargento_enfrontat"
## Flag persistent que marca que l'Alcalde ha marxat de l'Ajuntament. Quan és
## actiu, el spawner ja no el crea.
const MAYOR_LEFT_FLAG := &"alcalde_marxat"
## En el camí del Rector Andrés, si Carlos accepta exiliar-se, deixa el seu
## lloc de la planta tercera i ja no es torna a instanciar viu.
const CARLOS_EXILED_FLAG := &"successio_andres_carlos_exiliat"
## Flag que demana que l'Alcalde marxi: DialogueManager hi arma un termini
## d'un dia de joc complet (`alcalde_sortida_objectiu_h`) i només en complir-lo
## activa `alcalde_marxat`. Sortir de l'Ajuntament no l'avança.
const MAYOR_LEAVING_FLAG := &"alcalde_sortida_pendent"
## Flag que marca que el termini de la missió ha vençut i l'Alcalde ja ha
## enviat un dels seus guardes a l'Inhibidor.
const MAYOR_SENT_GUARD_FLAG := &"alcalde_guardia_enviat"
## La missió de l'Alcalde: si venç el termini, ell envia un guarda a fer feina.
const MAIN_QUEST := &"despertar"
## Vaines que porta el cadàver de l'Alcalde (la resta d'humans normals en porten 4-15).
const MAYOR_VAINES_DROP := 250
## L'Alcalde no dorm mai i els guàrdies vetllen: cap dels quatre no va a casa
## seva de nit. La resta de l'edifici es queda sense ningú a dormir.
const NON_SLEEPERS: Array[String] = [
	"Alcalde", "Carlos", "Guàrdia del vestíbul", "Guàrdia del despatx",
]

# [nom, model_id, posició, gir, id persistent]
# L'id persistent fa que, si l'NPC mor, en tornar a l'Ajuntament no revisqui:
# es reconstrueix el cadàver amb el seu botí.
const NPCS: Array = [
	# Planta baixa: el guàrdia del vestíbul, mirant la porta principal.
	["Guàrdia del vestíbul", "guarda_despatx", Vector3(3.6, 0.2, 5.4), PI,
		&"ajuntament_guarda_vestibul"],
	# Planta de dalt de tot.
	["Alcalde", "alcalde", Vector3(2.0, TOP_FLOOR_Y, -8.35), PI, &"ajuntament_alcalde"],
	# En Carlos planta cara a l'escala que puja a l'última planta.
	["Carlos", "carlos", Vector3(-7.9, TOP_FLOOR_Y, -4.7), PI, &"ajuntament_carlos"],
	# Guàrdia a l'entrada del despatx de l'Alcalde.
	["Guàrdia del despatx", "guarda_vip", Vector3(6.0, TOP_FLOOR_Y, -4.7), PI,
		&"ajuntament_guarda_despatx"],
]

## Ids de diàleg de cada NPC.
const DIALOGUE_IDS := {
	"Guàrdia del vestíbul": &"guarda_ajuntament",
	"Alcalde": &"alcalde",
	"Carlos": &"carlos",
	"Guàrdia del despatx": &"guarda_ajuntament",
}

## Línies que diuen en acostar-s'hi el jugador (subtítol automàtic).
const PROXIMITY_LINES := {
	"Carlos": "L'Alcalde t'està esperant.",
}
## Diferència vertical màxima entre el jugador i en Carlos perquè dispari
## l'avís. Ha d'estar pujant el darrer tram de l'escala, no al replà de sota,
## on la seva àrea de detecció pot arribar a través del forjat.
const CARLOS_PROXIMITY_MAX_HEIGHT := 2.4


func _ready() -> void:
	var dm := _dialogue_manager()
	var gs := get_node_or_null("/root/GameState")
	var mayor_left := _resolve_mayor_departure(dm)
	var hostile := dm != null and bool(dm.get_flag(String(HOSTILE_FLAG), false))
	var assault_won := dm != null and bool(dm.get_flag(String(ASSAULT_VICTORY_FLAG), false))
	var assault_active := dm != null \
		and bool(dm.get_flag(String(ASSAULT_IN_PROGRESS_FLAG), false)) \
		and not assault_won
	var encounter = null
	if assault_active:
		encounter = AssaultEncounterScript.new()
		encounter.name = "AssaultEncounter"
		encounter.configure(&"assalt_ajuntament", &"vandalo", &"raso",
			ASSAULT_IN_PROGRESS_FLAG, ASSAULT_VICTORY_FLAG)
		add_child(encounter)
		encounter.victory.connect(_on_assault_victory_sargento)
		if dm != null and bool(dm.get_flag(String(DOCTOR_SUPPORT_FLAG), false)):
			encounter.victory.connect(_on_assault_victory_doctor_support)
	_connect_quest_events()
	for cfg in NPCS:
		var npc_name := String(cfg[0])
		var persistent_id: StringName = cfg[4] if cfg.size() > 4 else &""
		# Si ja havia mort en una visita anterior, no torna a aparèixer viu:
		# es reconstrueix com a cadàver (amb el botí desat) al lloc on va caure.
		var dead_record: Dictionary = {}
		if gs != null and persistent_id != &"" and gs.has_method("get_dead_enemy"):
			dead_record = gs.get_dead_enemy(persistent_id)
		# L'Alcalde ha marxat mentre el jugador era fora: no es crea. Si va
		# morir, però, el seu cadàver persistent sí que s'ha de reconstruir
		# (si no, el botí i el cos desapareixerien en tornar).
		if npc_name == "Alcalde" and mayor_left and dead_record.is_empty():
			continue
		if npc_name == "Carlos" and dead_record.is_empty() and dm != null \
				and bool(dm.get_flag(String(CARLOS_EXILED_FLAG), false)):
			continue
		var npc := NPC.new()
		npc.display_name = npc_name
		npc.model_id = StringName(cfg[1])
		npc.dialogue_id = DIALOGUE_IDS.get(npc_name, &"")
		npc.position = cfg[2]
		npc.rotation.y = float(cfg[3])
		npc.persistent_id = persistent_id
		if not dead_record.is_empty():
			npc.spawn_as_corpse = true
			npc.position = dead_record.get("position", cfg[2]) as Vector3
			npc.rotation.y = float(dead_record.get("yaw", cfg[3]))
		npc.faction = FACTION
		npc.faction_guard = FACTION_GUARDS.has(npc_name)
		npc.sleeps_at_night = not NON_SLEEPERS.has(npc_name)
		# Atacar qualsevol d'ells queda registrat entre escenes.
		npc.attack_flag = ATTACK_FLAG
		if npc_name == "Alcalde":
			npc.death_flag = &"alcalde_mort"
		elif npc_name == "Carlos":
			npc.death_flag = &"carlos_mort"
		# En Carlos dona l'avís de l'escala en apropar-s'hi el jugador, però
		# només quan ja puja el darrer tram (no des del replà inferior). Si
		# l'Alcalde ja no hi és, l'avís ha de ser un altre.
		if PROXIMITY_LINES.has(npc_name):
			var line := String(PROXIMITY_LINES[npc_name])
			if npc_name == "Carlos" and mayor_left:
				line = "L'Alcalde ha marxat."
			npc.proximity_line = line
			npc.proximity_speaker = npc_name
			npc.proximity_max_height_diff = CARLOS_PROXIMITY_MAX_HEIGHT
		# L'Alcalde és un home gran i perillós: més resistència i mal que un NPC
		# corrent si el jugador tria atacar-lo.
		if npc_name == "Alcalde":
			npc.max_hp = 160.0
			npc.attack_damage = 13.0
			npc.attack_cooldown = 1.25
			npc.chase_speed = 2.4
			npc.vaines_drop = MAYOR_VAINES_DROP
		# Es queden quiets al seu lloc (l'Alcalde al despatx, Carlos a l'escala
		# i els guàrdies a les seves posicions).
		npc.patrol_route = [cfg[2]]
		npc.patrol_speed = 0.0
		npc.patrol_wait = 999.0
		add_child(npc)
		# Si el jugador ha decidit enfrontar-se al sergent, en entrar a
		# l'Ajuntament tots els ocupants ja el reben atacant (els morts no).
		if hostile and not npc.spawn_as_corpse:
			npc.make_hostile()
		# Durant l'assalt de Successió, els ocupants vius són els enemics de
		# l'encontre i els Vándalos entren amb el jugador com a acompanyants.
		if assault_active and encounter != null and not npc.spawn_as_corpse:
			encounter.track_enemy(npc)
	if assault_active and encounter != null:
		_spawn_assault_companions(encounter)
		var javier: NPC = encounter.primary_companion as NPC
		encounter.set_primary_companion(javier, Vector3(2.0, TOP_FLOOR_Y, -8.0), PI)
		encounter.begin()
	elif assault_won:
		_spawn_vandal_leader()


## El Doctor Garcia compleix la seva paraula: en acabar l'assalt amb èxit,
## cura les ferides del jugador (fins a `DOCTOR_SUPPORT_HEAL` PV).
func _on_assault_victory_doctor_support(_encounter) -> void:
	if not is_inside_tree():
		return
	var gs := get_node_or_null("/root/GameState")
	if gs == null or not gs.has_method("heal"):
		return
	var healed := float(gs.call("heal", DOCTOR_SUPPORT_HEAL))
	if healed <= 0.0:
		return
	var dm := _dialogue_manager()
	if dm != null and dm.has_signal("rewards_received"):
		dm.emit_signal("rewards_received", [{"kind": "heal", "amount": roundi(healed)}])


## En guanyar l'assalt de l'Ajuntament, el Sargento de la façana també hi ha
## caigut: s'activa el flag de mort i es deixa el seu cadàver persistent al
## seu lloc d'El Raso (sense sobreescriure'l si ja havia mort abans).
func _on_assault_victory_sargento(_encounter) -> void:
	if not is_inside_tree():
		return
	var dm := _dialogue_manager()
	if dm != null and dm.has_method("set_flag"):
		dm.set_flag(String(SARGENTO_DEATH_FLAG), true)
	var gs := get_node_or_null("/root/GameState")
	if gs == null or not gs.has_method("mark_enemy_dead"):
		return
	if gs.has_method("is_enemy_dead") \
			and bool(gs.call("is_enemy_dead", SARGENTO_PERSISTENT_ID)):
		return
	gs.call("mark_enemy_dead", SARGENTO_PERSISTENT_ID,
		SARGENTO_POST_POSITION, SARGENTO_POST_YAW, RASO_SCENE_PATH)


## Crea els tres acompanyants vàndalos de l'assalt: Javier (essencial), el
## brètol i el químic. El vigilant de la torre es queda al camp.
func _spawn_assault_companions(encounter) -> void:
	var specs := [
		{
			"id": "Javier", "role": &"vandalo_lider", "name": "Javier",
			"dialogue": &"vandal_lider", "hp": 200.0, "dmg": 14.0,
			"cooldown": 1.0, "speed": 3.6, "essential": false,
			"persistent_id": &"javier", "death_flag": &"javier_mort",
		},
		{
			"id": "Bruto", "role": &"vandalo_bruto", "name": "Vàndal brètol",
			"dialogue": &"", "hp": 170.0, "dmg": 16.0,
			"cooldown": 1.15, "speed": 3.4, "essential": false,
			"persistent_id": &"camp_bruto", "death_flag": &"vandal_bruto_mort",
		},
		{
			"id": "Quimic", "role": &"vandalo_quimic", "name": "Vàndal químic",
			"dialogue": &"", "hp": 115.0, "dmg": 10.0,
			"cooldown": 1.2, "speed": 3.3, "essential": false,
			"persistent_id": &"camp_quimic", "death_flag": &"vandal_quimic_mort",
		},
	]
	var gs := get_node_or_null("/root/GameState")
	var scene_path := NpcPersistenceScript.scene_path_for(self)
	for i in range(specs.size()):
		var spec: Dictionary = specs[i] as Dictionary
		var npc := NPC.new()
		npc.name = String(spec["id"])
		npc.display_name = String(spec["name"])
		npc.model_id = StringName(String(spec["role"]))
		npc.dialogue_id = StringName(String(spec["dialogue"]))
		npc.faction = &"vandalo"
		npc.persistent_id = StringName(String(spec["persistent_id"]))
		npc.death_flag = StringName(String(spec["death_flag"]))
		npc.max_hp = float(spec["hp"])
		npc.attack_damage = float(spec["dmg"])
		npc.attack_cooldown = float(spec["cooldown"])
		npc.chase_speed = float(spec["speed"])
		npc.sleeps_at_night = false
		npc.patrol_route = []
		npc.patrol_speed = 0.0
		npc.position = ASSAULT_COMPANION_SPAWNS[i % ASSAULT_COMPANION_SPAWNS.size()]
		npc.rotation.y = 0.0
		var state := NpcPersistenceScript.apply(npc, gs, scene_path)
		if state == "absent":
			npc.free()
			continue
		add_child(npc)
		if state == "corpse":
			continue
		encounter.track_companion(npc, false)
		if String(spec["id"]) == "Javier":
			encounter.primary_companion = npc


## Quan l'assalt ja s'ha guanyat, en Javier és a l'Ajuntament com a nou home
## fort del poble i hi espera el diàleg final de Successió.
func _spawn_vandal_leader() -> void:
	var javier := NPC.new()
	javier.name = "Javier"
	javier.display_name = "Javier"
	javier.model_id = &"vandalo_lider"
	javier.dialogue_id = &"vandal_lider"
	javier.faction = &"vandalo"
	javier.persistent_id = &"javier"
	javier.death_flag = &"javier_mort"
	javier.max_hp = 200.0
	javier.sleeps_at_night = false
	javier.patrol_route = []
	javier.patrol_speed = 0.0
	javier.position = Vector3(2.0, TOP_FLOOR_Y, -8.0)
	javier.rotation.y = PI
	var gs := get_node_or_null("/root/GameState")
	var scene_path := NpcPersistenceScript.scene_path_for(self)
	if NpcPersistenceScript.apply(javier, gs, scene_path) == "absent":
		javier.free()
		return
	add_child(javier)


## Decideix si l'Alcalde ja ha de ser fora abans de crear els NPCs. El termini
## d'un dia de joc el porta `DialogueManager`; aquí només es consulta si ja ha
## marxat, sense avançar mai la sortida pel fet de ser fora de l'escena.
func _resolve_mayor_departure(dm: Node) -> bool:
	if dm == null:
		return false
	if dm.has_method("resolve_mayor_departure"):
		return bool(dm.call("resolve_mayor_departure"))
	return bool(dm.get_flag(String(MAYOR_LEFT_FLAG), false))


## Si el termini de la missió de l'Alcalde venç mentre el jugador és dins
## l'Ajuntament, l'Alcalde continua a l'escena fins que passi el dia de marge:
## `set_flag` del pendent arma el compte enrere de 24 h a DialogueManager.
func _connect_quest_events() -> void:
	var qm := get_node_or_null("/root/QuestManager")
	if qm == null or not qm.has_signal("quest_failed"):
		return
	if not qm.quest_failed.is_connected(_on_quest_failed):
		qm.quest_failed.connect(_on_quest_failed)


func _on_quest_failed(quest_id: StringName) -> void:
	if quest_id != MAIN_QUEST:
		return
	var dm := _dialogue_manager()
	if dm != null:
		dm.set_flag(String(MAYOR_LEAVING_FLAG), true)


func _dialogue_manager() -> Node:
	return get_node_or_null("/root/DialogueManager")

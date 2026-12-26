extends Node3D
## Supervivents genèrics que es reparteixen per **El Raso** exterior.
##
## El poble ja té els seus edificis i el loot, però fins ara era un decorat buit:
## aquest spawner hi posa gent corrent que va fent la seva (una dona gran que
## volta la plaça, una dona que espera l'autobús, un pescador al mercat, un
## saquejador, un treballador del polígon, un jove del carrer i un guàrdia
## municipal). Els noms són castellans perquè El Raso és a Múrcia.
##
## Tots són NPC de la classe `NPC` (detecció de proximitat, prompt «Parlar [E]»,
## patrulla i clips Idle/Walk) amb personatges modulars realistes de
## MakeHuman/MPFB2 + Blender (`assets/models/characters/base_male.glb` o
## `base_female.glb` segons el rol) i roba de `ClothingLibrary`. Els diàlegs són curts i genèrics: no
## depenen de missions i es poden repetir. Comparteixen diàleg per arquetip
## (`raso_vei` per a les dues veïnes) per no duplicar textos.
##
## Les rutes eviten els edificis, els cotxes i els contenidors: van per voreres,
## la plaça i l'esplanada. Si s'afegeix mobiliari nou, cal revisar-les.
##
## Tots pertanyen a la facció **El Raso**. Si el jugador n'ataca un, els
## guàrdies de la facció que el vegin es tornen hostils (vegeu
## `scripts/faction_alert.gd`). Per posar-hi un guàrdia nou, afegiu el seu nom
## a `FACTION_GUARDS`.
##
## El **Sargento** fa de porter de l'Ajuntament: si el jugador ha agredit
## l'Alcalde o els seus guàrdies (flag `alcalde_atacat`), la porta de
## l'Ajuntament el fa parlar per obligar-lo a deixar les armes abans d'entrar.
## Si s'hi nega, es torna hostil i l'Ajuntament sencer el rep atacant.
##
## Tots els NPCs tenen `persistent_id` i `NpcPersistence`: si moren, el cadàver
## queda a l'escena i no tornen a aparèixer vius. Els que també surten a
## l'església (Pilar i els fidels) comparteixen el mateix id amb aquell spawner.

const CommunityScript := preload("res://scripts/raso_community.gd")
const RanchScript := preload("res://scripts/raso_ranch.gd")
const NpcPersistenceScript := preload("res://scripts/npc_persistence.gd")

## Facció comuna de tots els NPC del poble.
const FACTION := &"raso"
## Noms dels NPCs que fan de guàrdia dins la facció.
const FACTION_GUARDS: Array[String] = ["Sargento"]
## Flags persistents que s'activen quan el jugador ataca un NPC concret.
## Atacar el sergent també deixa l'Ajuntament en alerta per a la propera entrada.
const ATTACK_FLAGS := {
	"Sargento": &"sargento_enfrontat",
}
## Ids persistents i flags de mort dels personatges únics (font única a
## `RasoCommunity` perquè les cases comparteixin els mateixos ids).
const PERSISTENT_IDS := CommunityScript.UNIQUE_PERSISTENT_IDS
const DEATH_FLAGS := CommunityScript.UNIQUE_DEATH_FLAGS

## Casa de cada veí (`house_registry.gd`). Quan es fa fosc hi caminen i
## desapareixen; de matí hi tornen a aparèixer. Les coordenades de la porta
## viuen al registre central perquè coincideixin amb la porta funcional que
## genera `raso_world.gd`.
const HOMES := {
	"Remedios": &"remedios",
	"Gabriel": &"gabriel",
	"Roque": &"roque",
	"Pilar": &"pilar",
	"Toño": &"tono",
	"Joaquín": &"joaquin",
}
## Els guàrdies no dormen de moment.
const NON_SLEEPERS: Array[String] = ["Sargento", "Vigilante de Carreteres"]

# [nom, model_id, dialogue_id, posició, gir, ruta, velocitat, espera]
const NPCS: Array = [
	# Remedios volta pel costat oest de la font, a la Plaça Major.
	["Remedios", "raso_veina", "raso_vei", Vector3(-15.0, 0.1, 3.0), PI * 0.5,
		[Vector3(-15.0, 0.1, 3.0), Vector3(-15.0, 0.1, -10.0)], 0.65, 2.4],
	# Pilar espera l'autobús que no passa mai, mirant el Carrer Major; a les
	# hores de pregària també va a l'església (vegeu `RasoCommunity`).
	["Pilar", "raso_veina", "pilar", Vector3(-8.8, 0.1, 49.8), PI * 0.5,
		[Vector3(-8.8, 0.1, 49.8)], 0.0, 999.0],
	# Joaquín vigila el que queda del mercat de la vella gasolinera.
	["Joaquín", "raso_pescador", "raso_pescador", Vector3(44.0, 0.1, 30.0), PI,
		[Vector3(44.0, 0.1, 30.0), Vector3(44.0, 0.1, 35.0)], 0.8, 1.8],
	# Roque ressegueix la banda est de la plaça buscant maleters.
	["Roque", "raso_saunquejador", "raso_saunquejador", Vector3(20.0, 0.1, -8.0), 0.0,
		[Vector3(20.0, 0.1, -8.0), Vector3(20.0, 0.1, 4.0)], 1.1, 1.2],
	# Toño camina per l'esplanada de les fàbriques.
	["Toño", "raso_treballador", "raso_treballador", Vector3(4.0, 0.1, 68.0), -PI * 0.5,
		[Vector3(4.0, 0.1, 68.0), Vector3(14.0, 0.1, 72.0)], 0.9, 2.0],
	# Gabriel, nascut després del virus, creua el Carrer Major cap al mercat.
	["Gabriel", "raso_jove", "raso_jove", Vector3(6.0, 0.1, 14.0), PI,
		[Vector3(6.0, 0.1, 14.0), Vector3(6.0, 0.1, 30.0)], 1.5, 1.0],
	# El sargento municipal vigila la façana de l'Ajuntament sense entrar-hi.
	# Queda a prop de la porta per fer el control d'armes si cal.
	["Sargento", "guarda", "sargento", Vector3(16.5, 0.1, -29.5), PI,
		[Vector3(16.5, 0.1, -29.5), Vector3(21.5, 0.1, -29.5)], 0.6, 2.5],
	# Vigilant del control de la carretera de Ciudad Caos (a llevant del polígon).
	["Vigilante de Carreteres", "guarda", "caos_control", Vector3(75.0, 0.1, 80.3), 0.0,
		[Vector3(75.0, 0.1, 80.3)], 0.0, 999.0],
]


func _ready() -> void:
	var gs := get_node_or_null("/root/GameState")
	var scene_path := NpcPersistenceScript.scene_path_for(self)
	# Mentre dura l'assemblea de Successió a l'església, els fidels també són
	# fora del carrer a qualsevol hora (no només a les hores de pregària).
	var church_absence := CommunityScript.church_absence_hours()
	for cfg in NPCS:
		var npc := NPC.new()
		var npc_name := String(cfg[0])
		npc.display_name = npc_name
		npc.model_id = StringName(cfg[1])
		npc.dialogue_id = StringName(cfg[2])
		npc.faction = FACTION
		npc.faction_guard = FACTION_GUARDS.has(npc_name)
		npc.attack_flag = ATTACK_FLAGS.get(npc_name, &"")
		npc.persistent_id = PERSISTENT_IDS.get(npc_name, &"")
		npc.death_flag = DEATH_FLAGS.get(npc_name, &"")
		npc.position = cfg[3]
		npc.rotation.y = float(cfg[4])
		# Les rutes són constants compartides: se'n copia una per NPC perquè
		# cada un la pugui modificar (mort, conversa, brot...).
		npc.patrol_route = (cfg[5] as Array).duplicate()
		npc.patrol_speed = float(cfg[6])
		npc.patrol_wait = float(cfg[7])
		# Rutines de feina i franges quotidianes (mercat, església, plaça).
		npc.schedule = CommunityScript.work_routine_for(npc_name)
		# Rutina de nit: cada veí té la porta de casa seva; els guàrdies vetllen.
		npc.sleeps_at_night = not NON_SLEEPERS.has(npc_name)
		var home: Variant = HOMES.get(npc_name)
		if home is StringName:
			var door_home: Variant = HouseRegistry.home_door(home as StringName)
			if door_home is Vector3:
				npc.home_position = door_home
		# Els veïns únics que també van a l'església són fora del Raso durant
		# les hores de pregària (a l'interior del temple, vegeu
		# `esglesia_spawner.gd`).
		if CommunityScript.unique_name_visits_church(npc_name):
			npc.absence_hours = church_absence.duplicate(true)
		# El mercat de la vella gasolinera té horari: en Joaquín només hi és
		# dins les hores d'obertura i fora d'elles desapareix de l'escena.
		if npc_name == "Joaquín":
			npc.presence_hours = CommunityScript.MARKET_HOURS.duplicate(true)
		if NpcPersistenceScript.apply(npc, gs, scene_path) != "absent":
			add_child(npc)

	# Habitants genèrics: tots es diuen «Habitant del Raso» i tenen un aspecte
	# aleatori estable. Els que van a l'església desapareixen del Raso a les
	# hores de pregària; la resta passegen pel poble tot el dia. De nit, tots
	# van a dormir a les cases genèriques (`HouseRegistry.GENERIC_HOMES`).
	for raw in CommunityScript.HABITANTS:
		var cfg: Dictionary = raw as Dictionary
		var habitant_id := StringName(String(cfg.get("id", &"habitant")))
		var npc := NPC.new()
		npc.name = String(habitant_id)
		npc.display_name = CommunityScript.GENERIC_NAME
		npc.model_id = CommunityScript.GENERIC_MODEL
		npc.dialogue_id = CommunityScript.GENERIC_DIALOGUE
		npc.style_profile = CharacterStyleLibrary.habitant_profile(int(cfg.get("seed", 0)))
		npc.faction = FACTION
		npc.persistent_id = CommunityScript.habitant_persistent_id(habitant_id)
		npc.position = cfg.get("spawn", Vector3.ZERO)
		npc.rotation.y = float(cfg.get("yaw", 0.0))
		npc.patrol_route = (cfg.get("route", []) as Array).duplicate()
		npc.patrol_speed = float(cfg.get("speed", 0.9))
		npc.patrol_wait = float(cfg.get("wait", 2.0))
		npc.schedule = (cfg.get("schedule", []) as Array).duplicate(true)
		npc.sleeps_at_night = true
		var home_key: Variant = cfg.get("home", &"")
		if home_key is StringName:
			var generic_home: Variant = HouseRegistry.generic_home(home_key as StringName)
			if generic_home is Vector3:
				npc.home_position = generic_home
		if bool(cfg.get("goes_to_church", false)):
			npc.absence_hours = church_absence.duplicate(true)
		if NpcPersistenceScript.apply(npc, gs, scene_path) != "absent":
			add_child(npc)

	# Paco: NPC únic de la casa ranchera dels afores. Encara no té diàleg
	# (l'usuari l'escriurà més endavant), però ja és venedor directe: en prémer
	# [E] surt "Comprar [E]" i obre la botiga `paco` de `ShopManager`.
	var paco := NPC.new()
	paco.name = "Paco"
	paco.display_name = "Paco"
	paco.model_id = &"raso_rancher"
	paco.dialogue_id = &""
	paco.vendor_id = &"paco"
	paco.faction = FACTION
	paco.persistent_id = &"paco"
	paco.death_flag = &"paco_mort"
	paco.position = RanchScript.PACO_POSITION
	paco.rotation.y = RanchScript.PACO_YAW
	paco.patrol_route = [RanchScript.PACO_POSITION]
	paco.patrol_speed = 0.0
	paco.patrol_wait = 999.0
	paco.detection_radius = 4.0
	paco.schedule = CommunityScript.work_routine_for("Paco")
	# De nit plega la parada i se'n va a descansar a la casa ranxera; de matí
	# torna a la parada.
	paco.sleeps_at_night = true
	paco.home_position = RanchScript.PACO_HOME_POSITION
	if NpcPersistenceScript.apply(paco, gs, scene_path) != "absent":
		add_child(paco)

extends Node3D
## NPCs de l'**interior del Motel de El Raso**.
##
##   - **Elías**, el proxeneta extravagant i amo del motel, darrere del taulell
##     de la recepció. És qui encarrega el rescat de la María.
##   - **Jonatan**, el client borratxo que s'ha atrinxerat a l'habitació 3 amb
##     una pistola. El seu diàleg és sempre erràtic i lunàtic.
##   - **María**, la "noia estrella" d'en Elías, retinguda a l'habitació 3.
##
## Si la missió ja s'ha resolt en una visita anterior, en Jonatan no torna a
## aparèixer i la María surt a la recepció, alliberada. Les morts i els estats
## es recorden amb els flags de `DialogueManager`.

## Posició on apareix la María quan ja és lliure (recepció, prop del taulell).
const MARIA_FREED_POSITION := Vector3(-10.5, 0.2, 1.5)
const JONATAN_POSITION := Vector3(11.5, 0.2, 11.0)
const MARIA_POSITION := Vector3(11.5, 0.2, 8.4)
const ELIAS_POSITION := Vector3(-11.5, 0.2, -6.05)

## Si en Jonatan ha begut massa, pega més fort del normal. És un borratxo amb
## una pistola, no un soldat: molta amenaça però poca punteria.
const JONATAN_MAX_HP := 130.0
const JONATAN_GUN_DAMAGE := 15.0
const JONATAN_KNIFE_DAMAGE := 21.0

## Frase de proximitat de la María segons si encara és ostatge o ja és lliure.
const MARIA_HOSTAGE_LINE := "Si us plau... no el provoquis més."
const MARIA_FREED_LINE := "Gràcies... Ja puc tornar a la barra."

const NpcPersistenceScript := preload("res://scripts/npc_persistence.gd")

var elias: NPC
var jonatan: NPC
var maria: NPC


func _ready() -> void:
	var dm := get_node_or_null("/root/DialogueManager")
	var gs := get_node_or_null("/root/GameState")
	var scene_path := NpcPersistenceScript.scene_path_for(self)
	var jonatan_mort := dm != null and (
		bool(dm.get_flag("motel_jonatan_mort", false))
		or bool(dm.get_flag("motel_pagat", false))
		or bool(dm.get_flag("motel_executat", false))
	)
	var maria_alliberada := dm != null and bool(dm.get_flag("motel_maria_alliberada", false))

	elias = _make_npc("Elías", "elias", "elias", ELIAS_POSITION, PI)
	elias.proximity_line = "Ei! Tu! Sí, tu, el de la cara de problemes."
	elias.proximity_speaker = "Elías"
	elias.proximity_max_height_diff = 1.8
	elias.persistent_id = &"motel_elias"
	elias.death_flag = &"motel_elias_mort"
	# L'Elías és qui paga la recompensa del rescat i és darrere el taulell de
	# recepció: si el pànic per atacar en Jonatan el fes amagar, el jugador es
	# quedaria sense prompt ni diàleg per cobrar-la.
	elias.panic_immune = true
	if NpcPersistenceScript.apply(elias, gs, scene_path) != "absent":
		add_child(elias)

	if not jonatan_mort:
		jonatan = _make_npc("Jonatan", "jonatan", "jonatan", JONATAN_POSITION, 0.0)
		jonatan.max_hp = JONATAN_MAX_HP
		jonatan.attack_damage = JONATAN_GUN_DAMAGE
		jonatan.attack_cooldown = 1.1
		jonatan.chase_speed = 2.9
		jonatan.detection_radius = 4.5
		# Pistola a distància: apunta i dispara amb poca punteria (borratxo).
		jonatan.combat_weapon = &"pistola_plom"
		jonatan.ranged_attack_range = 12.0
		jonatan.ranged_hit_chance = 0.72
		jonatan.proximity_line = "Torna enrere! Tinc una pistola i molta set!"
		jonatan.proximity_speaker = "Jonatan"
		jonatan.proximity_max_height_diff = 1.8
		jonatan.persistent_id = &"motel_jonatan"
		jonatan.death_flag = &"motel_jonatan_mort_persistent"
		if NpcPersistenceScript.apply(jonatan, gs, scene_path) != "absent":
			add_child(jonatan)
		# Si el jugador va caure a la trampa del ganivet i va fugir, en tornar
		# el troba ja hostil amb el ganivet a la mà.
		if dm != null and bool(dm.get_flag("motel_traicio_fallida", false)):
			prepare_knife()
			jonatan.make_hostile()

	maria = _make_npc("María", "maria", "maria_motel",
		MARIA_FREED_POSITION if maria_alliberada else MARIA_POSITION, 0.0)
	maria.proximity_line = MARIA_FREED_LINE if maria_alliberada else MARIA_HOSTAGE_LINE
	maria.proximity_speaker = "María"
	maria.proximity_max_height_diff = 1.8
	maria.sleeps_at_night = false
	maria.persistent_id = &"motel_maria"
	maria.death_flag = &"motel_maria_morta"
	if NpcPersistenceScript.apply(maria, gs, scene_path) != "absent":
		add_child(maria)


func _make_npc(npc_name: String, model_id: StringName, dialogue_id: StringName,
		pos: Vector3, yaw: float) -> NPC:
	var npc := NPC.new()
	npc.name = npc_name
	npc.display_name = npc_name
	npc.model_id = model_id
	npc.dialogue_id = dialogue_id
	npc.position = pos
	npc.rotation.y = yaw
	npc.sleeps_at_night = false
	npc.patrol_route = [pos]
	npc.patrol_speed = 0.0
	npc.patrol_wait = 999.0
	return npc


## Actualitza la frase de proximitat de la María quan queda alliberada: ja no
## ha de demanar que no es provoqui en Jonatan (que és mort o se n'ha anat).
func mark_maria_freed() -> void:
	if maria == null or not is_instance_valid(maria):
		return
	maria.proximity_line = MARIA_FREED_LINE


## Converteix en Jonatan en el borratxo del ganivet: més mal i més ràpid.
## El crida el director del motel quan el jugador tria la traïció fallida.
func prepare_knife() -> void:
	if jonatan == null or not is_instance_valid(jonatan):
		return
	jonatan.attack_damage = JONATAN_KNIFE_DAMAGE
	jonatan.attack_cooldown = 0.78
	jonatan.chase_speed = 3.3
	jonatan.set_combat_weapon(&"ganivet")

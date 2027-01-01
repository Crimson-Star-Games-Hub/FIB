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

const NpcFactoryScript := preload("res://scripts/npc_factory.gd")

var elias: NPC
var jonatan: NPC
var maria: NPC


func _ready() -> void:
	var dm := get_node_or_null("/root/DialogueManager")
	var jonatan_mort := dm != null and (
		bool(dm.get_flag("motel_jonatan_mort", false))
		or bool(dm.get_flag("motel_pagat", false))
		or bool(dm.get_flag("motel_executat", false))
		or bool(dm.get_flag("motel_jonatan_marxa", false))
	)
	var maria_alliberada := dm != null and bool(dm.get_flag("motel_maria_alliberada", false))

	elias = NpcFactoryScript.spawn(self, {
		"id": "Elías", "display_name": "Elías",
		"model_id": &"elias", "dialogue_id": &"elias",
		"position": ELIAS_POSITION, "yaw": PI, "sleeps_at_night": false,
		"proximity_line": "Ei! Tu! Sí, tu, el de la cara de problemes.",
		"proximity_speaker": "Elías", "proximity_max_height_diff": 1.8,
		"persistent_id": &"motel_elias", "death_flag": &"motel_elias_mort",
		# L'Elías és qui paga la recompensa del rescat i és darrere el taulell de
		# recepció: si el pànic per atacar en Jonatan el fes amagar, el jugador es
		# quedaria sense prompt ni diàleg per cobrar-la.
		"panic_immune": true,
		# Si mor, les claus que encara no havia donat són al seu cadàver.
		"carried_items": _keys_left(),
	})

	if not jonatan_mort:
		jonatan = NpcFactoryScript.spawn(self, {
			"id": "Jonatan", "display_name": "Jonatan",
			"model_id": &"jonatan", "dialogue_id": &"jonatan",
			"position": JONATAN_POSITION, "yaw": 0.0, "sleeps_at_night": false,
			"max_hp": JONATAN_MAX_HP, "attack_damage": JONATAN_GUN_DAMAGE,
			"attack_cooldown": 1.1, "chase_speed": 4.5, "detection_radius": 4.5,
			# Pistola a distància: apunta i dispara amb poca punteria (borratxo).
			"combat_weapon": &"pistola_plom",
			"ranged_attack_range": 12.0, "ranged_hit_chance": 0.72,
			"proximity_line": "Torna enrere! Tinc una pistola i molta set!",
			"proximity_speaker": "Jonatan", "proximity_max_height_diff": 1.8,
			"persistent_id": &"motel_jonatan", "death_flag": &"motel_jonatan_mort_persistent",
		})
		# Si el jugador va caure a la trampa del ganivet i va fugir, en tornar
		# el troba ja hostil amb el ganivet a la mà.
		if jonatan != null and dm != null and bool(dm.get_flag("motel_traicio_fallida", false)):
			prepare_knife()
			jonatan.make_hostile()

	maria = NpcFactoryScript.spawn(self, {
		"id": "María", "display_name": "María",
		"model_id": &"maria", "dialogue_id": &"maria_motel",
		"position": MARIA_FREED_POSITION if maria_alliberada else MARIA_POSITION,
		"yaw": 0.0, "sleeps_at_night": false,
		"proximity_line": MARIA_FREED_LINE if maria_alliberada else MARIA_HOSTAGE_LINE,
		"proximity_speaker": "María", "proximity_max_height_diff": 1.8,
		"persistent_id": &"motel_maria", "death_flag": &"motel_maria_morta",
	})


## Claus que l'Elías encara té: les que el jugador no porta ni ha fet servir.
func _keys_left() -> Array:
	var out: Array = []
	for num in [3, MotelLayout.BUILD_ROOM]:
		var lock := MotelLocks.for_room(num)
		if lock.is_closed() and not lock.has_key():
			out.append(lock.key_item)
	return out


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
	jonatan.chase_speed = 4.9
	jonatan.set_combat_weapon(&"ganivet")

extends "res://scripts/npc_roster_spawner.gd"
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
## `scripts/faction_alert.gd`). Per posar-hi un guàrdia nou, la fitxa ha de dur
## `faction_guard` i `sleeps_at_night: false`.
##
## El **Sargento** fa de porter de l'Ajuntament: si el jugador ha agredit
## l'Alcalde o els seus guàrdies (flag `alcalde_atacat`), la porta de
## l'Ajuntament el fa parlar per obligar-lo a deixar les armes abans d'entrar.
## Si s'hi nega, es torna hostil i l'Ajuntament sencer el rep atacant.
##
## Tots els NPCs tenen `persistent_id` i persistència de mort: si moren, el cadàver
## queda a l'escena i no tornen a aparèixer vius. Els que també surten a
## l'església (Pilar i els fidels) comparteixen el mateix id amb aquell spawner.

const GovernmentScript := preload("res://scripts/raso_government.gd")
const CommunityScript := preload("res://scripts/raso_community.gd")
const RanchScript := preload("res://scripts/raso_ranch.gd")
## Facció comuna de tots els NPC del poble.
const FACTION := &"raso"

## Veïns únics. L'id persistent, el flag de mort, la rutina de feina i les
## visites a l'església surten de `RasoCommunity` segons el nom.
## `home` és la seva casa a `house_registry.gd`: quan es fa fosc hi caminen i
## desapareixen; de matí hi tornen a aparèixer.
const RESIDENTS: Array[Dictionary] = [
	# Remedios volta pel costat oest de la font, a la Plaça Major.
	{
		"display_name": "Remedios", "model_id": &"raso_veina", "dialogue_id": &"raso_vei",
		"position": Vector3(-15.0, 0.1, 3.0), "yaw": PI * 0.5, "home": &"remedios",
		"patrol_route": [Vector3(-15.0, 0.1, 3.0), Vector3(-15.0, 0.1, -10.0)],
		"patrol_speed": 0.65, "patrol_wait": 2.4,
	},
	# Pilar espera l'autobús que no passa mai, mirant el Carrer Major; a les
	# hores de pregària també va a l'església (vegeu `RasoCommunity`).
	{
		"display_name": "Pilar", "model_id": &"pilar", "dialogue_id": &"pilar",
		"position": Vector3(-8.8, 0.1, 49.8), "yaw": PI * 0.5, "home": &"pilar",
	},
	# Joaquín vigila el que queda del mercat de la vella gasolinera. Té horari:
	# fora de les hores d'obertura desapareix de l'escena.
	{
		"display_name": "Joaquín", "model_id": &"raso_pescador", "dialogue_id": &"raso_pescador",
		"position": Vector3(44.0, 0.1, 30.0), "yaw": PI, "home": &"joaquin",
		"patrol_route": [Vector3(44.0, 0.1, 30.0), Vector3(44.0, 0.1, 35.0)],
		"patrol_speed": 0.8, "patrol_wait": 1.8,
		"presence_hours": CommunityScript.MARKET_HOURS,
	},
	# Roque ressegueix la banda est de la plaça buscant maleters.
	{
		"display_name": "Roque", "model_id": &"raso_saunquejador", "dialogue_id": &"raso_saunquejador",
		"position": Vector3(20.0, 0.1, -8.0), "yaw": 0.0, "home": &"roque",
		"patrol_route": [Vector3(20.0, 0.1, -8.0), Vector3(20.0, 0.1, 4.0)],
		"patrol_speed": 1.1, "patrol_wait": 1.2,
	},
	# Toño camina per l'esplanada de les fàbriques.
	{
		"display_name": "Toño", "model_id": &"raso_treballador", "dialogue_id": &"raso_treballador",
		"position": Vector3(4.0, 0.1, 68.0), "yaw": -PI * 0.5, "home": &"tono",
		"patrol_route": [Vector3(4.0, 0.1, 68.0), Vector3(14.0, 0.1, 72.0)],
		"patrol_speed": 0.9, "patrol_wait": 2.0,
	},
	# Gabriel, nascut després del virus, creua el Carrer Major cap al mercat.
	{
		"display_name": "Gabriel", "model_id": &"raso_jove", "dialogue_id": &"raso_jove",
		"position": Vector3(6.0, 0.1, 14.0), "yaw": PI, "home": &"gabriel",
		"patrol_route": [Vector3(6.0, 0.1, 14.0), Vector3(6.0, 0.1, 30.0)],
		"patrol_speed": 1.5, "patrol_wait": 1.0,
	},
	# El sargento municipal vigila la façana de l'Ajuntament sense entrar-hi.
	# Queda a prop de la porta per fer el control d'armes si cal. Atacar-lo
	# també deixa l'Ajuntament en alerta per a la propera entrada. La passejada
	# va en línia recta davant del porxo (z=-27,6): les columnes són als centres
	# (16,45,-29,6) i (21,55,-29,6), i tenir-ne els extrems a sobre feia que
	# l'arribada (< 0,3 m) fos inabastable i orbités al voltant del pilar.
	{
		"display_name": "Sargento", "model_id": &"guarda", "dialogue_id": &"sargento",
		"position": Vector3(16.5, 0.1, -27.6), "yaw": PI,
		"patrol_route": [Vector3(16.5, 0.1, -27.6), Vector3(21.5, 0.1, -27.6)],
		"patrol_speed": 0.6, "patrol_wait": 2.5,
		"faction_guard": true, "sleeps_at_night": false, "attack_flag": &"sargento_enfrontat",
	},
	# Vigilant del control de la carretera de Ciudad Caos (a llevant del polígon).
	{
		"display_name": "Vigilante de Carreteres", "model_id": &"guarda",
		"dialogue_id": &"caos_control", "sleeps_at_night": false,
		"faction_guard": true, "combat_weapon": &"pistola_plom",
		"position": Vector3(75.0, 0.1, 80.3), "yaw": 0.0,
	},
]

## Paco: NPC únic de la casa ranchera dels afores. La botiga `paco` s'obre des del seu
## diàleg, que també porta la missió «Sota la lona». De nit plega la parada i se'n va a
## descansar a la casa ranxera.
const PACO := {
	"id": "Paco", "display_name": "Paco", "model_id": &"raso_rancher",
	"dialogue_id": &"paco",
	"position": RanchScript.PACO_POSITION, "yaw": RanchScript.PACO_YAW,
	"home_position": RanchScript.PACO_HOME_POSITION, "sleeps_at_night": true,
	"detection_radius": 4.0, "persistent_id": &"paco", "death_flag": &"paco_mort",
}


func _ready() -> void:
	super()
	# El que hi ha al voltant del cos de l'Alcalde: què el va matar i què se'n van endur.
	DialoguePoint.place(self, DialogueManager.MAYOR_CORPSE_POS + Vector3(2.2, 0.0, -1.0), "[E] Mirar el clar",
		&"alcalde_rastre", {"all": [{"flag": DialogueManager.MAYOR_AMBUSH_FLAG, "value": true},
			{"flag": "alcalde_mort", "value": false}]})


func defaults() -> Dictionary:
	return {"faction": FACTION}


func roster() -> Array:
	# Mentre dura l'assemblea de Successió a l'església, els fidels també són
	# fora del carrer a qualsevol hora (no només a les hores de pregària).
	var church_absence := CommunityScript.church_absence_hours()
	var out: Array = []
	for resident in RESIDENTS:
		out.append(_resident_sheet(resident, church_absence))
	for habitant in CommunityScript.HABITANTS:
		out.append(_habitant_sheet(habitant, church_absence))
	var paco := PACO.duplicate()
	paco["schedule"] = CommunityScript.work_routine_for("Paco")
	out.append(paco)
	out.append_array(GovernmentScript.roster())
	# El cadàver de l'emboscada, intacte a la clara del camí del sud: els
	# androides de la Guàrdia el van deixar on va caure i només es van endur
	# la peça. L'itinerari que duia a sobre és el que descobreix Granada si
	# ningú no n'ha parlat abans. Només si no ha mort a El Raso.
	if bool(DialogueManager.get_flag(DialogueManager.MAYOR_AMBUSH_FLAG, false)) \
			and not bool(DialogueManager.get_flag("alcalde_mort", false)):
		out.append({
			"id": "AlcaldeBosc", "display_name": "Alcalde",
			"model_id": &"alcalde", "dialogue_id": &"alcalde",
			"position": DialogueManager.MAYOR_CORPSE_POS, "yaw": 2.6,
			"faction": &"", "persistent_id": DialogueManager.MAYOR_CORPSE_ID,
			"death_flag": &"alcalde_bosc_mort", "spawn_as_corpse": true,
			"carried_items": [&"itinerari_alcalde"], "drops_weapon": true,
		})
	return out


func _resident_sheet(resident: Dictionary, church_absence: Array) -> Dictionary:
	var npc_name := String(resident["display_name"])
	var sheet := resident.duplicate()
	sheet["persistent_id"] = CommunityScript.UNIQUE_PERSISTENT_IDS.get(npc_name, &"")
	sheet["death_flag"] = CommunityScript.UNIQUE_DEATH_FLAGS.get(npc_name, &"")
	sheet["schedule"] = CommunityScript.work_routine_for(npc_name)
	# Els veïns únics que també van a l'església són fora del Raso durant les
	# hores de pregària (vegeu `esglesia_spawner.gd`).
	if CommunityScript.unique_name_visits_church(npc_name):
		sheet["absence_hours"] = church_absence
	return sheet


## Habitants genèrics: tots es diuen «Habitant del Raso» i tenen un aspecte
## aleatori estable. Els que van a l'església desapareixen del Raso a les hores
## de pregària; la resta passegen pel poble tot el dia. De nit, tots van a
## dormir a les cases genèriques (`HouseRegistry.GENERIC_HOMES`).
func _habitant_sheet(habitant: Dictionary, church_absence: Array) -> Dictionary:
	var sheet := CommunityScript.habitant_sheet(habitant)
	sheet.merge({
		"position": habitant["spawn"], "yaw": habitant["yaw"],
		"patrol_route": habitant["route"], "patrol_speed": habitant["speed"],
		"patrol_wait": habitant["wait"], "schedule": habitant.get("schedule", []),
		"home": habitant["home"],
	})
	if bool(habitant.get("goes_to_church", false)):
		sheet["absence_hours"] = church_absence
	return sheet

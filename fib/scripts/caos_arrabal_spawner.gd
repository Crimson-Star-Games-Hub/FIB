extends "res://scripts/npc_roster_spawner.gd"
## Població d'**El Arrabal**: el mercader Mateo, la posadera Encarna, la
## curandera Tomasa i quatre veïns que volten pel mercat, la plaça i el carrer
## del Control. Tots són `NPC` modulars amb perfils fixos de
## `CharacterStyleLibrary`, persistència de mort (`NpcPersistence`) i diàlegs
## curts en català (vegeu `dialogues/arrabal_*.json`).
##
## Els noms personals són només per als NPCs únics (Mateo, La Encarna i
## La Tomasa, amb botiga, posada i cures): els quatre veïns són genèrics,
## comparteixen diàleg i es diuen tots `GENERIC_NAME`, igual que els
## «Habitant del Raso». Els `id` interns es mantenen perquè la persistència
## de mort de les partides guardades els fa servir.


const GranadaSpawner := preload("res://scripts/granada_spawner.gd")

## Nom visible de tots els NPCs genèrics de Ciudad Caos.
const GENERIC_NAME := "Supervivent de Ciudad Caos"


func persistent_prefix() -> String:
	return "arrabal"


func defaults() -> Dictionary:
	return {"faction": &"arrabal", "sleeps_at_night": false, "detection_radius": 4.2}


func roster() -> Array:
	var out: Array = [
		{
			"id": "Mateo", "display_name": "Mateo",
			"model_id": &"arrabal_mercader", "dialogue_id": &"arrabal_mercader",
			"position": Vector3(-14.2, 0.05, -1.4), "yaw": PI,
		},
		{
			"id": "LaEncarna", "display_name": "La Encarna",
			"model_id": &"arrabal_posadera", "dialogue_id": &"arrabal_posadera",
			"position": Vector3(16.0, 0.05, -15.72), "yaw": PI,
		},
		{
			"id": "LaTomasa", "display_name": "La Tomasa",
			"model_id": &"arrabal_curandera", "dialogue_id": &"arrabal_curandera",
			"position": Vector3(-22.8, 0.05, 18.8), "yaw": 2.4,
		},
		{
			"id": "Ciriaco", "display_name": GENERIC_NAME,
			"model_id": &"arrabal_vecino", "dialogue_id": &"arrabal_vecino",
			"position": Vector3(-25.0, 0.05, 21.8), "yaw": -PI * 0.5,
			"patrol_route": [Vector3(-25.0, 0.05, 21.8), Vector3(-8.6, 0.05, 21.8)],
			"patrol_speed": 0.7, "patrol_wait": 2.2,
		},
		{
			"id": "Consuelo", "display_name": GENERIC_NAME,
			"model_id": &"arrabal_vecina", "dialogue_id": &"arrabal_vecina",
			"position": Vector3(11.6, 0.05, -11.4), "yaw": PI * 0.5,
			"patrol_route": [Vector3(11.6, 0.05, -11.4), Vector3(18.6, 0.05, -11.4)],
			"patrol_speed": 0.65, "patrol_wait": 2.6,
		},
		{
			"id": "Tobias", "display_name": GENERIC_NAME,
			"model_id": &"arrabal_vecino", "dialogue_id": &"arrabal_vecino",
			"position": Vector3(17.0, 0.05, 18.8), "yaw": PI * 0.5,
			"patrol_route": [Vector3(17.0, 0.05, 18.8), Vector3(24.5, 0.05, 20.2)],
			"patrol_speed": 0.75, "patrol_wait": 2.0,
		},
		{
			"id": "Rosa", "display_name": GENERIC_NAME,
			"model_id": &"arrabal_rosa", "dialogue_id": &"arrabal_vecina",
			"position": Vector3(4.4, 0.05, 30.0), "yaw": 0.0,
			"patrol_route": [Vector3(4.4, 0.05, 30.0), Vector3(4.4, 0.05, 39.0)],
			"patrol_speed": 0.8, "patrol_wait": 1.8,
		},
	]
	if bool(DialogueManager.get_flag(GranadaSpawner.CURRO_LEAVES_FLAG, false)):
		out.append(GranadaSpawner.curro(Vector3(9.4, 0.05, 20.4), PI * 0.5))
	return out

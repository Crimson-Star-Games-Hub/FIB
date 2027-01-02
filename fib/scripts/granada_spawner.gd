extends "res://scripts/npc_roster_spawner.gd"
## Població de **Granada**: a baix, l'Albaicín (repartiment, veïns i en Curro); a mitja costa, el jardiner del
## Generalife; a dalt, la cua del Consell del Tecnat, on seu l'Alcalde quan ja ha marxat d'El Raso.
## El que hi passa és a `quests/torn_granada.json` i `quests/llavors_taronger.json`.

## Dos dies a peu des d'El Raso, amb una nit a la Venta del Contador. No hi arriba mai: hi mor abans
## (`DialogueManager.resolve_mayor_ambush()`), i aquí només surt amb la trampa del menú F1.
const MAYOR_TRAVEL_HOURS := 48.0
const MAYOR_DEATH_FLAG := &"granada_alcalde_mort"
## Trampa del menú F1: l'Alcalde hi és encara que no hagi marxat d'El Raso.
const FORCED_FLAG := "granada_alcalde_trampa"
## Ja ha arribat: els veïns saben dir on seu.
const HERE_FLAG := "granada_alcalde_hi_es"
## Ja s'ha cobrat el torn: la pròxima vegada que s'hi vagi, ja l'hauran rebut.
const PAID_FLAG := "granada_torn_cobrat"
const RECEIVED_FLAG := "granada_alcalde_rebut"
## En Curro se'n va quan el jugador l'ha convençut i ha sortit de Granada.
const CURRO_LEAVES_FLAG := "granada_curro_decidit"

## A les deu de la nit els pals de veu envien tothom a casa.
const CURFEW := [[7.0, 22.0]]
const MARKET := 0.05
const TERRACE := 4.21
const PALACE := 6.27

const MAYOR_BENCH := Vector3(5.6, PALACE, -24.85)
const MAYOR_DOOR := Vector3(-6.4, PALACE, -27.4)


func persistent_prefix() -> String:
	return "granada"


func defaults() -> Dictionary:
	return {"faction": &"tecnat_al_andalus", "sleeps_at_night": false, "detection_radius": 4.0}


func roster() -> Array:
	var out: Array = [
		{
			"id": "Manuela", "display_name": "Manuela",
			"model_id": &"granada_manuela", "dialogue_id": &"granada_manuela",
			"position": Vector3(9.0, 0.12, 56.0), "yaw": 0.0,
		},
		{
			"id": "Angustias", "display_name": "Doña Angustias",
			"model_id": &"granada_angustias", "dialogue_id": &"granada_angustias",
			"position": Vector3(5.6, PALACE, -26.0), "yaw": PI * 0.5, "schedule": [_seat(Vector3(5.6, PALACE, -26.0))],
		},
		{
			"id": "Subh", "display_name": "Subh, registradora",
			"model_id": &"granada_registradora", "dialogue_id": &"granada_registradora",
			"position": Vector3(-7.4, PALACE, -22.0), "yaw": -PI * 0.5,
		},
		{
			"id": "Ziryab", "display_name": "Ziryab, jardiner",
			"model_id": &"granada_jardiner", "dialogue_id": &"granada_jardiner",
			"position": Vector3(27.4, TERRACE, 3.2), "yaw": -PI * 0.5,
			"patrol_route": [Vector3(27.4, TERRACE, 3.2), Vector3(31.0, TERRACE, 3.2)],
			"patrol_speed": 0.5, "patrol_wait": 6.0,
		},
		_guard("GuardiaA", Vector3(-8.4, PALACE, -26.4)),
		_guard("GuardiaB", Vector3(-2.6, PALACE, -19.6)),
		_resident("Dolores", &"granada_vecina", 7010, &"camiseta_blanca", &"faldilla_fosca",
			[Vector3(-9.0, MARKET, 48.6), Vector3(6.0, MARKET, 53.4)]),
		_resident("Ines", &"granada_vecina", 7009, &"camisa_grisa", &"pantalons_grisos",
			[Vector3(-26.0, MARKET, 47.4), Vector3(-15.0, MARKET, 50.6)]),
		_resident("Rafael", &"granada_vecino", 7005, &"camisa_grisa", &"pantalons_grisos",
			[Vector3(20.0, MARKET, 49.0), Vector3(3.0, MARKET, 47.0)]),
		_resident("Joselito", &"granada_vecino", 7003, &"camiseta_blanca", &"pantalons_grisos",
			[Vector3(-33.0, MARKET, 51.0), Vector3(-21.0, MARKET, 49.0)]),
	]
	if not _flag(CURRO_LEAVES_FLAG):
		out.append(curro(Vector3(-6.4, MARKET, 53.6), -PI * 0.25))
	if mayor_is_here():
		out.append(_mayor())
	return out


## En Curro, aquí o a El Arrabal: és la mateixa persona i, si mor en un lloc, no surt a l'altre.
static func curro(at: Vector3, yaw: float) -> Dictionary:
	return {
		"id": "Curro", "display_name": "Curro", "model_id": &"granada_curro", "dialogue_id": &"granada_curro",
		"position": at, "yaw": yaw, "faction": &"", "sleeps_at_night": false, "detection_radius": 4.0,
		"persistent_id": &"granada_curro", "death_flag": &"granada_curro_mort",
	}


## Cert si l'Alcalde ja ha tingut temps d'arribar-hi i és viu. Amb
## l'emboscada del camí del sud no hi arriba mai: el seu cadàver és a El Raso
## (vegeu `venta_contador_spawner`). La trampa del menú F1 el força igualment.
static func mayor_is_here() -> bool:
	if _flag("alcalde_mort"):
		return false
	if _flag(FORCED_FLAG):
		return true
	if _flag(DialogueManager.MAYOR_AMBUSH_FLAG):
		return false
	if not _flag("alcalde_marxat"):
		return false
	var left := float(DialogueManager.get_flag(DialogueManager.MAYOR_DEPARTURE_DEADLINE_FLAG, 0.0))
	return DayNight.total_hours() >= left + MAYOR_TRAVEL_HOURS


## Seu al banc de la cua; un cop rebut, s'està dret a la porta del Consell.
func _mayor() -> Dictionary:
	if not _flag(HERE_FLAG):
		DialogueManager.set_flag(HERE_FLAG, true)
	if _flag(PAID_FLAG) and not _flag(RECEIVED_FLAG):
		DialogueManager.set_flag(RECEIVED_FLAG, true)
	var received := _flag(RECEIVED_FLAG)
	var out := {
		"id": "Alcalde", "display_name": "Alcalde", "model_id": &"alcalde", "dialogue_id": &"granada_alcalde",
		"faction": &"", "position": MAYOR_DOOR if received else MAYOR_BENCH,
		"yaw": -PI * 0.5 if received else PI * 0.5,
		"death_flag": MAYOR_DEATH_FLAG, "max_hp": 160.0, "attack_damage": 13.0, "attack_cooldown": 1.25,
	}
	if not received:
		out["schedule"] = [_seat(MAYOR_BENCH)]
	return out


static func _seat(at: Vector3) -> Dictionary:
	return {"hours": [[0.0, 12.0], [12.0, 0.0]], "pose": &"sit", "bench": true, "position": at, "route": [at],
		"yaw": PI * 0.5, "speed": 0.0, "wait": 999.0, "activity": &"cua"}


static func _guard(id: String, at: Vector3) -> Dictionary:
	return {
		"id": id, "display_name": "Guàrdia del Tecnat", "model_id": &"granada_guarda", "dialogue_id": &"granada_guarda",
		"position": at, "yaw": -PI * 0.5, "faction_guard": true, "combat_weapon": &"pistola_plom",
	}


## Veí del Tecnat: cara pròpia, però roba neta i del mateix model que la dels altres.
static func _resident(id: String, dialogue: StringName, look: int, top: StringName, bottom: StringName, route: Array) -> Dictionary:
	var profile := CharacterStyleLibrary.habitant_profile(look)
	profile.merge({"top": top, "bottom": bottom, "dirt": 0.0, "wear": CharacterVariety.WELL_KEPT, "head": &"", "face": &"", "scar": 0}, true)
	return {
		"id": id, "display_name": id if id != "Ines" else "Inés", "model_id": RasoCommunity.GENERIC_MODEL, "style_profile": profile,
		"dialogue_id": dialogue, "position": route[0], "patrol_route": route, "patrol_speed": 0.8, "patrol_wait": 5.0,
		"presence_hours": CURFEW,
	}


static func _flag(flag: String) -> bool:
	return bool(DialogueManager.get_flag(flag, false))

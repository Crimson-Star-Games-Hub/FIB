class_name WarFighters
extends RefCounted
## Fitxes dels combatents de la guerra de l'Ebre: qui és cadascú, què porta a
## les mans i quant aguanta. Les fan servir les escaramusses (`WarSkirmish`) i
## la batalla de la Presa (`PresaBattle`), perquè un raider sigui el mateix
## raider a tot arreu. Vegeu [[Missions principals]].

const NpcFactoryScript := preload("res://scripts/npc_factory.gd")

## Punteria de tothom en una batalla: entre fum i crits s'encerta poc.
const WAR_ACCURACY := 0.55

## `armes` es reparteix per ordre: en una colla no tothom té pistola.
const KINDS := {
	&"cde": {"nom": "Guàrdia de la Confederació", "model": &"asamblea_guardia", "vida": 125.0, "mal": 10.0,
		"armes": [&"pistola_plom", &"barra_ferro"], "team": &"cde"},
	&"raso": {"nom": "Guàrdia d'El Raso", "model": &"guarda", "vida": 135.0, "mal": 11.0,
		"armes": [&"pistola_casolana", &"barra_ferro"], "team": &"cde"},
	&"terra": {"nom": "Brigadista de Terra Lliure", "aspecte": 7300, "vida": 110.0, "mal": 11.0,
		"armes": [&"pistola_casolana"], "team": &"cde"},
	&"tecnat": {"nom": "Escorta del Tecnat", "model": &"granada_guarda", "vida": 150.0, "mal": 12.0,
		"armes": [&"pistola_plom"], "team": &"cde"},
	&"portuari": {"nom": "Estibador del port", "aspecte": 7400, "vida": 120.0, "mal": 11.0,
		"armes": [&"barra_ferro", &"pistola_casolana"], "team": &"cde"},
	&"horda": {"nom": "Raider de la Horda", "model": &"estacion_horda", "vida": 115.0, "mal": 10.0,
		"armes": [&"barra_ferro", &"pistola_casolana"], "team": &"horda"},
	&"matador": {"nom": "Matador", "model": &"general_matador", "vida": 175.0, "mal": 15.0,
		"armes": [&"bat_violencia"], "team": &"horda"},
	&"penitent": {"nom": "Penitent", "model": &"penitent_horda", "vida": 95.0, "mal": 12.0,
		"armes": [&"barra_ferro"], "team": &"horda"},
	&"vandalo": {"nom": "Vàndalo d'El Raso", "model": &"vandalo_guarda", "vida": 115.0, "mal": 11.0,
		"armes": [&"pistola_casolana", &"bat_violencia"], "team": &"horda"},
}


## Bàndol (`cde` o `horda`) amb qui lluita un tipus de combatent.
static func team_of(kind: StringName) -> String:
	return String((KINDS[kind] as Dictionary)["team"])


## Fitxa completa per a `npc_factory`. `index` reparteix armes i cares. Sense
## facció a posta: matar un soldat en una batalla no és un crim contra el poble.
static func sheet(kind: StringName, id: String, index: int, at: Vector3,
		yaw := 0.0, extra := {}) -> Dictionary:
	var def: Dictionary = KINDS[kind]
	var weapons: Array = def["armes"]
	var out := {
		"id": id, "display_name": def["nom"],
		"model_id": def.get("model", RasoCommunity.GENERIC_MODEL),
		"persistent_id": StringName(id), "position": at, "yaw": yaw,
		"max_hp": def["vida"], "attack_damage": def["mal"],
		"combat_weapon": weapons[index % weapons.size()],
		"ranged_hit_chance": WAR_ACCURACY,
		"sleeps_at_night": false, "panic_immune": true,
	}
	if def.has("aspecte"):
		out["style_profile"] = CharacterStyleLibrary.habitant_profile(int(def["aspecte"]) + index)
	out.merge(extra, true)
	return out


static func spawn(parent: Node3D, kind: StringName, id: String, index: int,
		at: Vector3, yaw := 0.0, extra := {}) -> NPC:
	return NpcFactoryScript.spawn(parent, sheet(kind, id, index, at, yaw, extra))

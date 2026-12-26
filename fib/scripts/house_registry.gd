class_name HouseRegistry
extends RefCounted
## Registre central de les **cases dels veïns de El Raso** que tenen interior.
##
## Les cases del poble es generen totes amb el mateix constructor
## (`raso_world.gd`), però només aquestes sis pertanyen a algú i tenen una
## porta de veritat que carrega `scenes/casa_raso.tscn`. La resta de cases
## conserven la porta de decorat (`placeholder_message`) perquè el seu interior
## encara no existeix.
##
## Aquest fitxer és l'única font de veritat de:
##   - el propietari de cada casa i el seu model/diàleg;
##   - la posició de la porta al carrer, el punt on apareix el jugador en
##     sortir i el punt on l'NPC espera per anar a dormir;
##   - la paleta i els mobles de l'interior (l'escena és reutilitzable);
##   - si el propietari accepta un suborn i quant costa;
##   - el títol de la pantalla de càrrega i el nom al mapa.
##
## IMPORTANT: si es mou una casa a `raso_world.gd`, cal actualitzar també les
## coordenades d'aquí. `tests/test_casa_raso.gd` comprova que totes les portes
## siguin dins dels límits del poble i que cada propietari existeixi a
## `raso_npc_spawner.gd`.

## Paletes interiors. El constructor Brutalista de la casa tria una segons
## `palette`: el to de `wall` acoloreix el sòcol pintat, `floor` el terrazzo i
## `ceiling` la llosa de formigó.
const PALETTES := [
	{"wall": Color(0.46, 0.38, 0.27), "floor": Color(0.30, 0.20, 0.12),
		"ceiling": Color(0.34, 0.29, 0.22)},
	{"wall": Color(0.36, 0.40, 0.32), "floor": Color(0.24, 0.19, 0.13),
		"ceiling": Color(0.30, 0.31, 0.26)},
	{"wall": Color(0.40, 0.38, 0.43), "floor": Color(0.26, 0.19, 0.15),
		"ceiling": Color(0.31, 0.29, 0.31)},
]

const HOUSES := {
	"remedios": {
		"owner": "Remedios",
		"owner_model": "raso_veina",
		"owner_dialogue": "raso_vei",
		"center": Vector3(-44.0, 0.0, 0.0),
		"door": Vector3(-38.86, 1.2, 0.0),
		"door_yaw": PI * 0.5,
		"outside": Vector3(-38.26, 0.2, 0.0),
		"exit_yaw": -PI * 0.5,
		"home": Vector3(-38.35, 0.1, 0.0),
		"palette": 2,
		"bribe": 0,
		"bribe_dialogue": "",
		"decor": ["couch", "plant", "paintings", "clock"],
		"owner_spot": Vector3(-3.4, 0.1, -2.6),
		"owner_yaw": 0.0,
		"prompt": "Entrar a casa de la Remedios [E]",
		"title": "CASA DE LA REMEDIOS",
		"map_name": "Casa de la Remedios",
	},
	"gabriel": {
		"owner": "Gabriel",
		"owner_model": "raso_jove",
		"owner_dialogue": "raso_jove",
		"center": Vector3(-44.0, 0.0, 12.0),
		"door": Vector3(-38.86, 1.2, 12.0),
		"door_yaw": PI * 0.5,
		"outside": Vector3(-38.26, 0.2, 12.0),
		"exit_yaw": -PI * 0.5,
		"home": Vector3(-38.35, 0.1, 12.0),
		"palette": 0,
		"bribe": 0,
		"bribe_dialogue": "",
		"decor": ["basketball", "books", "paintings"],
		"owner_spot": Vector3(-3.8, 0.1, 1.4),
		"owner_yaw": PI * 0.5,
		"prompt": "Entrar a casa del Gabriel [E]",
		"title": "CASA DEL GABRIEL",
		"map_name": "Casa del Gabriel",
	},
	"roque": {
		"owner": "Roque",
		"owner_model": "raso_saunquejador",
		"owner_dialogue": "raso_saunquejador",
		"center": Vector3(-44.0, 0.0, -12.0),
		"door": Vector3(-38.86, 1.2, -12.0),
		"door_yaw": PI * 0.5,
		"outside": Vector3(-38.26, 0.2, -12.0),
		"exit_yaw": -PI * 0.5,
		"home": Vector3(-38.35, 0.1, -12.0),
		"palette": 1,
		"bribe": 40,
		"bribe_dialogue": "casa_intrusio_suborn_40",
		"decor": ["tools", "boxes", "bottle", "clock"],
		"owner_spot": Vector3(-4.2, 0.1, -3.4),
		"owner_yaw": 0.0,
		"prompt": "Entrar a casa del Roque [E]",
		"title": "CASA DEL ROQUE",
		"map_name": "Casa del Roque",
	},
	"pilar": {
		"owner": "Pilar",
		"owner_model": "raso_veina",
		"owner_dialogue": "pilar",
		"center": Vector3(-18.0, 0.0, 57.0),
		"door": Vector3(-18.0, 1.2, 51.86),
		"door_yaw": PI,
		"outside": Vector3(-18.0, 0.2, 51.26),
		"exit_yaw": 0.0,
		"home": Vector3(-18.0, 0.1, 51.35),
		"palette": 0,
		"bribe": 0,
		"bribe_dialogue": "",
		"decor": ["books", "plant", "paintings", "clock"],
		"owner_spot": Vector3(0.8, 0.1, 2.0),
		"owner_yaw": PI,
		"prompt": "Entrar a casa de la Pilar [E]",
		"title": "CASA DE LA PILAR",
		"map_name": "Casa de la Pilar",
	},
	"tono": {
		"owner": "Toño",
		"owner_model": "raso_treballador",
		"owner_dialogue": "raso_treballador",
		"center": Vector3(18.0, 0.0, 57.0),
		"door": Vector3(18.0, 1.2, 51.86),
		"door_yaw": PI,
		"outside": Vector3(18.0, 0.2, 51.26),
		"exit_yaw": 0.0,
		"home": Vector3(18.0, 0.1, 51.35),
		"palette": 0,
		"bribe": 60,
		"bribe_dialogue": "casa_intrusio_suborn_60",
		"decor": ["fridge", "tools", "boxes"],
		"owner_spot": Vector3(4.2, 0.1, -3.0),
		"owner_yaw": -PI * 0.5,
		"prompt": "Entrar a casa del Toño [E]",
		"title": "CASA DEL TOÑO",
		"map_name": "Casa del Toño",
	},
	"joaquin": {
		"owner": "Joaquín",
		"owner_model": "raso_pescador",
		"owner_dialogue": "raso_pescador",
		"center": Vector3(44.0, 0.0, 56.0),
		"door": Vector3(38.86, 1.2, 56.0),
		"door_yaw": -PI * 0.5,
		"outside": Vector3(38.26, 0.2, 56.0),
		"exit_yaw": PI * 0.5,
		"home": Vector3(38.35, 0.1, 56.0),
		"palette": 2,
		"bribe": 25,
		"bribe_dialogue": "casa_intrusio_suborn_25",
		"decor": ["net", "bottle", "boxes", "plant"],
		"owner_spot": Vector3(-1.4, 0.1, 2.4),
		"owner_yaw": 0.0,
		"prompt": "Entrar a casa del Joaquín [E]",
		"title": "CASA DEL JOAQUÍN",
		"map_name": "Casa del Joaquín",
	},
}

## Posicions on dormen els habitants genèrics del Raso (`RasoCommunity`).
## Les cinc primeres són cases sense propietari que ja hi havia als barris;
## `sud_lluny` és la casa nova del barri sud (vegeu `EXTRA_GENERIC_HOUSE`).
const GENERIC_HOMES := {
	&"oest_nord": Vector3(-38.35, 0.1, -24.0),
	&"oest_sud": Vector3(-38.35, 0.1, 36.0),
	&"sud_lluny": Vector3(-42.0, 0.1, 51.35),
	&"sud_oest": Vector3(-30.0, 0.1, 51.35),
	&"sud_est": Vector3(30.0, 0.1, 51.35),
	&"aillada_est": Vector3(36.35, 0.1, -52.0),
	# Dos veïns més del capvespre i del mercat: comparteixen casa amb la
	# família del barri (portes veïnes, sense necessitat de cases noves).
	&"mercat_est": Vector3(38.35, 0.1, 68.0),
	&"placa_sud": Vector3(31.35, 0.1, 51.35),
	# Tres veïns més de la congregació: comparteixen portes del barri del
	# mercat i del barri sud, sense necessitat de cases noves.
	&"mercat_oest": Vector3(38.35, 0.1, 66.0),
	&"mercat_sud": Vector3(38.35, 0.1, 70.0),
	&"sud_extra": Vector3(29.0, 0.1, 51.35),
}

## Casa genèrica sense interior que s'afegeix al barri sud perquè els
## habitants genèrics tinguin prou cases on dormir.
const EXTRA_GENERIC_HOUSE := {
	"center": Vector3(-42.0, 0.0, 57.0),
	"yaw": PI,
	"floors": 1,
	"palette": 2,
	"ruined": false,
}

## Diàlegs comuns d'intrusió. Els de suborn tenen el preu fixat al text i a
## l'efecte `spend_vaines`; per això n'hi ha un per cada preu.
const INTRUSION_DIALOGUE := "casa_intrusio"
const REPEAT_DIALOGUE := "casa_intrusio_reincident"


static func house_ids() -> Array:
	return HOUSES.keys()


## Identificador per defecte si una escena es carrega sense cap casa activa
## (per exemple, des d'un test o una eina).
static func default_id() -> StringName:
	var ids := house_ids()
	return StringName(ids[0]) if not ids.is_empty() else &""


static func has_house(house_id: StringName) -> bool:
	return HOUSES.has(String(house_id))


static func get_house(house_id: StringName) -> Dictionary:
	return HOUSES.get(String(house_id), {}) as Dictionary


static func owner_name(house_id: StringName) -> String:
	return String(get_house(house_id).get("owner", ""))


static func interior_title(house_id: StringName) -> String:
	return String(get_house(house_id).get("title", "CASA DE EL RASO"))


static func map_name(house_id: StringName) -> String:
	return String(get_house(house_id).get("map_name", "Casa de El Raso"))


## Punt del carrer on l'NPC propietari va a dormir (fora de la porta).
static func home_door(house_id: StringName) -> Variant:
	var h := get_house(house_id)
	return h.get("home", null)


## Punt del carrer on dorm un habitant genèric (clau de `GENERIC_HOMES`).
static func generic_home(key: StringName) -> Variant:
	return GENERIC_HOMES.get(key, null)


## Punt on apareix el jugador en sortir de la casa, mirant cap al carrer.
static func raso_exit(house_id: StringName) -> Dictionary:
	var h := get_house(house_id)
	if h.is_empty():
		return {}
	return {
		"scene": "raso",
		"position": h.get("outside", Vector3.ZERO),
		"yaw": float(h.get("exit_yaw", 0.0)),
	}


## Cert si el propietari accepta diners per deixar robar la casa.
static func is_bribable(house_id: StringName) -> bool:
	return int(get_house(house_id).get("bribe", 0)) > 0


static func bribe_price(house_id: StringName) -> int:
	return int(get_house(house_id).get("bribe", 0))


## Diàleg que s'ha d'obrir quan algú et descobreix dins de la casa.
## `repeat` és cert si ja t'havien enxampat abans en aquella casa.
static func intrusion_dialogue(house_id: StringName, repeat: bool) -> StringName:
	if repeat:
		return StringName(REPEAT_DIALOGUE)
	var bribe := String(get_house(house_id).get("bribe_dialogue", ""))
	return StringName(bribe if not bribe.is_empty() else INTRUSION_DIALOGUE)


## Token de decoració present a la casa (couch, books, net...).
static func has_decor(house_id: StringName, token: String) -> bool:
	var decor: Array = get_house(house_id).get("decor", [])
	return decor.has(token)


static func palette_for(house_id: StringName) -> Dictionary:
	var h := get_house(house_id)
	var index := clampi(int(h.get("palette", 0)), 0, PALETTES.size() - 1)
	return PALETTES[index] as Dictionary

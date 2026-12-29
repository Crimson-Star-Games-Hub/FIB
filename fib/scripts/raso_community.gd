class_name RasoCommunity
extends RefCounted
## Comunitat d'El Raso compartida entre l'exterior (`raso_npc_spawner.gd`) i
## l'interior de l'església (`esglesia_spawner.gd`).
##
## Hi ha dos tipus de personatges:
##   - **Únics:** tenen nom propi, diàleg propi i alguna cosa de lore especial
##     (Rector Andrés, Pilar, Remedios, Joaquín...).
##   - **Genèrics:** es diuen tots **«Habitant del Raso»** i tenen un aspecte
##     aleatori estable (gènere, pentinat, to de pell i roba post-apocalíptica)
##     triat amb `CharacterStyleLibrary.habitant_profile(seed)`.
##
## Els habitants genèrics només són a l'església durant les **hores de
## pregària** (`PRAYER_PERIODS`); la resta del dia passegen per El Raso i de nit
## dormen a cases genèriques (`HouseRegistry.GENERIC_HOMES`). Un d'ells no
## trepitja mai l'església i sempre dona voltes pel poble. La Pilar, que és una
## NPC única, també va a resar a les mateixes hores.
##
## Els colors de pell dels perfils genèrics afavoreixen el to clar (som a
## Múrcia); ho decideix `CharacterStyleLibrary.habitant_profile`.

const GENERIC_NAME := "Habitant del Raso"
const GENERIC_MODEL := &"habitant_raso"
const GENERIC_DIALOGUE := &"habitant_raso"


## Part de la fitxa d'un habitant genèric que és igual al carrer i a l'església
## (vegeu `npc_factory.gd`): el mateix individu té el mateix aspecte als dos llocs.
static func habitant_sheet(habitant: Dictionary) -> Dictionary:
	return {
		"id": String(habitant["id"]),
		"display_name": GENERIC_NAME,
		"model_id": GENERIC_MODEL,
		"dialogue_id": GENERIC_DIALOGUE,
		"style_profile": CharacterStyleLibrary.habitant_profile(int(habitant["seed"])),
		"persistent_id": habitant_persistent_id(StringName(habitant["id"])),
	}


## Id persistent estable per a un habitant genèric (el mateix al carrer i a
## l'església), perquè la seva mort es recordi entre escenes.
static func habitant_persistent_id(id: StringName) -> StringName:
	return StringName("raso_habitant_" + String(id))

## Ids persistents i flags de mort dels personatges únics d'El Raso (també
## quan apareixen com a propietaris o testimonis dins les cases).
const UNIQUE_PERSISTENT_IDS := {
	"Remedios": &"raso_remedios",
	"Pilar": &"pilar",
	"Joaquín": &"raso_joaquin",
	"Roque": &"raso_roque",
	"Toño": &"raso_tono",
	"Gabriel": &"raso_gabriel",
	"Sargento": &"sargento",
}
const UNIQUE_DEATH_FLAGS := {
	"Pilar": &"pilar_morta",
	"Sargento": &"sargento_mort",
}

static func unique_persistent_id(display_name: String) -> StringName:
	if UNIQUE_PERSISTENT_IDS.has(display_name):
		return UNIQUE_PERSISTENT_IDS[display_name] as StringName
	if display_name.is_empty():
		return &""
	return StringName("raso_" + display_name.to_lower())

static func unique_death_flag(display_name: String) -> StringName:
	if UNIQUE_DEATH_FLAGS.has(display_name):
		return UNIQUE_DEATH_FLAGS[display_name] as StringName
	return &""

## Franges horàries [inici, final) del dia del joc en què la gent va a resar.
## La resta del dia els fidels són al carrer i la nit la passen a casa.
const PRAYER_PERIODS: Array = [[9.0, 11.0], [18.0, 20.0]]
## Franja completa del dia perquè una absència o presència sigui permanent
## (assemblea de Successió a l'església).
const ALL_DAY_HOURS: Array = [[0.0, 24.0]]

## Horari d'obertura del mercat de la vella gasolinera (Joaquín hi atén).
const MARKET_HOURS: Array = [[8.0, 20.0]]
## Franges de vida quotidiana del poble: mercat al matí i plaça al capvespre.
const MARKET_MORNING_HOURS: Array = [[8.0, 12.0]]
const PLAZA_DUSK_HOURS: Array = [[17.0, 21.0]]

## Punts de reunió genèrics (fora dels passadissos i de les parades).
const MARKET_SPOTS: Array = [
	Vector3(39.6, 0.1, 36.3),
	Vector3(45.2, 0.1, 41.4),
	Vector3(41.2, 0.1, 43.4),
	Vector3(38.2, 0.1, 31.0),
]
const PLAZA_DUSK_SPOTS: Array = [
	Vector3(-7.2, 0.1, -4.0),
	Vector3(7.2, 0.1, -4.0),
	Vector3(0.0, 0.1, 1.2),
	Vector3(0.0, 0.1, -10.8),
	Vector3(5.4, 0.1, -8.2),
]
const PLAZA_BENCH_SPOTS: Array = [
	Vector3(-9.35, 0.11, -4.0),
	Vector3(9.35, 0.11, -4.0),
	Vector3(0.0, 0.11, 5.32),
	Vector3(0.0, 0.11, -13.32),
]

## Rutines de feina dels personatges únics d'El Raso. Cada entrada és una
## llista de franges amb posició/ruta i postura (`CharacterAnimator.POSE_*`).
## Les franges que no hi apareixen fan servir la patrulla base del personatge.
const WORK_ROUTINES := {
	"Joaquín": [
		{
			"hours": [[8.0, 20.0]],
			"position": Vector3(44.0, 0.1, 32.2),
			"yaw": PI,
			"route": [Vector3(43.2, 0.1, 31.4), Vector3(43.8, 0.1, 35.4)],
			"speed": 0.28,
			"wait": 4.5,
			"pose": &"work",
			"activity": &"mercat",
		},
	],
	"Paco": [
		{
			"hours": [[6.5, 20.0]],
			"position": Vector3(67.65, 0.1, 23.2),
			"yaw": PI * 0.5,
			"route": [Vector3(67.65, 0.1, 23.2)],
			"speed": 0.0,
			"wait": 999.0,
			"pose": &"work",
			"activity": &"parada",
		},
		{
			"hours": [[20.0, 6.5]],
			"position": Vector3(70.0, 0.1, 21.4),
			"yaw": -PI * 0.5,
			"route": [Vector3(70.0, 0.1, 21.4)],
			"speed": 0.0,
			"wait": 999.0,
			"pose": &"sit",
			"activity": &"porxo",
		},
	],
	"Toño": [
		{
			"hours": [[7.0, 15.0]],
			"position": Vector3(4.0, 0.1, 68.0),
			"yaw": -PI * 0.5,
			"route": [Vector3(4.0, 0.1, 68.0)],
			"speed": 0.0,
			"wait": 999.0,
			"pose": &"work",
			"activity": &"poligon",
		},
		{
			"hours": [[15.0, 17.0]],
			"position": Vector3(4.0, 0.1, 68.0),
			"yaw": -PI * 0.5,
			"route": [Vector3(4.0, 0.1, 68.0), Vector3(14.0, 0.1, 72.0)],
			"speed": 0.9,
			"wait": 2.0,
			"pose": &"",
			"activity": &"passeig",
		},
		{
			"hours": [[17.0, 21.0]],
			"position": Vector3(5.4, 0.1, -8.2),
			"yaw": -0.91,
			"route": [Vector3(5.4, 0.1, -8.2)],
			"speed": 0.0,
			"wait": 999.0,
			"pose": &"lean",
			"activity": &"placa",
		},
	],
	"Sargento": [
		{
			"hours": [[8.0, 20.0]],
			"position": Vector3(16.5, 0.1, -29.5),
			"yaw": PI,
			"route": [Vector3(16.5, 0.1, -29.5), Vector3(21.5, 0.1, -29.5)],
			"speed": 0.6,
			"wait": 2.5,
			"pose": &"",
			"activity": &"guarda",
		},
		{
			"hours": [[12.0, 14.0]],
			"position": Vector3(21.5, 0.1, -29.5),
			"yaw": PI,
			"route": [Vector3(21.5, 0.1, -29.5)],
			"speed": 0.0,
			"wait": 999.0,
			"pose": &"lean",
			"activity": &"guarda",
		},
		{
			"hours": [[20.0, 6.0]],
			"position": Vector3(16.5, 0.1, -29.5),
			"yaw": PI,
			"route": [
				Vector3(16.5, 0.1, -29.5),
				Vector3(8.0, 0.1, -18.0),
				Vector3(-6.0, 0.1, -8.0),
				Vector3(8.0, 0.1, -26.0),
			],
			"speed": 0.75,
			"wait": 3.0,
			"pose": &"",
			"activity": &"ronda",
		},
	],
}


## Rutina de feina d'un personatge únic (buit si no en té).
static func work_routine_for(npc_name: String) -> Array:
	return (WORK_ROUTINES.get(npc_name, []) as Array).duplicate(true)


## Franges de treball (per a proves i documentació).
static func work_hours_for(npc_name: String) -> Array:
	var out: Array = []
	for band in WORK_ROUTINES.get(npc_name, []):
		if StringName((band as Dictionary).get("activity", &"")) in [&"mercat", &"parada", &"poligon", &"guarda"]:
			for h in (band as Dictionary).get("hours", []):
				out.append(h)
	return out


## Cert si l'hora indicada (0..24) cau dins d'algun interval [inici, final).
static func is_in_hours(hour: float, ranges: Array) -> bool:
	var h := fposmod(hour, 24.0)
	for raw in ranges:
		if not (raw is Array) or (raw as Array).size() < 2:
			continue
		var start := fposmod(float(raw[0]), 24.0)
		var end := fposmod(float(raw[1]), 24.0)
		if start <= end:
			if h >= start and h < end:
				return true
		elif h >= start or h < end:
			return true
	return false


## Cert si el mercat és obert a l'hora indicada (0..24).
static func is_market_open(hour: float) -> bool:
	return is_in_hours(hour, MARKET_HOURS)


## Horari del mercat en una forma fàcil de provar amb `is_market_open`.
static func market_phase(hour: float) -> StringName:
	return &"open" if is_market_open(hour) else &"closed"

## Visitants únics del Raso que també van a l'església a les hores de pregària.
const UNIQUE_CHURCH_VISITORS: Array = [
	{
		"id": &"pilar",
		"name": "Pilar",
		"model_id": &"raso_veina",
		"dialogue_id": &"pilar",
		"seat": Vector3(-1.6, 0.2, -5.4),
		"yaw": 0.0,
	},
]

## Habitants genèrics repartits entre El Raso i l'església.
## `goes_to_church`: si és cert, a les hores de pregària és dins l'església
## (fora del Raso) i la resta del dia volta pel poble; si és fals, no va mai a
## l'església i sempre dona voltes per El Raso.
## `home`: clau de `HouseRegistry.GENERIC_HOMES`.
## `seat`/`seat_yaw`: lloc fix dins l'església durant la pregària.
const HABITANTS: Array = [
	{
		"id": &"habitant_oest_nord",
		"seed": 4201,
		"home": &"oest_nord",
		"goes_to_church": true,
		"spawn": Vector3(-18.0, 0.1, 12.0),
		"yaw": 0.0,
		"route": [Vector3(-18.0, 0.1, 12.0), Vector3(-18.0, 0.1, -10.0)],
		"speed": 0.75,
		"wait": 2.4,
		"seat": Vector3(-4.8, 0.2, -6.2),
		"seat_yaw": 0.0,
		"schedule": [
			{"hours": MARKET_MORNING_HOURS, "position": Vector3(39.6, 0.1, 36.3), "yaw": PI * 0.5,
				"route": [Vector3(39.6, 0.1, 36.3), Vector3(42.0, 0.1, 40.0)], "speed": 0.65,
				"wait": 2.6, "pose": &"", "activity": &"mercat"},
			{"hours": PLAZA_DUSK_HOURS, "position": Vector3(-7.2, 0.1, -4.0), "yaw": PI * 0.5,
				"route": [Vector3(-7.2, 0.1, -4.0)], "speed": 0.0, "wait": 999.0,
				"pose": &"lean", "activity": &"placa"},
		],
	},
	{
		"id": &"habitant_oest_sud",
		"seed": 4202,
		"home": &"oest_sud",
		"goes_to_church": true,
		"spawn": Vector3(14.0, 0.1, -14.0),
		"yaw": PI,
		"route": [Vector3(14.0, 0.1, -14.0), Vector3(14.0, 0.1, 10.0)],
		"speed": 0.8,
		"wait": 2.0,
		"seat": Vector3(4.8, 0.2, -6.2),
		"seat_yaw": 0.0,
		"schedule": [
			{"hours": MARKET_MORNING_HOURS, "position": Vector3(45.2, 0.1, 41.4), "yaw": PI,
				"route": [Vector3(45.2, 0.1, 41.4), Vector3(41.2, 0.1, 43.4)], "speed": 0.7,
				"wait": 2.2, "pose": &"", "activity": &"mercat"},
			{"hours": PLAZA_DUSK_HOURS, "position": Vector3(9.35, 0.11, -4.0), "yaw": -PI * 0.5,
				"route": [Vector3(9.35, 0.11, -4.0)], "speed": 0.0, "wait": 999.0,
				"pose": &"sit", "activity": &"placa"},
		],
	},
	{
		"id": &"habitant_sud_oest",
		"seed": 4203,
		"home": &"sud_oest",
		"goes_to_church": true,
		"spawn": Vector3(8.5, 0.1, 26.0),
		"yaw": 0.0,
		"route": [Vector3(8.5, 0.1, 26.0), Vector3(8.5, 0.1, 38.0)],
		"speed": 0.8,
		"wait": 1.8,
		"seat": Vector3(-4.6, 0.2, -2.0),
		"seat_yaw": 0.0,
		"schedule": [
			{"hours": MARKET_MORNING_HOURS, "position": Vector3(41.2, 0.1, 43.4), "yaw": -PI * 0.5,
				"route": [Vector3(41.2, 0.1, 43.4), Vector3(38.2, 0.1, 31.0)], "speed": 0.75,
				"wait": 2.0, "pose": &"", "activity": &"mercat"},
			{"hours": PLAZA_DUSK_HOURS, "position": Vector3(0.0, 0.11, 5.32), "yaw": PI,
				"route": [Vector3(0.0, 0.11, 5.32)], "speed": 0.0, "wait": 999.0,
				"pose": &"sit", "activity": &"placa"},
		],
	},
	{
		"id": &"habitant_sud_est",
		"seed": 4204,
		"home": &"sud_est",
		"goes_to_church": true,
		"spawn": Vector3(-26.0, 0.1, 48.0),
		"yaw": PI * 0.5,
		"route": [Vector3(-26.0, 0.1, 48.0), Vector3(-14.0, 0.1, 48.0)],
		"speed": 0.7,
		"wait": 2.2,
		"seat": Vector3(4.6, 0.2, -2.0),
		"seat_yaw": 0.0,
		"schedule": [
			{"hours": MARKET_MORNING_HOURS, "position": Vector3(38.2, 0.1, 31.0), "yaw": PI * 0.5,
				"route": [Vector3(38.2, 0.1, 31.0), Vector3(39.6, 0.1, 36.3)], "speed": 0.7,
				"wait": 2.4, "pose": &"", "activity": &"mercat"},
			{"hours": PLAZA_DUSK_HOURS, "position": Vector3(0.0, 0.11, -13.32), "yaw": 0.0,
				"route": [Vector3(0.0, 0.11, -13.32)], "speed": 0.0, "wait": 999.0,
				"pose": &"sit", "activity": &"placa"},
		],
	},
	{
		"id": &"habitant_aillada_est",
		"seed": 4205,
		"home": &"aillada_est",
		"goes_to_church": true,
		"spawn": Vector3(9.0, 0.1, -34.0),
		"yaw": PI,
		"route": [Vector3(9.0, 0.1, -34.0), Vector3(9.0, 0.1, -44.0)],
		"speed": 0.85,
		"wait": 1.6,
		"seat": Vector3(-1.4, 0.2, -2.4),
		"seat_yaw": 0.0,
		"schedule": [
			{"hours": MARKET_MORNING_HOURS, "position": Vector3(45.2, 0.1, 41.4), "yaw": PI,
				"route": [Vector3(45.2, 0.1, 41.4), Vector3(39.6, 0.1, 36.3)], "speed": 0.75,
				"wait": 2.0, "pose": &"", "activity": &"mercat"},
			{"hours": PLAZA_DUSK_HOURS, "position": Vector3(5.4, 0.1, -8.2), "yaw": PI * 0.75,
				"route": [Vector3(5.4, 0.1, -8.2)], "speed": 0.0, "wait": 999.0,
				"pose": &"lean", "activity": &"placa"},
		],
	},
	{
		"id": &"habitant_voltor",
		"seed": 4206,
		"home": &"sud_lluny",
		"goes_to_church": false,
		"spawn": Vector3(-14.0, 0.1, 12.0),
		"yaw": PI * 0.5,
		"route": [
			Vector3(-14.0, 0.1, 12.0),
			Vector3(-14.0, 0.1, -20.0),
			Vector3(14.0, 0.1, -20.0),
			Vector3(14.0, 0.1, 12.0),
		],
		"speed": 0.9,
		"wait": 1.2,
		"schedule": [
			{"hours": MARKET_MORNING_HOURS, "position": Vector3(38.2, 0.1, 31.0), "yaw": PI * 0.5,
				"route": [Vector3(38.2, 0.1, 31.0), Vector3(41.2, 0.1, 43.4)], "speed": 0.8,
				"wait": 1.8, "pose": &"", "activity": &"mercat"},
			{"hours": PLAZA_DUSK_HOURS, "position": Vector3(0.0, 0.1, -10.8), "yaw": 0.0,
				"route": [Vector3(0.0, 0.1, -10.8)], "speed": 0.0, "wait": 999.0,
				"pose": &"lean", "activity": &"placa"},
		],
	},
	{
		"id": &"habitant_mercat_est",
		"seed": 4207,
		"home": &"mercat_est",
		"goes_to_church": false,
		"spawn": Vector3(39.6, 0.1, 36.3),
		"yaw": PI * 0.5,
		"route": [
			Vector3(39.6, 0.1, 36.3),
			Vector3(45.2, 0.1, 41.4),
			Vector3(41.2, 0.1, 43.4),
			Vector3(38.2, 0.1, 31.0),
		],
		"speed": 0.72,
		"wait": 2.0,
		"schedule": [
			{"hours": MARKET_MORNING_HOURS, "position": Vector3(39.8, 0.1, 36.8), "yaw": PI * 0.5,
				"route": [Vector3(39.8, 0.1, 36.8), Vector3(41.2, 0.1, 43.4)], "speed": 0.65,
				"wait": 2.8, "pose": &"work", "activity": &"mercat"},
			{"hours": [[12.0, 17.0]], "position": Vector3(41.2, 0.1, 43.4), "yaw": -PI * 0.5,
				"route": [Vector3(41.2, 0.1, 43.4), Vector3(38.2, 0.1, 31.0)], "speed": 0.75,
				"wait": 2.0, "pose": &"", "activity": &"passeig"},
			{"hours": PLAZA_DUSK_HOURS, "position": Vector3(7.2, 0.1, -4.0), "yaw": -PI * 0.5,
				"route": [Vector3(7.2, 0.1, -4.0)], "speed": 0.0, "wait": 999.0,
				"pose": &"lean", "activity": &"placa"},
		],
	},
	{
		"id": &"habitant_placa_sud",
		"seed": 4208,
		"home": &"placa_sud",
		"goes_to_church": true,
		"spawn": Vector3(31.0, 0.1, 48.0),
		"yaw": PI,
		"route": [Vector3(31.0, 0.1, 48.0), Vector3(20.0, 0.1, 44.0)],
		"speed": 0.8,
		"wait": 2.0,
		"seat": Vector3(1.4, 0.2, -4.6),
		"seat_yaw": 0.0,
		"schedule": [
			{"hours": MARKET_MORNING_HOURS, "position": Vector3(41.2, 0.1, 43.4), "yaw": -PI * 0.5,
				"route": [Vector3(41.2, 0.1, 43.4), Vector3(45.2, 0.1, 41.4)], "speed": 0.7,
				"wait": 2.2, "pose": &"", "activity": &"mercat"},
			{"hours": PLAZA_DUSK_HOURS, "position": Vector3(-4.6, 0.1, -8.4), "yaw": PI * 0.25,
				"route": [Vector3(-4.6, 0.1, -8.4)], "speed": 0.0, "wait": 999.0,
				"pose": &"lean", "activity": &"placa"},
		],
	},
	# Tres fidels més perquè l'església pugui omplir-se de debò durant
	# l'acte públic del Rector Andrés.
	{
		"id": &"habitant_mercat_oest",
		"seed": 4209,
		"home": &"mercat_oest",
		"goes_to_church": true,
		"spawn": Vector3(36.0, 0.1, 62.0),
		"yaw": PI,
		"route": [Vector3(36.0, 0.1, 62.0), Vector3(40.0, 0.1, 54.0)],
		"speed": 0.76,
		"wait": 1.9,
		"seat": Vector3(-3.3, 0.2, -4.2),
		"seat_yaw": 0.0,
		"schedule": [
			{"hours": MARKET_MORNING_HOURS, "position": Vector3(41.2, 0.1, 43.4), "yaw": -PI * 0.5,
				"route": [Vector3(41.2, 0.1, 43.4), Vector3(38.2, 0.1, 31.0)], "speed": 0.72,
				"wait": 2.2, "pose": &"", "activity": &"mercat"},
			{"hours": PLAZA_DUSK_HOURS, "position": Vector3(-4.6, 0.1, -8.4), "yaw": PI * 0.25,
				"route": [Vector3(-4.6, 0.1, -8.4)], "speed": 0.0, "wait": 999.0,
				"pose": &"lean", "activity": &"placa"},
		],
	},
	{
		"id": &"habitant_mercat_sud",
		"seed": 4210,
		"home": &"mercat_sud",
		"goes_to_church": true,
		"spawn": Vector3(33.0, 0.1, 44.0),
		"yaw": 0.0,
		"route": [Vector3(33.0, 0.1, 44.0), Vector3(40.0, 0.1, 46.0)],
		"speed": 0.8,
		"wait": 2.1,
		"seat": Vector3(3.3, 0.2, -4.2),
		"seat_yaw": 0.0,
		"schedule": [
			{"hours": MARKET_MORNING_HOURS, "position": Vector3(38.2, 0.1, 31.0), "yaw": PI * 0.5,
				"route": [Vector3(38.2, 0.1, 31.0), Vector3(41.2, 0.1, 43.4)], "speed": 0.72,
				"wait": 2.4, "pose": &"", "activity": &"mercat"},
			{"hours": PLAZA_DUSK_HOURS, "position": Vector3(5.4, 0.1, -8.2), "yaw": -PI * 0.75,
				"route": [Vector3(5.4, 0.1, -8.2)], "speed": 0.0, "wait": 999.0,
				"pose": &"lean", "activity": &"placa"},
		],
	},
	{
		"id": &"habitant_sud_extra",
		"seed": 4211,
		"home": &"sud_extra",
		"goes_to_church": true,
		"spawn": Vector3(-10.0, 0.1, 44.0),
		"yaw": PI * 0.5,
		"route": [Vector3(-10.0, 0.1, 44.0), Vector3(-2.0, 0.1, 48.0)],
		"speed": 0.74,
		"wait": 2.0,
		"seat": Vector3(0.0, 0.2, -7.2),
		"seat_yaw": 0.0,
		"schedule": [
			{"hours": MARKET_MORNING_HOURS, "position": Vector3(45.2, 0.1, 41.4), "yaw": PI,
				"route": [Vector3(45.2, 0.1, 41.4), Vector3(41.2, 0.1, 43.4)], "speed": 0.7,
				"wait": 2.2, "pose": &"", "activity": &"mercat"},
			{"hours": PLAZA_DUSK_HOURS, "position": Vector3(0.0, 0.11, 5.32), "yaw": PI,
				"route": [Vector3(0.0, 0.11, 5.32)], "speed": 0.0, "wait": 999.0,
				"pose": &"sit", "activity": &"placa"},
		],
	},
]


## Franja horària d'una llista de franges que conté l'hora donada (o buit).
static func band_at_hour(bands: Array, hour: float) -> Dictionary:
	for raw in bands:
		if raw is Dictionary:
			var band: Dictionary = raw as Dictionary
			if is_in_hours(hour, band.get("hours", [])):
				return band
	return {}


## Cert si l'hora indicada (0..24) cau dins d'una franja de pregària.
static func is_prayer_hour(hour: float) -> bool:
	var h := fposmod(hour, 24.0)
	for raw in PRAYER_PERIODS:
		if not (raw is Array) or (raw as Array).size() < 2:
			continue
		var start := fposmod(float(raw[0]), 24.0)
		var end := fposmod(float(raw[1]), 24.0)
		if start <= end:
			if h >= start and h < end:
				return true
		elif h >= start or h < end:
			return true
	return false


## Hora actual del joc segons l'autoload `DayNight` (-1 si no existeix).
static func current_hour() -> float:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return -1.0
	var clock := tree.root.get_node_or_null("DayNight")
	if clock == null:
		return -1.0
	return float(clock.get("time_of_day"))


static func is_prayer_time_now() -> bool:
	var h := current_hour()
	return h >= 0.0 and is_prayer_hour(h)


## Habitants genèrics que van a resar a l'església.
static func church_habitants() -> Array:
	var out: Array = []
	for raw in HABITANTS:
		if bool((raw as Dictionary).get("goes_to_church", false)):
			out.append(raw)
	return out


## Habitants genèrics que no trepitgen mai l'església.
static func never_church_habitants() -> Array:
	var out: Array = []
	for raw in HABITANTS:
		if not bool((raw as Dictionary).get("goes_to_church", false)):
			out.append(raw)
	return out


## Visitants únics que també van a l'església.
static func unique_church_visitors() -> Array:
	return UNIQUE_CHURCH_VISITORS


## Cert si un NPC únic amb aquest nom va a l'església a les hores de pregària.
static func unique_name_visits_church(npc_name: String) -> bool:
	for raw in UNIQUE_CHURCH_VISITORS:
		if String((raw as Dictionary).get("name", "")) == npc_name:
			return true
	return false


## Node autoload de l'arbre (o null si no hi és, com en proves aïllades).
static func _autoload_node(node_name: String) -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null(node_name)


## Cert si l'Església ha d'estar en **mode assemblea**: tots els fidels que la
## visiten han de ser-hi a qualsevol hora fins que es pronunciï el discurs
## pendent del camí del Rector Andrés (l'acte públic o la proclamació final).
## L'estat es dedueix dels flags de Successió; no és un booleà persistent nou.
static func church_assembly_pending(dm: Node = null, qm: Node = null) -> bool:
	if dm == null:
		dm = _autoload_node("DialogueManager")
	if dm == null or not dm.has_method("get_flag"):
		return false
	if qm == null:
		qm = _autoload_node("QuestManager")
	if qm != null:
		if qm.has_method("is_completed") and bool(qm.call("is_completed", &"successio")):
			return false
		if qm.has_method("is_failed") and bool(qm.call("is_failed", &"successio")):
			return false
	var get_flag := func(flag: String, fallback: Variant = false) -> Variant:
		return dm.call("get_flag", flag, fallback)
	if String(get_flag.call("successio_candidat", "")) != "andres":
		return false
	if bool(get_flag.call("andres_mort", false)):
		return false
	if bool(get_flag.call("successio_resolta", false)):
		return false
	var act_done := bool(get_flag.call("successio_andres_acte_fet", false))
	var pilar_dead := bool(get_flag.call("pilar_morta", false))
	if not act_done:
		if pilar_dead:
			return true
		return bool(get_flag.call("successio_andres_congregacio", false))
	# Un cop fet l'acte, l'assemblea només torna quan la següent aparició del
	# Rector davant la congregació és la proclamació final.
	return _andres_armed_fronts_resolved(get_flag)


## Cert si la guàrdia, en Carlos i el camp ja estan resolts per proclamar el
## Rector Andrés (mateixes condicions que `condition_start` de `capella.json`).
static func _andres_armed_fronts_resolved(get_flag: Callable) -> bool:
	var carlos := bool(get_flag.call("successio_andres_carlos", false)) \
		or bool(get_flag.call("carlos_mort", false))
	var javier := bool(get_flag.call("successio_andres_javier", false)) \
		or bool(get_flag.call("javier_mort", false)) \
		or bool(get_flag.call("assalt_camp_guanyat", false))
	var sargento := bool(get_flag.call("successio_andres_sargento", false)) \
		or bool(get_flag.call("sargento_mort", false))
	return carlos and javier and sargento


## Franges de presència a l'església: sempre durant l'assemblea, o les hores de
## pregària normals la resta del temps.
static func church_presence_hours(dm: Node = null, qm: Node = null) -> Array:
	if church_assembly_pending(dm, qm):
		return []
	return PRAYER_PERIODS.duplicate(true)


## Franges d'absència d'El Raso per als fidels: tot el dia durant l'assemblea
## (són dins l'església), o només les hores de pregària.
static func church_absence_hours(dm: Node = null, qm: Node = null) -> Array:
	if church_assembly_pending(dm, qm):
		return ALL_DAY_HOURS.duplicate(true)
	return PRAYER_PERIODS.duplicate(true)

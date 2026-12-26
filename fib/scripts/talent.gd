class_name Talent
## Registre central dels talents del personatge.
##
## Cada talent declara l'habilitat (atribut) a la qual està lligat i el mínim
## que cal tenir-hi. Els punts de talent són genèrics: es guanyen en els nivells
## primers (1, 2, 3, 5, 7, 11...) i es poden gastar en qualsevol talent sempre
## que es compleixi el mínim de l'habilitat.
##
## Els talents bàsics són l'arrel de cada branca: costen 1 punt i requereixen
## `min_ability = 0`. Més endavant s'hi afegiran talents de 10, 25, 50, 75 i 100.
## Els efectes concrets viuen als sistemes que els apliquen (combat, salut,
## durabilitat, detecció, diàleg i mercat); aquest fitxer només és el registre.

# --- Identificadors -----------------------------------------------------------

const AILLAMENT := &"aillament"
const MANTENIMENT := &"manteniment"
const ULTIM_ALE := &"ultim_ale"
const PELL_DURA := &"pell_dura"
const TIRADOR := &"tirador"
const GUARDIA_FERMA := &"guardia_ferma"
const POLVORA_BRUTA := &"polvora_bruta"
const SOBRECARREGA := &"sobrecarrega"
const VEU_FERMA := &"veu_ferma"
const PAS_SILENCIOS := &"pas_silencios"
const REGATEIG := &"regateig"

## Talents bàsics: l'arrel de cada branca, costen 1 punt i no exigeixen un
## mínim d'habilitat. Els talents avançats futurs (mínims 10, 25, 50, 75 i 100)
## s'afegiran a `ALL`, no pas aquí.
const BASIC: Array[StringName] = [
	AILLAMENT, MANTENIMENT, ULTIM_ALE, PELL_DURA,
	TIRADOR, GUARDIA_FERMA, POLVORA_BRUTA, SOBRECARREGA,
	VEU_FERMA, PAS_SILENCIOS, REGATEIG,
]

## Tots els talents, en ordre de visualització (per perícia, combat i social).
const ALL: Array[StringName] = BASIC

# --- Balanç dels efectes ------------------------------------------------------

## Bonificació de mal per als talents de combat ofensius (Tirador, Pólvora
## bruta i Sobrecàrrega).
const DAMAGE_BONUS := 0.10
## Reducció de desgast de les armes amb el talent Manteniment.
const WEAR_REDUCTION := 0.15
## PV màxims extra amb el talent Pell dura.
const MAX_HP_BONUS := 10.0
## Multiplicador del mal a distància mentre es bloqueja amb Guàrdia ferma.
const BLOCK_RANGED_MULT := 0.75
## Reducció del mal de Voltage amb el talent Aïllament.
const VOLTAGE_REDUCTION := 0.15
## Multiplicador de detecció mentre vas ajupit amb Pas silenciós.
const CROUCH_DETECTION_MULT := 0.85
## Autoritat efectiva extra en els controls de diàleg amb Veu ferma.
const AUTHORITY_DIALOGUE_BONUS := 10
## Preus amb Regateig: comprar més barat i vendre més car.
const MARKET_BUY_MULT := 0.95
const MARKET_SELL_MULT := 1.05

## Talent ofensiu que millora cada tipus de mal. La Violència no hi és perquè
## el seu talent bàsic és defensiu (Guàrdia ferma).
const DAMAGE_TALENTS := {
	Attribute.PLOM: TIRADOR,
	Attribute.ROVELL: POLVORA_BRUTA,
	Attribute.VOLTAGE: SOBRECARREGA,
}

# --- Definicions --------------------------------------------------------------

## Cada entrada declara:
##   ability     → atribut al qual pertany el talent.
##   min_ability → valor mínim d'aquell atribut per poder-lo aprendre.
##   cost        → punts de talent que consumeix.
##   name        → nom visible (català).
##   description → efecte explicat en una línia.
const DEFS := {
	AILLAMENT: {
		"ability": Attribute.ELECTRONICA,
		"min_ability": 0,
		"cost": 1,
		"name": "Aïllament",
		"description": "Reps un 15% menys de mal de Voltage.",
	},
	MANTENIMENT: {
		"ability": Attribute.MECANICA,
		"min_ability": 0,
		"cost": 1,
		"name": "Manteniment",
		"description": "Les armes perden un 15% menys de durabilitat.",
	},
	ULTIM_ALE: {
		"ability": Attribute.MEDICINA,
		"min_ability": 0,
		"cost": 1,
		"name": "Últim alè",
		"description": "Un cop per dia de joc, un mal letal et deixa a 1 PV.",
	},
	PELL_DURA: {
		"ability": Attribute.SUPERVIVENCIA,
		"min_ability": 0,
		"cost": 1,
		"name": "Pell dura",
		"description": "+10 PV màxims.",
	},
	TIRADOR: {
		"ability": Attribute.PLOM,
		"min_ability": 0,
		"cost": 1,
		"name": "Tirador",
		"description": "+10% de mal amb armes de Plom.",
	},
	GUARDIA_FERMA: {
		"ability": Attribute.VIOLENCIA,
		"min_ability": 0,
		"cost": 1,
		"name": "Guàrdia ferma",
		"description": "Mentre bloqueges, els trets et fan un 25% menys de mal.",
	},
	POLVORA_BRUTA: {
		"ability": Attribute.ROVELL,
		"min_ability": 0,
		"cost": 1,
		"name": "Pólvora bruta",
		"description": "+10% de mal amb armes de Rovell.",
	},
	SOBRECARREGA: {
		"ability": Attribute.VOLTAGE,
		"min_ability": 0,
		"cost": 1,
		"name": "Sobrecàrrega",
		"description": "+10% de mal amb armes de Voltage.",
	},
	VEU_FERMA: {
		"ability": Attribute.AUTORITAT,
		"min_ability": 0,
		"cost": 1,
		"name": "Veu ferma",
		"description": "+10 d'Autoritat efectiva en els diàlegs.",
	},
	PAS_SILENCIOS: {
		"ability": Attribute.ASTUCIA,
		"min_ability": 0,
		"cost": 1,
		"name": "Pas silenciós",
		"description": "Ajupit, els enemics et detecten un 15% més a prop.",
	},
	REGATEIG: {
		"ability": Attribute.MERCAT_NEGRE,
		"min_ability": 0,
		"cost": 1,
		"name": "Regateig",
		"description": "Compres un 5% més barat i vens un 5% més car.",
	},
}


# --- Consultes ----------------------------------------------------------------

## Cert si l'identificador correspon a un talent registrat.
static func is_valid(id: StringName) -> bool:
	return DEFS.has(id)


## Definició completa d'un talent ({} si no existeix).
static func definition(id: StringName) -> Dictionary:
	return DEFS.get(id, {}) as Dictionary


## Habilitat a la qual està lligat el talent.
static func ability_of(id: StringName) -> StringName:
	return StringName(definition(id).get("ability", &""))


## Mínim d'habilitat per aprendre'l.
static func min_ability(id: StringName) -> int:
	return int(definition(id).get("min_ability", 0))


## Punts de talent que costa.
static func cost(id: StringName) -> int:
	return maxi(1, int(definition(id).get("cost", 1)))


## Nom visible del talent.
static func display_name(id: StringName) -> String:
	return String(definition(id).get("name", String(id)))


## Descripció curta de l'efecte.
static func description(id: StringName) -> String:
	return String(definition(id).get("description", ""))


## Cert si és un talent bàsic (cap mínim d'habilitat).
static func is_basic(id: StringName) -> bool:
	return min_ability(id) <= 0


## Talents lligats a una habilitat concreta, en l'ordre de `ALL`.
static func for_ability(ability: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for id in ALL:
		if ability_of(id) == ability:
			out.append(id)
	return out

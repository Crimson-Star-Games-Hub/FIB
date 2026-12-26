class_name Faction
## Registre central de les faccions del món de FIB i de la seva relació amb el
## jugador.
##
## La relació és un valor enter entre `MIN_RELATION` (-100) i `MAX_RELATION`
## (+100). Totes les faccions comencen a 0 (neutral) excepte la Guàrdia
## Atlàntica, que comença a -100 (enemiga declarada).
##
## Els valors de relació viuen a `GameState.relations` (`FactionRelations`);
## aquest fitxer només conté les definicions (ids, noms, descripcions i valors
## inicials). Per afegir-hi una facció nova n'hi ha prou d'afegir-la a `ALL`,
## `DISPLAY_NAMES`, `DESCRIPTIONS` i `DEFAULT_RELATIONS`.

# --- Faccions principals ------------------------------------------------------
const CONFEDERACIO_EBRE := &"confederacio_ebre"
const SEGONA_GRAN_HORDA := &"segona_gran_horda"
const TECNAT_AL_ANDALUS := &"tecnat_al_andalus"

# --- Faccions secundàries -----------------------------------------------------
const JESUITES := &"jesuites"
const TERRA_LLIURE := &"terra_lliure"
const BARONS_DE_JEREZ := &"barons_de_jerez"
const GUARDIA_ATLANTICA := &"guardia_atlantica"

## Faccions que decideixen el rumb del món.
const MAIN: Array[StringName] = [
	CONFEDERACIO_EBRE,
	SEGONA_GRAN_HORDA,
	TECNAT_AL_ANDALUS,
]

## Faccions més petites, locals o especialitzades.
const SECONDARY: Array[StringName] = [
	JESUITES,
	TERRA_LLIURE,
	BARONS_DE_JEREZ,
	GUARDIA_ATLANTICA,
]

## Totes les faccions, en ordre de visualització.
const ALL: Array[StringName] = [
	CONFEDERACIO_EBRE, SEGONA_GRAN_HORDA, TECNAT_AL_ANDALUS,
	JESUITES, TERRA_LLIURE, BARONS_DE_JEREZ, GUARDIA_ATLANTICA,
]

# --- Rang de la relació -------------------------------------------------------
const MIN_RELATION := -100
const MAX_RELATION := 100

## Nom visible de cada facció.
const DISPLAY_NAMES := {
	CONFEDERACIO_EBRE: "Confederació del Ebre",
	SEGONA_GRAN_HORDA: "Segona Gran Horda",
	TECNAT_AL_ANDALUS: "Tecnat d'Al-Andalus",
	JESUITES: "Jesuïtes",
	TERRA_LLIURE: "Terra Lliure",
	BARONS_DE_JEREZ: "Barons de Jerez",
	GUARDIA_ATLANTICA: "Guàrdia Atlàntica",
}

## Descripció curta de cada facció (per a la interfície).
const DESCRIPTIONS := {
	CONFEDERACIO_EBRE: "El bloc de pobles i milícies que controla el curs del riu. Comerç, aigua i ordre a canvi de lleialtat.",
	SEGONA_GRAN_HORDA: "La massa de supervivents armats que es mou a cops de conquesta. Respecta la força i la fam.",
	TECNAT_AL_ANDALUS: "Els senyors de la tecnologia del sud: energia, drons i xarxes que ningú més no sap mantenir.",
	JESUITES: "Orde religiós i científic que reparteix menjar i consells a canvi de fe i obediència.",
	TERRA_LLIURE: "Cèl·lules independistes que no accepten cap amo. Sabotatge, guerrilla i refugi per als fugitius.",
	BARONS_DE_JEREZ: "Senyors del vi i del contraban. Els seus cellers són bancs i els seus favors, deutes.",
	GUARDIA_ATLANTICA: "La força expedicionària que vigilava la costa abans del virus. Et considera un enemic.",
}

## Relació inicial amb el jugador. Les que no hi són comencen a 0.
const DEFAULT_RELATIONS := {
	GUARDIA_ATLANTICA: -100,
}

## Llindars dels estats de relació, de més alta a més baixa.
const RELATION_THRESHOLDS := [
	{"min": 80, "label": "ALIAT"},
	{"min": 40, "label": "DE CONFIANÇA"},
	{"min": 1, "label": "CORDIAL"},
	{"min": 0, "label": "NEUTRAL"},
	{"min": -39, "label": "DESCONFIAT"},
	{"min": -79, "label": "HOSTIL"},
	{"min": -100, "label": "ENEMIC"},
]


## El nom visible d'una facció.
static func display_name(faction: StringName) -> String:
	return String(DISPLAY_NAMES.get(faction, String(faction)))


## La descripció d'una facció.
static func description(faction: StringName) -> String:
	return String(DESCRIPTIONS.get(faction, ""))


## Cert si la facció és principal (no secundària).
static func is_main(faction: StringName) -> bool:
	return faction in MAIN


## Relació amb què comença una facció.
static func default_relation(faction: StringName) -> int:
	return int(DEFAULT_RELATIONS.get(faction, 0))


## Normalitza un identificador desconegut a &"" per seguretat.
static func sanitize(faction: StringName) -> StringName:
	return faction if faction in ALL else &""


## Etiqueta de l'estat de relació (NEUTRAL, CORDIAL, HOSTIL...).
static func relation_label(value: int) -> String:
	var v := clampi(value, MIN_RELATION, MAX_RELATION)
	for threshold in RELATION_THRESHOLDS:
		if v >= int(threshold["min"]):
			return String(threshold["label"])
	return "NEUTRAL"

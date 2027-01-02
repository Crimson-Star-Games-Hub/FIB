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

# --- Gent del lloc ------------------------------------------------------------
const RASO := &"raso"
const VANDALO := &"vandalo"
const ARRABAL := &"arrabal"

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

## Els pobles i bandes amb qui es conviu. No compten com a aliances de missió.
const LOCAL: Array[StringName] = [RASO, VANDALO, ARRABAL]

## Totes les faccions, en ordre de visualització.
const ALL: Array[StringName] = [
	CONFEDERACIO_EBRE, SEGONA_GRAN_HORDA, TECNAT_AL_ANDALUS,
	JESUITES, TERRA_LLIURE, BARONS_DE_JEREZ, GUARDIA_ATLANTICA,
	RASO, VANDALO, ARRABAL,
]

# --- Rang de la relació -------------------------------------------------------
const MIN_RELATION := -100
const MAX_RELATION := 100
## Per sota d'aquesta relació no et venen res ni et deixen entrar.
const REFUSAL_RELATION := -40
## A partir d'aquesta relació et tracten com un amic.
const FRIEND_RELATION := 40
## Descompte o recàrrec amb la relació al límit (±20 %).
const MAX_PRICE_SHIFT := 0.2

## Frases en acostar-t'hi. Pendents de revisió humana (vegeu `TO DO.md`).
const GREETING_WARM := "M'alegro de veure't."
const GREETING_COLD := "No vull tractes amb tu."

## Nom visible de cada facció.
const DISPLAY_NAMES := {
	CONFEDERACIO_EBRE: "Confederació del Ebre",
	SEGONA_GRAN_HORDA: "Segona Gran Horda",
	TECNAT_AL_ANDALUS: "Tecnat d'Al-Andalus",
	JESUITES: "Jesuïtes",
	TERRA_LLIURE: "Terra Lliure",
	BARONS_DE_JEREZ: "Barons de Jerez",
	GUARDIA_ATLANTICA: "Guàrdia Atlàntica",
	RASO: "El Raso",
	VANDALO: "Vàndalos",
	ARRABAL: "El Arrabal",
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
	RASO: "La gent del poble i els guàrdies de l'Alcalde.",
	VANDALO: "La banda que manava a El Raso i que ara viu amagada a les afores.",
	ARRABAL: "Els veïns que viuen a les portes de Ciudad Caos.",
}

## Relació inicial amb el jugador. Les que no hi són comencen a 0.
const DEFAULT_RELATIONS := {
	GUARDIA_ATLANTICA: -100,
}

## Bàndols enfrontats a la guerra de l'Ebre: la CdE i la Segona Gran Horda
## són enemigues naturals. Accepta tant l'id de facció com l'equip de combat
## de les batalles (`cde`/`horda`).
const WAR_SIDES := {
	CONFEDERACIO_EBRE: &"cde",
	SEGONA_GRAN_HORDA: &"horda",
	&"cde": &"cde",
	&"horda": &"horda",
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


## Relació amb què comença una facció.
static func default_relation(faction: StringName) -> int:
	return int(DEFAULT_RELATIONS.get(faction, 0))


## Normalitza un identificador desconegut a &"" per seguretat.
static func sanitize(faction: StringName) -> StringName:
	return faction if faction in ALL else &""


## Bàndol de guerra (`cde` o `horda`) d'una facció o d'un equip de combat.
## Buit si l'identificador no pertany a cap dels dos bàndols.
static func war_side(id: StringName) -> StringName:
	return StringName(WAR_SIDES.get(id, &""))


## Cert si dos faccions o equips de guerra són enemics naturals entre ells.
static func are_natural_enemies(a: StringName, b: StringName) -> bool:
	var side_a := war_side(a)
	var side_b := war_side(b)
	return side_a != &"" and side_b != &"" and side_a != side_b


## Cert si la facció no vol tractes amb el jugador: hi està enemistada o el busca.
static func rejects_player(faction: StringName) -> bool:
	return faction != &"" and (GameState.get_faction_relation(faction) <= REFUSAL_RELATION \
		or GameState.crimes.is_wanted(faction))


## Part del preu que canvia segons la relació: positiva per als amics.
static func price_shift(faction: StringName) -> float:
	if faction == &"":
		return 0.0
	return MAX_PRICE_SHIFT * float(GameState.get_faction_relation(faction)) / float(MAX_RELATION)


## El que et diu algú de la facció quan t'hi acostes (buit si ni fu ni fa).
static func greeting(faction: StringName) -> String:
	if rejects_player(faction):
		return GREETING_COLD
	if faction != &"" and GameState.get_faction_relation(faction) >= FRIEND_RELATION:
		return GREETING_WARM
	return ""


## Etiqueta de l'estat de relació (NEUTRAL, CORDIAL, HOSTIL...).
static func relation_label(value: int) -> String:
	var v := clampi(value, MIN_RELATION, MAX_RELATION)
	for threshold in RELATION_THRESHOLDS:
		if v >= int(threshold["min"]):
			return String(threshold["label"])
	return "NEUTRAL"

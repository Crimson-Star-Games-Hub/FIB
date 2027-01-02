class_name Attribute
## Definició central dels 11 atributs del personatge i dels 4 tipus de mal.
##
## Atributs de perícia:
##   Electrònica, Mecànica, Medicina, Supervivència
## Atributs de combat (només habilitat ofensiva: el mal fet creix un 1 % per
## punt; no donen cap defensa innata — aquella ve de l'armadura i dels talents):
##   Plom, Violència, Rovell, Voltage
## Atributs socials:
##   Autoritat, Astúcia, Mercat negre

# --- Atributs de perícia -----------------------------------------------------
const ELECTRONICA := &"electronica"
const MECANICA := &"mecanica"
const MEDICINA := &"medicina"
const SUPERVIVENCIA := &"supervivencia"

# --- Atributs de combat (= tipus de mal) ------------------------------------
const PLOM := &"plom"
const VIOLENCIA := &"violencia"
const ROVELL := &"rovell"
const VOLTAGE := &"voltage"

# --- Atributs socials --------------------------------------------------------
const AUTORITAT := &"autoritat"
const ASTUCIA := &"astucia"
const MERCAT_NEGRE := &"mercat_negre"

# Tots els atributs, en ordre de visualització.
const ALL: Array[StringName] = [
	ELECTRONICA, MECANICA, MEDICINA, SUPERVIVENCIA,
	PLOM, VIOLENCIA, ROVELL, VOLTAGE,
	AUTORITAT, ASTUCIA, MERCAT_NEGRE,
]

# Els 4 atributs de combat: equivalen als 4 tipus de mal.
const DAMAGE_TYPES: Array[StringName] = [PLOM, VIOLENCIA, ROVELL, VOLTAGE]

# Grups de visualització (pantalla de personatge i creació).
const SKILL_ATTRIBUTES: Array[StringName] = [
	ELECTRONICA, MECANICA, MEDICINA, SUPERVIVENCIA,
]
const COMBAT_ATTRIBUTES: Array[StringName] = [PLOM, VIOLENCIA, ROVELL, VOLTAGE]
const SOCIAL_ATTRIBUTES: Array[StringName] = [AUTORITAT, ASTUCIA, MERCAT_NEGRE]

# Nom visible (català) de cada atribut.
const DISPLAY_NAMES := {
	ELECTRONICA: "Electrònica",
	MECANICA: "Mecànica",
	MEDICINA: "Medicina",
	SUPERVIVENCIA: "Supervivència",
	PLOM: "Plom",
	VIOLENCIA: "Violència",
	ROVELL: "Rovell",
	VOLTAGE: "Voltage",
	AUTORITAT: "Autoritat",
	ASTUCIA: "Astúcia",
	MERCAT_NEGRE: "Mercat negre",
}

# Descripció curta de cada atribut (per a la interfície).
const DESCRIPTIONS := {
	ELECTRONICA: "Panys electrònics, bateries i millores d'armes elèctriques.",
	MECANICA: "Fabricar i modificar armes i objectes; també serveix per forçar portes i panys.",
	MEDICINA: "Augmenta la curació dels consumibles mèdics i permet fabricar-ne.",
	SUPERVIVENCIA: "Augmenta la salut màxima i la curació del menjar; permet cuinar racions i remeis.",
	PLOM: "Mal amb armes balístiques: +1 % per punt d'atribut.",
	VIOLENCIA: "Mal cos a cos: +1 % per punt d'atribut. Augmenta la capacitat de càrrega.",
	ROVELL: "Mal amb armes de Rovell: +1 % per punt d'atribut.",
	VOLTAGE: "Mal amb armes de Voltage: +1 % per punt d'atribut. Els arcs sovint no gasten càrrega.",
	AUTORITAT: "Convicció i intimidació: en combat, l'atacant intimidat fa menys mal.",
	ASTUCIA: "Et detecten menys ajupit i guanyes més experiència i punts en pujar de nivell.",
	MERCAT_NEGRE: "Negociació de preus: compres més barat i vens més car.",
}

# Límit màxim d'un atribut. No es pot superar mai.
const MAX_VALUE := 100
# Límit mínim (no es poden tenir atributs negatius).
const MIN_VALUE := 0


## El nom visible d'un atribut.
static func display_name(attr: StringName) -> String:
	return String(DISPLAY_NAMES.get(attr, String(attr)))


## La descripció d'un atribut.
static func description(attr: StringName) -> String:
	return String(DESCRIPTIONS.get(attr, ""))


## Cert si l'atribut correspon a un tipus de mal.
static func is_damage_type(attr: StringName) -> bool:
	return attr in DAMAGE_TYPES


## Un atribut desconegut es normalitza a Electrònica per seguretat.
static func sanitize(attr: StringName) -> StringName:
	if attr in ALL:
		return attr
	return ELECTRONICA

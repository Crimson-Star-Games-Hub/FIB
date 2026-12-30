class_name Attribute
## Definició central dels 11 atributs del personatge i dels 4 tipus de mal.
##
## Atributs de perícia:
##   Electrònica, Mecànica, Medicina, Supervivència
## Atributs de combat (cadascun és alhora habilitat ofensiva i
## resistència defensiva al seu tipus de mal):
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

# Els 4 atributs de combat: equivalen als 4 tipus de mal i resistència.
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
	ELECTRONICA: "Pirateig d'ordinadors, portes electròniques i armament elèctric.",
	MECANICA: "Modificar armes de plom, violència i rovell; construir objectes i kits.",
	MEDICINA: "Primers auxilis, curar ferides i coneixement de drogues i medecines.",
	SUPERVIVENCIA: "Orientació, coneixement de criatures, cuinar i remeis cassolans. Augmenta la salut màxima.",
	PLOM: "Habilitat amb armes balístiques. Resisteix el mal de tipus Plom.",
	VIOLENCIA: "Combat cos a cos i força bruta. Resisteix el mal de tipus Violència.",
	ROVELL: "Armes de foc makeshift post-apocalíptiques. Resisteix el mal de tipus Rovell.",
	VOLTAGE: "Habilitat amb armes d'alta tecnologia. Resisteix el mal de tipus Voltage.",
	AUTORITAT: "Intimidar, liderar o convèncer. Pot intimidar enemics en combat.",
	ASTUCIA: "Enganyar, passar desapercebut i forçar panys. Augmenta l'experiència obtinguda.",
	MERCAT_NEGRE: "Comerç i negociació de preus de les Vaines.",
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


## Cert si l'atribut correspon a un tipus de mal/resistència.
static func is_damage_type(attr: StringName) -> bool:
	return attr in DAMAGE_TYPES


## Un atribut desconegut es normalitza a Electrònica per seguretat.
static func sanitize(attr: StringName) -> StringName:
	if attr in ALL:
		return attr
	return ELECTRONICA

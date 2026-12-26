class_name CharacterStats
extends Resource
## Atributs, nivell i experiència del personatge.
##
## Gestiona la corba d'experiència, la pujada de nivell (5 punts + bonus
## d'Astúcia), els punts de talent dels nivells primers i l'assignació de punts
## als atributs amb límit de 100.

signal xp_changed(xp: int, xp_to_next: int)
signal level_up(new_level: int, points_gained: int)
signal points_changed(unspent: int)
signal talent_points_changed(points: int)
signal attribute_changed(attr: StringName, new_value: int)

# --- Balanç (tot configurable) ---------------------------------------------

## XP base per pujar de nivell. L'XP necessari creix cada nivell amb la corba.
const BASE_XP_TO_LEVEL := 100.0
## Exponent de la corba d'XP. xp_seguent = BASE * nivell^EXP (creix cada nivell).
const XP_CURVE_EXPONENT := 1.5
## Punts d'atribut que es repen en pujar de nivell (abans del bonus d'Astúcia).
const POINTS_PER_LEVEL := 5
## Astúcia: punts extra = floor(Astúcia / AQUEST_VALOR). Amb Astúcia 100 → +10.
const ASTUCIA_BONUS_DIVISOR := 10.0
## Astúcia: multiplicador d'XP = 1 + Astúcia * AQUEST. Amb Astúcia 100 → ×2.
const ASTUCIA_XP_PER_POINT := 0.01

# --- Creació de personatge ---------------------------------------------------
## Valor inicial de cada atribut en crear un personatge nou.
const CREATION_BASE := 1
## Punts que reparteix el jugador entre els atributs en crear-lo.
const CREATION_POINTS := 20
## Valor màxim que pot assolir un atribut durant la creació.
const CREATION_MAX := 10

# --- Estat ------------------------------------------------------------------

## Nivell actual (comença en 1).
var level: int = 1
## Experiència acumulada cap al següent nivell.
var xp: int = 0
## Punts d'atribut pendents d'assignar.
var unspent_points: int = 0
## Punts de talent pendents de gastar (un per nivell primer).
var talent_points: int = 0
## Valors dels atributs (StringName -> int), tots 0..MAX_VALUE.
var attributes: Dictionary = {}


func _init(start_level: int = 1) -> void:
	level = maxi(1, start_level)
	talent_points = talent_points_for_level(level)
	for attr in Attribute.ALL:
		attributes[attr] = 0


## Valors inicials que proposa la pantalla de creació: tots els atributs a
## `CREATION_BASE`, llestos perquè el jugador hi reparteixi `CREATION_POINTS`.
static func creation_defaults() -> Dictionary:
	var attrs := {}
	for attr in Attribute.ALL:
		attrs[attr] = CREATION_BASE
	return attrs


## Cert si el nivell dóna un punt de talent. L'1 compta encara que no sigui
## primer: és el punt inicial del personatge.
static func is_talent_level(level: int) -> bool:
	if level < 1:
		return false
	if level == 1:
		return true
	if level == 2:
		return true
	if level % 2 == 0:
		return false
	var divisor := 3
	while divisor * divisor <= level:
		if level % divisor == 0:
			return false
		divisor += 2
	return true


## Punts de talent que corresponen a un nivell concret (inclou el de l'1).
static func talent_points_for_level(level: int) -> int:
	var total := 0
	for i in range(1, maxi(1, level) + 1):
		if is_talent_level(i):
			total += 1
	return total


# --- Consultes ---------------------------------------------------------------

## XP necessari per passar del nivell actual al següent.
func xp_to_next_level() -> int:
	return maxi(1, roundi(BASE_XP_TO_LEVEL * pow(float(level), XP_CURVE_EXPONENT)))


## Valor actual d'un atribut (0 si no existeix).
func get_attribute(attr: StringName) -> int:
	return int(attributes.get(Attribute.sanitize(attr), 0))


## Multiplicador d'XP aplicat segons l'Astúcia (>= 1.0).
func xp_multiplier() -> float:
	return 1.0 + float(get_attribute(Attribute.ASTUCIA)) * ASTUCIA_XP_PER_POINT


## Punts extra que dóna l'Astúcia en pujar de nivell.
func astucia_level_bonus() -> int:
	return floori(float(get_attribute(Attribute.ASTUCIA)) / ASTUCIA_BONUS_DIVISOR)


## Punts totals repen en pujar de nivell (base + bonus d'Astúcia).
func points_for_level_up() -> int:
	return POINTS_PER_LEVEL + astucia_level_bonus()


# --- Experimentació ----------------------------------------------------------

## Afegeix XP (bruts). Aplica el multiplicador d'Astúcia i processa les
## pujades de nivell corresponents. Retorna els nivells guanyats.
func gain_xp(base_amount: int) -> int:
	if base_amount <= 0:
		return 0
	var effective := maxi(1, roundi(float(base_amount) * xp_multiplier()))
	xp += effective
	var levels_gained := 0
	while xp >= xp_to_next_level():
		xp -= xp_to_next_level()
		level += 1
		var gained := points_for_level_up()
		unspent_points += gained
		levels_gained += 1
		if is_talent_level(level):
			talent_points += 1
			talent_points_changed.emit(talent_points)
		level_up.emit(level, gained)
		points_changed.emit(unspent_points)
	xp_changed.emit(xp, xp_to_next_level())
	return levels_gained


# --- Assignació de punts -----------------------------------------------------

## Assigna `count` punts a un atribut. Respeeta el límit de 100 i els punts
## disponibles. Retorna els punts realment assignats.
func allocate_points(attr: StringName, count: int = 1) -> int:
	attr = Attribute.sanitize(attr)
	if count <= 0 or unspent_points <= 0:
		return 0
	var current := get_attribute(attr)
	var room := Attribute.MAX_VALUE - current
	var assignable := mini(mini(count, room), unspent_points)
	if assignable <= 0:
		return 0
	attributes[attr] = current + assignable
	unspent_points -= assignable
	attribute_changed.emit(attr, attributes[attr])
	points_changed.emit(unspent_points)
	return assignable


## Assigna exactament un punt. Retorna cert si ha reeixit.
func allocate_point(attr: StringName) -> bool:
	return allocate_points(attr, 1) == 1


## Gasta punts de talent. Retorna cert si hi havia prou punts.
func spend_talent_points(count: int = 1) -> bool:
	if count <= 0 or talent_points < count:
		return false
	talent_points -= count
	talent_points_changed.emit(talent_points)
	return true


## Canvia un atribut a un valor concret (només proves/debug). Es retalla a 0..100.
func set_attribute(attr: StringName, value: int) -> void:
	attr = Attribute.sanitize(attr)
	var clamped := clampi(value, Attribute.MIN_VALUE, Attribute.MAX_VALUE)
	attributes[attr] = clamped
	attribute_changed.emit(attr, clamped)
	# Els canvis d'Supervivència alteren els PV màxims; notifica també la salut.
	xp_changed.emit(xp, xp_to_next_level())

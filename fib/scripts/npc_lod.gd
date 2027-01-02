extends RefCounted
## Freqüència d'actualització d'un NPC segons la distància a la càmera.
##
## De prop, l'NPC s'actualitza a cada fotograma, com sempre. Més lluny, la
## postura es refresca menys sovint i el moviment es calcula en passos més
## llargs: recorre la mateixa distància en el mateix temps, però costa una
## fracció. Els NPCs actius (combat, fugida, acompanyants, converses, brot...)
## no es redueixen mai: ho decideix `NPC.needs_full_rate()`.
##
## Sense càmera (tests, menús) tothom va a freqüència completa.

enum Level { FULL, MID, FAR }

## Fins a aquesta distància (metres) no es redueix res.
const MID_DISTANCE := 25.0
## A partir d'aquesta distància s'aplica el nivell més baix.
const FAR_DISTANCE := 55.0
## Marge per no saltar d'un nivell a l'altre a la frontera.
const HYSTERESIS := 2.0
## Cada quants fotogrames es refresca la postura, per nivell.
const ANIMATION_STEPS: Array[int] = [1, 2, 5]
## Cada quants tics de física es mou, per nivell.
const PHYSICS_STEPS: Array[int] = [1, 2, 6]
## Un soldat en una batalla gran no pot deixar de lluitar, però tampoc no cal que hi
## vagi a cada fotograma: distàncies més curtes i passos menys llargs que per a la gent del carrer.
const TROOP_MID := 13.0
const TROOP_FAR := 34.0
const TROOP_STEPS: Array[int] = [1, 2, 4]
## Per sota d'aquest FOV (graus) es mira per una mira d'augment.
const ZOOM_FOV := 40.0
## Segons entre comprovacions de distància.
const CHECK_INTERVAL := 0.25

var level: Level = Level.FULL
var _check_left := 0.0
var _troop := false
var _tick := 0
var _acc := 0.0


## `phase` reparteix els NPCs perquè no s'actualitzin tots al mateix tic.
func _init(phase: int = 0) -> void:
	_tick = phase
	_check_left = CHECK_INTERVAL * float(phase % 8) / 8.0


## Nivell que toca a `distance`, tenint en compte el nivell actual.
static func level_for(distance: float, current: Level, troop := false) -> Level:
	var far_edge := (TROOP_FAR if troop else FAR_DISTANCE) - (HYSTERESIS if current == Level.FAR else 0.0)
	var mid_edge := (TROOP_MID if troop else MID_DISTANCE) - (HYSTERESIS if current != Level.FULL else 0.0)
	if distance >= far_edge:
		return Level.FAR
	if distance >= mid_edge:
		return Level.MID
	return Level.FULL


## Per una mira d'augment, qui és lluny es veu de prop i s'ha de moure com a prop.
static func zoom_factor(fov: float) -> float:
	return minf(1.0, tan(deg_to_rad(fov) * 0.5) / tan(deg_to_rad(ZOOM_FOV) * 0.5))


## Actualitza el nivell. Retorna cert si ha canviat.
func refresh(npc: Node3D, delta: float, full_rate: bool, troop := false) -> bool:
	_troop = troop
	var wanted := level
	if full_rate:
		wanted = Level.FULL
		_check_left = 0.0
	else:
		_check_left -= delta
		if _check_left > 0.0:
			return false
		_check_left = CHECK_INTERVAL
		var cam := npc.get_viewport().get_camera_3d()
		wanted = Level.FULL if cam == null else level_for(
			cam.global_position.distance_to(npc.global_position) * zoom_factor(cam.fov), level, troop)
	if wanted == level:
		return false
	level = wanted
	return true


func is_full() -> bool:
	return level == Level.FULL


func animation_step() -> int:
	return (TROOP_STEPS if _troop else ANIMATION_STEPS)[level]


## Temps que ha de simular aquest tic, o 0.0 si toca saltar-se'l.
func consume(delta: float) -> float:
	_acc += delta
	_tick += 1
	if _tick % (TROOP_STEPS if _troop else PHYSICS_STEPS)[level] != 0:
		return 0.0
	var step := _acc
	_acc = 0.0
	return step

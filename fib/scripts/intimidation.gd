class_name Intimidation
extends RefCounted
## Estat d'intimidació d'un enemic o d'un NPC hostil.
##
## L'Autoritat del jugador pot fer que un atacant orgànic s'arronsi al veure
## que no aconsegueix fer-li mal. La probabilitat és la meitat de l'Autoritat
## (Autoritat 100 → 50%) i el mal que fa l'atacant intimidat es redueix un
## 10% + Autoritat/5 (Autoritat 100 → 30% menys), fins que acaba el combat.
## Els robots no es deixen intimidar.

# --- Balanç (tot configurable) ---------------------------------------------

## La probabilitat d'intimidar és Autoritat / AQUEST valor, en percentatge.
const AUTHORITY_DIVISOR := 2.0
## Reducció base del mal mentre l'atacant està intimidat (10%).
const DAMAGE_REDUCTION_BASE := 0.10
## Reducció extra per punt d'Autoritat: 0.002 = 0.2% (Autoritat/5 en punts).
const DAMAGE_REDUCTION_PER_AUTHORITY := 0.002
## Sostre de seguretat perquè el mal mai no quedi negatiu ni anul·lat del tot.
const MAX_DAMAGE_REDUCTION := 0.90
## Segons mínims entre intents d'intimidació del mateix atacant.
const ATTEMPT_COOLDOWN := 1.0
## Segons sense contacte de combat abans de considerar el combat acabat.
const COMBAT_END_GRACE := 5.0

# --- Estat -----------------------------------------------------------------

## Cert mentre l'atacant està intimidat.
var intimidated := false

var _cooldown := 0.0
var _break_timer := 0.0
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	_rng.randomize()


# --- Fórmules ---------------------------------------------------------------

## Fracció de probabilitat [0..1] d'intimidar amb aquesta Autoritat.
## Autoritat 100 → 0.5 (50%).
static func chance(authority: int) -> float:
	return clampf(float(authority) / (100.0 * AUTHORITY_DIVISOR), 0.0, 1.0)


## Fracció de mal que es redueix mentre l'atacant està intimidat.
## Autoritat 100 → 0.30 (30%); Autoritat 50 → 0.20; Autoritat 0 → 0.10.
static func damage_reduction(authority: int) -> float:
	var extra := float(maxi(0, authority)) * DAMAGE_REDUCTION_PER_AUTHORITY
	return clampf(DAMAGE_REDUCTION_BASE + extra, 0.0, MAX_DAMAGE_REDUCTION)


# --- Consultes --------------------------------------------------------------

## Multiplicador de mal que ha d'aplicar l'atacant: 1.0 si no està intimidat.
func damage_multiplier(authority: int) -> float:
	if not intimidated:
		return 1.0
	return 1.0 - damage_reduction(authority)


## Cert si es pot intentar intimidar ara (ni intimidat ni en cooldown).
func can_attempt() -> bool:
	return not intimidated and _cooldown <= 0.0


## Segons que falten per al pròxim intent (0 si ja es pot).
func cooldown_left() -> float:
	return maxf(0.0, _cooldown)


# --- Accions ----------------------------------------------------------------

## Avança el cooldown i tanca el combat si l'atacant perd el contacte.
## `engaged` és cert mentre el combat segueix actiu. Retorna cert si la
## intimidació s'ha esvaït perquè el combat s'ha acabat.
func advance(delta: float, engaged: bool) -> bool:
	_cooldown = maxf(0.0, _cooldown - delta)
	if engaged:
		_break_timer = 0.0
		return false
	if not intimidated:
		_break_timer = 0.0
		return false
	_break_timer += delta
	if _break_timer < COMBAT_END_GRACE:
		return false
	reset()
	return true


## Intenta intimidar l'atacant. `allowed` és fals per als robots i qualsevol
## enemic immune. `roll` permet fixar la tirada [0..1] a les proves; si és
## negatiu, es genera a l'atzar. Retorna cert només la primera vegada que
## l'atacant queda intimidat.
func try_intimidate(authority: int, allowed := true, roll := -1.0) -> bool:
	if not allowed or not can_attempt():
		return false
	_cooldown = ATTEMPT_COOLDOWN
	if roll < 0.0:
		roll = _rng.randf()
	var odds := chance(authority)
	if GameState.has_talent(Talent.PRESENCIA):
		odds += Talent.INTIMIDATION_BONUS
	if roll >= odds:
		return false
	intimidated = true
	return true


## Torna a l'estat normal (combat nou, enemic calmant-se o mort).
func reset() -> void:
	intimidated = false
	_cooldown = 0.0
	_break_timer = 0.0

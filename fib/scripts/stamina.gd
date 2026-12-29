class_name Stamina
extends RefCounted
## Resistència del jugador: la gasten córrer, bloquejar i els cops forts, i es
## recupera sola en deixar de fer-ho. Si s'esgota del tot, cal refer-se una mica
## abans de tornar-hi. Caminar, disparar i els cops normals no en gasten.
##
## L'estat viu a `GameState.stamina`; no es desa: en carregar comences fresc.

# --- Balanç -------------------------------------------------------------------
const MAX := 100.0
## Punts per segon corrent (uns 7 segons d'esprint seguits).
const SPRINT_COST := 14.0
## Cost d'aturar un cop: proporcional al mal, amb un mínim.
const BLOCK_COST_PER_DAMAGE := 0.8
const BLOCK_MIN_COST := 12.0
const HEAVY_COST := 30.0
## Recuperació per segon, i pausa abans de començar-la.
const REGEN := 24.0
const REGEN_DELAY := 0.8
## Amb la guàrdia alçada es recupera molt més a poc a poc.
const REGEN_BLOCKING_MULT := 0.3
## Esgotat, no es pot tornar a fer res fins a recuperar això.
const RECOVERED_AT := 25.0

var current := MAX
var exhausted := false
var _rest := 0.0


func reset() -> void:
	current = MAX
	exhausted = false
	_rest = 0.0


func ratio() -> float:
	return current / MAX


## Gasta fins a `amount`. Retorna la fracció que s'ha pogut pagar [0..1].
func spend(amount: float) -> float:
	if amount <= 0.0:
		return 1.0
	if exhausted:
		return 0.0
	var paid := minf(current, amount)
	current -= paid
	_rest = REGEN_DELAY
	if current <= 0.0:
		exhausted = true
	return paid / amount


## Atura un cop amb la guàrdia. Retorna la fracció del mal que atura.
func block(damage: float) -> float:
	return spend(maxf(BLOCK_MIN_COST, damage * BLOCK_COST_PER_DAMAGE))


func tick(delta: float, blocking: bool) -> void:
	if _rest > 0.0:
		_rest -= delta
		return
	current = minf(MAX, current + REGEN * (REGEN_BLOCKING_MULT if blocking else 1.0) * delta)
	if current >= RECOVERED_AT:
		exhausted = false

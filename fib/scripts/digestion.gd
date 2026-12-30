class_name Digestion
extends RefCounted
## El que s'ha menjat cura a poc a poc i només quan no es lluita: les benes
## continuen sent el que salva enmig d'un combat. L'estat viu a `GameState`.

## PV que torna per segon.
const HP_PER_SECOND := 1.0
## Segons sense donar ni rebre cap cop abans de tornar a pair.
const COMBAT_PAUSE := 6.0
## Qui sap cuinar i triar el menjar en treu més: +1 % per punt de Supervivència.
const SURVIVAL_BONUS := 0.01

## PV que encara ha de donar el que s'ha menjat.
var pending := 0.0
var _pause := 0.0


func reset() -> void:
	pending = 0.0
	_pause = 0.0


## PV que dóna un aliment a qui té aquesta Supervivència.
static func heal_for(def: ItemDef, survival: int) -> float:
	return def.heal_amount * (1.0 + float(survival) * SURVIVAL_BONUS)


func interrupt() -> void:
	_pause = COMBAT_PAUSE


## Avança el temps i cura. Retorna els PV recuperats.
func tick(delta: float, health: Health) -> float:
	if _pause > 0.0:
		_pause -= delta
		return 0.0
	if pending <= 0.0 or health == null or health.is_dead():
		return 0.0
	var amount := minf(pending, HP_PER_SECOND * delta)
	pending -= amount
	var before := health.current_hp()
	health.set_current_hp(before + amount)
	if health.current_hp() >= health.max_hp():
		pending = 0.0
	return health.current_hp() - before

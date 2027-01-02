class_name PresaFront
extends RefCounted
## Estat dels tres llocs de la Presa, sense escena ni física: quanta
## resistència queda a cadascun i quan cau. Un lloc només cedeix si hi ha
## atacants i ningú que el defensi; mentre s'hi lluita, aguanta.

signal post_fallen(post: StringName)
signal post_retaken(post: StringName)

const FULL := 100.0
## Resistència que treu cada atacant per segon, i quants sumen com a molt.
const DRAIN_PER_ATTACKER := 2.2
const MAX_DRAINERS := 3
## El combustible entregat fa anar els cabrestants: les comportes resisteixen més.
const FUEL_DRAIN_FACTOR := 0.6
## Segons que cal tenir un lloc perdut sense cap enemic per recuperar-lo, i com queda.
const RETAKE_SECONDS := 8.0
const RETAKEN := 50.0

var integrity := {}
var fuelled := false
## Només qui defensa pot recuperar el que ha perdut.
var can_retake := false
## Quant de pressa cedeix la sala. Qui la defensa des del pont necessita temps per tornar-hi.
var hall_factor := 1.0
var _held := {}


func _init(has_fuel := false) -> void:
	fuelled = has_fuel
	for post in PresaForces.POSTS:
		integrity[post] = FULL


func has_fallen(post: StringName) -> bool:
	return float(integrity[post]) <= 0.0


func force_fall(post: StringName) -> void:
	integrity[post] = 0.0


func tick(delta: float, attackers: Dictionary, defenders: Dictionary) -> void:
	for post in PresaForces.POSTS:
		var n := mini(int(attackers.get(post, 0)), MAX_DRAINERS)
		if has_fallen(post) and can_retake:
			_try_retake(post, delta if n == 0 and int(defenders.get(post, 0)) > 0 else -INF)
		if has_fallen(post) or n == 0 or int(defenders.get(post, 0)) > 0:
			continue
		var rate := DRAIN_PER_ATTACKER * n
		if fuelled and post == PresaForces.POST_GATES:
			rate *= FUEL_DRAIN_FACTOR
		if post == PresaForces.POST_HALL:
			rate *= hall_factor
		integrity[post] = maxf(0.0, float(integrity[post]) - rate * delta)
		if has_fallen(post):
			post_fallen.emit(post)


func _try_retake(post: StringName, delta: float) -> void:
	_held[post] = maxf(0.0, float(_held.get(post, 0.0)) + delta)
	if float(_held[post]) >= RETAKE_SECONDS:
		_held[post] = 0.0
		integrity[post] = RETAKEN
		post_retaken.emit(post)


## On ha d'anar una colla que volia atacar `post`: si ja ha caigut, a la sala.
func next_target(post: StringName) -> StringName:
	return PresaForces.POST_HALL if has_fallen(post) else post


func percent(post: StringName) -> int:
	return ceili(float(integrity[post]))

class_name PresaFront
extends RefCounted
## Estat dels tres llocs de la Presa, sense escena ni física: quanta
## resistència queda a cadascun i quan cau. Un lloc només cedeix si hi ha
## atacants i ningú que el defensi; mentre s'hi lluita, aguanta.

signal post_fallen(post: StringName)

const FULL := 100.0
## Resistència que treu cada atacant per segon, i quants sumen com a molt.
const DRAIN_PER_ATTACKER := 2.2
const MAX_DRAINERS := 3
## El combustible entregat fa anar els cabrestants: les comportes resisteixen més.
const FUEL_DRAIN_FACTOR := 0.6

var integrity := {}
var fuelled := false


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
		if has_fallen(post) or n == 0 or int(defenders.get(post, 0)) > 0:
			continue
		var rate := DRAIN_PER_ATTACKER * n
		if fuelled and post == PresaForces.POST_GATES:
			rate *= FUEL_DRAIN_FACTOR
		integrity[post] = maxf(0.0, float(integrity[post]) - rate * delta)
		if has_fallen(post):
			post_fallen.emit(post)


## On ha d'anar una colla que volia atacar `post`: si ja ha caigut, a la sala.
func next_target(post: StringName) -> StringName:
	return PresaForces.POST_HALL if has_fallen(post) else post


func percent(post: StringName) -> int:
	return ceili(float(integrity[post]))

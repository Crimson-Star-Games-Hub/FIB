extends RefCounted
## Com caça un `MutantDog`: mossega amb preavís, se'n va de costat després de
## cada mossegada i, si n'hi ha d'altres esperant torn, els deixa passar i
## rodeja la presa. Els torns són els mateixos que els dels NPCs
## (`combat_director.gd`).

const Director := preload("res://scripts/combat_director.gd")

## Segons des que salta fins que tanca la boca (clip `Attack` de `build_dog.py`).
const BITE_TIME := 0.36
## Mentre salta encara avança, però ja gira poc: apartar-se el fa fallar.
const LUNGE_FACTOR := 0.8
const LUNGE_STOP := 1.5
const BITE_LEEWAY := 0.35
const BITE_DOT := 0.35
const BITE_TURN := 3.0
## Descans després de mossegar, en parts de l'espera entre atacs.
const REST_FACTOR := 0.7
## Distància a què rodeja i a què torna a perseguir de dret.
const CIRCLE_RADIUS := 2.7
const CHASE_AGAIN := 1.3
const VEER_SPEED := 3.8
const PROWL_SPEED := 1.9
const SPACING := 1.3
## Els gossos que es veuen entre ells s'avisen fins a aquesta distància.
const CALL_RANGE := 9.0
## Un cop així de fort (part de la vida) li talla la mossegada.
const STAGGER_SHARE := 0.12
const STAGGER_TIME := 0.4
const STAGGER_SPEED := 1.4
const POISE_TIME := 2.0
## Desnivell que no baixa mentre rodeja, i quant mira endavant.
const LEDGE := 0.2
const LEDGE_AHEAD := 0.9

var dog: Enemy
var _hunting: Node3D = null
var _bite_left := -1.0
var _rest := 0.0
var _stagger := 0.0
var _poise := 0.0
var _side := 1.0


func _init(owner_dog: Enemy) -> void:
	dog = owner_dog
	_side = 1.0 if dog.get_instance_id() % 2 == 0 else -1.0


func is_biting() -> bool:
	return _bite_left >= 0.0


func _still_hunts(who: Node3D) -> bool:
	return not dog.is_dead() and dog.is_in_combat() and _hunting == who


func leave() -> void:
	if _hunting != null and is_instance_valid(_hunting):
		Director.release(Director.STRIKE, _hunting, dog)
		Director.release(Director.ENGAGED, _hunting, dog)
	_hunting = null
	_bite_left = -1.0


## Un tic de caça. Cert si ja s'ha mogut; fals si toca perseguir de dret, que ho
## fa `Enemy`.
func tick(delta: float, prey: Node3D, ahead: Vector3, dist: float, level: bool) -> bool:
	if _hunting != prey:
		leave()
		_hunting = prey
		Director.claim(Director.ENGAGED, prey, dog, _still_hunts, 99)
	_rest = maxf(0.0, _rest - delta)
	_poise = maxf(0.0, _poise - delta)
	if is_biting():
		_bite_left -= delta
		dog.slide(ahead, dog.chase_speed * LUNGE_FACTOR if dist > LUNGE_STOP else 0.0, delta)
		dog.turn_towards(ahead, BITE_TURN * delta)
		if _bite_left <= 0.0:
			_land_bite(ahead, dist, level)
		return true
	if _stagger > 0.0:
		_stagger -= delta
		dog.slide(-ahead, STAGGER_SPEED if _is_safe(-ahead) else 0.0, delta)
		return true
	var turn := _rest <= 0.0 and Director.claim(Director.STRIKE, prey, dog, _still_hunts)
	if turn or not level or dist > CIRCLE_RADIUS + CHASE_AGAIN \
			or not dog.has_line_of_sight_to_player():
		return false
	_circle(prey, ahead, dist, delta)
	return true


## Corre en arc al voltant de la presa: de pressa just després de mossegar i a
## poc a poc mentre espera torn.
func _circle(prey: Node3D, ahead: Vector3, dist: float, delta: float) -> void:
	var side := Director.open_side(prey, dog, SPACING)
	if side != 0.0:
		_side = side
	var out := clampf((CIRCLE_RADIUS - dist) / 0.8, -1.0, 1.0)
	for attempt in 2:
		var way := (Vector3(-ahead.z, 0.0, ahead.x) * _side - ahead * out).normalized()
		if _is_safe(way):
			dog.slide(way, VEER_SPEED if _rest > 0.0 else PROWL_SPEED, delta)
			dog.turn_towards(way, 9.0 * delta)
			return
		_side = -_side
	dog.slide(ahead, 0.0, delta)
	dog.turn_towards(ahead, 9.0 * delta)


## Hi ha lloc per passar i terra on posar les potes.
func _is_safe(way: Vector3) -> bool:
	dog.sync_navigation()
	if dog.navigation().clearance(way) < 1.0:
		return false
	var from := dog.global_position + way * LEDGE_AHEAD + Vector3.UP * 0.5
	return not dog.get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * (0.5 + LEDGE), 1,
			[dog.get_rid()])).is_empty()


func begin_bite() -> void:
	_bite_left = BITE_TIME


func _land_bite(ahead: Vector3, dist: float, level: bool) -> void:
	_bite_left = -1.0
	_rest = dog.attack_cooldown * REST_FACTOR
	Director.release(Director.STRIKE, _hunting, dog)
	if level and dist <= dog.attack_range + BITE_LEEWAY and dog.faces(ahead, dist, BITE_DOT) \
			and dog.has_line_of_sight_to_player():
		dog.connect_attack()


## Rep un cop. Cert si l'acusa; mentre mossega, només els forts l'aturen.
func on_hit(applied: float, max_hp: float) -> bool:
	var strong := applied >= max_hp * STAGGER_SHARE and _poise <= 0.0
	if strong and _hunting != null:
		_poise = POISE_TIME
		_stagger = STAGGER_TIME
		if is_biting():
			_bite_left = -1.0
			_rest = dog.attack_cooldown * REST_FACTOR
	return strong or not is_biting()


## Quan un gos et troba, els que el veuen també venen.
func call_others(where: Vector3) -> void:
	for node in dog.get_tree().get_nodes_in_group("enemies"):
		var other := node as MutantDog
		if other == null or other == dog or other.is_dead() or other.is_in_combat() \
				or other.global_position.distance_to(dog.global_position) > CALL_RANGE:
			continue
		var up := Vector3.UP * 0.7
		if dog.get_world_3d().direct_space_state.intersect_ray(
				PhysicsRayQueryParameters3D.create(dog.global_position + up,
					other.global_position + up, 1, [dog.get_rid(), other.get_rid()])).is_empty():
			other.hear_noise(where)

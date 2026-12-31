class_name LockPickPuzzle
extends RefCounted
## Regles del minijoc de forçar panys, sense cap node: així es poden provar.
##
## És un pany de pitons de veritat. Mentre es fa girar el bombí només **un**
## pitó frega: és l'únic que es pot fixar, i cal trobar-lo palpant. Els altres
## salten lliures i tornen a baixar. El que frega puja a poc a poc i s'ha de
## deixar anar quan el seu tall queda a ran de la línia de tall. Si es passa de
## llarg, la ganzúa pateix i el darrer pitó fixat torna a caure.

enum Result { NONE, SET, SLIPPED, OVERSET, BROKEN, OPENED }

# --- Balanç ------------------------------------------------------------------
const PINS_MIN := 3
const PINS_MAX := 6
## Mecànica que demana el pany per cada pitó de més.
const LEVELS_PER_PIN := 7
## Alçada (0..1) on pot quedar el tall de cada pitó.
const CUT_MIN := 0.42
const CUT_MAX := 0.80
## Marge a banda i banda de la línia de tall, i el que hi suma cada punt de
## Mecànica que sobra.
const TOLERANCE_BASE := 0.060
const TOLERANCE_PER_POINT := 0.003
const TOLERANCE_MAX := 0.110
## Velocitats (recorregut per segon).
const BIND_SPEED := 0.42
const BIND_SPEED_PER_LEVEL := 0.008
const FREE_SPEED := 2.4
const FALL_SPEED := 3.0
## Desgast de la ganzúa: 1.0 = es trenca.
const OVERSET_WEAR := 0.34
## Desgast per segon d'empènyer un pitó que ja no pot pujar més.
const TOP_WEAR := 0.45

var cuts: PackedFloat32Array = []
var heights: PackedFloat32Array = []
var fixed: Array[bool] = []
## Ordre en què freguen els pitons.
var order: Array[int] = []
var tolerance := TOLERANCE_BASE
var bind_speed := BIND_SPEED
var current := 0
var wear := 0.0
var lifting := false
var opened := false


func _init(level: int, skill: int, rng: RandomNumberGenerator = null) -> void:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	var count := pin_count(level)
	tolerance = tolerance_for(level, skill)
	bind_speed = BIND_SPEED + BIND_SPEED_PER_LEVEL * level
	for i in count:
		cuts.append(rng.randf_range(CUT_MIN, CUT_MAX))
		heights.append(0.0)
		fixed.append(false)
		order.insert(rng.randi_range(0, order.size()), i)


static func pin_count(level: int) -> int:
	return clampi(PINS_MIN + level / LEVELS_PER_PIN, PINS_MIN, PINS_MAX)


static func tolerance_for(level: int, skill: int) -> float:
	return minf(TOLERANCE_BASE + TOLERANCE_PER_POINT * maxi(0, skill - level), TOLERANCE_MAX)


## Pitó que frega ara, o -1 si ja són tots fixats.
func binding() -> int:
	for pin in order:
		if not fixed[pin]:
			return pin
	return -1


func fixed_count() -> int:
	return fixed.count(true)


func is_aligned(pin: int) -> bool:
	return absf(heights[pin] - cuts[pin]) <= tolerance


## Mou la ganzúa a un altre pitó. Amb un pitó aixecat no es pot.
func move_to(pin: int) -> bool:
	pin = clampi(pin, 0, cuts.size() - 1)
	if lifting or opened or pin == current:
		return false
	current = pin
	return true


## Avança el temps. `push` és cert mentre el jugador aixeca el pitó.
func tick(delta: float, push: bool) -> Result:
	if opened:
		return Result.NONE
	_drop_loose(delta, push)
	if push:
		return _lift(delta)
	if lifting:
		lifting = false
		return _release()
	return Result.NONE


## Ganzúa nova després de trencar-se'n una: tot el que hi havia fixat cau.
func replace_pick() -> void:
	wear = 0.0
	lifting = false
	for i in fixed.size():
		fixed[i] = false


func _lift(delta: float) -> Result:
	if fixed[current]:
		return Result.NONE
	lifting = true
	var binds := current == binding()
	heights[current] = minf(1.0, heights[current] + (bind_speed if binds else FREE_SPEED) * delta)
	if binds and heights[current] > cuts[current] + tolerance:
		return _overset()
	if heights[current] >= 1.0:
		return _strain(TOP_WEAR * delta)
	return Result.NONE


func _release() -> Result:
	if current != binding() or not is_aligned(current):
		return Result.SLIPPED
	fixed[current] = true
	heights[current] = cuts[current]
	if binding() == -1:
		opened = true
		return Result.OPENED
	return Result.SET


## Passar-se de llarg: el pitó cau, la ganzúa pateix i es perd l'últim fixat.
func _overset() -> Result:
	heights[current] = 0.0
	lifting = false
	var last := fixed_count() - 1
	if last >= 0:
		fixed[order[last]] = false
	var broke := _strain(OVERSET_WEAR)
	return broke if broke == Result.BROKEN else Result.OVERSET


func _strain(amount: float) -> Result:
	wear += amount
	if wear < 1.0:
		return Result.NONE
	lifting = false
	return Result.BROKEN


## Els pitons que ningú aguanta tornen avall amb la molla.
func _drop_loose(delta: float, push: bool) -> void:
	for i in heights.size():
		if not fixed[i] and not (i == current and (push or lifting)):
			heights[i] = maxf(0.0, heights[i] - FALL_SPEED * delta)

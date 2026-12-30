class_name WeaponMechanism
extends RefCounted
## Peces mòbils d'una arma en primera persona: corredora, forrellat, palanca,
## bomba, martell i canons basculants. Cada peça és un node del GLB (vegeu
## `weapon_magazines.py`) i aquí es diu com es mou entre tancada (0) i oberta (1).
##
## Les semiautomàtiques i automàtiques reculen soles a cada tret i les que en tenen
## es queden obertes en buidar el carregador. Les de repetició (Mauser, Winchester i
## Remington) s'accionen a mà després del tret: la mà segueix la peça.

## Surt una beina; `index` és la recambra a les armes que en deixen caure unes quantes.
signal ejected(index: int)

# --- Cicle automàtic (segons) ------------------------------------------------
const RECOIL_BACK := 0.035
const RECOIL_RETURN := 0.065
## Obertura amb què queda retinguda la corredora.
const LOCKED_OPEN := 0.92
## Temps que triga a tancar-se quan es deixa anar.
const RELEASE_TIME := 0.07
const CYLINDER_TIME := 0.09
## Part de l'obertura que cal perquè salti la beina.
const EJECT_AT := 0.75
## Armes que guarden les beines fins que s'obren, i quantes n'hi caben.
const KEEPS_SPENT := {&"colt_python": 6, &"escopeta_rovell": 2}

## Cicle manual (segons des del tret): comença a obrir, oberta, comença a tancar, tancada.
const MANUAL := {
	&"mauser_m43": [0.40, 0.66, 0.74, 1.00],
	&"winchester_94": [0.18, 0.40, 0.44, 0.66],
	&"remington_870": [0.20, 0.40, 0.46, 0.68],
}
## Temps que té la mà per anar al forrellat i tornar.
const REACH_TIME := 0.22
## Armes que es queden obertes amb l'últim tret.
const LOCKS_OPEN: Array[StringName] = [
	&"pistola_plom", &"glock_17", &"colt_1911", &"pistola_casolana", &"m4a1", &"dragunov_svd",
]

## Moviments de cada peça: ["move", desplaçament, inici, final] o
## ["turn", eix, angle, pivot, inici, final]; inici i final són fraccions de l'obertura.
const SLIDE_MOVE := ["move", Vector3(0.0, 0.0, 0.034), 0.0, 1.0]
const PARTS := {
	&"pistola_plom": {
		"Slide": [SLIDE_MOVE],
		"Hammer": [["turn", Vector3.RIGHT, 0.55, Vector3(0.0, 0.032, 0.037), 0.0, 0.7]],
	},
	&"glock_17": {"Slide": [SLIDE_MOVE]},
	&"colt_1911": {
		"Slide": [SLIDE_MOVE],
		"Hammer": [["turn", Vector3.RIGHT, 0.55, Vector3(0.0, 0.032, 0.037), 0.0, 0.7]],
	},
	&"colt_python": {
		"Hammer": [["turn", Vector3.RIGHT, 0.55, Vector3(0.0, 0.050, 0.022), 0.0, 1.0]],
	},
	&"pistola_casolana": {"Bolt": [["move", Vector3(0.0, 0.0, 0.019), 0.0, 1.0]]},
	&"uzi": {
		"Bolt": [["move", Vector3(0.0, 0.0, 0.055), 0.0, 1.0]],
		"Handle": [["move", Vector3(0.0, 0.0, 0.060), 0.0, 1.0]],
	},
	&"mp5": {
		"Bolt": [["move", Vector3(0.0, 0.0, 0.055), 0.0, 1.0]],
		"Handle": [["move", Vector3(0.0, 0.0, 0.070), 0.0, 1.0]],
	},
	&"ak47": {"Bolt": [["move", Vector3(0.0, 0.0, 0.070), 0.0, 1.0]]},
	&"m4a1": {"Bolt": [["move", Vector3(0.0, 0.0, 0.058), 0.0, 1.0]]},
	&"cetme_c": {
		"Bolt": [["move", Vector3(0.0, 0.0, 0.070), 0.0, 1.0]],
		"Handle": [["move", Vector3(0.0, 0.0, 0.080), 0.0, 1.0]],
	},
	&"dragunov_svd": {"Bolt": [["move", Vector3(0.0, 0.0, 0.075), 0.0, 1.0]]},
	&"mauser_m43": {
		"Bolt": [["turn", Vector3.BACK, 1.20, Vector3(0.0, 0.064, 0.0), 0.0, 0.38],
			["move", Vector3(0.0, 0.0, 0.078), 0.38, 1.0]],
		"Sleeve": [["move", Vector3(0.0, 0.0, 0.078), 0.38, 1.0]],
	},
	&"winchester_94": {
		"Lever": [["turn", Vector3.RIGHT, 0.72, Vector3(0.0, 0.014, -0.066), 0.0, 1.0]],
		"Bolt": [["move", Vector3(0.0, 0.0, 0.052), 0.15, 1.0]],
		"Hammer": [["turn", Vector3.RIGHT, 0.35, Vector3(0.0, 0.054, 0.012), 0.3, 1.0]],
	},
	&"remington_870": {
		"Pump": [["move", Vector3(0.0, 0.0, 0.046), 0.0, 1.0]],
		"Bolt": [["move", Vector3(0.0, 0.0, 0.066), 0.0, 1.0]],
	},
	&"escopeta_rovell": {
		"Barrels": [["turn", Vector3.RIGHT, -0.62, Vector3(0.0, 0.016, -0.042), 0.0, 1.0]],
	},
}
## Manetes que només es mouen a mà: amb el tret es queden quietes.
const HANDLE := "Handle"
## Peça que segueix cada mà mentre l'agafa.
const RIDES := {
	&"remington_870": {"l": "Pump"},
	&"escopeta_rovell": {"l": "Barrels"},
	&"winchester_94": {"r": "Lever"},
}
## Part del gir de la peça que fa el canell en accionar-la.
const WRIST_SHARE := 0.35
const CYLINDER_CENTER := Vector3(0.0, 0.0473, 0.0)

var _id: StringName = &""
## Nom de la peça → [node, transformació de repòs, obertura aplicada].
var _parts: Dictionary = {}
var _cylinder: Node3D
var _cylinder_rest := Transform3D.IDENTITY
var _shot := -1.0
## Cert si la beina de l'últim tret encara és dins.
var _chambered := false
## Beines gastades dins de cada arma de `KEEPS_SPENT`; es conserven en canviar d'arma.
var _spent: Dictionary = {}
var _time_scale := 1.0
## Obertura que mana la recàrrega.
var _hand_open := 0.0
var _locked := false
var _release := 0.0


func setup(id: StringName, model: Node3D) -> void:
	_id = id
	_parts.clear()
	_shot = -1.0
	_chambered = false
	_hand_open = 0.0
	_locked = false
	_release = 0.0
	_cylinder = null
	if model == null:
		return
	for part in PARTS.get(id, {}):
		var node := model.find_child(part, true, false) as Node3D
		if node != null:
			_parts[part] = [node, node.transform, 0.0]
	_cylinder = model.find_child("Cylinder", true, false) as Node3D
	if _cylinder != null:
		_cylinder_rest = _cylinder.transform


## Tret. `cooldown` és el temps fins al següent: el cicle manual hi ha de cabre.
func fire(cooldown: float, last_round: bool) -> void:
	_eject()
	if KEEPS_SPENT.has(_id):
		_spent[_id] = mini(int(_spent.get(_id, 0)) + 1, KEEPS_SPENT[_id])
	else:
		_chambered = true
	_shot = 0.0
	_locked = last_round and LOCKS_OPEN.has(_id)
	_time_scale = 1.0
	if MANUAL.has(_id) and cooldown > 0.0:
		var total: float = MANUAL[_id][3] + (REACH_TIME if not RIDES.has(_id) else 0.0)
		_time_scale = maxf(1.0, total / cooldown)


## L'arma ja és buida en agafar-la.
func set_locked(on: bool) -> void:
	_locked = on and LOCKS_OPEN.has(_id)
	_release = 0.0
	apply()


func is_locked() -> bool:
	return _locked


## Deixa anar la corredora retinguda.
func release() -> void:
	if _locked:
		_locked = false
		_release = 1.0


## Obertura feta a mà durant la recàrrega (0..1).
func set_hand_open(amount: float) -> void:
	_hand_open = amount


func _eject() -> void:
	if _chambered:
		_chambered = false
		ejected.emit(0)


## L'arma és oberta: en cauen totes les beines gastades.
func dump_spent() -> void:
	var count: int = _spent.get(_id, 0)
	_spent.erase(_id)
	for i in range(count):
		ejected.emit(i)


## Lloc, en espai de l'arma, de la peça d'on cauen les beines.
func spent_frame() -> Transform3D:
	if is_instance_valid(_cylinder):
		return _cylinder.transform * _cylinder_rest.affine_inverse()
	return ride("l") if KEEPS_SPENT.has(_id) else Transform3D.IDENTITY


func _eject_time() -> float:
	if not MANUAL.has(_id):
		return RECOIL_BACK * EJECT_AT
	return lerpf(MANUAL[_id][0], MANUAL[_id][1], EJECT_AT)


func stop_cycle() -> void:
	_eject()
	_shot = -1.0
	if is_instance_valid(_cylinder):
		_cylinder.transform = _cylinder_rest


func advance(delta: float) -> void:
	_release = maxf(0.0, _release - delta / RELEASE_TIME)
	if _shot >= 0.0:
		_shot += delta * _time_scale
		_spin_cylinder()
		if _shot >= _eject_time():
			_eject()
		if _shot > _cycle_length():
			stop_cycle()
	apply()


func _cycle_length() -> float:
	return MANUAL[_id][3] + REACH_TIME if MANUAL.has(_id) \
		else maxf(RECOIL_BACK + RECOIL_RETURN, CYLINDER_TIME)


## Obertura actual del mecanisme.
func open_amount() -> float:
	var held := LOCKED_OPEN if _locked else LOCKED_OPEN * _release
	return maxf(maxf(_shot_open(), held), _hand_open)


func _shot_open() -> float:
	if _shot < 0.0:
		return 0.0
	if MANUAL.has(_id):
		var t: Array = MANUAL[_id]
		return smoothstep(t[0], t[1], _shot) * (1.0 - smoothstep(t[2], t[3], _shot))
	if _shot < RECOIL_BACK:
		return _shot / RECOIL_BACK
	return clampf(1.0 - (_shot - RECOIL_BACK) / RECOIL_RETURN, 0.0, 1.0)


## Pes de la mà dreta al forrellat després del tret (0..1).
func right_reach() -> float:
	if _shot < 0.0 or not MANUAL.has(_id) or RIDES.has(_id):
		return 0.0
	var t: Array = MANUAL[_id]
	return smoothstep(t[0] - REACH_TIME, t[0], _shot) \
		* (1.0 - smoothstep(t[3], t[3] + REACH_TIME, _shot))


func apply() -> void:
	for part in _parts:
		var data: Array = _parts[part]
		var amount := _hand_open if part == HANDLE else open_amount()
		if is_equal_approx(amount, data[2]) or not is_instance_valid(data[0]):
			continue
		data[2] = amount
		(data[0] as Node3D).transform = _motion(part, amount) * (data[1] as Transform3D)


## El tambor gira una sisena part a cada tret; en acabar, la vista és la mateixa.
func _spin_cylinder() -> void:
	if not is_instance_valid(_cylinder):
		return
	var turn := smoothstep(0.0, CYLINDER_TIME, _shot) * TAU / 6.0
	_cylinder.transform = _about(CYLINDER_CENTER, Basis(Vector3.BACK, turn)) * _cylinder_rest


## Desplaçament d'una peça respecte del repòs, en espai de l'arma.
func _motion(part: String, amount: float) -> Transform3D:
	var out := Transform3D.IDENTITY
	for step in PARTS[_id][part]:
		if step[0] == "move":
			out = Transform3D(Basis.IDENTITY, (step[1] as Vector3) * _ramp(step[2], step[3], amount)) * out
		else:
			out = _about(step[3], Basis(step[1] as Vector3, float(step[2]) * _ramp(step[4], step[5], amount))) * out
	return out


static func _ramp(from: float, to: float, amount: float) -> float:
	return clampf((amount - from) / (to - from), 0.0, 1.0)


static func _about(pivot: Vector3, turn: Basis) -> Transform3D:
	return Transform3D(turn, pivot - turn * pivot)


## Moviment que fa la mà del costat perquè agafa una peça (identitat si no en té).
func ride(side: String) -> Transform3D:
	var part: String = RIDES.get(_id, {}).get(side, "")
	if not _parts.has(part):
		return Transform3D.IDENTITY
	return _motion(part, _parts[part][2])


## Mà que acciona la maneta, agafada a `at`: la segueix, però gira menys que ella.
func follow_handle(hand: Transform3D, at: Vector3) -> Transform3D:
	var part := HANDLE if _parts.has(HANDLE) else "Bolt"
	if not _parts.has(part):
		return hand
	var motion := _motion(part, _parts[part][2])
	var turn := Basis(Quaternion.IDENTITY.slerp(motion.basis.get_rotation_quaternion(), WRIST_SHARE))
	return Transform3D(Basis.IDENTITY, motion * at - at) * _about(at, turn) * hand

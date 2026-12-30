class_name FirstPersonReload
extends Node3D
## Recàrrega en primera persona: on va la mà esquerra i què hi porta.
##
## Amb carregador, la mà el treu de l'arma (node `Magazine` del GLB), l'abaixa fora
## de la vista i en puja un de ple. Sense, hi porta munició solta (`HE_Municio.glb`)
## tantes vegades com `TRIPS`. El revòlver obre el tambor (node `Cylinder`).
## També obre i tanca el mecanisme de l'arma (`WeaponMechanism`): la corredora
## retinguda es deixa anar al final i, si el carregador era buit, la mà arma l'arma.
## Les postures de la mà venen de `weapon_grips.json` (`mag` o `load`).

const AMMO_PATH := "res://assets/models/hero_extra/HE_Municio.glb"
## On va la mà esquerra a buscar la munició (espai de la càmera, fora de la vista).
const POUCH := Vector3(-0.16, -0.62, -0.26)

# --- Moments amb carregador (fracció de la durada) ---------------------------
const GRAB := 0.14
const PULLED := 0.25
const DOWN := 0.38
const UP := 0.46
const ALIGNED := 0.64
const INSERTED := 0.76
const TAP := 0.84
## Cop de palmell que acaba d'encaixar el carregador (metres).
const TAP_PUSH := 0.012

# --- Moments amb munició solta -----------------------------------------------
const TRIPS_START := 0.16
const TRIPS_END := 0.90
## Dins de cada viatge: arribar a l'arma i acabar d'empènyer la munició.
const TRIP_AT := 0.56
const TRIP_IN := 0.74
const PUSH_IN := Vector3(0.0, 0.0, -0.022)
## Viatges a buscar munició. Per defecte, un.
const TRIPS := {
	&"pistola_casolana": 2, &"escopeta_rovell": 2, &"winchester_94": 3, &"remington_870": 3,
}

## Inici i final dels viatges a les armes que primer s'han d'obrir.
const TRIP_WINDOWS := {&"escopeta_rovell": [0.28, 0.82], &"mauser_m43": [0.22, 0.72]}
## Fins on empeny la mà a cada arma, si no és `PUSH_IN`.
const PUSHES := {
	&"escopeta_rovell": Vector3(0.0, 0.0, -0.034), &"mauser_m43": Vector3(0.0, -0.034, 0.0),
}
const HAND_BACK := 0.10

# --- Mecanismes: obrir, oberta, tancar, tancada (fracció de la durada) --------
const OPENINGS := {
	&"escopeta_rovell": [0.02, 0.15, 0.91, 0.99],
	&"mauser_m43": [0.08, 0.20, 0.80, 0.92],
	&"pistola_casolana": [0.03, 0.10, 0.90, 0.95],
}
## Moment en què es deixa anar la corredora o el forrellat retingut.
const RELEASE_AT := 0.86
## Armes que guarden les beines a dins i moment en què cauen, ja obertes.
const DUMP_AT := {&"escopeta_rovell": 0.13, &"colt_python": 0.17}
## Amb el carregador buit, a partir d'aquí la mà acciona la maneta.
const RACK_AT := 0.74
## Dins d'aquest tram: mà a la maneta, enrere del tot, deixada anar i tancada.
const RACK := [0.30, 0.54, 0.58, 0.68]
## Els dos cartutxos que queden a la recambra de l'escopeta, en espai de l'arma.
const BREECH_X := 0.0158
const SHELL_HOME := Vector3(0.0, 0.048, -0.0625)
const SHELL_SLIDE_TIME := 0.05

## Com surt el carregador: desplaçament (espai de l'arma) i gir sobre el seu cap.
## Els de l'AK i el Dragunov s'encaixen per davant i bascul·len.
const PULL_DEFAULT := [Vector3(0.0, -0.10, 0.022), 0.0]
const PULLS := {
	&"uzi": [Vector3(0.0, -0.14, 0.0), 0.0],
	&"mp5": [Vector3(0.0, -0.08, -0.01), 0.20],
	&"ak47": [Vector3(0.0, -0.06, -0.02), 0.45],
	&"m4a1": [Vector3(0.0, -0.09, 0.0), 0.0],
	&"cetme_c": [Vector3(0.0, -0.06, -0.02), 0.35],
	&"dragunov_svd": [Vector3(0.0, -0.06, -0.02), 0.35],
	&"taser_x26": [Vector3(0.0, 0.0, -0.09), 0.0],
}

# --- Tambor del revòlver -----------------------------------------------------
const CRANE := Vector3(-0.012, 0.024, 0.0)
const CRANE_ANGLE := deg_to_rad(100.0)
const CRANE_OPEN := 0.14
const CRANE_CLOSE := 0.86
const CRANE_TIME := 0.10

var _grip: Dictionary = {}
var _id: StringName = &""
var _time := -1.0
var _duration := 1.0
## Peça que porta la mà: el carregador de l'arma o la munició solta.
var _magazine: Node3D
var _magazine_rest := Transform3D.IDENTITY
var _pull := Transform3D.IDENTITY
var _ammo: Node3D
var _cylinder: Node3D
var _cylinder_rest := Transform3D.IDENTITY
## Claus del moviment: [moment, posició de la mà].
var _keys: Array = []
var _mechanism: WeaponMechanism
var _racking := false
var _shells: Array[Node3D] = []


## Prepara les peces mòbils de l'arma. `model` pot ser null (sense peces).
func setup(id: StringName, grip: Dictionary, model: Node3D, mechanism: WeaponMechanism) -> void:
	_mechanism = mechanism
	_racking = false
	_id = id
	_grip = grip
	_time = -1.0
	_magazine = model.find_child("Magazine", true, false) as Node3D if model != null else null
	_cylinder = model.find_child("Cylinder", true, false) as Node3D if model != null else null
	if _ammo != null:
		_ammo.free()
		_ammo = null
	if _magazine != null:
		_magazine_rest = _magazine.transform
		_pull = _pull_transform()
	if _cylinder != null:
		_cylinder_rest = _cylinder.transform
	if _grip.has("load"):
		_ammo = ammo_piece(_grip["load"]["piece"])
		if _ammo != null:
			add_child(_ammo)
	_shells.clear()
	var barrels := model.find_child("Barrels", true, false) if model != null else null
	if barrels != null and _ammo != null:
		for i in range(2):
			var shell := _ammo.duplicate() as Node3D
			barrels.add_child(shell)
			_shells.append(shell)


func _pull_transform() -> Transform3D:
	var spec: Array = PULLS.get(_id, PULL_DEFAULT)
	var mesh := _magazine as MeshInstance3D
	var pivot := Vector3.ZERO
	if mesh != null:
		var box := _magazine_rest * mesh.get_aabb()
		pivot = box.get_center() + Vector3.UP * box.size.y * 0.5
	var turn := Transform3D(Basis(Vector3.RIGHT, spec[1]), Vector3.ZERO)
	return Transform3D(Basis.IDENTITY, pivot + (spec[0] as Vector3)) * turn \
		* Transform3D(Basis.IDENTITY, -pivot)


## Una peça solta de `HE_Municio.glb`, amagada i sense pare.
static func ammo_piece(piece: String) -> MeshInstance3D:
	var scene := load(AMMO_PATH) as PackedScene
	if scene == null:
		return null
	var root := scene.instantiate()
	var node := root.find_child(piece, true, false) as MeshInstance3D
	if node != null:
		node.owner = null
		node.get_parent().remove_child(node)
		HeroWeaponLibrary.apply_materials(node)
		node.visible = false
	root.free()
	return node


func can_reload() -> bool:
	return _grip.has("mag") or _grip.has("load")


func is_running() -> bool:
	return _time >= 0.0


func is_racking() -> bool:
	return is_running() and _racking


func start(duration: float, empty := false) -> void:
	if can_reload():
		_time = 0.0
		_racking = empty and _grip.has("rack") and not OPENINGS.has(_id)
		_mechanism.stop_cycle()
		_duration = maxf(duration, 0.1)


## Atura el gest i torna les peces al seu lloc.
func stop() -> void:
	_time = -1.0
	if is_instance_valid(_magazine):
		_magazine.transform = _magazine_rest
	if is_instance_valid(_cylinder):
		_cylinder.transform = _cylinder_rest
	if _ammo != null:
		_ammo.visible = false
	for shell in _shells:
		if is_instance_valid(shell):
			shell.visible = false
	if _mechanism != null:
		_mechanism.set_hand_open(0.0)
		_mechanism.apply()


func advance(delta: float) -> void:
	if _time < 0.0:
		return
	_time += delta / _duration
	if _time >= DUMP_AT.get(_id, INF):
		_mechanism.dump_spent()
	if _time >= 1.0:
		_mechanism.release()
		stop()
		return
	if OPENINGS.has(_id):
		_mechanism.set_hand_open(_pulse(OPENINGS[_id], _time))
		if _id == &"pistola_casolana":
			_mechanism.set_locked(false)
	elif _racking:
		_mechanism.set_hand_open(_pulse(RACK, _rack_time()))
		if _rack_time() > RACK[1]:
			_mechanism.set_locked(false)
	elif _time > RELEASE_AT:
		_mechanism.release()


static func _pulse(t: Array, at: float) -> float:
	return smoothstep(t[0], t[1], at) * (1.0 - smoothstep(t[2], t[3], at))


## Fracció del canvi de carregador (o dels viatges) i fracció de l'armada.
func _load_time() -> float:
	return minf(_time / RACK_AT, 1.0) if _racking else _time


func _rack_time() -> float:
	return clampf((_time - RACK_AT) / (1.0 - RACK_AT), 0.0, 1.0)


## Pes de la mà `side` a la maneta o al forrellat (0..1).
func rack_weight(side: String) -> float:
	if _time < 0.0 or not _grip.has("rack") or _grip["rack"]["hand"] != side:
		return 0.0
	if _racking:
		return smoothstep(0.0, RACK[0], _rack_time()) * (1.0 - smoothstep(RACK[3], 1.0, _rack_time()))
	if not OPENINGS.has(_id):
		return 0.0
	# El Mauser: la dreta obre, deixa lloc a la pinta i torna a tancar.
	var t: Array = OPENINGS[_id]
	return maxf(smoothstep(0.0, t[0], _time) * (1.0 - smoothstep(t[1], t[1] + 0.08, _time)),
		smoothstep(t[2] - 0.08, t[2], _time) * (1.0 - smoothstep(t[3], 1.0, _time)))


func _window() -> Array:
	return TRIP_WINDOWS.get(_id, [TRIPS_START, TRIPS_END])


## Dits de la mà esquerra mentre recarrega.
func fingers() -> Dictionary:
	if rack_weight("l") > 0.0:
		return _grip["rack"]["fingers"]
	return _grip["mag" if _grip.has("mag") else "load"]["fingers"]


## Pes d'aquests dits respecte dels de la postura normal (0..1).
func finger_weight() -> float:
	if _time < 0.0:
		return 0.0
	var rack := rack_weight("l")
	if rack > 0.0:
		return rack
	var t := _load_time()
	if _grip.has("mag"):
		return smoothstep(0.0, GRAB, t) * (1.0 - smoothstep(TAP, 1.0, t))
	var window := _window()
	return smoothstep(window[0] - GRAB, window[0], t) \
		* (1.0 - smoothstep(window[1], minf(window[1] + HAND_BACK, 1.0), t))


## Lloc de la mà esquerra ara mateix; de passada, hi col·loca la peça que porta.
func hand_target(weapon: Transform3D, hold: Transform3D) -> Transform3D:
	if _time < 0.0:
		return hold
	var hand: Transform3D
	if _grip.has("mag"):
		hand = _magazine_target(weapon, hold)
	else:
		hand = _ammo_target(weapon, hold)
	if is_instance_valid(_cylinder):
		var open := smoothstep(CRANE_OPEN - CRANE_TIME, CRANE_OPEN, _time) \
			* (1.0 - smoothstep(CRANE_CLOSE, CRANE_CLOSE + CRANE_TIME, _time))
		_cylinder.transform = Transform3D(Basis.IDENTITY, CRANE) \
			* Transform3D(Basis(Vector3.BACK, CRANE_ANGLE * open), Vector3.ZERO) \
			* Transform3D(Basis.IDENTITY, -CRANE) * _cylinder_rest
	var rack := rack_weight("l")
	if rack > 0.0:
		hand = hand.interpolate_with(weapon * _mechanism.follow_handle(
			FirstPersonArms.hand_transform(_grip["rack"]), _grip["rack"]["at"]), rack)
	return hand


func _magazine_target(weapon: Transform3D, hold: Transform3D) -> Transform3D:
	var local := FirstPersonArms.hand_transform(_grip["mag"])
	var mag := weapon * local
	var out := weapon * _pull * local
	var pouch := Transform3D(mag.basis, POUCH)
	var tap := mag.translated(weapon.basis.y * TAP_PUSH)
	_keys = [[0.0, hold], [GRAB, mag], [PULLED, out], [DOWN, pouch], [UP, pouch],
		[ALIGNED, out], [INSERTED, mag], [(INSERTED + TAP) * 0.5, tap], [TAP, mag], [1.0, hold]]
	var hand := _sample()
	if is_instance_valid(_magazine):
		var carried := _load_time() > GRAB and _load_time() < INSERTED
		_magazine.transform = weapon.affine_inverse() * hand * local.affine_inverse() \
			* _magazine_rest if carried else _magazine_rest
	return hand


func _ammo_target(weapon: Transform3D, hold: Transform3D) -> Transform3D:
	var local := FirstPersonArms.hand_transform(_grip["load"])
	# A l'escopeta es carrega per la recambra, que bascula amb els canons.
	var frame := weapon * _mechanism.ride("l") if not _shells.is_empty() else weapon
	var trips: int = TRIPS.get(_id, 1)
	var window := _window()
	var width: float = (window[1] - window[0]) / trips
	_keys = [[0.0, hold], [window[0] - GRAB, hold]]
	var carrying := false
	for i in range(trips):
		var place: Vector3 = _grip["load"]["at"]
		if i % 2 == 1 and not _shells.is_empty():
			place.x = -place.x
		var at := frame * Transform3D(Basis.IDENTITY, place) * local
		var pushed := at.translated(frame.basis * (PUSHES.get(_id, PUSH_IN) as Vector3))
		var pouch := Transform3D(at.basis, POUCH)
		var begin: float = window[0] + width * i
		_keys.append([begin, pouch])
		_keys.append([begin + width * TRIP_AT, at])
		_keys.append([begin + width * TRIP_IN, pushed])
		carrying = carrying or (_time >= begin and _time < begin + width * TRIP_IN)
		if i < _shells.size() and is_instance_valid(_shells[i]):
			_seat_shell(i, place, (_time - begin - width * TRIP_IN) / SHELL_SLIDE_TIME)
	_keys.append([minf(window[1] + HAND_BACK, 1.0), hold])
	if _keys[-1][0] < 1.0:
		_keys.append([1.0, hold])
	var hand := _sample()
	if _ammo != null:
		_ammo.visible = carrying
		_ammo.transform = hand * local.affine_inverse()
	return hand


## El cartutx acaba d'entrar a la recambra quan la mà el deixa anar.
func _seat_shell(index: int, place: Vector3, progress: float) -> void:
	var shell := _shells[index]
	shell.visible = progress >= 0.0
	var from := place + (PUSHES[_id] as Vector3)
	var home := Vector3(-BREECH_X if index == 0 else BREECH_X, SHELL_HOME.y, SHELL_HOME.z)
	shell.position = from.lerp(home, clampf(progress, 0.0, 1.0))


func _sample() -> Transform3D:
	var now := _load_time()
	for i in range(1, _keys.size()):
		if now <= _keys[i][0]:
			var a: Array = _keys[i - 1]
			var b: Array = _keys[i]
			return (a[1] as Transform3D).interpolate_with(b[1], smoothstep(a[0], b[0], now))
	return _keys[-1][1]

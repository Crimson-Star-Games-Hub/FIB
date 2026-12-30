class_name FirstPersonReload
extends Node3D
## Recàrrega en primera persona: on va la mà esquerra i què hi porta.
##
## Amb carregador, la mà el treu de l'arma (node `Magazine` del GLB), l'abaixa fora
## de la vista i en puja un de ple. Sense, hi porta munició solta (`HE_Municio.glb`)
## tantes vegades com `TRIPS`. El revòlver obre el tambor (node `Cylinder`).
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


## Prepara les peces mòbils de l'arma. `model` pot ser null (sense peces).
func setup(id: StringName, grip: Dictionary, model: Node3D) -> void:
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
		_ammo = _make_ammo(_grip["load"]["piece"])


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


func _make_ammo(piece: String) -> Node3D:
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
		add_child(node)
	root.free()
	return node


func can_reload() -> bool:
	return _grip.has("mag") or _grip.has("load")


func is_running() -> bool:
	return _time >= 0.0


func start(duration: float) -> void:
	if can_reload():
		_time = 0.0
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


func advance(delta: float) -> void:
	if _time < 0.0:
		return
	_time += delta / _duration
	if _time >= 1.0:
		stop()


## Dits de la mà esquerra mentre recarrega.
func fingers() -> Dictionary:
	return _grip["mag" if _grip.has("mag") else "load"]["fingers"]


## Pes d'aquests dits respecte dels de la postura normal (0..1).
func finger_weight() -> float:
	if _time < 0.0:
		return 0.0
	var release := TAP if _grip.has("mag") else TRIPS_END
	return smoothstep(0.0, GRAB, _time) * (1.0 - smoothstep(release, 1.0, _time))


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
		var carried := _time > GRAB and _time < INSERTED
		_magazine.transform = weapon.affine_inverse() * hand * local.affine_inverse() \
			* _magazine_rest if carried else _magazine_rest
	return hand


func _ammo_target(weapon: Transform3D, hold: Transform3D) -> Transform3D:
	var local := FirstPersonArms.hand_transform(_grip["load"])
	var at := weapon * Transform3D(Basis.IDENTITY, _grip["load"]["at"]) * local
	var pushed := at.translated(weapon.basis * PUSH_IN)
	var pouch := Transform3D(at.basis, POUCH)
	var trips: int = TRIPS.get(_id, 1)
	var width := (TRIPS_END - TRIPS_START) / trips
	_keys = [[0.0, hold]]
	var carrying := false
	for i in range(trips):
		var begin := TRIPS_START + width * i
		_keys.append([begin, pouch])
		_keys.append([begin + width * TRIP_AT, at])
		_keys.append([begin + width * TRIP_IN, pushed])
		carrying = carrying or (_time >= begin and _time < begin + width * TRIP_IN)
	_keys.append([1.0, hold])
	var hand := _sample()
	if _ammo != null:
		_ammo.visible = carrying
		_ammo.transform = hand * local.affine_inverse()
	return hand


func _sample() -> Transform3D:
	for i in range(1, _keys.size()):
		if _time <= _keys[i][0]:
			var a: Array = _keys[i - 1]
			var b: Array = _keys[i]
			return (a[1] as Transform3D).interpolate_with(b[1], smoothstep(a[0], b[0], _time))
	return _keys[-1][1]

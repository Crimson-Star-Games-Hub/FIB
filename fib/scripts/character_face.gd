class_name CharacterFace
extends RefCounted
## Vida a la cara d'un personatge: parpelleja i mou la boca quan parla.
##
## Fa servir les shape keys `Blink` i `Talk` dels GLB base
## (`characters_source/add_face_expressions.py`). Només s'escriuen quan canvien i
## només de prop: de lluny no es veurien i cada canvi torna a calcular la malla.

const BLINK := "Blink"
const TALK := "Talk"
## Segons entre parpelleigs i durada de cadascun.
const BLINK_MIN := 2.2
const BLINK_MAX := 5.8
const BLINK_TIME := 0.17
## De tant en tant se'n fan dos de seguits.
const DOUBLE_BLINK := 0.18
const DOUBLE_GAP := 0.12
## Obertura màxima de la boca en parlar i rapidesa amb què segueix la síl·laba.
const MOUTH_OPEN := 0.62
const MOUTH_SPEED := 9.0
## Obertura i rapidesa quan segueix una veu gravada.
const VOICE_OPEN := 0.8
const VOICE_SPEED := 14.0
## Parpelles d'un mort: mig tancades.
const DEAD_LIDS := 0.72
## Per sota d'això el canvi no es veu i no s'escriu.
const EPSILON := 0.015

## Parelles [malla, índex] de cada shape key.
var _targets := {BLINK: [], TALK: []}
var _written := {BLINK: 0.0, TALK: 0.0}
var _time := 0.0
var _next_blink := 0.0
var _blink_t := -1.0
var _mouth := 0.0


func _init(base: Node, phase: int = 0) -> void:
	# Cada cara comença en un moment diferent: si no, tothom parpelleja alhora.
	_time = float(posmod(phase, 997)) * 0.37
	_next_blink = randf_range(0.0, BLINK_MAX)
	for node in base.find_children("*", "MeshInstance3D", true, false):
		var mesh := (node as MeshInstance3D).mesh
		if mesh == null:
			continue
		for i in range(mesh.get_blend_shape_count()):
			var key := String(mesh.get_blend_shape_name(i))
			if _targets.has(key):
				_targets[key].append([node, i])


func has_expressions() -> bool:
	return not _targets[BLINK].is_empty() and not _targets[TALK].is_empty()


## `voice` és l'obertura que dona la veu gravada (0 a 1), o negatiu si no n'hi ha.
func update(delta: float, talking: bool, dead: bool = false, voice: float = -1.0) -> void:
	_time += delta
	if dead:
		_write(BLINK, DEAD_LIDS)
		_write(TALK, 0.0)
		return
	_write(BLINK, _advance_blink(delta))
	if voice >= 0.0:
		_mouth = move_toward(_mouth, voice * VOICE_OPEN, VOICE_SPEED * delta)
	else:
		_mouth = move_toward(_mouth, mouth_at(_time) if talking else 0.0, MOUTH_SPEED * delta)
	_write(TALK, _mouth)


## Obertura de la boca en parlar: síl·labes d'amplada diferent i petites pauses.
static func mouth_at(time: float) -> float:
	var syllable := absf(sin(time * 9.7)) * (0.55 + 0.45 * sin(time * 3.9 + 1.1))
	var phrase := smoothstep(-0.75, -0.35, sin(time * 1.35) + 0.35 * sin(time * 2.9))
	return clampf((0.12 + syllable) * phrase, 0.0, 1.0) * MOUTH_OPEN


func _advance_blink(delta: float) -> float:
	if _blink_t >= 0.0:
		_blink_t += delta / BLINK_TIME
		if _blink_t >= 1.0:
			_blink_t = -1.0
			_next_blink = DOUBLE_GAP if randf() < DOUBLE_BLINK else randf_range(BLINK_MIN, BLINK_MAX)
			return 0.0
		# Baixa de pressa i puja més a poc a poc.
		return smoothstep(0.0, 0.35, _blink_t) * (1.0 - smoothstep(0.5, 1.0, _blink_t))
	_next_blink -= delta
	if _next_blink <= 0.0:
		_blink_t = 0.0
	return 0.0


func _write(key: String, value: float) -> void:
	var before: float = _written[key]
	if is_equal_approx(before, value) or (absf(before - value) < EPSILON and value > 0.0):
		return
	_written[key] = value
	for target in _targets[key]:
		(target[0] as MeshInstance3D).set_blend_shape_value(target[1], value)


func value_of(key: String) -> float:
	return _written.get(key, 0.0)

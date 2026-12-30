class_name CrimeLog
extends RefCounted
## Què recorda cada facció del que li has fet: una sola regla de recerca i de
## perdó per a tothom. L'estat viu a `GameState.crimes`.
##
## Només compten els crims amb testimonis (`CrimeWatch`). Cada un suma punts,
## que baixen amb les hores, pagant la multa o fent un favor. A partir de
## `WANTED_POINTS`, els guàrdies t'ataquen si et veuen armat i ningú no et ven
## res. Quan arriben a zero, tot queda perdonat.

## La recerca d'una facció ha canviat (`points` ja arrodonits).
signal changed(faction: StringName, points: int)

const ASSAULT_POINTS := 20.0
## Agredir un guàrdia o una autoritat ja és prou perquè et busquin.
const GUARD_ASSAULT_POINTS := 55.0
const MURDER_POINTS := 80.0
const WANTED_POINTS := 50.0
const MAX_POINTS := 150.0
## Punts que prescriuen cada hora del joc: un mort et persegueix un dia i mig i
## s'oblida al cap de tres.
const DECAY_PER_HOUR := 1.5
const FINE_PER_POINT := 2
const FAVOUR_POINTS := 30.0

const ASSAULT_RELATION := -8
const MURDER_RELATION := -25
const FAVOUR_RELATION := 5

## Flags de la història que s'obliden quan la facció et perdona.
const FORGIVEN_FLAGS := {
	&"raso": ["alcalde_atacat", "sargento_enfrontat"],
}

## Facció -> [punts, hora total en què es van apuntar].
var _records: Dictionary = {}


func points(faction: StringName) -> float:
	var record: Array = _records.get(String(faction), [])
	if record.is_empty():
		return 0.0
	return maxf(0.0, float(record[0]) - DECAY_PER_HOUR * maxf(0.0, _now() - float(record[1])))


## Cert si la facció et busca: els guàrdies ataquen i els venedors no venen.
func is_wanted(faction: StringName) -> bool:
	return points(faction) >= WANTED_POINTS


func wanted_factions() -> Array[StringName]:
	var out: Array[StringName] = []
	for key in _records:
		if is_wanted(StringName(key)):
			out.append(StringName(key))
	return out


func add(faction: StringName, amount: float) -> void:
	if faction == &"" or amount == 0.0:
		return
	_set_points(faction, points(faction) + amount)


## Vaines que costa quedar en paus amb la facció (0 si no li deus res).
func fine(faction: StringName) -> int:
	return ceili(points(faction)) * FINE_PER_POINT


## La facció t'ho perdona tot.
func forgive(faction: StringName) -> void:
	_set_points(faction, 0.0)


## Perdona el que ja ha prescrit i el que ningú no ha pogut explicar (es crida
## cada hora del joc).
func settle() -> void:
	for faction: StringName in FORGIVEN_FLAGS:
		if points(faction) <= 0.0:
			forgive(faction)
	for key in _records.keys():
		if points(StringName(key)) <= 0.0:
			forgive(StringName(key))


func to_save_data() -> Dictionary:
	return _records.duplicate(true)


func restore(data: Dictionary) -> void:
	_records = data.duplicate(true)


func _set_points(faction: StringName, value: float) -> void:
	var clean := clampf(value, 0.0, MAX_POINTS)
	if clean <= 0.0:
		# En paus vol dir que et tornen a deixar entrar i a vendre.
		if _records.erase(String(faction)) \
				and GameState.get_faction_relation(faction) <= Faction.REFUSAL_RELATION:
			GameState.set_faction_relation(faction, Faction.REFUSAL_RELATION + 1)
		var dm := _autoload("DialogueManager")
		for flag in FORGIVEN_FLAGS.get(faction, []):
			# Rebentar l'Inhibidor no té perdó: ni multa ni temps.
			if flag == "alcalde_atacat" and dm != null \
					and bool(dm.get_flag("inhibidor_destruit", false)):
				continue
			if dm != null and bool(dm.get_flag(flag, false)):
				dm.set_flag(flag, false)
	else:
		_records[String(faction)] = [clean, _now()]
	changed.emit(faction, ceili(clean))


func _now() -> float:
	var clock := _autoload("DayNight")
	return float(clock.call("total_hours")) if clock != null else 0.0


func _autoload(autoload_name: String) -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	return tree.root.get_node_or_null(autoload_name) if tree != null else null

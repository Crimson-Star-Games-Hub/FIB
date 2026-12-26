class_name FactionRelations
extends Resource
## Relació del jugador amb cada facció, dins del rang -100..+100.
##
## És l'estat persistent de les faccions i viu a `GameState.relations`, seguint
## el mateix patró que `CharacterStats`, `Health` i `Inventory`. Les
## definicions de les faccions són a `scripts/faction.gd`.

## S'ha canviat la relació d'una facció (valor ja retallat a -100..+100).
signal relation_changed(faction: StringName, value: int)

## Relacions actuals: id de facció -> enter -100..+100.
var values: Dictionary = {}


func _init() -> void:
	reset()


## Torna totes les faccions al seu valor inicial (0, o -100 per a la Guàrdia
## Atlàntica).
func reset() -> void:
	values.clear()
	for faction in Faction.ALL:
		values[faction] = Faction.default_relation(faction)


## Cert si la facció existeix al registre.
func has_faction(faction: StringName) -> bool:
	return values.has(Faction.sanitize(faction))


## Relació actual amb una facció (0 si no existeix).
func get_relation(faction: StringName) -> int:
	return int(values.get(Faction.sanitize(faction), 0))


## Fixa la relació (retallada a -100..+100). Retorna el valor final.
func set_relation(faction: StringName, value: int) -> int:
	var clean := Faction.sanitize(faction)
	if clean.is_empty():
		return 0
	var clamped := clampi(value, Faction.MIN_RELATION, Faction.MAX_RELATION)
	if int(values.get(clean, 0)) == clamped:
		return clamped
	values[clean] = clamped
	relation_changed.emit(clean, clamped)
	return clamped


## Suma (o resta, amb un valor negatiu) punts de relació. Retorna el canvi
## realment aplicat, que pot ser menor si toca el límit.
func add_relation(faction: StringName, delta: int) -> int:
	var clean := Faction.sanitize(faction)
	if clean.is_empty():
		return 0
	var before := get_relation(clean)
	var after := set_relation(clean, before + delta)
	return after - before


## Etiqueta de l'estat actual (NEUTRAL, CORDIAL, HOSTIL...).
func label_for(faction: StringName) -> String:
	return Faction.relation_label(get_relation(faction))

class_name BuildCosts
extends RefCounted
## Què costa construir una peça i què se'n recupera en desmuntar-la. El cost
## surt del material dominant i de la mida del model: cap peça no té preu propi.

## Material dominant -> proporció de cada objecte de l'inventari.
const RECIPES := {
	&"wood": {&"ferralla": 1.0, &"cargols": 0.6},
	&"metal": {&"ferro_vell": 0.7, &"cargols": 0.6, &"ferralla": 0.4},
	&"cloth": {&"drap_brut": 1.0, &"cargols": 0.4},
	&"stone": {&"ferralla": 1.0, &"ferro_vell": 0.5},
	&"plastic": {&"plastic": 1.0, &"cargols": 0.4},
	&"electronic": {&"plastic": 0.6, &"cargols": 0.6, &"ferralla": 0.6},
	&"paper": {&"paper_vell": 1.0},
}
## Unitats segons el volum del model (m³): el primer llindar que no supera.
const SIZE_TIERS: Array = [[0.03, 1.0], [0.25, 2.0], [1.0, 3.0], [3.0, 5.0]]
const MAX_UNITS := 7.0
## Part del cost que torna en desmuntar.
const REFUND := 0.5


static func units_for(size: Vector3) -> float:
	var volume := size.x * size.y * size.z
	for tier in SIZE_TIERS:
		if volume <= float(tier[0]):
			return float(tier[1])
	return MAX_UNITS


## Cost d'una peça: id d'objecte -> quantitat.
static func cost(id: StringName) -> Dictionary:
	var info := BuildCatalog.entry(id)
	var out := {}
	if info.is_empty():
		return out
	var units := units_for(BuildShape.of(id).aabb.size)
	var recipe: Dictionary = RECIPES.get(info["material"], RECIPES[&"wood"])
	for item in recipe:
		out[item] = maxi(1, roundi(units * float(recipe[item])))
	return out


static func can_afford(id: StringName) -> bool:
	if GameState.cheat_free_build:
		return true
	var price := cost(id)
	for item in price:
		if not GameState.has_item(item, int(price[item])):
			return false
	return true


static func pay(id: StringName) -> bool:
	if GameState.cheat_free_build:
		return true
	if not can_afford(id):
		return false
	var price := cost(id)
	for item in price:
		GameState.remove_item(item, int(price[item]))
	return true


## El que es recupera: la meitat de cada material, i com a mínim una unitat del
## principal.
static func refund(id: StringName) -> Dictionary:
	var out := {}
	var price := cost(id)
	for item in price:
		var amount := floori(float(price[item]) * REFUND)
		if amount > 0:
			out[item] = amount
	if out.is_empty() and not price.is_empty():
		out[price.keys()[0]] = 1
	return out


## Dona els materials al jugador, encara que vagi carregat.
static func give_refund(id: StringName) -> Dictionary:
	var out := refund(id)
	for item in out:
		var def := ItemDB.by_id(item)
		if def != null:
			GameState.force_add_item(def, int(out[item]))
	return out


## Text d'una llista de materials: «2 Ferralla · 1 Cargols».
static func describe(items: Dictionary) -> String:
	var parts: Array[String] = []
	for item in items:
		var def := ItemDB.by_id(item)
		parts.append("%d %s" % [int(items[item]), def.display_name if def != null else String(item)])
	return " · ".join(parts)

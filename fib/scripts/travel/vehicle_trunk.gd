class_name VehicleTrunk
extends RefCounted
## Maleter d'un vehicle com a font de botí: l'obre `LootScreen` com qualsevol contenidor, però té un límit
## de pes. El contingut viu a `GameState.vehicles`.

const EPSILON := 0.001

var _id: StringName


func _init(id: StringName) -> void:
	_id = id


func loot_title() -> String:
	return "MALETER · %s DE %d KG" % [weight_text(), int(capacity())]


func capacity() -> float:
	return float(VehicleCatalog.TYPES[_id]["trunk"])


func weight_text() -> String:
	return ("%.1f" % GameState.vehicles.cargo_weight(_id)).replace(".", ",")


func loot_entries() -> Array:
	return GameState.vehicles.cargo(_id).duplicate(true)


## Unitats d'un objecte que encara hi caben.
func loot_room(def: ItemDef) -> int:
	if def.weight <= 0.0:
		return 1 << 30
	return maxi(0, floori((capacity() - GameState.vehicles.cargo_weight(_id) + EPSILON) / def.weight))


func loot_put(entry: Dictionary) -> bool:
	var def := ItemDB.by_id(StringName(String(entry.get("id", ""))))
	var count := int(entry.get("count", 0))
	if def == null or count <= 0 or count > loot_room(def):
		return false
	var cargo := GameState.vehicles.cargo(_id)
	if def.is_stackable():
		for stored: Dictionary in cargo:
			if StringName(String(stored["id"])) == def.id:
				stored["count"] = int(stored["count"]) + count
				return true
	cargo.append({"id": String(def.id), "count": count, "durability": float(entry.get("durability", -1.0))})
	return true


func loot_take_at(index: int, count: int = 1) -> Dictionary:
	var cargo := GameState.vehicles.cargo(_id)
	if index < 0 or index >= cargo.size() or count <= 0:
		return {}
	var stored: Dictionary = cargo[index]
	var take := mini(count, int(stored["count"]))
	stored["count"] = int(stored["count"]) - take
	if int(stored["count"]) <= 0:
		cargo.remove_at(index)
	return {"id": StringName(String(stored["id"])), "count": take, "durability": float(stored.get("durability", -1.0))}

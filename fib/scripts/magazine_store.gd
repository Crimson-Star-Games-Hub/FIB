class_name MagazineStore
extends RefCounted
## Carregadors de les armes de foc, un per **exemplar** (`uid` de l'inventari).
##
## Abans es desaven per tipus d'arma: dues pistoles iguals compartien les bales.
## Una arma sense registre es considera carregada, com quan es troba o es compra.
##
## Quan un exemplar surt de l'inventari (es deixa a terra, es desa o es
## modifica al banc) les seves bales es recorden pel model. El proper exemplar
## d'aquell model les hereta: deixar una arma buida i tornar-la a agafar no la
## recarrega gratis.

## uid (o id del model, si l'arma no és a l'inventari) → {model, rounds}.
var _records: Dictionary = {}
## model → bales dels exemplars que han sortit de l'inventari.
var _left_behind: Dictionary = {}


func clear() -> void:
	_records.clear()
	_left_behind.clear()


## Model que comparteixen una arma i les seves variants del banc.
static func model_of(def: ItemDef) -> StringName:
	return def.base_item_id if def.base_item_id != &"" else def.id


static func _key(def: ItemDef, uid: int) -> Variant:
	return uid if uid > 0 else def.id


func rounds(def: ItemDef, uid: int) -> int:
	if def == null or not def.has_magazine():
		return 0
	var record: Dictionary = _records.get(_key(def, uid), {})
	return clampi(int(record.get("rounds", def.magazine_size)), 0, def.magazine_size)


func set_rounds(def: ItemDef, uid: int, value: int) -> void:
	if def == null or not def.has_magazine():
		return
	_records[_key(def, uid)] = {
		"model": model_of(def), "rounds": clampi(value, 0, def.magazine_size),
	}


## Un exemplar nou entra a l'inventari: hereta les bales d'un que n'ha sortit.
func on_added(def: ItemDef, uid: int) -> void:
	if def == null or not def.has_magazine() or uid <= 0:
		return
	var model := model_of(def)
	var waiting: Array = _left_behind.get(model, [])
	if waiting.is_empty():
		return
	set_rounds(def, uid, int(waiting.pop_front()))
	if waiting.is_empty():
		_left_behind.erase(model)


## Aparta els carregadors dels exemplars que ja no són a l'inventari.
func on_removed(inventory: Inventory) -> void:
	for key in _records.keys():
		if not (key is int) or inventory.index_of_uid(key) >= 0:
			continue
		var record: Dictionary = _records[key]
		_records.erase(key)
		var model: StringName = record["model"]
		if not _left_behind.has(model):
			_left_behind[model] = []
		(_left_behind[model] as Array).append(int(record["rounds"]))


func to_save_data() -> Dictionary:
	var by_uid := {}
	for key in _records.keys():
		if key is int:
			by_uid[str(key)] = int(_records[key]["rounds"])
	var left := {}
	for model in _left_behind.keys():
		left[String(model)] = (_left_behind[model] as Array).duplicate()
	return {"by_uid": by_uid, "left_behind": left}


## Recupera els carregadors. Accepta també el format antic (id de l'arma →
## bales), que s'aplica al primer exemplar d'aquell tipus.
func restore(data: Dictionary, inventory: Inventory) -> void:
	clear()
	if not data.has("by_uid"):
		for id in data.keys():
			var index := inventory.stack_index_of(StringName(String(id)))
			if index >= 0:
				var stack := inventory.stack_at(index)
				set_rounds(stack["def"], int(stack["uid"]), int(data[id]))
		return
	var by_uid: Dictionary = data["by_uid"]
	for key in by_uid.keys():
		var uid := int(String(key))
		var index := inventory.index_of_uid(uid)
		if index >= 0:
			set_rounds(inventory.stack_at(index)["def"], uid, int(by_uid[key]))
	var left: Dictionary = data.get("left_behind", {})
	for model in left.keys():
		var values: Array = []
		for value in left[model]:
			values.append(int(value))
		_left_behind[StringName(String(model))] = values

class_name OpticRack
extends RefCounted
## Mires ja fetes que no van a cap arma. Viu a `GameState.optics` i es desa amb la
## partida: canviar de mira no fa perdre la que es treu, i tornar-la a muntar no
## gasta materials.

var _spare: Dictionary = {}


func clear() -> void:
	_spare.clear()


func count(id: StringName) -> int:
	return int(_spare.get(id, 0))


func add(id: StringName) -> void:
	if Crafting.slot_of(id) == WeaponOptics.SLOT:
		_spare[id] = count(id) + 1


## En treu una. Retorna fals si no n'hi ha cap.
func take(id: StringName) -> bool:
	if count(id) <= 0:
		return false
	_spare[id] = count(id) - 1
	if _spare[id] <= 0:
		_spare.erase(id)
	return true


func to_save_data() -> Dictionary:
	var out := {}
	for id in _spare:
		out[String(id)] = int(_spare[id])
	return out


func restore(data: Dictionary) -> void:
	_spare.clear()
	for key in data:
		var id := StringName(String(key))
		if Crafting.slot_of(id) == WeaponOptics.SLOT and int(data[key]) > 0:
			_spare[id] = int(data[key])

class_name Inventory
extends Resource
## Inventari del personatge: objectes agrupats en piles, pes amb capacitat
## màxima, i la moneda (Vaines). Els objectes es referencien pel seu ItemDef
## compartit; els apilables s'agrupen en una sola pila sense límit de quantitat
## (`ItemDef.UNLIMITED_STACK`), mentre que les armes no llançables i les
## armadures sempre ocupen una pila pròpia.

signal contents_changed
signal vaines_changed(new_amount: int)
signal item_added(def: ItemDef, count: int)
signal item_removed(def: ItemDef, count: int)
## La durabilitat d'una arma ha canviat (desgast en combat o reparació).
signal durability_changed(index: int, current: float, maximum: float)

## Capacitat de pes màxima. La gestiona el GameState segons la força
## (atribut Violència); aquí n'hi ha prou amb un valor per defecte.
var max_weight: float = 100.0
## Saldo de Vaines (moneda del joc).
var vaines: int = 0

## Llistat de piles: cada entrada és
## {"def": ItemDef, "count": int, "durability": float, "uid": int}. La durabilitat
## només té sentit a les armes (0 a la resta); les armes no s'apilen, així que
## cada exemplar conserva el seu desgast i una identitat pròpia (`uid`).
var _stacks: Array = []
## Identificador de pila assignat per `_stackadd` (0 si no se n'ha creat cap).
var _next_uid: int = 1
## UID de l'última pila creada o ampliada (per saber quin exemplar heretat).
var last_added_uid: int = 0


# --- Consultes ----------------------------------------------------------------

## Pes total carregat.
func total_weight() -> float:
	var w := 0.0
	for stack in _stacks:
		w += (stack.def as ItemDef).total_weight(int(stack.count))
	return w


## Pes lliure restant.
func free_weight() -> float:
	return max_weight - total_weight()


## Quantitat total d'un objecte (per id o ItemDef).
func count_of(id_or_def) -> int:
	var id := _to_id(id_or_def)
	var total := 0
	for stack in _stacks:
		if (stack.def as ItemDef).id == id:
			total += int(stack.count)
	return total


func has_item(id_or_def, count: int = 1) -> bool:
	return count_of(id_or_def) >= count


## Copes d'objectes carregats (nombre de piles).
func slot_count() -> int:
	return _stacks.size()


## Còpia del llistat de piles [{def, count, durability}] per recórrer-la amb
## seguretat.
func stacks() -> Array:
	var out: Array = []
	for stack in _stacks:
		out.append({
			"def": stack.def,
			"count": stack.count,
			"durability": float(stack.get("durability", 0.0)),
			"uid": int(stack.get("uid", 0)),
			"junk": bool(stack.get("junk", false)),
		})
	return out


## Estat serialitzable per al guardat: piles per id, quantitat, durabilitat i uid.
func to_save_data() -> Dictionary:
	var piles: Array = []
	for stack in _stacks:
		var def := stack.def as ItemDef
		piles.append({
			"id": String(def.id),
			"count": int(stack.count),
			"durability": float(stack.get("durability", 0.0)),
			"uid": int(stack.get("uid", 0)),
			"junk": bool(stack.get("junk", false)),
		})
	return {
		"vaines": vaines,
		"max_weight": max_weight,
		"stacks": piles,
	}


## Reconstrueix l'inventari des d'una còpia de `to_save_data()`. Els `ItemDef`
## (incloses les variants modificades) ja han d'estar registrats a `ItemDB`.
func restore_from_save_data(data: Dictionary) -> void:
	_stacks.clear()
	_next_uid = 1
	last_added_uid = 0
	vaines = maxi(0, int(data.get("vaines", 0)))
	max_weight = float(data.get("max_weight", max_weight))
	var piles: Array = data.get("stacks", [])
	for raw in piles:
		if not (raw is Dictionary):
			continue
		var entry: Dictionary = raw
		var def := ItemDB.by_id(StringName(String(entry.get("id", ""))))
		if def == null:
			continue
		var count := maxi(1, int(entry.get("count", 1)))
		var durability := float(entry.get("durability", -1.0))
		var uid := int(entry.get("uid", 0))
		var junk := bool(entry.get("junk", false))
		force_add_item(def, count, durability, uid, junk)
	contents_changed.emit()
	vaines_changed.emit(vaines)


## Còpia d'una pila concreta ({} si l'índex no existeix).
func stack_at(index: int) -> Dictionary:
	if index < 0 or index >= _stacks.size():
		return {}
	var stack: Dictionary = _stacks[index]
	return {
		"def": stack.def,
		"count": stack.count,
		"durability": float(stack.get("durability", 0.0)),
		"uid": int(stack.get("uid", 0)),
		"junk": bool(stack.get("junk", false)),
	}


## UID de la pila situada a `index` (0 si l'índex no existeix).
func uid_at(index: int) -> int:
	if index < 0 or index >= _stacks.size():
		return 0
	return int(_stacks[index].get("uid", 0))


## Índex de la pila amb aquest uid (-1 si no hi és).
func index_of_uid(uid: int) -> int:
	if uid <= 0:
		return -1
	for i in range(_stacks.size()):
		if int(_stacks[i].get("uid", 0)) == uid:
			return i
	return -1


## Índex de la primera pila d'un objecte (-1 si no n'hi ha cap).
func stack_index_of(id_or_def) -> int:
	return _find_stack_index(_to_id(id_or_def))


## Durabilitat actual de la pila a `index` (-1 si no és una arma durable o no hi és).
func durability_at(index: int) -> float:
	if index < 0 or index >= _stacks.size():
		return -1.0
	var def: ItemDef = _stacks[index].def
	if not def.is_durable():
		return -1.0
	return float(_stacks[index].get("durability", def.max_durability))


## Durabilitat actual de la pila amb aquest uid (-1 si no és una arma durable o no hi és).
func durability_of_uid(uid: int) -> float:
	return durability_at(index_of_uid(uid))


## Durabilitat actual de la primera pila d'un objecte (-1 si no és una arma
## amb durabilitat o no hi és).
func durability_of(id_or_def) -> float:
	return durability_at(_find_stack_index(_to_id(id_or_def)))


## Cert si l'objecte té la durabilitat esgotada.
func is_broken(id_or_def) -> bool:
	var def := _find_def(_to_id(id_or_def))
	if def == null or not def.is_durable():
		return false
	return durability_of(def.id) <= 0.0


## Cert si la pila amb aquest uid té la durabilitat esgotada.
func is_broken_uid(uid: int) -> bool:
	var index := index_of_uid(uid)
	if index < 0:
		return false
	var def: ItemDef = _stacks[index].def
	if not def.is_durable():
		return false
	return durability_at(index) <= 0.0


## Cert si caben `count` unitats dins del pes màxim.
func has_room(def: ItemDef, count: int = 1) -> bool:
	if def == null or count <= 0:
		return false
	return total_weight() + def.total_weight(count) <= max_weight + 0.0001


## Cert si una pila es tracta com a brossa: per la seva categoria JUNK o perquè
## el jugador l'ha marcat manualment com a brossa.
static func is_junk_stack(stack: Dictionary) -> bool:
	var def := stack.get("def", null) as ItemDef
	if def == null:
		return false
	return def.category == ItemDef.Category.JUNK or bool(stack.get("junk", false))


## Cert si la pila situada a `index` està marcada com a brossa (categoria o manual).
func is_junk_at(index: int) -> bool:
	if index < 0 or index >= _stacks.size():
		return false
	return is_junk_stack(_stacks[index])


## Marca o desmarca manualment una pila com a brossa. Retorna cert si ha canviat.
func set_junk_at(index: int, marked: bool) -> bool:
	if index < 0 or index >= _stacks.size():
		return false
	var current := bool(_stacks[index].get("junk", false))
	if current == marked:
		return false
	_stacks[index]["junk"] = marked
	contents_changed.emit()
	return true


## Piles que es tracten com a brossa (categoria JUNK o marcades manualment).
func junk_stacks() -> Array:
	var out: Array = []
	for i in range(_stacks.size()):
		if is_junk_stack(_stacks[i]):
			var stack := stack_at(i)
			stack["index"] = i
			out.append(stack)
	return out


# --- Accions ------------------------------------------------------------------

## Afegeix `count` unitats. Respecta el pes màxim i agrupa si és apilable.
## `durability` (-1 = la màxima) permet conservar el desgast en transformar
## una arma (per exemple, en aplicar-hi una millora).
## Retorna cert si hi cap tot (operació atòmica: o tot o res).
func add_item(def: ItemDef, count: int = 1, durability: float = -1.0) -> bool:
	if def == null or count <= 0:
		return false
	if not has_room(def, count):
		return false
	_add_units(def, count, durability)
	return true


## Afegeix `count` unitats sense comprovar el pes. És el camí del menú de
## trampes; la resta del joc ha de fer servir `add_item` per respectar la
## capacitat de càrrega.
func force_add_item(
	def: ItemDef, count: int = 1, durability: float = -1.0, uid: int = 0, junk: bool = false
) -> bool:
	if def == null or count <= 0:
		return false
	_add_units(def, count, durability, uid, junk)
	return true


## Insereix les unitats a les piles existents o en crea de noves. No valida res:
## ho fan els dos mètodes públics segons les seves regles.
func _add_units(
	def: ItemDef, count: int, durability: float = -1.0, uid: int = 0, junk: bool = false
) -> void:
	var remaining := count
	var pending_uid := uid
	if def.is_stackable():
		for stack in _stacks:
			if remaining <= 0:
				break
			if (stack.def as ItemDef).id != def.id:
				continue
			if def.is_unlimited_stack():
				stack.count = int(stack.count) + remaining
				remaining = 0
				last_added_uid = int(stack.get("uid", 0))
				pending_uid = 0
				if junk:
					stack["junk"] = true
			elif int(stack.count) < def.max_stack:
				var add := mini(remaining, def.max_stack - int(stack.count))
				stack.count = int(stack.count) + add
				remaining -= add
				last_added_uid = int(stack.get("uid", 0))
				pending_uid = 0
				if junk:
					stack["junk"] = true
	while remaining > 0:
		var add := 1
		if def.is_stackable():
			add = remaining if def.is_unlimited_stack() else mini(remaining, def.max_stack)
		_stackadd(def, add, durability, pending_uid, junk)
		pending_uid = 0
		remaining -= add
	item_added.emit(def, count)
	contents_changed.emit()


# --- Durabilitat de les armes -------------------------------------------------

## Desa la durabilitat d'una pila. Retorna el valor resultant o -1 si la pila
## no és una arma durable. Emet `durability_changed` i `contents_changed`
## perquè el HUD i les pantalles es refresquin.
func set_durability_at(index: int, value: float) -> float:
	if index < 0 or index >= _stacks.size():
		return -1.0
	var def: ItemDef = _stacks[index].def
	if not def.is_durable():
		return -1.0
	var current := clampf(value, 0.0, def.max_durability)
	_stacks[index]["durability"] = current
	durability_changed.emit(index, current, def.max_durability)
	contents_changed.emit()
	return current


## Desgasta la primera pila d'un objecte. Retorna la durabilitat resultant
## (-1 si l'objecte no és una arma durable o no hi és).
func wear_durability(id_or_def, amount: float) -> float:
	if amount <= 0.0:
		return durability_of(id_or_def)
	var index := _find_stack_index(_to_id(id_or_def))
	return _wear_at(index, amount)


## Desgasta la pila concreta amb aquest uid. Retorna la durabilitat resultant
## (-1 si no és una arma durable o no hi és).
func wear_durability_uid(uid: int, amount: float) -> float:
	var index := index_of_uid(uid)
	if amount <= 0.0:
		return durability_at(index)
	return _wear_at(index, amount)


func _wear_at(index: int, amount: float) -> float:
	if index < 0:
		return -1.0
	var def: ItemDef = _stacks[index].def
	if not def.is_durable():
		return -1.0
	var current := float(_stacks[index].get("durability", def.max_durability))
	return set_durability_at(index, current - amount)


## Elimina `count` unitats. Retorna cert si n'hi havia prou.
func remove_item(id_or_def, count: int = 1) -> bool:
	var id := _to_id(id_or_def)
	if count <= 0 or count_of(id) < count:
		return false
	var def := _find_def(id)
	var remaining := count
	for i in range(_stacks.size() - 1, -1, -1):
		if remaining <= 0:
			break
		if (_stacks[i].def as ItemDef).id == id:
			var take := mini(remaining, int(_stacks[i].count))
			_stacks[i].count = int(_stacks[i].count) - take
			remaining -= take
			if int(_stacks[i].count) <= 0:
				_stacks.remove_at(i)
	item_removed.emit(def, count)
	contents_changed.emit()
	return true


## Exemplars d'un objecte en l'ordre en què es venen: primer la brossa, després
## els més gastats i, al final, el que es porta equipat (`equipped_uid`).
func sale_order(id: StringName, equipped_uid: int = 0) -> Array:
	var units: Array = []
	for stack in stacks():
		if (stack.def as ItemDef).id == id:
			# Una entrada per unitat: les Quitapenas s'apilen i tenen desgast.
			for i in range(int(stack.count)):
				units.append(stack)
	units.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_equipped := int(a.uid) == equipped_uid
		if a_equipped != (int(b.uid) == equipped_uid):
			return not a_equipped
		if bool(a.junk) != bool(b.junk):
			return bool(a.junk)
		return float(a.durability) < float(b.durability))
	return units


## Elimina `count` unitats de la pila situada exactament a `index`. És el camí
## per transformar un exemplar concret (una arma amb la seva durabilitat) sense
## confondre'l amb altres piles del mateix objecte.
func remove_at(index: int, count: int = 1) -> bool:
	if index < 0 or index >= _stacks.size() or count <= 0:
		return false
	var stack: Dictionary = _stacks[index]
	if int(stack.count) < count:
		return false
	var def: ItemDef = stack.def
	stack.count = int(stack.count) - count
	if int(stack.count) <= 0:
		_stacks.remove_at(index)
	item_removed.emit(def, count)
	contents_changed.emit()
	return true


## Elimina-ho tot (objectes i vaines es conserven per defecte si es passa false).
func clear(include_vaines: bool = false) -> void:
	_stacks.clear()
	last_added_uid = 0
	if include_vaines:
		vaines = 0
		vaines_changed.emit(vaines)
	contents_changed.emit()


# --- Vaines -------------------------------------------------------------------

func add_vaines(amount: int) -> void:
	if amount <= 0:
		return
	vaines += amount
	vaines_changed.emit(vaines)
	contents_changed.emit()


func has_vaines(amount: int) -> bool:
	return amount <= vaines


func spend_vaines(amount: int) -> bool:
	if amount < 0 or vaines < amount:
		return false
	vaines -= amount
	vaines_changed.emit(vaines)
	contents_changed.emit()
	return true


# --- Internes -----------------------------------------------------------------

func _stackadd(
	def: ItemDef, count: int, durability: float = -1.0, uid: int = 0, junk: bool = false
) -> void:
	var current := def.max_durability if def.is_durable() else 0.0
	if def.is_durable() and durability >= 0.0:
		current = clampf(durability, 0.0, def.max_durability)
	var stack_uid := uid
	if stack_uid <= 0 or _uid_in_use(stack_uid):
		stack_uid = _next_uid
	_next_uid = maxi(_next_uid, stack_uid + 1)
	_stacks.append({
		"def": def, "count": count, "durability": current, "uid": stack_uid, "junk": junk
	})
	last_added_uid = stack_uid


func _uid_in_use(uid: int) -> bool:
	for stack in _stacks:
		if int(stack.get("uid", 0)) == uid:
			return true
	return false


func _find_def(id: StringName) -> ItemDef:
	for stack in _stacks:
		if (stack.def as ItemDef).id == id:
			return stack.def as ItemDef
	return null


func _find_stack_index(id: StringName) -> int:
	for i in range(_stacks.size()):
		if (_stacks[i].def as ItemDef).id == id:
			return i
	return -1


## Accepta un ItemDef o un StringName i retorna l'id.
func _to_id(id_or_def) -> StringName:
	if id_or_def is ItemDef:
		return (id_or_def as ItemDef).id
	return id_or_def as StringName

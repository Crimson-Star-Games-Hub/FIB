class_name ShopCart
extends RefCounted
## Cistella de la botiga: agrupa les compres i les vendes que el jugador ha
## triat abans de confirmar-les totes de cop (vegeu `ShopScreen`).
##
## La cistella **no toca** l'inventari, l'estoc ni les Vaines: només guarda
## què s'ha d'executar. Així el jugador pot preparar una transacció, revisar
## el cost total i, si se'n penedeix, treure'n unitats o buidar-la sense
## efectes secundaris.
##
## Les entrades es guarden en ordre d'inserció i s'agrupen per tipus (compra
## o venda) i objecte, de manera que afegir el mateix objecte dos cops suma
## les unitats en lloc de duplicar la fila.

## Tipus d'entrada: el jugador compra (`buy`) o ven (`sell`).
const KIND_BUY := "buy"
const KIND_SELL := "sell"

## [{ kind: String, item_id: StringName, count: int }] en ordre d'inserció.
var _entries: Array = []


## Buida la cistella sense executar res.
func clear() -> void:
	_entries.clear()


## Cert si no hi ha cap unitat pendent.
func is_empty() -> bool:
	return _entries.is_empty()


## Còpia de les entrades (kind, item_id i count), en ordre d'inserció.
func entries() -> Array:
	var out: Array = []
	for entry in _entries:
		out.append({
			"kind": String(entry.kind),
			"item_id": entry.item_id,
			"count": int(entry.count),
		})
	return out


## Entrades d'un sol tipus (`KIND_BUY` o `KIND_SELL`).
func entries_of(kind: String) -> Array:
	var out: Array = []
	for entry in entries():
		if String(entry.kind) == kind:
			out.append(entry)
	return out


## Unitats d'un objecte dins d'un tipus d'entrada (0 si no hi és).
func count_of(kind: String, item_id: StringName) -> int:
	for entry in _entries:
		if String(entry.kind) == kind and StringName(entry.item_id) == item_id:
			return int(entry.count)
	return 0


## Total d'unitats de la cistella (compres + vendes).
func total_units() -> int:
	var total := 0
	for entry in _entries:
		total += int(entry.count)
	return total


## Afegeix `count` unitats i retorna les que s'hi han afegit (0 si no és vàlid).
## Si l'objecte ja hi és, se sumen a la fila existent.
func add(kind: String, item_id: StringName, count: int = 1) -> int:
	if item_id == &"" or count <= 0:
		return 0
	for entry in _entries:
		if String(entry.kind) == kind and StringName(entry.item_id) == item_id:
			entry.count = int(entry.count) + count
			return count
	_entries.append({"kind": kind, "item_id": item_id, "count": count})
	return count


## Treu fins a `count` unitats d'un objecte i retorna les que s'han tret. Quan
## la fila es queda a zero, s'esborra de la cistella.
func remove(kind: String, item_id: StringName, count: int = 1) -> int:
	if count <= 0:
		return 0
	for i in range(_entries.size()):
		var entry: Dictionary = _entries[i]
		if String(entry.kind) == kind and StringName(entry.item_id) == item_id:
			var taken: int = mini(count, int(entry.count))
			entry.count = int(entry.count) - taken
			if int(entry.count) <= 0:
				_entries.remove_at(i)
			return taken
	return 0


## Cert si hi ha alguna unitat d'aquest objecte en aquest tipus d'entrada.
func has(kind: String, item_id: StringName) -> bool:
	return count_of(kind, item_id) > 0

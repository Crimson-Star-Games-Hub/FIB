class_name LootTransfer
extends RefCounted
## Operacions compartides entre les fonts de botí (contenidors, cadàvers) i
## l'inventari. Les fan servir `LootScreen` (pantalla completa) i `QuickLoot`
## (llista ràpida) perquè totes dues comparteixin pes, Vaines, durabilitat i
## persistència sense duplicar la lògica.


## Aplana les entrades de diverses fonts de botí en una llista amb referències.
## Retorna `{sources, groups, entries, refs}` amb el mateix format que espera
## `LootScreen` (`groups`: `{source, title, entries, start}`; `refs`:
## `{source, index, title}`).
static func collect_entries(sources: Array) -> Dictionary:
	var groups: Array = []
	var entries: Array = []
	var refs: Array = []
	var valid_sources: Array = []
	var start := 0
	for s in sources:
		if s == null or not is_instance_valid(s):
			continue
		valid_sources.append(s)
		var raw = s.call("loot_entries")
		var source_entries: Array = raw.duplicate(true) if raw is Array else []
		var title := "BOTÍ"
		if s.has_method("loot_title"):
			title = String(s.call("loot_title"))
		groups.append({"source": s, "title": title, "entries": source_entries, "start": start})
		for i in range(source_entries.size()):
			entries.append(source_entries[i])
			refs.append({"source": s, "index": i, "title": title})
		start += source_entries.size()
	return {"sources": valid_sources, "groups": groups, "entries": entries, "refs": refs}


## Quantitats màximes d'unitats de `def` que caben ara a l'inventari.
static func max_fit_in_inventory(def: ItemDef, want: int) -> int:
	if def == null or want <= 0:
		return 0
	# La moneda directa (Vaines) no ocupa espai ni pes a l'inventari.
	if def.is_currency():
		return want
	if GameState.inventory.has_room(def, want):
		return want
	var lo := 1
	var hi := want - 1
	var best := 0
	while lo <= hi:
		var mid := (lo + hi) / 2
		if GameState.inventory.has_room(def, mid):
			best = mid
			lo = mid + 1
		else:
			hi = mid - 1
	return best


## Passa la pila sencera (o `requested` unitats) de la font a l'inventari.
## Retorna `{moved: int, full: bool}`: `moved` és el nombre d'unitats mogudes i
## `full` indica que no hi cabia tot (o res) per pes de l'inventari.
static func source_to_inventory(
	source: Object,
	local_index: int,
	requested: int = -1,
	ignore_weight: bool = false,
) -> Dictionary:
	var result := {"moved": 0, "full": false}
	if source == null or not is_instance_valid(source):
		return result
	var raw = source.call("loot_entries")
	if not (raw is Array):
		return result
	var entries: Array = raw
	if local_index < 0 or local_index >= entries.size():
		return result
	var entry: Dictionary = entries[local_index]
	var def := ItemDB.by_id(StringName(entry.get("id", &"")))
	var available := int(entry.get("count", 0))
	if def == null or available <= 0:
		return result
	var want := available if requested <= 0 else mini(requested, available)
	var take_limit := want
	if not def.is_currency() and not ignore_weight:
		var fit := max_fit_in_inventory(def, want)
		if fit <= 0:
			result["full"] = true
			return result
		take_limit = fit
	var taken: Dictionary = source.call("loot_take_at", local_index, take_limit)
	if taken.is_empty():
		return result
	var take_def := ItemDB.by_id(StringName(taken.get("id", &"")))
	var take_count := int(taken.get("count", 0))
	if take_def == null or take_count <= 0:
		source.call("loot_put", taken)
		return result
	# Les Vaines en mà no passen per l'inventari: se sumen directament al saldo.
	if take_def.is_currency():
		GameState.add_vaines(take_count)
		AudioDirector.play_pickup()
		result["moved"] = take_count
		return result
	var durability := float(taken.get("durability", -1.0))
	var added := false
	if ignore_weight:
		added = GameState.force_add_item(
			take_def, take_count, durability if durability >= 0.0 else -1.0
		)
	elif durability >= 0.0:
		added = GameState.inventory.add_item(take_def, take_count, durability)
	else:
		added = GameState.add_item(take_def, take_count)
	if not added:
		source.call("loot_put", taken)
		result["full"] = true
		return result
	AudioDirector.play_pickup()
	result["moved"] = take_count
	return result


## Agafa tot el que cap a l'inventari de totes les fonts indicades. Retorna les
## unitats mogudes. Respecta el pes màxim (llevat que `ignore_weight` sigui
## cert, reservat a les trampes) i suma les Vaines directament.
static func take_all(sources: Array, ignore_weight: bool = false) -> int:
	if sources.is_empty():
		return 0
	var moved := 0
	var guard := 0
	while guard < 512:
		guard += 1
		var took := false
		for s in sources:
			if s == null or not is_instance_valid(s):
				continue
			var raw = s.call("loot_entries")
			if not (raw is Array):
				continue
			var entries: Array = raw
			for i in range(entries.size()):
				var entry: Dictionary = entries[i]
				var def := ItemDB.by_id(StringName(entry.get("id", &"")))
				if def == null:
					continue
				if not ignore_weight \
						and max_fit_in_inventory(def, int(entry.get("count", 0))) <= 0:
					continue
				var res := source_to_inventory(s, i, -1, ignore_weight)
				var n := int(res.get("moved", 0))
				if n > 0:
					moved += n
					took = true
					break
			if took:
				break
		if not took:
			break
	return moved

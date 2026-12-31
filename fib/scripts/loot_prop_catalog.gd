class_name LootPropCatalog
extends RefCounted
## Catàleg únic dels props de Blender que també són contenidors saquejables.
##
## Els carregadors dels kits (`MansionAssets`, `RasoAssets`, `BrutalistAssets`,
## `FactoryAssets` i `CatacumbesAssets`) criden `attach()` en instanciar cada
## prop: si l'àlies dels armaris, prestatges, caixes o contenidors és a la
## taula, s'hi adjunta un `LootContainer` invisible (`hide_visual = true`) amb
## el botí i la zona de detecció adaptats a l'AABB real del model. Així cap
## armari de Blender no queda sense interacció i el botí es defineix en un sol
## lloc per zona.

const NEAR_DUPLICATE_RADIUS := 0.35
const NEAR_AUTO_LOOT_RADIUS := 0.45

static var _profiles_cache: Dictionary = {}


## Descripció curta d'un perfil: tipus de contenidor, pool de botí, probabilitat
## de ser buit, màxim de tipus d'objecte i màxim d'unitats per tipus.
static func _p(kind: int, pool: String, empty: float, max_items: int = 2,
		count_max: int = 2, rare: Dictionary = {}) -> Dictionary:
	return {
		"kind": kind, "pool": pool, "empty": empty,
		"max_items": max_items, "count_max": count_max,
		"rare": rare,
	}


## Perfil tancat amb pany: `skills` són les habilitats que l'obren i `minimum`
## el que cal tenir-ne. A dins hi ha d'haver sempre alguna cosa que ho valgui.
static func _locked(profile: Dictionary, skills: Array[StringName], minimum: int) -> Dictionary:
	profile["lock"] = {"skills": skills, "min": minimum}
	profile["empty"] = 0.0
	return profile


static func _profiles() -> Dictionary:
	if not _profiles_cache.is_empty():
		return _profiles_cache
	var armari := LootContainer.Kind.ARMARI
	var llibreria := LootContainer.Kind.LLIBRERIA
	var caixa := LootContainer.Kind.CAIXA
	var paperera := LootContainer.Kind.PAPERERA
	var contenidor := LootContainer.Kind.CONTENIDOR
	var bossa := LootContainer.Kind.BOSSABROSSA
	_profiles_cache = {
		&"mansion": {
			&"console": _p(armari, "luxury", 0.45),
			&"display": _p(armari, "luxury", 0.45),
			&"pantry": _p(armari, "luxury", 0.50),
			&"fridge": _p(armari, "luxury", 0.40),
			&"safe": _p(armari, "luxury", 0.30, 3),
			&"nightstand": _p(armari, "luxury", 0.55, 1),
			&"wardrobe": _p(armari, "luxury", 0.25, 3),
			&"counter": _p(armari, "luxury", 0.75, 1),
		},
		&"hospital": {
			&"cabinet": _p(armari, "hospital", 0.45, 2, 2, ItemDB.hospital_loot_replacements()),
			&"file_cabinet": _p(armari, "hospital", 0.50, 2, 2, ItemDB.hospital_loot_replacements()),
			&"inst_cabinet": _locked(_p(armari, "medicine", 0.0, 3, 2,
				ItemDB.hospital_loot_replacements()), SkillLock.ELECTRONIC, 10),
			&"locker": _p(armari, "hospital", 0.50, 2, 2, ItemDB.hospital_loot_replacements()),
			&"shelf": _p(armari, "hospital", 0.55, 2, 2, ItemDB.hospital_loot_replacements()),
			&"crate": _p(caixa, "hospital", 0.45, 2, 2, ItemDB.hospital_loot_replacements()),
			&"med_cart": _p(caixa, "hospital", 0.50, 1, 2, ItemDB.hospital_loot_replacements()),
			&"cleaning_cart": _p(caixa, "basic", 0.65, 1),
			&"bin": _p(paperera, "basic", 0.80, 1, 1),
		},
		&"ajuntament": {
			&"bookshelf": _p(llibreria, "library", 0.60),
			&"file_cabinet": _p(armari, "loot", 0.55),
			&"sideboard": _p(armari, "loot", 0.55),
			&"safe": _locked(_p(armari, "safe", 0.0, 3), SkillLock.FORCED, 20),
			&"display_case": _p(armari, "loot", 0.50),
			&"bin": _p(paperera, "basic", 0.85, 1, 1),
		},
		&"casa": {
			&"wardrobe": _p(armari, "loot", 0.30),
			&"crate": _p(caixa, "loot", 0.45),
			&"shelf": _p(armari, "loot", 0.55),
			&"sideboard": _p(armari, "loot", 0.50),
			&"fridge": _p(armari, "loot", 0.45),
			&"fridge_broken": _p(armari, "loot", 0.55),
			&"kitchen_base": _p(armari, "loot", 0.60, 1),
			&"kitchen_base_worn": _p(armari, "loot", 0.60, 1),
			&"wall_cabinet": _p(armari, "loot", 0.60, 1),
			&"nightstand": _p(armari, "loot", 0.55, 1),
			&"cardboard_box": _p(caixa, "loot", 0.60),
			&"toolbox": _p(caixa, "loot", 0.55, 1),
		},
		&"raso": {
			&"dumpster": _p(contenidor, "city", 0.90),
			&"crate": _p(caixa, "city", 0.75),
			&"container": _p(contenidor, "city", 0.85),
			&"dumpster_steel": _p(contenidor, "city", 0.90),
			&"crate_slats": _p(caixa, "city", 0.75),
			&"container_box": _p(contenidor, "city", 0.85),
			&"trash_bin": _p(paperera, "city", 0.85, 1, 1),
			&"trash_bag": _p(bossa, "city", 0.88, 1, 1),
			&"motel_wardrobe": _p(armari, "loot", 0.30),
			&"nightstand": _p(armari, "loot", 0.60, 1),
		},
		&"bunker": {
			&"locker": _p(armari, "loot", 0.50),
			&"storage_rack": _p(armari, "loot", 0.55),
			&"supply_crate": _p(caixa, "loot", 0.35),
			&"ammo_crate": _locked(_p(caixa, "ammo", 0.0, 2, 2), SkillLock.FORCED, 10),
			&"weapon_rack": _locked(_p(armari, "armory", 0.0, 3), SkillLock.ELECTRONIC, 20),
		},
		&"clavegueram": {
			&"crate": _p(caixa, "basic", 0.30),
			&"control_cabinet": _locked(_p(armari, "electronic", 0.0, 2), SkillLock.ELECTRONIC, 10),
			&"tool_cart": _p(caixa, "basic", 0.65, 1),
		},
		&"factories": {
			&"locker_row": _p(armari, "loot", 0.50),
			&"cold_shelf": _p(armari, "loot", 0.60),
			&"pallet_crates": _p(caixa, "loot", 0.55),
			&"crate_open_cans": _p(caixa, "loot", 0.50),
			&"crate_open_parts": _p(caixa, "loot", 0.50),
			&"fish_crate": _p(caixa, "basic", 0.65, 1),
		},
		&"catacumbes": {
			&"sarcophagus": _p(caixa, "loot", 0.40),
			&"sarcophagus_worn": _p(caixa, "loot", 0.50),
			&"reliquary_box": _p(caixa, "loot", 0.35),
		},
		&"church": {
			&"confessional": _p(armari, "loot", 0.70, 1),
			&"tabernacle": _p(caixa, "loot", 0.65, 1),
			&"sacristy_cabinet": _p(armari, "loot", 0.55),
		},
	}
	return _profiles_cache


## Taula pública només de lectura (proves i eines d'auditoria).
static func profile_for(kit: StringName, asset: String) -> Dictionary:
	var table: Dictionary = _profiles().get(kit, {})
	return table.get(StringName(asset), {})


static func profile_assets(kit: StringName) -> Array:
	var table: Dictionary = _profiles().get(kit, {})
	return table.keys()


## Converteix un nom de pool del catàleg en la llista d'objectes de botí.
static func pool_for(pool_name: String) -> Array:
	match pool_name:
		"luxury":
			return [
				&"vi_blanc", &"vi_negre", &"cervesa", &"caviar",
				&"filets", &"champagne", &"cognac", &"whiskey",
				&"vodka", &"xocolates",
			]
		"hospital":
			return ItemDB.hospital_loot_pool()
		"basic":
			return ItemDB.basic_loot_pool()
		"city":
			return ItemDB.ciutat_loot_pool()
		"ammo":
			return [&"municio_plom", &"municio_escopeta"]
		"safe":
			return [&"kit_primers_auxilis", &"quitapenas", &"tiza", &"whiskey", &"bateria"]
		"food":
			return [&"racio", &"racio", &"filets", &"verdures", &"formatge", &"cervesa"]
		"armory":
			return [&"municio_plom", &"municio_escopeta", &"bateria", &"kit_reparacio"]
		"medicine":
			return [&"banda_medicinal", &"remei_cassola", &"quitapenas"]
		"electronic":
			return [&"bateria", &"cargols", &"plastic"]
		"library", "llibrary", "llibres", "llibreria", "llibres_vells", "paper":
			return [&"paper_vell", &"drap_brut", &"cuir"]
		_:
			return ItemDB.loot_pool()


## Adjunta un `LootContainer` invisible al prop de Blender acabat d'instanciar.
## Retorna el contenidor creat o `null` si l'àlies no és saquejable (o ja hi
## havia un contenidor al mateix lloc, per exemple un prop duplicat).
static func attach(wrapper: Node3D, kit: StringName, asset: String) -> LootContainer:
	if wrapper == null:
		return null
	var profile := profile_for(kit, asset)
	if profile.is_empty():
		return null
	for child in wrapper.get_children():
		if child is LootContainer and child.has_meta(&"auto_loot"):
			return child as LootContainer
	if _has_loot_near(wrapper):
		return null
	var loot := LootContainer.new()
	loot.name = "BotiBlender"
	loot.set_meta(&"auto_loot", true)
	loot.set("kind", int(profile["kind"]))
	loot.hide_visual = true
	loot.loot_table = pool_for(String(profile["pool"]))
	loot.empty_chance = float(profile["empty"])
	loot.min_items = 1
	loot.max_items = int(profile["max_items"])
	loot.count_min = 1
	loot.count_max = int(profile["count_max"])
	loot.persist_state = true
	if profile.has("lock"):
		loot.lock = SkillLock.new(profile["lock"]["skills"], int(profile["lock"]["min"]))
	loot.rare_replacements = (profile.get("rare", {}) as Dictionary).duplicate(true)
	_apply_model_bounds(wrapper, loot)
	var s := wrapper.scale
	loot.position = Vector3.ZERO
	if absf(s.x) > 0.0001 and absf(s.y) > 0.0001 and absf(s.z) > 0.0001:
		loot.scale = Vector3(1.0 / s.x, 1.0 / s.y, 1.0 / s.z)
	wrapper.add_child(loot)
	return loot


## Crea o reutilitza el contenidor associat a un prop ja col·locat (o crea un
## `LootContainer` ocult si no existeix) i li aplica un perfil de botí concret.
## És el pont dels mòduls que necessiten botí especial, ammo o id persistent.
static func configure_for_prop(visual: Node, parent: Node, kind: int,
		pos: Vector3, yaw_deg: float, table: Array, initial_entries: Array,
		empty_chance: float, min_items: int, max_items: int, count_min: int,
		count_max: int, persistent_id: StringName = &"",
		persist: bool = true) -> LootContainer:
	var target: LootContainer = null
	if visual is Node3D:
		for child in visual.get_children():
			if child is LootContainer and child.has_meta(&"auto_loot"):
				target = child as LootContainer
				break
	if target == null:
		target = _find_auto_loot_near(parent, pos)
	if target == null:
		target = LootContainer.new()
		target.set("kind", kind)
		target.hide_visual = true
		target.position = pos
		target.rotation.y = deg_to_rad(yaw_deg)
		if persistent_id != &"":
			target.persistent_id = persistent_id
			target.persist_state = persist
		if parent != null:
			parent.add_child(target)
	var final_id := persistent_id
	if final_id == &"":
		final_id = target.persistent_id
	target.configure_loot(kind, table, initial_entries,
		empty_chance, min_items, max_items, count_min, count_max, final_id, persist)
	return target


static func _has_loot_near(wrapper: Node3D) -> bool:
	if not wrapper.is_inside_tree():
		return false
	var target_pos := wrapper.global_position
	for node in wrapper.get_tree().get_nodes_in_group("loot_sources"):
		if node is LootContainer and not (node as Node).is_queued_for_deletion():
			if (node as Node3D).global_position.distance_to(target_pos) < NEAR_DUPLICATE_RADIUS:
				return true
	return false


static func _find_auto_loot_near(parent: Node, pos: Vector3) -> LootContainer:
	if parent == null or not parent.is_inside_tree():
		return null
	var target_pos := pos
	if parent is Node3D:
		target_pos = (parent as Node3D).to_global(pos)
	var best: LootContainer = null
	var best_dist := NEAR_AUTO_LOOT_RADIUS
	for node in parent.get_tree().get_nodes_in_group("loot_sources"):
		if not (node is LootContainer):
			continue
		var candidate := node as LootContainer
		if not candidate.has_meta(&"auto_loot") or candidate.is_queued_for_deletion():
			continue
		var dist := candidate.global_position.distance_to(target_pos)
		if dist < best_dist:
			best_dist = dist
			best = candidate
	return best


## Calcula l'AABB del model de Blender dins l'embolcall, ja escalat, i el posa
## al `LootContainer` perquè la detecció i el prompt s'ajustin al prop real.
static func _apply_model_bounds(wrapper: Node3D, loot: LootContainer) -> void:
	if wrapper.get_child_count() == 0:
		return
	var model := wrapper.get_child(0) as Node3D
	if model == null:
		return
	var boxes: Array[AABB] = []
	_collect_aabbs(model, Transform3D.IDENTITY, boxes)
	if boxes.is_empty():
		return
	var out := boxes[0]
	for i in range(1, boxes.size()):
		out = out.merge(boxes[i])
	if out.size.length_squared() <= 0.0001:
		return
	out = AABB(out.position * wrapper.scale, out.size * wrapper.scale)
	loot.set_custom_aabb(out)


static func _collect_aabbs(node: Node, parent_xform: Transform3D, out: Array[AABB]) -> void:
	var xform := parent_xform
	if node is Node3D:
		xform = parent_xform * (node as Node3D).transform
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			out.append(_xform_aabb(mi.mesh.get_aabb(), xform))
	for child in node.get_children():
		_collect_aabbs(child, xform, out)


static func _xform_aabb(aabb: AABB, xform: Transform3D) -> AABB:
	var out := AABB()
	var started := false
	for x in [aabb.position.x, aabb.end.x]:
		for y in [aabb.position.y, aabb.end.y]:
			for z in [aabb.position.z, aabb.end.z]:
				var p: Vector3 = xform * Vector3(x, y, z)
				if not started:
					out = AABB(p, Vector3.ZERO)
					started = true
				else:
					out = out.expand(p)
	return out

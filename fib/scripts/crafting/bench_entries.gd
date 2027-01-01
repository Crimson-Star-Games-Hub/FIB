class_name BenchEntries
extends RefCounted
## Què surt a la llista del banc de fabricació a cada pestanya. Cada entrada és un
## diccionari amb `kind`, `id`, `name`, `subtitle`, `icon`, `ok`, `check` i:
##   - `section`: encapçalament del grup (les entrades d'un grup van seguides);
##   - `trailing` i `trailing_color`: text de la dreta, si no és el de sempre;
##   - `shown`: objecte que s'ensenya en 3D.

const SECTION_OPTICS := "MIRES"
const SECTION_MODS := "ALTRES MILLORES"
const SECTION_WEAPON := "L'ARMA"

## Ordre i nom dels grups de receptes.
const RECIPE_SECTIONS := [
	[ItemDef.Category.CONSUMABLE, "REMEIS I MENJAR"],
	[ItemDef.Category.AMMO, "MUNICIÓ"],
	[ItemDef.Category.WEAPON, "ARMES"],
	[ItemDef.Category.ARMOR, "ARMADURES"],
	[ItemDef.Category.MISC, "PECES I EINES"],
	[ItemDef.Category.JUNK, "MATERIALS"],
]


static func recipes(skill_filter: StringName, ready_only: bool) -> Array:
	var groups := {}
	for id in Crafting.recipe_ids():
		var check := Crafting.check_recipe(id)
		var out: ItemDef = check.get("output_def", Crafting.recipe_output(id)) as ItemDef
		if out == null:
			continue
		var skill := StringName(Crafting.recipe(id).get("skill", Attribute.MECANICA))
		if not skill_filter.is_empty() and skill != skill_filter:
			continue
		var ok := bool(check.get("ok", false))
		if ready_only and not ok:
			continue
		if not groups.has(out.category):
			groups[out.category] = []
		groups[out.category].append({
			"kind": "recipe", "id": id, "skill": skill,
			"name": "%s ×%d" % [out.display_name, int(check.get("output_count", 1))],
			"icon": out.icon, "shown": out,
			"subtitle": _skill_text(check),
			"ok": ok, "check": check,
		})
	var entries: Array = []
	for section in RECIPE_SECTIONS:
		for entry in groups.get(section[0], []):
			entry["section"] = section[1]
			entries.append(entry)
	return entries


static func weapons() -> Array:
	var entries: Array = []
	var stacks := GameState.inventory.stacks()
	for i in range(stacks.size()):
		var stack: Dictionary = stacks[i]
		var def: ItemDef = stack.get("def", null) as ItemDef
		if def == null or not def.is_weapon():
			continue
		var parts: Array[String] = ["Mal %.1f · %s" % [
			def.base_damage, Attribute.display_name(def.damage_type)]]
		if def.is_durable():
			parts.append("Durabilitat %d/%d" % [
				roundi(float(stack.get("durability", def.max_durability))), roundi(def.max_durability)])
		var equipped := GameState.is_stack_equipped(def, int(stack.get("uid", 0)))
		entries.append({
			"kind": "weapon", "id": def.id, "index": i, "def": def, "shown": def,
			"name": def.display_name, "icon": def.icon,
			"subtitle": "  ·  ".join(parts),
			"ok": true,
			"trailing": "EQUIPADA" if equipped else "TRIAR",
			"trailing_color": MenuStyle.BRIGHT if equipped else MenuStyle.GOLD,
			"check": {},
		})
	return entries


## Tot el que es pot fer amb una arma: primer les mires (la muntada a dalt), després
## la resta de millores i, al final, el nom i el desmuntatge.
static func weapon_options(index: int, weapon: ItemDef) -> Array:
	var optics: Array = []
	var others: Array = []
	var current := WeaponOptics.of(weapon)
	if not current.is_empty():
		optics.append(_mounted_optic(index, weapon, current))
	for id in weapon.mods:
		if id != current:
			others.append(_mounted_mod(index, weapon, id))
	for id in Crafting.available_mods_for(weapon):
		var entry := _mod(index, weapon, id)
		(optics if Crafting.slot_of(id) == WeaponOptics.SLOT else others).append(entry)
	var dismantle := Crafting.check_dismantle_at(index)
	var own: Array = [{
		"kind": "rename", "id": &"rename", "index": index, "weapon": weapon, "shown": weapon,
		"name": "Canviar el nom", "icon": weapon.icon,
		"subtitle": "Posa un nom propi a aquesta arma",
		"ok": true, "trailing": "GRATIS", "trailing_color": MenuStyle.GOLD,
		"check": {"ok": true},
	}, {
		"kind": "dismantle", "id": &"dismantle", "index": index, "weapon": weapon, "shown": weapon,
		"name": "Desmuntar l'arma", "icon": weapon.icon,
		"subtitle": yield_summary(dismantle.get("yields", {})),
		"ok": bool(dismantle.get("ok", false)), "check": dismantle,
	}]
	var entries: Array = []
	for group in [[SECTION_OPTICS, optics], [SECTION_MODS, others], [SECTION_WEAPON, own]]:
		for entry in group[1]:
			entry["section"] = group[0]
			entries.append(entry)
	return entries


static func _mod(index: int, weapon: ItemDef, id: StringName) -> Dictionary:
	var check := Crafting.check_mod_at(index, id)
	var m := Crafting.mod(id)
	var is_optic := Crafting.slot_of(id) == WeaponOptics.SLOT
	var entry := {
		"kind": "mod", "id": id, "index": index, "weapon": weapon,
		"shown": check.get("output_def", weapon),
		"name": capitalize(String(m.get("label", id))),
		"icon": WeaponOptics.icon(id) if is_optic else weapon.icon,
		"subtitle": "%s  ·  %s" % [
			WeaponOptics.feature_text(id) if is_optic else WeaponModCatalog.bonus_text(m),
			_skill_text({"skill": m.get("skill", Attribute.MECANICA), "skill_required": m.get("skill_required", 0)}),
		],
		"ok": bool(check.get("ok", false)), "check": check,
	}
	if bool(check.get("spare", false)) and entry["ok"]:
		entry["trailing"] = "A L'ARMARI"
	return entry


static func _mounted_optic(index: int, weapon: ItemDef, id: StringName) -> Dictionary:
	var fitted := WeaponOptics.mounted(weapon) == id
	return {
		"kind": "mounted", "id": id, "index": index, "weapon": weapon, "shown": weapon,
		"name": WeaponOptics.display_name(id), "icon": WeaponOptics.icon(id),
		"subtitle": WeaponOptics.feature_text(id),
		"ok": true, "removable": fitted,
		"trailing": "MUNTADA" if fitted else "DE FÀBRICA",
		"trailing_color": MenuStyle.BRIGHT, "check": {"ok": fitted},
	}


static func _mounted_mod(index: int, weapon: ItemDef, id: StringName) -> Dictionary:
	var m := Crafting.mod(id)
	return {
		"kind": "mounted", "id": id, "index": index, "weapon": weapon, "shown": weapon,
		"name": capitalize(String(m.get("label", id))), "icon": weapon.icon,
		"subtitle": WeaponModCatalog.bonus_text(m),
		"ok": true, "removable": false,
		"trailing": "APLICADA", "trailing_color": MenuStyle.BRIGHT, "check": {"ok": false},
	}


static func repairs() -> Array:
	var entries: Array = []
	var stacks := GameState.inventory.stacks()
	for i in range(stacks.size()):
		var stack: Dictionary = stacks[i]
		var def: ItemDef = stack.get("def", null) as ItemDef
		if def == null or not def.is_durable():
			continue
		var current := float(stack.get("durability", def.max_durability))
		if current >= def.max_durability - 0.0001:
			continue
		var check := Crafting.check_repair_at(i)
		entries.append({
			"kind": "repair", "id": def.id, "index": i, "shown": def,
			"name": def.display_name, "icon": def.icon,
			"subtitle": "Durabilitat %d/%d  ·  %s" % [
				roundi(current), roundi(def.max_durability),
				"Kit de reparació" if bool(check.get("uses_kit", false)) else "Matèries primeres",
			],
			"ok": bool(check.get("ok", false)), "check": check,
		})
	return entries


static func rations() -> Array:
	var entries: Array = []
	for food in Crafting.food_stacks():
		var def: ItemDef = food.get("def", null) as ItemDef
		if def == null:
			continue
		var per_unit := Crafting.ration_yield_for(def)
		var check := Crafting.check_ration_at(int(food.get("index", -1)))
		entries.append({
			"kind": "ration", "id": def.id, "index": int(food.get("index", -1)),
			"def": def, "shown": def,
			"name": "%s ×%d" % [def.display_name, int(food.get("count", 0))], "icon": def.icon,
			"subtitle": "%d %s per unitat" % [per_unit, "ració" if per_unit == 1 else "racions"],
			"ok": bool(check.get("ok", false)), "check": check,
		})
	return entries


static func yield_summary(yields: Dictionary) -> String:
	if yields.is_empty():
		return "Sense materials recuperables"
	var parts: Array[String] = []
	for id in yields:
		var def := ItemDB.by_id(StringName(id))
		parts.append("%s ×%d" % [def.display_name if def != null else String(id), int(yields[id])])
	return "Recuperar: " + ", ".join(parts)


static func capitalize(text: String) -> String:
	return text.left(1).to_upper() + text.substr(1)


static func _skill_text(check: Dictionary) -> String:
	return "%s %d" % [
		Attribute.display_name(StringName(check.get("skill", Attribute.MECANICA))),
		int(check.get("skill_required", 0)),
	]

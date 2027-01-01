class_name BenchSheets
extends RefCounted
## Què s'escriu a la fitxa del banc per a cada mena d'entrada de `BenchEntries`.


static func show(s: CraftingScreen, kind: String, entry: Dictionary, check: Dictionary) -> void:
	match kind:
		"weapon": _weapon(s, entry)
		"rename": _rename(s, entry)
		"dismantle": _dismantle(s, entry, check)
		"ration": _ration(s, check)
		"repair": _repair(s, entry, check)
		"mounted": _mounted(s, entry)
		"mod": _mod(s, entry, check)
		"recipe": _recipe(s, entry, check)


static func _weapon(s: CraftingScreen, entry: Dictionary) -> void:
	var weapon: ItemDef = entry["def"]
	s._detail.describe(weapon.description)
	s._detail.tag_optic(WeaponOptics.of(weapon))
	s._detail.show_weapon(weapon)
	s._set_action("OBRIR LES MILLORES [E]", true)


static func _rename(s: CraftingScreen, entry: Dictionary) -> void:
	var weapon: ItemDef = entry["weapon"]
	s._detail.describe("Posa un nom propi a aquesta arma. Es conserven el mal, les millores i la durabilitat.")
	if not s._rename_input.visible or s._rename_target_index != int(entry["index"]) \
			or s._rename_target_id != weapon.id:
		# Sense les millores, que es tornen a escriure soles al darrere.
		s._rename_input.text = weapon.custom_name if not weapon.custom_name.is_empty() \
			else ItemDB.by_id(Crafting.weapon_base_id(weapon)).display_name
		s._rename_target_index = int(entry["index"])
		s._rename_target_id = weapon.id
	s._rename_input.visible = true
	s._set_action("GUARDAR NOM", true)


static func _dismantle(s: CraftingScreen, entry: Dictionary, check: Dictionary) -> void:
	s._detail.describe("Desmunta l'arma i en recupera materials. L'arma es perdrà.")
	s._detail.show_weapon(entry["weapon"])
	s._detail.show_yields(check)
	s._set_action("DESMUNTAR [E]", bool(check.get("ok", false)))


static func _ration(s: CraftingScreen, check: Dictionary) -> void:
	s._detail.describe("Converteix aquest menjar en racions, la moneda dels viatges de llarg abast. "
		+ "No pesen gairebé res.")
	s._detail.facts("Se'n gasten: %d\nRacions que en surten: +%d (%d per unitat)" % [
		int(check.get("count", 0)), int(check.get("output_count", 0)), int(check.get("yield_per_unit", 0))])
	s._detail.show_needs(check)
	s._set_action("CONVERTIR [E]", bool(check.get("ok", false)))


static func _repair(s: CraftingScreen, entry: Dictionary, check: Dictionary) -> void:
	s._detail.describe("Reparar torna a deixar la durabilitat al màxim. Cost: %s." % (
		"1 Kit de reparació" if bool(check.get("uses_kit", false)) else "només matèries primeres"))
	s._detail.facts("Durabilitat: %d → %d" % [
		roundi(float(check.get("current_durability", 0.0))), roundi(float(check.get("max_durability", 1.0)))])
	s._detail.show_weapon(entry["shown"])
	s._detail.show_needs(check)
	s._set_action("REPARAR [E]", bool(check.get("ok", false)))


static func _mounted(s: CraftingScreen, entry: Dictionary) -> void:
	var weapon: ItemDef = entry["weapon"]
	var id: StringName = entry["id"]
	s._detail.describe(String(Crafting.mod(id).get("description", "La mira que l'arma porta de fàbrica.")))
	s._detail.tag_optic(id)
	if bool(entry["removable"]):
		s._detail.show_weapon(Crafting.without_mod(weapon, id), weapon)
		s._detail.status("En treure-la es desa a l'armari: tornar-la a muntar no gasta res.", MenuStyle.TEXT_MUTED)
		s._set_action("TREURE LA MIRA [E]", true)
		return
	s._detail.show_weapon(weapon)
	s._set_action("JA LA PORTA", false)


static func _mod(s: CraftingScreen, entry: Dictionary, check: Dictionary) -> void:
	var weapon: ItemDef = entry["weapon"]
	var id: StringName = entry["id"]
	var is_optic := Crafting.slot_of(id) == WeaponOptics.SLOT
	s._detail.describe(String(Crafting.mod(id).get("description", "")))
	s._detail.tag_optic(id)
	s._detail.show_weapon(check.get("output_def", null) as ItemDef, weapon)
	var old := WeaponOptics.mounted(weapon)
	if is_optic and not old.is_empty():
		s._detail.compare_with("Substitueix: %s (anirà a l'armari)." % WeaponOptics.display_name(old))
	s._detail.show_needs(check)
	s._set_action("MUNTAR LA MIRA [E]" if is_optic else "APLICAR LA MILLORA [E]", bool(check.get("ok", false)))


static func _recipe(s: CraftingScreen, entry: Dictionary, check: Dictionary) -> void:
	var out: ItemDef = entry["shown"]
	s._detail.describe(out.description)
	if out.is_weapon():
		s._detail.show_weapon(out, GameState.equipped_weapon())
		var versus := Crafting.compare_with_equipped(out)
		s._detail.compare_with("Equipat: %s  ·  Mal: %+.1f" % [versus["equipped_name"], versus["deltas"]["damage"]] \
			if bool(versus["has_equipped"]) else String(versus["text"]))
	else:
		var lines: Array[String] = []
		if out.is_consumable() and out.heal_amount > 0.0:
			lines.append("Cura: %.0f PV" % out.heal_amount)
		lines.append("Pes: %.2f kg" % out.weight)
		lines.append("Valor: ⟡ %d" % out.base_value)
		s._detail.facts("\n".join(lines))
	s._detail.show_needs(check)
	s._pin_btn.text = "TREURE DEL HUD [F]" if GameState.pinned_recipe == StringName(entry["id"]) \
		else "FIXAR AL HUD [F]"
	s._set_action("FABRICAR [E]", bool(check.get("ok", false)))

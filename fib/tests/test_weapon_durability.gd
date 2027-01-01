@tool
extends McpTestSuite
## Tests de la durabilitat de les armes i de la reparació al banc de
## fabricació: desgast per impacte, arma trencada, kit de reparació per a les
## armes de Plom/Violència/Voltatge i matèries primeres només per a les de
## Rovell, reparació sense cap habilitat, a més de la recepta del kit i la
## conservació del desgast en modificar una arma.

const KIT := &"kit_reparacio"
const MOD := &"mira_pistola"


func suite_name() -> String:
	return "weapon_durability"


func setup() -> void:
	GameState.inventory.clear(true)
	for attr in Attribute.ALL:
		GameState.stats.set_attribute(attr, 0)
	GameState.unequip(GameState.SLOT_WEAPON)
	GameState.unequip(GameState.SLOT_ARMOR)
	ItemDB.clear_dynamic_defs()


func _give_materials(materials: Dictionary) -> void:
	for id in materials.keys():
		var def := ItemDB.by_id(StringName(id))
		assert_true(def != null, "El material %s ha d'existir" % id)
		if def != null:
			GameState.inventory.force_add_item(def, int(materials[id]))


func _first_weapon_index() -> int:
	var stacks := GameState.inventory.stacks()
	for i in range(stacks.size()):
		var def: ItemDef = stacks[i].def
		if def.is_weapon():
			return i
	return -1


# --- Durabilitat -------------------------------------------------------------

func test_weapons_have_durability_and_other_items_do_not() -> void:
	for item in ItemDB.all():
		if item.is_weapon():
			assert_gt(item.max_durability, 0.0,
				"L'arma %s ha de tenir durabilitat màxima" % item.id)
			assert_true(item.is_durable(), "%s ha de ser durable" % item.id)
		else:
			assert_eq(item.max_durability, 0.0,
				"%s no pot tenir durabilitat d'arma" % item.id)


func test_wear_degrades_and_breaks_the_weapon() -> void:
	var pistol := ItemDB.pistola_plom()
	GameState.inventory.force_add_item(pistol, 1)
	var index := _first_weapon_index()
	assert_true(index >= 0, "La pistola ha de ser a l'inventari")
	assert_eq(GameState.inventory.durability_of(pistol.id), pistol.max_durability,
		"Una arma nova comença amb la durabilitat plena")
	var remaining := GameState.inventory.wear_durability(pistol.id, 25.0)
	assert_eq(remaining, pistol.max_durability - 25.0, "El desgast ha de restar punts")
	GameState.inventory.wear_durability(pistol.id, 999.0)
	assert_eq(GameState.inventory.durability_of(pistol.id), 0.0,
		"La durabilitat no pot baixar de zero")
	assert_true(WeaponDurability.is_broken(pistol), "Amb zero punts l'arma està trencada")
	assert_eq(GameState.inventory.set_durability_at(index, -50.0), 0.0,
		"La durabilitat es retalla a zero")


func test_wear_cost_depends_on_damage_type() -> void:
	assert_gt(WeaponDurability.wear_cost(ItemDB.bat_violencia()), 0.0,
		"El bat de Violència s'ha de desgastar")
	assert_gt(WeaponDurability.wear_cost(ItemDB.escopeta_rovell()), 0.0,
		"L'escopeta de Rovell s'ha de desgastar")
	assert_gt(WeaponDurability.wear_cost(ItemDB.arc_voltage()), 0.0,
		"L'arc de Voltatge s'ha de desgastar")
	assert_eq(WeaponDurability.wear_cost(null), 0.0,
		"Sense arma (punys) no hi ha desgast")


func test_melee_and_ranged_weapons_last_longer() -> void:
	var expected := {
		&"pistola_plom": 450.0,
		&"escopeta_rovell": 330.0,
		&"bat_violencia": 540.0,
		&"barra_ferro": 360.0,
		&"arc_voltage": 420.0,
		&"pistola_casolana": 270.0,
	}
	for id in expected.keys():
		var weapon := ItemDB.by_id(id)
		assert_true(weapon != null, "L'arma %s ha d'existir" % id)
		if weapon == null:
			continue
		assert_eq(weapon.max_durability, float(expected[id]),
			"La durabilitat màxima de %s s'ha d'haver duplicat" % id)
		var hits := weapon.max_durability / WeaponDurability.wear_cost(weapon)
		assert_true(hits >= 132.0,
			"%s ha de resistir almenys 132 impactes sense Manteniment (%.1f)" % [id, hits])
	assert_eq(ItemDB.quitapenas().max_durability, 300.0,
		"La Quitapenas no es desgasta i té la durabilitat de referència duplicada (300)")


func test_all_durable_weapons_double_the_previous_durability() -> void:
	var previous := {
		&"pistola_plom": 225.0,
		&"escopeta_rovell": 165.0,
		&"bat_violencia": 270.0,
		&"barra_ferro": 180.0,
		&"arc_voltage": 210.0,
		&"pistola_casolana": 135.0,
		&"quitapenas": 150.0,
	}
	for item in ItemDB.all():
		# Les armes del catàleg són posteriors i no tenen durabilitat anterior.
		if not item.is_durable() or WeaponCatalog.has(item.id):
			continue
		assert_true(previous.has(item.id),
			"L'arma durable %s ha de constar a la taula de durabilitats anteriors" % item.id)
		if not previous.has(item.id):
			continue
		assert_eq(item.max_durability, float(previous[item.id]) * 2.0,
			"La durabilitat màxima de %s ha de ser exactament el doble de l'anterior" % item.id)
	var bar := ItemDB.barra_ferro()
	var bar_hits := bar.max_durability / WeaponDurability.wear_cost(bar)
	assert_true(bar_hits >= 180.0,
		"La barra de ferro ha de resistir almenys 180 impactes de Violència sense Manteniment (%.1f)" % bar_hits)


func test_maintenance_talent_and_repair_still_work_with_new_durability() -> void:
	var pistol := ItemDB.pistola_plom()
	GameState.inventory.force_add_item(pistol, 1)
	var index := _first_weapon_index()
	var before := GameState.inventory.durability_of(pistol.id)
	var with_talent := WeaponDurability.wear_on_hit(
		pistol, 1.0 - Talent.WEAR_REDUCTION)
	var expected := WeaponDurability.wear_cost(pistol) * (1.0 - Talent.WEAR_REDUCTION)
	assert_true(absf((before - with_talent) - expected) < 0.001,
		"Manteniment ha de continuar reduint un 15%% el desgast (%.2f)" % (before - with_talent))
	assert_eq(before, 450.0,
		"Una pistola nova comença a la durabilitat màxima duplicada")

	GameState.inventory.force_add_item(ItemDB.kit_reparacio(), 1)
	assert_true(Crafting.repair_at(index), "La pistola s'ha de poder reparar amb el kit")
	assert_eq(GameState.inventory.durability_of(pistol.id), 450.0,
		"Reparar ha de restaurar la nova durabilitat màxima de 450")


# --- Reparació ---------------------------------------------------------------

func test_plom_weapon_needs_a_repair_kit_but_no_skill() -> void:
	var pistol := ItemDB.pistola_plom()
	GameState.inventory.force_add_item(pistol, 1)
	var index := _first_weapon_index()
	GameState.inventory.set_durability_at(index, 40.0)

	var blocked := Crafting.check_repair_at(index)
	assert_false(bool(blocked.get("ok", false)), "Sense kit no es pot reparar una pistola")
	assert_contains(String(blocked.get("reason", "")), "Kit de reparació",
		"El motiu ha d'esmentar el kit que falta")

	GameState.inventory.force_add_item(ItemDB.kit_reparacio(), 2)
	var ready := Crafting.check_repair_at(index)
	assert_eq(GameState.stats.get_attribute(Attribute.MECANICA), 0,
		"Reparar no ha de requerir Mecànica")
	assert_true(bool(ready.get("ok", false)),
		"Amb kit i Mecànica 0 la pistola s'ha de poder reparar")
	assert_false(ready.has("skill_name"), "La reparació no ha de mostrar cap habilitat")
	assert_true(bool(ready.get("uses_kit", false)), "La pistola ha de declarar que usa kit")
	assert_true(Crafting.repair_at(index), "La reparació ha de funcionar")
	assert_eq(GameState.inventory.durability_of(pistol.id), pistol.max_durability,
		"La pistola ha de quedar a durabilitat màxima")
	assert_eq(GameState.inventory.count_of(KIT), 1,
		"Només s'ha de consumir un kit per reparació")


func test_rovell_weapon_uses_only_raw_materials() -> void:
	var shotgun := ItemDB.escopeta_rovell()
	GameState.inventory.force_add_item(shotgun, 1)
	GameState.inventory.force_add_item(ItemDB.kit_reparacio(), 1)
	var index := _first_weapon_index()
	GameState.inventory.set_durability_at(index, 10.0)

	var materials := WeaponDurability.repair_materials(shotgun)
	assert_false(materials.has(KIT), "Una arma de Rovell no ha de consumir kit")
	assert_true(materials.has(&"ferralla") and materials.has(&"cargols"),
		"Una arma de Rovell s'ha de reparar amb matèries primeres")
	var blocked := Crafting.check_repair_at(index)
	assert_false(bool(blocked.get("ok", false)),
		"Sense matèries primeres l'escopeta no es pot reparar")
	assert_false(bool(blocked.get("uses_kit", true)),
		"L'escopeta no ha de declarar cap kit")

	_give_materials(materials)
	var ready := Crafting.check_repair_at(index)
	assert_true(bool(ready.get("ok", false)),
		"Amb ferralla i cargols l'escopeta s'ha de poder reparar")
	assert_true(Crafting.repair_at(index), "La reparació de Rovell ha de funcionar")
	assert_eq(GameState.inventory.durability_of(shotgun.id), shotgun.max_durability,
		"L'escopeta ha de quedar a durabilitat màxima")
	assert_eq(GameState.inventory.count_of(KIT), 1,
		"El kit no s'ha de tocar en reparar una arma de Rovell")


func test_voltage_weapon_repair_needs_kit_but_no_electronics() -> void:
	var arc := ItemDB.arc_voltage()
	GameState.inventory.force_add_item(arc, 1)
	GameState.inventory.force_add_item(ItemDB.kit_reparacio(), 1)
	var index := _first_weapon_index()
	GameState.inventory.set_durability_at(index, 20.0)

	var ready := Crafting.check_repair_at(index)
	assert_eq(GameState.stats.get_attribute(Attribute.ELECTRONICA), 0,
		"Reparar no ha de requerir Electrònica")
	assert_true(bool(ready.get("ok", false)),
		"Amb Electrònica 0 i kit s'ha de poder reparar")
	assert_true(Crafting.repair_at(index), "La reparació de l'arc ha de funcionar")


func test_full_weapon_cannot_be_repaired() -> void:
	GameState.inventory.force_add_item(ItemDB.bat_violencia(), 1)
	GameState.inventory.force_add_item(ItemDB.kit_reparacio(), 1)
	var index := _first_weapon_index()
	var check := Crafting.check_repair_at(index)
	assert_false(bool(check.get("ok", false)),
		"Una arma a ple rendiment no s'ha de poder reparar")
	assert_contains(String(check.get("reason", "")), "bon estat",
		"El motiu ha d'avisar que l'arma ja està bé")
	assert_false(Crafting.repair_at(index), "La reparació no ha de fer res")
	assert_eq(GameState.inventory.count_of(KIT), 1,
		"No s'ha de gastar el kit en una arma plena")


# --- Kit de reparació i modificacions ---------------------------------------

func test_repair_kit_recipe_outputs_the_item() -> void:
	var recipe := Crafting.recipe(KIT)
	assert_false(recipe.is_empty(), "Hi ha d'haver una recepta de kit de reparació")
	assert_eq(Crafting.recipe_output(KIT).id, KIT,
		"La recepta ha de produir el kit de reparació")
	GameState.stats.set_attribute(Attribute.MECANICA, 10)
	_give_materials(recipe.get("materials", {}))
	assert_true(Crafting.craft(KIT), "El kit de reparació s'ha de poder fabricar")
	assert_eq(GameState.inventory.count_of(KIT), 1,
		"El kit fabricat ha d'entrar a l'inventari")


func test_modding_a_weapon_keeps_its_durability() -> void:
	GameState.stats.set_attribute(Attribute.MECANICA, 25)
	var pistol := ItemDB.pistola_plom()
	GameState.inventory.force_add_item(pistol, 1)
	var index := _first_weapon_index()
	GameState.inventory.set_durability_at(index, 35.0)
	_give_materials(Crafting.mod(MOD).get("materials", {}))

	var check := Crafting.check_mod(MOD)
	assert_true(bool(check.get("ok", false)), "La millora ha de ser possible")
	assert_eq(float(check.get("candidate_durability", -1.0)), 35.0,
		"La comprovació ha de conservar el desgast de l'arma")
	assert_true(Crafting.apply_mod(MOD), "La variant s'ha d'aplicar")
	var stacks := GameState.inventory.stacks()
	var variant: ItemDef = null
	for stack in stacks:
		var def: ItemDef = stack.def
		if def.is_weapon():
			variant = def
	assert_true(variant != null, "Hi ha d'haver la variant a l'inventari")
	if variant == null:
		return
	assert_true(variant.is_modified(), "L'arma ha de ser una variant")
	assert_eq(variant.max_durability, pistol.max_durability,
		"La variant ha de conservar la durabilitat màxima de l'arma base")
	assert_eq(GameState.inventory.durability_of(variant.id), 35.0,
		"Modificar l'arma no ha de regalar una reparació")


# --- Diversos exemplars del mateix objecte -----------------------------------

func test_equipped_duplicate_weapon_keeps_its_own_durability() -> void:
	var bar := ItemDB.barra_ferro()
	GameState.inventory.force_add_item(bar, 1)
	var broken_uid := GameState.inventory.uid_at(0)
	GameState.inventory.set_durability_at(0, 0.0)
	GameState.inventory.force_add_item(bar, 1)
	var fresh_uid := GameState.inventory.uid_at(1)
	assert_true(broken_uid > 0 and fresh_uid > 0 and broken_uid != fresh_uid,
		"Cada exemplar ha de tenir una identitat pròpia")
	assert_true(GameState.equip(bar, broken_uid), "S'ha de poder equipar la barra trencada")
	assert_true(WeaponDurability.is_broken(bar), "L'exemplar trencat no pot atacar")
	assert_true(GameState.equip(bar, fresh_uid), "S'ha de poder equipar la barra nova")
	assert_eq(GameState.equipped_weapon_uid(), fresh_uid,
		"La ranura ha de recordar l'exemplar nou equipat")
	assert_eq(GameState.equipped_weapon_durability(), bar.max_durability,
		"El HUD ha de llegir la durabilitat de l'exemplar equipat")
	assert_false(WeaponDurability.is_broken(bar),
		"Equipar una arma nova sana no pot quedar bloquejat per una altra trencada")
	var remaining := WeaponDurability.wear_on_hit(bar)
	assert_eq(remaining, bar.max_durability - WeaponDurability.wear_cost(bar),
		"El desgast ha de restar només a l'exemplar equipat")
	assert_eq(GameState.inventory.durability_of_uid(broken_uid), 0.0,
		"El desgast no ha de tocar l'exemplar trencat")
	assert_eq(GameState.inventory.durability_of_uid(fresh_uid), remaining,
		"La barra nova ha de conservar el seu desgast propi")


func test_hotbar_selects_the_exact_duplicate_weapon() -> void:
	var bar := ItemDB.barra_ferro()
	GameState.inventory.force_add_item(bar, 1)
	var broken_uid := GameState.inventory.uid_at(0)
	GameState.inventory.set_durability_at(0, 0.0)
	GameState.inventory.force_add_item(bar, 1)
	var fresh_uid := GameState.inventory.uid_at(1)
	assert_true(GameState.assign_hotbar(1, bar, broken_uid))
	assert_true(GameState.assign_hotbar(2, bar, fresh_uid))
	var result := GameState.use_hotbar(2)
	assert_true(bool(result.get("ok", false)) and
		GameState.equipped_id(GameState.SLOT_WEAPON) == bar.id,
		"La ranura ràpida ha de poder triar el segon exemplar del mateix id")
	assert_eq(GameState.equipped_weapon_uid(), fresh_uid,
		"La ranura ràpida 2 ha d'equipar la barra nova")
	assert_false(WeaponDurability.is_broken(bar),
		"La ranura ràpida a la barra nova no ha de detectar-la com a trencada")
	assert_true(GameState.is_hotbar_assigned(1, bar, broken_uid),
		"L'altre exemplar del mateix id ha de conservar la seva ranura")


func test_removing_the_equipped_copy_retargets_the_slot() -> void:
	var bar := ItemDB.barra_ferro()
	GameState.inventory.force_add_item(bar, 1)
	var broken_uid := GameState.inventory.uid_at(0)
	GameState.inventory.set_durability_at(0, 0.0)
	GameState.inventory.force_add_item(bar, 1)
	var fresh_uid := GameState.inventory.uid_at(1)
	assert_true(GameState.equip(bar, fresh_uid))
	assert_true(GameState.inventory.remove_at(GameState.inventory.index_of_uid(fresh_uid), 1))
	assert_eq(GameState.equipped_weapon_uid(), broken_uid,
		"Si es treu l'exemplar equipat, la ranura ha de passar a l'altre del mateix id")
	assert_true(WeaponDurability.is_broken(bar),
		"L'exemplar restant és el trencat i ha de bloquejar l'atac")

@tool
extends McpTestSuite
## Tests del banc de fabricació: taules de receptes i millores, habilitats
## (Mecànica per a objectes i armes de Plom/Violència/Rovell; Electrònica per a
## electrònica i Voltage), consum atòmic de materials, variants d'arma
## modificades, equipament i col·locació del banc a la gasolinera.

const BENCH_RECIPE := &"banda_medicinal"
const MOD := &"mira_pistola"
const VOLTAGE_MOD := &"bobina_sobrecarrega"
const ELECTRONIC_RECIPE := &"bateria"


func suite_name() -> String:
	return "crafting"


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
		assert_true(def != null, "El material %s ha d'existir a ItemDB" % id)
		if def != null:
			GameState.inventory.force_add_item(def, int(materials[id]))


func _only_weapon() -> ItemDef:
	for stack in GameState.inventory.stacks():
		var def: ItemDef = stack.def
		if def.is_weapon():
			return def
	return null


func _weapon_by_id(id: StringName) -> ItemDef:
	for stack in GameState.inventory.stacks():
		var def: ItemDef = stack.def
		if def.is_weapon() and def.id == id:
			return def
	return null


func _weapon_index(id: StringName) -> int:
	var stacks := GameState.inventory.stacks()
	for i in range(stacks.size()):
		var def: ItemDef = stacks[i].get("def", null) as ItemDef
		if def != null and def.is_weapon() and def.id == id:
			return i
	return -1


# --- Taules de dades ---------------------------------------------------------

func test_recipe_table_is_consistent() -> void:
	for id in Crafting.recipe_ids():
		var rec := Crafting.recipe(id)
		assert_false(rec.is_empty(), "La recepta %s ha d'existir" % id)
		if rec.is_empty():
			continue
		var out := Crafting.recipe_output(id)
		assert_true(out != null, "La recepta %s ha de produir un objecte real" % id)
		if out == null:
			continue
		assert_gt(Crafting.recipe_output_count(id), 0,
			"La recepta %s ha de produir almenys una unitat" % id)
		assert_true(out.icon != null, "L'objecte fabricat %s ha de tenir icona" % out.id)
		var materials: Dictionary = rec.get("materials", {})
		assert_false(materials.is_empty(),
			"La recepta %s ha de declarar materials" % id)
		for material_id in materials.keys():
			assert_true(ItemDB.by_id(StringName(material_id)) != null,
				"El material %s de la recepta %s ha d'existir" % [material_id, id])
		var skill := StringName(rec.get("skill", &""))
		assert_true(skill in Attribute.SKILL_ATTRIBUTES,
			"La recepta %s ha de fer servir una habilitat" % id)
		assert_true(int(rec.get("skill_required", -1)) in Crafting.SKILL_TIERS,
			"La recepta %s ha de fer servir un tram de requisit (10/20/30/40/50)" % id)


func test_weapon_mod_table_is_consistent() -> void:
	var has_mechanical := false
	var has_electronic := false
	for id in Crafting.mod_ids():
		var m := Crafting.mod(id)
		assert_false(m.is_empty(), "La millora %s ha d'existir" % id)
		if m.is_empty():
			continue
		var weapon_ids: Array = m.get("weapon_ids", [])
		assert_false(weapon_ids.is_empty(),
			"La millora %s ha de dir a quines armes s'aplica" % id)
		for raw_id in weapon_ids:
			var weapon_id := StringName(raw_id)
			var weapon := ItemDB.by_id(weapon_id)
			assert_true(weapon != null and weapon.is_weapon(),
				"La millora %s només pot aplicar-se a una arma real" % id)
			if weapon == null:
				continue
			var expected := Crafting.skill_for_weapon(weapon_id)
			assert_eq(StringName(m.get("skill", &"")), expected,
				"La millora %s ha de fer servir l'habilitat del tipus de mal de %s" % [id, weapon_id])
			if expected == Attribute.ELECTRONICA:
				has_electronic = true
			else:
				has_mechanical = true
		assert_false(WeaponModCatalog.bonus_text(m).is_empty(),
			"La millora %s ha d'oferir algun avantatge" % id)
		assert_true(int(m.get("skill_required", -1)) in Crafting.SKILL_TIERS,
			"La millora %s ha de fer servir un tram de requisit (10/20/30/40/50)" % id)
		for material_id in m.get("materials", {}).keys():
			assert_true(ItemDB.by_id(StringName(material_id)) != null,
				"El material %s de la millora %s ha d'existir" % [material_id, id])
	assert_true(has_mechanical, "Hi ha d'haver millores mecàniques")
	assert_true(has_electronic, "Hi ha d'haver millores electròniques (Voltage)")


func test_mechanical_and_electronic_recipe_skills() -> void:
	assert_eq(StringName(Crafting.recipe(BENCH_RECIPE).get("skill", &"")),
		Attribute.MEDICINA, "Les benes són Medicina")
	assert_eq(StringName(Crafting.recipe(ELECTRONIC_RECIPE).get("skill", &"")),
		Attribute.ELECTRONICA, "Les bateries són objectes electrònics")


# --- Creació d'objectes ------------------------------------------------------

func test_craft_requires_skill_and_consumes_materials() -> void:
	var materials: Dictionary = Crafting.recipe(BENCH_RECIPE).get("materials", {})
	_give_materials(materials)

	GameState.stats.set_attribute(Attribute.MEDICINA, 0)
	var blocked := Crafting.check_recipe(BENCH_RECIPE)
	assert_false(bool(blocked.get("ok", false)), "Sense Medicina no es pot fabricar")
	assert_false(bool(blocked.get("skill_ok", false)), "El requisit de Medicina ha de fallar")
	assert_contains(String(blocked.get("reason", "")), "Medicina",
		"El motiu ha d'esmentar l'habilitat que falta")
	assert_false(Crafting.craft(BENCH_RECIPE), "La fabricació no ha de fer res si falta habilitat")
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 0,
		"No s'ha de crear res sense habilitat")

	GameState.stats.set_attribute(Attribute.MEDICINA, 10)
	var ready := Crafting.check_recipe(BENCH_RECIPE)
	assert_true(bool(ready.get("ok", false)), "Amb Medicina 10 i materials ja es pot fabricar")
	assert_true(Crafting.craft(BENCH_RECIPE), "La fabricació ha de funcionar")
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 1,
		"La banda medicinal ha d'entrar a l'inventari")
	for material_id in materials.keys():
		assert_eq(GameState.inventory.count_of(StringName(material_id)), 0,
			"El material %s s'ha de consumir" % material_id)


func test_craft_without_materials_is_atomic() -> void:
	GameState.stats.set_attribute(Attribute.MEDICINA, 10)
	GameState.inventory.force_add_item(ItemDB.by_id(&"drap_brut"), 1)
	var weight_before := GameState.inventory.total_weight()
	var blocked := Crafting.check_recipe(BENCH_RECIPE)
	assert_false(bool(blocked.get("ok", false)), "Amb materials incomplets no es pot fabricar")
	assert_false(Crafting.craft(BENCH_RECIPE), "La fabricació no ha de consumir res")
	assert_eq(GameState.inventory.count_of(&"drap_brut"), 1,
		"El drap que hi havia no s'ha de tocar")
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 0,
		"No s'ha de crear cap objecte")
	assert_true(absf(GameState.inventory.total_weight() - weight_before) < 0.0001,
		"El pes de l'inventari no ha de canviar")


func test_electronic_recipe_requires_electronics() -> void:
	var materials: Dictionary = Crafting.recipe(ELECTRONIC_RECIPE).get("materials", {})
	_give_materials(materials)
	GameState.stats.set_attribute(Attribute.MECANICA, 100)
	GameState.stats.set_attribute(Attribute.ELECTRONICA, 0)
	var blocked := Crafting.check_recipe(ELECTRONIC_RECIPE)
	assert_false(bool(blocked.get("ok", false)), "Una bateria necessita Electrònica")
	assert_contains(String(blocked.get("reason", "")), "Electrònica",
		"El motiu ha d'esmentar Electrònica")

	GameState.stats.set_attribute(Attribute.ELECTRONICA, 25)
	var ready := Crafting.check_recipe(ELECTRONIC_RECIPE)
	assert_true(bool(ready.get("ok", false)), "Amb Electrònica 25 es pot fer la bateria")
	assert_true(Crafting.craft(ELECTRONIC_RECIPE), "La bateria s'ha de poder fabricar")
	assert_eq(GameState.inventory.count_of(&"bateria"), 1,
		"La bateria ha d'entrar a l'inventari")


# --- Millores d'armes --------------------------------------------------------

func test_mod_increases_damage_and_creates_variant() -> void:
	GameState.stats.set_attribute(Attribute.MECANICA, 25)
	var base := ItemDB.pistola_plom()
	GameState.inventory.force_add_item(base, 1)
	_give_materials(Crafting.mod(MOD).get("materials", {}))
	var check := Crafting.check_mod(MOD)
	assert_true(bool(check.get("ok", false)), "La mira s'ha de poder aplicar")
	var preview: ItemDef = check.get("output_def", null) as ItemDef
	assert_true(preview != null, "La comprovació ha de generar una variant")
	if preview == null:
		return
	assert_gt(preview.base_damage, base.base_damage, "La variant ha de fer més mal")
	assert_eq(preview.base_item_id, &"pistola_plom", "La variant ha de recordar l'arma original")
	assert_true(preview.mods.has(MOD), "La variant ha de llistar la millora")
	assert_true(Crafting.apply_mod(MOD), "Aplicar la millora ha de funcionar")
	assert_false(GameState.inventory.has_item(&"pistola_plom"),
		"L'arma base s'ha de consumir")
	var modded := _only_weapon()
	assert_true(modded != null, "Hi ha d'haver la variant a l'inventari")
	if modded == null:
		return
	assert_eq(modded.id, preview.id, "La variant ha de ser la mateixa que la previsualitzada")
	assert_true(ItemDB.by_id(modded.id) != null, "ItemDB ha de resoldre l'id de la variant")
	assert_eq(Combat.damage_type(modded), Attribute.PLOM,
		"La variant conserva el tipus de mal")


func test_voltage_mod_requires_electronics() -> void:
	var materials: Dictionary = Crafting.mod(VOLTAGE_MOD).get("materials", {})
	GameState.inventory.force_add_item(ItemDB.arc_voltage(), 1)
	_give_materials(materials)
	GameState.stats.set_attribute(Attribute.MECANICA, 100)
	GameState.stats.set_attribute(Attribute.ELECTRONICA, 0)

	var blocked := Crafting.check_mod(VOLTAGE_MOD)
	assert_false(bool(blocked.get("ok", false)), "Modificar una arma de Voltage necessita Electrònica")
	assert_contains(String(blocked.get("reason", "")), "Electrònica",
		"El motiu ha d'esmentar Electrònica")
	assert_false(Crafting.apply_mod(VOLTAGE_MOD), "No s'ha d'aplicar sense Electrònica")
	assert_true(GameState.inventory.has_item(&"arc_voltage"),
		"L'arc s'ha de quedar a l'inventari")

	GameState.stats.set_attribute(Attribute.ELECTRONICA, 75)
	var ready := Crafting.check_mod(VOLTAGE_MOD)
	assert_true(bool(ready.get("ok", false)), "Amb Electrònica 75 la millora és possible")
	assert_true(Crafting.apply_mod(VOLTAGE_MOD), "La millora de Voltage s'ha d'aplicar")
	var modded := _only_weapon()
	assert_true(modded != null and modded.base_damage > ItemDB.arc_voltage().base_damage,
		"L'arc modificat ha de fer més mal")


func test_mods_stack_without_duplicates() -> void:
	GameState.stats.set_attribute(Attribute.MECANICA, 50)
	var base := ItemDB.pistola_plom()
	GameState.inventory.force_add_item(base, 1)
	_give_materials(Crafting.mod(MOD).get("materials", {}))
	assert_true(Crafting.apply_mod(MOD), "La primera millora s'ha d'aplicar")

	_give_materials(Crafting.mod(&"canon_allargat").get("materials", {}))
	var second := Crafting.check_mod(&"canon_allargat")
	assert_true(bool(second.get("ok", false)), "Una variant pot rebre una segona millora")
	assert_true(Crafting.apply_mod(&"canon_allargat"), "La segona millora s'ha d'aplicar")
	var modded := _only_weapon()
	assert_true(modded != null, "Hi ha d'haver la variant")
	if modded == null:
		return
	assert_eq(modded.mods.size(), 2, "La variant ha de tenir les dues millores")
	var expected := base.base_damage \
		+ float(Crafting.mod(MOD).get("damage_bonus", 0.0)) \
		+ float(Crafting.mod(&"canon_allargat").get("damage_bonus", 0.0))
	assert_true(absf(modded.base_damage - expected) < 0.0001,
		"Els bons de mal de les dues millores s'han de sumar")

	var duplicate := Crafting.check_mod(MOD)
	assert_false(bool(duplicate.get("ok", false)), "No es pot aplicar la mateixa millora dues vegades")
	assert_contains(String(duplicate.get("reason", "")), "ja està aplicada",
		"El motiu ha d'avisar que la millora ja hi és")
	assert_false(Crafting.apply_mod(MOD), "No s'ha de duplicar la millora")


func test_modified_weapon_keeps_equipment_and_combat() -> void:
	GameState.stats.set_attribute(Attribute.MECANICA, 25)
	GameState.stats.set_attribute(Attribute.PLOM, 20)
	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	_give_materials(Crafting.mod(MOD).get("materials", {}))
	assert_true(Crafting.apply_mod(MOD), "La millora s'ha d'aplicar")

	var modded := _only_weapon()
	assert_true(modded != null, "Hi ha d'haver la variant")
	if modded == null:
		return
	assert_true(GameState.equip(modded), "La variant s'ha de poder equipar")
	assert_eq(GameState.equipped_weapon().id, modded.id,
		"L'arma equipada ha de ser la variant")
	var modified_power := Combat.attack_power(GameState.equipped_weapon(), GameState.stats)
	var base_power := Combat.attack_power(ItemDB.pistola_plom(), GameState.stats)
	assert_gt(modified_power, base_power,
		"El combat ha de fer servir el mal de la variant")


func test_ammo_recipes_require_gunpowder() -> void:
	assert_true(ItemDB.by_id(&"polvora") != null,
		"La pólvora ha d'existir com a material")
	for id in [&"municio_plom", &"municio_escopeta"]:
		var materials: Dictionary = Crafting.recipe(id).get("materials", {})
		assert_true(materials.has(&"polvora"),
			"La recepta %s ha de requerir pólvora" % id)
		if materials.has(&"polvora"):
			assert_gt(int(materials[&"polvora"]), 0,
				"La recepta %s ha de consumir almenys una pólvora" % id)

	GameState.stats.set_attribute(Attribute.MECANICA, 10)
	var ammo_materials: Dictionary = Crafting.recipe(&"municio_plom").get("materials", {})
	_give_materials(ammo_materials)
	assert_true(Crafting.craft(&"municio_plom"), "La munició de Plom s'ha de poder fabricar")
	assert_eq(GameState.inventory.count_of(&"municio_plom"), 8,
		"La recepta ha de produir la munició")
	assert_eq(GameState.inventory.count_of(&"polvora"), 0,
		"La pólvora s'ha de consumir en fabricar munició")


# --- Flux per arma: triar, reanomenar i desmuntar ---------------------------

func test_mods_are_available_per_weapon() -> void:
	GameState.stats.set_attribute(Attribute.MECANICA, 50)
	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	GameState.inventory.force_add_item(ItemDB.escopeta_rovell(), 1)
	var pistol := _weapon_by_id(&"pistola_plom")
	var shotgun := _weapon_by_id(&"escopeta_rovell")
	assert_true(pistol != null and shotgun != null, "Hi han d'haver les dues armes")
	if pistol == null or shotgun == null:
		return
	var pistol_mods := Crafting.available_mods_for(pistol)
	assert_true(pistol_mods.has(&"mira_pistola"), "La pistola pot rebre una mira")
	assert_true(pistol_mods.has(&"canon_allargat"), "La pistola pot rebre un canó allargat")
	assert_false(pistol_mods.has(&"canon_retallat"),
		"El canó retallat és només per a l'escopeta")
	var shotgun_mods := Crafting.available_mods_for(shotgun)
	assert_true(shotgun_mods.has(&"canon_retallat"), "L'escopeta pot rebre el canó retallat")
	assert_false(shotgun_mods.has(&"mira_pistola"),
		"L'escopeta no pot rebre una mira de pistola")


func test_mod_at_rejects_incompatible_weapon() -> void:
	GameState.stats.set_attribute(Attribute.MECANICA, 50)
	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	var index := _weapon_index(&"pistola_plom")
	var check := Crafting.check_mod_at(index, &"canon_retallat")
	assert_false(bool(check.get("ok", false)),
		"No es pot aplicar el canó retallat a una pistola")
	assert_contains(String(check.get("reason", "")), "no es pot aplicar",
		"El motiu ha d'explicar que la millora no encaixa amb l'arma")


func test_rename_weapon_keeps_stats_mods_and_durability() -> void:
	GameState.stats.set_attribute(Attribute.MECANICA, 25)
	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	_give_materials(Crafting.mod(MOD).get("materials", {}))
	var index := _weapon_index(&"pistola_plom")
	assert_true(bool(Crafting.apply_mod_at(index, MOD).get("ok", false)),
		"La mira s'ha d'aplicar abans de reanomenar")
	var variant := _only_weapon()
	assert_true(variant != null, "Hi ha d'haver la variant")
	if variant == null:
		return
	var variant_index := _weapon_index(variant.id)
	GameState.inventory.set_durability_at(variant_index, 35.0)
	var result := Crafting.rename_at(variant_index, "La Vídua")
	assert_true(bool(result.get("ok", false)), "Reanomenar l'arma ha de funcionar")
	var renamed: ItemDef = result.get("def", null) as ItemDef
	assert_true(renamed != null, "Ha de retornar la definició reanomenada")
	if renamed == null:
		return
	assert_eq(renamed.display_name, "La Vídua", "El nom ha de canviar")
	assert_eq(renamed.base_damage, variant.base_damage,
		"Reanomenar no ha de canviar el mal")
	assert_eq(renamed.base_item_id, variant.base_item_id,
		"Reanomenar ha de conservar l'arma original")
	assert_eq(renamed.mods.size(), variant.mods.size(),
		"Reanomenar ha de conservar les millores")
	assert_eq(renamed.max_durability, variant.max_durability,
		"Reanomenar ha de conservar la durabilitat màxima")
	assert_eq(GameState.inventory.durability_of(renamed.id), 35.0,
		"Reanomenar no ha de regalar una reparació")
	assert_true(ItemDB.by_id(renamed.id) != null,
		"ItemDB ha de resoldre el nou id reanomenat")


func test_rename_base_weapon_keeps_base_id_and_mod_options() -> void:
	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	var index := _weapon_index(&"pistola_plom")
	var result := Crafting.rename_at(index, "La Vídua")
	assert_true(bool(result.get("ok", false)), "Una arma base s'ha de poder reanomenar")
	var renamed: ItemDef = result.get("def", null) as ItemDef
	assert_true(renamed != null, "Ha de retornar la definició")
	if renamed == null:
		return
	assert_eq(renamed.base_item_id, &"pistola_plom",
		"Una arma base reanomenada ha de conservar l'id original com a base")
	assert_eq(renamed.model_id(), &"pistola_plom",
		"El model 3D ha de continuar sent el de la pistola original")
	GameState.stats.set_attribute(Attribute.MECANICA, 25)
	assert_true(Crafting.available_mods_for(renamed).has(&"mira_pistola"),
		"Una pistola reanomenada ha de poder rebre les mateixes millores")


func test_renamed_weapon_keeps_its_name_when_modded() -> void:
	GameState.stats.set_attribute(Attribute.MECANICA, 25)
	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	var index := _weapon_index(&"pistola_plom")
	var renamed := Crafting.rename_at(index, "La Vídua")
	assert_true(bool(renamed.get("ok", false)), "L'arma s'ha de poder reanomenar")
	if not bool(renamed.get("ok", false)):
		return
	_give_materials(Crafting.mod(MOD).get("materials", {}))
	var result := Crafting.apply_mod_at(int(renamed.get("index", -1)), MOD)
	assert_true(bool(result.get("ok", false)), "L'arma reanomenada s'ha de poder modificar")
	var modded: ItemDef = result.get("def", null) as ItemDef
	assert_true(modded != null, "Ha de retornar la variant modificada")
	if modded == null:
		return
	assert_true(modded.display_name.begins_with("La Vídua"),
		"El nom propi s'ha de conservar en aplicar una millora")
	assert_true(modded.mods.has(MOD), "La variant ha de tenir la millora")


func test_dismantle_weapon_returns_materials_and_needs_skill() -> void:
	var pistol := ItemDB.pistola_plom()
	GameState.inventory.force_add_item(pistol, 1)
	var index := _weapon_index(pistol.id)
	var blocked := Crafting.check_dismantle_at(index)
	assert_false(bool(blocked.get("ok", false)),
		"Sense Mecànica bàsica no es pot desmuntar una arma")
	assert_contains(String(blocked.get("reason", "")), "Mecànica",
		"El motiu ha d'esmentar Mecànica")

	GameState.stats.set_attribute(Attribute.MECANICA, 10)
	var check := Crafting.check_dismantle_at(index)
	assert_true(bool(check.get("ok", false)), "Amb Mecànica 10 es pot desmuntar")
	var yields: Dictionary = check.get("yields", {})
	assert_false(yields.is_empty(), "Desmuntar ha de retornar materials")
	var result := Crafting.dismantle_at(index)
	assert_true(bool(result.get("ok", false)), "El desmuntatge ha de funcionar")
	assert_false(GameState.inventory.has_item(pistol.id),
		"L'arma desmuntada ha de desaparèixer")
	for id in yields.keys():
		assert_eq(GameState.inventory.count_of(StringName(id)), int(yields[id]),
			"El material %s ha d'entrar a l'inventari" % id)


func test_dismantling_modded_weapon_returns_extra_parts() -> void:
	GameState.stats.set_attribute(Attribute.MECANICA, 25)
	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	_give_materials(Crafting.mod(MOD).get("materials", {}))
	var index := _weapon_index(&"pistola_plom")
	assert_true(bool(Crafting.apply_mod_at(index, MOD).get("ok", false)),
		"La mira s'ha d'aplicar")
	var variant := _only_weapon()
	var base_yields := Crafting.dismantle_yields(ItemDB.pistola_plom())
	var mod_yields := Crafting.dismantle_yields(variant)
	assert_gt(int(mod_yields.get(&"cargols", 0)), int(base_yields.get(&"cargols", 0)),
		"Una arma amb mira ha de retornar cargols extra en desmuntar-se")


# --- Col·locació del banc ----------------------------------------------------

func test_bench_is_placed_in_the_old_gas_station() -> void:
	assert_true(ResourceLoader.exists("res://scripts/crafting_bench.gd"),
		"El banc de fabricació ha d'existir com a script propi")
	var world_script := load("res://scripts/raso_world.gd")
	assert_true(world_script != null and world_script.can_instantiate(),
		"El món de El Raso s'ha de poder carregar amb el banc")
	var f := FileAccess.open("res://scripts/raso_world.gd", FileAccess.READ)
	assert_true(f != null, "S'ha de poder llegir raso_world.gd")
	if f == null:
		return
	var text := f.get_as_text()
	f.close()
	assert_contains(text, "crafting_bench.gd", "El món de El Raso ha de carregar el banc")
	assert_contains(text, "CRAFTING_BENCH_SCRIPT", "El banc ha d'estar registrat com a peça reutilitzable")
	assert_contains(text, "BancFabricacio", "El node del banc ha de tenir nom")
	assert_contains(text, "Vector3(48.0, 0.0, 33.0)",
		"El banc ha de ser sota la marquesina de la vella gasolinera")


func test_bench_builds_its_visuals_without_errors() -> void:
	var script_text := FileAccess.get_file_as_string("res://scripts/crafting_bench.gd")
	assert_contains(script_text, "HeroExtraAssets", "El banc ha de carregar el model HERO de Blender")
	assert_contains(script_text, "\"crafting_bench\"", "El banc ha de fer servir l'asset crafting_bench")
	assert_true(HeroExtraAssets.MODELS.has(&"crafting_bench"),
		"El banc de fabricació HERO ha d'estar registrat a HeroExtraAssets")
	assert_true(ResourceLoader.exists(HeroExtraAssets.path_for("crafting_bench")),
		"Falta el GLB del banc de fabricació")
	var tree := Engine.get_main_loop() as SceneTree
	var bench := CraftingBench.new()
	tree.root.add_child(bench)
	track(bench)
	assert_gt(bench.get_child_count(), 5,
		"El banc ha de construir el model, la llum, el rètol, la col·lisió i la detecció")
	assert_true(bench.get_node_or_null("BancFabricacioModel") != null,
		"El banc ha d'instanciar el model HERO de Blender")
	var has_collision := false
	var has_area := false
	for child in bench.get_children():
		if child is CollisionShape3D:
			has_collision = true
		if child is Area3D:
			has_area = true
	assert_true(has_collision, "El banc ha de tenir col·lisió")
	assert_true(has_area, "El banc ha de detectar el jugador a prop")


func test_bench_sign_is_static_and_leaning_on_the_ground() -> void:
	var script_text := FileAccess.get_file_as_string("res://scripts/crafting_bench.gd")
	assert_false(script_text.contains("\"billboard\": true"),
		"El rètol del banc no pot demanar billboard al SignLibrary")
	assert_true(script_text.contains("BaseMaterial3D.BILLBOARD_DISABLED"),
		"La reserva del rètol ha de quedar fixa i no encarada al jugador")
	var tree := Engine.get_main_loop() as SceneTree
	var bench := CraftingBench.new()
	tree.root.add_child(bench)
	track(bench)
	var sign_root := bench.get_node_or_null("RetolTaller") as Node3D
	assert_true(sign_root != null, "El rètol ha de tenir un node arrel estàtic 'RetolTaller'")
	if sign_root == null:
		return
	assert_true(sign_root.rotation.x < -0.15 and sign_root.rotation.x > -0.4,
		"El rètol s'ha d'inclinar suaument cap al banc (rot.x=%.3f)" % sign_root.rotation.x)
	var face := sign_root.get_node_or_null("CaraRetolTaller") as MeshInstance3D
	assert_true(face != null and face.mesh is QuadMesh,
		"La cara del rètol ha de ser un QuadMesh estàtic")
	if face != null:
		var mat := face.material_override as StandardMaterial3D
		assert_true(mat != null, "La cara ha de portar el material de SignLibrary")
		if mat != null:
			assert_eq(mat.billboard_mode, BaseMaterial3D.BILLBOARD_DISABLED,
				"El material del rètol no pot ser billboard")
	var plate := sign_root.get_node_or_null("PlacaRetolTaller") as MeshInstance3D
	assert_true(plate != null and plate.mesh is BoxMesh,
		"El rètol ha de tenir una placa física amb gruix")
	if plate != null:
		var box := plate.global_transform * plate.get_aabb()
		assert_true(box.position.y >= -0.002 and box.position.y <= 0.02,
			"La vora inferior del rètol ha de reposar a terra (y=%.3f)" % box.position.y)
		assert_true(box.end.y > 0.35 and box.end.y < 0.65,
			"El rètol repenjat ha de quedar a l'alçada baixa del banc (top=%.3f)" % box.end.y)
		assert_true(box.position.z >= CraftingBench.SIGN_REST_Z - 0.002
				and box.position.z <= CraftingBench.SIGN_REST_Z + 0.005,
			"La vora superior ha de tocar la cara frontal del banc (z=%.3f)" % box.position.z)


## El cuir ha de servir per al que diu la seva descripció.
func test_leather_makes_protective_clothing() -> void:
	GameState.stats.set_attribute(Attribute.SUPERVIVENCIA, 20)
	for id in [&"pantalons_militars", &"jaqueta_militar"]:
		var materials: Dictionary = Crafting.recipe(id)["materials"]
		assert_true(materials.has(&"cuir"), "%s ha de demanar cuir" % id)
		_give_materials(materials)
		assert_true(Crafting.craft(id), "S'ha de poder cosir %s" % id)
		assert_true(GameState.is_equipable(ItemDB.by_id(id)))
		assert_true(GameState.has_item(id))
	assert_eq(GameState.inventory.count_of(&"cuir"), 0)

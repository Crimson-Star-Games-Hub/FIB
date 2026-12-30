@tool
extends McpTestSuite
## Els atributs han de servir fora dels diàlegs: panys, sigil, bateries i carn.

func suite_name() -> String:
	return "attribute_uses"


func setup() -> void:
	GameState.start_new_character("Prova", GameState.GENDER_MALE)
	for id in Attribute.ALL:
		GameState.stats.set_attribute(id, 0)


func teardown() -> void:
	GameState.start_new_character("Prova", GameState.GENDER_MALE)


func _locked_box(kit: StringName, asset: String, id: StringName = &"prova_pany") -> LootContainer:
	var profile := LootPropCatalog.profile_for(kit, asset)
	var loot := LootContainer.new()
	loot.hide_visual = true
	loot.persistent_id = id
	loot.empty_chance = float(profile["empty"])
	loot.loot_table = LootPropCatalog.pool_for(String(profile["pool"]))
	loot.lock = SkillLock.new(profile["lock"]["skills"], int(profile["lock"]["min"]))
	Engine.get_main_loop().root.add_child(loot)
	track(loot)
	return loot


func test_a_safe_needs_skill_and_stays_open() -> void:
	var safe := _locked_box(&"ajuntament", "safe")
	safe.interact()
	assert_true(safe.is_locked())
	assert_false(safe.is_opened(), "Sense habilitat no s'obre")
	assert_contains(safe._prompt_text(), "TANCAT")
	GameState.stats.set_attribute(Attribute.ASTUCIA, 20)
	var xp := GameState.stats.xp
	safe.interact()
	assert_true(safe.is_opened())
	assert_false(safe.is_empty(), "Un pany sempre amaga alguna cosa")
	assert_gt(GameState.stats.xp, xp, "Obrir-lo ensenya")
	GameState.stats.set_attribute(Attribute.ASTUCIA, 0)
	var again := _locked_box(&"ajuntament", "safe")
	assert_false(again.is_locked(), "En tornar-hi continua obert")


func test_locked_boxes_do_not_open_with_the_neighbour() -> void:
	var safe := _locked_box(&"ajuntament", "safe")
	var box := LootContainer.new()
	box.hide_visual = true
	box.persistent_id = &"prova_veina"
	Engine.get_main_loop().root.add_child(box)
	track(box)
	assert_false(safe in box.collect_nearby_loot_sources())


func test_every_locked_profile_is_within_reach() -> void:
	var skills := {}
	for kit in [&"hospital", &"ajuntament", &"bunker", &"clavegueram"]:
		for asset in LootPropCatalog.profile_assets(kit):
			var profile := LootPropCatalog.profile_for(kit, String(asset))
			if not profile.has("lock"):
				continue
			assert_true(int(profile["lock"]["min"]) <= 20, "%s massa difícil" % asset)
			for id in LootPropCatalog.pool_for(String(profile["pool"])):
				assert_true(ItemDB.by_id(id) != null, "Existeix %s" % id)
			for skill in profile["lock"]["skills"]:
				skills[skill] = true
	for skill in [Attribute.ELECTRONICA, Attribute.ASTUCIA, Attribute.MECANICA]:
		assert_true(skills.has(skill), "Cal algun pany de %s" % skill)


func test_cunning_hides_you_when_crouched() -> void:
	var before := Perception.crouch_sight_factor(GameState)
	assert_eq(before, 1.0)
	GameState.stats.set_attribute(Attribute.ASTUCIA, 20)
	assert_true(is_equal_approx(Perception.crouch_sight_factor(GameState), 0.9))
	GameState.stats.set_attribute(Attribute.ASTUCIA, 100)
	assert_eq(Perception.crouch_sight_factor(GameState), Perception.ASTUCIA_SIGHT_MIN)


func test_voltage_saves_charge() -> void:
	assert_eq(Combat.free_shot_chance(ItemDB.arc_voltage(), 0), 0.0)
	assert_eq(Combat.free_shot_chance(ItemDB.arc_voltage(), 30), 0.3)
	assert_eq(Combat.free_shot_chance(ItemDB.arc_voltage(), 100), Combat.FREE_SHOT_MAX)
	assert_eq(Combat.free_shot_chance(ItemDB.pistola_plom(), 100), 0.0, "Només els arcs")


func test_survival_butchers_dogs() -> void:
	var dog := MutantDog.new()
	Engine.get_main_loop().root.add_child(dog)
	track(dog)
	assert_eq(dog.corpse_sure_loot(), [])
	GameState.stats.set_attribute(Attribute.SUPERVIVENCIA, MutantDog.BUTCHER_GOOD)
	assert_eq(int(dog.corpse_sure_loot()[0]["count"]), 2)

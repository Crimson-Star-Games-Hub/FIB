@tool
extends McpTestSuite
## Armes basades en armes reals (`WeaponCatalog`): estadístiques, peces que les
## acompanyen (model, icona, sons), modificacions i foc automàtic.

const PlayerScript := preload("res://scripts/player.gd")

const AUTOMATIC: Array[StringName] = [&"uzi", &"mp5", &"ak47", &"m4a1", &"cetme_c"]
const MIN_MODS := 2


func suite_name() -> String:
	return "weapon_catalog"


func setup() -> void:
	GameState.inventory.clear(true)
	GameState.reset_magazines()
	GameState.unequip(GameState.SLOT_WEAPON)
	ItemDB.clear_dynamic_defs()


func suite_teardown() -> void:
	setup()


func test_catalog_has_fifteen_complete_weapons() -> void:
	assert_eq(WeaponCatalog.ids().size(), 15, "El catàleg ha de tenir 15 armes")
	var icons := {}
	for id in WeaponCatalog.ids():
		var def := ItemDB.by_id(id)
		assert_true(def != null and def.is_weapon(), "'%s' ha de ser una arma" % id)
		if def == null:
			continue
		assert_eq(def.id, id, "L'id de '%s' ha de coincidir" % id)
		assert_gt(def.base_damage, 0.0, "'%s' ha de fer mal" % id)
		assert_gt(def.fire_rate, 0.0, "'%s' ha de tenir cadència pròpia" % id)
		assert_gt(def.weight, 0.0, "'%s' ha de pesar" % id)
		assert_gt(def.base_value, 0, "'%s' ha de tenir preu" % id)
		assert_gt(def.max_durability, 0.0, "'%s' s'ha de desgastar" % id)
		assert_gt(def.crit_chance, 0.0, "'%s' ha de poder fer crítics" % id)
		assert_false(def.description.is_empty(), "'%s' ha de tenir descripció" % id)
		assert_true(Attribute.is_damage_type(def.damage_type), "Tipus de mal de '%s'" % id)
		assert_true(HeroWeaponLibrary.has_model(id), "'%s' ha de tenir model propi" % id)
		assert_true(def.icon != null, "'%s' ha de tenir icona" % id)
		if def.icon != null:
			assert_false(icons.has(def.icon.resource_path), "La icona de '%s' es repeteix" % id)
			icons[def.icon.resource_path] = id
		if def.has_magazine():
			assert_gt(def.reload_time, 0.5, "'%s' ha de tardar a recarregar" % id)


## Mantenir l'ordre de magnitud: cap arma nova no pot deixar ridícules les altres
## ni ser pitjor que els punys.
func test_damage_per_second_stays_in_range() -> void:
	for def in WeaponCatalog.all():
		var dps := def.base_damage * def.fire_rate
		assert_true(dps >= 20.0 and dps <= 90.0, "Mal per segon de '%s' fora de rang: %.1f" % [def.id, dps])


func test_reload_sound_fits_in_the_reload_time() -> void:
	for def in WeaponCatalog.all():
		var stream := WeaponSoundLibrary.reload_stream(def)
		if stream != null:
			assert_true(stream.get_length() <= def.reload_time + 0.05,
				"La recàrrega de '%s' es tallaria (%.2f s)" % [def.id, stream.get_length()])


func test_only_the_expected_weapons_are_automatic() -> void:
	for def in ItemDB.all():
		if def.is_weapon():
			assert_eq(def.automatic, AUTOMATIC.has(def.id), "Foc automàtic de '%s'" % def.id)


func test_automatic_weapons_keep_firing_until_empty() -> void:
	var ak := ItemDB.by_id(&"ak47")
	GameState.fill_magazine(ak)
	assert_true(PlayerScript.keeps_firing(ak), "L'AK ha de continuar disparant")
	for i in range(ak.magazine_size):
		assert_true(GameState.consume_round(ak), "Queden bales al carregador")
	assert_false(PlayerScript.keeps_firing(ak), "Amb el carregador buit s'ha d'aturar")
	var mauser := ItemDB.by_id(&"mauser_m43")
	GameState.fill_magazine(mauser)
	assert_false(PlayerScript.keeps_firing(mauser), "El Mauser dispara un tret per pulsació")
	assert_false(PlayerScript.keeps_firing(null), "Els punys no són automàtics")


func test_every_weapon_has_mods_and_yields() -> void:
	for id in WeaponCatalog.ids():
		var mods := Crafting.available_mods_for(ItemDB.by_id(id))
		assert_true(mods.size() >= MIN_MODS, "'%s' ha de tenir almenys %d modificacions" % [id, MIN_MODS])
		assert_true(WeaponModCatalog.DISMANTLE_YIELDS.has(id), "'%s' s'ha de poder desmuntar" % id)
		for material_id in WeaponModCatalog.DISMANTLE_YIELDS.get(id, {}):
			assert_true(ItemDB.by_id(material_id) != null, "Material desconegut: %s" % material_id)
	for id in WeaponModCatalog.MODS:
		assert_true(WeaponModCatalog.ORDER.has(id), "La modificació %s ha de sortir al banc" % id)


func test_handling_mods_change_magazine_rate_and_reload() -> void:
	var ak := ItemDB.by_id(&"ak47")
	var big := Crafting.make_modified_def(ak, [&"carregador_ampliat", &"culata_lleugera"])
	assert_true(big != null, "L'AK ha d'acceptar les dues modificacions")
	if big == null:
		return
	assert_eq(big.magazine_size, 45, "Carregador un 50 % més gran")
	assert_true(is_equal_approx(big.reload_time, ak.reload_time * 0.8), "Recàrrega un 20 % més ràpida")
	assert_true(big.weight < ak.weight, "La culata buidada pesa menys")
	assert_true(big.automatic, "La variant ha de continuar sent automàtica")
	assert_true(big.clone_with_id(&"copia_ak").automatic, "La còpia també")
	assert_eq(big.model_id(), &"ak47", "La variant conserva el model")
	var python := ItemDB.by_id(&"colt_python")
	var fast := Crafting.make_modified_def(python, [&"gallet_sensible"])
	assert_true(fast != null and is_equal_approx(fast.fire_rate, python.fire_rate * 1.2),
		"El gallet sensible apuja la cadència")
	assert_eq(ItemDB.by_id(&"ak47").magazine_size, 30, "L'arma original no canvia")


func test_mods_reject_other_weapons() -> void:
	assert_eq(Crafting.make_modified_def(ItemDB.by_id(&"katana"), [&"silenciador"]), null,
		"Una katana no pot portar silenciador")


## Cada arma de foc té la seva dispersió i el seu soroll: si no, la Mauser tiraria
## com la pistola de Plom.
func test_ranged_weapons_have_shot_profile_and_noise() -> void:
	for def in WeaponCatalog.all():
		if Combat.is_melee(def):
			continue
		assert_true(ShotModel.PROFILES.has(def.id), "'%s' no té perfil de tret" % def.id)
		assert_true(NoiseEvents.WEAPON_RADIUS.has(def.id), "'%s' no té radi de soroll" % def.id)
		if def.has_magazine():
			assert_true(Combat.ammo_id(def) != &"", "'%s' no sap quina munició gasta" % def.id)


func test_silencer_and_sights_change_the_shot() -> void:
	var plain := ItemDB.by_id(&"mp5")
	var quiet := ItemDB.by_id(&"mp5")
	quiet.mods = [&"silenciador", &"mira_punt_vermell"] as Array[StringName]
	assert_true(NoiseEvents.radius_for(quiet) < NoiseEvents.radius_for(plain) * 0.5, "El silenciador apaga el tret")
	assert_true(ShotModel.spread(quiet, 0.0, true, false) < ShotModel.spread(plain, 0.0, true, false),
		"El punt vermell redueix la dispersió")

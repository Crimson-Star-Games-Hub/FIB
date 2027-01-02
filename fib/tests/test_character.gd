@tool
extends McpTestSuite
## Tests del sistema d'atributs, salut, experiència i nivell.


func suite_name() -> String:
	return "character"


# --- Atributs ----------------------------------------------------------------

func test_all_attributes_exist_and_default_zero() -> void:
	var stats: CharacterStats = CharacterStats.new()
	assert_eq(Attribute.ALL.size(), 11, "Hi ha d'haver 11 atributs")
	for attr in Attribute.ALL:
		assert_eq(stats.get_attribute(attr), 0, "Per defecte %s ha de ser 0" % Attribute.display_name(attr))


func test_damage_types_match_combat_attributes() -> void:
	assert_eq(Attribute.DAMAGE_TYPES.size(), 4, "Hi ha d'haver 4 tipus de mal")
	for t in Attribute.DAMAGE_TYPES:
		assert_true(Attribute.is_damage_type(t), "%s ha de ser tipus de mal" % t)
		assert_true(t in Attribute.ALL, "%s ha de ser un atribut" % t)
	for attr in [Attribute.ELECTRONICA, Attribute.AUTORITAT, Attribute.ASTUCIA]:
		assert_false(Attribute.is_damage_type(attr), "%s no és tipus de mal" % attr)


func test_attributes_have_display_names_and_descriptions() -> void:
	for attr in Attribute.ALL:
		assert_true(Attribute.display_name(attr) != "", "Falta nom de %s" % attr)
		assert_true(Attribute.description(attr) != "", "Falta descripció de %s" % attr)
	for attr in Attribute.COMBAT_ATTRIBUTES:
		assert_false("resisteix" in Attribute.description(attr).to_lower(),
			"La descripció de combat %s no ha de prometre resistència innata" % attr)


func test_attribute_capped_at_100() -> void:
	var stats: CharacterStats = CharacterStats.new()
	stats.set_attribute(Attribute.PLOM, 250)
	assert_eq(stats.get_attribute(Attribute.PLOM), Attribute.MAX_VALUE, "L'atribut no pot superar 100")


func test_attribute_never_negative() -> void:
	var stats: CharacterStats = CharacterStats.new()
	stats.set_attribute(Attribute.PLOM, -20)
	assert_eq(stats.get_attribute(Attribute.PLOM), Attribute.MIN_VALUE, "L'atribut no pot ser negatiu")


func test_allocate_points_respects_cap_and_available() -> void:
	var stats: CharacterStats = CharacterStats.new()
	stats.set_attribute(Attribute.PLOM, 98)
	stats.unspent_points = 5
	var assigned := stats.allocate_points(Attribute.PLOM, 5)
	assert_eq(assigned, 2, "Només hi ha 2 punts d'espai fins al cap")
	assert_eq(stats.get_attribute(Attribute.PLOM), 100, "Plom ha d'arribar a 100 com a màxim")
	assert_eq(stats.unspent_points, 3, "S'han d'haver consumit 2 punts")


func test_allocate_points_respects_available() -> void:
	var stats: CharacterStats = CharacterStats.new()
	stats.unspent_points = 2
	var assigned := stats.allocate_points(Attribute.ELECTRONICA, 5)
	assert_eq(assigned, 2, "Només hi ha 2 punts disponibles")
	assert_eq(stats.get_attribute(Attribute.ELECTRONICA), 2)
	assert_eq(stats.unspent_points, 0, "No poden quedar punts negatius")


func test_allocate_without_points_fails() -> void:
	var stats: CharacterStats = CharacterStats.new()
	stats.unspent_points = 0
	assert_false(stats.allocate_point(Attribute.MEDICINA), "No es pot assignar sense punts")
	assert_eq(stats.get_attribute(Attribute.MEDICINA), 0)


# --- Corba d'experiència i nivell -------------------------------------------

func test_xp_curve_increases_each_level() -> void:
	var stats: CharacterStats = CharacterStats.new()
	stats.level = 1
	var xp1 := stats.xp_to_next_level()
	stats.level = 2
	var xp2 := stats.xp_to_next_level()
	stats.level = 10
	var xp10 := stats.xp_to_next_level()
	assert_gt(xp2, xp1, "El 2n nivell ha de costar més que l'1r")
	assert_gt(xp10, xp2, "El 10è nivell ha de costar més que el 2n")


func test_gain_xp_triggers_level_up() -> void:
	var stats: CharacterStats = CharacterStats.new()
	stats.level = 1
	var needed := stats.xp_to_next_level()
	var leveled := stats.gain_xp(needed)
	assert_eq(leveled, 1, "Ha de pujar exactament 1 nivell")
	assert_eq(stats.level, 2)
	assert_eq(stats.xp, 0, "L'XP sobrant es conserva per al següent nivell")
	assert_eq(stats.unspent_points, CharacterStats.POINTS_PER_LEVEL, "Rep 5 punts (Astúcia 0)")


func test_level_up_grants_base_plus_astucia_bonus() -> void:
	var stats: CharacterStats = CharacterStats.new()
	stats.set_attribute(Attribute.ASTUCIA, 30)  # bonus = floor(30/10) = 3
	stats.level = 1
	stats.gain_xp(stats.xp_to_next_level())
	assert_eq(stats.unspent_points, CharacterStats.POINTS_PER_LEVEL + 3, "5 + 3 d'Astúcia = 8")


func test_astucia_xp_multiplier() -> void:
	var stats: CharacterStats = CharacterStats.new()
	assert_eq(stats.xp_multiplier(), 1.0, "Sense Astúcia, multiplicador 1.0")
	stats.set_attribute(Attribute.ASTUCIA, 100)
	assert_eq(stats.xp_multiplier(), 2.0, "Amb Astúcia 100, multiplicador 2.0")


func test_multiple_level_ups_in_one_gain() -> void:
	var stats: CharacterStats = CharacterStats.new()
	stats.level = 1
	# XP molt gran: ha de pujar diversos nivells de cop.
	var start_level := stats.level
	var leveled := stats.gain_xp(100000)
	assert_gt(leveled, 1, "Ha de pujar més d'un nivell")
	assert_eq(stats.level, start_level + leveled)


# --- Salut, resistències i curació ------------------------------------------

func test_survival_increases_max_hp() -> void:
	var stats: CharacterStats = CharacterStats.new()
	var health: Health = Health.new(stats)
	assert_eq(health.max_hp(), Health.BASE_MAX_HP, "Supervivència 0 → PV base")
	stats.set_attribute(Attribute.SUPERVIVENCIA, 40)
	assert_eq(health.max_hp(), Health.BASE_MAX_HP + 40.0, "Supervivència afegeix PV màxims")


func test_combat_attributes_give_no_innate_resistance() -> void:
	var stats: CharacterStats = CharacterStats.new()
	var health: Health = Health.new(stats)
	for attr in Attribute.COMBAT_ATTRIBUTES:
		stats.set_attribute(attr, Attribute.MAX_VALUE)
		assert_eq(health.resistance(attr), 0.0,
			"%s al màxim no ha de donar cap resistència innata" % attr)
	var applied := health.take_damage(Attribute.PLOM, 100.0)
	assert_eq(applied, 100.0, "Amb els atributs al màxim, el mal de Plom arriba sencer")


func test_explicit_resistance_is_diminishing_and_never_total() -> void:
	var health: Health = Health.new(CharacterStats.new())
	assert_eq(health.resistance(Attribute.PLOM), 0.0, "Sense resistència explícita, 0%")
	health.set_resistances({Attribute.PLOM: 50})
	assert_eq(health.resistance(Attribute.PLOM), 0.5, "Resistència 50 → 50% de reducció")
	health.set_resistances({Attribute.PLOM: 10000})
	assert_true(health.resistance(Attribute.PLOM) < 1.0, "Mai pot arribar a 100% de reducció")


func test_take_damage_applies_explicit_resistance() -> void:
	var health: Health = Health.new(CharacterStats.new())
	health.set_resistances({Attribute.PLOM: 50})  # 50% de reducció
	var applied := health.take_damage(Attribute.PLOM, 100.0)
	assert_eq(applied, 50.0, "100 de mal base amb 50% de resistència → 50")
	assert_eq(health.current_hp(), Health.BASE_MAX_HP - 50.0)


func test_different_damage_types_are_independent() -> void:
	var health: Health = Health.new(CharacterStats.new())
	health.set_resistances({Attribute.PLOM: 100})
	# Violència sense resistència explícita → mal complet.
	var applied := health.take_damage(Attribute.VIOLENCIA, 80.0)
	assert_eq(applied, 80.0, "La resistència a Plom no afecta el mal de Violència")


func test_medicine_increases_healing() -> void:
	var stats: CharacterStats = CharacterStats.new()
	var health: Health = Health.new(stats)
	health.take_damage(Attribute.VIOLENCIA, 50.0)  # baixa a 50 PV
	stats.set_attribute(Attribute.MEDICINA, 100)   # curació ×2
	var restored := health.heal(25.0)
	assert_eq(restored, 50.0, "25 base ×2 de Medicina = 50 curats")
	assert_eq(health.current_hp(), Health.BASE_MAX_HP)


func test_heal_does_not_exceed_max() -> void:
	var stats: CharacterStats = CharacterStats.new()
	var health: Health = Health.new(stats)
	health.take_damage(Attribute.VIOLENCIA, 10.0)
	var restored := health.heal(9999.0)
	assert_eq(health.current_hp(), health.max_hp(), "La salut no pot superar el màxim")
	assert_eq(restored, 10.0, "Només cura fins al màxim")


func test_death_at_zero_hp() -> void:
	var stats: CharacterStats = CharacterStats.new()
	var health: Health = Health.new(stats)
	var died_flag := [false]
	health.died.connect(func() -> void: died_flag[0] = true)
	health.take_damage(Attribute.ROVELL, 500.0)
	assert_true(health.is_dead(), "Ha de morir a 0 PV")
	assert_true(died_flag[0], "El senyal died s'ha d'emetre")
	# Un mort no rep mal ni es cura.
	assert_eq(health.take_damage(Attribute.PLOM, 50.0), 0.0, "Un mort no rep mal")
	assert_eq(health.heal(50.0), 0.0, "Un mort no es cura")


func test_revive_restores_hp() -> void:
	var stats: CharacterStats = CharacterStats.new()
	var health: Health = Health.new(stats)
	health.take_damage(Attribute.VOLTAGE, 500.0)
	assert_true(health.is_dead())
	health.revive()
	assert_false(health.is_dead())
	assert_eq(health.current_hp(), health.max_hp())

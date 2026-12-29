@tool
extends McpTestSuite
## Tests del dany crític de les armes: cada arma té una probabilitat baixa i un
## multiplicador propi, el combat l'aplica, es mostra a l'inventari i les
## variants del banc de fabricació en conserven (o en milloren) els valors.

const WEAPON_IDS: Array[StringName] = [
	&"pistola_plom",
	&"escopeta_rovell",
	&"bat_violencia",
	&"barra_ferro",
	&"arc_voltage",
	&"pistola_casolana",
	&"quitapenas",
]


func suite_name() -> String:
	return "critical"


func setup() -> void:
	GameState.inventory.clear(true)
	for attr in Attribute.ALL:
		GameState.stats.set_attribute(attr, 0)
	GameState.unequip(GameState.SLOT_WEAPON)
	GameState.unequip(GameState.SLOT_ARMOR)
	ItemDB.clear_dynamic_defs()


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


# --- Dades de les armes ------------------------------------------------------

func test_every_weapon_has_a_low_crit_chance_and_a_multiplier() -> void:
	for id in WEAPON_IDS:
		var def := ItemDB.by_id(id)
		assert_true(def != null, "Ha d'existir l'arma %s" % id)
		if def == null:
			continue
		assert_true(def.is_weapon(), "%s és una arma" % id)
		assert_true(def.crit_chance > 0.0, "%s ha de tenir probabilitat de crític" % id)
		assert_true(def.crit_chance <= 0.15, "%s ha de tenir un crític poc freqüent" % id)
		assert_true(def.crit_multiplier > 1.0, "%s ha de multiplicar el mal" % id)
		assert_eq(
			def.crit_percent(), roundi(def.crit_chance * 100.0),
			"El percentatge mostrat ha de coincidir amb la probabilitat de %s" % id
		)


func test_crit_profiles_differ_between_weapons() -> void:
	var pistol := ItemDB.pistola_plom()
	var homemade := ItemDB.pistola_casolana()
	var shotgun := ItemDB.escopeta_rovell()
	assert_eq(pistol.crit_percent(), 8, "La pistola de plom té un 8% de crític")
	assert_eq(pistol.crit_multiplier, 2.0, "La pistola de plom multiplica per 2,0")
	assert_eq(homemade.crit_percent(), 4, "La pistola cassolana té un 4% de crític")
	assert_eq(homemade.crit_multiplier, 3.0, "La pistola cassolana multiplica per 3,0")
	assert_true(
		homemade.crit_chance < pistol.crit_chance,
		"La pistola cassolana encerta menys crítics que la pistola de plom"
	)
	assert_true(
		homemade.crit_multiplier > pistol.crit_multiplier,
		"Però quan encerta, la cassolana fa més mal"
	)
	assert_true(
		shotgun.crit_multiplier >= 2.5,
		"L'escopeta ha de tenir un multiplicador alt per compensar el ritme lent"
	)


func test_non_weapons_do_not_have_crit() -> void:
	for item in ItemDB.all():
		if item.is_weapon():
			continue
		assert_eq(item.crit_chance, 0.0, "%s no ha de fer crítics" % item.id)
		assert_eq(item.crit_multiplier, 1.0, "%s no ha de multiplicar mal" % item.id)


func test_item_def_clamps_crit_values() -> void:
	var def := ItemDef.create(
		&"arma_de_prova", "Arma de prova", ItemDef.Category.WEAPON,
		1.0, 1, 1, Attribute.PLOM, 1.0, 0.0, "", null, 10.0, false,
		2.0, 0.5
	)
	assert_eq(def.crit_chance, 1.0, "La probabilitat es limita a l'interval 0..1")
	assert_eq(def.crit_multiplier, 1.0, "El multiplicador no pot baixar d'1")


# --- Càlcul i tirada ---------------------------------------------------------

func test_unarmed_attacks_have_their_own_crit_profile() -> void:
	assert_eq(Combat.crit_chance(null), Combat.UNARMED_CRIT_CHANCE)
	assert_eq(Combat.crit_multiplier(null), Combat.UNARMED_CRIT_MULTIPLIER)
	assert_true(Combat.UNARMED_CRIT_CHANCE > 0.0, "Els punys també poden fer crítics")
	assert_true(Combat.UNARMED_CRIT_MULTIPLIER > 1.0, "El crític del puny ha de fer més mal")


func test_critical_roll_uses_the_weapon_chance() -> void:
	var def := ItemDB.pistola_plom()
	assert_true(Combat.is_critical(def, 0.0), "Una tirada de 0 sempre és crítica")
	assert_true(
		Combat.is_critical(def, def.crit_chance - 0.001),
		"Una tirada per sota de la probabilitat és crítica"
	)
	assert_false(
		Combat.is_critical(def, def.crit_chance),
		"La tirada igual a la probabilitat ja no és crítica"
	)
	assert_false(Combat.is_critical(def, 0.999), "Una tirada alta no és crítica")


func test_critical_attack_power_applies_the_multiplier() -> void:
	var def := ItemDB.bat_violencia()
	var normal := Combat.attack_power(def, GameState.stats)
	var critical := Combat.attack_power(def, GameState.stats, 1.0, true)
	assert_true(
		absf(critical - normal * def.crit_multiplier) < 0.0001,
		"El crític multiplica el mal final de l'arma"
	)
	# L'escalat per atribut es continua aplicant abans del multiplicador.
	GameState.stats.set_attribute(Attribute.VIOLENCIA, 50)
	var with_attr := Combat.attack_power(def, GameState.stats, 1.0, true)
	var expected := def.base_damage * 1.5 * def.crit_multiplier
	assert_true(
		absf(with_attr - expected) < 0.0001,
		"El crític conserva l'escalat per l'atribut de combat"
	)


# --- Fabricació i interfície -------------------------------------------------

func test_modified_weapons_keep_or_improve_their_crit() -> void:
	var base := ItemDB.pistola_plom()
	var sighted := Crafting.make_modified_def(base, [&"mira_pistola"])
	assert_true(sighted != null, "La millora ha de generar una variant")
	if sighted != null:
		assert_true(
			sighted.crit_chance > base.crit_chance,
			"La mira augmenta la probabilitat de crític"
		)
		assert_true(
			absf(sighted.crit_multiplier - base.crit_multiplier) < 0.0001,
			"La mira no canvia el multiplicador"
		)
	var long_barrel := Crafting.make_modified_def(base, [&"canon_allargat"])
	assert_true(long_barrel != null, "El canó allargat ha de generar una variant")
	if long_barrel != null:
		assert_true(
			long_barrel.crit_multiplier > base.crit_multiplier,
			"El canó allargat augmenta el multiplicador de crític"
		)
		var copy := Crafting._copy_def(long_barrel)
		assert_true(
			absf(copy.crit_chance - long_barrel.crit_chance) < 0.0001,
			"Les còpies (reanomenar) conserven la probabilitat de crític"
		)
		assert_true(
			absf(copy.crit_multiplier - long_barrel.crit_multiplier) < 0.0001,
			"Les còpies (reanomenar) conserven el multiplicador de crític"
		)


func test_inventory_screen_shows_critical_damage() -> void:
	var text := _read_text("res://scripts/inventory_screen.gd")
	assert_contains(text, "Crític:", "L'inventari ha de mostrar la probabilitat de crític")
	assert_contains(text, "crit_percent()", "L'inventari llegeix la probabilitat de l'arma")
	assert_contains(text, "crit_multiplier", "L'inventari mostra el multiplicador de crític")


func test_combat_rolls_criticals_and_hud_reports_them() -> void:
	var player_text := _read_text("res://scripts/player_attack.gd")
	assert_contains(
		player_text, "Combat.is_critical", "El jugador ha de tirar el crític en atacar"
	)
	var projectile_text := _read_text("res://scripts/quitapenas_projectile.gd")
	assert_contains(
		projectile_text, "Combat.is_critical", "La Quitapenas també ha de poder fer crítics"
	)
	var hud_text := _read_text("res://scripts/hud.gd")
	assert_contains(hud_text, "CRÍTIC", "El HUD ha d'avisar quan surt un crític")

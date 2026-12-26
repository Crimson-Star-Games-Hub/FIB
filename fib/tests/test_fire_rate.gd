@tool
extends McpTestSuite
## Tests de la cadència de tir de les armes: cada arma en té una, el combat la
## fa servir per calcular el temps entre atacs, l'inventari i el banc la
## mostren i les variants de fabricació la conserven. L'escopeta és el cas
## límit: fa més mal per impacte però dispara més lent que la resta.

const WEAPON_IDS: Array[StringName] = [
	&"pistola_plom",
	&"escopeta_rovell",
	&"bat_violencia",
	&"barra_ferro",
	&"arc_voltage",
	&"pistola_casolana",
	&"quitapenas",
]

const EPSILON := 0.0001


func suite_name() -> String:
	return "fire_rate"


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

func test_every_weapon_defines_a_fire_rate() -> void:
	for id in WEAPON_IDS:
		var def := ItemDB.by_id(id)
		assert_true(def != null, "Ha d'existir l'arma %s" % id)
		if def == null:
			continue
		assert_true(def.is_weapon(), "%s és una arma" % id)
		assert_true(def.fire_rate > 0.0, "%s ha de tenir cadència de tir" % id)
		assert_true(
			absf(def.shot_interval() - 1.0 / def.fire_rate) < EPSILON,
			"El temps entre atacs de %s ha de ser 1/cadència" % id
		)
		assert_contains(
			def.cadence_text(), "atacs/s",
			"La cadència de %s s'ha de poder mostrar a la interfície" % id
		)


func test_shotgun_hits_harder_but_shoots_slower() -> void:
	var shotgun := ItemDB.escopeta_rovell()
	var pistol := ItemDB.pistola_plom()
	assert_true(
		shotgun.base_damage > pistol.base_damage,
		"L'escopeta ha de fer més mal per impacte que la pistola"
	)
	assert_true(
		shotgun.fire_rate < pistol.fire_rate,
		"L'escopeta ha de disparar més lent que la pistola"
	)
	for id in WEAPON_IDS:
		var def := ItemDB.by_id(id)
		if def == null or def.id == shotgun.id:
			continue
		assert_true(
			shotgun.fire_rate <= def.fire_rate,
			"L'escopeta ha de ser la més lenta del catàleg (comparada amb %s)" % id
		)
	# El mal per segon continua sent menor: el preu de pegar fort és el ritme.
	assert_true(
		shotgun.base_damage * shotgun.fire_rate < pistol.base_damage * pistol.fire_rate,
		"L'escopeta no ha de superar el mal per segon de la pistola"
	)


func test_non_weapons_have_no_fire_rate() -> void:
	for item in ItemDB.all():
		if item.is_weapon():
			continue
		assert_eq(item.fire_rate, 0.0, "%s no ha de tenir cadència de tir" % item.id)


func test_item_def_ignores_negative_fire_rate() -> void:
	var def := ItemDef.create(
		&"arma_de_prova", "Arma de prova", ItemDef.Category.WEAPON,
		1.0, 1, 1, Attribute.PLOM, 1.0, 0.0, "", null, 10.0, false,
		0.0, 1.0, -2.0
	)
	assert_eq(def.fire_rate, 0.0, "Una cadència negativa es limita a 0")
	assert_eq(def.shot_interval(), 0.0, "Sense cadència no hi ha interval")
	assert_eq(def.cadence_text(), "—", "Sense cadència la interfície mostra un guió")


# --- Combat ------------------------------------------------------------------

func test_attack_cooldown_follows_the_weapon_cadence() -> void:
	var shotgun := ItemDB.escopeta_rovell()
	var pistol := ItemDB.pistola_plom()
	assert_true(
		absf(Combat.attack_cooldown(shotgun) - 1.0 / shotgun.fire_rate) < EPSILON,
		"El temps entre trets de l'escopeta surt de la seva cadència"
	)
	assert_true(
		Combat.attack_cooldown(shotgun) > Combat.attack_cooldown(pistol),
		"L'escopeta triga més entre trets que la pistola"
	)
	assert_true(
		absf(Combat.fire_rate(shotgun) - shotgun.fire_rate) < EPSILON,
		"El combat llegeix la cadència de l'arma"
	)


func test_unarmed_and_fallback_cadence() -> void:
	assert_true(
		absf(Combat.fire_rate(null) - Combat.UNARMED_FIRE_RATE) < EPSILON,
		"Els punys tenen la seva pròpia cadència"
	)
	assert_true(
		absf(Combat.attack_cooldown(null) - 1.0 / Combat.UNARMED_FIRE_RATE) < EPSILON,
		"El temps entre cops de puny surt de la cadència dels punys"
	)
	var melee := ItemDef.create(
		&"prova_cos_a_cos", "Prova cos a cos", ItemDef.Category.WEAPON,
		1.0, 1, 1, Attribute.VIOLENCIA, 5.0, 0.0
	)
	assert_true(
		absf(Combat.attack_cooldown(melee) - Combat.MELEE_COOLDOWN) < EPSILON,
		"Una arma cos a cos sense cadència fa servir la de per defecte"
	)
	var ranged := ItemDef.create(
		&"prova_a_distancia", "Prova a distància", ItemDef.Category.WEAPON,
		1.0, 1, 1, Attribute.PLOM, 5.0, 0.0
	)
	assert_true(
		absf(Combat.attack_cooldown(ranged) - Combat.ATTACK_COOLDOWN) < EPSILON,
		"Una arma a distància sense cadència fa servir la de per defecte"
	)


# --- Interfície i fabricació -------------------------------------------------

func test_inventory_screen_shows_the_fire_rate() -> void:
	var text := _read_text("res://scripts/inventory_screen.gd")
	assert_contains(text, "Cadència:", "L'inventari ha de mostrar la cadència de tir")
	assert_contains(
		text, "cadence_text()", "L'inventari llegeix la cadència de l'arma"
	)


func test_crafting_keeps_the_fire_rate() -> void:
	var base := ItemDB.pistola_plom()
	var variant := Crafting.make_modified_def(base, [&"mira_pistola"])
	assert_true(variant != null, "La millora ha de generar una variant")
	if variant != null:
		assert_true(
			absf(variant.fire_rate - base.fire_rate) < EPSILON,
			"Les variants conserven la cadència de l'arma base"
		)
		var copy := Crafting._copy_def(variant)
		assert_true(
			absf(copy.fire_rate - base.fire_rate) < EPSILON,
			"Les còpies (reanomenar) conserven la cadència"
		)
	var screen := _read_text("res://scripts/crafting_screen.gd")
	assert_contains(
		screen, "cadence_text()", "El banc de fabricació també mostra la cadència"
	)

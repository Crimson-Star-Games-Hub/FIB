@tool
extends McpTestSuite
## Proves del sistema d'armadures: protecció percentual de tota la roba contra
## els 4 tipus de mal, regla Rovell > Plom, aïllament elèctric del Voltage,
## roba militar, armadura de l'Alcalde com a única peça late-game, suma de
## peces equipades amb límit del 40 %, aplicació al mal del jugador i dels NPCs,
## i visualització a l'inventari i a la pantalla del personatge.


## NPC lleuger per provar la protecció de la seva roba sense carregar models.
class FakeArmoredNpc:
	extends NPC

	func _build_visuals() -> void:
		pass

	func _build_prompt() -> void:
		pass

	func _build_detection_area() -> void:
		pass

	func make_hostile(_unaware := false) -> void:
		_hostile = true

	func _alert_neutral_bystanders() -> void:
		pass


func suite_name() -> String:
	return "armadura"


func setup() -> void:
	GameState.start_new_character("Prova Armadura", GameState.GENDER_MALE, {})
	GameState.first_mission = false
	GameState.inventory.clear(true)
	GameState.inventory.max_weight = 100.0
	for slot in GameState.EQUIP_SLOTS:
		GameState.unequip(slot)
	ItemDB.clear_dynamic_defs()


func _give(id: StringName, count: int = 1) -> void:
	var def := ItemDB.by_id(id)
	assert_true(def != null, "L'objecte %s ha d'existir" % id)
	if def != null:
		GameState.inventory.force_add_item(def, count)


func _equip(id: StringName) -> void:
	_give(id, 1)
	var def := ItemDB.by_id(id)
	assert_true(GameState.equip(def), "S'ha de poder equipar %s" % id)


func _near(a: float, b: float, eps: float = 0.001) -> bool:
	return absf(a - b) <= eps


# --- Dades de protecció -------------------------------------------------------

func test_all_clothing_defines_protection_for_all_four_damage_types() -> void:
	var ids := ClothingLibrary.item_ids()
	assert_eq(ids.size(), 51, "Tota la roba del catàleg ha de tenir definició")
	for id in ids:
		var def := ItemDB.by_id(id)
		assert_true(def != null, "La peça %s ha d'existir a l'ItemDB" % id)
		if def == null:
			continue
		assert_true(def.has_protection(), "%s ha de protegir contra algun tipus" % id)
		for dtype in Attribute.DAMAGE_TYPES:
			assert_true(def.armor_protection.has(dtype),
				"%s ha de declarar protecció de %s" % [id, Attribute.display_name(dtype)])
			var pct := Armor.effective_percent(def, dtype)
			assert_true(pct >= 0 and pct <= ItemDef.MAX_PROTECTION_PERCENT,
				"%s: la protecció de %s ha de ser 0..40%%" % [id, Attribute.display_name(dtype)])


func test_early_clothing_is_0_to_5_and_rust_beats_lead() -> void:
	var late_ids: Array[StringName] = [
		&"jaqueta_militar", &"pantalons_militars", &"jaqueta_cuir_blava",
		&"casaca_tintorer", &"impermeable_naufragi",
	]
	for id in ClothingLibrary.item_ids():
		var def := ItemDB.by_id(id)
		if def == null:
			continue
		var rovell := Armor.effective_percent(def, Attribute.ROVELL)
		var plom := Armor.effective_percent(def, Attribute.PLOM)
		assert_true(rovell > plom,
			"%s: el Rovell (%d%%) ha de superar el Plom (%d%%)" % [id, rovell, plom])
		if id in late_ids:
			continue
		for dtype in Attribute.DAMAGE_TYPES:
			var pct := Armor.effective_percent(def, dtype)
			assert_true(pct >= 0 and pct <= 5,
				"%s: la roba d'inici ha d'estar entre 0%% i 5%% de %s (té %d%%)" % [
					id, Attribute.display_name(dtype), pct,
				])


func test_voltage_is_low_without_insulating_element() -> void:
	var insulating_count := 0
	for id in ClothingLibrary.item_ids():
		var def := ItemDB.by_id(id)
		if def == null:
			continue
		var expected := bool((ClothingLibrary.ITEMS[id] as Dictionary).get("insulating", false))
		assert_eq(def.insulating, expected, "%s ha de conservar el seu indicador d'aïllament" % id)
		var voltage := Armor.effective_percent(def, Attribute.VOLTAGE)
		if expected:
			insulating_count += 1
			assert_true(voltage > Armor.NON_INSULATING_VOLTAGE_CAP,
				"%s és aïllant i ha de superar el sostre de Voltage sense aïllament" % id)
		else:
			assert_true(voltage <= Armor.NON_INSULATING_VOLTAGE_CAP,
				"%s no és aïllant: el Voltage ha de quedar en %d%% o menys" % [
					id, Armor.NON_INSULATING_VOLTAGE_CAP,
				])
	assert_gt(insulating_count, 0, "Hi ha d'haver alguna peça amb aïllament elèctric")
	# El límit s'aplica també si una definició porta més Voltage sense aïllar.
	var custom := ItemDef.new()
	custom.armor_protection = {Attribute.VOLTAGE: 30, Attribute.PLOM: 99}
	assert_eq(Armor.effective_percent(custom, Attribute.VOLTAGE),
		Armor.NON_INSULATING_VOLTAGE_CAP, "Sense aïllament el Voltage es tapa al 2%")
	assert_eq(Armor.effective_percent(custom, Attribute.PLOM),
		ItemDef.MAX_PROTECTION_PERCENT, "Cap peça no pot superar el 40%")
	custom.insulating = true
	assert_eq(Armor.effective_percent(custom, Attribute.VOLTAGE), 30,
		"Amb aïllament elèctric el Voltage pot pujar més enllà del 2%")


func test_military_armor_is_good_against_brutality_lead_and_rust() -> void:
	var jacket := ItemDB.by_id(&"jaqueta_militar")
	var pants := ItemDB.by_id(&"pantalons_militars")
	var pieces: Array = [jacket, pants]
	for dtype in [Attribute.VIOLENCIA, Attribute.PLOM, Attribute.ROVELL]:
		var total := Armor.combined_percent(pieces, dtype)
		assert_true(total >= 20,
			"La roba militar ha de donar com a mínim 20%% contra %s (dona %d%%)" % [
				Attribute.display_name(dtype), total,
			])
	for piece in pieces:
		for dtype in [Attribute.VIOLENCIA, Attribute.PLOM, Attribute.ROVELL]:
			assert_true(Armor.effective_percent(piece, dtype) >= 8,
				"%s ha de ser bona contra %s" % [piece.id, Attribute.display_name(dtype)])
	var voltage := Armor.combined_percent(pieces, Attribute.VOLTAGE)
	assert_true(voltage <= 10, "La roba militar no és una armadura elèctrica")
	assert_true(voltage < Armor.combined_percent(pieces, Attribute.VIOLENCIA),
		"El Voltage de la roba militar ha de ser molt menor que la Violència")


func test_alcalde_armor_is_the_only_late_game_piece() -> void:
	var alcalde := ItemDB.by_id(&"jaqueta_cuir_blava")
	assert_true(alcalde != null, "L'armadura de l'Alcalde ha d'existir")
	if alcalde == null:
		return
	assert_true(alcalde.insulating, "L'armadura de l'Alcalde ha de tenir aïllament elèctric")
	assert_eq(Armor.effective_percent(alcalde, Attribute.ROVELL),
		ItemDef.MAX_PROTECTION_PERCENT,
		"L'armadura de l'Alcalde ha d'arribar al 40% de protecció de Rovell")
	for dtype in Attribute.DAMAGE_TYPES:
		assert_true(Armor.effective_percent(alcalde, dtype) >= 20,
			"L'armadura de l'Alcalde ha de ser molt bona contra %s" % Attribute.display_name(dtype))
	for id in ClothingLibrary.item_ids():
		if id == &"jaqueta_cuir_blava":
			continue
		var other := ItemDB.by_id(id)
		if other == null:
			continue
		var max_other := 0
		for dtype in Attribute.DAMAGE_TYPES:
			var pct := Armor.effective_percent(other, dtype)
			max_other = maxi(max_other, pct)
			assert_true(pct < Armor.effective_percent(alcalde, dtype),
				"%s no pot superar l'armadura de l'Alcalde contra %s" % [
					id, Attribute.display_name(dtype),
				])
		assert_true(max_other <= 16,
			"%s no és una armadura late-game (el seu màxim és %d%%)" % [id, max_other])


# --- Equipament i càlcul del mal ---------------------------------------------

func test_equipped_clothing_stacks_and_caps_at_40_percent() -> void:
	_equip(&"jaqueta_marro")
	_equip(&"texans_blaus")
	assert_eq(GameState.armor_protection_percent(Attribute.PLOM), 5, "3% + 2% de Plom")
	assert_eq(GameState.armor_protection_percent(Attribute.VIOLENCIA), 6, "4% + 2% de Violència")
	assert_eq(GameState.armor_protection_percent(Attribute.ROVELL), 8, "5% + 3% de Rovell")
	assert_eq(GameState.armor_protection_percent(Attribute.VOLTAGE), 0, "Sense aïllament, 0% de Voltage")
	assert_true(_near(GameState.armor_protection(Attribute.ROVELL), 0.08),
		"La fracció de Rovell ha de ser 0,08")
	# Uns pantalons de feina aïllants afegeixen Voltage.
	_equip(&"pantalons_feina")
	assert_eq(GameState.armor_protection_percent(Attribute.VOLTAGE), 3,
		"Els pantalons de feina aïllants aporten 3% de Voltage")
	assert_eq(GameState.armor_protection_percent(Attribute.ROVELL), 10, "5% + 5% de Rovell")
	# L'armadura de l'Alcalde més els pantalons negres: el total es tapa al 40%.
	_equip(&"jaqueta_cuir_blava")
	_equip(&"pantalons_negres")
	assert_eq(GameState.armor_protection_percent(Attribute.ROVELL), 40,
		"40% + 2% de Rovell s'ha de tapar al 40%")
	assert_eq(GameState.armor_protection_percent(Attribute.PLOM), 35, "34% + 1% de Plom")
	assert_eq(GameState.armor_protection_percent(Attribute.VOLTAGE), 22,
		"22% d'aïllament de l'armadura de l'Alcalde")
	assert_eq(GameState.unequip(GameState.SLOT_TOP), &"jaqueta_cuir_blava")
	assert_eq(GameState.armor_protection_percent(Attribute.ROVELL), 2,
		"Sense la peça de dalt només queden els pantalons")
	# Una arma equipada no altera la protecció de la roba.
	_equip(&"pistola_plom")
	assert_eq(GameState.equipped_id(GameState.SLOT_WEAPON), &"pistola_plom")
	assert_eq(GameState.armor_protection_percent(Attribute.ROVELL), 2,
		"L'arma no ha d'aportar protecció d'armadura")


func test_armor_reduces_damage_by_percentage() -> void:
	# Sense roba, el mal no canvia — ni amb tots els atributs de combat al
	# màxim: pujar-los no dóna cap defensa innata, només l'armadura protegeix.
	for attr in Attribute.COMBAT_ATTRIBUTES:
		GameState.stats.set_attribute(attr, Attribute.MAX_VALUE)
	var naked_expected := GameState.health.compute_damage(Attribute.ROVELL, 100.0)
	assert_true(_near(naked_expected, 100.0),
		"Els atributs de combat al màxim no han de reduir el mal sense armadura")
	var naked_applied := GameState.take_damage(Attribute.ROVELL, 100.0)
	assert_true(_near(naked_applied, naked_expected),
		"Sense armadura el mal ha de ser el de sempre")

	# Amb la jaqueta militar, tots quatre tipus reben la seva reducció exacta.
	GameState.start_new_character("Prova Armadura", GameState.GENDER_MALE, {})
	GameState.inventory.max_weight = 100.0
	_equip(&"jaqueta_militar")
	for dtype in Attribute.DAMAGE_TYPES:
		GameState.health.revive(1.0)
		var pct := GameState.armor_protection_percent(dtype)
		assert_true(pct > 0, "La jaqueta militar ha de protegir de %s" % Attribute.display_name(dtype))
		var expected := GameState.health.compute_damage(
			dtype, 100.0 * (1.0 - float(pct) / 100.0)
		)
		var applied := GameState.take_damage(dtype, 100.0)
		assert_true(_near(applied, expected),
			"El mal de %s amb %d%% d'armadura ha de ser %.3f (rebut %.3f)" % [
				Attribute.display_name(dtype), pct, expected, applied,
			])

	# Amb l'armadura de l'Alcalde i pantalons negres el Rovell arriba al 40%.
	GameState.start_new_character("Prova Armadura", GameState.GENDER_MALE, {})
	GameState.inventory.max_weight = 100.0
	_equip(&"jaqueta_cuir_blava")
	_equip(&"pantalons_negres")
	assert_eq(GameState.armor_protection_percent(Attribute.ROVELL), 40)
	var armored_expected := GameState.health.compute_damage(Attribute.ROVELL, 60.0)
	GameState.health.revive(1.0)
	var armored_applied := GameState.take_damage(Attribute.ROVELL, 100.0)
	assert_true(_near(armored_applied, armored_expected),
		"El 40% d'armadura ha de deixar el mal en 60 de cada 100")
	assert_true(armored_applied < naked_applied,
		"L'armadura ha de reduir el mal respecte de anar sense roba")
	# El mal de caiguda també és de Violència i en rep la protecció.
	var violencia_pct := GameState.armor_protection_percent(Attribute.VIOLENCIA)
	GameState.health.revive(1.0)
	var fall_expected := GameState.health.compute_damage(
		Attribute.VIOLENCIA, 30.0 * (1.0 - float(violencia_pct) / 100.0)
	)
	var fall_applied := GameState.take_fall_damage(30.0)
	assert_true(_near(fall_applied, fall_expected),
		"El mal de caiguda de Violència ha de rebre la protecció de Violència")


func test_npc_clothing_protects_them() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	assert_true(tree != null)
	if tree == null:
		return
	var npc := FakeArmoredNpc.new()
	npc.max_hp = 200.0
	npc.top_item = &"jaqueta_militar"
	npc.bottom_item = &"pantalons_militars"
	tree.root.add_child(npc)
	track(npc)
	assert_eq(npc.armor_protection_percent(Attribute.ROVELL), 27,
		"La roba militar de l'NPC ha de sumar 16% + 11% de Rovell")
	var applied := npc.take_damage(Attribute.ROVELL, 100.0)
	assert_true(_near(applied, 73.0),
		"Un NPC amb roba militar ha de rebre el 73%% d'un mal de 100 de Rovell (rebut %.2f)" % applied)
	npc.top_item = &""
	npc.bottom_item = &""
	assert_eq(npc.armor_protection_percent(Attribute.ROVELL), 0,
		"Un NPC despullat no ha de tenir protecció")
	npc.health.revive(1.0)
	var applied_plain := npc.take_damage(Attribute.ROVELL, 100.0)
	assert_true(_near(applied_plain, 100.0),
		"Sense roba l'NPC ha de rebre tot el mal de Rovell")


# --- Interfície ---------------------------------------------------------------

func test_ui_shows_armor_protection() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	assert_true(tree != null)
	if tree == null:
		return
	var alcalde := ItemDB.by_id(&"jaqueta_cuir_blava")
	var item_text := Armor.item_protection_text(alcalde)
	assert_contains(item_text, "Plom 34%", "El detall ha de mostrar el Plom")
	assert_contains(item_text, "Violència 36%", "El detall ha de mostrar la Violència")
	assert_contains(item_text, "Rovell 40%", "El detall ha de mostrar el Rovell")
	assert_contains(item_text, "Voltage 22%", "El detall ha de mostrar el Voltage")
	assert_eq(Armor.combined_protection_text([]), "cap", "Sense roba no hi ha protecció")
	var military_text := Armor.combined_protection_text([
		ItemDB.by_id(&"jaqueta_militar"), ItemDB.by_id(&"pantalons_militars"),
	])
	assert_contains(military_text, "Rovell 27%", "La vista conjunta ha de sumar les peces")
	assert_contains(military_text, "Voltage 5%", "La vista conjunta ha de sumar el Voltage")
	var clone := alcalde.clone_with_id(&"jaqueta_cuir_blava_clon")
	assert_true(clone.insulating, "El clon ha de conservar l'aïllament elèctric")
	assert_eq(clone.protection_percent(Attribute.ROVELL), 40,
		"El clon ha de conservar la protecció de Rovell")

	# Inventari: el detall de la peça mostra protecció i aïllament.
	_give(&"jaqueta_cuir_blava", 1)
	var inv := InventoryScreen.new()
	tree.root.add_child(inv)
	track(inv)
	inv.open()
	assert_contains(inv._stats_label.text, "Protecció:",
		"L'inventari ha de mostrar la protecció de la roba")
	assert_contains(inv._stats_label.text, "Rovell 40%",
		"L'inventari ha de mostrar el percentatge de Rovell")
	assert_contains(inv._stats_label.text, "Aïllament elèctric",
		"L'inventari ha d'assenyalar les peces aïllants")
	inv._close()

	# Pantalla del personatge: protecció total equipada i actualització en directe.
	_equip(&"jaqueta_marro")
	var screen := CharacterScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open()
	assert_contains(screen._protection_label.text, "Rovell 5%",
		"La pantalla del personatge ha de mostrar la protecció equipada")
	GameState.unequip(GameState.SLOT_TOP)
	assert_eq(screen._protection_label.text, "PROTECCIÓ  cap",
		"En treure la roba la pantalla del personatge s'ha d'actualitzar")
	screen.close()


func test_loading_screen_has_armor_tip() -> void:
	var found := false
	for tip in LoadingScreen.MECHANIC_TIPS:
		if String(tip).begins_with("ARMADURES"):
			found = true
	assert_true(found, "La pantalla de càrrega ha de tenir un consell d'armadures")

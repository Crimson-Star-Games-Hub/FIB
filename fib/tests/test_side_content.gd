@tool
extends McpTestSuite
## Contingut secundari: cada lloc ofereix alguna cosa i cada encàrrec es pot
## començar, acabar, cobrar i perdre.

const Rewards := preload("res://scripts/factory_rewards.gd")

var _qm: Node


func suite_name() -> String:
	return "side_content"


func setup() -> void:
	GameState.start_new_character("Prova", GameState.GENDER_MALE)
	GameState.first_mission = false
	DialogueManager.flags.clear()
	_qm = (Engine.get_main_loop() as SceneTree).root.get_node("QuestManager")
	_qm.load_quests()


func teardown() -> void:
	DialogueManager.end_dialogue()
	DialogueManager.flags.clear()
	GameState.start_new_character("Prova", GameState.GENDER_MALE)
	_qm.load_quests()


## Parla amb algú i tria la resposta que comença amb `label`. Fals si no hi és.
## Si el node té més paràgrafs pendents, el joc només ofereix «Continuar...»:
## l'ajudant l'avança com faria un jugador fins a poder triar l'etiqueta.
func _say(npc: StringName, labels: Array) -> bool:
	DialogueManager.end_dialogue()
	DialogueManager.start_dialogue(npc, "")
	for label in labels:
		var index := -1
		var guard := 0
		while index < 0 and guard < 12:
			guard += 1
			var choices: Array = DialogueManager.get_available_choices()
			var advance := -1
			for i in range(choices.size()):
				if String(choices[i]["label"]).begins_with(label):
					index = i
				elif bool(choices[i].get("advance", false)):
					advance = i
			if index < 0 and advance >= 0:
				DialogueManager.select_choice(advance)
		if index < 0:
			DialogueManager.end_dialogue()
			return false
		DialogueManager.select_choice(index)
	DialogueManager.end_dialogue()
	return true


func _give(id: StringName, count: int) -> void:
	GameState.force_add_item(ItemDB.by_id(id), count)

## Cap diàleg no pot demanar un atribut que no existeix: es normalitzaria
## a Electrònica i el requisit mentiria (p. ex. l'«Eloqüència» de la germana).
func _assert_attrs_known(value: Variant, file: String) -> void:
	if value is Dictionary:
		var dict_value: Dictionary = value
		if dict_value.has("attr"):
			assert_true(StringName(dict_value["attr"]) in Attribute.ALL,
				"%s: atribut desconegut «%s»" % [file, dict_value["attr"]])
		for key in dict_value:
			_assert_attrs_known(dict_value[key], file)
	elif value is Array:
		for item in value:
			_assert_attrs_known(item, file)

func test_all_dialogue_checks_use_real_attributes() -> void:
	for file in DirAccess.get_files_at("res://dialogues/"):
		if not file.ends_with(".json"):
			continue
		var data: Dictionary = JSON.parse_string(
			FileAccess.get_file_as_string("res://dialogues/" + file))
		_assert_attrs_known(data, file)


func test_cold_room_takes_the_batteries_and_pays() -> void:
	assert_true(_qm.is_start_gated(&"cambra_freda"), "No surt al diari abans d'hora")
	assert_true(_say(&"conserves_nuria", ["Us puc donar", "T'ho portaré"]))
	assert_true(_qm.is_active(&"cambra_freda"))
	assert_false(_say(&"conserves_nuria", ["Et porto les quatre"]), "Sense bateries, no")
	_give(&"bateria", 5)
	var before := GameState.inventory.vaines
	assert_true(_say(&"conserves_nuria", ["Et porto les quatre"]))
	assert_eq(GameState.inventory.count_of(&"bateria"), 1)
	assert_eq(GameState.inventory.vaines, before + 60)
	assert_eq(GameState.inventory.count_of(&"racio"), 4)
	assert_true(_qm.is_reward_claimed(&"cambra_freda"))
	assert_false(_say(&"conserves_nuria", ["Et porto les quatre"]), "No es cobra dos cops")


func test_a_dead_giver_fails_the_quest() -> void:
	_say(&"conserves_nuria", ["Us puc donar", "T'ho portaré"])
	DialogueManager.set_flag("conserves_nuria_mort", true)
	assert_true(_qm.is_failed(&"cambra_freda"))


func test_textiles_hides_a_locked_stash() -> void:
	var root := Node3D.new()
	Rewards.build("textiles", root)
	var stash := root.get_child(0) as LootContainer
	assert_true(stash.lock != null and stash.lock.minimum == Rewards.STASH_LOCK)
	for entry in stash.initial_entries:
		assert_true(ItemDB.by_id(entry["id"]) != null)
	root.free()
	var coat := ItemDB.by_id(&"casaca_tintorer")
	assert_gt(Armor.effective_percent(coat, Attribute.VOLTAGE), 10, "Atura el corrent")


func test_unique_clothes_never_dress_strangers() -> void:
	for id in [&"casaca_tintorer", &"impermeable_naufragi"]:
		assert_true(ClothingLibrary.RESTRICTED_ITEMS.has(id))


func test_the_reliquary_goes_home_or_to_a_shop() -> void:
	_give(&"reliquiari", 1)
	assert_true(_qm.is_active(&"reliquiari_martirs"), "Comença sola en agafar-lo")
	assert_gt(GameState.sell_price(ItemDB.by_id(&"reliquiari")), 60, "Vendre'l també tempta")
	DialogueManager.set_flag("capella_primer_contacte", true)
	var before: int = GameState.relations.get_relation(&"raso")
	assert_true(_say(&"capella", ["Això era a l'altar"]))
	assert_false(GameState.has_item(&"reliquiari"))
	assert_gt(GameState.relations.get_relation(&"raso"), before)
	assert_true(GameState.has_item(&"vi_negre"))


func test_no_reliquary_errand_without_a_priest() -> void:
	DialogueManager.set_flag("andres_mort", true)
	_give(&"reliquiari", 1)
	assert_false(_qm.is_active(&"reliquiari_martirs"))


func test_the_beach_keeps_the_raincoat() -> void:
	var chest: LootContainer = load("res://scripts/platja_shell.gd").sailor_chest()
	assert_eq(chest.initial_entries[0]["id"], &"impermeable_naufragi")
	chest.free()


# --- Ciudad Caos ---------------------------------------------------------------

func test_each_district_has_an_errand() -> void:
	GameState.inventory.vaines = 100
	assert_true(_say(&"arrabal_curandera", ["Necessites qualsevol cosa", "Hi aniré"]))
	assert_true(_say(&"caos_caridad", ["M'envia la Tomasa", "Aquí els tens"]))
	assert_eq(GameState.inventory.vaines, 70)
	assert_true(_say(&"arrabal_curandera", ["Et porto els remeis"]))
	assert_true(_qm.is_reward_claimed(&"remeis_arrabal"))

	assert_true(_say(&"casco_curtidora", ["Puc fer alguna cosa"]))
	assert_false(_say(&"casco_curtidora", ["El noi"]))
	DialogueManager.set_flag("estacion_preso_alliberat", true)
	assert_true(_say(&"casco_curtidora", ["El noi"]))
	assert_true(_qm.is_reward_claimed(&"porta_oberta"))

	assert_true(_say(&"ensanche_tecnico", ["Us falta alguna", "Els tindràs"]))
	_give(&"nucli_sentinella", 2)
	assert_true(_say(&"ensanche_tecnico", ["Et porto dos"]))
	assert_true(_qm.is_reward_claimed(&"ulls_de_sentinella"))
	assert_false(GameState.has_item(&"nucli_sentinella"))

	# Amb els nuclis, la Salma munta la ràdio; amb la ràdio, prova el contacte
	# amb el Tecnat (ella sola, sense cap delegació pel mig).
	assert_true(_say(&"ensanche_tecnico", ["Munta'm la ràdio"]))
	assert_true(GameState.has_item(&"radio_alt_rang"),
		"La Salma ha de muntar la ràdio d'alt rang amb els nuclis")
	assert_true(_say(&"ensanche_tecnico", ["Prova-ho. Contacta"]))
	assert_true(bool(DialogueManager.get_flag("salma_contacte_fet", false)),
		"El contacte amb el Tecnat s'ha de poder provar des del diàleg")

	# El compte dels Barons: dipòsits per trams que pugen la relació, no un
	# donatiu diari sense límit.
	GameState.inventory.vaines = 400
	assert_true(_say(&"ensanche_cambista", ["Vull obrir un compte"]))
	assert_true(bool(DialogueManager.get_flag("barons_compte", false)))
	assert_eq(GameState.inventory.vaines, 300)
	assert_true(_say(&"ensanche_cambista", ["Fer un dipòsit gros"]))
	assert_true(bool(DialogueManager.get_flag("barons_compte_gran", false)))
	assert_eq(GameState.inventory.vaines, 50)
	assert_true(GameState.get_faction_relation(&"barons_de_jerez") >= 20,
		"Els dos dipòsits han de pujar la relació amb els Barons")

	assert_true(_say(&"estacion_nadia", ["Et puc", "El buscaré"]))
	_give(&"registre_estacion", 1)
	assert_true(_say(&"estacion_nadia", ["Tinc el registre"]))
	assert_true(_qm.is_reward_claimed(&"registre_de_noms"))


## El regateig dels remeis de la Tomasa és de Mercat negre: sense prou
## atribut falla i no surten gratis; amb prou, no es paguen les 30 Vaines.
func test_tomasa_haggle_uses_black_market() -> void:
	DialogueManager.set_flag("tomasa_encarrec", true)
	GameState.inventory.vaines = 0
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 1)
	assert_true(_say(&"caos_caridad", ["M'envia la Tomasa", "[ Mercat negre 25 ]"]))
	assert_false(bool(DialogueManager.get_flag("tomasa_remeis", false)),
		"Sense Mercat negre, els remeis no surten gratis")
	DialogueManager.flags.clear()
	DialogueManager.set_flag("tomasa_encarrec", true)
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 40)
	assert_true(_say(&"caos_caridad", ["M'envia la Tomasa", "[ Mercat negre 25 ]"]))
	assert_true(bool(DialogueManager.get_flag("tomasa_remeis", false)),
		"Amb Mercat negre, la germana regala els remeis")
	assert_eq(GameState.inventory.vaines, 0)

## Qui ja havia obert la gàbia abans de parlar amb la Rocío també cobra.
func test_freeing_the_prisoner_first_also_counts() -> void:
	DialogueManager.set_flag("estacion_preso_alliberat", true)
	assert_true(_say(&"casco_curtidora", ["Puc fer alguna cosa"]))
	assert_true(_say(&"casco_curtidora", ["El noi"]))


func test_there_are_enough_sentinels_for_the_errand() -> void:
	var total := 0
	for zone in load("res://scripts/sentinel_spawner.gd").ZONES.values():
		total += zone.size()
	assert_gt(total, 1)


# --- Orígens -------------------------------------------------------------------

func _origin(id: StringName) -> void:
	var file := FileAccess.get_file_as_string("res://quests/origens/%s.json" % id)
	_qm.register_quest(JSON.parse_string(file))
	_qm.start_quest(id)


func test_every_origin_quest_ends_with_someone_paying() -> void:
	_origin(&"origen_cientific")
	# La ràdio no es regala: la Salma la munta amb dos nuclis de sentinella.
	assert_true(_say(&"ensanche_tecnico", ["Us falta alguna", "Els tindràs"]))
	_give(&"nucli_sentinella", 2)
	assert_true(_say(&"ensanche_tecnico", ["Et porto dos"]))
	assert_true(_say(&"ensanche_tecnico", ["Munta'm la ràdio"]))
	assert_true(_say(&"ensanche_tecnico", ["La ràdio és per"]))
	_origin(&"origen_diplomatic")
	_qm.notify_area(&"asamblea_cde_zaragoza")
	assert_true(_say(&"asamblea_clara", ["Vinc a buscar"]))
	assert_true(_say(&"asamblea_clara", ["Què falta"]), "Una visita sola no tanca res")
	GameState.relations.set_relation(&"confederacio_ebre", 30)
	assert_true(_say(&"asamblea_clara", ["Signem"]))
	_origin(&"origen_esclavista")
	assert_true(_say(&"coso_mayoral", ["Busco mà"]))
	assert_false(_say(&"coso_mayoral", ["El Corralero"]))
	assert_true(_say(&"estacion_corrales", ["Sóc l'enllaç"]))
	assert_true(_say(&"coso_mayoral", ["El Corralero"]))
	_origin(&"origen_mercader")
	GameState.inventory.add_vaines(5000)
	GameState.relations.set_relation(&"jesuites", 60)
	GameState.relations.set_relation(&"terra_lliure", 60)
	assert_true(_say(&"ensanche_cambista", ["Vull obrir un compte. De cinc mil"]))
	for id in [&"origen_cientific", &"origen_diplomatic", &"origen_esclavista", &"origen_mercader"]:
		assert_true(_qm.is_reward_claimed(id), "%s no s'ha cobrat" % id)


# --- Contracte GA 01502 --------------------------------------------------------

func _sabotage() -> void:
	var node = load("res://scripts/inhibitor_sabotage.gd").new()
	track(node)
	(Engine.get_main_loop() as SceneTree).root.add_child(node)
	node.sabotage()


func test_the_contract_pays_and_makes_an_enemy() -> void:
	_qm.start_quest(&"despertar")
	_give(&"nota_contracte", 1)
	assert_true(_qm.is_active(&"contracte_ga"))
	assert_eq(_qm.get_active_quest(), &"despertar",
		"Agafar la nota del clavegueram no roba el seguiment de la missió en curs")
	assert_true(_qm.start_quest(&"contracte_ga"), "Es pot seguir a mà des del diari")
	assert_eq(_qm.get_active_quest(), &"contracte_ga")
	_sabotage()
	assert_true(_qm.is_failed(&"despertar"))
	assert_true(_qm.has_pending_reward(&"contracte_ga"))
	assert_true(bool(DialogueManager.get_flag("alcalde_atacat", false)))
	var before := GameState.inventory.vaines
	assert_true(_say(&"ensanche_cambista", ["Tinc un contracte"]))
	assert_eq(GameState.inventory.vaines, before + 500)
	assert_eq(GameState.get_faction_relation(&"barons_de_jerez"), 0,
		"El Contracte GA és de la Guàrdia Atlàntica: no puja relació amb els Barons")
	GameState.crimes.add(&"raso", 200.0)
	GameState.crimes.forgive(&"raso")
	assert_true(bool(DialogueManager.get_flag("alcalde_atacat", false)),
		"Una multa no compra el perdó de l'Alcalde")


func test_the_guard_lights_it_first_and_the_contract_is_lost() -> void:
	_give(&"nota_contracte", 1)
	DialogueManager.set_flag("alcalde_guardia_enviat", true)
	assert_true(_qm.is_failed(&"contracte_ga"))


# --- Govern d'El Raso ----------------------------------------------------------

func test_the_new_government_is_noticed() -> void:
	var gov := load("res://scripts/raso_government.gd")
	var ration := ItemDB.by_id(&"racio")
	var ammo := ItemDB.by_id(&"municio_plom")
	assert_eq(gov.price_multiplier(ration), 1.0, "Abans de la Successió no canvia res")
	assert_eq(gov.roster().size(), 0)
	for who in [&"carlos", &"andres", &"garcia", &"vandalo"]:
		DialogueManager.set_flag("govern_raso", String(who))
		assert_eq(gov.current(), who)
		assert_gt(gov.roster().size(), 0)
		var root := Node3D.new()
		assert_true(gov.build_notice(root) != null)
		root.free()
	assert_true(gov.price_multiplier(ammo) < 1.0, "Amb en Javier la munició és barata")
	DialogueManager.set_flag("govern_raso", "andres")
	var fair := ShopManager.buy_price(&"conserves", &"racio")
	assert_true(_say(&"raso_govern", ["Un plat"]))
	assert_false(_say(&"raso_govern", ["Un plat"]), "Un plat al dia")
	DialogueManager.set_flag("govern_raso", "")
	DialogueManager.set_flag("anarquia_raso", true)
	assert_eq(gov.current(), &"anarquia")
	assert_gt(ShopManager.buy_price(&"conserves", &"racio"), fair)


## La màquina no es fusiona amb la sala: si no, encendre-la o rebentar-la no es
## veu fins que tornes a entrar al búnker.
func test_the_inhibitor_keeps_its_own_materials() -> void:
	var holder := Node3D.new()
	track(holder)
	(Engine.get_main_loop() as SceneTree).root.add_child(holder)
	var machine := BrutalistAssets.spawn_bunker(holder, "inhibitor", Vector3.ZERO)
	machine.set_meta(StaticBatcher.KEEP_META, true)
	StaticBatcher.bake(holder)
	var glowing := func() -> int:
		var total := 0
		for mesh in machine.find_children("*", "MeshInstance3D", true, false):
			for i in range(mesh.mesh.get_surface_count()):
				var mat := mesh.get_active_material(i) as BaseMaterial3D
				total += int(mat != null and mat.emission_enabled)
		return total
	assert_gt(glowing.call(), 0)
	BrutalistAssets.burn_out(machine)
	assert_eq(glowing.call(), 0)

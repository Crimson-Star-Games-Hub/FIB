@tool
extends McpTestSuite
## Tests de la cua de missatges de retroacció del HUD: els avisos repetits no
## s'han d'apilar (prémer diverses vegades una ranura ràpida buida no ha de
## deixar el missatge encallat a la pantalla) i els esdeveniments quotidians
## (recollir objectes, canviar d'arma) no han de treure cap toast central.

const HUD_SCRIPT := "res://scripts/hud.gd"
const ITEM_PICKUP_SCRIPT := "res://scripts/item_pickup.gd"
const NO_WEAPON := "La ranura ràpida 3 és buida."


func suite_name() -> String:
	return "hud_feedback"


func setup() -> void:
	GameState.start_new_character("Prova HUD", GameState.GENDER_MALE, {})
	GameState.inventory.clear(true)
	GameState.inventory.max_weight = 1000.0
	GameState.unequip(GameState.SLOT_WEAPON)


func _make_hud() -> CanvasLayer:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		return null
	var hud: CanvasLayer = load(HUD_SCRIPT).new()
	tree.root.add_child(hud)
	track(hud)
	return hud


func _free_hud(hud: CanvasLayer) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	tree.root.remove_child(hud)
	hud.queue_free()


func test_repeated_message_does_not_stack() -> void:
	var hud := _make_hud()
	if hud == null:
		skip("No hi ha SceneTree disponible")
		return
	hud._feedback_text(NO_WEAPON)
	for i in range(24):
		hud._feedback_text(NO_WEAPON)
	assert_eq(hud._feedback_queue.size(), 0, "El mateix avís no s'ha d'apilar a la cua")
	assert_eq(hud._feedback.text, NO_WEAPON, "El text mostrat ha de continuar sent l'últim avís")
	_free_hud(hud)


func test_different_messages_still_queue_once() -> void:
	var hud := _make_hud()
	if hud == null:
		skip("No hi ha SceneTree disponible")
		return
	hud._feedback_text("A")
	hud._feedback_text("B")
	assert_eq(hud._feedback_queue.size(), 1, "Un avís diferent sí que ha d'esperar el seu torn")
	hud._feedback_text("B")
	assert_eq(hud._feedback_queue.size(), 1, "Un avís que ja espera no s'ha de duplicar")
	hud._feedback_text("A")
	assert_eq(hud._feedback_queue.size(), 1, "Un avís igual al que es mostra no s'ha d'afegir")
	assert_eq(hud._feedback.text, "A", "El text mostrat no canvia en repetir-lo")
	_free_hud(hud)


func test_feedback_kinds_have_icon_colour_and_queue_kind() -> void:
	var hud := _make_hud()
	if hud == null:
		skip("No hi ha SceneTree disponible")
		return
	for kind in ["system", "damage", "xp", "item", "quest", "reward"]:
		var style: Dictionary = hud.FEEDBACK_STYLES.get(kind, {})
		assert_false(style.is_empty(), "Cada tipus de notificació ha de tenir estil: %s" % kind)
		assert_ne(String(style.get("icon", "")), "", "El tipus %s necessita icona" % kind)
		assert_true(style.has("color") and style.has("duration"),
			"El tipus %s necessita color i durada" % kind)
	hud._feedback_text("Has rebut 12 de mal", "damage")
	assert_eq(hud._feedback_kind, "damage")
	assert_eq(hud._feedback_icon.text, String(hud.FEEDBACK_STYLES["damage"]["icon"]),
		"El dany ha de portar la icona del seu tipus")
	hud._feedback_text("+25 XP", "xp")
	assert_eq(hud._feedback_queue.size(), 1)
	assert_eq(hud._feedback_pending_kinds[0], "xp",
		"La cua ha de conservar el tipus de cada notificació")
	hud._feedback_text("OBJECTE: +Ferralla", "item")
	assert_eq(hud._feedback_pending_kinds[1], "item")
	_free_hud(hud)


func test_quest_and_reward_toasts_are_connected() -> void:
	var hud := _make_hud()
	if hud == null:
		skip("No hi ha SceneTree disponible")
		return
	assert_true(QuestManager.quest_completed.is_connected(hud._on_quest_completed),
		"El HUD ha d'escoltar les missions completades per mostrar un toast")
	assert_true(QuestManager.quest_reward_ready.is_connected(hud._on_quest_reward_ready),
		"El HUD ha d'escoltar les recompenses pendents")
	hud._on_quest_reward_ready(&"rescat_motel")
	assert_eq(hud._feedback_kind, "reward")
	assert_contains(hud._feedback.text, "RECOMPENSA PENDENT")
	_free_hud(hud)


func test_item_added_does_not_show_center_toast() -> void:
	var hud := _make_hud()
	if hud == null:
		skip("No hi ha SceneTree disponible")
		return
	assert_true(GameState.inventory.add_item(ItemDB.ferralla(), 2),
		"Cal poder afegir ferralla a l'inventari")
	assert_false(hud._feedback_active,
		"Afegir un objecte a l'inventari no ha de mostrar cap toast central")
	assert_eq(hud._feedback.text, "", "El text del toast central ha de quedar buit")
	assert_eq(hud._feedback_queue.size(), 0, "No s'ha de programar cap toast per un objecte")
	_free_hud(hud)


func test_successful_hotbar_weapon_does_not_show_toast() -> void:
	var hud := _make_hud()
	if hud == null:
		skip("No hi ha SceneTree disponible")
		return
	GameState.inventory.force_add_item(ItemDB.bat_violencia(), 1)
	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	assert_true(GameState.assign_hotbar(1, ItemDB.bat_violencia()))
	hud._use_hotbar(1)
	assert_true(GameState.equipped_weapon() != null,
		"La tecla 1 ha d'equipar l'arma assignada a la ranura")
	assert_false(hud._feedback_active,
		"Canviar d'arma amb les ranures ràpides no ha de mostrar cap toast central")
	assert_eq(hud._feedback.text, "", "El canvi d'arma no ha de deixar text al toast central")
	hud._use_hotbar(3)
	assert_eq(hud._feedback.text, NO_WEAPON,
		"Una ranura ràpida buida encara ha d'avisar el jugador")
	_free_hud(hud)


func test_item_pickup_success_has_no_center_toast() -> void:
	var file := FileAccess.open(ITEM_PICKUP_SCRIPT, FileAccess.READ)
	if file == null:
		skip("No es pot llegir item_pickup.gd")
		return
	var src := file.get_as_text()
	assert_false(src.contains("Has agafat:"),
		"Agafar un objecte del món no ha de fer saltar cap toast central")
	assert_false(src.contains("+%d Vaines"),
		"Recollir Vaines del món no ha de fer saltar cap toast central")
	assert_true(src.contains("Inventari ple"),
		"El missatge d'inventari ple s'ha de conservar com a error")

extends CanvasLayer
## Interfície d'estat del personatge (estil art decó negre i daurat).
##
## Mostra nivell, barres de PV i XP, i punts disponibles. Amb la tecla C
## s'obre la pantalla del personatge, on es poden assignar els punts als
## atributs amb el ratolí i consultar la relació amb les faccions.
## Tecles de demostració: F6 guanya XP, F10 rep mal de Plom, F11 cura.

## Alçada dels avisos emergents, en fracció de la pantalla.
const FEEDBACK_Y := 0.27
const FEEDBACK_MODAL_Y := 0.045
const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const INK := Color(0.04, 0.04, 0.05)
const GOOD := Color(0.40, 0.75, 0.50)
## Estils de la cua de notificacions del HUD per tipus de missatge: icona,
## color i durada total (segons). Així danys, XP, objectes, missions i avisos
## del sistema es distingeixen d'un cop d'ull.
const FEEDBACK_STYLES := {
	"system": {"icon": "◆", "color": GOLD, "duration": 1.5},
	"damage": {"icon": "✖", "color": Color(0.92, 0.42, 0.36), "duration": 1.0},
	"xp": {"icon": "★", "color": Color(0.88, 0.78, 0.38), "duration": 1.5},
	"item": {"icon": "▣", "color": Color(0.50, 0.78, 0.62), "duration": 1.5},
	"quest": {"icon": "✦", "color": GOLD, "duration": 2.4},
	"reward": {"icon": "◈", "color": GOOD, "duration": 2.6},
	"warning": {"icon": "!", "color": Color(0.92, 0.58, 0.32), "duration": 2.4},
}
const CheatMenuScript := preload("res://scripts/cheat_menu.gd")
const FeedbackScreenScript := preload("res://scripts/feedback_screen.gd")
const DamageIndicatorScript := preload("res://scripts/damage_indicator.gd")
const NoteReaderScript := preload("res://scripts/note_reader.gd")
const SuccessionRegistryScript := preload("res://scripts/succession_registry.gd")
const QuickLootScript := preload("res://scripts/quick_loot.gd")
const TizaEffectsScript := preload("res://scripts/tiza_effects.gd")
const LocationRegistryScript := preload("res://scripts/locations/location_registry.gd")
const RewardNoticeScript := preload("res://scripts/reward_notice.gd")
const ProvincialMapDataScript := preload("res://scripts/provincial_map_data.gd")
const ZoneTitleScript := preload("res://scripts/zone_title_overlay.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const HotbarBarScript := preload("res://scripts/hotbar_bar.gd")

const HINT_KEYBOARD := "V: tot el HUD · Esc: pausa · I: inventari · J: missions · M: mapa · C: personatge · F8/F9: feedback · E: interactuar · 1-9: ranures ràpides · R: recarregar · G: llançar Quitapenas · Ctrl: ajupir · Botó dret: bloquejar/apuntar · Bloq Maj: llanterna"
const HINT_GAMEPAD := "Start: pausa · Back: inventari · RB: missions · LB: mapa · Y: interactuar · X: recarregar · A: saltar · B: ajupir · RT: atacar · LT: bloquejar/apuntar · L3: esprintar · R3: llançar · Creu: ranures 1-3/llanterna"
## Segons entre la mort i les opcions de mort: deixa acabar la caiguda.
const DEATH_FALL_TIME := 2.2
## Segons que es queda a la vista la missió quan canvia, i l'ajuda en començar.
const QUEST_TIME := 12.0
const HELP_TIME := 18.0
const HINT_PER_LINE := 7
## Espera curta quan una escena s'obre amb el jugador ja mort.
const DEATH_REOPEN_TIME := 0.6
## Crònica que acaba la partida: en tancar-la es torna al menú principal.
const GAME_OVER_CHRONICLE := &"final_guarda"
## Acció del botó PERSONATGE NOU de les opcions de mort.
const DEATH_ACTION_NEW := "personatge_nou"

var _level_label: Label
var _hp_label: Label
var _hp_bar: ProgressBar
var _xp_bar: ProgressBar
var _points_label: Label
var _vaines_label: Label
var _weight_label: Label
var _equip_label: Label
## Bales del carregador i de la motxilla (`12 | 40`). Amagat quan
## l'arma no fa servir carregador.
var _ammo_label: Label
## Resum de la protecció que aporta la roba (top, baix i armadura) equipada.
var _protection_label: Label
## Barra de les ranures ràpides 1-9 i el seu contenidor al HUD.
var _hotbar_bar
var _hotbar_box: VBoxContainer
## Cert mentre el jugador recarrega: el text del carregador ho indica.
var _reloading := false
var _inventory: InventoryScreen
var _note_reader = null
## Cert quan el lector de notes s'ha obert des de l'inventari per tornar-hi
## en tancar-se.
var _return_to_inventory_after_note := false
var _ending_open := false
var _dialogue: DialogueScreen
var _shop: ShopScreen
var _loot: LootScreen
var _quick_loot = null
var _crafting: CraftingScreen
var _lock_pick: LockPickScreen
## Què s'ha de fer si el pany que s'està forçant cedeix.
var _on_lock_opened := Callable()
var _terminal: TerminalScreen
var _vehicle: VehicleScreen
var _travel: TravelScreen
var _roadside: RoadsideScreen
var _pause: PauseMenu
var _quests: QuestScreen
var _map: MapScreen
var _creation: CharacterCreationScreen
var _character: CharacterScreen
var _cheats
var _feedback_screen
var _reward_notice
## Títol emergent de la zona (una vegada per escena i partida).
var _zone_title
var _zone_title_delay := 0.65
var _zone_title_done := false
var _quest_box: VBoxContainer
var _quest_label: Label
## Pista contextual del termini de la missió activa (sense hora exacta).
var _deadline_label: Label
## Waypoint de la missió seguida: adreça i distància fins a l'objectiu.
var _waypoint_label: Label
var _waypoint_tick := 0.0
var _map_discovery_tick := 0.0
## Recepta fixada al banc de fabricació (estat persistent a GameState).
var _pinned_label: Label
## Punt de mira i marca d'impacte.
var _crosshair: HudCrosshair
## Què es veu i quan.
var _view: HudVisibility
var _life_box: VBoxContainer
var _help_box: VBoxContainer
var _feedback: Label
var _feedback_icon: Label
var _feedback_kind := "system"
var _last_xp := 0
var _xp_ready := false
var _blur_rect: ColorRect
var _blur_mat: ShaderMaterial
var _blur_tween: Tween
## Intensitat del borrós de l'alcohol (0..1); el de la Tiza s'hi suma amb el
## màxim perquè tots dos efectes comparteixin el mateix shader.
var _alcohol_blur := 0.0
var _subtitle: Label
var _subtitle_tween: Tween
# Efecte de visió de mort (desenfocament + visió doble) durant l'agonia.
var _vision_layer: CanvasLayer
var _vision_rect: ColorRect
var _vision_material: ShaderMaterial
# Marcs que s'oculten durant la primera missió (es mostren amb el personatge nou).
var _xp_box: VBoxContainer
var _money_box: VBoxContainer
var _equip_box: VBoxContainer
## Rellotge del món (dia i hora) a la cantonada inferior dreta.
var _clock_label: Label
var _last_day_part := "?"
## Indicador discret de la llanterna encesa, a sobre del rellotge.
var _flashlight_label: Label
## Estat temporal de la Tiza (eufòria o baixada) i temps restant.
var _tiza_label: Label
var _last_tiza_phase: int = TizaEffectsScript.Phase.NONE
## Indicador d'estat furtiu (et veuen / ocult) mentre vas ajupit.
var _stealth_label: Label
## Text d'ajuda de controls; en build de release no mostra les tecles de prova.
var _hint_label: Label
## L'ajuda de tecles surt sola un cop per sessió; després, amb `show_hud`.
static var _help_seen := false
## Diàleg de mort: carregar l'última partida o crear un personatge nou.
var _death_dialog: ConfirmationDialog
## Segons que falten per obrir les opcions de mort (negatiu = no en marxa).
var _death_delay := -1.0
## Indicador de direcció del mal i vinyeta de salut baixa.
var _damage_indicator: Control
var _damage_layer: CanvasLayer
var _damage_mat: ShaderMaterial
var _damage_flash := 0.0
var _low_health_strength := 0.0
## Cua de missatges per no trepitjar-se entre ells.
var _feedback_queue: Array[String] = []
## Tipus (clau de FEEDBACK_STYLES) de cada missatge en cua, en paral·lel.
var _feedback_pending_kinds: Array[String] = []
var _feedback_active := false
## Temporitzador per comprovar si la Successió acaba d'activar-se quan el HUD
## ja és a l'escena (també cobreix el canvi d'escena després de marxar l'Alcalde).
var _succession_intro_tick := 0.0


func _ready() -> void:
	layer = 10
	add_to_group("hud")
	_build_hud()
	_zone_title = ZoneTitleScript.new()
	add_child(_zone_title)
	_view.add_block(&"zone", [_zone_title._box], func() -> bool: return true)
	_inventory = InventoryScreen.new()
	_inventory.closed.connect(_on_inventory_closed)
	_inventory.note_requested.connect(_on_inventory_note_requested)
	add_child(_inventory)
	_note_reader = NoteReaderScript.new()
	_note_reader.closed.connect(_on_note_closed)
	add_child(_note_reader)
	add_to_group("hud")
	_build_blur()
	_dialogue = DialogueScreen.new()
	add_child(_dialogue)
	_shop = ShopScreen.new()
	_shop.closed.connect(_on_shop_closed)
	add_child(_shop)
	_loot = LootScreen.new()
	_loot.closed.connect(_on_loot_closed)
	add_child(_loot)
	_quick_loot = QuickLootScript.new()
	_quick_loot.closed.connect(_on_quick_loot_closed)
	_quick_loot.full_interface_requested.connect(_on_quick_loot_full_interface)
	add_child(_quick_loot)
	_crafting = CraftingScreen.new()
	_crafting.closed.connect(_on_crafting_closed)
	add_child(_crafting)
	_lock_pick = LockPickScreen.new()
	_lock_pick.finished.connect(_on_lock_pick_finished)
	add_child(_lock_pick)
	_vehicle = VehicleScreen.new()
	_vehicle.closed.connect(_on_vehicle_closed)
	_vehicle.map_requested.connect(open_vehicle_map)
	_vehicle.trunk_requested.connect(func(vehicle: StringName) -> void: open_loot(VehicleTrunk.new(vehicle)))
	add_child(_vehicle)
	_travel = TravelScreen.new()
	_travel.arrived.connect(_on_journey_arrived)
	_travel.road_entered.connect(_on_road_entered)
	add_child(_travel)
	_roadside = RoadsideScreen.new()
	_roadside.closed.connect(_on_roadside_closed)
	_roadside.left.connect(leave_road)
	_roadside.trunk_requested.connect(_on_roadside_trunk)
	add_child(_roadside)
	_terminal = TerminalScreen.new()
	_terminal.closed.connect(_on_terminal_closed)
	add_child(_terminal)
	_pause = PauseMenu.new()
	add_child(_pause)
	_quests = QuestScreen.new()
	_quests.closed.connect(_on_quests_closed)
	add_child(_quests)
	_map = MapScreen.new()
	_map.closed.connect(_on_map_closed)
	_map.journey_started.connect(_on_journey_started)
	add_child(_map)
	_character = CharacterScreen.new()
	_character.closed.connect(_on_character_closed)
	add_child(_character)
	_cheats = CheatMenuScript.new()
	_cheats.closed.connect(_on_cheats_closed)
	add_child(_cheats)
	_feedback_screen = FeedbackScreenScript.new()
	_feedback_screen.name = "Feedback"
	_feedback_screen.closed.connect(_on_feedback_closed)
	add_child(_feedback_screen)
	_creation = CharacterCreationScreen.new()
	_creation.character_created.connect(_on_character_created)
	_creation.cancelled.connect(_on_creation_cancelled)
	add_child(_creation)
	_reward_notice = RewardNoticeScript.new()
	_reward_notice.name = "AvisRecepcio"
	add_child(_reward_notice)
	_build_death_vision()
	_build_death_dialog()
	_build_damage_feedback()
	# La barra de vida ha de quedar per sobre de les pantalles (l'inventari té
	# un fosc a tota la pantalla): si no, des de l'inventari no es veu quants
	# PV falten per curar-se. El bloc és `MOUSE_FILTER_IGNORE`, no roba clics.
	if _life_box != null:
		move_child(_life_box, get_child_count() - 1)
	_connect_state()
	_connect_dialogue_rewards()
	_connect_epilogue()
	_connect_clock()
	_connect_shop()
	_connect_focus_pause()
	if not ControlBindings.device_changed.is_connected(_on_device_changed):
		ControlBindings.device_changed.connect(_on_device_changed)
	_refresh_all()
	_refresh_hint_label()
	if not _help_seen:
		_help_seen = true
		_view.wake(&"help", HELP_TIME)
	_warn_recovered_save()


## Avisa que la partida carregada surt de la còpia de seguretat.
func _warn_recovered_save() -> void:
	if not SaveGame.recovered_from_backup:
		return
	SaveGame.recovered_from_backup = false
	_feedback_text("PARTIDA MALMESA · S'ha recuperat la còpia anterior", "warning")


func _process(delta: float) -> void:
	_tick_death(delta)
	_try_open_pending_epilogue()
	_tick_zone_title(delta)
	_refresh_tiza_visuals()
	_succession_intro_tick += delta
	if _succession_intro_tick >= 0.8:
		_succession_intro_tick = 0.0
		_maybe_show_succession_intro()
	_waypoint_tick -= delta
	if _waypoint_tick <= 0.0:
		_waypoint_tick = 0.15
		_refresh_waypoint()
	_map_discovery_tick -= delta
	if _map_discovery_tick <= 0.0:
		_map_discovery_tick = 0.25
		_update_map_discovery()
	if _damage_mat == null:
		return
	if _damage_flash > 0.0:
		_damage_flash = maxf(0.0, _damage_flash - delta * 1.9)
	var strength := 0.0
	if GameSettings.damage_vignette:
		strength = maxf(_low_health_strength, _damage_flash)
	_damage_mat.set_shader_parameter("strength", strength)
	_damage_layer.visible = strength > 0.005


## Marca com a explorada la zona del mapa local on és el jugador. El mapa [M]
## ensenya en silueta amb «?» les zones que encara no s'han visitat.
func _update_map_discovery() -> void:
	var tree := get_tree()
	if tree == null or tree.current_scene == null:
		return
	var player := tree.get_first_node_in_group("player") as Node3D
	if player == null:
		return
	var map_id := MapScreen.map_id_for_scene(tree.current_scene.scene_file_path)
	if map_id.is_empty() or not MapScreen.MAPS.has(map_id):
		return
	var floor_idx := MapScreen.floor_for_map_y(map_id, player.global_position.y)
	GameState.discover_map_room_at(
		map_id, floor_idx, player.global_position.x, player.global_position.z)


## Torna a ensenyar el nom del lloc: s'ha entrat en un altre districte caminant.
func announce_zone() -> void:
	_zone_title_done = false
	_zone_title_delay = 0.4


func _tick_zone_title(delta: float) -> void:
	if _zone_title_done or _zone_title == null:
		return
	# Surt just després que la cortina de càrrega s'hagi retirat.
	_zone_title_delay -= delta
	if _zone_title_delay > 0.0:
		return
	var tree := get_tree()
	if tree == null or tree.current_scene == null:
		return
	_zone_title_done = true
	var path := tree.current_scene.scene_file_path
	if path.is_empty():
		return
	_zone_title.try_show_scene(path, GameState.current_house)


func _unhandled_input(event: InputEvent) -> void:
	# Amb la creació de personatge oberta, tota l'entrada va a la pantalla
	# (nom, botons): no es poden obrir inventari, missions, mapa ni pausa.
	if _creation != null and _creation.visible:
		return
	# Mort, l'únic que es pot obrir són les opcions de mort.
	if GameState.is_dead():
		return
	if event is InputEventKey and event.pressed and event.echo:
		return
	# Les accions d'interfície són les mateixes per a teclat i comandament.
	if event.is_action_pressed("toggle_inventory"):
		_toggle_inventory()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("toggle_quests"):
		_toggle_quests()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("toggle_map"):
		_toggle_map()
		get_viewport().set_input_as_handled()
		return
	# Tecla C (KEY_C) i Tab: acció remapejable `toggle_character`.
	if event.is_action_pressed("toggle_character"):
		_toggle_character()
		get_viewport().set_input_as_handled()
		return
	# [F8]/[F9]: pantalla de feedback cap al hub local (no és trampa: sense efecte al joc).
	if event.is_action_pressed("toggle_feedback"):
		_toggle_feedback()
		get_viewport().set_input_as_handled()
		return
	# Només en prémer (no en deixar anar): F1 és un commutador d'obertura i tancament.
	if event is InputEventKey and (event as InputEventKey).pressed \
			and (event as InputEventKey).keycode == KEY_F1:
		if not _debug_keys_enabled():
			return
		_toggle_cheats()
		get_viewport().set_input_as_handled()
		return
	# Mentre una pantalla modal és oberta, el jugador no controla el ratolí
	# ni es mou; la resta de tecles es deixen de banda.
	if GameState.modal_open:
		return
	# Mirant per la mira, la creu del comandament canvia els augments (`ScopeView`).
	if HudCrosshair.scoped and event is InputEventJoypadButton \
			and (event.is_action("scope_zoom_in") or event.is_action("scope_zoom_out")):
		return
	for slot in range(1, GameState.HOTBAR_SLOTS + 1):
		if event.is_action_pressed(StringName("hotbar_%d" % slot)):
			_use_hotbar(slot)
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("pause"):
		_pause.open()
		get_viewport().set_input_as_handled()
		return
	# Tecles de prova: només existeixen en builds de desenvolupament.
	if event is InputEventKey:
		match (event as InputEventKey).keycode:
			KEY_F6:
				if not _debug_keys_enabled():
					return
				GameState.gain_xp(120)
			KEY_F10:
				if not _debug_keys_enabled():
					return
				var d := GameState.take_damage(Attribute.PLOM, 30.0)
				_feedback_text("-%d PV (Plom)" % roundi(d), "damage")
			KEY_F11:
				if not _debug_keys_enabled():
					return
				var h := GameState.heal(40.0)
				_feedback_text("+" + str(roundi(h)) + " PV", "item")
			KEY_F7:
				if not _debug_keys_enabled():
					return
				_give_starter_kit()


## Les tecles de prova (F1, F6, F7, F10 i F11) només existeixen en builds de
## desenvolupament. En release no s'han de poder descobrir per accident.
func _debug_keys_enabled() -> bool:
	return OS.is_debug_build()


## Demostració de l'inventari: dóna un pack d'objectes i unes Vaines.
func _give_starter_kit() -> void:
	GameState.add_item(ItemDB.pistola_plom(), 1)
	GameState.add_item(ItemDB.banda_medicinal(), 5)
	GameState.add_item(ItemDB.municio_plom(), 40)
	GameState.add_item(ItemDB.kit_reparacio(), 2)
	GameState.add_item(ItemDB.quitapenas(), 2)
	GameState.add_vaines(250)
	_feedback_text("PACK D'OBJECTES: +250 VAINES")


## Usa una ranura ràpida (1-9): equipa l'arma o gasta el consumible assignat.
## El canvi d'arma correcte no mostra cap toast central (el marc EQUIPAT i el
## model ja ho reflecteixen); usar un consumible sí que en mostra el resultat.
func _use_hotbar(slot: int) -> void:
	var result := GameState.use_hotbar(slot)
	if not bool(result.get("ok", false)):
		_feedback_text(String(result.get("reason", "No s'ha pogut usar.")))
		return
	var kind := String(result.get("kind", ""))
	if kind == "weapon":
		return
	var healed := float(result.get("healed", 0.0))
	if healed > 0.0:
		_feedback_text("%s  +%d PV" % [
			String(result.get("name", "Objecte")), roundi(healed),
		], "item")
	elif kind == "consumable":
		_feedback_text(String(result.get("name", "Objecte")), "item")


# --- Modals -------------------------------------------------------------------

## Obre una pantalla modal si no n'hi ha cap altra oberta. Retorna cert si
## s'ha obert. Totes les pantalles del HUD passen per aquí perquè no es puguin
## apilar (inventari sobre botiga, etc.). `opener` és per a les que necessiten
## saber què obren; si no n'hi ha, es crida `open()`.
func _open_modal(owner: StringName, screen, opener := Callable()) -> bool:
	if screen == null or GameState.modal_open:
		return false
	if _quick_loot != null and _quick_loot.is_open():
		_quick_loot.close(false)
	GameState.push_modal(owner)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if opener.is_valid():
		opener.call()
	else:
		screen.open()
	return true


## Tanca la pantalla indicada i allibera el seu propietari de la pila. El
## cursor només es recaptura quan no queda cap altre modal obert.
func _close_modal(owner: StringName, screen) -> void:
	if screen != null:
		screen.visible = false
	GameState.pop_modal(owner)
	if not GameState.modal_open:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# --- Personatge (C) ------------------------------------------------------------

## Obre o tanca la pantalla del personatge (atributs i faccions).
func _toggle_character() -> void:
	if _character == null or GameState.first_mission:
		return
	if _character.visible:
		_on_character_closed()
	else:
		_open_modal(&"character", _character)


func _on_character_closed() -> void:
	_close_modal(&"character", _character)


# --- Inventari -----------------------------------------------------------------

func _toggle_inventory() -> void:
	if _inventory.visible:
		_on_inventory_closed()
	else:
		_open_modal(&"inventory", _inventory)


func _on_inventory_closed() -> void:
	_close_modal(&"inventory", _inventory)


# --- Lector de notes ------------------------------------------------------------

## Obre una nota o document amb el lector reusable. Retorna cert si s'ha obert.
func open_note(title: String, body: String) -> bool:
	if _note_reader == null or GameState.modal_open:
		return false
	if not _note_reader.has_method("set_document") or not _note_reader.has_method("open"):
		return false
	_return_to_inventory_after_note = false
	_note_reader.set_document(title, body)
	return _open_modal(&"note", _note_reader)


## Una nota llegible seleccionada a l'inventari: tanca l'inventari, obre el
## lector i, en tancar-lo, torna a l'inventari on érem.
func _on_inventory_note_requested(def: ItemDef) -> void:
	if _note_reader == null or def == null or not def.is_readable():
		return
	_on_inventory_closed()
	_return_to_inventory_after_note = true
	_note_reader.set_document(def.display_name, def.description)
	if not _open_modal(&"note", _note_reader):
		_return_to_inventory_after_note = false
		_open_modal(&"inventory", _inventory)
		return
	TravelDiscovery.read_document(def)


func _on_note_closed() -> void:
	_close_modal(&"note", _note_reader)
	if _ending_open:
		# El final de la Guàrdia acaba la partida: després d'això no hi ha món on tornar.
		_ending_open = false
		_on_death_main_menu()
		return
	if _return_to_inventory_after_note:
		_return_to_inventory_after_note = false
		_open_modal(&"inventory", _inventory)


# --- Missions ------------------------------------------------------------------

func _toggle_quests() -> void:
	if _quests.visible:
		_on_quests_closed()
	else:
		_open_modal(&"quests", _quests)


func _on_quests_closed() -> void:
	_close_modal(&"quests", _quests)


# --- Mapa ---------------------------------------------------------------------

func _toggle_map() -> void:
	if _map.visible:
		_on_map_closed()
	else:
		_open_modal(&"map", _map)


## Mapa global obert des d'una porta de camí (`city_gate.gd`).
func open_travel_map() -> void:
	_open_modal(&"map", _map, _map.open_travel)


## Mapa provincial amb un destí ja triat: l'obre la carretera que hi porta a peu.
func open_road_map(to_id: StringName) -> void:
	_open_modal(&"map", _map, _map.open_road.bind(to_id))


## Mapa global per triar destí, obert des del diàleg d'un traginer.
func _open_caravan_map() -> void:
	_open_modal(&"map", _map, _map.open_caravan)


## Mapa global amb l'altra punta de la línia, obert des del tren (`TrainCar`).
func open_train_map() -> void:
	_open_modal(&"map", _map, _map.open_train)


## Mapa global per triar destí amb un vehicle (`VehicleScreen`).
func open_vehicle_map(vehicle: StringName) -> void:
	_open_modal(&"map", _map, _map.open_vehicle.bind(vehicle))


## Panell d'un vehicle aparcat (la crida `ParkedVehicle`).
func open_vehicle(vehicle: StringName) -> void:
	_open_modal(&"vehicle", _vehicle, _vehicle.open_for.bind(vehicle))


func _on_vehicle_closed() -> void:
	_close_modal(&"vehicle", _vehicle)
	SaveGame.request_autosave(0.5)


func _on_map_closed() -> void:
	_close_modal(&"map", _map)


func _on_journey_started(journey: Journey) -> void:
	if journey.instant:
		_on_journey_arrived(journey)
	else:
		_open_modal(&"travel", _travel, _travel.open_for.bind(journey))


## La pantalla de viatge es queda a la vista fins que la tapa la de càrrega.
func _on_journey_arrived(journey: Journey) -> void:
	# Cap altra pantalla no s'ha d'obrir mentre es canvia d'escena.
	GameState.modal_open = true
	LoadingScreen.change_scene_to(String(journey.result["scene_path"]), String(journey.result["title"]))


## Un esdeveniment del camí porta a una escena de carretera: es deixa el viatge a mitges i s'hi entra.
func _on_road_entered(journey: Journey) -> void:
	GameState.modal_open = true
	LoadingScreen.change_scene_to(SceneTransitions.scene_path("carretera"),
		String(TravelEvents.all()[journey.road["event"]]["title"]))


## Panell de la vora de la carretera (`road_scene.gd`).
func open_roadside(free: bool) -> void:
	_open_modal(&"roadside", _roadside, _roadside.open_for.bind(free))


func _on_roadside_closed() -> void:
	_close_modal(&"roadside", _roadside)


func _on_roadside_trunk(vehicle: StringName) -> void:
	_on_roadside_closed()
	open_loot(VehicleTrunk.new(vehicle))


## Deixa l'escena de carretera i continua el viatge. `exit` és una de les sortides de `Journey.EXITS`.
func leave_road(exit: String) -> void:
	if _roadside.visible:
		_on_roadside_closed()
	_open_modal(&"travel", _travel, _travel.resume.bind(GameState.road.journey, exit))


# --- Trampes (F1) -------------------------------------------------------------

func _toggle_cheats() -> void:
	if _cheats.visible:
		_on_cheats_closed()
	else:
		_open_modal(&"cheats", _cheats)


func _on_cheats_closed() -> void:
	_close_modal(&"cheats", _cheats)


# --- Feedback (F8)/(F9) --------------------------------------------------------------

func _toggle_feedback() -> void:
	# Com amb _character: si la pantalla no s'ha arribat a crear (p. ex. un
	# error abans a _ready), la tecla no ha de fer saltar un error sobre un nul.
	if _feedback_screen == null:
		return
	if _feedback_screen.visible:
		_on_feedback_closed()
	else:
		_open_modal(&"feedback", _feedback_screen)


func _on_feedback_closed() -> void:
	_close_modal(&"feedback", _feedback_screen)


# --- Botiga (compra i venda) -----------------------------------------------------

func _connect_shop() -> void:
	if DialogueManager.has_signal("shop_requested") \
			and not DialogueManager.shop_requested.is_connected(_on_shop_requested):
		DialogueManager.shop_requested.connect(_on_shop_requested)
	if not DialogueManager.caravan_requested.is_connected(_open_caravan_map):
		DialogueManager.caravan_requested.connect(_open_caravan_map)


# --- Epíleg de Successió ------------------------------------------------------

func _connect_epilogue() -> void:
	if DialogueManager.has_signal("epilogue_requested") \
			and not DialogueManager.epilogue_requested.is_connected(_on_epilogue_requested):
		DialogueManager.epilogue_requested.connect(_on_epilogue_requested)


## Un diàleg final de Successió (o el venciment del termini) demana mostrar la
## crònica del nou govern. S'obre amb el lector de documents quan no hi ha cap
## altre modal obert.
func _on_epilogue_requested(_epilogue_id: StringName) -> void:
	_try_open_pending_epilogue()


## La crònica pendent viu a `DialogueManager`: si el termini venç mentre el jugador viatja, l'obre el HUD
## de l'escena on arriba.
func _try_open_pending_epilogue() -> void:
	var id := DialogueManager.pending_chronicle()
	# En acabar de carregar, `LoadingScreen` buida la pila de modals: la nota quedaria oberta amb el joc en marxa.
	if id == &"" or GameState.modal_open or LoadingScreen.is_loading():
		return
	var title: String = SuccessionRegistryScript.epilogue_title(id)
	var here := GameState.current_provincial_location()
	var away := here != &"" and here != ProvincialMapDataScript.LOCATION_RASO
	var body: String = SuccessionRegistryScript.epilogue_full_body(id, DialogueManager.flags, away)
	if title.is_empty() or open_note(title, body):
		DialogueManager.clear_pending_chronicle()
		_ending_open = id == GAME_OVER_CHRONICLE


## El diàleg d'un venedor demana obrir la botiga: el diàleg ja s'ha tancat i
## ara la botiga passa a ser l'únic modal obert.
func _on_shop_requested(vendor_id: StringName) -> void:
	if _shop == null or GameState.modal_open:
		return
	if ShopManager.refuses(vendor_id):
		show_feedback("NO ET VOL VENDRE RES")
		return
	GameState.push_modal(&"shop")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_shop.open(vendor_id)


func _on_shop_closed() -> void:
	_close_modal(&"shop", _shop)
	SaveGame.request_autosave(0.5)


## Obre la pantalla de botí d'un contenidor o cadàver. Retorna cert si s'ha
## obert (no n'hi ha prou que existeixi el modal: ha d'estar lliure).
func open_loot(source: Object) -> bool:
	if source == null:
		return false
	return open_loot_group([source])


## Obre la pantalla de botí amb un grup de contenidors/cadàvers propers; cada
## font surt en una secció separada amb el seu nom.
func open_loot_group(sources: Array) -> bool:
	if _loot == null or sources.is_empty() or GameState.modal_open:
		return false
	var valid: Array = []
	for s in sources:
		if s != null and is_instance_valid(s):
			valid.append(s)
	if valid.is_empty():
		return false
	if _quick_loot != null and _quick_loot.is_open():
		_quick_loot.close(false)
	GameState.push_modal(&"loot")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if valid.size() == 1 and _loot.has_method("open_for"):
		_loot.open_for(valid[0])
	else:
		_loot.open_for_group(valid)
	return true


func _on_loot_closed() -> void:
	_close_modal(&"loot", _loot)
	SaveGame.request_autosave(0.5)


## Obre la llista ràpida de botí (estil Fallout 4) d'un contenidor o cadàver,
## sense pantalla modal ni aturar el joc.
func open_quick_loot(source: Object) -> bool:
	if source == null:
		return false
	return open_quick_loot_group([source])


## Obre la llista ràpida per a un grup de contenidors/cadàvers propers.
func open_quick_loot_group(sources: Array) -> bool:
	if _quick_loot == null or sources.is_empty() or GameState.modal_open:
		return false
	var valid: Array = []
	for s in sources:
		if s != null and is_instance_valid(s):
			valid.append(s)
	if valid.is_empty():
		return false
	_quick_loot.open_for_group(valid)
	return true


## El jugador ha demanat la interfície completa ([Tab]) des de la llista ràpida.
func _on_quick_loot_full_interface(sources: Array) -> void:
	if _loot == null or GameState.modal_open:
		return
	if not open_loot_group(sources):
		if not GameState.modal_open:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_quick_loot_closed() -> void:
	if not GameState.modal_open and _quick_loot != null and not _quick_loot.is_open():
		SaveGame.request_autosave(0.5)


# --- Banc de fabricació -------------------------------------------------------

## Obre la pantalla del banc de fabricació (la crida el banc de la gasolinera
## quan el jugador hi interactua amb [E]).
func open_crafting() -> void:
	if _crafting == null:
		return
	_open_modal(&"crafting", _crafting)


func _on_crafting_closed() -> void:
	_close_modal(&"crafting", _crafting)
	SaveGame.request_autosave(0.5)


## Obre el minijoc de forçar un pany. `on_opened` es crida si cedeix.
func open_lock_pick(lock: DoorLock, on_opened: Callable) -> bool:
	if not _open_modal(&"lock_pick", _lock_pick, _lock_pick.open_for.bind(lock)):
		return false
	_on_lock_opened = on_opened
	return true


func _on_lock_pick_finished(opened: bool) -> void:
	_close_modal(&"lock_pick", _lock_pick)
	if opened and _on_lock_opened.is_valid():
		_on_lock_opened.call()
	SaveGame.request_autosave(0.5)


# --- Ordinadors ----------------------------------------------------------------

## Obre la pantalla retro d'un ordinador (la crida `ComputerTerminal`).
func open_terminal(terminal: ComputerTerminal) -> bool:
	if _terminal == null or GameState.modal_open:
		return false
	_terminal.set_terminal(terminal)
	return _open_modal(&"terminal", _terminal)


func _on_terminal_closed() -> void:
	_close_modal(&"terminal", _terminal)
	SaveGame.request_autosave(0.5)


# --- Mort i creació de personatge ----------------------------------------------

## Crea la capa que distorsiona la visió (desenfocament, visió doble i pèrdua de
## color) mentre el jugador s'està morint. Va en una capa per sota del HUD perquè
## la interfície es mantingui nítida.
func _build_death_vision() -> void:
	_vision_layer = CanvasLayer.new()
	_vision_layer.name = "VisioMort"
	_vision_layer.layer = 9
	_vision_layer.visible = false
	add_child(_vision_layer)

	var copy := BackBufferCopy.new()
	copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	_vision_layer.add_child(copy)

	_vision_rect = ColorRect.new()
	_vision_rect.name = "Distorsio"
	_vision_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vision_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vision_material = ShaderMaterial.new()
	_vision_material.shader = load("res://shaders/death_vision.gdshader")
	_vision_material.set_shader_parameter("strength", 0.0)
	_vision_rect.material = _vision_material
	_vision_layer.add_child(_vision_rect)


## Crea la vinyeta de salut baixa (capa 8, sota el HUD) i l'indicador de direcció
## del mal, que viu al mateix HUD.
func _build_damage_feedback() -> void:
	_damage_layer = CanvasLayer.new()
	_damage_layer.name = "VinyetaMal"
	_damage_layer.layer = 8
	_damage_layer.visible = false
	add_child(_damage_layer)
	var rect := ColorRect.new()
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_damage_mat = ShaderMaterial.new()
	_damage_mat.shader = load("res://shaders/damage_vignette.gdshader")
	_damage_mat.set_shader_parameter("strength", 0.0)
	rect.material = _damage_mat
	_damage_layer.add_child(rect)

	_damage_indicator = DamageIndicatorScript.new()
	_damage_indicator.name = "IndicadorMal"
	add_child(_damage_indicator)


## Ajusta la intensitat de la visió de mort (0 = nítida, 1 = agonia total).
func set_death_vision(strength: float) -> void:
	if _vision_layer == null:
		return
	var s := clampf(strength, 0.0, 1.0)
	_vision_layer.visible = s > 0.01
	if _vision_material != null:
		_vision_material.set_shader_parameter("strength", s)


## En obrir la creació de personatge, la visió torna a ser nítida.
func _clear_death_vision() -> void:
	set_death_vision(0.0)


## En morir el jugador, esperem que acabi l'animació de caiguda i obrim les
## opcions de mort: carregar l'última partida o crear un personatge nou.
func _on_player_died() -> void:
	if _creation == null or _creation.visible:
		return
	_play_ui("death")
	_death_delay = DEATH_FALL_TIME


## Obre les opcions de mort quan toca. Es comprova a cada fotograma i no amb un
## temporitzador lligat a l'escena: si el jugador mor just quan en canvia, el
## HUD de l'escena nova també el troba mort i l'hi mostra.
func _tick_death(delta: float) -> void:
	if not GameState.is_dead():
		_death_delay = -1.0
		return
	if _creation.visible or _death_dialog.visible or LoadingScreen.is_loading():
		return
	if _death_delay < 0.0:
		_death_delay = DEATH_REOPEN_TIME
	_death_delay -= delta
	if _death_delay <= 0.0:
		_death_delay = -1.0
		_open_death_flow()


func _open_death_flow() -> void:
	# Morir forma part de la introducció: després sempre ve el personatge nou.
	if GameState.first_mission:
		_open_character_creation()
	else:
		_open_death_options()


func _build_death_dialog() -> void:
	_death_dialog = ConfirmationDialog.new()
	_death_dialog.name = "OpcionsMort"
	_death_dialog.title = "HAS MORT"
	_death_dialog.dialog_text = "Pots carregar l'última partida o crear un personatge nou."
	_death_dialog.ok_button_text = "CARREGAR ÚLTIMA PARTIDA"
	# Esc i la creu de la finestra compten com a cancel·lar: porten al menú
	# principal, mai a començar de zero.
	_death_dialog.cancel_button_text = "MENÚ PRINCIPAL"
	_death_dialog.add_button("PERSONATGE NOU", false, DEATH_ACTION_NEW)
	_death_dialog.confirmed.connect(_on_death_load)
	_death_dialog.canceled.connect(_on_death_main_menu)
	_death_dialog.custom_action.connect(_on_death_custom_action)
	add_child(_death_dialog)


func _open_death_options() -> void:
	if _death_dialog == null or _death_dialog.visible:
		return
	GameState.push_modal(&"death")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_death_dialog.get_ok_button().disabled = not SaveGame.has_any_save()
	_death_dialog.popup_centered()


func _on_death_load() -> void:
	GameState.pop_modal(&"death")
	# Si la càrrega falla, `_tick_death` torna a mostrar les opcions.
	SaveGame.load_latest_game()


func _on_death_custom_action(action: StringName) -> void:
	if action != StringName(DEATH_ACTION_NEW):
		return
	_death_dialog.hide()
	GameState.pop_modal(&"death")
	_open_character_creation(true)


## Surt al menú principal. No es desa res: un mort no té partida per guardar.
func _on_death_main_menu() -> void:
	GameState.clear_modals()
	_clear_death_vision()
	var radio := get_node_or_null("/root/Radio")
	if radio != null and radio.has_method("stop"):
		radio.stop()
	get_tree().change_scene_to_file(LocationRegistryScript.MAIN_MENU_SCENE)


## Torna de la creació de personatge a les opcions de mort.
func _on_creation_cancelled() -> void:
	_creation.visible = false
	GameState.clear_modals()
	_open_death_options()


func _open_character_creation(cancellable := false) -> void:
	if _creation.visible:
		return
	_clear_death_vision()
	GameState.clear_modals()
	GameState.push_modal(&"creation")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# A la introducció no es pot cancel·lar: cal crear el personatge per continuar.
	_creation.cancellable = cancellable
	_creation.open()


## El jugador ha confirmat el personatge nou després de morir a la introducció:
## comença el joc principal (escena `game.tscn`) amb els sistemes d'RPG actius.
func _on_character_created(character: Dictionary) -> void:
	var new_name := String(character.get("name", ""))
	var gender := StringName(character.get("gender", GameState.GENDER_MALE))
	var allocations: Dictionary = character.get("attributes", {})
	var talent := StringName(character.get("talent", &""))
	var origin := StringName(character.get("origin", &""))
	var appearance: Dictionary = character.get("appearance", {})
	_creation.visible = false
	_creation.cancellable = false
	GameState.start_new_character(new_name, gender, allocations, origin, talent, appearance)
	GameState.first_mission = false
	GameState.clear_modals()
	# La introducció és una missió separada: no se n'hereten flags ni missions.
	DialogueManager.flags.clear()
	QuestManager.load_quests()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().change_scene_to_file(SceneTransitionsScript.scene_path("hospital"))


# --- Focus de la finestra -----------------------------------------------------

## Pausa el joc quan la finestra perd el focus (configurable a les opcions).
## Així no es continua rebent mal o consumint temps mentre el jugador no hi és.
func _connect_focus_pause() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var win := get_window()
	if win != null and not win.focus_exited.is_connected(_on_window_focus_exited):
		win.focus_exited.connect(_on_window_focus_exited)


func _on_window_focus_exited() -> void:
	if not GameSettings.pause_on_focus_loss:
		return
	if not is_inside_tree() or get_tree().paused:
		return
	if GameState.modal_open:
		return
	if _creation != null and _creation.visible:
		return
	if _quick_loot != null and _quick_loot.is_open():
		_quick_loot.close(false)
	if _pause != null:
		_pause.open()


## Tracker de la missió activa: nom + progrés. Si la missió té molts objectius
## (més de 5), només es mostra un comptador (fet/total) per no ocupar tota la
## pantalla; altrament es mostra el primer objectiu pendent.
func _refresh_quest_tracker() -> void:
	if _quest_label == null:
		return
	_refresh_deadline_hint()
	_wake_if_changed(_quest_label, _quest_text(), &"quest", QUEST_TIME)


func _quest_text() -> String:
	var qid: StringName = QuestManager.get_active_quest()
	if qid.is_empty():
		# Si una missió ja està resolta però la recompensa no s'ha cobrat,
		# el HUD recorda amb qui cal parlar per rebre-la.
		var unclaimed: Array = QuestManager.get_pending_rewards()
		if unclaimed.is_empty():
			return ""
		var giver: String = QuestManager.reward_giver_name(unclaimed[0])
		return "RECOMPENSA PENDENT" if giver.is_empty() \
			else "RECOMPENSA PENDENT: parla amb %s" % giver
	var line := QuestManager.quest_name(qid).to_upper()
	var objs := QuestManager.get_objectives(qid)
	var visible: Array = []
	for obj in objs:
		var oid := String(obj.get("id", ""))
		if QuestManager.objective_visible(qid, oid):
			visible.append(obj)
	var pending: Array = []
	for obj in visible:
		var oid := String(obj.get("id", ""))
		if QuestManager.objective_progress(qid, oid) < QuestManager.objective_required(qid, oid):
			pending.append(obj)
	if visible.size() > 5:
		line += "  (%d/%d)" % [visible.size() - pending.size(), visible.size()]
	elif pending.size() <= 4:
		# Poques passes pendents: es mostren totes (amb els opcionals marcats),
		# perquè el jugador vegi el camí complet d'un cop d'ull.
		var parts: Array[String] = []
		for obj in pending:
			var oid := String(obj.get("id", ""))
			var req := QuestManager.objective_required(qid, oid)
			var prog := QuestManager.objective_progress(qid, oid)
			var part := String(obj.get("description", ""))
			if QuestManager.objective_optional(qid, oid):
				part += " (opcional)"
			if req > 1:
				part += " (%d/%d)" % [prog, req]
			parts.append(part)
		if not parts.is_empty():
			line += "\n·  " + "\n·  ".join(parts)
	elif not pending.is_empty():
		var first: Dictionary = pending[0] as Dictionary
		var oid := String(first.get("id", ""))
		line += "\n·  " + String(first.get("description", "")) + " (%d/%d)" % [
			QuestManager.objective_progress(qid, oid),
			QuestManager.objective_required(qid, oid),
		]
	return line


## Mostra una pista contextual del termini de la missió activa, sense l'hora
## exacta (p. ex. «Queden pocs dies» o «Queda molt poc temps»).
func _refresh_deadline_hint() -> void:
	if _deadline_label == null:
		return
	var qid: StringName = QuestManager.get_active_quest()
	if qid.is_empty():
		_deadline_label.text = ""
		return
	var hint: String = String(QuestManager.call("deadline_hint", qid))
	if hint.is_empty():
		_deadline_label.text = ""
		return
	_deadline_label.text = hint
	var remaining := QuestManager.deadline_remaining_days(qid)
	var urgent := remaining >= 0 and remaining <= 1
	_deadline_label.add_theme_color_override(
		"font_color", Color(0.92, 0.58, 0.32) if urgent else GOLD_DIM
	)


## Waypoint de la missió seguida: fletxa cap al següent pas del camí. Si
## l'objectiu és en una altra planta o escena, el primer pas és l'escala, la
## porta o el portal que hi porta (calculat per `QuestWaypoints.guidance_for`),
## amb la distància fins a aquell pas; quan ja hi som, apunta a l'objectiu.
func _refresh_waypoint() -> void:
	if _waypoint_label == null or not is_inside_tree():
		return
	var qid: StringName = QuestManager.get_active_quest()
	var wp := QuestWaypoints.primary_for(qid, QuestManager)
	if wp.is_empty():
		_waypoint_label.text = ""
		return
	var label := String(wp.get("label", "Objectiu"))
	var current_map := ""
	var tree := get_tree()
	if tree != null and tree.current_scene != null:
		current_map = MapScreen.map_id_for_scene(tree.current_scene.scene_file_path)
	var player: Node3D = null
	if tree != null:
		player = tree.get_first_node_in_group("player") as Node3D
	if current_map.is_empty() or player == null:
		_waypoint_label.text = "◆ %s" % label
		return
	var current_floor := MapScreen.floor_for_map_y(current_map, player.global_position.y)
	var step := QuestWaypoints.guidance_for(
		wp, current_map, current_floor,
		player.global_position.x, player.global_position.z
	)
	if step.is_empty():
		_waypoint_label.text = "◆ %s" % label
		return
	var info := QuestWaypoints.relative_direction(
		player.global_position.x,
		player.global_position.z,
		player.rotation.y,
		float(step.get("x", 0.0)),
		float(step.get("z", 0.0))
	)
	var arrow := String(info.get("arrow", "↑"))
	var distance := QuestWaypoints.format_distance(float(info.get("distance", 0.0)))
	if String(step.get("kind", "objective")) == "objective":
		_waypoint_label.text = "◆ %s  %s %s" % [label, arrow, distance]
		return
	var step_label := String(step.get("label", ""))
	_waypoint_label.text = "◆ %s · %s  %s %s" % [label, step_label, arrow, distance]


func _on_device_changed(_device: StringName) -> void:
	_refresh_hint_label()


func _refresh_hint_label() -> void:
	if _hint_label == null:
		return
	var text := HINT_GAMEPAD if ControlBindings.is_gamepad() else HINT_KEYBOARD
	if _debug_keys_enabled():
		text += " · F1: trampes · F6: XP · F10: mal · F11: cura"
	# Línies de tantes tecles com `HINT_PER_LINE`: el salt no parteix cap parella.
	var keys := text.split(" · ")
	var lines: Array[String] = []
	for i in range(0, keys.size(), HINT_PER_LINE):
		lines.append(" · ".join(keys.slice(i, i + HINT_PER_LINE)))
	_hint_label.text = "\n".join(lines)


func _on_pinned_recipe_changed(_recipe_id: StringName) -> void:
	_refresh_pinned_recipe()


## Mostra al HUD la recepta fixada al banc amb el seu estat de materials.
func _refresh_pinned_recipe() -> void:
	if _pinned_label == null:
		return
	var recipe_id := GameState.pinned_recipe
	if recipe_id.is_empty() or Crafting.recipe(recipe_id).is_empty():
		_pinned_label.visible = false
		_pinned_label.text = ""
		return
	var out := Crafting.recipe_output(recipe_id)
	var summary := Crafting.recipe_status_summary(recipe_id)
	_pinned_label.visible = true
	_wake_if_changed(_pinned_label, "★ RECEPTA: %s · %s" % [
		out.display_name if out != null else String(recipe_id), summary,
	], &"quest")
	_pinned_label.add_theme_color_override(
		"font_color", GOOD if summary == "A punt" else GOLD_DIM
	)


# --- Construcció de la interfície -------------------------------------------

func _build_hud() -> void:
	HudLayout.build(self)
	_refresh_hint_label()
	add_child(SoundCues.new())
	GameSettings.settings_changed.connect(_apply_accessibility)
	_apply_accessibility.call_deferred()


func _build_blur() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	_blur_rect = ColorRect.new()
	_blur_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_blur_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_blur_mat = ShaderMaterial.new()
	_blur_mat.shader = load("res://shaders/blur.gdshader")
	_blur_rect.material = _blur_mat
	_blur_rect.visible = false
	layer.add_child(_blur_rect)


func _on_alcohol_consumed(duration: float) -> void:
	_alcohol_blur = 1.0
	_apply_blur_visual()
	if _blur_tween:
		_blur_tween.kill()
	_blur_tween = create_tween()
	_blur_tween.tween_interval(duration)
	_blur_tween.tween_method(_set_alcohol_blur, 1.0, 0.0, 1.2)
	_blur_tween.tween_callback(func() -> void:
		_alcohol_blur = 0.0
		_apply_blur_visual()
	)


## Actualitza el borrós compartit (alcohol + episodis de baixada de la Tiza).
func _set_alcohol_blur(value: float) -> void:
	_alcohol_blur = value
	_apply_blur_visual()


func _apply_blur_visual() -> void:
	if _blur_mat == null or _blur_rect == null:
		return
	var amount := maxf(_alcohol_blur, GameState.tiza_blur_strength())
	_blur_mat.set_shader_parameter("blur_amount", amount)
	_blur_rect.visible = amount > 0.001


## Actualitza l'indicador de la Tiza i el borrós intermitent de la baixada.
func _refresh_tiza_visuals() -> void:
	var phase := GameState.tiza_phase()
	if _tiza_label != null:
		if phase == TizaEffectsScript.Phase.NONE:
			_tiza_label.visible = false
		else:
			var seconds := maxi(0, ceili(GameState.tiza_time_left()))
			var is_high := phase == TizaEffectsScript.Phase.HIGH
			_tiza_label.visible = true
			_tiza_label.text = "TIZA · %s  %d:%02d" % [
				"EUFÒRIA" if is_high else "BAIXADA",
				floori(seconds / 60.0), seconds % 60,
			]
			_tiza_label.add_theme_color_override(
				"font_color", GOLD if is_high else Color(0.86, 0.48, 0.36)
			)
	_apply_blur_visual()


func _on_tiza_phase_changed(phase: int) -> void:
	var previous := _last_tiza_phase
	_last_tiza_phase = phase
	_refresh_tiza_visuals()
	if phase == TizaEffectsScript.Phase.CRASH and previous == TizaEffectsScript.Phase.HIGH:
		_feedback_text("TIZA · BAIXADA", "item")
	elif phase == TizaEffectsScript.Phase.NONE and previous != TizaEffectsScript.Phase.NONE:
		_feedback_text("TIZA · EFECTE ACABAT", "item")


func _connect_state() -> void:
	GameState.health_changed.connect(_on_health)
	GameState.damaged.connect(_on_player_damaged)
	GameState.xp_changed.connect(_on_xp)
	GameState.level_up.connect(_on_level_up)
	GameState.points_changed.connect(_on_points)
	GameState.talent_points_changed.connect(_on_talent_points)
	GameState.talent_learned.connect(_on_talent_learned)
	GameState.talent_triggered.connect(_on_talent_triggered)
	GameState.attribute_changed.connect(_on_attribute)
	GameState.vaines_changed.connect(_on_vaines)
	GameState.inventory_changed.connect(_on_inventory)
	GameState.equipment_changed.connect(_on_equipment)
	GameState.hotbar_changed.connect(_on_hotbar_changed)
	GameState.combat_hit.connect(_on_combat_hit)
	GameState.weapon_broken.connect(_on_weapon_broken)
	GameState.ammo_changed.connect(_on_ammo_changed)
	GameState.reload_changed.connect(_on_reload_changed)
	GameState.weapon_empty.connect(_on_weapon_empty)
	GameState.out_of_ammo.connect(_on_out_of_ammo)
	GameState.quitapenas_impact.connect(_on_quitapenas_impact)
	GameState.damage_blocked.connect(_on_damage_blocked)
	GameState.alcohol_consumed.connect(_on_alcohol_consumed)
	GameState.tiza_phase_changed.connect(_on_tiza_phase_changed)
	_last_tiza_phase = GameState.tiza_phase()
	GameState.died.connect(_on_player_died)
	GameState.flashlight_changed.connect(_on_flashlight_changed)
	QuestManager.quest_log_changed.connect(_refresh_quest_tracker)
	QuestManager.quest_log_changed.connect(_refresh_waypoint)
	if QuestManager.has_signal("quest_notice") \
			and not QuestManager.quest_notice.is_connected(_on_quest_notice):
		QuestManager.quest_notice.connect(_on_quest_notice)
	GameState.pinned_recipe_changed.connect(_on_pinned_recipe_changed)
	if GameState.has_signal("provincial_location_discovered") \
			and not GameState.provincial_location_discovered.is_connected(_on_provincial_location_discovered):
		GameState.provincial_location_discovered.connect(_on_provincial_location_discovered)
	QuestManager.quest_completed.connect(_on_quest_completed_sound)
	QuestManager.quest_completed.connect(_on_quest_completed)
	if not QuestManager.quest_reward_ready.is_connected(_on_quest_reward_ready):
		QuestManager.quest_reward_ready.connect(_on_quest_reward_ready)
	if not QuestManager.quest_reward_claimed.is_connected(_on_quest_reward_claimed):
		QuestManager.quest_reward_claimed.connect(_on_quest_reward_claimed)


## Avís contextual emès per QuestManager (fites de Successió, assalts, terminis
## o camins trencats).
func _on_quest_notice(_quest_id: StringName, message: String, kind: String) -> void:
	if message.is_empty():
		return
	_feedback_text(message, kind)
	if kind == "quest" or kind == "reward":
		_play_ui("confirm")


## Mostra una sola vegada la presentació de la Successió quan la missió ja està
## activa al món (sobretot en tornar a El Raso després de marxar l'Alcalde).
func _maybe_show_succession_intro() -> void:
	if not is_inside_tree() or GameState.first_mission:
		return
	if not QuestManager.is_active(&"successio"):
		return
	if bool(DialogueManager.get_flag("successio_intro_vista", false)):
		return
	DialogueManager.set_flag("successio_intro_vista", true)
	_feedback_text("NOVA MISSIÓ: SUCCESSIÓ", "quest")
	_feedback_text("L'Alcalde ha marxat. Quatre veus volen manar El Raso.", "quest")
	_play_ui("confirm")


## Avís emergent quan es descobreix una ubicació del mapa, i de qui s'ha après.
func _on_provincial_location_discovered(location_id: StringName, source: String) -> void:
	var location_name := ProvincialMapDataScript.display_name(location_id)
	if location_name.is_empty():
		return
	var text := "NOU LLOC AL MAPA: %s" % location_name.to_upper()
	_feedback_text(text if source.is_empty() else "%s · segons %s" % [text, source], "quest")


func _connect_dialogue_rewards() -> void:
	if not DialogueManager.rewards_received.is_connected(_on_dialogue_rewards_received):
		DialogueManager.rewards_received.connect(_on_dialogue_rewards_received)


## Un diàleg ha donat objectes, Vaines, XP o salut: avís emergent amb la llista
## del que s'ha rebut per damunt del modal.
func _on_dialogue_rewards_received(rewards: Array) -> void:
	if _reward_notice != null:
		_reward_notice.show_rewards(rewards)


func _on_quest_completed_sound(_quest_id: StringName) -> void:
	_play_ui("confirm")


func _on_quest_completed(quest_id: StringName) -> void:
	_feedback_text("MISSIÓ COMPLETADA: %s" % QuestManager.quest_name(quest_id), "quest")


func _on_quest_reward_ready(quest_id: StringName) -> void:
	var giver := QuestManager.reward_giver_name(quest_id)
	if giver.is_empty():
		_feedback_text("RECOMPENSA PENDENT", "reward")
	else:
		_feedback_text("RECOMPENSA PENDENT: parla amb %s" % giver, "reward")


func _on_quest_reward_claimed(quest_id: StringName) -> void:
	_feedback_text("RECOMPENSA COBRADA: %s" % QuestManager.quest_name(quest_id), "reward")


func _connect_clock() -> void:
	var clock := get_node_or_null("/root/DayNight")
	if clock == null:
		return
	if clock.has_signal("hour_changed") and not clock.hour_changed.is_connected(_on_clock_hour_changed):
		clock.hour_changed.connect(_on_clock_hour_changed)
	_on_clock_hour_changed(int(floor(clock.time_of_day)), clock.day)


func _on_clock_hour_changed(hour: int, day: int) -> void:
	_refresh_deadline_hint()
	if _clock_label == null:
		return
	var clock: Node = null
	if is_inside_tree():
		clock = get_node_or_null("/root/DayNight")
	var suffix := " · NIT" if clock != null and clock.is_night() else ""
	_clock_label.text = "DIA %d · %02d:00%s" % [day, hour, suffix]
	# L'hora només s'ensenya sola quan es fa de nit o de dia.
	if suffix != _last_day_part:
		_last_day_part = suffix
		_view.wake(&"clock")


## L'indicador de la llanterna només és visible mentre està encesa.
func _on_flashlight_changed(on: bool) -> void:
	if _flashlight_label != null:
		_flashlight_label.visible = on
		_view.wake(&"clock", 2.5)


# --- Actualització -----------------------------------------------------------

func _refresh_all() -> void:
	_on_health(GameState.health.current_hp(), GameState.health.max_hp())
	_on_xp(GameState.stats.xp, GameState.stats.xp_to_next_level())
	_level_label.text = "NIVELL %d" % GameState.stats.level
	_on_points(GameState.stats.unspent_points)
	_on_vaines(GameState.inventory.vaines)
	_on_inventory()
	_on_equipment(GameState.SLOT_WEAPON, GameState.equipped_id(GameState.SLOT_WEAPON))
	_refresh_hotbar()
	_on_flashlight_changed(GameState.flashlight_on)
	_refresh_pinned_recipe()
	_refresh_quest_tracker()
	_refresh_waypoint()
	_refresh_deadline_hint()
	var clock := get_node_or_null("/root/DayNight")
	if clock != null:
		_on_clock_hour_changed(int(floor(clock.time_of_day)), clock.day)


func _on_health(current: float, maximum: float) -> void:
	_hp_label.text = "%d" % roundi(current)
	_hp_bar.max_value = maximum
	_hp_bar.value = current
	# La barra de PV passa a vermell quan la salut és baixa.
	var ratio := current / maximum if maximum > 0.0 else 1.0
	var low := ratio <= 0.3
	var tint := Color(1.0, 0.32, 0.26) if low else Color.WHITE
	_hp_bar.modulate = tint
	_hp_label.modulate = tint
	_view.wake(&"life")
	_low_health_strength = clampf((0.4 - ratio) / 0.4, 0.0, 1.0) * 0.72


## El jugador ha rebut mal: flaix de vinyeta i arc cap a l'origen.
func _on_player_damaged(amount: float, _damage_type: StringName) -> void:
	_damage_flash = clampf(0.35 + amount / 60.0, 0.35, 1.0)
	var source := GameState.last_damage_source
	if source == Vector3.ZERO or not is_inside_tree():
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return
	var local := player.to_local(source)
	var angle := atan2(local.x, -local.z)
	_damage_indicator.show_damage(angle, clampf(amount / 40.0, 0.3, 1.0))


func _on_xp(xp: int, xp_to_next: int) -> void:
	_xp_bar.max_value = xp_to_next
	_xp_bar.value = xp
	if _xp_ready and xp > _last_xp:
		_feedback_text("+%d XP" % (xp - _last_xp), "xp")
		_view.wake(&"level")
	_last_xp = xp
	_xp_ready = true


func _on_level_up(new_level: int, points_gained: int) -> void:
	_level_label.text = "NIVELL %d" % new_level
	var text := "PUJADA DE NIVELL  +%d punts" % points_gained
	if CharacterStats.is_talent_level(new_level):
		text += "  +1 talent"
	text += "   [C]"
	_feedback_text(text, "xp")
	_play_ui("level_up")
	SaveGame.request_autosave(0.5)


func _on_points(_unspent: int) -> void:
	_refresh_points_label()


func _on_talent_points(_points: int) -> void:
	_refresh_points_label()


## Mostra alhora els punts d'atribut i els de talent pendents.
func _refresh_points_label() -> void:
	var parts: Array[String] = []
	if GameState.stats.unspent_points > 0:
		parts.append("%d PUNTS" % GameState.stats.unspent_points)
	if GameState.stats.talent_points > 0:
		parts.append("%d TALENTS" % GameState.stats.talent_points)
	if parts.is_empty():
		_points_label.text = ""
	else:
		_points_label.text = "%s   [C]" % " · ".join(PackedStringArray(parts))


func _on_talent_learned(talent_id: StringName) -> void:
	_feedback_text("TALENT APRÈS: %s" % Talent.display_name(talent_id).to_upper(), "xp")
	_play_ui("confirm")


func _on_talent_triggered(talent_id: StringName) -> void:
	if talent_id == Talent.ULTIM_ALE:
		_feedback_text("ÚLTIM ALÈ · et quedes a 1 PV", "xp")
	else:
		_feedback_text("TALENT: %s" % Talent.display_name(talent_id).to_upper(), "xp")


func _on_attribute(attr: StringName, _new_value: int) -> void:
	# La força bruta (Violència) canvia la capacitat de càrrega.
	if attr == Attribute.VIOLENCIA:
		_on_inventory()
	_refresh_pinned_recipe()


func _on_vaines(amount: int) -> void:
	_vaines_label.text = "⟡ %d VAINES" % amount
	_view.wake(&"money")


func _on_inventory() -> void:
	var inv := GameState.inventory
	_weight_label.text = "PES %.1f / %.0f" % [inv.total_weight(), inv.max_weight]
	# En vermell si anem carregats massa.
	_weight_label.modulate = Color(0.9, 0.3, 0.25) if inv.total_weight() > inv.max_weight * 0.9 else Color(1, 1, 1)
	# La durabilitat de l'arma canvia en atacar; refresquem el marc EQUIPAT.
	_on_equipment(GameState.SLOT_WEAPON, GameState.equipped_id(GameState.SLOT_WEAPON))
	_refresh_pinned_recipe()
	_refresh_hotbar()


func _on_equipment(_slot: StringName, _id: StringName) -> void:
	var weapon := GameState.equipped_weapon()
	var armor := GameState.equipped_def(GameState.SLOT_ARMOR)
	var parts: Array[String] = []
	if weapon != null:
		var weapon_text := weapon.display_name
		if weapon.is_durable():
			var current := maxf(0.0, GameState.equipped_weapon_durability())
			var percent := roundi(current / weapon.max_durability * 100.0)
			weapon_text += "  ·  %d%%" % percent
		parts.append(weapon_text)
	if armor != null:
		parts.append(armor.display_name)
	_wake_if_changed(_equip_label, "  ·  ".join(parts), &"weapon")
	var armor_defs := GameState.equipped_armor_defs()
	_protection_label.visible = not armor_defs.is_empty()
	_protection_label.text = "PROTECCIÓ · %s" % Armor.combined_protection_text(armor_defs)
	_refresh_ammo()
	_refresh_hotbar()


## Canvia l'assignació o l'estat de les ranures ràpides: refresca la barra.
func _on_hotbar_changed() -> void:
	_refresh_hotbar()
	if _view != null and _hotbar_bar != null:
		_view.wake(&"hotbar")


func _refresh_hotbar() -> void:
	if _hotbar_bar != null:
		_hotbar_bar.refresh()


func _on_combat_hit(_target: Node, damage_applied: float, critical: bool = false,
		sneak: bool = false) -> void:
	# Marca al punt de mira i quantitat de mal. Els crítics surten més grans i
	# daurats, i el text ho diu explícitament.
	_play_ui("crit" if critical else "hit")
	_crosshair.show_hit(critical)
	if sneak:
		_feedback_text("PER SORPRESA −%d" % roundi(damage_applied), "damage")
	elif critical:
		_feedback_text("CRÍTIC −%d" % roundi(damage_applied), "damage")
	else:
		_feedback_text("−%d" % roundi(damage_applied), "damage")


## L'arma ha arribat a zero de durabilitat: cal reparar-la al banc.
func _on_weapon_broken() -> void:
	_feedback_text("ARMA TRENCADA · REPARA-LA AL BANC", "damage")
	_play_ui("broken")


## El carregador ha canviat (tret o recàrrega acabada).
func _on_ammo_changed(_current: int, _maximum: int) -> void:
	_refresh_ammo()


## Recàrrega engegada o acabada: el text del carregador ho reflecteix.
func _on_reload_changed(reloading: bool) -> void:
	_reloading = reloading
	_refresh_ammo()


## S'ha intentat disparar amb el carregador buit.
func _on_weapon_empty() -> void:
	_feedback_text("CARREGADOR BUIT · PREM [R]", "damage")
	_play_ui("empty")


## No queda cap bala a la motxilla per a l'arma de la mà.
func _on_out_of_ammo() -> void:
	_feedback_text("SENSE MUNICIÓ", "damage")
	_play_ui("empty")


## Impacte de la Quitapenas: so sec al lloc del jugador, sense text al HUD.
func _on_quitapenas_impact(outcome: int, _material_id: StringName, on_enemy: bool) -> void:
	if not is_inside_tree():
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return
	var material: StringName = &"flesh" if on_enemy and outcome == Quitapenas.Outcome.INTACT else &"metal"
	var audio := get_node_or_null("/root/AudioDirector")
	if audio != null:
		audio.call("play_impact", material, player.global_position)


## Bales del carregador i, a continuació, les de la motxilla (`12 | 40`). El
## bloc s'amaga amb les armes que no fan servir carregador.
func _refresh_ammo() -> void:
	if _ammo_label == null:
		return
	var weapon := GameState.equipped_weapon()
	_ammo_label.visible = weapon != null and weapon.has_magazine()
	if not _ammo_label.visible:
		return
	var current := GameState.rounds_in_magazine(weapon)
	_wake_if_changed(_ammo_label, "RECARREGANT…" if _reloading
		else "%d  |  %d" % [current, GameState.spare_rounds(weapon)], &"weapon")
	_ammo_label.modulate = Color.WHITE if current > 0 or _reloading else Color(1.0, 0.45, 0.4)


## L'arma no s'amaga mentre s'apunta, es recarrega o queden poques bales.
func _weapon_needs_eyes() -> bool:
	var weapon := GameState.equipped_weapon()
	if weapon == null or not weapon.has_magazine():
		return false
	return _reloading or Input.is_action_pressed("aim") \
		or GameState.rounds_in_magazine(weapon) <= weapon.magazine_size * HudLayout.LOW_AMMO


## Canvia el text d'una etiqueta i, si és nou, ensenya el seu bloc.
func _wake_if_changed(label: Label, text: String, block: StringName, time := HudVisibility.DEFAULT_TIME) -> void:
	if label.text == text:
		return
	label.text = text
	_view.wake(block, time)


## Un cop cos a cos ha estat aturat pel bloqueig: retroacció breu al centre.
func _on_damage_blocked(_damage_type: StringName) -> void:
	_feedback_text("BLOQUEJAT", "damage")


# --- Utilitats ----------------------------------------------------------------

var _feedback_tween: Tween


func _apply_accessibility() -> void:
	var access: Dictionary = GameSettings.access
	_subtitle.add_theme_font_size_override(
		"font_size", Accessibility.SUBTITLE_SIZES[access[&"subtitle_size"]])
	_subtitle.add_theme_stylebox_override("normal", Accessibility.subtitle_style(
		access[&"subtitle_background"], access[&"high_contrast"]))
	Accessibility.apply_contrast(self, access[&"high_contrast"])
	if _damage_mat != null:
		_damage_mat.set_shader_parameter(
			"pulse_amount", 0.0 if access[&"reduced_motion"] else 1.0)


## Mostra un subtítol de diàleg ambiental (parlant + text) a la part baixa de
## la pantalla durant `duration` segons. S'usa per als comentaris dels NPC
## durant el brot del virus, sense necessitat d'obrir el diàleg.
func show_subtitle(speaker: String, text: String, duration: float = 4.0) -> void:
	if _subtitle == null:
		return
	if text.strip_edges().is_empty() \
			or not Accessibility.speech_visible(speaker, GameSettings.access[&"subtitles"]):
		clear_subtitle()
		return
	_subtitle.text = ("%s: %s" % [speaker, text]) if speaker != "" else text
	_subtitle.add_theme_color_override("font_color", Accessibility.speaker_color(speaker))
	_subtitle.modulate.a = 1.0
	if _subtitle_tween:
		_subtitle_tween.kill()
	_subtitle_tween = create_tween()
	_subtitle_tween.tween_interval(duration)
	_subtitle_tween.tween_property(_subtitle, "modulate:a", 0.0, 0.6)


## Cert mentre encara es llegeix un subtítol.
func is_subtitle_visible() -> bool:
	return _subtitle != null and not _subtitle.text.is_empty() and _subtitle.modulate.a > 0.5


## Amaga immediatament el subtítol ambiental (abans d'obrir una caixa de
## decisió o d'una rèplica sense text).
func clear_subtitle() -> void:
	if _subtitle == null:
		return
	if _subtitle_tween:
		_subtitle_tween.kill()
		_subtitle_tween = null
	_subtitle.modulate.a = 0.0
	_subtitle.text = ""


## Mostra una caixa de decisió externa (només opcions) per a una conversa
## ambiental. `callback` rep l'índex de l'opció triada.
func show_decision(speaker: String, text: String, available: Array, callback: Callable,
		check_source: Node = null) -> void:
	if _dialogue != null:
		_dialogue.show_external_choices(speaker, text, available, callback, check_source)


## Tanca la caixa de decisió externa si està oberta.
func hide_decision() -> void:
	if _dialogue != null:
		_dialogue.hide_external_choices()


func show_feedback(text: String, kind: String = "system") -> void:
	_feedback_text(text, kind)


## Mostra un avís a la cua del HUD amb el seu tipus (system, damage, xp, item,
## quest o reward). Els missatges repetits no s'apilen: si ja es mostra se'n
## reinicia la durada i, si ja espera, s'ignora.
func _feedback_text(text: String, kind: String = "system") -> void:
	if _feedback == null:
		return
	if _feedback_active:
		if text == _feedback.text:
			_show_feedback_message(text, kind)
			return
		if _feedback_queue.has(text):
			return
		_feedback_queue.append(text)
		_feedback_pending_kinds.append(kind)
		while _feedback_queue.size() > 6:
			_feedback_queue.pop_front()
			if not _feedback_pending_kinds.is_empty():
				_feedback_pending_kinds.pop_front()
		return
	_show_feedback_message(text, kind)


func _show_feedback_message(text: String, kind: String = "system") -> void:
	var style: Dictionary = FEEDBACK_STYLES.get(kind, FEEDBACK_STYLES["system"])
	_feedback_active = true
	_feedback_kind = kind
	_feedback.text = text
	_feedback.modulate.a = 1.0
	# Amb una pantalla oberta puja a dalt: en un diàleg quedaria sobre la cara.
	var row := _feedback.get_parent() as Control
	var height := FEEDBACK_MODAL_Y if GameState.modal_open else FEEDBACK_Y
	row.anchor_top = height
	row.anchor_bottom = height
	var color: Color = style.get("color", GOLD)
	_feedback.add_theme_color_override("font_color", color)
	if _feedback_icon != null:
		_feedback_icon.text = String(style.get("icon", "◆"))
		_feedback_icon.add_theme_color_override("font_color", color)
		_feedback_icon.modulate.a = 1.0
	var duration := maxf(0.6, float(style.get("duration", 1.5)))
	var hold := maxf(0.15, duration - 0.6)
	if _feedback_tween:
		_feedback_tween.kill()
	_feedback_tween = create_tween().set_parallel(true)
	_feedback_tween.tween_property(_feedback, "modulate:a", 0.0, 0.6).set_delay(hold)
	if _feedback_icon != null:
		_feedback_tween.tween_property(_feedback_icon, "modulate:a", 0.0, 0.6).set_delay(hold)
	_feedback_tween.set_parallel(false)
	_feedback_tween.tween_callback(_feedback_next)


func _feedback_next() -> void:
	_feedback_active = false
	if _feedback_queue.is_empty():
		return
	var text: String = _feedback_queue.pop_front()
	var kind := "system"
	if not _feedback_pending_kinds.is_empty():
		kind = _feedback_pending_kinds.pop_front()
	_show_feedback_message(text, kind)


## So d'interfície a través de l'autoload, sense dependre'n a les proves.
func _play_ui(kind: StringName, volume_offset_db := 0.0) -> void:
	if not is_inside_tree():
		return
	var tree := get_tree()
	if tree == null:
		return
	var audio := tree.root.get_node_or_null("AudioDirector")
	if audio != null:
		audio.call("play_ui", kind, volume_offset_db)

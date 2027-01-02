extends Node
## Singleton global (autoload) amb l'estat del personatge.
## Uneix les estadístiques (atributs, nivell, XP) i la salut, i reemet les
## senyals perquè la interfície i la resta del joc hi puguin reaccionar.

signal xp_changed(xp: int, xp_to_next: int)
signal level_up(new_level: int, points_gained: int)
signal points_changed(unspent: int)
signal talent_points_changed(points: int)
signal talent_learned(talent_id: StringName)
## S'ha activat un talent que té un efecte puntual (per exemple, Últim alè).
signal talent_triggered(talent_id: StringName)
signal attribute_changed(attr: StringName, new_value: int)
## La relació amb una facció ha canviat (valor dins -100..+100).
signal faction_relation_changed(faction: StringName, value: int)
signal health_changed(current: float, maximum: float)
signal damaged(amount: float, damage_type: StringName)
signal healed(amount: float)
signal died
signal inventory_changed
signal vaines_changed(new_amount: int)
signal equipment_changed(slot: StringName, equipped_id: StringName)
## Ha canviat l'assignació d'algun objecte a les ranures ràpides 1-9.
signal hotbar_changed
signal combat_hit(target: Node, damage_applied: float, critical: bool, sneak: bool)
## L'arma equipada s'ha trencat (durabilitat 0): cal reparar-la al banc.
signal weapon_broken
## El carregador de l'arma equipada ha canviat (bales actuals / màxim).
signal ammo_changed(current: int, maximum: int)
## El jugador ha començat (true) o acabat (false) de recarregar l'arma.
signal reload_changed(reloading: bool)
## S'ha intentat disparar amb el carregador buit.
signal weapon_empty
## No queda munició a la motxilla per a l'arma equipada.
signal out_of_ammo
## Una Quitapenas ha impactat. `outcome` és un valor de `Quitapenas.Outcome`,
## `material_id` indica quin material es recuperarà si s'ha trencat i
## `on_enemy` diu si ha quedat clavada en un enemic (es recupera al cadàver).
signal quitapenas_impact(outcome: int, material_id: StringName, on_enemy: bool)
signal alcohol_consumed(duration: float)
## Ha canviat la fase dels efectes de la Tiza (0 cap, 1 eufòria, 2 baixada).
signal tiza_phase_changed(phase: int)
## La llanterna s'ha encès o apagat (els enemics hi reaccionen).
signal flashlight_changed(on: bool)
## Un atac cos a cos ha estat bloquejat mentre el jugador mantenia el botó dret.
signal damage_blocked(damage_type: StringName)
## Recepta fixada al HUD des del banc de fabricació (canvia en fixar-la o treure-la).
signal pinned_recipe_changed(recipe_id: StringName)
## S'ha descobert una ubicació del mapa. `source`: qui n'ha parlat o quin paper ho deia (buit, s'hi ha arribat).
signal provincial_location_discovered(location_id: StringName, source: String)

# --- Efectes de la Tiza -------------------------------------------------------
## Segons de vista borrosa de cada copa.
const ALCOHOL_SECONDS := 4.0
const TizaEffectsScript := preload("res://scripts/tiza_effects.gd")
const ProvincialMapDataScript := preload("res://scripts/provincial_map_data.gd")
const MapDataScript := preload("res://scripts/map_data.gd")

# --- Ranures d'equipament -----------------------------------------------------
const SLOT_WEAPON := &"weapon"
const SLOT_ARMOR := &"armor"
## Roba modular (Fase E): peça de dalt i peça de baix intercanviables.
const SLOT_TOP := &"top"
const SLOT_BOTTOM := &"bottom"
## Casc o barret, i màscara, ulleres o bufanda (`GearLibrary`).
const SLOT_HEAD := &"head"
const SLOT_FACE := &"face"
const EQUIP_SLOTS: Array[StringName] = [SLOT_WEAPON, SLOT_ARMOR, SLOT_TOP, SLOT_BOTTOM, SLOT_HEAD, SLOT_FACE]

# --- Ranures ràpides (hotkeys 1-9) --------------------------------------------
## Ranures ràpides: cada posició guarda {"id": StringName, "uid": int} o {} si
## és buida. Hi caben armes, consumibles i menjar; en prémer la tecla s'equipa
## l'arma o es fa servir el consumible.
const HOTBAR_SLOTS := 9

# --- Capacitat de càrrega ( Violència com a atribut de força bruta) ----------
const BASE_CARRY_WEIGHT := 40.0
const CARRY_WEIGHT_PER_POINT := 1.5

# --- Gènere del personatge ---------------------------------------------------
const GENDER_MALE := &"home"
const GENDER_FEMALE := &"dona"
const GENDERS: Array[StringName] = [GENDER_MALE, GENDER_FEMALE]
const DEFAULT_CHARACTER_NAME := "Sense nom"

var stats: CharacterStats
var health: Health
var inventory: Inventory
## Relació del jugador amb les faccions del món (rang -100..+100).
var relations: FactionRelations
## Què recorda cada facció dels teus crims.
var crimes := CrimeLog.new()

## Què ha construït el jugador a cada zona de construcció.
var building := BuildState.new()

## Mires fetes que no van a cap arma (armari del banc de fabricació).
var optics := OpticRack.new()

## Vehicles del jugador: on són, litres i maleter.
var vehicles := VehicleState.new()
## Sort dels viatges i esdeveniments que ja han sortit.
var road := RoadLog.new()

## Cert mentre es construeix: les mans són ocupades i no es pot atacar.
var build_mode := false
## Talents apresos en aquest personatge. Els punts per gastar són a
## `stats.talent_points` i els efectes es consulten amb `has_talent()`.
var learned_talents: Array[StringName] = []
## Últim dia de joc en què s'ha activat Últim alè (-1 = encara no).
var _last_stand_day := -1
## Nom del personatge actual (es tria a la creació de personatge).
var character_name := ""
## Identificador únic del personatge: separa els autoguardats de cadascun
## encara que dos personatges es diguin igual.
var character_uid := ""
## Gènere del personatge actual (`GENDER_MALE` o `GENDER_FEMALE`).
var character_gender: StringName = GENDER_MALE
## Origen triat a la creació (`Origin.ALL`). Buit si no se n'ha triat cap.
var character_origin: StringName = &""
## Aspecte físic triat a la creació (vegeu `CharacterStyleLibrary`).
var character_skin_tone: int = 0
var character_hair_style: int = 0
var character_hair_tone: int = 1
var character_beard_style: int = 0
var character_beard_tone: int = 1
var character_face_shape: int = 0
var character_age: int = 1
var character_scar: int = 0
var character_face_traits: int = 0
var character_build: int = 0
## Objecte equipat a cada ranura (id). Buit = &"".
var _equipped: Dictionary = {SLOT_WEAPON: &"", SLOT_ARMOR: &"", SLOT_TOP: &"", SLOT_BOTTOM: &"", SLOT_HEAD: &"", SLOT_FACE: &""}
## UID de la pila concreta equipada a cada ranura (0 = buit). Imprescindible
## perquè dues armes del mateix id poden tenir durabilitats diferents.
var _equipped_uid: Dictionary = {SLOT_WEAPON: 0, SLOT_ARMOR: 0, SLOT_TOP: 0, SLOT_BOTTOM: 0, SLOT_HEAD: 0, SLOT_FACE: 0}
## Bales que queden al carregador de cada arma, per id. Una arma que no s'ha
## disparat mai comença plena; les variants modificades tenen el seu propi
## carregador perquè tenen un id únic.
var _magazines := MagazineStore.new()
## Assignacions de les ranures ràpides 1-9 (vegeu `HOTBAR_SLOTS`).
var hotbar: Array = []
## Fases, temporitzadors i multiplicadors de la Dosi de Tiza.
var _tiza_effects = TizaEffectsScript.new()
## Menjar que encara fa efecte.
var digestion := Digestion.new()
## Propietaris dels modals oberts (pantalles, diàlegs i transicions). L'últim
## que s'hi afegeix és el que té el focus; el joc només es desbloqueja quan la
## pila queda buida. Així inventari, botiga, diàleg i càrrega no es poden
## trepitjar entre ells.
var _modal_owners: Array[StringName] = []

## Cert quan hi ha una pantalla oberta: el jugador no controla el ratolí ni es
## mou. Es calcula a partir de la pila de modals. L'assignació directa es manté
## per compatibilitat: `true` afegeix un propietari genèric i `false` buida la
## pila (per exemple, en canviar d'escena).
var modal_open: bool:
	get:
		return not _modal_owners.is_empty()
	set(value):
		if value:
			push_modal(&"generic")
		else:
			clear_modals()

## Afegeix un propietari a la pila de modals. És idempotent.
func push_modal(owner: StringName = &"generic") -> void:
	if owner == &"":
		owner = &"generic"
	if _modal_owners.has(owner):
		return
	_modal_owners.append(owner)


## Treu un propietari de la pila. Retorna cert si hi era.
func pop_modal(owner: StringName) -> bool:
	var index := _modal_owners.rfind(owner)
	if index < 0:
		return false
	_modal_owners.remove_at(index)
	return true


## Buida tota la pila (canvi d'escena, partida nova o tancament forçós).
func clear_modals() -> void:
	_modal_owners.clear()


## Cert si el propietari indicat té un modal obert.
func has_modal(owner: StringName) -> bool:
	return _modal_owners.has(owner)


## Propietari del modal de dalt de tot (buit si no n'hi ha cap).
func modal_owner() -> StringName:
	if _modal_owners.is_empty():
		return &""
	return _modal_owners[_modal_owners.size() - 1]


## Última posició d'origen del mal rebut (per a l'indicador de direcció del HUD).
var last_damage_source := Vector3.ZERO
## Mode de primera missió: oculta XP, Vaines i estadístiques del personatge.
var first_mission := true
## Cert mentre el jugador porta la llanterna encesa. És persistent entre
## escenes (la llum continua encesa en entrar a un altre interior) i es
## reinicia en crear un personatge nou o començar la introducció.
var flashlight_on := false
## Recepta fixada al HUD des del banc de fabricació (buit = cap). És estat
## persistent del personatge: es desa amb la partida i es reinicia en crear-ne un.
var pinned_recipe: StringName = &""
## Cert mentre el jugador manté el bloqueig (botó dret) amb una arma cos a cos.
## És un estat transitori: el controla `player.gd` i serveix perquè
## `take_damage()` descarti els atacs cos a cos mentre dura.
var blocking := false
## Resistència: córrer, bloquejar i cops forts (vegeu `Stamina`).
var stamina := Stamina.new()

# --- Trampes del menú de desenvolupament -------------------------------------
## Cert mentre el jugador és invencible: `take_damage()` descarta tot el mal.
var cheat_invincible := false
## Cert mentre el jugador es mou a la velocitat de trampes (`player.gd`).
var cheat_super_speed := false
## Cert mentre els enemics i els NPC no poden veure el jugador.
var cheat_invisible := false
## Cert mentre el jugador pot volar i travessar col·lisions (`player.gd`).
var cheat_noclip := false
## Es construeix sense gastar materials.
var cheat_free_build := false
## Es viatja des del mapa a qualsevol lloc, de franc i des d'on sigui (`FreeTravel`).
var cheat_free_travel := false
## Cert mentre els speech checks de diàleg es consideren superats i les opcions
## amb un requisit d'atribut apareixen encara que el personatge no arribi al
## mínim. No afecta condicions de flag, objecte ni Vaines.
var cheat_pass_speech_checks := false
## Esdeveniment de prova que s'està jugant (`StoryEvents`), o buit. Mentre n'hi hagi un, la partida no es desa: la
## història que hi ha a sota és inventada. Carregar una partida el treu.
var cheat_event: StringName = &""
## Cert quan el jugador ja ha passat pel despertar de l'Hospital Central. Evita
## repetir el diàleg del Doctor Garcia i reiniciar missions en tornar de El Raso.
var woke_up := false
## Arribada pendent declarada a `scripts/scene_transitions.gd`. Les portes noves
## hi desen un identificador (per exemple `esglesia_from_raso`) en lloc de
## crear un booleà nou per cada aresta del mapa. L'escena de destinació la
## consumeix amb `take_pending_arrival()`.
var pending_arrival: StringName = &""
## Estat dels mapes provincial i global: ubicacions descobertes. Es
## reinicia a `_reset_character_state()` i es desa amb la partida.
var _provincial_locations: Dictionary = {}
## Zones (escenes) on ja ha sortit el títol emergent en aquesta partida.
## Es desa amb la partida i es reinicia en crear un personatge nou.
var visited_zones: Dictionary = {}
## Sales i zones del mapa local ja explorades: map_id -> { room_name: true }.
## Es desa amb la partida i es reinicia a `_reset_character_state()`.
var _discovered_map_rooms: Dictionary = {}
## Casa de El Raso que s'està visitant (`house_registry.gd`). La fixa
## `HouseDoor` abans de carregar l'interior; l'escena reutilitzable de casa la
## llegeix per saber de qui és i quins mobles ha de posar.
var current_house: StringName = &""
## Veïns de El Raso que t'han vist obrir la porta de la casa activa. Cada
## entrada és un diccionari amb `name`, `model`, `dialogue`, `distance` i
## `delay` (segons). L'escena de la casa els consumeix amb
## `take_house_witnesses()`.
var house_witnesses: Array = []
## Cases barrades temporalment: id de la casa → dia de joc en què es va
## barrar. Una casa només està barrada durant aquell dia; l'endemà el
## propietari torna a obrir la porta.
var barred_houses: Dictionary = {}
## Panys de porta que el jugador ja ha obert, amb clau o forçant-los (`DoorLock`).
var unlocked_doors: Dictionary = {}
## Registre d'enemics persistents morts: id -> {position, yaw}. Es conserva
## entre escenes perquè els gossos del clavegueram i del búnker no tornin a
## aparèixer si el jugador surt i torna a entrar.
var dead_enemies: Dictionary = {}
## Vida i lloc dels personatges persistents que segueixen vius (`ActorMemory`).
var actor_states: Dictionary = {}
## Canvia cada cop que comença o es carrega una partida: qui encara és en una
## escena d'abans no ha d'escriure res a la nova.
var state_epoch := 0

## Registre de loot del m��n ja agafat/obert: id -> estat. `true` per als
## objectes del terra ja recollits; Dictionary amb `opened`, `loot_rolled` i
## `rolled` per als contenidors. Es conserva entre escenes perquè no tornin a
## spawnejar ni a donar el mateix botí en sortir i tornar a entrar.
var looted_items: Dictionary = {}

func _ready() -> void:
	_reset_character_state()
	_connect_signals()


func _process(delta: float) -> void:
	advance_tiza_effects(delta)
	digestion.tick(delta, health)


## Crea de zero les estadístiques, la salut i l'inventari i els connecta.
## S'usa en arrencar i en començar un personatge nou.
func _reset_character_state(clear_dynamic_defs: bool = true) -> void:
	state_epoch += 1
	actor_states.clear()
	crimes.restore({})
	building.clear()
	optics.clear()
	vehicles.clear()
	road.clear()
	build_mode = false
	stats = CharacterStats.new()
	health = Health.new()
	health.setup(stats)
	inventory = Inventory.new()
	inventory.max_weight = carry_capacity()
	relations = FactionRelations.new()
	_equipped = {SLOT_WEAPON: &"", SLOT_ARMOR: &"", SLOT_TOP: &"", SLOT_BOTTOM: &"", SLOT_HEAD: &"", SLOT_FACE: &""}
	_equipped_uid = {SLOT_WEAPON: 0, SLOT_ARMOR: 0, SLOT_TOP: 0, SLOT_BOTTOM: 0, SLOT_HEAD: 0, SLOT_FACE: 0}
	_reset_hotbar()
	_magazines.clear()
	_tiza_effects.reset()
	digestion.reset()
	learned_talents.clear()
	_last_stand_day = -1
	flashlight_on = false
	pinned_recipe = &""
	blocking = false
	stamina.reset()
	last_damage_source = Vector3.ZERO
	pending_arrival = &""
	current_house = &""
	house_witnesses = []
	barred_houses.clear()
	unlocked_doors.clear()
	visited_zones.clear()
	_discovered_map_rooms.clear()
	_reset_provincial_map_state()
	clear_modals()
	cheat_invincible = false
	cheat_super_speed = false
	cheat_invisible = false
	cheat_noclip = false
	cheat_free_build = false
	cheat_free_travel = false
	cheat_pass_speech_checks = false
	cheat_event = &""
	_reset_character_appearance()
	# Les variants d'objectes modificades pertanyen a la partida anterior. En
	# carregar una partida es reconstrueixen abans i no s'han d'esborrar.
	if clear_dynamic_defs:
		ItemDB.clear_dynamic_defs()
	_sync_talent_max_hp()


## Reinicia l'aspecte físic del personatge als valors per defecte.
func _reset_character_appearance() -> void:
	var clean := CharacterStyleLibrary.default_appearance(GENDER_MALE)
	character_skin_tone = int(clean["skin_tone"])
	character_hair_style = int(clean["hair_style"])
	character_hair_tone = int(clean["hair_tone"])
	character_beard_style = int(clean["beard_style"])
	character_beard_tone = int(clean["beard_tone"])
	character_face_shape = int(clean["face_shape"])
	character_age = int(clean["age"])
	character_scar = int(clean["scar"])
	character_face_traits = int(clean["face_traits"])
	character_build = int(clean["build"])


## Aplica (i normalitza) un diccionari d'aspecte al personatge actual. Si el
## diccionari és buit, en genera un de determinista a partir del nom i l'origen.
func _apply_character_appearance(appearance: Dictionary, gender: StringName) -> void:
	var source: Dictionary = appearance
	if source.is_empty():
		var seed_text := "%s|%s" % [character_name, String(character_origin)]
		source = CharacterStyleLibrary.player_profile(gender, seed_text)
	var clean := CharacterStyleLibrary.sanitize_appearance(source, gender)
	character_skin_tone = int(clean["skin_tone"])
	character_hair_style = int(clean["hair_style"])
	character_hair_tone = int(clean["hair_tone"])
	character_beard_style = int(clean["beard_style"])
	character_beard_tone = int(clean["beard_tone"])
	character_face_shape = int(clean["face_shape"])
	character_age = int(clean["age"])
	character_scar = int(clean["scar"])
	character_face_traits = int(clean["face_traits"])
	character_build = int(clean["build"])


## Aspecte físic actual del personatge (per a previsualitzacions i perfils).
func character_appearance_profile() -> Dictionary:
	return CharacterStyleLibrary.sanitize_appearance({
		"skin_tone": character_skin_tone,
		"hair_style": character_hair_style,
		"hair_tone": character_hair_tone,
		"beard_style": character_beard_style,
		"beard_tone": character_beard_tone,
		"face_shape": character_face_shape,
		"age": character_age,
		"scar": character_scar,
		"face_traits": character_face_traits,
		"build": character_build,
	}, character_gender)


## En començar una partida nova no ha de quedar cap facció en alerta de la
## partida anterior.
func _reset_faction_alerts() -> void:
	if not is_inside_tree():
		return
	var alert := get_node_or_null("/root/FactionAlert")
	if alert != null and alert.has_method("reset"):
		alert.reset()


## Cada partida nova comença al matí del dia 1.
func _reset_clock() -> void:
	if not is_inside_tree():
		return
	var clock := get_node_or_null("/root/DayNight")
	if clock != null and clock.has_method("reset"):
		clock.reset()


## Cada partida nova reinicia el compte enrere de sortida de l'Alcalde.
func _reset_mayor_departure() -> void:
	if not is_inside_tree():
		return
	var dm := get_node_or_null("/root/DialogueManager")
	if dm != null and dm.has_method("reset_mayor_departure"):
		dm.call("reset_mayor_departure")


## Una partida nova no pot heretar la crònica pendent d'una altra.
func _reset_chronicle() -> void:
	if not is_inside_tree():
		return
	var dm := get_node_or_null("/root/DialogueManager")
	if dm != null and dm.has_method("clear_pending_chronicle"):
		dm.call("clear_pending_chronicle")


## Una partida nova també restaura l'estoc dels venedors al seu catàleg base.
func _reset_shops() -> void:
	if not is_inside_tree():
		return
	var shop := get_node_or_null("/root/ShopManager")
	if shop != null and shop.has_method("reset_all_stock"):
		shop.reset_all_stock()
		shop.last_reset_day = -1


## La ràdio només arrenca quan el jugador ja té un personatge creat.
func _start_radio() -> void:
	if not is_inside_tree():
		return
	var radio := get_node_or_null("/root/Radio")
	if radio != null and radio.has_method("start"):
		radio.start()


## Atura la ràdio al menú i a la introducció (encara sense personatge).
func _stop_radio() -> void:
	if not is_inside_tree():
		return
	var radio := get_node_or_null("/root/Radio")
	if radio != null and radio.has_method("stop"):
		radio.stop()


func _connect_signals() -> void:
	stats.xp_changed.connect(func(xp: int, nxt: int) -> void: xp_changed.emit(xp, nxt))
	stats.level_up.connect(func(lvl: int, pts: int) -> void: level_up.emit(lvl, pts))
	stats.points_changed.connect(func(pts: int) -> void: points_changed.emit(pts))
	stats.talent_points_changed.connect(
		func(pts: int) -> void: talent_points_changed.emit(pts)
	)
	stats.attribute_changed.connect(_on_attribute_changed)
	health.hp_changed.connect(func(cur: float, mx: float) -> void: health_changed.emit(cur, mx))
	health.damaged.connect(func(amt: float, t: StringName) -> void:
		digestion.interrupt()
		damaged.emit(amt, t))
	health.healed.connect(func(amt: float) -> void: healed.emit(amt))
	health.died.connect(func() -> void: died.emit())
	inventory.contents_changed.connect(func() -> void: inventory_changed.emit())
	inventory.vaines_changed.connect(func(n: int) -> void: vaines_changed.emit(n))
	inventory.item_removed.connect(_on_item_removed)
	inventory.item_added.connect(_on_item_added)
	relations.relation_changed.connect(
		func(faction: StringName, value: int) -> void:
			faction_relation_changed.emit(faction, value)
	)


func _on_item_added(def: ItemDef, _count: int) -> void:
	_magazines.on_added(def, inventory.last_added_uid)


func _on_item_removed(def: ItemDef, _count: int) -> void:
	_magazines.on_removed(inventory)
	# Si desapareix l'exemplar exacte que estava equipat, passem la ranura a un
	# altre exemplar del mateix objecte si en queda cap; si no, la buidem.
	if def == null:
		return
	for slot in EQUIP_SLOTS:
		if _equipped[slot] != def.id:
			continue
		var uid := int(_equipped_uid.get(slot, 0))
		if uid > 0 and inventory.index_of_uid(uid) >= 0:
			continue
		var index := inventory.stack_index_of(def.id)
		if index < 0:
			_unequip_slot(slot)
			continue
		var replacement := inventory.uid_at(index)
		_equipped_uid[slot] = replacement
		equipment_changed.emit(slot, _equipped[slot])


func _on_attribute_changed(attr: StringName, value: int) -> void:
	attribute_changed.emit(attr, value)
	# La força bruta (Violència) determina quant pes pots carregar.
	if attr == Attribute.VIOLENCIA:
		inventory.max_weight = carry_capacity()


# --- Personatge nou -----------------------------------------------------------

## Nom visible del gènere triat.
func gender_display() -> String:
	return "Dona" if character_gender == GENDER_FEMALE else "Home"


# --- Arribades entre escenes --------------------------------------------------

## Desa la propera arribada que ha d'aplicar l'escena de destinació.
func set_pending_arrival(arrival_id: StringName) -> void:
	pending_arrival = arrival_id


## Retorna l'arribada pendent i la buida (només s'ha d'aplicar una vegada).
func take_pending_arrival() -> StringName:
	var arrival := pending_arrival
	pending_arrival = &""
	return arrival


# --- Mapa provincial i viatge ràpid ------------------------------------------

## Estat inicial del mapa provincial: només El Raso és conegut fins que
## el jugador descobreix les fites del món.
func _reset_provincial_map_state() -> void:
	_provincial_locations = {String(ProvincialMapDataScript.STARTING_LOCATION): true}


## Cert si el títol emergent d'una zona ja ha sortit en aquesta partida.
func has_visited_zone(zone_key: String) -> bool:
	return bool(visited_zones.get(zone_key, false))


## Marca una zona com a visitada perquè el títol emergent no torni a sortir.
func mark_zone_visited(zone_key: String) -> void:
	if zone_key.is_empty() or has_visited_zone(zone_key):
		return
	visited_zones[zone_key] = true
	# La introducció és d'un altre personatge.
	if XpRewards.is_discovery(zone_key) and not first_mission:
		gain_xp(XpRewards.DISCOVERY)


## Cert si una sala o zona del mapa local ja s'ha explorat en aquesta partida.
func is_map_room_discovered(map_id: String, room_name: String) -> bool:
	if map_id.is_empty() or room_name.is_empty():
		return false
	var rooms = _discovered_map_rooms.get(map_id, {})
	return rooms is Dictionary and bool(rooms.get(room_name, false))


## Marca una sala o zona del mapa local com a explorada. Retorna cert si és nova.
## En visitar un mapa amb interior també s'explora l'edifici enllaçat d'altres
## mapes (`MAP_VISIT_ZONES`, p. ex. l'Hospital General d'El Raso en estar dins
## de l'Hospital Central).
func mark_map_room_discovered(map_id: String, room_name: String) -> bool:
	if map_id.is_empty() or room_name.is_empty():
		return false
	var added := _add_discovered_room(map_id, room_name)
	_expand_visit_zones(map_id)
	return added


## Afegeix una sala descoberta sense propagar enllaços (ús intern).
func _add_discovered_room(map_id: String, room_name: String) -> bool:
	if is_map_room_discovered(map_id, room_name):
		return false
	if not (_discovered_map_rooms.get(map_id) is Dictionary):
		_discovered_map_rooms[map_id] = {}
	_discovered_map_rooms[map_id][room_name] = true
	return true


## Propaga les zones enllaçades (`MAP_VISIT_ZONES`) del mapa visitat i dels
## mapes destí nous, sense bucles infinits.
func _expand_visit_zones(map_id: String) -> void:
	var pending: Array = [map_id]
	var seen: Dictionary = {}
	while not pending.is_empty():
		var current := String(pending.pop_back())
		if current.is_empty() or seen.has(current):
			continue
		seen[current] = true
		for link in MapDataScript.visit_zones_for_map(current):
			if not (link is Dictionary):
				continue
			var target_map := String(link.get("map", ""))
			var target_room := String(link.get("room", ""))
			if target_map.is_empty() or target_room.is_empty():
				continue
			if _add_discovered_room(target_map, target_room):
				pending.append(target_map)


## Sales explorades d'un mapa (còpia: nom de sala -> true).
func discovered_rooms_for_map(map_id: String) -> Dictionary:
	var rooms = _discovered_map_rooms.get(map_id, {})
	if not (rooms is Dictionary):
		return {}
	return rooms.duplicate(true)


## Marca com a explorades totes les zones del mapa local que contenen el punt
## (x, z) de la planta donada. Retorna el nom de la primera zona trobada.
## Estar en un mapa també explora les seves zones enllaçades encara que el
## punt caigui en un buit o fora de les sales.
func discover_map_room_at(map_id: String, floor_idx: int, x: float, z: float) -> String:
	_expand_visit_zones(map_id)
	var found := ""
	var rooms := MapDataScript.rooms_for_map(map_id, floor_idx)
	for r in rooms:
		if not (r is Dictionary):
			continue
		var reach := float(r.get("reach", 0.0))
		if x >= float(r.x0) - reach and x <= float(r.x1) + reach \
				and z >= float(r.z0) - reach and z <= float(r.z1) + reach:
			var room_name := String(r.get("name", ""))
			if room_name.is_empty():
				continue
			_add_discovered_room(map_id, room_name)
			if found.is_empty():
				found = room_name
	return found


## Esborra les zones explorades del mapa local (partida nova).
func reset_discovered_map_rooms() -> void:
	_discovered_map_rooms.clear()


func is_provincial_location_discovered(location_id: StringName) -> bool:
	if bool(_provincial_locations.get(String(location_id), false)):
		return true
	# Partides desades abans que existís l'Hospital Universitari: tenen Barcelona
	# descoberta, però l'hospital no és a la llista (la cascada no es torna a disparar).
	return location_id == &"hospital_universitari" and bool(_provincial_locations.get("barcelona", false))


func provincial_discovered_locations() -> Dictionary:
	var out: Dictionary = _provincial_locations.duplicate(true)
	if bool(out.get("barcelona", false)) and ProvincialMapDataScript.has_location(&"hospital_universitari"):
		out["hospital_universitari"] = true
	return out


## Marca una ubicació com a descoberta: ja s'hi pot viatjar des d'on sigui.
## Retorna cert si la ubicació és nova.
func discover_provincial_location(location_id: StringName, source := "") -> bool:
	if not ProvincialMapDataScript.has_location(location_id):
		return false
	if is_provincial_location_discovered(location_id):
		return false
	_provincial_locations[String(location_id)] = true
	provincial_location_discovered.emit(location_id, source)
	# En descobrir Barcelona també es descobreix l'Hospital Universitari de
	# Terrassa, que és a tocar de la ciutat i de camí cap a Terrassa i Sabadell.
	if location_id == &"barcelona":
		discover_provincial_location(&"hospital_universitari", source)
	return true


## Ubicació provincial on és el jugador segons l'escena actual (buit si és dins
## d'un interior o d'una zona que no és al mapa provincial).
func current_provincial_location() -> StringName:
	var tree := get_tree()
	if tree == null or tree.current_scene == null:
		return &""
	return ProvincialMapDataScript.location_for_scene_path(tree.current_scene.scene_file_path)


func provincial_travel_cost(from_id: StringName, to_id: StringName) -> int:
	return ProvincialMapDataScript.travel_cost(from_id, to_id)


## Salut màxima (proporció) que costa cada ració que falta en una marxa forçada, i la que en queda
## com a mínim: viatjar amb gana no mata mai, i així ningú no es queda atrapat en una ciutat.
const MARCH_HP_PER_RATION := 0.12
const MARCH_MIN_HP := 0.10
## Pas de qui va carregat i para a menjar.
const WALK_KMH := 5.0


## Comprova un viatge a peu, que només pot ser dins d'una província, sense gastar res. Retorna un diccionari amb `ok`, `cost` (racions del
## camí), `rations` (les que es gastaran), `missing` (les que falten), `health_loss` (salut que
## costa la marxa forçada), `hours`, `late` (missions que venceran pel camí), `reason` i les dades de la destinació.
func evaluate_fast_travel(from_id: StringName, to_id: StringName) -> Dictionary:
	var result := {
		"ok": false,
		"from": from_id,
		"target": to_id,
		"cost": 0,
		"rations": 0,
		"missing": 0,
		"health_loss": 0.0,
		"hours": 0.0,
		"late": [],
		"reason": "",
		"arrival": &"",
		"scene_path": "",
		"title": "",
	}
	if not ProvincialMapDataScript.has_location(to_id):
		result["reason"] = "Destinació desconeguda."
		return result
	var target_name := ProvincialMapDataScript.display_name(to_id)
	if from_id == &"" or not ProvincialMapDataScript.has_location(from_id):
		result["reason"] = "Per viatjar has de ser a l'exterior d'un lloc que surti al mapa."
		return result
	if from_id == to_id:
		result["reason"] = "Ja ets a %s." % target_name
		return result
	if not is_provincial_location_discovered(to_id):
		result["reason"] = "Encara no has descobert %s." % target_name
		return result
	if not ProvincialMapDataScript.same_province(from_id, to_id):
		result["reason"] = "%s és massa lluny per anar-hi a peu." % target_name
		return result
	var cost := provincial_travel_cost(from_id, to_id)
	var owned: int = inventory.count_of(ProvincialMapDataScript.RATION_ID) if inventory != null else 0
	var missing := maxi(0, cost - owned)
	if missing > 0:
		result["health_loss"] = travel_wound(MARCH_HP_PER_RATION * missing)
	result["rations"] = cost - missing
	result["hours"] = ProvincialMapDataScript.distance_km(from_id, to_id) / WALK_KMH
	result["late"] = Caravan.quests_lost_in(result["hours"])
	result["missing"] = missing
	var data := ProvincialMapDataScript.location(to_id)
	var arrival := ProvincialMapDataScript.travel_arrival(from_id, to_id)
	result["ok"] = true
	result["cost"] = cost
	result["arrival"] = arrival
	result["scene_path"] = SceneTransitions.scene_path(ProvincialMapDataScript.entry_scene(to_id))
	result["title"] = String(data.get("travel_title", target_name))
	return result


## Intenta fer un viatge ràpid. Si tot és correcte consumeix les racions (i salut, si en falten; les hores les fa passar `Journey`),
## desa l'arribada pendent a `SceneTransitions` i retorna les dades perquè la
## interfície carregui l'escena. `from_id` buit usa l'escena actual.
func try_fast_travel(to_id: StringName, from_id: StringName = &"") -> Dictionary:
	# Final ocult de la Guàrdia: amb la península en flames no hi ha viatge.
	if DialogueManager != null \
			and bool(DialogueManager.get_flag("final_guarda_actiu", false)):
		return {"ok": false,
			"reason": "El cel és en flames. No hi ha cap camí que porti enlloc."}
	var origin := from_id
	if origin == &"":
		origin = current_provincial_location()
	var result := evaluate_fast_travel(origin, to_id)
	if not bool(result.get("ok", false)):
		return result
	var rations := int(result.get("rations", 0))
	if rations > 0 and not remove_item(ProvincialMapDataScript.RATION_ID, rations):
		result["ok"] = false
		result["reason"] = "No tens prou racions per pagar el viatge."
		return result
	lose_health_travelling(float(result["health_loss"]))
	set_pending_arrival(StringName(result.get("arrival", &"")))
	return result


## Salut que costa un viatge dur, com a part de la màxima. Mai no mata.
func travel_wound(part: float) -> float:
	var hp := health.current_hp()
	return hp - maxf(minf(hp, health.max_hp() * MARCH_MIN_HP), hp - health.max_hp() * part)


func lose_health_travelling(amount: float) -> void:
	if amount <= 0.0:
		return
	health.set_current_hp(health.current_hp() - amount)
	health_changed.emit(health.current_hp(), health.max_hp())


# --- Cases de El Raso ---------------------------------------------------------

## Fixa quina casa s'obre (la crida `HouseDoor` abans de la transició).
func set_current_house(house_id: StringName) -> void:
	current_house = house_id


## Desa els testimonis que han vist el jugador obrir la porta de la casa.
func set_house_witnesses(witnesses: Array) -> void:
	house_witnesses = witnesses.duplicate(true)


## Retorna els testimonis pendents i buida la llista (només es consumeixen un cop).
func take_house_witnesses() -> Array:
	var witnesses := house_witnesses
	house_witnesses = []
	return witnesses


## Barra una casa durant el dia de joc actual. L'endemà deixa d'estar barrada.
func bar_house(house_id: StringName) -> void:
	if house_id == &"":
		return
	barred_houses[String(house_id)] = _current_game_day()


## Cert si la casa ha estat barrada pel seu propietari avui.
func is_house_barred(house_id: StringName) -> bool:
	if house_id == &"":
		return false
	var barred_day := int(barred_houses.get(String(house_id), -1))
	return barred_day == _current_game_day()


## Dia de joc actual segons `DayNight`. Si el rellotge no hi és (per exemple,
## en una prova aïllada), es considera el dia 1.
func is_door_unlocked(lock_id: StringName) -> bool:
	return unlocked_doors.has(String(lock_id))


## Deixa oberta per sempre la porta (o portes) d'aquest pany.
func unlock_door(lock_id: StringName) -> void:
	unlocked_doors[String(lock_id)] = true


func _current_game_day() -> int:
	var clock := get_node_or_null("/root/DayNight")
	if clock == null:
		return 1
	return int(clock.get("day"))


## Crea un personatge nou de zero (des de la pantalla de creació): reinicia
## atributs, salut, inventari, equipament i Vaines, i aplica el nom, el gènere,
## l'origen i els punts repartits. Deixa la salut a plena.
##
## `allocations` és un diccionari atribut → valor (els atributs que faltin es
## queden al valor base de creació). Els valors es retallen a 0..100.
## `origin_id` aplica els avantatges inicials de l'origen (`Origin`): Vaines
## extra i relacions amb faccions.
## `talent_id` és el talent bàsic triat a la creació; si és vàlid, s'aprèn i
## consumeix el punt de talent inicial. Si es deixa buit, el punt queda pendent.
func start_new_character(
	new_name: String,
	gender: StringName,
	allocations: Dictionary = {},
	origin_id: StringName = &"",
	talent_id: StringName = &"",
	appearance: Dictionary = {}
) -> void:
	var clean := new_name.strip_edges()
	character_name = clean if not clean.is_empty() else DEFAULT_CHARACTER_NAME
	character_uid = "%d-%d" % [int(Time.get_unix_time_from_system()), randi()]
	character_gender = gender if gender in GENDERS else GENDER_MALE
	character_origin = Origin.sanitize(origin_id)
	woke_up = false
	pending_arrival = &""
	dead_enemies.clear()
	looted_items.clear()
	_reset_faction_alerts()
	_reset_clock()
	_reset_mayor_departure()
	_reset_chronicle()
	_reset_shops()
	set_flashlight(false)

	# Estat nou: estadístiques, salut i inventari nets.
	_reset_character_state()
	_apply_character_appearance(appearance, character_gender)
	_connect_signals()
	for attr in Attribute.ALL:
		var value := int(allocations.get(attr, CharacterStats.CREATION_BASE))
		stats.set_attribute(attr, value)
	stats.unspent_points = 0
	_apply_origin_bonuses()
	# El talent triat a la creació gasta el punt inicial. Si no se n'ha triat
	# cap (o l'id no és vàlid), el punt queda disponible per a la pantalla C.
	if Talent.is_valid(talent_id):
		learn_talent(talent_id)
	# Supervivència o Pell dura poden haver canviat els PV màxims: omplim la salut.
	health.revive(1.0)
	inventory.max_weight = carry_capacity()

	# Notifiquem tota la interfície de l'estat nou.
	health_changed.emit(health.current_hp(), health.max_hp())
	xp_changed.emit(stats.xp, stats.xp_to_next_level())
	points_changed.emit(0)
	talent_points_changed.emit(stats.talent_points)
	inventory_changed.emit()
	vaines_changed.emit(inventory.vaines)
	equipment_changed.emit(SLOT_WEAPON, &"")
	equipment_changed.emit(SLOT_ARMOR, &"")
	equipment_changed.emit(SLOT_TOP, &"")
	equipment_changed.emit(SLOT_BOTTOM, &"")
	equipment_changed.emit(SLOT_HEAD, &"")
	equipment_changed.emit(SLOT_FACE, &"")
	hotbar_changed.emit()
	_start_radio()


## Aplica els avantatges inicials de l'origen triat: Vaines extra i punts de
## relació amb faccions. S'ha de cridar després de `_connect_signals()` perquè
## la interfície rebi els canvis.
func _apply_origin_bonuses() -> void:
	if character_origin.is_empty():
		return
	var extra_vaines := Origin.starting_vaines(character_origin)
	if extra_vaines > 0:
		inventory.add_vaines(extra_vaines)
	var relations_bonus := Origin.starting_relations(character_origin)
	for faction in relations_bonus.keys():
		change_faction_relation(StringName(faction), int(relations_bonus[faction]))
	var attribute_bonus := Origin.starting_attributes(character_origin)
	for attr in attribute_bonus.keys():
		if stats != null:
			stats.set_attribute(
				StringName(attr),
				stats.get_attribute(StringName(attr)) + int(attribute_bonus[attr])
			)


## Prepara l'estat per a la missió d'introducció (la mansió): personatge encara
## per crear, mode de primera missió actiu i salut, inventari i equipament nets.
## El nom i el gènere es triaran a la creació de personatge quan el jugador mori.
func start_intro_character() -> void:
	character_name = ""
	character_uid = ""
	character_gender = GENDER_MALE
	character_origin = &""
	first_mission = true
	modal_open = false
	woke_up = false
	pending_arrival = &""
	dead_enemies.clear()
	looted_items.clear()
	_reset_faction_alerts()
	_reset_clock()
	_reset_mayor_departure()
	_reset_chronicle()
	_reset_shops()
	set_flashlight(false)
	_reset_character_state()
	_connect_signals()
	health_changed.emit(health.current_hp(), health.max_hp())
	xp_changed.emit(stats.xp, stats.xp_to_next_level())
	points_changed.emit(stats.unspent_points)
	talent_points_changed.emit(stats.talent_points)
	inventory_changed.emit()
	vaines_changed.emit(inventory.vaines)
	equipment_changed.emit(SLOT_WEAPON, &"")
	equipment_changed.emit(SLOT_ARMOR, &"")
	equipment_changed.emit(SLOT_TOP, &"")
	equipment_changed.emit(SLOT_BOTTOM, &"")
	equipment_changed.emit(SLOT_HEAD, &"")
	equipment_changed.emit(SLOT_FACE, &"")
	hotbar_changed.emit()
	_stop_radio()


# --- Guardat i càrrega --------------------------------------------------------

## Estat serialitzable del personatge (sense món, missions, botigues ni rellotge;
## això ho afegeix `SaveGame`). Els `ItemDef` modificats es guarden a part com a
## variants per poder reconstruir-los abans de l'inventari.
func to_save_data() -> Dictionary:
	var attributes := {}
	for key in stats.attributes.keys():
		attributes[String(key)] = int(stats.attributes[key])
	var equipment := {}
	var equipment_uids := {}
	for slot in EQUIP_SLOTS:
		equipment[String(slot)] = String(_equipped.get(slot, &""))
		equipment_uids[String(slot)] = int(_equipped_uid.get(slot, 0))
	var relation_values := {}
	for key in relations.values.keys():
		relation_values[String(key)] = int(relations.values[key])
	var talents: Array[String] = []
	for talent_id in learned_talents:
		talents.append(String(talent_id))
	return {
		"character": {
			"name": character_name,
			"uid": character_uid,
			"gender": String(character_gender),
			"origin": String(character_origin),
			"skin_tone": character_skin_tone,
			"hair_style": character_hair_style,
			"hair_tone": character_hair_tone,
			"beard_style": character_beard_style,
			"beard_tone": character_beard_tone,
			"face_shape": character_face_shape,
			"age": character_age,
			"scar": character_scar,
			"face_traits": character_face_traits,
			"build": character_build,
			"first_mission": first_mission,
			"woke_up": woke_up,
			"flashlight_on": flashlight_on,
			"pinned_recipe": String(pinned_recipe),
			"last_stand_day": _last_stand_day,
		},
		"stats": {
			"level": stats.level,
			"xp": stats.xp,
			"unspent_points": stats.unspent_points,
			"talent_points": stats.talent_points,
			"attributes": attributes,
		},
		"health": {"current_hp": health.current_hp()},
		"inventory": inventory.to_save_data(),
		"talents": talents,
		"equipment": equipment,
		"equipment_uids": equipment_uids,
		"hotbar": _serialize_hotbar(),
		"magazines": _magazines.to_save_data(),
		"drugs": _tiza_effects.to_save_data(),
		"digestion": digestion.pending,
		"relations": relation_values,
		"variants": _collect_item_variants(),
		"world": {
			"dead_enemies": _serialize_dead_enemies(),
			"actor_states": actor_states.duplicate(true),
			"crimes": crimes.to_save_data(),
			"building": building.to_save_data(),
			"optics": optics.to_save_data(),
			"vehicles": vehicles.to_save_data(),
			"road": road.to_save_data(),
			"looted_items": looted_items.duplicate(true),
			"barred_houses": barred_houses.duplicate(true),
			"unlocked_doors": unlocked_doors.keys(),
			"current_house": String(current_house),
			"provincial_locations": _provincial_locations.duplicate(true),
			"visited_zones": visited_zones.duplicate(true),
			"discovered_map_rooms": _discovered_map_rooms.duplicate(true),
		},
	}


## Identificador del personatge d'una partida desada. Les partides anteriors a
## `uid` fan servir el nom, l'única dada que els distingia.
static func saved_character_uid(character: Dictionary) -> String:
	var uid := String(character.get("uid", ""))
	return uid if not uid.is_empty() else "nom:" + String(character.get("name", ""))


## Restaura l'estat desat. Les variants d'objecte s'han de reconstruir a
## `ItemDB` abans de cridar-ho (ho fa `SaveGame`).
func restore_from_save_data(data: Dictionary) -> bool:
	if not data.has("character") or not data.has("inventory"):
		return false
	_reset_character_state(false)
	var character: Dictionary = data.get("character", {})
	character_name = String(character.get("name", DEFAULT_CHARACTER_NAME))
	character_uid = saved_character_uid(character)
	var gender := StringName(String(character.get("gender", GENDER_MALE)))
	character_gender = gender if gender in GENDERS else GENDER_MALE
	character_origin = Origin.sanitize(StringName(String(character.get("origin", ""))))
	if character.has("skin_tone") or character.has("face_shape"):
		_apply_character_appearance(character, character_gender)
	else:
		_apply_character_appearance({}, character_gender)
	first_mission = bool(character.get("first_mission", false))
	woke_up = bool(character.get("woke_up", true))
	flashlight_on = bool(character.get("flashlight_on", false))
	var pinned := StringName(String(character.get("pinned_recipe", "")))
	pinned_recipe = pinned if not pinned.is_empty() and not Crafting.recipe(pinned).is_empty() else &""
	_last_stand_day = int(character.get("last_stand_day", -1))
	_restore_hotbar(data.get("hotbar", []))

	var stats_data: Dictionary = data.get("stats", {})
	stats.level = maxi(1, int(stats_data.get("level", 1)))
	stats.xp = maxi(0, int(stats_data.get("xp", 0)))
	stats.unspent_points = maxi(0, int(stats_data.get("unspent_points", 0)))
	stats.talent_points = maxi(0, int(stats_data.get("talent_points", 0)))
	var attributes: Dictionary = stats_data.get("attributes", {})
	for attr in Attribute.ALL:
		stats.attributes[attr] = clampi(
			int(attributes.get(String(attr), 0)),
			Attribute.MIN_VALUE,
			Attribute.MAX_VALUE
		)

	learned_talents.clear()
	for raw in data.get("talents", []):
		var talent_id := StringName(String(raw))
		if Talent.is_valid(talent_id) and not learned_talents.has(talent_id):
			learned_talents.append(talent_id)
	_sync_talent_max_hp()

	var health_data: Dictionary = data.get("health", {})
	health.set_current_hp(maxf(1.0, float(health_data.get("current_hp", health.max_hp()))))
	var inventory_data: Dictionary = data.get("inventory", {})
	inventory.restore_from_save_data(inventory_data)
	inventory.max_weight = carry_capacity()

	relations.reset()
	var relation_values: Dictionary = data.get("relations", {})
	for key in relation_values.keys():
		relations.set_relation(StringName(String(key)), int(relation_values[key]))

	_equipped = {SLOT_WEAPON: &"", SLOT_ARMOR: &"", SLOT_TOP: &"", SLOT_BOTTOM: &"", SLOT_HEAD: &"", SLOT_FACE: &""}
	_equipped_uid = {SLOT_WEAPON: 0, SLOT_ARMOR: 0, SLOT_TOP: 0, SLOT_BOTTOM: 0, SLOT_HEAD: 0, SLOT_FACE: 0}
	var equipment: Dictionary = data.get("equipment", {})
	var equipment_uids: Dictionary = data.get("equipment_uids", {})
	for slot in EQUIP_SLOTS:
		var item_id := StringName(String(equipment.get(String(slot), "")))
		if item_id.is_empty() or ItemDB.by_id(item_id) == null \
				or not inventory.has_item(item_id):
			continue
		var index := -1
		var wanted_uid := int(equipment_uids.get(String(slot), 0))
		if wanted_uid > 0:
			var uid_index := inventory.index_of_uid(wanted_uid)
			if uid_index >= 0:
				var uid_def := inventory.stack_at(uid_index).get("def", null) as ItemDef
				if uid_def != null and uid_def.id == item_id:
					index = uid_index
		if index < 0:
			index = inventory.stack_index_of(item_id)
		if index < 0:
			continue
		_equipped[slot] = item_id
		_equipped_uid[slot] = inventory.uid_at(index)

	_magazines.restore(data.get("magazines", {}), inventory)
	var drugs: Dictionary = data.get("drugs", {})
	_tiza_effects.restore_from_save_data(drugs)
	digestion.pending = float(data.get("digestion", 0.0))

	var world: Dictionary = data.get("world", {})
	dead_enemies.clear()
	var dead: Dictionary = world.get("dead_enemies", {})
	for key in dead.keys():
		var entry: Dictionary = dead[key]
		var raw_pos: Array = entry.get("position", [0.0, 0.0, 0.0])
		var pos := Vector3(
			float(raw_pos[0]) if raw_pos.size() > 0 else 0.0,
			float(raw_pos[1]) if raw_pos.size() > 1 else 0.0,
			float(raw_pos[2]) if raw_pos.size() > 2 else 0.0
		)
		dead_enemies[String(key)] = {
			"position": pos,
			"yaw": float(entry.get("yaw", 0.0)),
			"scene": String(entry.get("scene", "")),
		}
	actor_states = (world.get("actor_states", {}) as Dictionary).duplicate(true)
	crimes.restore(world.get("crimes", {}))
	building.restore(world.get("building", {}))
	optics.restore(world.get("optics", {}))
	vehicles.restore(world.get("vehicles", {}))
	road.restore(world.get("road", {}))
	looted_items.clear()
	var loot: Dictionary = world.get("looted_items", {})
	for key in loot.keys():
		looted_items[String(key)] = loot[key]
	unlocked_doors.clear()
	for lock_id in world.get("unlocked_doors", []):
		unlocked_doors[String(lock_id)] = true
	barred_houses.clear()
	var barred: Dictionary = world.get("barred_houses", {})
	for key in barred.keys():
		barred_houses[String(key)] = int(barred[key])
	_provincial_locations.clear()
	var saved_locations = world.get("provincial_locations", {})
	if saved_locations is Dictionary:
		for key in saved_locations.keys():
			var location_id := StringName(String(key))
			if bool(saved_locations[key]) and ProvincialMapDataScript.has_location(location_id):
				_provincial_locations[String(location_id)] = true
	# Migració de partides velles: amb Barcelona descoberta, l'Hospital Universitari
	# també hi és (no es pot esperar que es torni a descobrir la capital).
	if _provincial_locations.has("barcelona") and ProvincialMapDataScript.has_location(&"hospital_universitari"):
		_provincial_locations["hospital_universitari"] = true
	if _provincial_locations.is_empty():
		_provincial_locations[String(ProvincialMapDataScript.STARTING_LOCATION)] = true
	current_house = StringName(String(world.get("current_house", "")))
	visited_zones.clear()
	var saved_visited = world.get("visited_zones", {})
	if saved_visited is Dictionary:
		for key in saved_visited.keys():
			if bool(saved_visited[key]):
				visited_zones[String(key)] = true
	_discovered_map_rooms.clear()
	var saved_discovered = world.get("discovered_map_rooms", {})
	if saved_discovered is Dictionary:
		for map_key in saved_discovered.keys():
			var map_id := String(map_key)
			if not MapDataScript.MAPS.has(map_id):
				continue
			var room_map = saved_discovered[map_key]
			if not (room_map is Dictionary):
				continue
			var clean: Dictionary = {}
			for room_key in room_map.keys():
				if bool(room_map[room_key]):
					clean[String(room_key)] = true
			if not clean.is_empty():
				_discovered_map_rooms[map_id] = clean
	# Partides antigues: si ja s'havia visitat un interior, completa les zones
	# enllaçades del mapa exterior que abans no es marcaven.
	for map_key in _discovered_map_rooms.keys():
		_expand_visit_zones(String(map_key))
	house_witnesses = []
	pending_arrival = &""
	blocking = false
	stamina.reset()
	clear_modals()
	_connect_signals()

	health_changed.emit(health.current_hp(), health.max_hp())
	xp_changed.emit(stats.xp, stats.xp_to_next_level())
	points_changed.emit(stats.unspent_points)
	talent_points_changed.emit(stats.talent_points)
	inventory_changed.emit()
	vaines_changed.emit(inventory.vaines)
	for slot in EQUIP_SLOTS:
		equipment_changed.emit(slot, _equipped.get(slot, &""))
	for key in relations.values.keys():
		faction_relation_changed.emit(StringName(key), int(relations.values[key]))
	flashlight_changed.emit(flashlight_on)
	pinned_recipe_changed.emit(pinned_recipe)
	hotbar_changed.emit()
	_start_radio()
	return true


## Variants modificades que cal registrar a `ItemDB` abans de restaurar
## l'inventari. Només calen les dades que no es poden derivar de l'objecte base.
func _collect_item_variants() -> Dictionary:
	var variants := {}
	for slot in EQUIP_SLOTS:
		var equipped := equipped_def(slot)
		if equipped != null and equipped.is_modified():
			variants[String(equipped.id)] = _variant_spec(equipped)
	for stack in inventory.stacks():
		var def := stack.get("def", null) as ItemDef
		if def != null and def.is_modified():
			variants[String(def.id)] = _variant_spec(def)
	for id in vehicles.cargo_ids():
		var stored := ItemDB.by_id(id)
		if stored != null and stored.is_modified():
			variants[String(id)] = _variant_spec(stored)
	return variants


func _variant_spec(def: ItemDef) -> Dictionary:
	var mods: Array[String] = []
	for mod_id in def.mods:
		mods.append(String(mod_id))
	return {
		"base_item_id": String(def.base_item_id),
		"mods": mods,
		"custom_name": def.custom_name,
		"display_name": def.display_name,
	}


func _serialize_dead_enemies() -> Dictionary:
	var out := {}
	for key in dead_enemies.keys():
		var entry: Dictionary = dead_enemies[key]
		var pos: Vector3 = entry.get("position", Vector3.ZERO)
		out[String(key)] = {
			"position": [pos.x, pos.y, pos.z],
			"yaw": float(entry.get("yaw", 0.0)),
			"scene": String(entry.get("scene", "")),
		}
	return out


# --- API curta ---------------------------------------------------------------

func gain_xp(base_amount: int) -> int:
	return stats.gain_xp(base_amount)

func allocate_point(attr: StringName) -> bool:
	return stats.allocate_point(attr)

func allocate_points(attr: StringName, count: int = 1) -> int:
	return stats.allocate_points(attr, count)

func get_attribute(attr: StringName) -> int:
	return stats.get_attribute(attr)


# --- Talents ------------------------------------------------------------------

## Cert si el personatge ha après aquest talent.
func has_talent(talent_id: StringName) -> bool:
	return learned_talents.has(talent_id)


## Punts de talent pendents de gastar.
func talent_points() -> int:
	return stats.talent_points if stats != null else 0


## Cert si es pot aprendre el talent ara mateix: ha d'existir, no tenir-lo ja,
## haver-hi punts i complir el mínim d'habilitat.
func can_learn_talent(talent_id: StringName) -> bool:
	if stats == null or not Talent.is_valid(talent_id):
		return false
	if has_talent(talent_id):
		return false
	if stats.talent_points < Talent.cost(talent_id):
		return false
	var ability := Talent.ability_of(talent_id)
	return stats.get_attribute(ability) >= Talent.min_ability(talent_id)


## Aprèn un talent i gasta els punts que costa. Retorna cert si s'ha après.
func learn_talent(talent_id: StringName) -> bool:
	if not can_learn_talent(talent_id):
		return false
	if not stats.spend_talent_points(Talent.cost(talent_id)):
		return false
	learned_talents.append(talent_id)
	_sync_talent_max_hp()
	talent_learned.emit(talent_id)
	return true


## Vaines que costa tornar a repartir els talents.
func respec_cost() -> int:
	return stats.level * Talent.RESPEC_COST_PER_LEVEL


## Cert si es poden tornar a repartir ara: cal tenir-ne, poder-ho pagar i no
## estar en perill.
func can_respec_talents() -> bool:
	return not learned_talents.is_empty() and inventory.vaines >= respec_cost() \
		and Rest.is_safe(get_tree())


## Desaprèn tots els talents, en torna els punts i cobra les Vaines.
func respec_talents() -> bool:
	if not can_respec_talents() or not inventory.spend_vaines(respec_cost()):
		return false
	for talent_id in learned_talents:
		stats.talent_points += Talent.cost(talent_id)
	learned_talents.clear()
	_sync_talent_max_hp()
	talent_points_changed.emit(stats.talent_points)
	return true


## Valor d'un atribut per als controls de diàleg. Veu ferma suma 10 punts
## efectius d'Autoritat només aquí, sense modificar l'atribut real.
func get_dialogue_attribute(attr: StringName) -> int:
	var value := get_attribute(attr)
	if attr == Attribute.AUTORITAT and has_talent(Talent.VEU_FERMA):
		value += Talent.AUTHORITY_DIALOGUE_BONUS
	return value


## Multiplicador de mal del jugador segons els talents ofensius (Tirador,
## Pólvora bruta i Sobrecàrrega). És 1.0 si no en té cap de corresponent.
func attack_talent_multiplier(damage_type: StringName) -> float:
	var dtype := Attribute.sanitize(damage_type)
	var talent_id := StringName(Talent.DAMAGE_TALENTS.get(dtype, &""))
	if talent_id != &"" and has_talent(talent_id):
		return 1.0 + Talent.DAMAGE_BONUS
	return 1.0


## Multiplicador de desgast de les armes (Manteniment).
func wear_talent_multiplier() -> float:
	if has_talent(Talent.MANTENIMENT):
		return 1.0 - Talent.WEAR_REDUCTION
	return 1.0


## Multiplicador de preu de compra (Regateig).
func market_buy_multiplier() -> float:
	if has_talent(Talent.REGATEIG):
		return Talent.MARKET_BUY_MULT
	return 1.0


## Multiplicador de preu de venda (Regateig).
func market_sell_multiplier() -> float:
	if has_talent(Talent.REGATEIG):
		return Talent.MARKET_SELL_MULT
	return 1.0


## Sincronitza el bonus de PV màxims que depèn dels talents.
func _sync_talent_max_hp() -> void:
	if health == null:
		return
	health.set_bonus_max_hp(Talent.MAX_HP_BONUS if has_talent(Talent.PELL_DURA) else 0.0)


# --- Faccions -----------------------------------------------------------------

## Relació actual amb una facció (-100..+100).
func get_faction_relation(faction: StringName) -> int:
	return relations.get_relation(faction)


## Fixa la relació amb una facció. Retorna el valor final ja retallat.
func set_faction_relation(faction: StringName, value: int) -> int:
	return relations.set_relation(faction, value)


## Suma punts de relació amb una facció. Retorna el canvi realment aplicat.
func change_faction_relation(faction: StringName, delta: int) -> int:
	return relations.add_relation(faction, delta)


func take_damage(damage_type: StringName, base_amount: float, source_position: Vector3 = Vector3.ZERO) -> float:
	var dtype := Attribute.sanitize(damage_type)
	# Mode invencible del menú de trampes: cap mal no arriba a la salut.
	if (cheat_invincible or GameSettings.is_invincible()) and base_amount > 0.0:
		return 0.0
	# El bloqueig només atura els cops cos a cos (mal de Violència). Els trets
	# i les armes de Plom, Rovell o Voltage el travessen, però Guàrdia ferma
	# en redueix una part. Només protegeix de cara i mentre quedi resistència:
	# si la guàrdia es trenca, passa la part que no s'ha pogut pagar.
	if blocking and dtype == Attribute.VIOLENCIA and base_amount > 0.0 \
			and _faces_attack(source_position):
		var stopped := stamina.block(base_amount)
		if stopped > 0.0:
			damage_blocked.emit(dtype)
		if stopped >= 1.0:
			return 0.0
		base_amount *= 1.0 - stopped
	return _apply_health_damage(dtype, base_amount, source_position)


## Cert si el jugador mira cap al cop. Un cop sense origen conegut compta com a
## frontal.
func _faces_attack(source_position: Vector3) -> bool:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if source_position == Vector3.ZERO or player == null or not player.is_inside_tree():
		return true
	return Combat.is_frontal(player, source_position)


## Mal de caiguda: no es pot bloquejar amb l'arma, però l'armadura de
## Violència, l'Últim alè i el mode invencible hi actuen com a qualsevol mal.
func take_fall_damage(base_amount: float, source_position: Vector3 = Vector3.ZERO) -> float:
	if base_amount <= 0.0 or cheat_invincible or GameSettings.is_invincible():
		return 0.0
	return _apply_health_damage(Attribute.VIOLENCIA, base_amount, source_position)


func _apply_health_damage(dtype: StringName, base_amount: float, source_position: Vector3) -> float:
	var amount := maxf(0.0, base_amount)
	if amount > 0.0:
		# L'armadura (roba equipada) bloqueja el seu percentatge abans dels
		# talents. Els atributs de combat no redueixen el mal rebut: tota la
		# defensa innata del jugador és l'armadura, el bloqueig i els talents.
		amount *= (1.0 - armor_protection(dtype)) * GameSettings.damage_mult("taken")
		last_damage_source = source_position
		if dtype == Attribute.VOLTAGE and has_talent(Talent.AILLAMENT):
			amount *= 1.0 - Talent.VOLTAGE_REDUCTION
		if blocking and has_talent(Talent.GUARDIA_FERMA) \
				and dtype in [Attribute.PLOM, Attribute.ROVELL, Attribute.VOLTAGE]:
			amount *= Talent.BLOCK_RANGED_MULT
		if has_talent(Talent.ULTIM_ALE) and _can_trigger_last_stand(dtype, amount):
			_last_stand_day = _current_game_day()
			talent_triggered.emit(Talent.ULTIM_ALE)
			return health.take_damage(dtype, amount, 1.0)
	return health.take_damage(dtype, amount)


## Cert si Últim alè pot evitar aquest cop letal: no s'ha usat avui i el mal
## (després de resistències i talents) deixaria el jugador a 0 PV o menys.
func _can_trigger_last_stand(dtype: StringName, amount: float) -> bool:
	if health == null or health.is_dead():
		return false
	if _last_stand_day == _current_game_day():
		return false
	return health.current_hp() - health.compute_damage(dtype, amount) <= 0.0

func heal(base_amount: float) -> float:
	return health.heal(base_amount)


## Restaura la salut al màxim (botó de curació del menú de trampes). Retorna
## els PV recuperats.
func cheat_full_heal() -> float:
	if health == null:
		return 0.0
	var before := health.current_hp()
	health.revive(1.0)
	return health.current_hp() - before

func is_dead() -> bool:
	return health.is_dead()


# --- Llanterna ----------------------------------------------------------------

## Encén o apaga la llanterna del jugador. El senyal `flashlight_changed` fa
## que el focus de la càmera i els enemics s'actualitzin a l'hora.
func set_flashlight(on: bool) -> void:
	if flashlight_on == on:
		return
	flashlight_on = on
	flashlight_changed.emit(on)


## Commuta la llanterna i retorna el nou estat (cert = encesa).
func toggle_flashlight() -> bool:
	set_flashlight(not flashlight_on)
	return flashlight_on


## Fixa (o treu, amb id buit) la recepta que es mostra al HUD. Retorna cert si
## el canvi és vàlid; les receptes desconegudes s'ignoren.
func set_pinned_recipe(recipe_id: StringName) -> bool:
	if not recipe_id.is_empty() and Crafting.recipe(recipe_id).is_empty():
		return false
	if pinned_recipe == recipe_id:
		return true
	pinned_recipe = recipe_id
	pinned_recipe_changed.emit(pinned_recipe)
	return true


## Commuta la recepta fixada: si ja era la mateixa la treu; si no, la fixa.
## Retorna la recepta que queda fixada (buit si no n'hi ha cap).
func toggle_pinned_recipe(recipe_id: StringName) -> StringName:
	if recipe_id.is_empty() or Crafting.recipe(recipe_id).is_empty():
		return pinned_recipe
	set_pinned_recipe(&"" if pinned_recipe == recipe_id else recipe_id)
	return pinned_recipe


# --- Inventari i càrrega ------------------------------------------------------

## Pes que pots carregar, segons la força bruta (Violència).
func carry_capacity() -> float:
	return BASE_CARRY_WEIGHT + float(stats.get_attribute(Attribute.VIOLENCIA)) * CARRY_WEIGHT_PER_POINT


func add_item(def: ItemDef, count: int = 1) -> bool:
	return inventory.add_item(def, count)


## Afegeix objectes ignorant el límit de pes. Només per al menú de trampes:
## `add_item` és el camí normal i respecta la capacitat de càrrega.
func force_add_item(def: ItemDef, count: int = 1, durability: float = -1.0) -> bool:
	return inventory.force_add_item(def, count, durability)


func remove_item(id_or_def, count: int = 1) -> bool:
	return inventory.remove_item(id_or_def, count)


func has_item(id_or_def, count: int = 1) -> bool:
	return inventory.has_item(id_or_def, count)


# --- Mercat (Vaines) ----------------------------------------------------------

## Preu de compra d'un objecte segons el teu Mercat negre i Regateig.
func buy_price(def: ItemDef) -> int:
	return Market.buy_price(
		def.base_value, stats.get_attribute(Attribute.MERCAT_NEGRE), market_buy_multiplier()
	)


## Preu de venda d'un objecte segons el teu Mercat negre i Regateig.
func sell_price(def: ItemDef) -> int:
	return Market.sell_price(
		def.base_value, stats.get_attribute(Attribute.MERCAT_NEGRE), market_sell_multiplier()
	)


## Compra `count` unitats: descompta Vaines i les afegeix a l'inventari.
func buy_item(def: ItemDef, count: int = 1) -> bool:
	if def == null or count <= 0:
		return false
	var cost := buy_price(def) * count
	if not inventory.has_vaines(cost):
		return false
	if not inventory.has_room(def, count):
		return false
	inventory.spend_vaines(cost)
	inventory.add_item(def, count)
	return true


## Ven `count` unitats: les treu de l'inventari i et paga amb Vaines.
func sell_item(id_or_def, count: int = 1) -> bool:
	var def := _resolve_def(id_or_def)
	if def == null or count <= 0:
		return false
	if not inventory.has_item(def.id, count):
		return false
	inventory.remove_item(def.id, count)
	inventory.add_vaines(sell_price(def) * count)
	return true


## Dona Vaines (botí, recompenses). Quantitat positiva.
func add_vaines(amount: int) -> void:
	inventory.add_vaines(amount)


# --- Enemics persistents ------------------------------------------------------

## Marca un enemic persistent com a mort i guarda on ha caigut. Així, en tornar
## a carregar l'escena, no torna a aparèixer viu i s'hi col·loca el cadàver.
## `scene_id` (opcional) és la ruta de l'escena on ha caigut; serveix perquè un
## personatge que apareix en diverses escenes (la Pilar) no surti com a cadàver
## a l'escena equivocada.
func mark_enemy_dead(enemy_id: StringName, pos: Vector3, yaw: float, scene_id: String = "") -> void:
	dead_enemies[String(enemy_id)] = {
		"position": pos,
		"yaw": yaw,
		"scene": scene_id,
	}


## Cert si l'enemic persistent ja ha estat mort en aquesta partida.
func is_enemy_dead(enemy_id: StringName) -> bool:
	return dead_enemies.has(String(enemy_id))


## Dades del cadàver d'un enemic persistent ({} si és viu).
func get_dead_enemy(enemy_id: StringName) -> Dictionary:
	return dead_enemies.get(String(enemy_id), {}) as Dictionary


## Esborra el registre d'enemics morts (personatge nou).
func clear_dead_enemies() -> void:
	dead_enemies.clear()
	_tiza_effects.reset()


# --- Loot persistent del m��n --------------------------------------------------
func _loot_key(id) -> String:
	return String(id)


func mark_pickup_taken(pickup_id) -> void:
	if pickup_id == null:
		return
	var key := _loot_key(pickup_id)
	if key.is_empty():
		return
	looted_items[key] = true


func is_pickup_taken(pickup_id) -> bool:
	if pickup_id == null:
		return false
	var key := _loot_key(pickup_id)
	var v = looted_items.get(key, null)
	if v == null:
		return false
	if v is bool:
		return bool(v)
	if v is Dictionary:
		return bool((v as Dictionary).get("taken", false)) or bool((v as Dictionary).get("opened", false))
	return true


func mark_container_opened(container_id, state: Dictionary = {}) -> void:
	if container_id == null:
		return
	var key := _loot_key(container_id)
	if key.is_empty():
		return
	var merged: Dictionary = {"opened": true, "loot_rolled": true, "rolled": []}
	for k in state.keys():
		merged[k] = state[k]
	if not merged.has("opened"):
		merged["opened"] = true
	looted_items[key] = merged


func get_container_state(container_id) -> Dictionary:
	if container_id == null:
		return {}
	var key := _loot_key(container_id)
	var v = looted_items.get(key, null)
	if v == null:
		return {}
	if v is Dictionary:
		return (v as Dictionary).duplicate(true)
	if v is bool and bool(v):
		return {"opened": true, "loot_rolled": true, "rolled": []}
	return {}


## Resol un ItemDef o id a una definició. Si és id, busca a la base de dades.
func _resolve_def(id_or_def) -> ItemDef:
	if id_or_def is ItemDef:
		return id_or_def as ItemDef
	return ItemDB.by_id(id_or_def as StringName)


# --- Equipament ---------------------------------------------------------------

## Ranura on es pot equipar una categoria d'objecte (&"" si no és equipable).
static func slot_for_category(category: ItemDef.Category) -> StringName:
	match category:
		ItemDef.Category.WEAPON: return SLOT_WEAPON
		ItemDef.Category.ARMOR: return SLOT_ARMOR
		_: return &""


## Cert si l'objecte es pot equipar (arma, armadura o peça de roba).
func is_equipable(def: ItemDef) -> bool:
	return def != null and not slot_for_def(def).is_empty()


## Ranura efectiva d'un objecte: el camp `equip_slot` de la definició (roba
## modular: top/bottom) o, si és buit, la de la seva categoria.
static func slot_for_def(def: ItemDef) -> StringName:
	if def == null:
		return &""
	if not def.effective_slot().is_empty():
		return def.effective_slot()
	return slot_for_category(def.category)


## Cert si la ranura és de roba (les peces de dalt i de baix coexistents).
static func is_clothing_slot(slot: StringName) -> bool:
	return slot == SLOT_TOP or slot == SLOT_BOTTOM


## L'id equipat a una ranura (&"" si buit).
func equipped_id(slot: StringName) -> StringName:
	return _equipped.get(slot, &"")


## UID de la pila concreta equipada a una ranura (0 si buit).
func equipped_uid(slot: StringName) -> int:
	return int(_equipped_uid.get(slot, 0))


## UID de l'exemplar d'arma equipat (0 si no n'hi ha cap).
func equipped_weapon_uid() -> int:
	return equipped_uid(SLOT_WEAPON)


## Durabilitat de l'exemplar d'arma equipat (-1 si no és una arma durable).
func equipped_weapon_durability() -> float:
	var weapon := equipped_weapon()
	if weapon == null or not weapon.is_durable():
		return -1.0
	var uid := equipped_weapon_uid()
	if uid > 0:
		var current := inventory.durability_of_uid(uid)
		if current >= 0.0:
			return current
	return inventory.durability_of(weapon.id)


## La definició equipada a una ranura (null si buit).
func equipped_def(slot: StringName) -> ItemDef:
	var id: StringName = equipped_id(slot)
	if id.is_empty():
		return null
	return ItemDB.by_id(id)


## L'arma equipada (null si no n'hi ha cap).
func equipped_weapon() -> ItemDef:
	return equipped_def(SLOT_WEAPON)


## Peces equipades que poden protegir (tot menys l'arma): armadura, roba de
## dalt i roba de baix. Les que no tenen protecció simplement sumen 0.
func equipped_armor_defs() -> Array[ItemDef]:
	var defs: Array[ItemDef] = []
	for slot in EQUIP_SLOTS:
		if slot == SLOT_WEAPON:
			continue
		var def := equipped_def(slot)
		if def != null:
			defs.append(def)
	return defs


## Percentatge enter (0..40) de mal bloquejat per la roba equipada contra un
## tipus de mal. Les peces se sumen i el total es tapa a 40 % (`Armor`).
func armor_protection_percent(damage_type: StringName) -> int:
	return Armor.combined_percent(equipped_armor_defs(), damage_type)


## Fracció [0..0,40] de mal bloquejada per la roba equipada contra un tipus.
func armor_protection(damage_type: StringName) -> float:
	return float(armor_protection_percent(damage_type)) / 100.0


## Cert si hi ha algun exemplar d'aquest objecte (per id o ItemDef) equipat.
func is_equipped(id_or_def) -> bool:
	var id := _to_id(id_or_def)
	for slot in EQUIP_SLOTS:
		if _equipped[slot] == id:
			return true
	return false


## Cert si l'exemplar concret (pila amb `uid`) d'aquest objecte és l'equipat.
func is_stack_equipped(def: ItemDef, uid: int) -> bool:
	if def == null or uid <= 0:
		return false
	var slot := slot_for_def(def)
	if slot.is_empty():
		return false
	return _equipped.get(slot, &"") == def.id and equipped_uid(slot) == uid


## Cert si l'UID d'aquesta pila és l'equipat a qualsevol ranura.
func is_uid_equipped(uid: int) -> bool:
	if uid <= 0:
		return false
	for slot in EQUIP_SLOTS:
		if equipped_uid(slot) == uid:
			return true
	return false


## Equipa un objecte de l'inventari a la seva ranura (substitueix l'anterior).
## Si `stack_uid` és > 0 tria exactament aquella pila; si no, la primera del
## mateix id. Retorna cert si s'ha equipat.
func equip(id_or_def, stack_uid: int = -1) -> bool:
	var def := _resolve_def(id_or_def)
	if def == null:
		return false
	var slot := slot_for_def(def)
	if slot.is_empty():
		return false
	var index := -1
	if stack_uid > 0:
		index = inventory.index_of_uid(stack_uid)
		if index >= 0:
			var candidate := inventory.stack_at(index).get("def", null) as ItemDef
			if candidate == null or candidate.id != def.id:
				index = -1
	else:
		index = inventory.stack_index_of(def.id)
	if index < 0:
		return false
	_equipped[slot] = def.id
	_equipped_uid[slot] = inventory.uid_at(index)
	equipment_changed.emit(slot, def.id)
	if slot == SLOT_WEAPON:
		emit_ammo_state(def)
	return true


## Equipa l'objecte que hi ha a la pila `index` de l'inventari.
func equip_at(index: int) -> bool:
	var stack := inventory.stack_at(index)
	var def := stack.get("def", null) as ItemDef
	if def == null:
		return false
	return equip(def, int(stack.get("uid", 0)))


## Treu l'objecte d'una ranura. Retorna l'id que s'hi era (&"" si era buida).
func unequip(slot: StringName) -> StringName:
	if not slot in EQUIP_SLOTS:
		return &""
	return _unequip_slot(slot)


func _unequip_slot(slot: StringName) -> StringName:
	var prev: StringName = equipped_id(slot)
	if prev.is_empty():
		return &""
	_equipped[slot] = &""
	_equipped_uid[slot] = 0
	equipment_changed.emit(slot, &"")
	if slot == SLOT_WEAPON:
		emit_ammo_state(null)
	return prev


# --- Carregador de les armes de foc ------------------------------------------

## Bales que queden al carregador d'una arma. Les armes sense carregador (cos a
## cos i llançables) retornen 0. Una arma que encara no ha disparat
## comença amb el carregador ple. Cada exemplar té el seu (`uid`); sense dir
## quin, és el que es porta a la mà.
func rounds_in_magazine(def: ItemDef, uid: int = 0) -> int:
	return _magazines.rounds(def, uid if uid > 0 else _magazine_uid(def))


## Exemplar de què es parla quan no es diu: l'equipat o, si no, el primer.
func _magazine_uid(def: ItemDef) -> int:
	if def == null:
		return 0
	if equipped_id(SLOT_WEAPON) == def.id:
		return equipped_weapon_uid()
	return inventory.uid_at(inventory.stack_index_of(def.id))


## Gasta una bala del carregador. Retorna fals si no en queda cap. Les armes
## sense carregador sempre poden disparar (retorna cert sense fer res).
func consume_round(def: ItemDef) -> bool:
	if def == null or not def.has_magazine():
		return true
	var current := rounds_in_magazine(def)
	if current <= 0:
		return false
	if randf() < free_shot_chance(def):
		return true
	_magazines.set_rounds(def, _magazine_uid(def), current - 1)
	emit_ammo_state(def)
	return true


func free_shot_chance(def: ItemDef) -> float:
	var chance := Combat.free_shot_chance(def, get_attribute(Attribute.VOLTAGE))
	if Combat.ammo_id(def) == &"bateria" and has_talent(Talent.CONDENSADOR):
		chance += Talent.FREE_SHOT_BONUS
	return chance


## Omple el carregador d'una arma sense gastar munició (trampes i proves).
func fill_magazine(def: ItemDef) -> void:
	if def == null or not def.has_magazine():
		return
	_magazines.set_rounds(def, _magazine_uid(def), def.magazine_size)
	emit_ammo_state(def)


## Trets que es poden treure de la munició de la motxilla per a aquesta arma.
func spare_rounds(def: ItemDef) -> int:
	var ammo := Combat.ammo_id(def)
	return inventory.count_of(ammo) * Combat.rounds_per_ammo(def) if ammo != &"" else 0


## Trets que falten al carregador i es poden omplir amb munició sencera: una
## bateria no es gasta si no hi cap tota.
func missing_rounds(def: ItemDef) -> int:
	if def == null or not def.has_magazine():
		return 0
	var per_unit := Combat.rounds_per_ammo(def)
	return (def.magazine_size - rounds_in_magazine(def)) / per_unit * per_unit


## Recarrega amb la munició que es porta a sobre: omple el que falta fins on
## arribin les bales. Retorna quantes n'ha posat.
func reload_from_inventory(def: ItemDef) -> int:
	if def == null or not def.has_magazine():
		return 0
	var current := rounds_in_magazine(def)
	var loaded := mini(missing_rounds(def), spare_rounds(def))
	if loaded <= 0:
		return 0
	inventory.remove_item(Combat.ammo_id(def), loaded / Combat.rounds_per_ammo(def))
	_magazines.set_rounds(def, _magazine_uid(def), current + loaded)
	emit_ammo_state(def)
	return loaded


## Buidà tots els carregadors. Les armes tornaran a començar plenes, com una
## partida nova.
func reset_magazines() -> void:
	_magazines.clear()
	emit_ammo_state()


## Notifica l'estat del carregador (per defecte, el de l'arma equipada).
func emit_ammo_state(def: ItemDef = null) -> void:
	var weapon := def if def != null else equipped_weapon()
	var maximum := weapon.magazine_size if weapon != null else 0
	ammo_changed.emit(rounds_in_magazine(weapon), maximum)


# --- Ranures ràpides (1-9) ----------------------------------------------------

## Cert si l'objecte es pot posar a una ranura ràpida: armes, consumibles i
## menjar o beguda.
static func can_assign_hotbar(def: ItemDef) -> bool:
	return def != null and (def.is_weapon() or def.is_consumable() or def.is_food())


func _reset_hotbar() -> void:
	hotbar = []
	for i in range(HOTBAR_SLOTS):
		hotbar.append({})


func _serialize_hotbar() -> Array:
	var out: Array = []
	for i in range(HOTBAR_SLOTS):
		var entry: Dictionary = {}
		if i < hotbar.size() and hotbar[i] is Dictionary:
			entry = hotbar[i] as Dictionary
		if entry.is_empty():
			out.append({})
		else:
			out.append({
				"id": String(entry.get("id", &"")),
				"uid": int(entry.get("uid", 0)),
			})
	return out


func _restore_hotbar(raw: Variant) -> void:
	_reset_hotbar()
	if not (raw is Array):
		return
	var list: Array = raw
	for i in range(mini(HOTBAR_SLOTS, list.size())):
		if not (list[i] is Dictionary):
			continue
		var entry: Dictionary = list[i]
		var id := StringName(String(entry.get("id", "")))
		var def := ItemDB.by_id(id)
		if def == null or not can_assign_hotbar(def):
			continue
		hotbar[i] = {"id": id, "uid": maxi(0, int(entry.get("uid", 0)))}


## Assignació d'una ranura (còpia buida si és buida o no existeix).
func hotbar_entry(slot: int) -> Dictionary:
	if slot < 1 or slot > HOTBAR_SLOTS or slot > hotbar.size():
		return {}
	if hotbar[slot - 1] is Dictionary:
		return (hotbar[slot - 1] as Dictionary).duplicate()
	return {}


## Definició assignada a una ranura (encara que l'objecte ja no sigui a
## l'inventari). Null si la ranura és buida.
func hotbar_def(slot: int) -> ItemDef:
	var entry := hotbar_entry(slot)
	if entry.is_empty():
		return null
	return ItemDB.by_id(StringName(String(entry.get("id", ""))))


## Pila de l'inventari que correspon a una ranura. Prioritza l'exemplar amb
## l'uid desat (durabilitat pròpia); si ja no hi és, cau a qualsevol pila del
## mateix id (per exemple, una pila de benes que s'ha tornat a omplir).
func _hotbar_stack(slot: int) -> Dictionary:
	var entry := hotbar_entry(slot)
	if entry.is_empty() or inventory == null:
		return {}
	var id := StringName(String(entry.get("id", "")))
	var uid := int(entry.get("uid", 0))
	if uid > 0:
		var index := inventory.index_of_uid(uid)
		if index >= 0:
			var stack := inventory.stack_at(index)
			var def := stack.get("def", null) as ItemDef
			if def != null and def.id == id:
				return stack
	var fallback := inventory.stack_index_of(id)
	if fallback >= 0:
		return inventory.stack_at(fallback)
	return {}


func hotbar_available(slot: int) -> bool:
	return not _hotbar_stack(slot).is_empty()


## Cert si hi ha alguna ranura ràpida assignada (per mostrar o amagar la barra).
func has_hotbar_assignments() -> bool:
	for i in range(mini(HOTBAR_SLOTS, hotbar.size())):
		if hotbar[i] is Dictionary and not (hotbar[i] as Dictionary).is_empty():
			return true
	return false


## Ranures ràpides on hi ha assignat aquest objecte (i exemplar, si és durable).
func hotbar_slots_for(def: ItemDef, uid: int = 0) -> Array[int]:
	var out: Array[int] = []
	if def == null:
		return out
	for i in range(mini(HOTBAR_SLOTS, hotbar.size())):
		if not (hotbar[i] is Dictionary):
			continue
		var entry: Dictionary = hotbar[i]
		if entry.is_empty():
			continue
		if StringName(String(entry.get("id", ""))) != def.id:
			continue
		if def.is_durable() and uid > 0:
			var entry_uid := int(entry.get("uid", 0))
			if entry_uid > 0 and entry_uid != uid:
				continue
		out.append(i + 1)
	return out


## Cert si la pila concreta està assignada a la ranura indicada.
func is_hotbar_assigned(slot: int, def: ItemDef, uid: int = 0) -> bool:
	if def == null or slot < 1 or slot > HOTBAR_SLOTS:
		return false
	var entry := hotbar_entry(slot)
	if entry.is_empty() or StringName(String(entry.get("id", ""))) != def.id:
		return false
	if def.is_durable() and uid > 0:
		var entry_uid := int(entry.get("uid", 0))
		if entry_uid > 0 and entry_uid != uid:
			return false
	return true


## Assigna un objecte a una ranura ràpida (1-9). Si el mateix objecte ja era en
## una altra ranura, s'hi treu (excepte els exemplars distints d'una arma
## durable, que es poden tenir en ranures separades). Retorna cert si s'ha desat.
func assign_hotbar(slot: int, def: ItemDef, uid: int = 0) -> bool:
	if slot < 1 or slot > HOTBAR_SLOTS or not can_assign_hotbar(def):
		return false
	if inventory == null or not inventory.has_item(def.id):
		return false
	if hotbar.size() < HOTBAR_SLOTS:
		_reset_hotbar()
	if uid <= 0:
		var index := inventory.stack_index_of(def.id)
		if index >= 0:
			uid = inventory.uid_at(index)
	for i in range(HOTBAR_SLOTS):
		if i == slot - 1 or not (hotbar[i] is Dictionary):
			continue
		var other: Dictionary = hotbar[i]
		if other.is_empty() or StringName(String(other.get("id", ""))) != def.id:
			continue
		if not def.is_durable() or int(other.get("uid", 0)) == uid:
			hotbar[i] = {}
	hotbar[slot - 1] = {"id": def.id, "uid": uid}
	hotbar_changed.emit()
	return true


## Treu l'assignació d'una ranura ràpida. Retorna cert si n'hi havia.
func clear_hotbar(slot: int) -> bool:
	if slot < 1 or slot > HOTBAR_SLOTS or slot > hotbar.size():
		return false
	if not (hotbar[slot - 1] is Dictionary) or (hotbar[slot - 1] as Dictionary).is_empty():
		return false
	hotbar[slot - 1] = {}
	hotbar_changed.emit()
	return true


## Usa una ranura ràpida: equipa una arma, gasta un consumible o menja un
## aliment. Retorna {ok, kind, name, healed, reason} perquè el HUD en pugui
## donar feedback.
func use_hotbar(slot: int) -> Dictionary:
	if slot < 1 or slot > HOTBAR_SLOTS:
		return {"ok": false, "reason": "Aquesta ranura ràpida no existeix."}
	if hotbar_entry(slot).is_empty():
		return {"ok": false, "reason": "La ranura ràpida %d és buida." % slot}
	var stack := _hotbar_stack(slot)
	var def := stack.get("def", null) as ItemDef
	if stack.is_empty() or def == null:
		var assigned := hotbar_def(slot)
		if assigned != null:
			return {"ok": false, "reason": "Ja no tens %s." % assigned.display_name}
		return {"ok": false, "reason": "La ranura ràpida %d és buida." % slot}
	var uid := int(stack.get("uid", 0))
	if def.is_weapon():
		if equip(def, uid):
			return {"ok": true, "kind": "weapon", "name": def.display_name, "reason": ""}
		return {"ok": false, "reason": "No s'ha pogut equipar %s." % def.display_name}
	if def.is_consumable():
		if def.heal_amount > 0.0 and health != null 				and health.max_hp() - health.current_hp() <= 0.01:
			return {"ok": false, "reason": "Ja tens la salut plena."}
		var before := inventory.count_of(def.id)
		var healed := use_item(def)
		if inventory.count_of(def.id) < before:
			return {
				"ok": true, "kind": "consumable", "name": def.display_name,
				"healed": healed, "reason": "",
			}
		return {"ok": false, "reason": "No s'ha pogut usar %s." % def.display_name}
	if def.is_food():
		var before := inventory.count_of(def.id)
		var healed := eat(def)
		if inventory.count_of(def.id) < before:
			return {
				"ok": true, "kind": "food", "name": def.display_name,
				"healed": healed, "reason": "",
			}
		return {"ok": false, "reason": "Ara no tens gana."}
	return {"ok": false, "reason": "Aquest objecte no es pot usar."}


## Utilitza (consumeix) un consumible: en trau 1 de l'inventari i n'aplica
## l'efecte (curació amplificada per Medicina, alcohol o Tiza). Retorna els PV
## curats.
func use_item(id_or_def) -> float:
	var def := _resolve_def(id_or_def)
	if def == null or not def.is_consumable():
		return 0.0
	if not inventory.has_item(def.id):
		return 0.0
	inventory.remove_item(def.id, 1)
	return apply_consumable_effect(def)


## Menja (o beu) un aliment: cura a poc a poc fora de combat. Qui no té cap ferida
## no el malgasta, però beure alcohol sempre es pot. Retorna els PV que donarà.
func eat(id_or_def) -> float:
	var def := _resolve_def(id_or_def)
	if def == null or not def.is_food() or health.is_dead() or not inventory.has_item(def.id):
		return 0.0
	var alcohol := _is_alcohol(def.id)
	var missing := health.max_hp() - health.current_hp() - digestion.pending
	if missing < 1.0 and not alcohol:
		return 0.0
	inventory.remove_item(def.id, 1)
	var amount := food_heal(def)
	digestion.pending += amount
	if alcohol:
		alcohol_consumed.emit(ALCOHOL_SECONDS)
	return amount


## PV que li dóna un aliment a aquest personatge.
func food_heal(def: ItemDef) -> float:
	return Digestion.heal_for(def, get_attribute(Attribute.SUPERVIVENCIA)) \
		* (Talent.FOOD_MULT if has_talent(Talent.ESTOMAC_DE_FERRO) else 1.0)


func healing_talent_multiplier() -> float:
	return Talent.HEAL_MULT if has_talent(Talent.BONA_BENA) else 1.0


## Aplica l'efecte d'un consumible sense tocar l'inventari (ho fan servir
## `use_item` i els consumibles que es prenen directament del món). Retorna
## els PV curats.
func apply_consumable_effect(def: ItemDef) -> float:
	if def == null:
		return 0.0
	var healed := 0.0
	if def.heal_amount > 0.0:
		healed = heal(def.heal_amount * healing_talent_multiplier())
	if def.id == &"tiza":
		use_tiza()
	if _is_alcohol(def.id):
		alcohol_consumed.emit(ALCOHOL_SECONDS)
	return healed


## Consumeix una Dosi de Tiza: comença (o reinicia) l'eufòria i cancel·la la
## baixada si n'hi havia.
func use_tiza() -> void:
	_tiza_effects.use()
	tiza_phase_changed.emit(_tiza_effects.phase)


## Avança els efectes de la Tiza. Normalment ho crida `_process`; les proves
## també ho poden cridar per simular el pas del temps.
func advance_tiza_effects(delta: float) -> void:
	if _tiza_effects.phase == TizaEffectsScript.Phase.NONE:
		return
	var previous: int = _tiza_effects.phase
	_tiza_effects.advance(delta)
	if _tiza_effects.phase != previous:
		tiza_phase_changed.emit(_tiza_effects.phase)


## Fase actual de la Tiza (`TizaEffects.Phase`).
func tiza_phase() -> int:
	return _tiza_effects.phase


## Segons que queden de la fase actual de la Tiza.
func tiza_time_left() -> float:
	return _tiza_effects.time_left


## Multiplicador de velocitat de moviment segons la fase de la Tiza.
func tiza_move_speed_multiplier() -> float:
	return _tiza_effects.move_speed_multiplier()


## Multiplicador de velocitat d'atac cos a cos segons la fase de la Tiza.
func tiza_melee_speed_multiplier() -> float:
	return _tiza_effects.melee_speed_multiplier()


## Multiplicador de velocitat de recàrrega segons la fase de la Tiza.
func tiza_reload_speed_multiplier() -> float:
	return _tiza_effects.reload_speed_multiplier()


## Intensitat actual del borrós intermitent de la baixada (0 = nítid).
func tiza_blur_strength() -> float:
	return _tiza_effects.blur_strength()



## Cert si l'objecte es una beguda alcoholica (activa visio borrosa).
func _is_alcohol(id: StringName) -> bool:
	match id:
		&"vi_blanc", &"vi_negre", &"cervesa", &"champagne", &"cognac", &"whiskey", &"vodka":
			return true
		_:
			return false
## Accepta un ItemDef o id i retorna l'id.
func _to_id(id_or_def) -> StringName:
	if id_or_def is ItemDef:
		return (id_or_def as ItemDef).id
	return id_or_def as StringName

class_name NPC
extends CharacterBody3D

## Emès quan l'NPC mor (per combat o per un esdeveniment de la missió). Els
## directors de zona el fan servir per tancar una missió o alliberar ostatges.
signal died(npc: Node)

## Personatge no jugador (NPC) amb diàleg estil Fallout.
##
## Detecció de proximitat (Area3D) i prompt "Parlar [E]". En mirar-lo de prop
## surt un rètol amb el seu `display_name` (fins a `NAME_LABEL_RANGE` metres).
## En prémer E s'inicia
## el diàleg corresponent (dialogue_id → res://dialogues/{id}.json). Si
## `dialogue_id` és buit però té `vendor_id`, el prompt passa a ser
## "Comprar [E]" i obre directament la botiga del venedor (sense diàleg). Si no
## té cap dels dos, l'NPC no mostra el prompt ni és interactuable; el model es
## pot triar igualment amb `model_id`.
## L'aspecte és un personatge modular realista fet amb MakeHuman/MPFB2 i
## Blender (`assets/models/characters/`): cos base en roba interior amb
## esquelet `game_engine` de 53 ossos i clips incrustats `Idle`/`Walk`, més una
## peça de dalt i una de baix de `ClothingLibrary` que es poden combinar
## lliurement. En morir, la roba passa al cadàver i qui la pren deixa el cos en
## roba interior.
## També pot participar en converses ambientals entre NPCs (les orquestra
## `NPCConversationDirector`): camina fins al punt de trobada, es planta davant
## de l'altre NPC i parla amb subtítols al HUD.
## Amb el cicle de dia i nit (`DayNight`), si té `home_position` camina fins a
## casa seva en fer-se fosc i desapareix fins al matí; els guàrdies i l'Alcalde
## no dormen (`sleeps_at_night` / `faction_guard`).

const GRAVITY := 20.0
const NpcLodScript := preload("res://scripts/npc_lod.gd")
const NpcRoutineScript := preload("res://scripts/npc_routine.gd")
const NpcHostilityScript := preload("res://scripts/npc_hostility.gd")
const NpcTacticsScript := preload("res://scripts/npc_tactics.gd")
const NpcPresenceScript := preload("res://scripts/npc_presence.gd")
const NpcCompanionScript := preload("res://scripts/npc_companion.gd")
const NpcSeatScript := preload("res://scripts/npc_seat.gd")
const NpcAwarenessScript := preload("res://scripts/npc_awareness.gd")
const NpcFearScript := preload("res://scripts/npc_fear.gd")
const NpcBodyScript := preload("res://scripts/npc_body.gd")
const NpcCorpseScript := preload("res://scripts/npc_corpse.gd")
const NpcInteractionScript := preload("res://scripts/npc_interaction.gd")
const NpcMarchScript := preload("res://scripts/npc_march.gd")

## Un NPC quiet i ben recolzat no recalcula col·lisions a cada tic: només ho
## comprova de tant en tant, per si el terra ha canviat.
const REST_RECHECK_TICKS := 30

# --- Rètol amb el nom de l'NPC ------------------------------------------------
## Alçada del prompt "Parlar [E]" per sobre del cap del model.
const PROMPT_OFFSET := 0.35

# --- Alerta de facció ---------------------------------------------------------
## Abast màxim del contacte visual d'un guàrdia (metres).
const FACTION_SIGHT_RANGE := 28.0
## Multiplicador de l'abast visual quan el jugador va ajupit: passa més
## desapercebut i els guàrdies el veuen des de més a prop.
const CROUCH_SIGHT_MULT := 0.5

# Model HERO per rol: tots els personatges són modulars de Blender (Fase E).
## Models modulars de Blender (Fase E): cos base en roba interior + roba
## intercanviable. Tots els rols comparteixen el mateix esquelet i les
## animacions Idle/Walk; el genere tria el cos base i el rol tria el conjunt.
const BASE_MALE_MODEL := "res://assets/models/characters/base_male.glb"
const FEMALE_MODEL := "res://assets/models/characters/base_female.glb"
const MODELS := {
	"vip_magnat": BASE_MALE_MODEL,
	"vip_directora": FEMALE_MODEL,
	"guarda_vip": BASE_MALE_MODEL,
	"guarda_despatx": BASE_MALE_MODEL,
	"guarda": BASE_MALE_MODEL,
	"cambrer": BASE_MALE_MODEL,
	"cuiner": FEMALE_MODEL,
	"mutant": BASE_MALE_MODEL,
	"mercader": FEMALE_MODEL,
	"viatger": FEMALE_MODEL,
	"innkeeper": BASE_MALE_MODEL,
	"doctor_garcia": BASE_MALE_MODEL,
	"alcalde": BASE_MALE_MODEL,
	"carlos": BASE_MALE_MODEL,
	"raso_vei": BASE_MALE_MODEL,
	"raso_veina": FEMALE_MODEL,
	"raso_pescador": BASE_MALE_MODEL,
	"raso_saunquejador": BASE_MALE_MODEL,
	"raso_treballador": BASE_MALE_MODEL,
	"raso_jove": BASE_MALE_MODEL,
	"raso_rancher": BASE_MALE_MODEL,
	"elias": BASE_MALE_MODEL,
	"jonatan": BASE_MALE_MODEL,
	"maria": FEMALE_MODEL,
	"capella": BASE_MALE_MODEL,
	# Habitants genèrics d'El Raso (aspecte aleatori estable per `seed`).
	"habitant_raso": BASE_MALE_MODEL,
	# Camp dels Vàndalos: quatre perfils propis, tots amb veu pendent de diàleg.
	"vandalo_guarda": BASE_MALE_MODEL,
	"vandalo_lider": BASE_MALE_MODEL,
	"vandalo_bruto": BASE_MALE_MODEL,
	"vandalo_quimic": BASE_MALE_MODEL,
	# Ciudad Caos · El Arrabal.
	"arrabal_mercader": BASE_MALE_MODEL,
	"arrabal_posadera": FEMALE_MODEL,
	"arrabal_curandera": FEMALE_MODEL,
	"arrabal_vecino": BASE_MALE_MODEL,
	"arrabal_vecina": FEMALE_MODEL,
	"arrabal_rosa": FEMALE_MODEL,
	"pilar": FEMALE_MODEL,
	# Ciudad Caos · El Casco Viejo, la Caridad i El Coso.
	"casco_curtidora": FEMALE_MODEL,
	"casco_predicador": BASE_MALE_MODEL,
	"casco_vecina": FEMALE_MODEL,
	"casco_hermana": FEMALE_MODEL,
	"casco_mayoral": BASE_MALE_MODEL,
	"casco_cautivo": BASE_MALE_MODEL,
	# Ciudad Caos · El Ensanche, i l'Assemblea de Zaragoza.
	"ensanche_cambista": BASE_MALE_MODEL,
	"ensanche_tecnico": FEMALE_MODEL,
	"ensanche_obrero": BASE_MALE_MODEL,
	"asamblea_guardia": BASE_MALE_MODEL,
	"asamblea_clara": FEMALE_MODEL,
	# Ciudad Caos · La Estación.
	"estacion_corralero": BASE_MALE_MODEL,
	"estacion_horda": BASE_MALE_MODEL,
	"estacion_traficante": FEMALE_MODEL,
	"estacion_nadia": FEMALE_MODEL,
	"estacion_mecanico": BASE_MALE_MODEL,
	"estacion_prisionero": BASE_MALE_MODEL,
}
const FALLBACK_MODEL := BASE_MALE_MODEL


## Cert si l'NPC té alguna interacció amb [E]: diàleg o botiga directa.
func has_interaction() -> bool:
	return not dialogue_id.is_empty() or not vendor_id.is_empty()


## Text del prompt d'interacció segons si té diàleg o només ven.
func interaction_prompt_text() -> String:
	if dialogue_id.is_empty() and not vendor_id.is_empty():
		return VENDOR_PROMPT
	return "Parlar [E]"


var dialogue_id: StringName = &""
## Venedor de `ShopManager` que obre aquest NPC directament amb [E] quan no té
## diàleg (`dialogue_id` buit). Si més endavant se li afegeix un diàleg, el
## diàleg mana i pot obrir la mateixa botiga amb l'acció `open_shop`.
var vendor_id: StringName = &""
## Text del prompt quan l'NPC només és venedor directe (sense diàleg).
const VENDOR_PROMPT := "Comprar [E]"
## Model visual a usar si no coincideix amb `dialogue_id` (per exemple, NPCs que
## encara no tenen diàleg però sí un aspecte propi).
var model_id: StringName = &""
## Perfil d'aspecte precalculat (el fan servir els habitants genèrics perquè
## el gènere, la pell, el pentinat i la roba els vingui d'una llavor pròpia).
## Si és buit, l'aspecte surt de `CharacterStyleLibrary.profile_for()`.
var style_profile: Dictionary = {}
## Ganxo opcional d'interacció (per exemple, un director d'esdeveniment que vol
## rebre el [E] abans que s'obri el diàleg normal). Si retorna cert, la interacció
## queda consumida pel ganxo.
var interact_override: Callable = Callable()
var display_name: String = "NPC"
var detection_radius: float = 3.5
## Si no és buit, l'NPC diu aquesta frase en subtítol quan el jugador se li
## acosta (sense haver de prémer E). Serveix per a guàrdies que donen un avís
## al pas, com en Carlos a l'escala de l'Ajuntament.
var proximity_line: String = ""
## Nom que signa el subtítol de `proximity_line`.
var proximity_speaker: String = ""
## Diferència vertical màxima (en metres) entre el jugador i l'NPC perquè es
## dispari la frase d'aproximació. Un valor negatiu vol dir sense límit.
## Evita que un NPC de la planta de dalt parli a través del forjat quan el
## jugador encara és a baix (per exemple, en Carlos a l'escala de l'Ajuntament).
var proximity_max_height_diff := -1.0
## Si és cert, la frase d'aproximació només es diu un cop per escena.
var proximity_line_once := true
# Ruta de patrulla (posicions globals, mateixa planta). Amb 0-1 punts l'NPC
# resta quiet; amb 2+ volta en bucle per la casa.
var patrol_route: Array = []
var patrol_speed: float = 1.4
var patrol_wait: float = 1.2

# --- Rutina de nit ------------------------------------------------------------
## Posició de la porta de casa seva: hi camina quan es fa fosc i hi reapareix
## de matí. Si és buit, l'NPC no té casa assignada i no dorm.
var home_position: Variant = null
## Si és fals, l'NPC no dorm mai (guàrdies, l'Alcalde...). Els guàrdies de
## facció tampoc no dormen encara que aquest valor sigui cert.
var sleeps_at_night := true
## Velocitat de la caminada cap a casa.
var sleep_walk_speed := 1.8
## Punt on l'NPC passa el dia (el lloc on apareix). Després de dormir, hi torna
## caminant abans de reprendre la patrulla.
var day_position: Variant = null
var _sleeping := false
var _going_home := false
var _returning_to_post := false

# --- Horari de presència (opcional) -------------------------------------------
## Franges horàries [inici, final) en hores del joc en què l'NPC és present a
## l'escena. Buit = sempre present. Si és buit i l'hora queda fora de totes les
## franges, l'NPC queda "absent" (ocult, sense col·lisió ni IA), com si fos en
## una altra zona del món (per exemple resant a l'església quan és al carrer).
var presence_hours: Array = []
## Franges horàries en què l'NPC és absent de l'escena (per exemple quan va a
## l'església a resar). Buit = no s'hi aplica cap absència.
var absence_hours: Array = []
var _away := false

# --- Rutina diària per franges i postura --------------------------------------
## Franges de vida quotidiana: diccionaris amb `hours`, `position`/`route`,
## `speed`, `wait`, `yaw`, `pose` (`work`, `sit`, `lean` o buit) i `activity`.
## Amb `"bench": true`, `position` i `yaw` són els d'un banc (`NpcSeat`).
## S'apliquen al crear l'NPC i quan canvia l'hora; si no hi ha cap franja
## activa, es torna a la patrulla base (`patrol_route` original).
var schedule: Array = []
var daily_pose: StringName = &""
## Cert si el lloc habitual (fora de cap franja) és un banc: hi seu amb `NpcSeat`.
var sits_on_bench := false
## Cert si seu amb les cames recollides (bancs amb reclinatori al davant).
var tuck_legs := false
var current_activity: StringName = &""

var _player_nearby := false
var _player: Node3D
# Velocitat d'emputxó lleu (quan el jugador s'hi recolza per passar). Decaeix
# sola; s'hi suma a la velocitat normal abans de move_and_slide.
var _push_velocity := Vector3.ZERO
var _prompt: Label3D
## Rètol amb el `display_name`, visible només quan el jugador mira l'NPC.
var _name_label: Label3D
var _detection_area: Area3D
var _patrol_i := 0
var _wait_t := 0.0
# Concentració al voltant d'un cos (brot del virus): quan és actiu, l'NPC
# segueix una ruta de punts fins a apropar-se al cos i s'hi queda mirant.
var _gather_active := false
# --- Pànic desordenat del brot ------------------------------------------------
# Mentre és actiu, l'NPC no va a cap punt fix: corre cap a punts aleatoris
# d'una zona, amb arrencades, aturades i giragonses, perquè el col·lapse no
# sembli una formació.
var _chaos_active := false
# --- Fugida i amagatall d'NPCs neutrals --------------------------------------
# Quan el jugador ataca algú, `NpcPanic` fa que els neutrals de la zona
# s'allunyin corrent fins a perdre de vista l'agressor i s'hi quedin amagats.
var _fleeing := false
var _flee_hidden := false
# --- Conversa entre NPCs (la gestiona NPCConversationDirector) -----------------
# Capa procedural (parlar, apuntar, cops, rebre mal, morir) i arma a la mà.
var _animator = null
var _npc_combat = null
var _speaking := false

# --- Combat contra NPCs -------------------------------------------------------
## Salut pròpia de l'NPC (només s'usa si es torna hostil). Es crea a `_ready`.
var health: Health
var max_hp: float = 120.0
var attack_damage: float = 9.0
var attack_cooldown: float = 1.2
## Velocitat perseguint: gairebé la del jugador caminant (5,0). Fugir demana
## córrer; caminar enrere només guanya temps.
var chase_speed: float = 4.6
var attack_range: float = 1.7
## Arma que equipa l'NPC en combat: buit = punys, un id d'ItemDB d'arma cos a
## cos (`bat_violencia`, `barra_ferro`, `ganivet`) o a distància (`pistola_plom`,
## `pistola_casolana`, `escopeta_rovell`, `arc_voltage`).
var combat_weapon: StringName = &""
## Si és cert i `combat_weapon` és buit, `_build_visuals()` assigna l'arma per
## defecte del rol (`NpcWeaponLibrary.ROLE_WEAPONS`).
var use_default_weapon := true
## Abast dels trets quan porta una arma a distància (metres).
var ranged_attack_range: float = 12.0
## Probabilitat d'encert de cada tret (0..1); un tret fallat no fa mal.
var ranged_hit_chance: float = 0.85
var _hostile := false
## Cert mentre l'NPC és un acompanyant del jugador (sistema `Acompanyants`):
## segueix el jugador i ataca els NPCs hostils en lloc de patrullar o dormir.
var is_companion := false
## Equip de combat de l'acompanyant (per exemple `vandalo` o `raso`). Els
## atacs entre equips contraris es resolen amb `take_damage_from()`.
var combat_team: StringName = &""
## Els acompanyants essencials no poden morir: es queden a 1 PV.
var essential_companion := false
## Lloc que guarda un acompanyant (`Vector3`) en comptes de seguir el jugador; `null`, el segueix.
var companion_post: Variant = null
## Els robots no es deixen intimidar per l'Autoritat del jugador.
var is_robot := false
## Estat d'intimidació mentre l'NPC és hostil (compartit amb `Enemy`).
var _intimidation := Intimidation.new()
var _intimidation_marker: IntimidationMarker
## Facció a què pertany l'NPC (buit = cap). Atacar-ne un membre posa tota la
## facció en alerta (vegeu `scripts/faction_alert.gd`).
var faction: StringName = &""
## Cert si és un guàrdia de la facció: només aquests s'hi tornen hostils quan
## la facció està en alerta i tenen el jugador a la vista.
var faction_guard := false
## Colla de fora de tota facció (bandolers): els seus s'avisen entre ells, però ningú no els troba a faltar.
var colla: StringName = &""
## Cert si aquest NPC queda fora del pànic d'agressions (`NpcPanic`): no fuig
## ni s'amaga, de manera que sempre es pot parlar amb ell. S'usa per a
## personatges essencials que estan en un lloc tancat, com l'Elías del Motel
## darrere el taulell de recepció.
var panic_immune := false
## Cert si la hostilitat actual ve de l'alerta de facció (i per tant s'ha de
## desfer quan la facció es calmi).
var _hostile_by_faction := false
## Ha de tornar hostil quan aparegui: el combat ha començat mentre era fora.
var _hostile_when_back := false
## El jugador l'ha atacat sense que ell hagués començat (`CrimeWatch`).
var crime_victim := false
## Punts de recerca que només ell pot explicar: si mor, no se'n sabrà res.
var crime_untold := 0.0
var _last_hit_by_player := false
## Cert si no perd mai el rastre del jugador (batalles de missió, on tothom ha
## d'entrar al combat). La resta es rendeix si et perd de vista una estona.
var relentless := false
## Soldat d'una batalla gran: de lluny s'actualitza menys encara que lluiti, i no té res a dir de prop.
var troop := false
## Cap que es planta contra el jugador (`WarChampion`): dels altres en rep molt menys, i l'últim cop no el mata.
var champion := false
## Cert: ha lluitat al costat del jugador. Un tret perdut no el fa enemic (vegeu `CrimeWatch.pardons()`).
var brother_in_arms := false
## Moment (ms) del primer tret perdut que ha perdonat; 0, cap.
var pardoned_at := 0
## Fins quan (ms) el jugador no li pot fer mal després que hagi deixat de ser
## el seu acompanyant: evita el foc amic accidental en acabar una missió.
var _player_immune_until := 0
## Qui serveix una arma fixa (`WarEmplacement`) no camina ni tria blanc: el mou aquesta funció.
var station: Callable = Callable()
## Si no és buit, atacar aquest NPC activa aquest flag persistent de
## `DialogueManager`. Serveix perquè el món recordi agressions entre escenes
## (per exemple, haver atacat l'Alcalde o els seus guàrdies).
var attack_flag: StringName = &""
## Si no és buit, en morir aquest NPC activa aquest flag persistent (per
## exemple `alcalde_mort`, que pot obrir la missió de Successió).
var death_flag: StringName = &""
# --- Navegació de persecució ---------------------------------------------------
## Navegació compartida amb `Enemy` (`ChaseNavigation`): fa que un NPC hostil
## rodegi llits, caixes i parets en lloc d'empènyer-hi contra fins a
## quedar-s'hi encallat (el cas del Doctor Garcia darrere els mobles).
var _nav := ChaseNavigation.new()
# --- Acompanyants (`Compagnon`) -------------------------------------------------
## Diferència d'alçada que indica canvi de planta i força el catch-up.
const COMPANION_CATCHUP_HEIGHT := 2.2

# --- Estat de mort (brot del virus) -------------------------------------------
var _dead := false
## Id persistent opcional. Si no és buit, la mort es desa a `GameState` i el
## cadàver (amb el botí) es reconstrueix en tornar a carregar l'escena.
var persistent_id: StringName = &""
## Si és cert, l'NPC s'instancia com a cadàver persistent (sense IA ni diàleg)
## en el lloc on va morir.
var spawn_as_corpse := false
## Com ha quedat un cadàver col·locat: buit, estirat; `assegut`, a terra amb l'esquena contra una paret (la té
## just darrere) i mirant cap a `yaw`.
var corpse_pose: StringName = &""
var vaines_drop := -1
## El cadàver també deixa l'arma amb què lluitava (armes úniques).
var drops_weapon := false
## Roba modular que porta posada l'NPC (ids de `ClothingLibrary`). Si es deixa
## buida, es tria de manera determinista segons el rol i la zona.
var top_item: StringName = &""
## Objectes que porta a sobre i que sempre es troben al seu cadàver.
var carried_items: Array = []
var bottom_item: StringName = &""
## Armadura, barret i màscara que porta (ranura -> id de `GearLibrary`).
var gear_items: Dictionary = {}
var _character: ModularCharacter = null

# --- Mòduls ---------------------------------------------------------------------
# Cada un porta una part del comportament i el seu estat intern. L'estat que
# comparteixen (`_hostile`, `_dead`, `_prompt`...) és aquí.
var _routine := NpcRoutineScript.new(self)
var _seat := NpcSeatScript.new(self)
var _hostility := NpcHostilityScript.new(self)
var _tactics := NpcTacticsScript.new(self)
var _presence := NpcPresenceScript.new(self)
var _companion := NpcCompanionScript.new(self)
var _awareness := NpcAwarenessScript.new(self)
var _fear := NpcFearScript.new(self)
var _body := NpcBodyScript.new(self)
var _corpse := NpcCorpseScript.new(self)
var _interaction := NpcInteractionScript.new(self)
var _march := NpcMarchScript.new(self)

## Freqüència d'actualització segons la distància a la càmera.
var _lod := NpcLodScript.new(get_instance_id() % 60)
var _rest_ticks := 0
var _rest_spot := Vector3.INF

static var _model_cache := {}


## Cos base d'un rol. Un rol nou no cal afegir-lo a `MODELS`: n'hi ha prou amb
## el seu perfil a `CharacterStyleLibrary.ROLE_PROFILES`, que ja diu el gènere.
static func model_path_for(id: StringName) -> String:
	if MODELS.has(id):
		return str(MODELS[id])
	var profile: Dictionary = CharacterStyleLibrary.ROLE_PROFILES.get(String(id), {})
	if CharacterStyleLibrary.normalize_gender(String(profile.get("gender", ""))) \
			== CharacterStyleLibrary.GENDER_FEMALE:
		return FEMALE_MODEL
	return FALLBACK_MODEL


static func cached_model(path: String) -> PackedScene:
	if not _model_cache.has(path):
		var res: Resource = load(path)
		_model_cache[path] = res
	return _model_cache[path] as PackedScene


func _ready() -> void:
	add_to_group("npcs")
	motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	collision_layer = 1
	collision_mask = 1
	floor_snap_length = 0.3
	_build_collision()
	_build_visuals()
	_build_prompt()
	_build_name_label()
	_build_intimidation_marker()
	_build_detection_area()
	_setup_health()
	# Si ve d'una escena anterior com a cadàver persistent, no ha de patrullar,
	# dormir ni oferir diàleg: només queda estirat i saquejable.
	if spawn_as_corpse:
		_corpse.become_corpse()
		return
	add_to_group("interaction_targets")
	_connect_combat_signal()
	_interaction.connect_dialogue_signals()
	_connect_anarchy_signal()
	_connect_day_night()
	ActorMemory.track(self)
	var anarchy_dm := _dialogue_manager()
	if anarchy_dm != null and bool(anarchy_dm.get_flag("anarquia_raso", false)):
		_apply_anarchy_hostility()
	# El lloc de dia és on apareix l'NPC en carregar l'escena.
	if day_position == null:
		day_position = global_position
	_routine.capture_base()
	# Rutina per franges: si l'hora actual en té una, hi comença directament.
	_routine.apply_schedule_band(true)
	# Si comencem sobre el primer punt, anem directes al següent.
	if patrol_route.size() >= 2 and global_position.distance_to(_route_point(0)) < 0.6:
		_patrol_i = 1
	else:
		_patrol_i = 0
	# Horari de presència: si ara no li toca ser aquí, queda absent (ocult).
	if _routine.is_absent_by_schedule():
		_away = true
		_routine.hide_actor()
		return
	# Si l'escena s'obre de nit, l'NPC ja és a casa seva i no es veu.
	if _routine.should_sleep_now():
		_routine.sleep_at_home()


## Prepara la salut de combat de l'NPC (només s'usa quan es torna hostil).
func _setup_health() -> void:
	health = Health.new()
	health.setup(CharacterStats.new())
	health.set_max_hp(max_hp)
	health.died.connect(_on_health_died)


## Escolta `DialogueManager.combat_requested` per si algun diàleg ordena
## començar un combat contra aquest NPC (per exemple, l'Alcalde).
func _connect_combat_signal() -> void:
	var dm := _dialogue_manager()
	if dm == null or not dm.has_signal("combat_requested"):
		return
	if not dm.combat_requested.is_connected(_on_combat_requested):
		dm.combat_requested.connect(_on_combat_requested)


## Escolta el flag global d'anarquia d'El Raso: quan s'activa, tots els
## residents de la facció `raso` es tornen hostils contra el jugador.
func _connect_anarchy_signal() -> void:
	var dm := _dialogue_manager()
	if dm == null or not dm.has_signal("flag_changed"):
		return
	if not dm.flag_changed.is_connected(_on_world_flag_changed):
		dm.flag_changed.connect(_on_world_flag_changed)


func _on_world_flag_changed(flag: String, value: Variant) -> void:
	if flag == "anarquia_raso" and bool(value):
		_apply_anarchy_hostility()


func _apply_anarchy_hostility() -> void:
	if _dead or is_companion or faction != &"raso":
		return
	if not _hostile:
		make_hostile()


## Activa o desactiva l'animació de parlar (la fa servir també el director de
## converses ambientals per alternar qui parla i qui escolta).
func set_speaking(on: bool) -> void:
	_speaking = on and not _dead
	_presence.speaking_changed(_speaking)
	if _animator != null:
		_animator.set_talking(_speaking)


func is_speaking() -> bool:
	return _speaking


## Capa d'animació procedural (per a proves i diagnòstic).
func animator():
	return _animator


## Auxiliar de combat armat (per a proves i diagnòstic).
func combat_helper():
	return _npc_combat


## Cert mentre l'NPC és fora de l'escena per l'horari de presència.
func is_away() -> bool:
	return _away


## Cert mentre és a casa (despert o encara de camí).
func is_sleeping() -> bool:
	return _sleeping


func is_going_home() -> bool:
	return _going_home


func is_returning_to_post() -> bool:
	return _returning_to_post


func _on_combat_requested(npc_id: StringName) -> void:
	if npc_id == dialogue_id:
		_hostility.set_attack_flag()
		CrimeWatch.report_assault(self)
		make_hostile()
		_hostility.provoke_faction_alert()


## De la gent només es recorden les ferides (`ActorMemory`): el lloc el diu la
## seva rutina.
func memory_place() -> Variant:
	return null


## Cert si l'NPC és un acompanyant viu.
func is_active_companion() -> bool:
	return is_companion and not _dead


## Bàndol de guerra (`cde` o `horda`) de l'NPC, segons la seva facció o el
## seu equip de combat. Buit si no pertany a cap dels dos bàndols.
func war_side() -> StringName:
	var side := Faction.war_side(faction)
	return side if side != &"" else Faction.war_side(combat_team)


## Cert si és un guarda o soldat de la CdE o de la SGH.
func is_faction_soldier() -> bool:
	return _hostility.is_faction_soldier()


## Cert si l'altre NPC és un enemic natural seu (soldats de bàndols contraris).
func is_natural_enemy_of(other: NPC) -> bool:
	return other != null and other != self and is_faction_soldier() \
		and other.is_faction_soldier() and war_side() != other.war_side()


## Fa immune l'NPC als atacs del jugador durant `seconds` (o ho allarga si ja
## ho era fins més enllà).
func grant_player_immunity(seconds: float) -> void:
	if seconds <= 0.0:
		clear_player_immunity()
		return
	var until := Time.get_ticks_msec() + int(ceil(seconds * 1000.0))
	if until > _player_immune_until:
		_player_immune_until = until
	add_to_group("former_companions")


func clear_player_immunity() -> void:
	_player_immune_until = 0
	if is_in_group("former_companions"):
		remove_from_group("former_companions")


## Cert si encara és dins del període d'immunitat després de deixar de ser aliat.
func is_immune_to_player() -> bool:
	return not _dead and Time.get_ticks_msec() < _player_immune_until


## Protecció que aporta el que porta posat l'NPC (roba, armadura, casc i
## màscara), amb la mateixa taula i límit del 40 % que el jugador.
func armor_protection_percent(damage_type: StringName) -> int:
	return Armor.combined_ids_percent([top_item, bottom_item] + gear_items.values(), damage_type)


## Rep mal del jugador. Si encara no era hostil, s'hi torna i, si pertany a una
## facció, tota la facció queda en alerta. A més, els neutrals de la zona que
## ho senten fugen i s'amaguen (vegeu `NpcPanic`).
func take_damage(damage_type: StringName, base_amount: float) -> float:
	return take_damage_from(damage_type, base_amount, &"player")


## Rep mal d'un atacant d'un equip concret. Els acompanyants del jugador no
## reben foc amic; els NPCs atacats per un acompanyant es tornen hostils sense
## activar els flags d'agressió del jugador (per exemple `alcalde_atacat`).
func take_damage_from(damage_type: StringName, base_amount: float,
		attacker_team: StringName = &"player", attacker: Node3D = null) -> float:
	if _dead or health == null:
		return 0.0
	if is_companion:
		if attacker_team == &"player" or attacker_team == combat_team:
			return 0.0
	elif attacker_team == &"player":
		if is_immune_to_player() or CrimeWatch.pardons(self):
			return 0.0
		_hostility.set_attack_flag()
		if not _hostile:
			CrimeWatch.report_assault(self)
		if not _hostile:
			_hostile_by_faction = faction != &""
			make_hostile()
		_hostility.provoke_faction_alert()
	elif _hostility.is_natural_enemy_attack(attacker_team):
		_hostility.respond_to_faction_attack(attacker, attacker_team)
	else:
		if not _hostile:
			_hostile_by_faction = faction != &""
			make_hostile()
	var reduction := float(armor_protection_percent(damage_type)) / 100.0
	var amount := maxf(0.0, base_amount) * (1.0 - reduction)
	_last_hit_by_player = attacker_team == &"player"
	if champion and not _last_hit_by_player:
		amount *= WarChampion.CROWD_DAMAGE
	elif not _last_hit_by_player and station.is_valid() and station.get_object() is WarEmplacement:
		amount *= (station.get_object() as WarEmplacement).crowd_damage()
	_march.alarm(_last_hit_by_player)
	var min_hp := 1.0 if champion or (is_companion and essential_companion) else 0.0
	# Abans del mal: si el cop mata, el cos ha de caure cap al costat que toca.
	if amount > 0.0:
		_hostility.react_to_hit(damage_type, minf(amount, health.current_hp()))
	var applied := health.take_damage(damage_type, amount, min_hp)
	if applied > 0.0:
		AudioDirector.play_impact(&"flesh", global_position)
		if attacker_team == &"player":
			_alert_neutral_bystanders()
	return applied


## Cert si és un guàrdia d'una facció (els que ataquen en veure't).
func is_faction_guard() -> bool:
	return faction_guard


## Cert si aquest NPC no ha d'entrar al pànic d'agressions.
func is_panic_immune() -> bool:
	return panic_immune


func _player_node() -> Node3D:
	if _player == null or not is_instance_valid(_player):
		if is_inside_tree():
			_player = get_tree().get_first_node_in_group("player") as Node3D
	return _player


func _faction_alert() -> Node:
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("FactionAlert")


func _panic_director() -> Node:
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("NpcPanic")


func _on_health_died() -> void:
	if _dead:
		return
	if _last_hit_by_player:
		CrimeWatch.report_death(self)
	die(false)


func is_hostile() -> bool:
	return _hostile


## Cert si l'NPC s'ha d'actualitzar a cada fotograma encara que sigui lluny:
## combat, fugida, acompanyants, converses, concentracions i brot.
func needs_full_rate() -> bool:
	if troop and not _dead and not is_talking():
		return false
	return _dead or _hostile or _fleeing or is_companion or _hostility.in_faction_combat() \
		or _gather_active or _chaos_active or _awareness.investigating or _speaking \
		or _player_nearby or is_talking()


func _physics_process(delta: float) -> void:
	if _lod.refresh(self, delta, needs_full_rate(), troop):
		_apply_lod()
	var tick := delta
	delta = _lod.consume(delta)
	if delta <= 0.0:
		return
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.5
	_body.update_name_label(delta)
	# La frase d'aproximació pot necessitar que el jugador acabi de pujar un
	# tram d'escala: es comprova cada fotograma mentre és dins l'àrea, no només
	# en entrar-hi (quan encara pot ser a la planta de sota).
	if _player_nearby:
		_interaction.maybe_say_proximity_line()
	_presence.tick(delta)
	if _seat.tick(delta):
		_body.animate(delta)
		return
	_patrol_tick(delta)
	# Emputxó lleu del jugador: permet apartar l'NPC per passar.
	velocity.x += _push_velocity.x
	velocity.z += _push_velocity.z
	# Detecció d'encallament mentre persegueix: si vol moure's però no avança
	# (cantonada o moble gran), `ChaseNavigation` engega un rodeig o una
	# reculada. Cal capturar la velocitat i la posició abans del moviment real.
	var wanted := velocity
	var before := global_position
	_move(delta / tick)
	if not _gather_active and not _chaos_active:
		_nav.update_stuck(delta, before, wanted)
	# Decaïment suau de l'emputxó.
	_push_velocity = _push_velocity.lerp(Vector3.ZERO, minf(1.0, delta * 4.0))
	_body.animate(delta)


## De lluny, la postura es refresca menys i l'àrea que detecta el jugador
## s'atura: ningú no hi pot entrar i seguiria comprovant el terra i les parets.
func _apply_lod() -> void:
	if _character != null:
		_character.set_pose_step(_lod.animation_step())
	if _detection_area != null:
		_detection_area.monitoring = _lod.is_full() and not troop


## Mou l'NPC. `steps` és quants tics de física representa aquest pas (més d'un
## quan és lluny). Si està quiet i recolzat, se salta el càlcul de col·lisions.
func _move(steps: float) -> void:
	var resting := is_on_floor() and absf(velocity.x) < 0.001 and absf(velocity.z) < 0.001
	if resting and _rest_ticks > 0 and global_position == _rest_spot:
		_rest_ticks -= 1
		return
	_slide(steps)
	_rest_ticks = REST_RECHECK_TICKS if resting else 0
	_rest_spot = global_position


func _slide(steps: float) -> void:
	if steps <= 1.0:
		move_and_slide()
		return
	# `move_and_slide` avança un sol tic: s'escala la velocitat i es desfà.
	velocity *= steps
	move_and_slide()
	velocity /= steps


func _patrol_tick(delta: float) -> void:
	if station.is_valid() and (_hostile or is_companion):
		if _modal_open():
			velocity = Vector3.ZERO
		else:
			station.call(delta)
		return
	# Acompanyant: segueix el jugador i combat els hostils propers.
	if is_companion:
		_companion.companion_tick(delta)
		return
	# Combat: té prioritat absoluta sobre patrulla, converses i concentracions.
	if _hostile:
		_hostility.hostile_tick(delta)
		return
	# Guardes i soldats de la CdE i de la SGH són enemics naturals i es
	# busquen i ataquen entre ells encara que no siguin hostils al jugador.
	if _hostility.is_faction_soldier() and _hostility.faction_combat_tick(delta):
		return
	# Pànic per una agressió: fugir del jugador i amagar-se fins que marxi.
	if _fleeing:
		_fear.flee_tick(delta)
		return
	# Encanonat de prop: mans enlaire i ni un pas.
	if _fear.held_up_tick(delta):
		return
	# Guàrdia que va a mirar d'on ve un tret.
	if _awareness.investigating:
		_awareness.investigate_tick(delta)
		return
	# Rutina de nit: caminar fins a la porta de casa i desaparèixer-hi.
	if _sleeping:
		velocity.x = 0.0
		velocity.z = 0.0
		return
	if _going_home:
		_routine.go_home_tick(delta)
		return
	if _returning_to_post:
		_routine.return_to_post_tick(delta)
		return
	# Conversa entre NPCs: primer caminar fins al punt de trobada i, un cop
	# allà, quedar-se quiet mirant l'altre NPC (el diàleg el porta el director).
	if _interaction.convo_hold:
		velocity.x = 0.0
		velocity.z = 0.0
		_face_towards(_interaction.convo_face, delta, 6.0)
		return
	if _interaction.convo_walk_target != null:
		_interaction.convo_walk(delta)
		return
	if _chaos_active:
		_fear.chaos_tick(delta)
		return
	if _gather_active:
		_fear.gather_tick(delta)
		return
	if patrol_route.size() < 2:
		velocity.x = 0.0
		velocity.z = 0.0
		_face_player_if_near(delta)
		return
	# Aturat mentre parlem (jugador a prop) o amb un modal obert (diàleg).
	if _player_nearby or _modal_open():
		velocity.x = 0.0
		velocity.z = 0.0
		_face_player_if_near(delta)
		return
	if _wait_t > 0.0:
		_wait_t -= delta
		velocity.x = 0.0
		velocity.z = 0.0
		return
	var target := _route_point(_patrol_i)
	var to := target - global_position
	to.y = 0.0
	var dist: float = to.length()
	if dist < 0.3:
		_patrol_i = (_patrol_i + 1) % patrol_route.size()
		_wait_t = patrol_wait
		velocity.x = 0.0
		velocity.z = 0.0
		return
	_routine.walk_towards(target, patrol_speed, delta)


func _advance_intimidation(delta: float, engaged: bool) -> void:
	var was := _intimidation.intimidated
	_intimidation.advance(delta, engaged)
	if was != _intimidation.intimidated:
		_on_intimidation_changed()


func is_gathering() -> bool:
	return _gather_active


func is_panicking() -> bool:
	return _chaos_active


func is_fleeing() -> bool:
	return _fleeing


## Cert mentre té les mans enlaire perquè l'encanones.
func is_held_up() -> bool:
	return _fear.held_up


## Cert mentre és aturat en un racó, amagat del jugador.
func is_hiding() -> bool:
	return _fleeing and _flee_hidden


## Avança cap a `point` i retorna cert si ja hi és (o prou a prop).
func _step_towards(point: Vector3, speed: float, arrive: float, delta: float) -> bool:
	var to: Vector3 = point - global_position
	to.y = 0.0
	var dist := to.length()
	if dist <= arrive:
		velocity.x = 0.0
		velocity.z = 0.0
		return true
	var dir: Vector3 = to / dist
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	_face_towards(point, delta, 8.0)
	return false


func _face_target(point: Vector3, delta: float) -> void:
	var to: Vector3 = point - global_position
	if Vector2(to.x, to.z).length() < 0.05:
		return
	var yaw := atan2(-to.x, -to.z)
	rotation.y = lerp_angle(rotation.y, yaw, minf(1.0, delta * 8.0))


func _face_player_if_near(delta: float) -> void:
	if not _player_nearby:
		return
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
		if _player == null:
			return
	_face_towards(_player.global_position, delta, 8.0)


## Gira l'NPC suaument cap a una posició del món (només eix Y).
func _face_towards(pos: Vector3, delta: float, rate: float) -> void:
	var to: Vector3 = pos - global_position
	to.y = 0.0
	if Vector2(to.x, to.z).length() < 0.05:
		return
	var yaw := atan2(-to.x, -to.z)
	rotation.y = lerp_angle(rotation.y, yaw, minf(1.0, delta * rate))


func _modal_open() -> bool:
	if not is_inside_tree():
		return false
	var tree := get_tree()
	if tree == null:
		return false
	var gs: Node = tree.root.get_node_or_null("GameState")
	if gs == null:
		return false
	return bool(gs.get("modal_open"))


func _route_point(i: int) -> Vector3:
	var p = patrol_route[i]
	if p is Vector3:
		return p
	return global_position


func _build_collision() -> void:
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.8
	shape.shape = cap
	shape.position = Vector3(0, 0.9, 0)
	add_child(shape)


## Galó diminut sobre el cap: l'únic senyal que un NPC hostil està intimidat.
func _build_intimidation_marker() -> void:
	_intimidation_marker = IntimidationMarker.new()
	_intimidation_marker.position = Vector3(0, _body.model_height() + PROMPT_OFFSET + 0.35, 0)
	add_child(_intimidation_marker)


# --- Intimidació (Autoritat) --------------------------------------------------

## Cert si aquest NPC es pot deixar intimidar. Els robots no.
func can_be_intimidated() -> bool:
	return not is_robot


## Cert mentre l'NPC hostil està intimidat i fa menys mal.
func is_intimidated() -> bool:
	return _intimidation.intimidated


## Multiplicador de mal que aplica ara mateix l'NPC (1.0 si no està intimidat).
func intimidation_damage_multiplier() -> float:
	return _intimidation.damage_multiplier(_player_authority())


func _player_authority() -> int:
	var gs := _game_state()
	if gs == null or not gs.has_method("get_attribute"):
		return 0
	return int(gs.call("get_attribute", Attribute.AUTORITAT))


## Tira la probabilitat d'intimidar l'NPC després d'un cop que ha fet mal.
func try_intimidate(roll := -1.0) -> bool:
	if not _intimidation.try_intimidate(
			_player_authority(), can_be_intimidated(), roll):
		return false
	_on_intimidation_changed()
	return true


## Torna l'NPC a l'estat normal d'agressivitat.
func reset_intimidation() -> void:
	if not _intimidation.intimidated and _intimidation.cooldown_left() <= 0.0:
		return
	_intimidation.reset()
	_on_intimidation_changed()


func _on_intimidation_changed() -> void:
	if _intimidation_marker != null:
		_intimidation_marker.set_active(_intimidation.intimidated)


func _dialogue_manager() -> Node:
	if not is_inside_tree():
		return null
	return get_tree().root.get_node_or_null("DialogueManager")


func _quest_manager() -> Node:
	if not is_inside_tree():
		return null
	return get_tree().root.get_node_or_null("QuestManager")


func _game_state() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("GameState")


func is_dead() -> bool:
	return _dead


## Emputxó lleu per part del jugador: aparta l'NPC una mica perquè el jugador
## pugui passar. `dir` és la direcció des del jugador cap a l'NPC (horitzontal)
## i `strength` la força segons la velocitat del jugador. Super lleu i amb
## decaïment, per no fer volar l'NPC ni trencar la seva patrulla.
func apply_push(dir: Vector3, strength: float = 1.0) -> void:
	if _dead or _sleeping or _going_home:
		return
	if _modal_open():
		return
	var d := dir
	d.y = 0.0
	if d.length() < 0.01:
		return
	d = d.normalized()
	# Força molt moderada: l'NPC només es desplaça una mica.
	var mag := clampf(strength, 0.0, 8.5) * 0.35 + 0.6
	var target := d * minf(mag, 2.0)
	_push_velocity = _push_velocity.lerp(target, 0.6)


## Personatge modular (per inspeccionar la roba o l'esquelet en proves).
func modular_character() -> ModularCharacter:
	return _character


## On té els ulls, perquè els altres el mirin a la cara.
func eye_position() -> Vector3:
	var gaze := _character.gaze() if _character != null else null
	return gaze.eye_position() if gaze != null else global_position + Vector3.UP * 1.6


## Cadàver saquejable d'aquest NPC (null fins que no mor).
func corpse_loot() -> CorpseLoot:
	return _corpse.corpse_loot


func _process(delta: float) -> void:
	if _dead:
		_corpse.settle_tick(delta)


# --- API delegada als mòduls ----------------------------------------------------

# Rutina

func _connect_day_night() -> void:
	_routine.connect_day_night()


## Canvia el lloc on viu i hi va caminant, passant pels punts de `via`.
func move_post(pos: Vector3, yaw: float, via: Array[Vector3] = []) -> void:
	_routine.move_post(pos, yaw, via)


func ensure_present_at(pos: Vector3, yaw: float, pose: StringName = &"") -> void:
	_routine.ensure_present_at(pos, yaw, pose)


# Acompanyant

func make_companion(team: StringName = &"player", essential: bool = false) -> void:
	_companion.make_companion(team, essential)


func end_companion() -> void:
	_companion.end_companion()


# Combat

## `unaware`: és enemic però encara no sap que hi ets, i es queda al seu lloc fins que et vegi o et senti.
func make_hostile(unaware := false) -> void:
	_hostility.make_hostile(unaware)


func make_hostile_from_faction() -> void:
	_hostility.make_hostile_from_faction()


func set_combat_weapon(weapon_id: StringName) -> void:
	_hostility.set_combat_weapon(weapon_id)


func _alert_neutral_bystanders() -> void:
	_hostility.alert_neutral_bystanders()


func has_line_of_sight_to_player() -> bool:
	return _hostility.has_line_of_sight_to_player()


## Cert si et veu de debò: raig lliure i dins del seu con de visió.
func sees_player() -> bool:
	return _awareness.sees_player()


## Cert si no t'espera: ni et persegueix ni et veu.
func is_unaware() -> bool:
	return not _dead and not is_in_combat() and not sees_player()


## Sent un soroll fort (un tret): hostils i guàrdies van a mirar què passa.
func hear_noise(where: Vector3) -> void:
	_awareness.hear(where)


## Cert mentre et busca (hostil) o va a mirar un soroll (guàrdia).
func is_alerted() -> bool:
	return (_hostile or _awareness.investigating) and _awareness.senses.is_alerted()


## Cert mentre et persegueix.
func is_in_combat() -> bool:
	return _hostile and (relentless or _awareness.senses.in_combat())


func effective_sight_range() -> float:
	return _hostility.effective_sight_range()


## Deixa les armes encara que la baralla no vingués d'una alerta de facció: qui dirigeix una batalla el fa
## tornar a marxar o retirar-se.
func stand_down() -> void:
	_hostile_by_faction = _hostile
	_hostility.calm_from_faction()


## Ordre de marxa: avança pels punts, lluita amb qui té a menys d'`engage` metres i es queda al final del camí.
## Amb `leash`, no s'allunya més d'això de l'últim punt.
func march(points: Array, engage := 15.0, leash := 0.0) -> void:
	_march.order(points, engage, leash)


## Es replega: fa tot el camí sense aturar-se a lluitar i, un cop hi és, guarda el lloc com amb `march()`.
func fall_back(points: Array, engage := 15.0, leash := 0.0) -> void:
	_march.order(points, engage, leash)
	_march.withdrawing = true


## Cert si ja és al final del camí que se li ha manat.
func has_marched() -> bool:
	return _march.has_arrived()


func calm_from_faction() -> void:
	_hostility.calm_from_faction()


# Por i aglomeracions

func gather_at(target: Vector3, route: Array = [], speed: float = 4.5, stop_distance: float = 1.8, slot: Variant = null, face: Variant = null) -> void:
	_fear.gather_at(target, route, speed, stop_distance, slot, face)


func panic_wander(center: Vector3, radius: float, speed: float, route: Array = [], bounds: Rect2 = Rect2()) -> void:
	_fear.panic_wander(center, radius, speed, route, bounds)


func flee_from_threat(threat_position: Vector3) -> void:
	_fear.flee_from_threat(threat_position)


func calm_from_fear() -> void:
	_fear.calm_from_fear()


# Interacció i converses

func walk_to_conversation(target: Vector3, face: Vector3) -> void:
	_interaction.walk_to_conversation(target, face)


func has_reached_conversation_spot() -> bool:
	return _interaction.has_reached_conversation_spot()


func begin_conversation(face_pos: Vector3) -> void:
	_interaction.begin_conversation(face_pos)


func end_conversation() -> void:
	_interaction.end_conversation()


func is_talking() -> bool:
	return _interaction.is_talking()


func is_available_for_chatter() -> bool:
	return _interaction.is_available_for_chatter()


func _build_prompt() -> void:
	_interaction.build_prompt()


func _build_detection_area() -> void:
	_interaction.build_detection_area()


func interaction_score(cam: Camera3D) -> float:
	return _interaction.interaction_score(cam)


func interact() -> void:
	_interaction.interact()


# Cos

func _build_visuals() -> void:
	_body.build_visuals()


func _build_name_label() -> void:
	_body.build_name_label()


# Mort i cadàver

func die(convulse: bool = false) -> void:
	_corpse.die(convulse)


func _persist_death() -> void:
	_corpse.persist_death()


func _spawn_corpse_loot() -> void:
	_corpse.spawn_corpse_loot()

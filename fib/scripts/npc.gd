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

const GOLD := Color(0.83, 0.65, 0.25)
const GRAVITY := 20.0
const MaterialFactoryScript := preload("res://scripts/material_factory.gd")
const CharacterAnimatorScript := preload("res://scripts/character_animator.gd")
const NpcCombatScript := preload("res://scripts/npc_combat.gd")
const NpcWeaponLibraryScript := preload("res://scripts/npc_weapon_library.gd")
const InteractionAimScript := preload("res://scripts/interaction_aim.gd")
const NpcLodScript := preload("res://scripts/npc_lod.gd")

## Un NPC quiet i ben recolzat no recalcula col·lisions a cada tic: només ho
## comprova de tant en tant, per si el terra ha canviat.
const REST_RECHECK_TICKS := 30

# --- Cicle de dia i nit -------------------------------------------------------
## Distància a la porta de casa on l'NPC ja considera que hi ha arribat.
const HOME_ARRIVE_DISTANCE := 1.0
## Temps màxim (en segons reals) per arribar a casa abans de desaparèixer
## igualment. Evita que un NPC es quedi encallat contra una paret tota la nit.
const HOME_WALK_TIMEOUT := 60.0
## Distància al lloc de feina o de vida diürna per donar-lo per assolit.
const POST_ARRIVE_DISTANCE := 0.4
## Temps màxim per tornar al lloc de dia abans de reprendre la rutina igualment.
const POST_WALK_TIMEOUT := 60.0

# --- Rètol amb el nom de l'NPC ------------------------------------------------
## Distància màxima (metres) a què es mostra el nom quan el jugador mira l'NPC.
const NAME_LABEL_RANGE := 12.0
## Alçada del prompt "Parlar [E]" per sobre del cap del model.
const PROMPT_OFFSET := 0.35
## Alçada del rètol per sobre del prompt "Parlar [E]".
const NAME_LABEL_OFFSET := 0.42
## Interval (segons) entre comprovacions de mirada: mirar-ho a cada fotograma
## seria innecessari i costós amb molts NPCs a l'escena.
const NAME_CHECK_INTERVAL := 0.15
## Producte escalar mínim per considerar que el jugador mira l'NPC (més estricte
## que el 0.8 d'interacció: el nom només surt quan l'apuntes de prop).
const NAME_LOOK_DOT := 0.92

# --- Alerta de facció ---------------------------------------------------------
## Abast màxim del contacte visual d'un guàrdia (metres).
const FACTION_SIGHT_RANGE := 28.0
## Multiplicador de l'abast visual quan el jugador va ajupit: passa més
## desapercebut i els guàrdies el veuen des de més a prop.
const CROUCH_SIGHT_MULT := 0.5
## Alçada dels ulls de l'NPC i del pit del jugador per al raig de visió.
const SIGHT_EYE_HEIGHT := 1.55
const SIGHT_TARGET_HEIGHT := 1.2

# --- Pànic i fugida (NPCs neutrals) ------------------------------------------
## Velocitat mínima i màxima de la cursa de fuga. Cada NPC en tria una perquè
## la multitud no corri exactament igual.
const FLEE_SPEED_MIN := 4.2
const FLEE_SPEED_MAX := 5.6
## Distància a què el fugitiu ja es considera prou lluny del perill.
const FLEE_SAFE_DISTANCE := 13.0
## Temps màxim corrent abans d'amagar-se igualment, per si no troba mai un
## racó fora de la vista del jugador (sales tancades, passadissos llargs...).
const FLEE_RUN_TIMEOUT := 15.0
## Temps màxim amagat abans de reprendre la rutina encara que el jugador
## continuï a prop.
const FLEE_HIDE_MAX_TIME := 35.0
## Distància a partir de la qual el fugitiu deixa de sentir-se amenaçat i pot
## sortir de l'amagatall.
const FLEE_CALM_DISTANCE := 18.0
## Estona que cal mantenir-se allunyat abans de calmar-se (segons).
const FLEE_CALM_GRACE := 2.5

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
	# Ciudad Caos · El Casco Viejo, la Caridad i El Coso.
	"casco_terraliure": FEMALE_MODEL,
	"casco_predicador": BASE_MALE_MODEL,
	"casco_vecina": FEMALE_MODEL,
	"casco_hermana": FEMALE_MODEL,
	"casco_mayoral": BASE_MALE_MODEL,
	"casco_cautivo": BASE_MALE_MODEL,
	# Ciudad Caos · El Ensanche i l'Embaixada de la CdE.
	"ensanche_cambista": BASE_MALE_MODEL,
	"ensanche_tecnico": FEMALE_MODEL,
	"ensanche_obrero": BASE_MALE_MODEL,
	"ensanche_guardia": BASE_MALE_MODEL,
	"embajada_cde": FEMALE_MODEL,
	# Ciudad Caos · La Estación.
	"estacion_corralero": BASE_MALE_MODEL,
	"estacion_horda": BASE_MALE_MODEL,
	"estacion_traficante": FEMALE_MODEL,
	"estacion_terraliure": FEMALE_MODEL,
	"estacion_mecanico": BASE_MALE_MODEL,
	"estacion_prisionero": BASE_MALE_MODEL,
}
const FALLBACK_MODEL := BASE_MALE_MODEL

# Amplituds de la marxa (oscil·lació sobre l'eix X del pare).
const LEG_SWING := 0.42
const ARM_SWING := 0.26
const ELB_SWING := 0.13

# Noms preferents dels clips incrustats dels models Quaternius (GLB). Si un
# AnimationPlayer no en té cap, no és un model amb animacions útils i s'usa la
# marxa procedural.
const WALK_CLIPS: Array[String] = ["Walk", "Walk_Formal", "Jog_Fwd", "Sprint"]
const IDLE_CLIPS: Array[String] = ["Idle", "Idle_Talking", "Idle_Torch"]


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
var _proximity_line_spoken := false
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
var _home_walk_t := 0.0
var _returning_to_post := false
var _return_post_t := 0.0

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
## S'apliquen al crear l'NPC i quan canvia l'hora; si no hi ha cap franja
## activa, es torna a la patrulla base (`patrol_route` original).
var schedule: Array = []
var daily_pose: StringName = &""
var current_activity: StringName = &""
var _base_route: Array = []
var _base_speed := 0.0
var _base_wait := 0.0
var _base_day_position: Variant = null
var _base_rotation_y := 0.0
var _base_pose: StringName = &""

var _player_nearby := false
var _player: Node3D
# Velocitat d'emputxó lleu (quan el jugador s'hi recolza per passar). Decaeix
# sola; s'hi suma a la velocitat normal abans de move_and_slide.
var _push_velocity := Vector3.ZERO
var _prompt: Label3D
## Rètol amb el `display_name`, visible només quan el jugador mira l'NPC.
var _name_label: Label3D
var _name_check_t := 0.0
var _detection_area: Area3D
var _patrol_i := 0
var _wait_t := 0.0
var _walk_phase := 0.0
var _energy := 0.0  # 0 quiet, 1 caminant (transició suau)
# Concentració al voltant d'un cos (brot del virus): quan és actiu, l'NPC
# segueix una ruta de punts fins a apropar-se al cos i s'hi queda mirant.
var _gather_active := false
var _gather_target := Vector3.ZERO
var _gather_route: Array = []
var _gather_i := 0
var _gather_speed := 4.5
var _gather_stop := 1.8
# Punt propi (fora de la fila) i punt a mirar un cop arribat.
var _gather_slot: Variant = null
var _gather_face := Vector3.ZERO
# --- Pànic desordenat del brot ------------------------------------------------
# Mentre és actiu, l'NPC no va a cap punt fix: corre cap a punts aleatoris
# d'una zona, amb arrencades, aturades i giragonses, perquè el col·lapse no
# sembli una formació.
var _chaos_active := false
var _chaos_center := Vector3.ZERO
var _chaos_radius := 4.0
var _chaos_speed := 5.0
var _chaos_route: Array = []
var _chaos_route_i := 0
var _chaos_leg_t := 0.0
var _chaos_goal := Vector3.ZERO
var _chaos_goal_t := 0.0
var _chaos_wait := 0.0
var _chaos_wobble := 0.0
var _chaos_bounds := Rect2()
# --- Fugida i amagatall d'NPCs neutrals --------------------------------------
# Quan el jugador ataca algú, `NpcPanic` fa que els neutrals de la zona
# s'allunyin corrent fins a perdre de vista l'agressor i s'hi quedin amagats.
var _fleeing := false
var _flee_hidden := false
var _flee_threat := Vector3.ZERO
var _flee_speed := 4.8
var _flee_run_t := 0.0
var _flee_hide_t := 0.0
var _flee_calm_t := 0.0
var _flee_wobble := 0.0
# --- Conversa entre NPCs (la gestiona NPCConversationDirector) -----------------
# Mentre dura una conversa, l'NPC deixa la patrulla, camina fins al punt de
# trobada, es queda quiet mirant l'altre NPC i no respon al jugador.
const CONVERSATION_WALK_TIMEOUT := 6.0
var _convo_walk_target: Variant = null  # Vector3 o null
var _convo_face := Vector3.ZERO
var _convo_arrived := false
var _convo_hold := false
var _convo_t := 0.0
var _model_root: Node3D
var _skeleton: Skeleton3D
# Personatges nous (Quaternius) porten AnimationPlayer amb clips incrustats
# (Idle, Walk...). Si no és null, s'usa en lloc de l'animació procedural.
# Els FBX Mixamo també porten AnimationPlayer, però amb un únic clip estàtic
# ("mixamo_com") que no serveix per caminar: en aquest cas es descarta.
var _animation_player: AnimationPlayer = null
var _walk_clip: String = ""
var _idle_clip: String = ""
var _current_anim: String = ""
# Ossos animats: índex → [base_quat (espai esquelet), amplitud (+1/-1)].
var _swing_bones: Array = []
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
var chase_speed: float = 2.6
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
## Diferència vertical màxima entre l'NPC i el jugador perquè es considerin
## a la mateixa planta i pugui targetar-lo/perseguir-lo. Evita que un NPC de
## la planta de dalt ataqui el jugador de sota a través del forjat.
const TARGET_FLOOR_TOLERANCE := 2.2
## Diferència vertical màxima perquè un atac cos a cos connecti (a més de la
## línia lliure sense forjat, parets ni mobles al mig).
const MELEE_HEIGHT_TOLERANCE := 1.6
var _hostile := false
var _npc_attack_timer := 0.0
## Cert mentre l'NPC és un acompanyant del jugador (sistema `Acompanyants`):
## segueix el jugador i ataca els NPCs hostils en lloc de patrullar o dormir.
var is_companion := false
## Equip de combat de l'acompanyant (per exemple `vandalo` o `raso`). Els
## atacs entre equips contraris es resolen amb `take_damage_from()`.
var combat_team: StringName = &""
## Els acompanyants essencials no poden morir: es queden a 1 PV.
var essential_companion := false
## Blanc actual d'un NPC hostil (el jugador o un acompanyant proper).
var _combat_target: Node3D = null
var _combat_target_timer := 0.0
## Estat intern del seguiment d'acompanyant.
var _companion_follow_speed := 4.6
var _companion_catchup_timer := 0.0
var _companion_nav_target: Node3D = null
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
## Cert si aquest NPC queda fora del pànic d'agressions (`NpcPanic`): no fuig
## ni s'amaga, de manera que sempre es pot parlar amb ell. S'usa per a
## personatges essencials que estan en un lloc tancat, com l'Elías del Motel
## darrere el taulell de recepció.
var panic_immune := false
## Cert si la hostilitat actual ve de l'alerta de facció (i per tant s'ha de
## desfer quan la facció es calmi).
var _hostile_by_faction := false
## Si no és buit, atacar aquest NPC activa aquest flag persistent de
## `DialogueManager`. Serveix perquè el món recordi agressions entre escenes
## (per exemple, haver atacat l'Alcalde o els seus guàrdies).
var attack_flag: StringName = &""
## Si no és buit, en morir aquest NPC activa aquest flag persistent (per
## exemple `alcalde_mort`, que pot obrir la missió de Successió).
var death_flag: StringName = &""
## Ruta de patrulla guardada en tornar-se hostil per poder-la restaurar.
var _patrol_route_saved: Array = []
# --- Navegació de persecució ---------------------------------------------------
## Navegació compartida amb `Enemy` (`ChaseNavigation`): fa que un NPC hostil
## rodegi llits, caixes i parets en lloc d'empènyer-hi contra fins a
## quedar-s'hi encallat (el cas del Doctor Garcia darrere els mobles).
var _nav := ChaseNavigation.new()
## Alçada i radi aproximats del cos de l'NPC, per calibrar els bigotis del
## mòdul de navegació (coincideixen amb la càpsula de `_build_collision`).
const NAV_BODY_HEIGHT := 1.8
const NAV_BODY_RADIUS := 0.35
# --- Acompanyants (`Compagnon`) -------------------------------------------------
## Distància a què l'acompanyant deixa de seguir el jugador.
const COMPANION_FOLLOW_STOP := 2.4
## Distància a què es deixa de caminar i es fa un catch-up al costat del jugador.
const COMPANION_CATCHUP_DISTANCE := 13.0
## Diferència d'alçada que indica canvi de planta i força el catch-up.
const COMPANION_CATCHUP_HEIGHT := 2.2
## Distància màxima perquè un acompanyant triï un hostil com a blanc.
const COMPANION_ENGAGE_RANGE := 38.0
## Radi de cerca del blanc hostil del jugador o dels acompanyants.
const HOSTILE_TARGET_SCAN_INTERVAL := 0.45

# --- Estat de mort (brot del virus) -------------------------------------------
var _dead := false
## Id persistent opcional. Si no és buit, la mort es desa a `GameState` i el
## cadàver (amb el botí) es reconstrueix en tornar a carregar l'escena.
var persistent_id: StringName = &""
## Si és cert, l'NPC s'instancia com a cadàver persistent (sense IA ni diàleg)
## en el lloc on va morir.
var spawn_as_corpse := false
var _settled := false
var _convulse_time := 0.0
var _rest_pos := Vector3.ZERO
var _rest_rot := Vector3.ZERO
# Cadàver saquejable creat en morir (CorpseLoot).
const CORPSE_LOOT_EMPTY_CHANCE := 0.45
const CORPSE_LOOT_MIN_ITEMS := 1
const CORPSE_LOOT_MAX_ITEMS := 2
const CORPSE_LOOT_COUNT_MIN := 1
const CORPSE_LOOT_COUNT_MAX := 2
## Vaines que porta un humà normal dins del cadàver (item `vaines`, 4-15).
## Els NPCs amb una quantitat fixa (per exemple l'Alcalde, 250) sobreescriuen
## `vaines_drop` amb un valor >= 0.
const VAINES_DROP_MIN := 4
const VAINES_DROP_MAX := 15
var vaines_drop := -1
var _corpse_loot: CorpseLoot = null
## Roba modular que porta posada l'NPC (ids de `ClothingLibrary`). Si es deixa
## buida, es tria de manera determinista segons el rol i la zona.
var top_item: StringName = &""
var bottom_item: StringName = &""
var _character: ModularCharacter = null
var _corpse_top_id: StringName = &""
var _corpse_bottom_id: StringName = &""

## Freqüència d'actualització segons la distància a la càmera.
var _lod := NpcLodScript.new(get_instance_id() % 60)
var _rest_ticks := 0
var _rest_spot := Vector3.INF

static var _model_cache := {}
## Zona de l'última escena consultada (vegeu `_zone_name`).
static var _zone_cache_scene := 0
static var _zone_cache_name := ""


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
		_become_corpse()
		return
	add_to_group("interaction_targets")
	_connect_combat_signal()
	_connect_dialogue_signals()
	_connect_anarchy_signal()
	_connect_day_night()
	var anarchy_dm := _dialogue_manager()
	if anarchy_dm != null and bool(anarchy_dm.get_flag("anarquia_raso", false)):
		_apply_anarchy_hostility()
	# El lloc de dia és on apareix l'NPC en carregar l'escena.
	if day_position == null:
		day_position = global_position
	_base_route = patrol_route.duplicate()
	_base_speed = patrol_speed
	_base_wait = patrol_wait
	_base_day_position = day_position
	_base_rotation_y = rotation.y
	_base_pose = daily_pose
	# Rutina per franges: si l'hora actual en té una, hi comença directament.
	_apply_schedule_band(true)
	# Si comencem sobre el primer punt, anem directes al següent.
	if patrol_route.size() >= 2 and global_position.distance_to(_route_point(0)) < 0.6:
		_patrol_i = 1
	else:
		_patrol_i = 0
	# Horari de presència: si ara no li toca ser aquí, queda absent (ocult).
	if _is_absent_by_schedule():
		_away = true
		_hide_actor()
		return
	# Si l'escena s'obre de nit, l'NPC ja és a casa seva i no es veu.
	if _should_sleep_now():
		_sleep_at_home()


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


## Escolta l'inici i el final dels diàlegs perquè l'NPC que parla faci el gest
## de parlar mentre dura la conversa.
func _connect_dialogue_signals() -> void:
	var dm := _dialogue_manager()
	if dm == null:
		return
	if dm.has_signal("dialogue_started") and not dm.dialogue_started.is_connected(_on_dialogue_started):
		dm.dialogue_started.connect(_on_dialogue_started)
	if dm.has_signal("dialogue_ended") and not dm.dialogue_ended.is_connected(_on_dialogue_ended):
		dm.dialogue_ended.connect(_on_dialogue_ended)


func _on_dialogue_started(npc_id: StringName, npc_name: String) -> void:
	if _dead:
		return
	var matches := (not dialogue_id.is_empty() and npc_id == dialogue_id) \
		or (not display_name.is_empty() and npc_name == display_name)
	if matches:
		set_speaking(true)


func _on_dialogue_ended() -> void:
	if _speaking:
		set_speaking(false)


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


# --- Rutina de dia i nit ------------------------------------------------------

func _connect_day_night() -> void:
	var clock := _day_night()
	if clock == null:
		return
	if clock.has_signal("phase_changed") \
			and not clock.phase_changed.is_connected(_on_day_phase_changed):
		clock.phase_changed.connect(_on_day_phase_changed)
	if clock.has_signal("hour_changed") \
			and not clock.hour_changed.is_connected(_on_day_night_hour_changed):
		clock.hour_changed.connect(_on_day_night_hour_changed)


func _day_night() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("DayNight")


## Cert si l'hora del joc cau dins d'algun interval [inici, final) de `ranges`.
static func is_in_hour_ranges(hour: float, ranges: Array) -> bool:
	var h := fposmod(hour, 24.0)
	for raw in ranges:
		if not (raw is Array) or (raw as Array).size() < 2:
			continue
		var start := fposmod(float(raw[0]), 24.0)
		var end := fposmod(float(raw[1]), 24.0)
		if start <= end:
			if h >= start and h < end:
				return true
		elif h >= start or h < end:
			return true
	return false


## Cert si l'NPC ha de ser fora de l'escena segons `presence_hours`/`absence_hours`.
func _is_absent_by_schedule() -> bool:
	if presence_hours.is_empty() and absence_hours.is_empty():
		return false
	var clock := _day_night()
	if clock == null:
		return false
	var hour := float(clock.get("time_of_day"))
	if not presence_hours.is_empty() and not is_in_hour_ranges(hour, presence_hours):
		return true
	if not absence_hours.is_empty() and is_in_hour_ranges(hour, absence_hours):
		return true
	return false


## Cert si aquest NPC ha d'anar a dormir quan es fa fosc.
func _should_sleep_now() -> bool:
	if not sleeps_at_night or faction_guard or _dead or _hostile or _fleeing:
		return false
	if home_position == null or not (home_position is Vector3):
		return false
	var clock := _day_night()
	if clock == null or not clock.is_night():
		return false
	# Els esdeveniments del brot (pànic o concentració) manen sobre la rutina.
	return not _gather_active and not _chaos_active


## El rellotge ha canviat de fase: de nit cap a casa; de dia, despertar.
func _on_day_phase_changed(is_night: bool) -> void:
	if _dead:
		return
	if is_night:
		if _away:
			# Si és fora de l'escena (per exemple a l'església) i es fa fosc,
			# passa la nit a casa directament; de matí hi despertarà.
			if _should_sleep_now():
				_sleep_at_home()
			return
		if _should_sleep_now():
			_begin_going_home()
	elif _sleeping or _going_home:
		_wake_up()


## Ha canviat l'hora: comprova si l'NPC ha d'aparèixer o desaparèixer i si
## comença una altra franja de la seva rutina diària.
func _on_day_night_hour_changed(hour: int, _day: int) -> void:
	_update_schedule_presence()
	_apply_schedule_band(false, float(hour) + 0.01)


## Cert si la franja `band` conté l'hora indicada.
static func band_matches_hour(band: Dictionary, hour: float) -> bool:
	var h := fposmod(hour, 24.0)
	for raw in band.get("hours", []) as Array:
		if not (raw is Array) or (raw as Array).size() < 2:
			continue
		var start := fposmod(float(raw[0]), 24.0)
		var end := fposmod(float(raw[1]), 24.0)
		if start <= end:
			if h >= start and h < end:
				return true
		elif h >= start or h < end:
			return true
	return false


## Franja activa de `schedule` per a l'hora donada (buit si no n'hi ha cap).
func active_schedule_band(hour: float) -> Dictionary:
	for raw in schedule:
		if raw is Dictionary and band_matches_hour(raw as Dictionary, hour):
			return raw as Dictionary
	return {}


## Aplica la franja de rutina que toca. Amb `immediate` (en néixer l'escena)
## col·loca l'NPC directament al lloc de la franja; si no, el fa caminar cap
## al nou destí com fa amb la tornada al lloc de dia.
func _apply_schedule_band(immediate: bool, hour_override: float = -1.0) -> void:
	if schedule.is_empty() and daily_pose == _base_pose:
		return
	var hour := hour_override
	if hour < 0.0:
		var clock := _day_night()
		if clock != null:
			hour = float(clock.get("time_of_day"))
		else:
			hour = 12.0
	var band := active_schedule_band(hour) if not schedule.is_empty() else {}
	var new_pos: Variant = _base_day_position
	var new_route: Array = _base_route.duplicate()
	var new_speed := _base_speed
	var new_wait := _base_wait
	var new_pose := _base_pose
	var new_yaw := _base_rotation_y
	var new_activity := &""
	if not band.is_empty():
		if band.has("position") and band["position"] is Vector3:
			new_pos = band["position"] as Vector3
		if band.has("route") and band["route"] is Array:
			new_route = (band["route"] as Array).duplicate()
		new_speed = float(band.get("speed", new_speed))
		new_wait = float(band.get("wait", new_wait))
		new_pose = StringName(band.get("pose", &"")) if band.get("pose", null) != null else &""
		new_yaw = float(band.get("yaw", new_yaw))
		new_activity = StringName(band.get("activity", &""))
	var pose_changed := new_pose != daily_pose
	var target_changed := false
	if new_pos is Vector3:
		var target: Vector3 = new_pos as Vector3
		var old_pos: Variant = day_position
		if not immediate and old_pos is Vector3 \
				and (old_pos as Vector3).distance_to(target) > POST_ARRIVE_DISTANCE:
			target_changed = true
		day_position = target
	patrol_route = new_route
	patrol_speed = new_speed
	patrol_wait = new_wait
	daily_pose = new_pose
	current_activity = new_activity
	if immediate and day_position is Vector3 and not _away:
		global_position = day_position as Vector3
		rotation.y = new_yaw
	elif target_changed and is_inside_tree() and not _dead and not _away \
			and not _sleeping and not _going_home and not _hostile and not _fleeing \
			and not is_companion:
		_returning_to_post = true
		_return_post_t = 0.0
		_convo_hold = false
		_convo_walk_target = null
		_wait_t = 0.0
		velocity.x = 0.0
		velocity.z = 0.0
	elif not immediate and not target_changed and not _away and not _sleeping \
			and _patrol_i >= patrol_route.size():
		_patrol_i = 0
	if pose_changed:
		_sync_daily_pose(false)


## Canvia la postura quotidiana (work/sit/lean) i l'aplica a l'animador.
func set_daily_pose(pose: StringName) -> void:
	daily_pose = pose
	_sync_daily_pose(false)


func _sync_daily_pose(moving: bool) -> void:
	if _animator == null:
		return
	var want: StringName = &""
	if not moving and daily_pose != &"" and not _dead and not _hostile and not _fleeing \
			and not is_companion:
		want = daily_pose
	_animator.set_pose(want)


## Aplica l'horari de presència: amaga l'NPC fora de les seves hores o el fa
## tornar quan li toca. Si torna de nit, se'n va directament a dormir.
func _update_schedule_presence() -> void:
	if not is_inside_tree() or _dead or _hostile or _fleeing or _gather_active or _chaos_active:
		return
	if _is_absent_by_schedule():
		_set_away(true)
		return
	if _away:
		_set_away(false)
		if _should_sleep_now():
			_sleep_at_home()
		elif day_position is Vector3:
			var to_post: Vector3 = (day_position as Vector3) - global_position
			to_post.y = 0.0
			if to_post.length() > POST_ARRIVE_DISTANCE:
				_returning_to_post = true
				_return_post_t = 0.0


## Marca l'NPC com a absent (fora de l'escena) o el torna a mostrar.
func _set_away(away: bool) -> void:
	if _away == away:
		return
	_away = away
	if away:
		_hide_actor()
	else:
		if _sleeping:
			return
		_show_actor()
		velocity = Vector3.ZERO


## Cert mentre l'NPC és fora de l'escena per l'horari de presència.
func is_away() -> bool:
	return _away


## Amaga el cos i li treu la col·lisió, la IA i la interacció.
func _hide_actor() -> void:
	velocity = Vector3.ZERO
	_push_velocity = Vector3.ZERO
	_player_nearby = false
	set_speaking(false)
	if _prompt != null:
		_prompt.visible = false
	if _name_label != null:
		_name_label.visible = false
	visible = false
	collision_layer = 0
	collision_mask = 0
	if _detection_area != null:
		_detection_area.monitoring = false
	set_physics_process(false)
	if _character != null:
		# Ningú no el veu: tampoc no cal animar-lo.
		_character.process_mode = Node.PROCESS_MODE_DISABLED


## Torna a mostrar el cos amb col·lisió, IA i detecció.
func _show_actor() -> void:
	visible = true
	collision_layer = 1
	collision_mask = 1
	if _detection_area != null:
		_detection_area.monitoring = true
	set_physics_process(true)
	if _character != null:
		_character.process_mode = Node.PROCESS_MODE_INHERIT


## Deixa el que estigui fent i comença a caminar cap a la porta de casa.
func _begin_going_home() -> void:
	if _sleeping or _going_home:
		return
	_convo_hold = false
	_convo_walk_target = null
	_convo_arrived = false
	_returning_to_post = false
	_going_home = true
	_home_walk_t = 0.0
	_wait_t = 0.0
	velocity.x = 0.0
	velocity.z = 0.0
	if _prompt != null:
		_prompt.visible = false
	if _name_label != null:
		_name_label.visible = false


func _go_home_tick(delta: float) -> void:
	if _modal_open():
		velocity.x = 0.0
		velocity.z = 0.0
		return
	_home_walk_t += delta
	var home: Vector3 = home_position
	var to: Vector3 = home - global_position
	to.y = 0.0
	var dist: float = to.length()
	if dist <= HOME_ARRIVE_DISTANCE or _home_walk_t >= HOME_WALK_TIMEOUT:
		_sleep_at_home()
		return
	var dir: Vector3 = to / dist
	velocity.x = dir.x * sleep_walk_speed
	velocity.z = dir.z * sleep_walk_speed
	_face_towards(home, delta, 6.0)


## De matí, l'NPC torna caminant des de casa seva fins al seu lloc de dia
## (l'aparador, l'autobús, el costat del llit de l'hospital...). Quan hi és,
## reprèn la patrulla normal.
func _return_to_post_tick(delta: float) -> void:
	if _modal_open():
		velocity.x = 0.0
		velocity.z = 0.0
		return
	if not (day_position is Vector3):
		_returning_to_post = false
		return
	_return_post_t += delta
	var post: Vector3 = day_position
	var to: Vector3 = post - global_position
	to.y = 0.0
	var dist: float = to.length()
	if dist <= POST_ARRIVE_DISTANCE or _return_post_t >= POST_WALK_TIMEOUT:
		_returning_to_post = false
		_patrol_i = 0
		_wait_t = 0.0
		velocity.x = 0.0
		velocity.z = 0.0
		return
	var dir: Vector3 = to / dist
	var speed := maxf(patrol_speed, sleep_walk_speed)
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	_face_towards(post, delta, 6.0)


## Desapareix a casa seva fins que es faci de dia. No es desactiva del tot:
## continua dins de l'arbre per rebre el senyal de matí i tornar a aparèixer.
func _sleep_at_home() -> void:
	if home_position is Vector3:
		global_position = home_position
	_sleeping = true
	_going_home = false
	_home_walk_t = 0.0
	_returning_to_post = false
	_hide_actor()


## Torna a aparèixer a la porta de casa seva i reprèn la rutina diürna.
func _wake_up() -> void:
	if _dead:
		return
	_sleeping = false
	_going_home = false
	_home_walk_t = 0.0
	_patrol_i = 0
	_wait_t = 0.0
	# Si a aquesta hora encara és fora de l'escena, no es mostra.
	if _is_absent_by_schedule():
		_away = true
		_hide_actor()
		return
	_away = false
	_show_actor()
	velocity = Vector3.ZERO
	# De matí no n'hi ha prou a aparèixer a casa: cal tornar al lloc de dia.
	_returning_to_post = true
	_return_post_t = 0.0


## Cert mentre és a casa (despert o encara de camí).
func is_sleeping() -> bool:
	return _sleeping


func is_going_home() -> bool:
	return _going_home


func is_returning_to_post() -> bool:
	return _returning_to_post


## Força l'NPC a ser present en una posició concreta (esdeveniments d'escena,
## com l'assemblea de l'església): el treu de l'absència o de casa i el planta
## al lloc indicat amb la postura donada.
func ensure_present_at(pos: Vector3, yaw: float, pose: StringName = &"") -> void:
	if _dead:
		return
	_sleeping = false
	_going_home = false
	_home_walk_t = 0.0
	_returning_to_post = false
	_return_post_t = 0.0
	_convo_hold = false
	_convo_walk_target = null
	if _away:
		_away = false
		_show_actor()
	elif not visible:
		_show_actor()
	global_position = pos
	rotation.y = yaw
	daily_pose = pose
	_sync_daily_pose(false)
	velocity = Vector3.ZERO


## Desperta l'NPC si un esdeveniment (brot, atac, conversa...) el necessita.
func _wake_for_event() -> void:
	if _dead or (not _sleeping and not _going_home and not _returning_to_post):
		return
	_sleeping = false
	_going_home = false
	_home_walk_t = 0.0
	_returning_to_post = false
	visible = true
	collision_layer = 1
	collision_mask = 1
	if _detection_area != null:
		_detection_area.monitoring = true
	set_physics_process(true)
	if _character != null:
		_character.process_mode = Node.PROCESS_MODE_INHERIT
	_patrol_i = 0


func _on_combat_requested(npc_id: StringName) -> void:
	if npc_id == dialogue_id:
		_set_attack_flag()
		make_hostile()
		_provoke_faction_alert()


## Converteix l'NPC en acompanyant del jugador. Conserva el seu model, roba,
## armes i animacions; deixa de patrullar, de dormir i de mostrar prompt, i
## passa a seguir el jugador i a atacar els NPCs hostils.
func make_companion(team: StringName = &"player", essential: bool = false) -> void:
	if _dead or is_companion:
		return
	_wake_for_event()
	is_companion = true
	combat_team = team
	essential_companion = essential
	_hostile = false
	_hostile_by_faction = false
	_fleeing = false
	_flee_hidden = false
	_sleeping = false
	_going_home = false
	_returning_to_post = false
	_convo_hold = false
	_convo_walk_target = null
	_gather_active = false
	_chaos_active = false
	sleeps_at_night = false
	faction_guard = false
	patrol_route = []
	velocity = Vector3.ZERO
	_nav.reset()
	_patrol_route_saved = []
	if _prompt != null:
		_prompt.visible = false
	add_to_group("companions")
	_sync_combat_equipment()


## Deixa de ser acompanyant (per exemple en acabar l'assalt, per poder parlar
## amb Javier). Atura el combat, guarda l'arma i torna a mostrar el prompt.
func end_companion() -> void:
	if not is_companion:
		return
	is_companion = false
	essential_companion = false
	remove_from_group("companions")
	# Un acompanyant no pot quedar-se amb un estat de fugida o pànic heretat del
	# combat: en deixar de ser-ho ha de poder parlar amb el jugador a l'instant.
	_fleeing = false
	_flee_hidden = false
	_flee_run_t = 0.0
	_flee_hide_t = 0.0
	_flee_calm_t = 0.0
	_combat_target = null
	velocity = Vector3.ZERO
	_companion_nav_target = null
	_nav.reset()
	if _animator != null:
		_animator.set_aiming(false)
		_animator.set_talking(false)
		_animator.set_combat_ready(false)
	if _npc_combat != null:
		_npc_combat.equip(combat_weapon, false)
	if _prompt != null:
		_prompt.visible = _player_nearby and has_interaction() and not _dead


## Cert si l'NPC és un acompanyant viu.
func is_active_companion() -> bool:
	return is_companion and not _dead


## Torna l'NPC hostil: deixa de patrullar, passa a la capa d'enemics (perquè
## el raycast del jugador el pugui encertar) i comença a perseguir-lo.
func make_hostile() -> void:
	if _dead or _hostile or is_companion:
		return
	_wake_for_event()
	# Un NPC que es defensa deixa de fugir: el pànic és només per als qui no
	# planten cara.
	_fleeing = false
	_flee_hidden = false
	_nav.reset()
	_hostile = true
	_npc_attack_timer = 0.0
	reset_intimidation()
	_sync_combat_equipment()
	_patrol_route_saved = patrol_route.duplicate()
	patrol_route = []
	collision_layer = 3  # capa 1 (món/jugador) + capa 2 (enemics)
	if _prompt != null:
		_prompt.visible = false
	# Només els membres de la facció de El Raso fan fracassar la missió del
	# despertar (atacar l'Alcalde o els seus homes). Els NPC d'altres zones,
	# com en Jonatan del Motel, no hi tenen res a veure.
	if faction == &"raso":
		var qm := _quest_manager()
		if qm != null:
			qm.fail_quest(&"despertar")


## Torna l'NPC hostil perquè la seva facció està en alerta i t'ha vist. Queda
## marcat per poder-lo calmar quan la facció perdi el contacte visual.
func make_hostile_from_faction() -> void:
	if _dead or _hostile:
		return
	_hostile_by_faction = true
	make_hostile()


## Protecció d'armadura que aporta la roba que porta posada l'NPC (peces de
## dalt i de baix), amb la mateixa taula i límit del 40 % que el jugador.
func armor_protection_percent(damage_type: StringName) -> int:
	return Armor.combined_ids_percent([top_item, bottom_item], damage_type)


## Rep mal del jugador. Si encara no era hostil, s'hi torna i, si pertany a una
## facció, tota la facció queda en alerta. A més, els neutrals de la zona que
## ho senten fugen i s'amaguen (vegeu `NpcPanic`).
func take_damage(damage_type: StringName, base_amount: float) -> float:
	return take_damage_from(damage_type, base_amount, &"player")


## Rep mal d'un atacant d'un equip concret. Els acompanyants del jugador no
## reben foc amic; els NPCs atacats per un acompanyant es tornen hostils sense
## activar els flags d'agressió del jugador (per exemple `alcalde_atacat`).
func take_damage_from(damage_type: StringName, base_amount: float,
		attacker_team: StringName = &"player") -> float:
	if _dead or health == null:
		return 0.0
	if is_companion:
		if attacker_team == &"player" or attacker_team == combat_team:
			return 0.0
	else:
		if attacker_team == &"player":
			_set_attack_flag()
		if not _hostile:
			_hostile_by_faction = faction != &""
			make_hostile()
		if attacker_team == &"player":
			_provoke_faction_alert()
	var reduction := float(armor_protection_percent(damage_type)) / 100.0
	var amount := maxf(0.0, base_amount) * (1.0 - reduction)
	var min_hp := 1.0 if is_companion and essential_companion else 0.0
	var applied := health.take_damage(damage_type, amount, min_hp)
	if applied > 0.0:
		AudioDirector.play_impact(&"flesh", global_position)
		if attacker_team == &"player":
			_alert_neutral_bystanders()
		if not _dead:
			_react_to_hit(damage_type, applied)
	return applied


## L'animador reacciona al cop amb una sotragada segons el tipus de mal i la
## direcció des de la qual arriba (perquè el tors reculi cap al costat oposat).
func _react_to_hit(damage_type: StringName, applied: float) -> void:
	if _animator == null:
		return
	var from_dir := Vector3(0.0, 0.0, 1.0)
	if _skeleton != null and is_inside_tree():
		var p := _player_node()
		if p != null:
			var local := _skeleton.global_transform.affine_inverse() * p.global_position
			local.y = 0.0
			if local.length_squared() > 0.0001:
				from_dir = local.normalized()
	var strength := clampf(0.6 + applied / 18.0, 0.6, 1.5)
	_animator.play_hit(damage_type, from_dir, strength)


## Canvia l'arma de combat en calent (per exemple el ganivet d'en Jonatan) i
## actualitza el model si ja és hostil.
func set_combat_weapon(weapon_id: StringName) -> void:
	combat_weapon = weapon_id
	if _hostile and not _dead:
		_sync_combat_equipment()


## Equipa o guarda l'arma i posa l'animador en postura de combat/apuntar.
func _sync_combat_equipment() -> void:
	if _animator == null or _npc_combat == null:
		return
	var armed := (_hostile or is_companion) and not _dead
	_npc_combat.equip(combat_weapon, armed)
	_animator.set_combat_ready(armed)
	_animator.set_aiming(armed and _npc_combat.is_ranged(combat_weapon))


## Avisa el director de pànic perquè els neutrals que hi ha a prop del punt de
## l'agressió fugin. Els guàrdies queden fora del pànic i responen amb
## `FactionAlert`.
func _alert_neutral_bystanders() -> void:
	var director := _panic_director()
	if director == null or not director.has_method("provoke"):
		return
	var threat := global_position
	var player := _player_node()
	if player != null:
		threat = player.global_position
	director.provoke(self, threat)


## Marca de manera persistent que el jugador ha atacat aquest NPC. Així el món
## pot recordar-ho en tornar a l'escena (per exemple, el sergent de l'Ajuntament
## exigeix deixar les armes si has agredit l'Alcalde o els seus guàrdies).
func _set_attack_flag() -> void:
	if attack_flag == &"":
		return
	var dm := _dialogue_manager()
	if dm != null and dm.has_method("set_flag"):
		dm.set_flag(String(attack_flag), true)


## Avisa la facció que l'NPC ha estat atacat (o que ha començat un combat per
## diàleg), perquè els guàrdies que et vegin s'hi afegeixin.
func _provoke_faction_alert() -> void:
	if faction == &"":
		return
	var alert := _faction_alert()
	if alert != null:
		alert.provoke(faction)


## Cert si és un guàrdia d'una facció (els que ataquen en veure't).
func is_faction_guard() -> bool:
	return faction_guard


## Cert si aquest NPC no ha d'entrar al pànic d'agressions.
func is_panic_immune() -> bool:
	return panic_immune


## Contacte visual amb el jugador: dins de l'abast i amb el raig lliure de
## parets i mobles. Els altres NPC també tapen la visió.
func has_line_of_sight_to_player() -> bool:
	if _dead or _away or _sleeping or not visible or not is_inside_tree() or _player_is_invisible():
		return false
	var player := _player_node()
	if player == null:
		return false
	var origin := global_position + Vector3(0.0, SIGHT_EYE_HEIGHT, 0.0)
	var target := player.global_position + Vector3(0.0, SIGHT_TARGET_HEIGHT, 0.0)
	if origin.distance_to(target) > effective_sight_range():
		return false
	var space := get_world_3d().direct_space_state
	if space == null:
		return false
	var query := PhysicsRayQueryParameters3D.create(origin, target, 1)
	query.exclude = [get_rid()]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return false
	var collider = hit.get("collider")
	return collider is Node and (collider as Node).is_in_group("player")


## Abast visual efectiu: els guàrdies veuen menys lluny el jugador ajupit i res
## amb la trampa d'invisibilitat activa.
func effective_sight_range() -> float:
	if _player_is_invisible():
		return 0.0
	if _player_is_crouching():
		var range := FACTION_SIGHT_RANGE * CROUCH_SIGHT_MULT
		var gs := _game_state()
		if gs != null and gs.has_method("has_talent") \
				and bool(gs.call("has_talent", Talent.PAS_SILENCIOS)):
			range *= Talent.CROUCH_DETECTION_MULT
		return range
	return FACTION_SIGHT_RANGE


## Cert si el jugador té activada la trampa d'invisibilitat.
func _player_is_invisible() -> bool:
	if not is_inside_tree():
		return false
	var gs := get_tree().root.get_node_or_null("GameState")
	return gs != null and bool(gs.get("cheat_invisible"))


## Cert si el jugador actual està ajupit. Consulta el mètode `is_crouching()`
## del controlador del jugador, sense acoblar l'NPC a la classe Player.
func _player_is_crouching() -> bool:
	var player := _player_node()
	return player != null and player.has_method("is_crouching") and bool(player.call("is_crouching"))


## La facció ha perdut el contacte visual: recupera la patrulla i el prompt.
## Només afecta els NPC que s'havien tornat hostils per l'alerta de facció.
func calm_from_faction() -> void:
	if _dead or not _hostile or not _hostile_by_faction:
		return
	_hostile_by_faction = false
	_hostile = false
	reset_intimidation()
	_nav.reset()
	_npc_attack_timer = 0.0
	velocity.x = 0.0
	velocity.z = 0.0
	collision_layer = 1
	_sync_combat_equipment()
	patrol_route = _patrol_route_saved.duplicate()
	_patrol_i = 0
	_wait_t = 0.0
	if _prompt != null:
		_prompt.visible = (_player_nearby
			and has_interaction()
			and not is_talking()
			and not _gather_active
			and not _chaos_active
			and not _fleeing)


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
	die(false)


func is_hostile() -> bool:
	return _hostile


## Cert si l'NPC s'ha d'actualitzar a cada fotograma encara que sigui lluny:
## combat, fugida, acompanyants, converses, concentracions i brot.
func needs_full_rate() -> bool:
	return _dead or _hostile or _fleeing or is_companion or _gather_active \
		or _chaos_active or _speaking or _player_nearby or is_talking()


func _physics_process(delta: float) -> void:
	if _lod.refresh(self, delta, needs_full_rate()):
		_apply_lod()
	var tick := delta
	delta = _lod.consume(delta)
	if delta <= 0.0:
		return
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.5
	_update_name_label(delta)
	# La frase d'aproximació pot necessitar que el jugador acabi de pujar un
	# tram d'escala: es comprova cada fotograma mentre és dins l'àrea, no només
	# en entrar-hi (quan encara pot ser a la planta de sota).
	if _player_nearby:
		_maybe_say_proximity_line()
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
	if _hostile or _fleeing or is_companion:
		_nav.update_stuck(delta, before, wanted)
	# Decaïment suau de l'emputxó.
	_push_velocity = _push_velocity.lerp(Vector3.ZERO, minf(1.0, delta * 4.0))
	_animate(delta)


## De lluny, la postura es refresca menys i l'àrea que detecta el jugador
## s'atura: ningú no hi pot entrar i seguiria comprovant el terra i les parets.
func _apply_lod() -> void:
	if _character != null:
		_character.set_pose_step(_lod.animation_step())
	if _detection_area != null:
		_detection_area.monitoring = _lod.is_full()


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
	# Acompanyant: segueix el jugador i combat els hostils propers.
	if is_companion:
		_companion_tick(delta)
		return
	# Combat: té prioritat absoluta sobre patrulla, converses i concentracions.
	if _hostile:
		_hostile_tick(delta)
		return
	# Pànic per una agressió: fugir del jugador i amagar-se fins que marxi.
	if _fleeing:
		_flee_tick(delta)
		return
	# Rutina de nit: caminar fins a la porta de casa i desaparèixer-hi.
	if _sleeping:
		velocity.x = 0.0
		velocity.z = 0.0
		return
	if _going_home:
		_go_home_tick(delta)
		return
	if _returning_to_post:
		_return_to_post_tick(delta)
		return
	# Conversa entre NPCs: primer caminar fins al punt de trobada i, un cop
	# allà, quedar-se quiet mirant l'altre NPC (el diàleg el porta el director).
	if _convo_hold:
		velocity.x = 0.0
		velocity.z = 0.0
		_face_towards(_convo_face, delta, 6.0)
		return
	if _convo_walk_target != null:
		_convo_walk(delta)
		return
	if _chaos_active:
		_chaos_tick(delta)
		return
	if _gather_active:
		_gather_tick(delta)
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
	var dir: Vector3 = to / dist
	velocity.x = dir.x * patrol_speed
	velocity.z = dir.z * patrol_speed
	var target_yaw := atan2(-dir.x, -dir.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, minf(1.0, delta * 6.0))


func _advance_intimidation(delta: float, engaged: bool) -> void:
	var was := _intimidation.intimidated
	_intimidation.advance(delta, engaged)
	if was != _intimidation.intimidated:
		_on_intimidation_changed()


## Persecució i atac contra el jugador o un acompanyant proper. L'NPC s'atura a
## `attack_range` i ataca cada `attack_cooldown` segons; si el blanc s'allunya,
## el persegueix rodejant obstacles amb `ChaseNavigation`.
func _hostile_tick(delta: float) -> void:
	if _dead:
		return
	if _modal_open():
		velocity.x = 0.0
		velocity.z = 0.0
		return
	_npc_attack_timer = maxf(0.0, _npc_attack_timer - delta)
	_select_hostile_target(delta)
	var target := _combat_target
	if target == null or not is_instance_valid(target) or _target_is_dead(target):
		_advance_intimidation(delta, false)
		velocity.x = 0.0
		velocity.z = 0.0
		return
	var target_is_player := target.is_in_group("player")
	if target_is_player:
		_player = target
	_advance_intimidation(delta, target_is_player)
	var to: Vector3 = target.global_position - global_position
	to.y = 0.0
	var dist := to.length()
	var desired: Vector3 = to / dist if dist > 0.001 else Vector3.FORWARD
	var ranged: bool = _npc_combat != null and _npc_combat.is_ranged(combat_weapon)
	var reach := attack_range
	if _npc_combat != null:
		reach = _npc_combat.attack_reach(attack_range, ranged_attack_range, combat_weapon)
	var clear_shot := _has_clear_shot_to(target)
	var vertical_ok := true
	if not ranged:
		vertical_ok = absf(target.global_position.y - global_position.y) <= MELEE_HEIGHT_TOLERANCE
	var can_strike := clear_shot and vertical_ok
	var should_move := dist > reach or not vertical_ok
	if not clear_shot and dist > 0.5:
		should_move = true
	if should_move:
		# Ruta evitant obstacles (llits, caixes, parets...): el mateix ventall
		# de bigotis que fan servir els gossos mutants.
		_sync_nav(target)
		var move_dir := _nav.direction(desired, delta)
		velocity.x = move_dir.x * chase_speed
		velocity.z = move_dir.z * chase_speed
		# Mentre rodeja mira cap on camina; en línia recta, mira el blanc.
		if absf(desired.angle_to(move_dir)) > deg_to_rad(45.0):
			desired = move_dir
	else:
		velocity.x = 0.0
		velocity.z = 0.0
		_nav.reset()
		if _npc_attack_timer <= 0.0 and can_strike:
			_npc_attack_timer = attack_cooldown
			_perform_combat_attack(target)
	if dist > 0.05:
		var yaw := atan2(-desired.x, -desired.z)
		rotation.y = lerp_angle(rotation.y, yaw, minf(1.0, delta * 8.0))


## Tria el blanc hostil: el jugador o l'acompanyant viu més proper del mateix
## pis. Es recalcula periòdicament per repartir els atacs quan hi ha aliats.
func _select_hostile_target(delta: float) -> void:
	_combat_target_timer = maxf(0.0, _combat_target_timer - delta)
	if _combat_target != null and is_instance_valid(_combat_target) \
			and not _target_is_dead(_combat_target) and _combat_target_timer > 0.0 \
			and _same_floor(_combat_target):
		return
	_combat_target_timer = HOSTILE_TARGET_SCAN_INTERVAL
	var best: Node3D = _player_node()
	if best != null and (_player_is_invisible() or not _same_floor(best)):
		best = null
	var best_dist := INF
	if best != null:
		best_dist = global_position.distance_to(best.global_position)
	if is_inside_tree():
		for node in get_tree().get_nodes_in_group("companions"):
			var ally := node as NPC
			if ally == null or ally == self or ally.is_dead() or not ally.is_companion:
				continue
			if absf(ally.global_position.y - global_position.y) > COMPANION_CATCHUP_HEIGHT:
				continue
			var d := global_position.distance_to(ally.global_position)
			if d < best_dist:
				best_dist = d
				best = ally
	_combat_target = best


## Cert si `node` és a la mateixa planta (o prou a prop en vertical, com en
## pujar una escala) per ser perseguit o atacat. Evita atacs a través del
## forjat entre plantes de l'Ajuntament o de qualsevol edifici.
func _same_floor(node: Node3D) -> bool:
	if node == null or not is_instance_valid(node):
		return false
	return absf(node.global_position.y - global_position.y) <= TARGET_FLOOR_TOLERANCE


func _target_is_dead(target: Node3D) -> bool:
	if target == null or not is_instance_valid(target):
		return true
	if target.has_method("is_dead"):
		return bool(target.call("is_dead"))
	return false


## Executa un atac segons l'arma equipada: puny (braços), arma cos a cos
## (brandament) o arma a distància (tret amb traça i possible fallada).
func _perform_combat_attack(target: Node3D = null) -> void:
	var aim := target
	if aim == null or not is_instance_valid(aim):
		aim = _combat_target
	if aim == null or not is_instance_valid(aim):
		aim = _player
	var ranged: bool = _npc_combat != null and _npc_combat.is_ranged(combat_weapon)
	var hit := true
	if ranged:
		hit = randf() <= clampf(ranged_hit_chance, 0.0, 1.0)
	var target_pos := global_position
	if aim != null and is_instance_valid(aim):
		target_pos = aim.global_position + Vector3(0.0, 1.15, 0.0)
	if _npc_combat != null:
		_npc_combat.play_attack(combat_weapon, target_pos, hit)
	elif _animator != null:
		_animator.play_attack(NpcWeaponLibraryScript.attack_animation_for(combat_weapon))
	if ranged and not hit:
		return
	if aim == null or not is_instance_valid(aim) or aim.is_in_group("player"):
		_deal_damage_to_player()
	else:
		_deal_damage_to_npc_target(aim)


## Aplica el mal de l'atac actual amb el tipus de mal de l'arma (Plom, Rovell,
## Voltage o Violència) i la intimidació activa.
func _deal_damage_to_player() -> void:
	var gs := _game_state()
	if gs == null:
		return
	var amount := attack_damage * intimidation_damage_multiplier()
	var dtype: StringName = Attribute.VIOLENCIA
	if _npc_combat != null:
		dtype = _npc_combat.damage_type_for(combat_weapon)
	var applied: float = gs.take_damage(dtype, amount, global_position)
	# El cop que provoca la intimidació encara es rep sencer.
	if applied > 0.0:
		try_intimidate()


## Ataca un acompanyant (o qualsevol NPC contrari) amb el tipus i la potència
## de l'arma equipada.
func _deal_damage_to_npc_target(target: Node3D) -> void:
	if target == null or not is_instance_valid(target):
		return
	if not target.has_method("take_damage_from"):
		return
	var dtype: StringName = Attribute.VIOLENCIA
	if _npc_combat != null:
		dtype = _npc_combat.damage_type_for(combat_weapon)
	var attacker_team := combat_team
	if attacker_team == &"":
		attacker_team = faction if faction != &"" else &"enemy"
	target.call("take_damage_from", dtype, attack_damage, attacker_team)


## Cert si el raig des dels ulls de l'NPC fins al pit del blanc no queda tallat
## per parets, mobles o altres personatges.
func _has_clear_shot_to(target: Node3D) -> bool:
	if target == null or not is_instance_valid(target):
		return false
	if not is_inside_tree():
		return false
	var space := get_world_3d().direct_space_state
	if space == null:
		return true
	var from := global_position + Vector3(0.0, SIGHT_EYE_HEIGHT, 0.0)
	var to := target.global_position + Vector3(0.0, SIGHT_TARGET_HEIGHT, 0.0)
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	query.exclude = [get_rid()]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return true
	var collider = hit.get("collider")
	if collider == target:
		return true
	return target.is_in_group("player") and collider is Node \
		and (collider as Node).is_in_group("player")


## Cert si el raig fins al pit del jugador no queda tallat (compatibilitat).
func _has_clear_shot_to_player() -> bool:
	var player := _player_node()
	return _has_clear_shot_to(player)


## Sincronitza el mòdul de navegació amb la silueta de l'NPC i l'objectiu
## actuals (els bigotis han de fer els raycasts des d'aquest cos).
func _sync_nav(target: Node3D = null) -> void:
	_nav.sync(self, NAV_BODY_HEIGHT, NAV_BODY_RADIUS, collision_mask)
	_nav.target = target if target != null else _player_node()


# --- Acompanyants: seguiment i combat ---------------------------------------

func _companion_tick(delta: float) -> void:
	if _dead:
		return
	if _modal_open():
		velocity.x = 0.0
		velocity.z = 0.0
		return
	_npc_attack_timer = maxf(0.0, _npc_attack_timer - delta)
	_companion_catchup_timer = maxf(0.0, _companion_catchup_timer - delta)
	var target := _nearest_hostile_npc()
	if target != null:
		_companion_combat_tick(target, delta)
		return
	_companion_follow_tick(delta)


func _nearest_hostile_npc() -> NPC:
	if not is_inside_tree():
		return null
	var best: NPC = null
	var best_dist := COMPANION_ENGAGE_RANGE
	for node in get_tree().get_nodes_in_group("npcs"):
		var other := node as NPC
		if other == null or other == self or other.is_dead() or other.is_companion:
			continue
		if other.is_away() or not other.is_hostile():
			continue
		if absf(other.global_position.y - global_position.y) > COMPANION_CATCHUP_HEIGHT:
			continue
		var d := global_position.distance_to(other.global_position)
		if d < best_dist and _has_clear_shot_to(other):
			best_dist = d
			best = other
	return best


func _companion_combat_tick(target: NPC, delta: float) -> void:
	var to: Vector3 = target.global_position - global_position
	to.y = 0.0
	var dist := to.length()
	var desired: Vector3 = to / dist if dist > 0.001 else Vector3.FORWARD
	var ranged: bool = _npc_combat != null and _npc_combat.is_ranged(combat_weapon)
	var reach := attack_range
	if _npc_combat != null:
		reach = _npc_combat.attack_reach(attack_range, ranged_attack_range, combat_weapon)
	var clear_shot := _has_clear_shot_to(target)
	var should_move := dist > reach
	if not clear_shot and dist > 0.5:
		should_move = true
	if should_move:
		_sync_nav(target)
		var move_dir := _nav.direction(desired, delta)
		velocity.x = move_dir.x * chase_speed
		velocity.z = move_dir.z * chase_speed
		if absf(desired.angle_to(move_dir)) > deg_to_rad(45.0):
			desired = move_dir
	else:
		velocity.x = 0.0
		velocity.z = 0.0
		_nav.reset()
		if _npc_attack_timer <= 0.0 and clear_shot:
			_npc_attack_timer = attack_cooldown
			_perform_combat_attack(target)
	if dist > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(-desired.x, -desired.z), minf(1.0, delta * 8.0))


func _companion_follow_tick(delta: float) -> void:
	var player := _player_node()
	if player == null:
		velocity.x = 0.0
		velocity.z = 0.0
		return
	var to: Vector3 = player.global_position - global_position
	var flat := Vector3(to.x, 0.0, to.z)
	var dist := flat.length()
	var height_diff := absf(player.global_position.y - global_position.y)
	if height_diff > COMPANION_CATCHUP_HEIGHT or dist > COMPANION_CATCHUP_DISTANCE:
		if _companion_catchup_timer <= 0.0:
			_companion_catch_up(player)
			_companion_catchup_timer = 0.8
		return
	if dist <= COMPANION_FOLLOW_STOP:
		velocity.x = 0.0
		velocity.z = 0.0
		_nav.reset()
		return
	var desired: Vector3 = flat / dist
	_sync_nav(player)
	var move_dir := _nav.direction(desired, delta)
	velocity.x = move_dir.x * _companion_follow_speed
	velocity.z = move_dir.z * _companion_follow_speed
	if absf(desired.angle_to(move_dir)) > deg_to_rad(45.0):
		desired = move_dir
	if dist > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(-desired.x, -desired.z), minf(1.0, delta * 8.0))


## Col·loca l'acompanyant en un punt lliure al costat del jugador quan s'ha
## quedat enrere o ha canviat de planta (les escales no tenen navmesh).
func _companion_catch_up(player: Node3D) -> void:
	var basis := player.global_transform.basis
	var candidates: Array[Vector3] = [
		player.global_position + basis.z * 1.25 + basis.x * 0.75,
		player.global_position + basis.z * 1.25 - basis.x * 0.75,
		player.global_position + basis.z * 1.8,
		player.global_position,
	]
	var chosen: Vector3 = candidates[0]
	for raw in candidates:
		var p: Vector3 = raw as Vector3
		if _companion_point_is_free(p, player):
			chosen = p
			break
	global_position = chosen
	velocity = Vector3.ZERO
	_nav.reset()


func _companion_point_is_free(point: Vector3, player: Node3D) -> bool:
	if not is_inside_tree():
		return true
	var space := get_world_3d().direct_space_state
	if space == null:
		return true
	var shape := SphereShape3D.new()
	shape.radius = 0.32
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis(), point + Vector3(0.0, 0.6, 0.0))
	query.collision_mask = 1
	var exclude: Array[RID] = [get_rid()]
	if player is CollisionObject3D:
		exclude.append((player as CollisionObject3D).get_rid())
	query.exclude = exclude
	return space.intersect_shape(query, 1).is_empty()


## Fa que l'NPC vagi cap a un punt (el cos d'un altre NPC) seguint una ruta de
## punts intermedis i s'hi quedi a prop mirant-lo. S'usa quan el Convidat
## Nerviós mor i la resta de convidats de la planta baixa s'hi acosten.
##
## `slot` permet donar a cada NPC el seu propi racó al voltant del cos (en lloc
## de fer-los convergir tots al mateix punt) i `face` és el punt que mirarà un
## cop aturat (per defecte, el mateix objectiu).
func gather_at(target: Vector3, route: Array = [], speed: float = 4.5, stop_distance: float = 1.8, slot: Variant = null, face: Variant = null) -> void:
	# Un esdeveniment pot arrencar l'NPC del llit si ja era a casa.
	_wake_for_event()
	# La concentració pel brot té prioritat sobre qualsevol conversa ambiental.
	_convo_hold = false
	_convo_walk_target = null
	_convo_arrived = false
	_chaos_active = false
	_gather_active = true
	_gather_target = target
	_gather_slot = slot if slot is Vector3 else null
	_gather_face = face if face is Vector3 else target
	_gather_route = route.duplicate()
	_gather_i = 0
	_gather_speed = speed
	_gather_stop = stop_distance
	_wait_t = 0.0
	if _prompt != null:
		_prompt.visible = false


func is_gathering() -> bool:
	return _gather_active


func _gather_tick(delta: float) -> void:
	# Amb un diàleg obert s'aturen, però no pas quan el jugador només passa a prop.
	if _modal_open():
		velocity.x = 0.0
		velocity.z = 0.0
		return

	var goal := _gather_target
	var stop := _gather_stop
	if _gather_i < _gather_route.size():
		var p = _gather_route[_gather_i]
		if p is Vector3:
			goal = p
		stop = 0.8
	elif _gather_slot is Vector3:
		goal = _gather_slot

	var to: Vector3 = goal - global_position
	to.y = 0.0
	var dist: float = to.length()
	if dist <= stop:
		velocity.x = 0.0
		velocity.z = 0.0
		if _gather_i < _gather_route.size():
			_gather_i += 1
		else:
			_face_target(_gather_face, delta)
		return

	var dir: Vector3 = to / dist
	velocity.x = dir.x * _gather_speed
	velocity.z = dir.z * _gather_speed
	var target_yaw := atan2(-dir.x, -dir.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, minf(1.0, delta * 8.0))


## Corre sense rumb per una zona al voltant de `center` (el brot del virus).
##
## Primer segueix `route` (per sortir de la sala on és) i, un cop a la zona,
## tria punts aleatoris dins d'un radi: arrenca, gira, s'atura, mira el cos i
## torna a arrencar. `bounds` (Rect2 en XZ) retalla la zona per no ficar-se a
## les parets.
func panic_wander(center: Vector3, radius: float, speed: float, route: Array = [], bounds: Rect2 = Rect2()) -> void:
	if _dead:
		return
	_wake_for_event()
	_convo_hold = false
	_convo_walk_target = null
	_convo_arrived = false
	_gather_active = false
	_chaos_active = true
	_chaos_center = center
	_chaos_radius = maxf(1.2, radius)
	_chaos_speed = maxf(1.0, speed)
	_chaos_route = route.duplicate()
	_chaos_route_i = 0
	_chaos_leg_t = 0.0
	_chaos_wait = randf_range(0.0, 0.35)
	_chaos_goal = global_position
	_chaos_goal_t = 0.0
	_chaos_wobble = randf() * TAU
	_chaos_bounds = bounds
	_wait_t = 0.0
	if _prompt != null:
		_prompt.visible = false


func is_panicking() -> bool:
	return _chaos_active


func _chaos_tick(delta: float) -> void:
	# Amb un diàleg obert s'aturen, però no pas quan el jugador només passa.
	if _modal_open():
		velocity.x = 0.0
		velocity.z = 0.0
		return

	# Primer, arribar a la zona del brot seguint la ruta coneguda.
	if _chaos_route_i < _chaos_route.size():
		var p = _chaos_route[_chaos_route_i]
		_chaos_leg_t += delta
		if p is Vector3:
			var arrived := _step_towards(p, _chaos_speed, 0.9, delta)
			if arrived or _chaos_leg_t >= 9.0:
				_chaos_route_i += 1
				_chaos_leg_t = 0.0
			return
		_chaos_route_i += 1
		_chaos_leg_t = 0.0

	# Aturades curtes entre arrencades, mirant el cos o girant-se de cop.
	if _chaos_wait > 0.0:
		_chaos_wait -= delta
		velocity.x = 0.0
		velocity.z = 0.0
		if randf() < 0.35:
			_face_target(_chaos_center, delta)
		return

	_chaos_goal_t -= delta
	var to: Vector3 = _chaos_goal - global_position
	to.y = 0.0
	if to.length() < 0.7 or _chaos_goal_t <= 0.0:
		_pick_chaos_goal()
		return

	# Marxa erràtica: la direcció ondula lateralment mentre corre.
	var wobble := sin(Time.get_ticks_msec() / 1000.0 * 5.5 + _chaos_wobble) * 0.38
	var dir: Vector3 = to.normalized()
	var side := Vector3(-dir.z, 0.0, dir.x) * wobble
	velocity.x = (dir.x + side.x) * _chaos_speed
	velocity.z = (dir.z + side.z) * _chaos_speed
	_face_towards(_chaos_goal, delta, 9.0)


## Tria el següent punt de fuga: un lloc aleatori de la zona, sense cap ordre.
func _pick_chaos_goal() -> void:
	var ang := randf() * TAU
	var rad := _chaos_radius * randf_range(0.35, 1.0)
	_chaos_goal = _chaos_center + Vector3(cos(ang) * rad, 0.0, sin(ang) * rad)
	if _chaos_bounds.size.x > 0.0 and _chaos_bounds.size.y > 0.0:
		_chaos_goal.x = clampf(_chaos_goal.x, _chaos_bounds.position.x, _chaos_bounds.end.x)
		_chaos_goal.z = clampf(_chaos_goal.z, _chaos_bounds.position.y, _chaos_bounds.end.y)
	_chaos_goal_t = randf_range(1.4, 3.6)
	_chaos_wait = randf_range(0.05, 0.6)


# --- Fugida i amagatall (NPCs neutrals) ---------------------------------------

## Comença a fugir del perill. L'usa `NpcPanic` quan el jugador ataca algú a
## prop. Els guàrdies i els NPC ja hostils no fugen: fan front. Si hi ha un
## esdeveniment scriptat en marxa (brot del virus), tampoc no l'interromp.
func flee_from_threat(threat_position: Vector3) -> void:
	if _dead or _hostile or faction_guard or panic_immune or _away:
		return
	# Els acompanyants del jugador no fugen d'ell: estan lluitant al seu costat.
	if is_companion:
		return
	if _chaos_active or _gather_active:
		return
	# No fem sortir de casa un NPC que ja dorm: seria aparèixer de cop.
	if _sleeping or _going_home:
		return
	_wake_for_event()
	_convo_hold = false
	_convo_walk_target = null
	_convo_arrived = false
	_fleeing = true
	_flee_hidden = false
	_flee_threat = threat_position
	_flee_speed = randf_range(FLEE_SPEED_MIN, FLEE_SPEED_MAX)
	_flee_run_t = 0.0
	_flee_hide_t = 0.0
	_flee_calm_t = 0.0
	_flee_wobble = randf() * TAU
	_wait_t = 0.0
	velocity.x = 0.0
	velocity.z = 0.0
	_nav.reset()
	if _prompt != null:
		_prompt.visible = false
	if _name_label != null:
		_name_label.visible = false


func is_fleeing() -> bool:
	return _fleeing


## Cert mentre és aturat en un racó, amagat del jugador.
func is_hiding() -> bool:
	return _fleeing and _flee_hidden


## Deixa de fugir i torna a la rutina normal (patrulla, conversa...).
func calm_from_fear() -> void:
	if not _fleeing:
		return
	_fleeing = false
	_flee_hidden = false
	_flee_run_t = 0.0
	_flee_hide_t = 0.0
	_flee_calm_t = 0.0
	_nav.reset()
	velocity.x = 0.0
	velocity.z = 0.0
	_patrol_i = 0
	_wait_t = 0.0
	if _prompt != null:
		_prompt.visible = (_player_nearby
			and has_interaction()
			and not is_talking()
			and not _gather_active
			and not _chaos_active)


## Corre allunyant-se del perill fins a perdre'l de vista o ser prou lluny. Un
## cop amagat, s'hi queda quiet mirant cap al perill fins que el jugador marxa
## o passa el temps màxim d'amagatall.
func _flee_tick(delta: float) -> void:
	if _modal_open():
		velocity.x = 0.0
		velocity.z = 0.0
		return
	var player := _player_node()
	if player != null:
		_flee_threat = player.global_position
	var to_threat: Vector3 = global_position - _flee_threat
	to_threat.y = 0.0
	var dist := to_threat.length()
	if _flee_hidden:
		_flee_hidden_tick(delta, dist, player)
		return
	_flee_run_t += delta
	# Si ja no et veu (paret, moble, cantonada) o és prou lluny, es para i
	# s'amaga. El temps límit evita que corri per sempre en un passadís.
	if dist >= FLEE_SAFE_DISTANCE or not has_line_of_sight_to_player() \
			or _flee_run_t >= FLEE_RUN_TIMEOUT:
		_begin_hiding()
		return
	var away: Vector3 = to_threat / dist if dist > 0.001 else Vector3.BACK
	# Balanceig lateral lleuger: la fuga ha de semblar desesperada, no un sprint
	# perfecte. `ChaseNavigation` s'encarrega d'esquivar parets i mobles.
	var wobble := sin(Time.get_ticks_msec() / 1000.0 * 5.0 + _flee_wobble) * 0.18
	away = away.rotated(Vector3.UP, wobble)
	_sync_nav()
	var move_dir := _nav.direction(away, delta)
	velocity.x = move_dir.x * _flee_speed
	velocity.z = move_dir.z * _flee_speed
	_face_towards(global_position + move_dir, delta, 10.0)


func _begin_hiding() -> void:
	_flee_hidden = true
	_flee_hide_t = FLEE_HIDE_MAX_TIME
	_flee_calm_t = 0.0
	velocity.x = 0.0
	velocity.z = 0.0
	_nav.reset()


func _flee_hidden_tick(delta: float, dist: float, player: Node3D) -> void:
	_flee_hide_t -= delta
	velocity.x = 0.0
	velocity.z = 0.0
	# Espiant el perill des del racó, sense moure's.
	_face_towards(_flee_threat, delta, 2.0)
	var far := player == null or dist >= FLEE_CALM_DISTANCE
	if far:
		_flee_calm_t += delta
	else:
		_flee_calm_t = 0.0
	if _flee_hide_t <= 0.0 or _flee_calm_t >= FLEE_CALM_GRACE:
		calm_from_fear()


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


# --- Conversa entre NPCs -----------------------------------------------------

## El director li demana d'anar a un punt per conversar amb un altre NPC.
## `face` és la posició de l'altre NPC (per mirar-lo en arribar).
func walk_to_conversation(target: Vector3, face: Vector3) -> void:
	if _dead:
		return
	_convo_walk_target = target
	_convo_face = face
	_convo_arrived = false
	_convo_hold = false
	_convo_t = 0.0
	velocity = Vector3.ZERO
	if _prompt != null:
		_prompt.visible = false


func _convo_walk(delta: float) -> void:
	_convo_t += delta
	var target: Vector3 = _convo_walk_target
	var to: Vector3 = target - global_position
	to.y = 0.0
	var dist := to.length()
	if dist < 0.3 or _convo_t >= CONVERSATION_WALK_TIMEOUT:
		_convo_walk_target = null
		_convo_arrived = true
		velocity.x = 0.0
		velocity.z = 0.0
		_face_towards(_convo_face, delta, 6.0)
		return
	var dir: Vector3 = to / dist
	var speed := maxf(patrol_speed, 1.2)
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	_face_towards(target, delta, 8.0)


## Cert quan l'NPC ja és al punt de trobada (o ha esgotat el temps).
func has_reached_conversation_spot() -> bool:
	return _convo_arrived


## Comença la conversa pròpiament: quiet i mirant l'altre NPC.
func begin_conversation(face_pos: Vector3) -> void:
	if _dead:
		return
	_convo_walk_target = null
	_convo_arrived = true
	_convo_hold = true
	_convo_t = 0.0
	_convo_face = face_pos
	velocity = Vector3.ZERO
	set_speaking(false)
	if _prompt != null:
		_prompt.visible = false


## Allibera l'NPC: torna a la patrulla normal.
func end_conversation() -> void:
	_convo_hold = false
	_convo_walk_target = null
	_convo_arrived = false
	_convo_t = 0.0
	set_speaking(false)
	if _prompt != null and _player_nearby and not _dead:
		_prompt.visible = has_interaction()


## Cert mentre parla amb un altre NPC (caminant cap a ell o ja plantat).
func is_talking() -> bool:
	return _convo_hold or _convo_walk_target != null


## Disponible per a una conversa ambiental: viu, quiet i sense el jugador a
## tocar (perquè el jugador no li obri un diàleg al mig).
func is_available_for_chatter() -> bool:
	return (not _dead and not _away and not _gather_active and not _chaos_active
		and not _fleeing and not _sleeping and not _going_home
		and not _returning_to_post and not is_talking() and not _player_nearby)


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


# --- Animació (marxa procedural sobre l'esquelet) -------------------------------
#
# Els models no porten animacions útils (clips estàtics d'1 clau), així que la
# marxa es fa per codi: cada os animat té una rotació base en espai del pare
# (braços avall des de la T) i una oscil·lació sobre l'eix X (endavant/enrere)
# amb fase oposada per a cames i braços contralaterals. S'aplica amb
# `set_bone_global_pose_override` com a G = P · Q · rest (P = global del pare
# llegit en el moment; els pares no s'animen mai, així que és estable).

func _animate(delta: float) -> void:
	var h_speed := Vector2(velocity.x, velocity.z).length()
	var want := 1.0 if h_speed > 0.15 else 0.0
	_sync_daily_pose(want > 0.5)
	var pose_drop: float = _animator.pose_vertical_offset() if _animator != null else 0.0
	# Personatges amb clips incrustats (p. ex. l'hostaler nou): usem
	# l'AnimationPlayer en lloc de la marxa procedural.
	if _animation_player != null:
		if want > 0.5:
			_play_embedded(_walk_clip)
			_animation_player.speed_scale = clampf(h_speed / 1.2, 0.6, 1.8)
		else:
			_play_embedded(_idle_clip)
			_animation_player.speed_scale = 1.0
		if _model_root != null:
			_model_root.position.y = pose_drop
		return
	_energy = lerpf(_energy, want, minf(1.0, delta * 5.0))
	if _skeleton == null or _model_root == null:
		return
	if _energy > 0.01:
		_walk_phase += delta * clampf(2.0 + h_speed * 3.2, 2.0, 14.0)
		var s := sin(_walk_phase) * _energy
		_model_root.position.y = absf(cos(_walk_phase)) * 0.035 * _energy + pose_drop
		_model_root.rotation.x = -0.04 * _energy
		for entry in _swing_bones:
			_apply_swing(entry, s)
	else:
		# Repòs: tornem a la posa base i respirem subtilment.
		_walk_phase = 0.0
		_model_root.position.y = lerpf(_model_root.position.y,
			sin(Time.get_ticks_msec() / 900.0) * 0.012 + pose_drop, 0.2)
		_model_root.rotation.x = lerpf(_model_root.rotation.x, 0.0, 0.2)
		for entry in _swing_bones:
			_apply_swing(entry, 0.0)


func _apply_swing(entry: Array, s: float) -> void:
	var skel := _skeleton
	var idx: int = entry[0]
	var base: Quaternion = entry[1]
	var amp: float = entry[2]
	var jointed: bool = entry[3]
	var parent := skel.get_bone_parent(idx)
	var pg: Transform3D = skel.get_bone_global_pose(parent)
	var rest_local: Transform3D = skel.get_bone_rest(idx)
	var q: Quaternion = (Quaternion(Vector3.FORWARD, amp * s) * base).normalized()
	if jointed:
		# Pivot a l'articulació (origen del rest): l'os no es desplaça.
		var e: Vector3 = rest_local.origin
		skel.set_bone_global_pose_override(idx, pg * Transform3D(Basis(q), e) * (Transform3D(Basis(), -e) * rest_local), 1.0, true)
	else:
		skel.set_bone_global_pose_override(idx, pg * Transform3D(Basis(q) * rest_local.basis, rest_local.origin), 1.0, true)


func _register_swing(bone_idx: int, base: Quaternion, amp: float, jointed := false) -> void:
	_swing_bones.append([bone_idx, base.normalized(), amp, jointed])


func _build_collision() -> void:
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.8
	shape.shape = cap
	shape.position = Vector3(0, 0.9, 0)
	add_child(shape)


# --- Aspecte: model fotorrealista ------------------------------------------------

func _build_visuals() -> void:
	_model_root = Node3D.new()
	# Els models miren cap a +Z; el lògica de l'NPC mira cap a -Z: girem el model.
	_model_root.rotation.y = PI
	add_child(_model_root)
	var role := String(model_id if model_id != &"" else dialogue_id)
	var path := model_path_for(StringName(role))
	if not ResourceLoader.exists(path):
		_build_fallback()
		return
	var female := path == FEMALE_MODEL
	var zone := _zone_name()
	var profile: Dictionary
	if not style_profile.is_empty():
		profile = style_profile.duplicate()
	else:
		# Els NPCs amb diàleg propi poden tenir perfil encara que comparteixin
		# el model base amb un altre rol (per exemple, la Pilar amb `raso_veina`).
		var profile_role := String(dialogue_id)
		if profile_role.is_empty() or not CharacterStyleLibrary.has_role_profile(profile_role):
			profile_role = role
		profile = CharacterStyleLibrary.profile_for(profile_role, zone, female)
	if top_item.is_empty() or bottom_item.is_empty():
		if top_item.is_empty():
			top_item = StringName(profile.get("top", &""))
		if bottom_item.is_empty():
			bottom_item = StringName(profile.get("bottom", &""))
	_character = ModularCharacter.new()
	_character.name = "ModularCharacter"
	_model_root.add_child(_character)
	_character.setup({
		"gender": profile["gender"],
		"skin_tone": profile["skin_tone"],
		"hair_style": profile["hair_style"],
		"hair_tone": profile["hair_tone"],
		"beard_style": profile["beard_style"],
		"beard_tone": int(profile.get("beard_tone", profile["hair_tone"])),
		"face_shape": int(profile.get("face_shape", 0)),
		"age": int(profile.get("age", CharacterStyleLibrary.AGE_ADULT)),
		"scar": int(profile.get("scar", 0)),
		"top": top_item,
		"bottom": bottom_item,
		"zone": zone,
	})
	_skeleton = _character.skeleton()
	if _skeleton == null:
		_build_fallback()
		return
	_corpse_top_id = top_item
	_corpse_bottom_id = bottom_item
	_animation_player = _character.animation_player()
	_walk_clip = _pick_clip(WALK_CLIPS)
	_idle_clip = _pick_clip(IDLE_CLIPS)
	if _animation_player != null and (_walk_clip.is_empty() or _idle_clip.is_empty()):
		_animation_player = null
		_walk_clip = ""
		_idle_clip = ""
		_current_anim = ""
	if _animation_player != null:
		# Els clips incrustats Idle/Walk mouen tot l'esquelet (roba inclosa).
		_swing_bones.clear()
		_setup_animator()
		_play_embedded(_idle_clip)
	else:
		_swing_bones.clear()
		_setup_animator()


## Crea la capa procedural i l'auxiliar de combat armat del personatge modular.
func _setup_animator() -> void:
	if _skeleton == null or _character == null:
		return
	_animator = CharacterAnimatorScript.new()
	_npc_combat = NpcCombatScript.new()
	_character.set_animator(_animator)
	_npc_combat.setup(self, _animator)
	if combat_weapon == &"" and use_default_weapon and not spawn_as_corpse:
		combat_weapon = NpcWeaponLibraryScript.default_for(model_id, dialogue_id)
	if _hostile and not _dead:
		_sync_combat_equipment()


## Zona de l'escena actual (per la paleta i el to de la roba). Es llegeix del
## primer node amb `zone` no buit (AmbientLife o DecalPass).
func _zone_name() -> String:
	if not is_inside_tree():
		return ""
	var root := get_tree().current_scene
	if root == null:
		return ""
	# Recórrer tota l'escena per cada NPC era lent als exteriors grans.
	if _zone_cache_scene != root.get_instance_id():
		var found := _find_zone(root)
		if found.is_empty():
			return ""
		_zone_cache_scene = root.get_instance_id()
		_zone_cache_name = found
	return _zone_cache_name


func _find_zone(root: Node) -> String:
	if not String(root.get("zone") if root.get("zone") != null else "").is_empty():
		return String(root.get("zone"))
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur != self:
			var z: Variant = cur.get("zone")
			if z != null and not String(z).is_empty():
				return String(z)
		for ch in cur.get_children():
			stack.append(ch)
	return ""


func _fix_material_alpha(n: Node) -> void:
	# Els FBX arriben amb albedo alfa 0.8 a tot arreu: amb materials en mode
	# alfa (com el cos de home_mediocre) el personatge es veu transparent.
	# Posem l'alfa a 1: el cos queda opac i les pestanyes/cabell (amb textura
	# amb alfa) segueixen retallant-se igual.
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		var mesh: Mesh = mi.mesh
		if mesh != null:
			for s in range(mesh.get_surface_count()):
				var mt: Material = mi.get_surface_override_material(s)
				if mt == null:
					mt = mesh.surface_get_material(s)
				if mt is StandardMaterial3D:
					var sm := mt as StandardMaterial3D
					if sm.albedo_color.a < 1.0:
						sm.albedo_color.a = 1.0
	for ch in n.get_children():
		_fix_material_alpha(ch)


func _find_skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n as Skeleton3D
	for ch in n.get_children():
		var r := _find_skeleton(ch)
		if r != null:
			return r
	return null


func _find_animation_player(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n as AnimationPlayer
	for ch in n.get_children():
		var r := _find_animation_player(ch)
		if r != null:
			return r
	return null


func _play_embedded(anim_name: String) -> void:
	if _animation_player == null or anim_name.is_empty():
		return
	if _current_anim == anim_name:
		return
	if not _animation_player.has_animation(anim_name):
		return
	# Petita barreja perquè el canvi Idle ↔ Walk no faci un salt.
	_animation_player.play(anim_name, 0.2)
	_current_anim = anim_name


## Retorna el primer clip de `candidates` que existeixi a l'AnimationPlayer
## (buit si no n'hi ha cap). Accepta noms amb biblioteca ("lib/Idle").
func _pick_clip(candidates: Array[String]) -> String:
	if _animation_player == null:
		return ""
	var available := _animation_player.get_animation_list()
	for wanted in candidates:
		for anim in available:
			if anim == wanted or anim.ends_with("/" + wanted):
				return anim
	return ""


func _find_bone(suffix: String) -> int:
	if _skeleton == null:
		return -1
	for i in range(_skeleton.get_bone_count()):
		if _skeleton.get_bone_name(i).ends_with(suffix):
			return i
	return -1


func _pose_arms_down() -> void:
	# Els personatges PSX ja arriben amb els braços avall (pose natural en
	# bind, no en T). Registrem els ossos de la marxa amb rotació base
	# identitat: en caminar es balancegen cames i braços des de la pose natural.
	var hip_l := _find_bone("_LeftUpLeg")
	var hip_r := _find_bone("_RightUpLeg")
	if hip_l != -1:
		_register_swing(hip_l, Quaternion(), LEG_SWING)
	if hip_r != -1:
		_register_swing(hip_r, Quaternion(), -LEG_SWING)
	var sho_l := _find_bone("_LeftShoulder")
	var sho_r := _find_bone("_RightShoulder")
	if sho_l != -1:
		_register_swing(sho_l, Quaternion(), -ARM_SWING)
	if sho_r != -1:
		_register_swing(sho_r, Quaternion(), ARM_SWING)
	var elb_l := _find_bone("_LeftForeArm")
	var elb_r := _find_bone("_RightForeArm")
	if elb_l != -1:
		_register_swing(elb_l, Quaternion(), -ELB_SWING, true)
	if elb_r != -1:
		_register_swing(elb_r, Quaternion(), ELB_SWING, true)


func _model_height() -> float:
	# Alçada aproximada del model (per col·locar el prompt a sobre del cap).
	var top := 1.9
	if _model_root == null:
		return top
	var stack: Array = [_model_root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var ab: AABB = (cur as MeshInstance3D).get_aabb()
			top = maxf(top, ab.position.y + ab.size.y)
		for ch in cur.get_children():
			stack.append(ch)
	return top


func _build_fallback() -> void:
	# Si el model no carrega: càpsula visible perquè el diàleg/patrulla segueixin.
	_skeleton = null
	_animation_player = null
	_animator = null
	_npc_combat = null
	_walk_clip = ""
	_idle_clip = ""
	_current_anim = ""
	_swing_bones.clear()
	var mi := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.35
	cap.height = 1.8
	mi.mesh = cap
	mi.position = Vector3(0, 0.9, 0)
	var m := MaterialFactoryScript.make_material(Color(0.5, 0.45, 0.38), 0.8, 0.0, 0.4, 1.5, 220)
	mi.material_override = m
	_model_root.add_child(mi)


func _build_prompt() -> void:
	_prompt = Label3D.new()
	_prompt.text = interaction_prompt_text()
	_prompt.font_size = 24
	_prompt.modulate = GOLD
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.position = Vector3(0, _model_height() + PROMPT_OFFSET, 0)
	_prompt.visible = false
	add_child(_prompt)


## Crea el rètol amb el nom de l'NPC, just a sobre del prompt d'interacció.
## Comença amagat: `_update_name_label` el mostra quan el jugador l'apunta.
func _build_name_label() -> void:
	_name_label = Label3D.new()
	_name_label.text = display_name
	_name_label.font_size = 28
	_name_label.modulate = Color(0.95, 0.86, 0.58)
	_name_label.outline_size = 8
	_name_label.outline_modulate = Color(0.0, 0.0, 0.0, 0.9)
	_name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_name_label.position = Vector3(0, _model_height() + PROMPT_OFFSET + NAME_LABEL_OFFSET, 0)
	_name_label.visible = false
	add_child(_name_label)


## Galó diminut sobre el cap: l'únic senyal que un NPC hostil està intimidat.
func _build_intimidation_marker() -> void:
	_intimidation_marker = IntimidationMarker.new()
	_intimidation_marker.position = Vector3(0, _model_height() + PROMPT_OFFSET + 0.35, 0)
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


## Mostra el nom de l'NPC mentre el jugador el mira de prop. La comprovació es
## fa cada `NAME_CHECK_INTERVAL` segons (no a cada fotograma) i aprofita el
## mateix test de mirada que la interacció, amb un llindar més estricte.
func _update_name_label(delta: float) -> void:
	if _name_label == null:
		return
	if _dead or _hostile or _sleeping or _going_home or _fleeing \
			or is_talking() or _modal_open():
		_name_label.visible = false
		return
	_name_check_t -= delta
	if _name_check_t > 0.0:
		return
	_name_check_t = NAME_CHECK_INTERVAL
	if _name_label.text != display_name:
		_name_label.text = display_name
	_name_label.visible = _should_show_name()


## Cert si el nom de l'NPC ha de sortir: hi ha nom, el jugador és a l'abast i
## l'està mirant directament.
func _should_show_name() -> bool:
	if display_name.is_empty():
		return false
	var cam := _player_camera()
	if cam == null:
		return false
	var chest := global_position + Vector3(0.0, 1.0, 0.0)
	if cam.global_position.distance_to(chest) > NAME_LABEL_RANGE:
		return false
	return _is_player_looking(NAME_LOOK_DOT)


func _build_detection_area() -> void:
	var area := Area3D.new()
	_detection_area = area
	area.collision_layer = 0
	area.collision_mask = 1  # detecta el jugador
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = detection_radius
	shape.shape = sphere
	area.add_child(shape)
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)
	add_child(area)


func _on_body_entered(body: Node3D) -> void:
	if _dead or _sleeping or _going_home:
		return
	if body.is_in_group("player"):
		_player_nearby = true
		_player = body
		# Durant el brot o una conversa entre NPCs no s'ofereix el diàleg. Els
		# NPCs sense diàleg ni botiga (encara pendent d'escriure) tampoc no
		# mostren el prompt de "Parlar" ni el de "Comprar".
		_prompt.visible = (has_interaction()
			and not is_companion
			and not is_talking()
			and not _gather_active
			and not _chaos_active
			and not _fleeing)
		_maybe_say_proximity_line()


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_nearby = false
		_prompt.visible = false
		if not proximity_line_once:
			_proximity_line_spoken = false


## Mostra la frase d'aproximació (una sola vegada si `proximity_line_once`).
func _maybe_say_proximity_line() -> void:
	if proximity_line.is_empty() or _proximity_line_spoken:
		return
	# Si hi ha un límit vertical, no parla fins que el jugador és a la mateixa
	# alçada (o prou a prop). Així un avís a l'escala no surt des del replà de
	# sota, travessant el forjat.
	if not _proximity_height_ok():
		return
	_proximity_line_spoken = true
	if _animator != null:
		_animator.play_talk_burst(4.0)
	if not is_inside_tree():
		return
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_subtitle"):
		hud.show_subtitle(proximity_speaker, proximity_line, 4.0)


## Cert si el jugador és prou a prop en vertical per sentir la frase.
func _proximity_height_ok() -> bool:
	if proximity_max_height_diff < 0.0:
		return true
	var player := _player_node()
	if player == null:
		return false
	return absf(player.global_position.y - global_position.y) <= proximity_max_height_diff


## Puntuació per al gestor central: -1 si l'NPC no es pot interactuar ara
## mateix o no es mira prou; si no, el producte escalar màxim amb la mirada.
func interaction_score(cam: Camera3D) -> float:
	if not _player_nearby or _dead or _sleeping or _going_home or _away \
			or _fleeing or is_talking() or _hostile or is_companion \
			or _chaos_active or _gather_active or not has_interaction():
		return -1.0
	var dot := _look_dot_for(cam)
	return dot if dot >= InteractionAimScript.DEFAULT_MIN_DOT else -1.0


## Executa la interacció (inicia el diàleg o obre la botiga del venedor) des
## del gestor central.
func interact() -> void:
	if interact_override.is_valid():
		var handled: Variant = interact_override.call(self)
		if bool(handled):
			return
	_start_dialogue()


func _player_camera() -> Camera3D:
	var p: Node3D = _player
	if p == null or not is_instance_valid(p):
		p = null
		if is_inside_tree():
			var found := get_tree().get_first_node_in_group("player")
			if found is Node3D:
				p = found as Node3D
				_player = p
	return InteractionAimScript.player_camera(p)


func _look_dot_for(cam: Camera3D) -> float:
	if cam == null:
		return -1.0
	# L'NPC és un humanoide: es pot parlar-hi mirant a qualsevol part
	# (caps, tronc, cames), no només el centre.
	return InteractionAimScript.best_grid_dot(cam, global_transform,
		Vector3(-0.35, 0.0, -0.25), Vector3(0.35, 1.8, 0.25), Vector3i(5, 5, 5))


func _look_dot() -> float:
	return _look_dot_for(_player_camera())


func _is_player_looking(min_dot: float = 0.8) -> bool:
	return _look_dot() >= min_dot


func _start_dialogue() -> void:
	if _dead or _hostile or is_companion or _sleeping or _going_home or _fleeing \
			or is_talking() or _chaos_active or _gather_active:
		return
	if dialogue_id == &"":
		if not vendor_id.is_empty():
			_request_vendor_shop()
		return
	var dm: Node = _dialogue_manager()
	if dm == null:
		return
	var ok: bool = dm.start_dialogue(dialogue_id, display_name)
	if ok:
		pass  # El DialogueScreen gestiona modal_open i el ratolí.


## Obre directament la botiga del venedor (NPC sense diàleg encara). Passa pel
## DialogueManager perquè el HUD és qui escolta `shop_requested`.
func _request_vendor_shop() -> bool:
	if vendor_id == &"" or not is_inside_tree():
		return false
	var dm: Node = _dialogue_manager()
	if dm == null or not dm.has_method("request_shop"):
		return false
	dm.request_shop(vendor_id)
	return true


func _dialogue_manager() -> Node:
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("DialogueManager")


func _quest_manager() -> Node:
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("QuestManager")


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


## Mort pel brot del virus: atura la patrulla i fa caure el cos a terra.
## Amb `convulse`, el cadàver es convulsiona uns segons abans de quedar-se
## quiet. El cadàver reposa a terra i no es mou ni travessa el sòl (s'atura la
## física perquè la gravetat no l'estiri avall, evitant el no-clip).
func die(convulse: bool = false) -> void:
	if _dead:
		return
	# Un cadàver ha de quedar visible encara que l'NPC estigués dormint.
	_wake_for_event()
	_dead = true
	_hostile = false
	if is_companion:
		remove_from_group("companions")
	set_speaking(false)
	AudioDirector.play_impact(&"flesh", global_position)
	if death_flag != &"":
		var dm := _dialogue_manager()
		if dm != null and dm.has_method("set_flag"):
			dm.set_flag(String(death_flag), true)
			# Si l'Alcalde mor, el poble també queda sense líder: els diàlegs
			# que reaccionen a `alcalde_marxat` han de continuar funcionant.
			if death_flag == &"alcalde_mort":
				dm.set_flag("alcalde_marxat", true)
	_persist_death()
	_prepare_corpse_state()
	if _animator != null:
		_animator.play_death(convulse, _death_variant_for_pos())
	_lay_down(convulse)
	_spawn_corpse_loot()
	died.emit(self)


## Variant de caiguda estable per posició (perquè el cadàver persistent surti
## amb la mateixa pose final que quan va morir).
func _death_variant_for_pos() -> int:
	return int(floor(absf(global_position.x * 7.0 + global_position.z * 13.0))) % 2


## Atura la rutina, el combat i la col·lisió d'un NPC que ha mort. Compartit
## entre la mort en joc (`die`) i la reconstrucció en carregar l'escena
## (`_become_corpse`).
func _prepare_corpse_state() -> void:
	reset_intimidation()
	if _character != null:
		# La caiguda es veu sencera encara que l'NPC mori lluny.
		_character.process_mode = Node.PROCESS_MODE_INHERIT
		_character.set_pose_step(1)
	_gather_active = false
	_chaos_active = false
	_fleeing = false
	_flee_hidden = false
	_convo_hold = false
	_convo_walk_target = null
	patrol_route = []
	_player_nearby = false
	_speaking = false
	if _animator != null:
		_animator.set_talking(false)
		_animator.set_aiming(false)
		_animator.set_combat_ready(false)
	if _npc_combat != null:
		_npc_combat.equip(combat_weapon, false)
	if _animation_player != null:
		# El cadàver ha de quedar quiet: si no, es quedaria reproduint el Walk.
		_animation_player.stop()
		_current_anim = ""
	if _prompt != null:
		_prompt.visible = false
	if _name_label != null:
		_name_label.visible = false
	if _detection_area != null:
		_detection_area.monitoring = false
	# Deixa de xocar amb res (es pot passar per sobre del cadàver) i atura la
	# física perquè el cos no caigui pel terra ni continuï patrullant.
	collision_layer = 0
	collision_mask = 0
	set_physics_process(false)


## Converteix l'NPC en cadàver persistent en carregar l'escena: mateixa pose
## final que `_lay_down`, però sense animació ni so.
func _become_corpse() -> void:
	if _dead:
		return
	_dead = true
	_hostile = false
	_prepare_corpse_state()
	position.y += 0.35
	rotation.x = deg_to_rad(-90.0)
	_rest_pos = position
	_rest_rot = rotation
	_settled = true
	if _animator != null:
		_animator.set_dead_pose(_death_variant_for_pos())
	if _character != null:
		_character.refresh_pose_now()
	_spawn_corpse_loot()


## Desa la mort de l'NPC persistent a `GameState` (posició i orientació).
func _persist_death() -> void:
	if persistent_id == &"" or not is_inside_tree():
		return
	var gs := _game_state()
	if gs != null and gs.has_method("mark_enemy_dead"):
		var scene_path := ""
		var current := get_tree().current_scene
		if current != null:
			scene_path = current.scene_file_path
		gs.mark_enemy_dead(persistent_id, global_position, rotation.y, scene_path)


## Taula d'objectes del cadàver d'aquest NPC (per defecte, el botí general).
func corpse_loot_table() -> Array:
	return ItemDB.loot_pool()


## Quantitat de Vaines en mà que porta el cadàver: fixa si `vaines_drop` >= 0,
## o aleatòria entre 4 i 15 per als humans normals.
func vaines_carried() -> int:
	if vaines_drop >= 0:
		return vaines_drop
	return randi_range(VAINES_DROP_MIN, VAINES_DROP_MAX)


## Crea la zona de saqueig del cadàver perquè es pugui escorcollar amb la
## mateixa pantalla de botí que els contenidors.
func _spawn_corpse_loot() -> void:
	if _corpse_loot != null and is_instance_valid(_corpse_loot):
		return
	if not is_inside_tree():
		return
	var entries := LootContainer.generate_entries(
		corpse_loot_table(), CORPSE_LOOT_MIN_ITEMS, CORPSE_LOOT_MAX_ITEMS,
		CORPSE_LOOT_COUNT_MIN, CORPSE_LOOT_COUNT_MAX, CORPSE_LOOT_EMPTY_CHANCE
	)
	var carried := vaines_carried()
	if carried > 0:
		entries.append({"id": ItemDB.VAINES_ITEM_ID, "count": carried})
	# La roba que porta l'NPC també és botí: en agafar-la del cadàver, la peça
	# desapareix del cos fins a deixar-lo en roba interior (estil Fallout).
	# Els ids de la peça original es conserven per poder sincronitzar el model
	# amb el botí en reconstruir un cadàver persistent.
	if _corpse_top_id.is_empty():
		_corpse_top_id = top_item
	if _corpse_bottom_id.is_empty():
		_corpse_bottom_id = bottom_item
	if not _corpse_bottom_id.is_empty() and ItemDB.by_id(_corpse_bottom_id) != null:
		entries.push_front({"id": _corpse_bottom_id, "count": 1})
	if not _corpse_top_id.is_empty() and ItemDB.by_id(_corpse_top_id) != null:
		entries.push_front({"id": _corpse_top_id, "count": 1})
	var loot := CorpseLoot.new()
	var title := display_name if not display_name.is_empty() else "persona"
	# Els NPCs amb `persistent_id` conserven el botí del cadàver entre escenes,
	# igual que els enemics persistents (clau `corpse_<id>`).
	var persist := persistent_id != &""
	var state_id := StringName("corpse_%s" % String(persistent_id)) if persist else &""
	loot.configure(title, entries, state_id, persist)
	loot.top_level = true
	add_child(loot)
	loot.global_position = global_position + Vector3(0.0, 0.05, 0.0)
	loot.item_taken.connect(_on_corpse_item_taken)
	loot.item_put.connect(_on_corpse_item_put)
	_corpse_loot = loot
	if persist:
		loot.persist_now()
	_sync_corpse_clothing_to_loot()


## Sincronitza la roba visible del cadàver amb el botí que li queda: en
## reconstruir un cadàver persistent, la roba ja presa no ha de tornar a sortir
## al cos, i la que s'hi hagi tornat a deixar sí que s'hi ha de veure.
func _sync_corpse_clothing_to_loot() -> void:
	if _character == null or _corpse_loot == null or not is_instance_valid(_corpse_loot):
		return
	var has_top := false
	var has_bottom := false
	for raw in _corpse_loot.loot_entries():
		if not (raw is Dictionary):
			continue
		var id := StringName((raw as Dictionary).get("id", &""))
		if not _corpse_top_id.is_empty() and id == _corpse_top_id:
			has_top = true
		elif not _corpse_bottom_id.is_empty() and id == _corpse_bottom_id:
			has_bottom = true
	if not _corpse_top_id.is_empty():
		if has_top and top_item != _corpse_top_id:
			_character.set_top_item(_corpse_top_id)
			top_item = _corpse_top_id
		elif not has_top and not top_item.is_empty():
			_character.remove_top()
			top_item = &""
	if not _corpse_bottom_id.is_empty():
		if has_bottom and bottom_item != _corpse_bottom_id:
			_character.set_bottom_item(_corpse_bottom_id)
			bottom_item = _corpse_bottom_id
		elif not has_bottom and not bottom_item.is_empty():
			_character.remove_bottom()
			bottom_item = &""


func _on_corpse_item_taken(id: StringName, _count: int) -> void:
	if _character == null:
		return
	if id == _corpse_top_id:
		_character.remove_top()
		top_item = &""
	if id == _corpse_bottom_id:
		_character.remove_bottom()
		bottom_item = &""


func _on_corpse_item_put(id: StringName, _count: int) -> void:
	if _character == null:
		return
	if id == _corpse_top_id and top_item.is_empty():
		_character.set_top_item(id)
		top_item = id
	elif id == _corpse_bottom_id and bottom_item.is_empty():
		_character.set_bottom_item(id)
		bottom_item = id


## Personatge modular (per inspeccionar la roba o l'esquelet en proves).
func modular_character() -> ModularCharacter:
	return _character


## Cadàver saquejable d'aquest NPC (null fins que no mor).
func corpse_loot() -> CorpseLoot:
	return _corpse_loot


## Fa caure el cos endavant fins a quedar estirat a terra. El pivot es puja a
## l'alçada del tors perquè, en rotar, el cos reposi sobre el terra en lloc
## d'enfonsar-s'hi (o de quedar surant a l'aire).
func _lay_down(convulse: bool) -> void:
	# Primer els genolls cedeixen (petita pujada del tors) i tot seguit el cos
	# cau endavant fins a quedar estirat; l'animador plega els membres alhora.
	var base_y := position.y
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_QUAD)
	tw.tween_property(self, "position:y", base_y + 0.10, 0.16).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "position:y", base_y + 0.35, 0.62).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(self, "rotation:x", deg_to_rad(-90.0), 0.62).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		_rest_pos = position
		_rest_rot = rotation
		_settled = true
		if convulse:
			_convulse_time = 2.6
	)


## Convulsions: mentre dura `_convulse_time` sacseja el cadàver al voltant de
## la posició de repòs, i després el deixa quiet (i atura el processament).
func _process(delta: float) -> void:
	if not _dead:
		return
	if _convulse_time > 0.0:
		_convulse_time -= delta
		var t := float(Time.get_ticks_msec()) / 1000.0
		position = _rest_pos + Vector3(
			sin(t * 42.0) * 0.06,
			0.0,
			cos(t * 47.0) * 0.06
		)
		rotation = _rest_rot + Vector3(
			sin(t * 33.0) * 0.07,
			sin(t * 29.0) * 0.05,
			cos(t * 37.0) * 0.07
		)
	elif _settled:
		position = position.lerp(_rest_pos, minf(1.0, delta * 10.0))
		rotation = rotation.lerp(_rest_rot, minf(1.0, delta * 10.0))
		if position.distance_to(_rest_pos) < 0.001 and (rotation - _rest_rot).length() < 0.001:
			set_process(false)

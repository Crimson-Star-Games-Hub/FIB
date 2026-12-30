class_name Enemy
extends CharacterBody3D

const MaterialFactoryScript := preload("res://scripts/material_factory.gd")
const QuitapenasBreakScript := preload("res://scripts/quitapenas_break.gd")
## Enemic sentinella (art decó) amb salut pròpia, barra de salut flotant i
## atac contra el jugador quan és a l'abast. Es construeix proceduralment
## (cos cilíndric negre amb bandes daurades i un ull lluminós).
##
## Rep mal del jugador via `take_damage(tipus, base)` — la resistència de
## l'enemic s'aplica sola. En morir, dona XP i Vaines i s'elimina.

signal damaged(applied: float, damage_type: StringName)
signal died

const GOLD := Color(0.85, 0.68, 0.28)
const GOLD_BAR := Color(0.96, 0.8, 0.34)
const GOLD_DIM := Color(0.58, 0.45, 0.18)
const BODY := Color(0.08, 0.09, 0.11)
const EYE := Color(1.0, 0.88, 0.5)

const BAR_WIDTH := 1.0
const BAR_HEIGHT := 0.11
const BAR_OFFSET := 2.15

## Distància del galó d'intimidació per sobre de la barra de salut.
const INTIMIDATION_MARKER_OFFSET := 0.32

## Multiplicador del radi de percepció quan el jugador porta la llanterna
## encesa: la llum el delata des de més lluny.
const FLASHLIGHT_AGGRO_MULT := 1.7
## Multiplicador del radi de percepció quan el jugador va ajupit: passa més
## desapercebut. També redueix l'abast amb què els sentinelles estàtics ataquen,
## perquè el seu únic "radar" és la distància d'atac.
const CROUCH_AGGRO_MULT := 0.55

var display_name: String = "Sentinella"
## Identificador del tipus d'enemic (per a objectius de missió "enemy").
var enemy_id: StringName = &"sentinella"
## Els robots no es deixen intimidar per l'Autoritat del jugador. Els enemics
## futurs d'aquest tipus només han de posar aquest flag a cert.
var is_robot := false
## Id persistent opcional. Si no és buit, la mort es guarda a `GameState` i el
## cadàver es reconstrueix en tornar a carregar l'escena (gossos del clavegueram
## i del búnker).
var persistent_id: StringName = &""
## Si és cert, l'enemic s'instancia com a cadàver persistent (sense IA ni
## col·lisió) en el lloc on va morir.
var spawn_as_corpse := false
var health: Health
var attack_damage: float = 8.0
var attack_type: StringName = Attribute.PLOM
var attack_range: float = 3.0
var attack_cooldown: float = 1.4
## Velocitat de persecució horitzontal. 0 = enemic estàtic (sentinella).
var chase_speed: float = 0.0
## Distància a partir de la qual deixa de perseguir el jugador. 0 = sense límit.
var aggro_range: float = 0.0
## Si és cert, cal línia de visió lliure (sense parets, mobles ni portes al
## mig) i tenir-lo al davant per detectar el jugador. Si el perd de vista una
## estona, busca l'últim lloc conegut i, si no el troba, es rendeix.
var aggro_needs_sight := false
## Punts de patrulla (buit = sense patrulla). El gos camina entre ells fent
## servir la locomoció normal i s'atura uns instants a cada punt.
var patrol_points: Array[Vector3] = []
var patrol_speed: float = 1.35
var patrol_wait_min: float = 1.8
var patrol_wait_max: float = 3.6
## Radi de percepció auditiva (0 = sord). El soroll del jugador depèn de si
## va ajupit, camina o corre; en sentir-lo sense veure'l, s'atura, mira cap al
## soroll i hi va (vegeu `Perception`).
var hearing_range: float = 0.0
var xp_reward: int = 25
## Vaines que porta el cadàver com a objecte `vaines` (0 = cap). No es paga
## directament en morir: el jugador les ha de recollir del cadàver.
var vaines_reward: int = 0

# --- Persecució: línia de visió i separació -----------------------------------
## Radi mínim entre dos perseguidors perquè no s'apilin un sobre l'altre.
const SEPARATION_RADIUS := 1.7
## Pes de la separació respecte del rumb cap al jugador.
const SEPARATION_WEIGHT := 0.85

# --- Patrulla i cerca ---------------------------------------------------------
const PATROL_ARRIVE_DISTANCE := 0.35
## Distància al seu lloc a partir de la qual un enemic sense patrulla hi torna.
const HOME_DISTANCE := 0.6

# --- Botí del cadàver ---------------------------------------------------------
## Probabilitat que el cadàver no tingui res a dins (a més de les Quitapenas
## clavades, que cauen a terra com sempre).
const CORPSE_LOOT_EMPTY_CHANCE := 0.35
const CORPSE_LOOT_MIN_ITEMS := 1
const CORPSE_LOOT_MAX_ITEMS := 2
const CORPSE_LOOT_COUNT_MIN := 1
const CORPSE_LOOT_COUNT_MAX := 2
var _corpse_loot: CorpseLoot = null
var _corpse_built := false

# --- Evasió d'obstacles (persecució) -----------------------------------------
## Navegació de persecució (ventall de bigotis + rodeigs d'encallament). Viu
## al mòdul compartit `ChaseNavigation`, que també fan servir els NPCs hostils:
## perseguidors i personatges rodegen caixes i parets amb la mateixa lògica.
var _nav := ChaseNavigation.new()

## Alçada i radi aproximats del cos per als bigotis d'evasió. Les subclasses
## (per exemple `MutantDog`) els ajusten a la seva silueta.
var body_height := 1.9
var body_radius := 0.4
## Pujada d'esglaons petits (voreres de 0,22 m, plataforma de les bombes de
## 0,30 m...). Els perseguidors no tenen gravetat ni pujada automàtica com el
## jugador: sense això es queden encallats contra el cantell de la plataforma.
const STEP_UP_HEIGHT := 0.45
## Distància per davant on es prova el graó; `MutantDog` l'amplia pel seu
## collider allargat.
var step_probe_distance := 0.55
## Distància màxima per baixar suaument quan es trepitja un esglaó inferior.
const STEP_DOWN_SNAP := 0.6
const STEP_DOWN_SPEED := 8.0
## Diferència vertical màxima entre el cos i el jugador per atacar cos a cos.
## Evita que els gossos mosseguin des de sota el cantell d'una plataforma de
## 0,30 m sense pujar-hi: si el jugador és més amunt, continuen la persecució.
const MELEE_HEIGHT_TOLERANCE := 0.18
## Fins on arriba un cop o un salt amb mossegada quan el jugador és més amunt (o
## més avall) i no s'hi pot pujar: una taula, un cotxe o una caixa no són refugi.
const MELEE_REACH_HEIGHT := 1.3
## Temps que intenta pujar un esglaó baix abans de mossegar des d'on és. Evita
## que un cantell difícil el deixi sense atacar.
const STEP_GIVE_UP_TIME := 1.0
## Marge més enllà de la cara tocada pels bigotis on es prova el sostre del graó.
const STEP_LANDING_MARGIN := 0.10
## Temps que el cos manté l'alçada del graó mentre el centre acaba de passar-hi
## a sobre (el collider és més llarg que el radi del cos i el cantell li queda
## enrere uns centímetres): sense això `_settle_on_ground` el tornaria a baixar
## abans d'entrar a la plataforma i s'hi quedaria encallat mossegant el cantell.
const STEP_SUPPORT_TIME := 0.5
## Diferència per sota de la qual es considera que el cos ja descansa al graó.
const STEP_SUPPORT_GAP := 0.08
## Distància curta cap endavant amb què es comprova que l'obstacle baix ja toca
## el collider: el bigoti pot detectar la cara de lluny en un atac diagonal,
## però no s'ha de pujar fins que el cos hi és a punt d'entrar.
const STEP_CONTACT_PROBE := 0.08
## Cosinus mínim entre on mira i on ets per poder atacar.
const ATTACK_FACING := 0.5

var _player: Node3D
var _excluded_player: Node3D
var _attack_timer := 0.0
var _dead := false
var _step_support_timer := 0.0
## Temps que fa que té el jugador a tocar però a una alçada que no abasta.
var _step_blocked_time := 0.0
## Què sap del jugador: calma, sospita, cerca o combat.
var _perception := Perception.new()
## Lloc on viu un enemic sense patrulla: hi torna si es rendeix.
var _home := Vector3.ZERO
var _home_set := false
var _search_yaw := 0.0
var _patrol_index := 0
var _patrol_wait := -1.0
var _bar_root: Node3D
var _bar_fill: MeshInstance3D
var _bar_back: MeshInstance3D
var _eye_mat: StandardMaterial3D
var _body_mat: StandardMaterial3D
var _hit_flash := 0.0
## Colors i energies de l'ull: en intimidar-se, la llum càlida es torna freda
## i més tènue (feedback discret, sense text).
var _eye_normal_color := EYE
var _eye_normal_energy := 2.2
var _eye_intimidated_color := Color(0.56, 0.68, 0.74)
var _eye_intimidated_energy := 0.9
## Estat d'intimidació per Autoritat (compartit amb els NPCs hostils).
var _intimidation := Intimidation.new()
var _intimidation_marker: IntimidationMarker
## Resultats de les Quitapenas clavades en aquest enemic. Es resolen quan mor:
## l'arma sencera o les restes de material cauen al costat del cadàver.
var _thrown_quitapenas: Array = []
var _stuck_quitapenas_nodes: Array[Node3D] = []


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING  # sense gravetat automàtic
	collision_layer = 2   # detectable pel raycast del jugador
	collision_mask = 1    # col·lisiona amb el món
	if not spawn_as_corpse:
		add_to_group("enemies")
	_build_collision()
	_build_visuals()
	_build_health_bar()
	_build_intimidation_marker()
	_ensure_health()
	_patrol_index = 0
	_patrol_wait = randf_range(patrol_wait_min, patrol_wait_max) \
		if not patrol_points.is_empty() else -1.0
	if spawn_as_corpse:
		become_corpse()
	else:
		ActorMemory.track(self)


## On se l'ha de trobar en tornar (`ActorMemory`). Si et perseguia, et perd i
## torna al seu lloc: no t'espera darrere la porta.
func memory_place() -> Variant:
	return null if _perception.in_combat() else global_position


## Assegura que la salut existeix i està connectada (un sol cop), tant si
## setup() es crida abans com després d'entrar a l'escena.
func _ensure_health() -> void:
	if health == null:
		health = Health.new()
		health.setup(CharacterStats.new())
	if not health.damaged.is_connected(_on_damaged):
		health.damaged.connect(_on_damaged)
	if not health.died.is_connected(_on_died):
		health.died.connect(_on_died)


## Configura l'enemic (nom, PV, mal, tipus, recompenses, resistències).
func setup(
	p_name: String,
	max_hp: float,
	p_attack_damage: float,
	p_attack_type: StringName,
	p_xp: int,
	p_vaines: int,
	resistances: Dictionary = {},
) -> void:
	display_name = p_name
	attack_damage = p_attack_damage
	attack_type = p_attack_type
	xp_reward = p_xp
	vaines_reward = p_vaines
	_ensure_health()
	for attr in resistances:
		health.get_stats().set_attribute(attr, int(resistances[attr]))
	health.set_max_hp(max_hp)
	_refresh_bar()


## Rep mal d'un tipus concret (la resistència de l'enemic s'aplica). Retorna
## el mal realment aplicat.
func take_damage(damage_type: StringName, base_amount: float) -> float:
	if _dead:
		return 0.0
	_hit_flash = 1.0
	var was_alerted := _perception.is_alerted()
	_perception.enter_combat(_player.global_position if is_instance_valid(_player) \
		and _player.is_inside_tree() else position)
	_after_perception_change(was_alerted)
	return health.take_damage(damage_type, base_amount)


## Clava una Quitapenas a l'enemic. El resultat (intacta o trencada) es desa
## fins que mor; llavors `_drop_thrown_quitapenas()` el converteix en botí.
func stick_quitapenas(result: Dictionary) -> void:
	if _dead or result.is_empty():
		return
	_thrown_quitapenas.append(result.duplicate(true))
	# Només l'arma intacta es veu clavada al cos; la trencada o esmicolada
	# només deixa el material pendent per quan l'enemic mori.
	if Quitapenas.is_intact(result):
		_build_stuck_quitapenas(_thrown_quitapenas.size() - 1)


## Cert si l'enemic porta alguna Quitapenas pendent de recuperar.
func has_stuck_quitapenas() -> bool:
	return not _thrown_quitapenas.is_empty()


## Model visible de l'arma clavada al pit; cada una es desplaça una mica perquè
## es vegin totes si el jugador n'hi llança més d'una.
func _build_stuck_quitapenas(index: int) -> void:
	var model := Quitapenas.build_model()
	var column := index % 3
	var row := int(index / 3)
	model.position = Vector3(
		-0.18 + float(column) * 0.18,
		1.05 + float(row) * 0.22,
		-0.36
	)
	model.rotation = Vector3(deg_to_rad(-72.0), 0.0, deg_to_rad(-18.0))
	model.scale = Vector3.ONE * Quitapenas.STUCK_MODEL_SCALE
	add_child(model)
	_stuck_quitapenas_nodes.append(model)


## Converteix les Quitapenas clavades en pickups al costat del cadàver. Les
## intactes es poden tornar a agafar; les trencades només deixen una part del
## material de crafteig, i les esmicolades no deixen res.
func _drop_thrown_quitapenas() -> void:
	if _thrown_quitapenas.is_empty():
		return
	var outcomes := _thrown_quitapenas.duplicate(true)
	_thrown_quitapenas.clear()
	for node in _stuck_quitapenas_nodes:
		if is_instance_valid(node):
			node.queue_free()
	_stuck_quitapenas_nodes.clear()
	if not is_inside_tree():
		return
	var parent := get_parent()
	if parent == null:
		parent = get_tree().current_scene
	if parent == null:
		return
	var index := 0
	var tree := get_tree()
	for result in outcomes:
		var entries := Quitapenas.drop_entries(result)
		if entries.is_empty():
			continue
		if Quitapenas.is_intact(result):
			for entry in entries:
				ItemPickup.spawn_drop(
					parent, global_position,
					StringName(entry.get("id", &"")),
					int(entry.get("count", 1)),
					index
				)
				index += 1
		else:
			# El material d'una arma trencada no apareix de cop: espera que
			# acabi l'animació de fragments (que ja s'ha vist a l'impacte).
			QuitapenasBreakScript.schedule_loot(
				parent, global_position, result, tree,
				Quitapenas.BREAK_ANIM_TIME, index
			)
			index += entries.size()


## Fracció de salut restant [0..1].
func health_ratio() -> float:
	if health == null or health.max_hp() <= 0.0:
		return 0.0
	return clampf(health.current_hp() / health.max_hp(), 0.0, 1.0)


## Cert si l'enemic ha mort.
func is_dead() -> bool:
	return _dead


# --- Intimidació (Autoritat) --------------------------------------------------

## Cert si aquest enemic es pot deixar intimidar. Els robots no.
func can_be_intimidated() -> bool:
	return not is_robot


## Cert mentre l'enemic està intimidat i fa menys mal fins al final del combat.
func is_intimidated() -> bool:
	return _intimidation.intimidated


## Multiplicador de mal que aplica ara mateix l'enemic (1.0 si no està intimidat).
func intimidation_damage_multiplier() -> float:
	return _intimidation.damage_multiplier(_player_authority())


## Autoritat efectiva del jugador per a aquesta mecànica (sense bonus de diàleg).
func _player_authority() -> int:
	var gs := _game_state()
	if gs == null or not gs.has_method("get_attribute"):
		return 0
	return int(gs.call("get_attribute", Attribute.AUTORITAT))


## Tira la probabilitat d'intimidar l'enemic. La crida el mateix enemic just
## després de fer mal al jugador, amb el cooldown d'1 s ja aplicat. `roll`
## permet fixar la tirada a les proves. Retorna cert si s'ha intimidat ara.
func try_intimidate(roll := -1.0) -> bool:
	if not _intimidation.try_intimidate(
			_player_authority(), can_be_intimidated(), roll):
		return false
	_on_intimidation_changed()
	return true


## Torna l'enemic a l'estat normal d'agressivitat.
func reset_intimidation() -> void:
	if not _intimidation.intimidated and _intimidation.cooldown_left() <= 0.0:
		return
	_intimidation.reset()
	_on_intimidation_changed()


## Actualitza el cooldown i tanca la intimidació quan el combat s'ha acabat.
func _advance_intimidation(delta: float, engaged: bool) -> void:
	var was := _intimidation.intimidated
	_intimidation.advance(delta, engaged)
	if was != _intimidation.intimidated:
		_on_intimidation_changed()


## Aplica el feedback visual discret de l'estat intimidat.
func _on_intimidation_changed() -> void:
	if _intimidation_marker != null:
		_intimidation_marker.set_active(_intimidation.intimidated)
	_apply_flash()


## Radi de percepció efectiu. Si el jugador porta la llanterna encesa, la llum
## el delata i l'enemic el detecta des de més lluny; si va ajupit, en canvi, el
## detecta des de més a prop.
func effective_aggro_range() -> float:
	var range := aggro_range
	var gs := _game_state()
	if _player_is_crouching():
		range *= CROUCH_AGGRO_MULT * Perception.crouch_sight_factor(gs)
	if gs != null and bool(gs.get("flashlight_on")):
		range *= FLASHLIGHT_AGGRO_MULT
	return range


## Cert si el jugador actual està ajupit. Consulta el mètode `is_crouching()`
## del controlador del jugador, sense acoblar l'enemic a la classe Player.
func _player_is_crouching() -> bool:
	if _player == null or not is_instance_valid(_player):
		if not is_inside_tree():
			return false
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player == null:
		return false
	return _player.has_method("is_crouching") and bool(_player.call("is_crouching"))


## Cert si el jugador té activada la trampa d'invisibilitat. Mentre dura, els
## enemics el perden de vista i no el persegueixen ni l'ataquen.
func _player_is_invisible() -> bool:
	var gs := _game_state()
	return gs != null and bool(gs.get("cheat_invisible"))


## Taula d'objectes que pot dur el cadàver. Les subclasses (per exemple
## `MutantDog`) poden canviar-la per donar botí propi d'animal.
func corpse_loot_table() -> Array:
	return ItemDB.loot_pool()


## Botí que surt sempre, a més del de la taula.
func corpse_sure_loot() -> Array:
	return []


## Construeix i configura el `CorpseLoot` d'aquest enemic. Els enemics amb
## `persistent_id` conserven el botí del cadàver entre escenes.
func _spawn_corpse_loot() -> void:
	if _corpse_loot != null and is_instance_valid(_corpse_loot):
		return
	if not is_inside_tree():
		return
	var entries := LootContainer.generate_entries(
		corpse_loot_table(), CORPSE_LOOT_MIN_ITEMS, CORPSE_LOOT_MAX_ITEMS,
		CORPSE_LOOT_COUNT_MIN, CORPSE_LOOT_COUNT_MAX, CORPSE_LOOT_EMPTY_CHANCE
	)
	entries.append_array(corpse_sure_loot())
	LootContainer._merge_entries(entries)
	if vaines_reward > 0:
		entries.append({"id": ItemDB.VAINES_ITEM_ID, "count": vaines_reward})
	var loot := CorpseLoot.new()
	var persist := persistent_id != &""
	var state_id := StringName("corpse_%s" % String(persistent_id)) if persist else &""
	var title := display_name if not display_name.is_empty() else "enemic"
	loot.configure(title, entries, state_id, persist)
	loot.top_level = true
	add_child(loot)
	loot.global_position = global_position + Vector3(0.0, 0.05, 0.0)
	_corpse_loot = loot
	if persist:
		loot.persist_now()


## Cadàver saquejable d'aquest enemic (null fins que no mor).
func corpse_loot() -> CorpseLoot:
	return _corpse_loot


## Converteix l'enemic en un cadàver quiet i sense col·lisió, i hi adjunta la
## zona de saqueig. S'usa en morir i en tornar a carregar una escena per
## reconstruir els gossos morts al lloc on van caure.
func become_corpse() -> void:
	if _corpse_built:
		return
	_corpse_built = true
	_dead = true
	reset_intimidation()
	collision_layer = 0
	collision_mask = 0
	set_physics_process(false)
	if _bar_root != null:
		_bar_root.visible = false
	# El cos cau de costat, com el final de `_death_effect`, però sense
	# desaparèixer ni reproduir cap tween. Les subclasses animades (per exemple
	# `MutantDog`) sobreescriuen `_apply_corpse_pose()`.
	_apply_corpse_pose()
	_spawn_corpse_loot()


## Posa el cos en la pose de cadàver. Per defecte el bolca de costat; els
## enemics amb model animat el sobreescriuen per reproduir la seua mort.
func _apply_corpse_pose() -> void:
	rotation.z = deg_to_rad(75.0)
	position.y += 0.08


func _physics_process(delta: float) -> void:
	if _dead:
		return
	# Amb un modal obert (diàleg, inventari, pantalla de càrrega) no es mouen
	# ni ataquen: evita rebre mal mentre el jugador no pot controlar res.
	var gs := _game_state()
	if gs != null and bool(gs.get("modal_open")):
		velocity = Vector3.ZERO
		return
	_attack_timer = maxf(0.0, _attack_timer - delta)
	if _hit_flash > 0.0:
		_hit_flash = maxf(0.0, _hit_flash - delta * 4.0)
		_apply_flash()
	_find_and_attack_player(delta)
	# El billboard es refresca DESPRÉS de girar l'enemic: així la barra mira
	# la càmera amb l'orientació final del mateix frame (si anés abans, quedaria
	# un frame al darrere del gir de l'enemic).
	_update_bar_billboard()


## La càmera pot girar a `_process` (ratolí) entre dos tics de física: refrescar
## també aquí evita que la barra quedi escorçada o de perfil en girar ràpid.
func _process(_delta: float) -> void:
	_update_bar_billboard()


func _find_and_attack_player(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")
		if _player == null:
			_advance_intimidation(delta, false)
			return
	# El perseguidor no ha de quedar bloquejat pel cos del jugador (el jugador
	# ja no col·lisiona amb la capa d'enemics): si aquest és a dalt d'una vorera
	# o plataforma, el gos ha de poder acabar de pujar-hi en lloc de quedar-se
	# encallat contra la seva càpsula abans d'entrar-hi.
	if _player is PhysicsBody3D and _excluded_player != _player:
		add_collision_exception_with(_player as PhysicsBody3D)
		_excluded_player = _player
	# Amb la trampa d'invisibilitat activa, l'enemic perd el rastre: s'atura i
	# no ataca fins que el jugador torna a ser visible.
	if _player_is_invisible():
		var was_alerted := _perception.is_alerted()
		_perception.reset()
		_after_perception_change(was_alerted)
		_step_support_timer = 0.0
		_advance_intimidation(delta, false)
		velocity.x = 0.0
		velocity.z = 0.0
		_nav.reset()
		return
	_step_support_timer = maxf(0.0, _step_support_timer - delta)
	var to_player: Vector3 = _player.global_position - global_position
	var dist := Vector2(to_player.x, to_player.z).length()
	var close_height := _height_in_reach(absf(to_player.y), dist, delta)
	var flat := Vector3(to_player.x, 0.0, to_player.z)
	var desired := flat.normalized() if flat.length_squared() > 0.0001 else Vector3.FORWARD
	# Sense haver-te trobat no hi ha persecució: vigila, busca o patrulla. Un cop
	# et veu ja no plega per distància, sinó perquè et perd de vista.
	if chase_speed > 0.0:
		if not _home_set:
			_home = global_position
			_home_set = true
		_update_perception(delta, dist)
		if not _perception.in_combat():
			_advance_intimidation(delta, false)
			_move_without_target(delta)
			return
	# La intimidació dura mentre el combat segueix viu. Per als perseguidors
	# compta el radi de detecció; per als sentinelles quiets, l'abast d'atac.
	var attack_dist := attack_range
	if chase_speed <= 0.0 and _player_is_crouching():
		attack_dist *= CROUCH_AGGRO_MULT
	var engaged := chase_speed > 0.0 or dist <= attack_dist
	_advance_intimidation(delta, engaged)
	if chase_speed > 0.0 and _fight_own_way(delta, desired, dist, close_height):
		return
	# Els enemics amb `chase_speed` persegueixen el jugador esquivant caixes,
	# parets i cantonades. Els sentinelles (velocitat 0) es queden quiets i
	# només ataquen quan el tenen a l'abast.
	var moving := false
	var facing := desired
	if chase_speed > 0.0:
		# Si el jugador és a una altra alçada (damunt d'una plataforma), no
		# n'hi ha prou amb la distància horitzontal: cal continuar movent-se
		# per pujar-hi en lloc d'aturar-se a mossegar el cantell de baix, i
		# mentre acaba de recolzar-se a dalt ha de seguir endavant.
		moving = dist > 0.01 and (dist > attack_range * 0.85 or not close_height \
			or _step_support_timer > 0.0)
		if moving:
			_sync_nav()
			# Si hi ha un esglaó baix en la línia cap al jugador (vorera,
			# plataforma...), hi pugem de dret abans que la navegació el prengui
			# per una paret i el gos s'hi quedi corrent de costat.
			var move_dir := desired
			if _try_step_up(desired):
				_step_support_timer = STEP_SUPPORT_TIME
				_nav.reset()
			else:
				move_dir = _nav.direction(desired, delta)
				if _try_step_up(move_dir):
					_step_support_timer = STEP_SUPPORT_TIME
					_nav.reset()
					move_dir = desired
			# Separació suau respecte dels altres perseguidors: així no
			# s'apilen al mateix punt ni s'ataquen tots des de la mateixa línia.
			var push := separation_from_others()
			if push.length_squared() > 0.0001:
				# L'empenta separa lateralment, però no ha de frenar la cursa
				# cap al jugador ni impedir pujar un graó quan un altre gos ja
				# és a dalt: es treu la component que recula respecte del rumb.
				var along := push.dot(move_dir)
				if along < 0.0:
					push -= move_dir * along
				move_dir = move_dir + push * SEPARATION_WEIGHT
				if move_dir.length_squared() > 0.0001:
					move_dir = move_dir.normalized()
			velocity.x = move_dir.x * chase_speed
			velocity.z = move_dir.z * chase_speed
			# Si ha de rodejar, mira cap on camina (els gossos no corren de
			# costat); si va de dret o ataca, mira el jugador.
			if absf(desired.angle_to(move_dir)) > deg_to_rad(45.0):
				facing = move_dir
		else:
			velocity.x = 0.0
			velocity.z = 0.0
			_nav.reset()
		velocity.y = 0.0
		var wanted := velocity
		var before := global_position
		move_and_slide()
		_settle_on_ground(delta)
		if moving:
			_nav.update_stuck(delta, before, wanted)
	# Mira cap al jugador (o cap on camina si està rodejant).
	if facing.length_squared() > 0.0001 and dist > 0.1:
		_face(facing, delta)
	# Ataca si és a l'abast i el temporitzador ho permet. Els sentinelles
	# estàtics redueixen el seu abast d'atac si el jugador va ajupit.
	# Cal línia lliure fins al jugador: una porta de vidre tancada, una paret
	# o un moble al mig aturen la mossegada/cop encara que la distància
	# horitzontal sigui dins l'abast.
	if dist <= attack_dist and close_height and _attack_timer <= 0.0 \
			and faces(desired, dist, ATTACK_FACING) and has_line_of_sight_to_player():
		_attack_timer = attack_cooldown
		_begin_attack()


## Ganxo per als enemics amb una manera pròpia de moure's en combat. Cert si ja
## s'han mogut aquest tic.
func _fight_own_way(_delta: float, _desired: Vector3, _dist: float, _level: bool) -> bool:
	return false


## Comença un atac. Qui l'anuncia amb una animació fa el mal més tard.
func _begin_attack() -> void:
	connect_attack()


## L'atac arriba al jugador.
func connect_attack() -> void:
	_deal_damage_to_player()


## Gira cap a `dir`. De cop; els animals ho fan a poc a poc.
func _face(dir: Vector3, _delta: float) -> void:
	look_at(global_position + dir, Vector3.UP)


func turn_towards(dir: Vector3, amount: float) -> void:
	rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), minf(1.0, amount))


## Cert si té `dir` al davant (o el blanc tan a sobre que tant hi fa).
func faces(dir: Vector3, dist: float, min_dot: float) -> bool:
	return dist < 0.5 or dir.dot(-global_basis.z) > min_dot


## Es mou un tic en línia recta, amb terra i encallament.
func slide(dir: Vector3, speed: float, delta: float) -> void:
	velocity = Vector3(dir.x * speed, 0.0, dir.z * speed)
	move_and_slide()
	_settle_on_ground(delta)


func navigation() -> ChaseNavigation:
	return _nav


func sync_navigation() -> void:
	_sync_nav()


## Cert si la diferència d'alçada amb el jugador deixa connectar el cop. Un
## esglaó que es pot pujar es puja primer; un de massa alt es resol saltant.
func _height_in_reach(rise: float, dist: float, delta: float) -> bool:
	if rise <= MELEE_HEIGHT_TOLERANCE:
		_step_blocked_time = 0.0
		return true
	_step_blocked_time = _step_blocked_time + delta if dist <= attack_range else 0.0
	return rise <= MELEE_REACH_HEIGHT \
		and (rise > STEP_UP_HEIGHT or _step_blocked_time >= STEP_GIVE_UP_TIME)


## Cert si el jugador és a la vista: dins del radi i, si cal línia de visió,
## al davant i sense res al mig. Amb el combat començat ja no compta cap on mira.
func _sees_player(dist: float) -> bool:
	var fighting := _perception.in_combat()
	var aggro := effective_aggro_range()
	var reach := maxf(aggro, Perception.COMBAT_SIGHT_RANGE) if fighting else aggro
	if aggro > 0.0 and dist > reach:
		return false
	if not aggro_needs_sight:
		return true
	return (fighting or Perception.notices(
		self, _player.global_position, _player_is_crouching())) \
		and has_line_of_sight_to_player()


func _hears_player(dist: float) -> bool:
	var noise := _player_noise_factor()
	return hearing_range > 0.0 and noise > 0.0 and dist <= hearing_range * noise


## Actualitza el que sap del jugador i avisa si canvia l'estat d'alerta.
func _update_perception(delta: float, dist: float) -> void:
	var was_alerted := _perception.is_alerted()
	_perception.update(delta, _sees_player(dist), _hears_player(dist), _player.global_position)
	_after_perception_change(was_alerted)


func _after_perception_change(was_alerted: bool) -> void:
	if was_alerted == _perception.is_alerted():
		return
	_nav.reset()
	if was_alerted:
		_patrol_wait = maxf(_patrol_wait, 0.5)
	_on_alert_changed(_perception.is_alerted())


## Un soroll fort (un tret) en un lloc: hi va a mirar.
func hear_noise(where: Vector3) -> void:
	if _dead or chase_speed <= 0.0:
		return
	var was_alerted := _perception.is_alerted()
	_perception.hear(where)
	_after_perception_change(was_alerted)


## Què fa mentre no et persegueix: mirar cap al soroll, anar a l'últim lloc
## conegut, patrullar o tornar al seu lloc.
func _move_without_target(delta: float) -> void:
	match _perception.state:
		Perception.State.SUSPICIOUS:
			_halt()
			_face_point(_perception.last_known)
		Perception.State.SEARCHING:
			if _perception.arrived:
				_halt()
				rotation.y = _search_yaw + _perception.look_offset()
			elif _walk_to(_perception.last_known, chase_speed * Perception.SEARCH_SPEED_FACTOR,
					Perception.SEARCH_ARRIVE_DISTANCE, delta):
				_search_yaw = rotation.y
				_perception.arrive()
		_:
			if not patrol_points.is_empty():
				_update_patrol(delta)
			elif global_position.distance_to(_home) > HOME_DISTANCE:
				_walk_to(_home, patrol_speed, HOME_DISTANCE, delta)
			else:
				_halt()


func _halt() -> void:
	velocity = Vector3.ZERO
	_nav.reset()


func _face_point(where: Vector3) -> void:
	var to := Vector3(where.x - global_position.x, 0.0, where.z - global_position.z)
	if to.length_squared() > 0.01:
		look_at(global_position + to, Vector3.UP)


## Soroll de les passes del jugador per a aquest enemic (vegeu `Perception`).
func _player_noise_factor() -> float:
	var gs := _game_state()
	return Perception.footstep_noise(_player, gs != null and gs.has_method("has_talent") \
		and bool(gs.call("has_talent", Talent.PAS_SILENCIOS)))


## Camina entre els punts de patrulla fent servir la navegació compartida i
## s'atura uns instants a cada punt (Idle). No s'activa mai perseguint.
func _update_patrol(delta: float) -> void:
	if patrol_points.is_empty():
		return
	velocity.y = 0.0
	if _patrol_wait >= 0.0:
		_patrol_wait = maxf(0.0, _patrol_wait - delta)
		velocity.x = 0.0
		velocity.z = 0.0
		if _patrol_wait <= 0.0:
			_patrol_index = (_patrol_index + 1) % patrol_points.size()
			_nav.reset()
		return
	if _walk_to(patrol_points[_patrol_index], patrol_speed, PATROL_ARRIVE_DISTANCE, delta):
		_patrol_wait = randf_range(patrol_wait_min, patrol_wait_max)


## Camina cap a un punt amb la navegació compartida. Cert si ja hi és.
func _walk_to(target: Vector3, speed: float, stop: float, delta: float) -> bool:
	velocity.y = 0.0
	var to_target := Vector3(target.x - global_position.x, 0.0,
		target.z - global_position.z)
	if to_target.length() <= stop:
		_halt()
		return true
	var desired := to_target.normalized()
	_sync_nav()
	_nav.target = null
	var move_dir := desired
	if _try_step_up(desired):
		_nav.reset()
	else:
		move_dir = _nav.direction(desired, delta)
		if _try_step_up(move_dir):
			_nav.reset()
			move_dir = desired
	var push := separation_from_others()
	if push.length_squared() > 0.0001:
		var along := push.dot(move_dir)
		if along < 0.0:
			push -= move_dir * along
		move_dir = move_dir + push * (SEPARATION_WEIGHT * 0.7)
		if move_dir.length_squared() > 0.0001:
			move_dir = move_dir.normalized()
	velocity.x = move_dir.x * speed
	velocity.z = move_dir.z * speed
	var facing := move_dir
	if absf(desired.angle_to(move_dir)) <= deg_to_rad(35.0):
		facing = desired
	var wanted := velocity
	var before := global_position
	move_and_slide()
	_settle_on_ground(delta)
	_nav.update_stuck(delta, before, wanted)
	if facing.length_squared() > 0.0001:
		_face(facing, delta)
	return false


## Ganxo perquè les subclasses (per exemple `MutantDog`) reaccionin al canvi
## d'alerta amb so, llum o animació.
func _on_alert_changed(_alerted: bool) -> void:
	pass


## Cert mentre sospita o busca: el gos ha sentit el jugador però encara no l'ha vist.
func is_alerted() -> bool:
	return _perception.is_alerted()


## Cert mentre et persegueix.
func is_in_combat() -> bool:
	return _perception.in_combat()


## Cert si encara no t'ha trobat: un atac el pot agafar per sorpresa. Els
## sentinelles que no es mouen no abaixen mai la guàrdia.
func is_unaware() -> bool:
	return not _dead and chase_speed > 0.0 and not _perception.in_combat()


## Cert mentre l'enemic està patrullant entre punts (sense alerta ni combat).
func is_patrolling() -> bool:
	return chase_speed > 0.0 and _perception.state == Perception.State.CALM \
		and not patrol_points.is_empty()


## Cert si hi ha un raig lliure (capa del món) entre el cap de l'enemic i el
## cos del jugador. Els mobles, les parets i les portes tanquen el contacte.
func has_line_of_sight_to_player() -> bool:
	if _player == null or not is_instance_valid(_player) or not is_inside_tree():
		return false
	var space := get_world_3d().direct_space_state
	if space == null:
		return true
	var eye_y := clampf(body_height * 0.75, 0.35, 1.8)
	var target_y := 0.55 if _player_is_crouching() else 1.0
	var from := global_position + Vector3(0.0, eye_y, 0.0)
	var target := _player.global_position + Vector3(0.0, target_y, 0.0)
	var query := PhysicsRayQueryParameters3D.create(from, target, 1)
	query.exclude = [get_rid()]
	query.collide_with_areas = false
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return true
	var collider = hit.get("collider")
	return collider is Node and (collider as Node).is_in_group("player")


## Empenta horitzontal que allunya aquest enemic dels altres perseguidors
## propers (fins a `SEPARATION_RADIUS`). Serveix perquè no s'apilin.
func separation_from_others() -> Vector3:
	var push := Vector3.ZERO
	if not is_inside_tree():
		return push
	for node in get_tree().get_nodes_in_group("enemies"):
		if node == self or not (node is Enemy):
			continue
		var other := node as Enemy
		if other._dead or not other.is_inside_tree():
			continue
		var away := global_position - other.global_position
		away.y = 0.0
		var d := away.length()
		if d >= SEPARATION_RADIUS:
			continue
		if d < 0.001:
			away = Vector3.RIGHT.rotated(Vector3.UP, float(get_instance_id() % 360))
			d = 0.001
		push += away / d * (1.0 - d / SEPARATION_RADIUS)
	return push


# --- Navegació: esglaons i obstacles ------------------------------------------

## Puja un esglaó baix (fins a `STEP_UP_HEIGHT`) si hi ha obstacle just davant
## i la superfície de dalt és prou plana i accessible. Retorna cert si ha pujat.
func _try_step_up(move_dir: Vector3) -> bool:
	if not is_inside_tree():
		return false
	var flat := Vector3(move_dir.x, 0.0, move_dir.z)
	if flat.length_squared() < 0.0001:
		return false
	flat = flat.normalized()
	var space := get_world_3d().direct_space_state
	if space == null:
		return false
	var exclude: Array[RID] = [get_rid()]
	if _player is CollisionObject3D and is_instance_valid(_player):
		exclude.append((_player as CollisionObject3D).get_rid())
	var probe := maxf(step_probe_distance, body_radius + 0.15)
	var base := global_position
	# El collider ja ha de ser a tocar de l'obstacle baix: si encara queda
	# tros per arribar-hi, la pujada es farà quan hi sigui i no abans.
	if not test_move(global_transform, flat * STEP_CONTACT_PROBE):
		return false
	# 1) Hi ha un obstacle baix just davant?
	var low_from := base + Vector3(0.0, 0.12, 0.0)
	var low_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(
		low_from, low_from + flat * probe, collision_mask, exclude))
	if low_hit.is_empty():
		return false
	# El punt on es comprova la superfície de dalt és just passada la cara que
	# ha tocat el bigoti, no a una distància fixa: així el gos de collider
	# allargat també puja quan arriba en diagonal i la cara li queda més a prop.
	var hit_pos: Vector3 = low_hit.get("position", base) as Vector3
	var step_xz := Vector3(hit_pos.x, base.y, hit_pos.z) + flat * STEP_LANDING_MARGIN
	var land_dist := Vector2(step_xz.x - base.x, step_xz.z - base.z).dot(
		Vector2(flat.x, flat.z))
	if land_dist <= 0.0 or land_dist > probe:
		return false
	# 2) A l'alçada d'un esglaó hi ha prou lloc lliure fins a la superfície?
	var high_from := base + Vector3(0.0, STEP_UP_HEIGHT + 0.08, 0.0)
	var high_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(
		high_from, high_from + flat * (land_dist + STEP_LANDING_MARGIN),
		collision_mask, exclude))
	if not high_hit.is_empty():
		return false
	# 3) La superfície de dalt del graó ha de ser plana i dins l'alçada permesa.
	var down_from := step_xz + Vector3(0.0, STEP_UP_HEIGHT + 0.15, 0.0)
	var down_to := step_xz + Vector3(0.0, -0.25, 0.0)
	var down_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(
		down_from, down_to, collision_mask, exclude))
	if down_hit.is_empty():
		return false
	var normal: Vector3 = down_hit.get("normal", Vector3.UP) as Vector3
	if normal.y < 0.6:
		return false
	var top_y := float(down_hit.position.y)
	var rise := top_y - base.y
	if rise <= 0.04 or rise > STEP_UP_HEIGHT:
		return false
	global_position.y = top_y
	return true


## Si el cos ha sortit d'un esglaó o plataforma, el baixa suaument fins al sòl
## perquè no quedi flotant (els enemics no tenen gravetat).
func _settle_on_ground(delta: float) -> void:
	if not is_inside_tree():
		return
	var space := get_world_3d().direct_space_state
	if space == null:
		return
	var exclude: Array[RID] = [get_rid()]
	if _player is CollisionObject3D and is_instance_valid(_player):
		exclude.append((_player as CollisionObject3D).get_rid())
	var from := global_position + Vector3(0.0, 0.35, 0.0)
	var to := global_position - Vector3(0.0, STEP_DOWN_SNAP, 0.0)
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(
		from, to, collision_mask, exclude))
	if hit.is_empty():
		return
	var normal: Vector3 = hit.get("normal", Vector3.UP) as Vector3
	if normal.y < 0.5:
		return
	var ground_y := float(hit.position.y)
	# Just després de pujar un graó, el centre del cos encara pot ser una mica
	# enrere del cantell: no el baixem fins que el raig toqui la superfície de
	# dalt (o caduqui la gràcia).
	if _step_support_timer > 0.0:
		if ground_y >= global_position.y - STEP_SUPPORT_GAP:
			_step_support_timer = 0.0
		else:
			return
	if ground_y > global_position.y + 0.02:
		# El centre ja és damunt de l'esglaó però el cos havia començat a baixar
		# abans d'acabar de passar el cantell: s'hi torna a recolzar.
		global_position.y = ground_y
	elif ground_y < global_position.y - 0.02:
		global_position.y = move_toward(global_position.y, ground_y,
			STEP_DOWN_SPEED * delta)


# --- Navegació: rodejar col·lisions -------------------------------------------

## Sincronitza el mòdul de navegació amb la silueta i l'objectiu actuals de
## l'enemic (les subclasses com `MutantDog` canvien alçada i radi a `_ready`).
func _sync_nav() -> void:
	_nav.sync(self, body_height, body_radius, collision_mask)
	# Els esglaons baixos (voreres, plataforma de les bombes...) no són parets
	# per als bigotis: el cos s'hi acosta i els puja amb `_try_step_up()`.
	_nav.step_up_height = STEP_UP_HEIGHT
	_nav.target = _player


func _deal_damage_to_player() -> void:
	var gs := _game_state()
	if gs == null:
		return
	var amount := attack_damage * intimidation_damage_multiplier()
	var applied: float = gs.take_damage(attack_type, amount, global_position)
	# Només un cop que fa mal de veritat pot intimidar l'atacant. El cop que
	# provoca la intimidació encara es rep sencer; els següents ja van reduïts.
	if applied > 0.0:
		try_intimidate()


func _on_damaged(applied: float, dtype: StringName) -> void:
	damaged.emit(applied, dtype)
	_refresh_bar()
	_play_hurt_sound()


## So de rebre mal; les subclasses amb veu pròpia (com `MutantDog`) el sobreescriuen.
func _play_hurt_sound() -> void:
	AudioDirector.play_enemy_hurt(global_position, not (self is MutantDog))


func _on_died() -> void:
	if _dead:
		return
	_dead = true
	var was_alerted := _perception.is_alerted()
	_perception.reset()
	_after_perception_change(was_alerted)
	reset_intimidation()
	AudioDirector.play_enemy_death(global_position, not (self is MutantDog))
	_persist_death()
	_drop_thrown_quitapenas()
	died.emit()
	# Recompenses: l'XP es dona a l'instant; les Vaines van al cadàver com a
	# objecte i només s'ingressen quan el jugador les recull.
	var gs := _game_state()
	if gs != null:
		gs.gain_xp(xp_reward)
	# Notifiquem el gestor de missions (objectius de tipus "enemy").
	var qm := _quest_manager()
	if qm != null:
		qm.notify_enemy_killed(enemy_id)
	# Tots els enemics queden com a cadàver saquejable al lloc de la mort
	# (els persistents també es reconstrueixen en tornar a carregar l'escena).
	collision_layer = 0
	collision_mask = 0
	call_deferred("become_corpse")


# --- Construcció visual -------------------------------------------------------

func _make_mat(color: Color, metallic := 0.0, rough := 0.8, emission := false) -> StandardMaterial3D:
	# Material PBR amb soroll, relleu i rugositat variable (res de colors plans).
	var m := MaterialFactoryScript.make_material(color, rough, metallic, 0.5, 2.0, 200)
	if emission:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 2.2
	return m


func _build_collision() -> void:
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.4
	cyl.height = 1.9
	shape.shape = cyl
	shape.position = Vector3(0, 0.95, 0)
	add_child(shape)


func _build_visuals() -> void:
	_body_mat = MaterialFactoryScript.make_material(BODY, 0.55, 0.25, 1.2, 2.0, 100)
	_eye_mat = _make_mat(EYE, 0.0, 0.3, true)

	# Cos principal (cilindre negre).
	_add_mesh(_cyl_mesh(0.4, 1.7), Vector3(0, 0.95, 0), _body_mat)
	# Base daurada.
	_add_mesh(_cyl_mesh(0.5, 0.18), Vector3(0, 0.09, 0), MaterialFactoryScript.make_gold(GOLD_DIM, 0.35))
	# Corona daurada a dalt.
	_add_mesh(_cyl_mesh(0.44, 0.14), Vector3(0, 1.82, 0), MaterialFactoryScript.make_gold(GOLD, 0.28))
	# Bandes daurades al cos.
	for y in [0.5, 1.1, 1.5]:
		_add_mesh(_cyl_mesh(0.41, 0.07), Vector3(0, y, 0), MaterialFactoryScript.make_gold(GOLD, 0.3))
	# Ull lluminós (cara frontal).
	var eye := _add_mesh(_sphere_mesh(0.16), Vector3(0, 1.35, -0.34), _eye_mat)


func _build_health_bar() -> void:
	_bar_root = Node3D.new()
	_bar_root.position = Vector3(0, BAR_OFFSET, 0)
	add_child(_bar_root)

	# Dues capes: fons fosc opac (PV perduts) i farciment daurat (PV actuals).
	# El farciment va lleugerament per davant per evitar z-fighting entre les
	# dues caixes, que abans podia fer aparèixer un tercer color estrany.
	_bar_back = _bar_box(Color(0.06, 0.06, 0.07, 1.0), BAR_WIDTH)
	_bar_root.add_child(_bar_back)
	_bar_fill = _bar_box(GOLD_BAR, BAR_WIDTH)
	_bar_fill.position.z = -0.012
	_bar_root.add_child(_bar_fill)
	_refresh_bar()


## Galó diminut sobre la barra de salut: l'únic senyal que l'enemic està
## intimidat. Comença amagat i només apareix quan cal.
func _build_intimidation_marker() -> void:
	_intimidation_marker = IntimidationMarker.new()
	var bar_y := _bar_root.position.y if _bar_root != null else BAR_OFFSET
	_intimidation_marker.position = Vector3(0, bar_y + INTIMIDATION_MARKER_OFFSET, 0)
	add_child(_intimidation_marker)


func _bar_box(color: Color, width: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(width, BAR_HEIGHT, 0.02)
	mi.mesh = box
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if color == GOLD_BAR:
		m.emission_enabled = true
		m.emission = GOLD_BAR
		m.emission_energy_multiplier = 1.8
	# Mai `TRANSPARENCY_ALPHA`: els colors són opacs i, amb alpha, Godot
	# ordena les dues capes per la distància del centre a la càmera. Quan el
	# farciment es desplaça cap a l'esquerra (vida baixa), el seu centre queda
	# més lluny que el del fons i el fons es dibuixa al damunt: la barra
	# desapareixia de cop en comptes de minvar. Opaques, el test de profunditat
	# (i el z=-0.012 del farciment) garanteix que el daurat sempre quedi davant.
	m.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
	# El billboard NO va al material: el `BILLBOARD_ENABLED` del material ignora
	# l'escala no uniforme del node i inverteix el desplaçament X, de manera que
	# el farciment es pintava a amplada total i lliscant cap a la dreta (no
	# reflectia el mal i l'enemic moria amb mitja barra daurada visible). La
	# barra ja mira la càmera manualment des de `_update_bar_billboard()`, que
	# sí que respecta el `scale` i el `position` del node tal qual.
	mi.material_override = m
	return mi


func _refresh_bar() -> void:
	if _bar_fill == null or health == null:
		return
	var ratio := health_ratio()
	# La barra s'encongeix des de la dreta: el farciment queda ancorat a la
	# vora que el jugador veu a l'esquerra. El `look_at` de `_update_bar_billboard`
	# apunta el -Z de l'arrel cap a la càmera, i en aquesta orientació el +X
	# local de la barra és justament la vora ESQUERRA en pantalla; per això el
	# desplaçament del farciment va cap a +X a mesura que baixa la vida.
	_bar_fill.scale = Vector3(maxf(ratio, 0.001), 1, 1)
	_bar_fill.position.x = BAR_WIDTH * (1.0 - ratio) * 0.5
	_bar_root.visible = ratio < 1.0 and not _dead


func _update_bar_billboard() -> void:
	# La barra mira la càmera (billboard manual perquè és un Node3D mare).
	if _bar_root == null or not _bar_root.visible:
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var to_cam := cam.global_position - _bar_root.global_position
	# Casos degenerats: càmera a sobre mateix de la barra (el `look_at` amb
	# l'up vector fallaria). Es conserva l'última orientació bona.
	if to_cam.length_squared() < 0.0001 or absf(to_cam.normalized().y) > 0.999:
		return
	_bar_root.look_at(cam.global_position, Vector3.UP)


func _apply_flash() -> void:
	if _body_mat == null:
		return
	var f := _hit_flash
	_body_mat.albedo_color = BODY.lerp(Color(1, 1, 1), f * 0.8)
	if _eye_mat != null:
		var afraid := _intimidation.intimidated
		var eye_color := _eye_intimidated_color if afraid else _eye_normal_color
		var base_energy := _eye_intimidated_energy if afraid else _eye_normal_energy
		_eye_mat.emission = eye_color
		_eye_mat.emission_energy_multiplier = clampf(
			(base_energy + f * (2.0 if afraid else 6.0)) * HdrEmissives.scale, 0.02, HdrEmissives.MAX_HDR_ENERGY)


## Desa la mort de l'enemic persistent a `GameState` (posició i orientació).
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


## Accés segur al GameState (null si l'enemic no és a l'arbre o en proves).
func _game_state() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("GameState")


func _quest_manager() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("QuestManager")

func _cyl_mesh(radius: float, height: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = radius
	c.bottom_radius = radius
	c.height = height
	c.radial_segments = 32
	return c


func _sphere_mesh(radius: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = radius
	s.height = radius * 2.0
	s.radial_segments = 24
	s.rings = 16
	return s


func _add_mesh(mesh: Mesh, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = mat
	add_child(mi)
	return mi

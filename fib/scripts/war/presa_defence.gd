class_name PresaDefence
extends PresaBattle
## Defensar la Presa amb la Confederació. La Horda baixa en cinc onades, cada cop més grans, pels dos passos del
## riu, i des de la tercera amb morters. Un lloc sense defensors cedeix, i llavors la Horda hi aboca gent: una
## colla de seguida i una altra cada tant, fins que algú el recupera. A l'última onada ve el cacic Brama: si cau
## ell, els altres se'n van. Si cau la sala de turbines, s'ha perdut la presa.

const WARNING_SECONDS := 16.0
const WAVE_PAUSE := 20.0
## Una onada nova surt encara que en quedin uns quants de l'anterior.
const STRAGGLERS := 4
## Els de la riba que són més a ponent d'aquí passen per la resclosa.
const WEST_X := -25.0
const REFILL_EVERY := 4.0
const BREACH_EVERY := 24.0
const MAX_BREACHES := 4
## Morters de la Horda: des de quina onada, cada quant i quants en cauen.
const MORTAR_WAVE := 2
const MORTAR_EVERY := Vector2(13.0, 21.0)
const SALVO := 3
const SCATTER := 6.0
const MEDIC_HEAL := 0.35
## Gent de la ciutat que baixa al riu després de cada onada aguantada: qui no és soldat també beu.
const CITY_RELIEF := 8
## Onada en què un tirador de la Horda puja a la torre de bidons.
const NORTH_SNIPER_WAVE := 3
const NORTH := &"nord"
## La sala és l'últim lloc: cedeix a poc a poc (uns 40 s si hi entren sense ningú) i avisa a cada tram que perd.
const HALL_DRAIN := 0.38
const HALL_ALARMS: Array[float] = [95.0, 65.0, 35.0]
const BRIEFING := "Darrere del mur nord hi tenen la pólvora, el metge i l'aigua. Qui hi passi, que els en deixi sense."
const REMAN_SECONDS := 18.0

var wave_index := 0
var champion: WarChampion
var _waves: Array[Dictionary] = []
var _quota := {}
var _countdown := WARNING_SECONDS
var _refill_left := 1.0
var _mortar_left := 8.0
var _breach := {}
var _gun_left := 0.0
var raids: PresaRaids
## Els que guardaven la riba nord abans de la sirena (`WarOccupation`). El posa `zaragoza_batalla_spawner.gd`.
var vanguard: Array[NPC] = []
var _hall_alarm := 0


func _begin() -> void:
	stage_hour = STAGE_HOUR_DEFENCE
	front.can_retake = true
	# Vénen a prendre la presa: no s'endinsen als carrers a caçar els relleus.
	foe_fence = PresaGround.CITY_EDGE_Z
	front.hall_factor = HALL_DRAIN
	wave_index = int(_flags.get(WAVE_FLAG, 0))
	_waves = PresaForces.waves(_flags)
	_quota = PresaForces.quotas(PresaForces.limit(PresaForces.MAX_FRIENDS) - 3, _flags)
	_man(works.gun, &"cde", PresaForces.POST_BRIDGE, true, &"pistola_plom")
	for post: StringName in works.towers:
		_man(works.towers[post], &"cde", post, true, &"mauser_m43")
	for post in PresaForces.POSTS:
		for i in int(_quota[post]) if not front.has_fallen(post) else 0:
			_post(post, [PresaGround.stand(post, i)], i)
	# Els primers ja són al seu lloc quan sona la sirena.
	while not friend_queue.is_empty():
		_enter(friend_queue.pop_front(), true)
	_sound(SIREN, "La sirena de la presa", PresaGround.centre(PresaForces.POST_HALL) + Vector3.UP * 8.0)
	_tell("LA HORDA BAIXA CAP AL RIU")
	raids = PresaRaids.new()
	add_child(raids)
	raids.done.connect(_on_raid_done)
	_brief()
	if commands.orbital_ready() and wave_index == 0:
		_tell("EL TECNAT US HA DEIXAT UN TRET. EL DESIGNADOR ÉS AL QUADRE DE LA SALA: CRIDA-LO TU.")


func _warn_hall() -> void:
	if _hall_alarm < HALL_ALARMS.size() and float(front.integrity[PresaForces.POST_HALL]) < HALL_ALARMS[_hall_alarm]:
		_hall_alarm += 1
		_tell("SÓN A LA SALA DE TURBINES I NO HI HA NINGÚ!", "damage")
		_sound(SIREN, "La sirena de la presa", PresaGround.centre(PresaForces.POST_HALL) + Vector3.UP * 8.0)


func _brief() -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if wave_index == 0 and _alive(officer) and hud != null and hud.has_method("show_subtitle"):
		hud.call("show_subtitle", officer.display_name, BRIEFING, 7.0)


func _on_raid_done(id: StringName) -> void:
	if id == PresaRaids.WATER:
		for row in foes:
			if _row_alive(row):
				_make_thirsty(row["npc"])


## Sense aigua, aguanten menys.
func _make_thirsty(npc: NPC) -> void:
	var left := npc.health.current_hp() * PresaForces.THIRSTY_HP
	npc.health.set_max_hp(npc.health.max_hp() * PresaForces.THIRSTY_HP)
	npc.health.set_current_hp(left)


func _enter(order: Dictionary, friendly: bool) -> NPC:
	var npc := super(order, friendly)
	if npc != null and not friendly and PresaRaids.is_done(PresaRaids.WATER):
		_make_thirsty(npc)
	return npc


func _finish(winner: String) -> void:
	if not _over and raids != null:
		for npc in raids.guards:
			if _alive(npc):
				_walk_off(npc)
	super(winner)


## Un aliat surt de la reserva cap a un lloc.
func _post(post: StringName, route: Array, index: int) -> void:
	if reserve.is_empty():
		return
	var who: Dictionary = reserve.pop_front()
	var hp := float(WarFighters.KINDS[who["kind"]]["vida"]) * (SUPPLIED_HP if bool(_flags.get("marxa_farmacioles", false)) else 1.0)
	friend_queue.append({"kind": who["kind"], "index": index, "post": post, "holds": true, "route": route,
		"yaw": 0.0, "extra": {"display_name": who["nom"], "max_hp": hp}})


func _tick(step: float) -> void:
	front.tick(step, _count_foes(), _count_friends())
	if is_over():
		return
	_warn_hall()
	_refill(step)
	_press_breaches(step)
	_tick_gun(step)
	_tick_mortars(step)
	if champion != null or (wave_index > 0 and foes_left() > (0 if wave_index >= _waves.size() else STRAGGLERS)):
		return
	if wave_index >= _waves.size():
		_finish(PresaForces.SIDE_CDE)
		return
	_countdown -= step
	if _countdown <= 0.0:
		_launch_wave(_waves[wave_index])
		wave_index += 1
		_countdown = WAVE_PAUSE


func _launch_wave(wave: Dictionary) -> void:
	_save(WAVE_FLAG, wave_index)
	if wave_index > 0:
		_medics()
		for i in CITY_RELIEF:
			reserve.append({"kind": &"cde", "nom": "Gent de la ciutat"})
		_tell("BAIXA GENT DE LA CIUTAT A AJUDAR-VOS")
	var last := wave_index == _waves.size() - 1
	# Els dos passos s'omplen alhora: la cua s'alterna.
	var columns: Array = []
	for wanted: StringName in wave:
		var target := front.next_target(wanted)
		columns.append([wave[wanted], target, PresaGround.march_through(wanted, target), PresaGround.camp_side(wanted)])
	if wave_index > 0 and not PresaRaids.is_done(PresaRaids.MEDIC):
		_tell("TORNEN FERITS DE LA HORDA: ALGÚ ELS CURA A L'ALTRA RIBA", "damage")
		for i in PresaForces.WOUNDED_BACK:
			(columns[i % columns.size()][0] as Array).append(&"horda")
	if wave_index + 1 >= NORTH_SNIPER_WAVE:
		_man_north_tower()
	for i in 40:
		for column: Array in columns:
			if i < (column[0] as Array).size():
				_send([column[0][i]], column[1], PresaGround.from_camp(column[3], i) + column[2])
	if wave_index == 0:
		_lead_with_vanguard()
	_tell("ONADA %d DE %d%s" % [wave_index + 1, _waves.size(), " · HI VAN TOTS" if last else ""], "damage")
	_sound(DRUM, "El tambor de la Horda", PresaGround.HORN)
	_sound(HORN, "La banya de la Horda", PresaGround.HORN)
	if last:
		_call_champion()


## Els que ja eren a la riba quan ha sonat la sirena van davant de la primera onada, i en són part.
func _lead_with_vanguard() -> void:
	for npc in vanguard:
		if not _alive(npc):
			continue
		if foe_queue.is_empty():
			_walk_off(npc)
			continue
		var post := PresaForces.POST_BRIDGE if npc.global_position.x > WEST_X else PresaForces.POST_GATES
		var order: Dictionary = foe_queue.pop_back()
		foes.append({"npc": npc, "post": post, "index": order["index"], "still": 0.0, "last": npc.global_position, "holds": false})
		npc.died.connect(_on_died.bind(false))
		npc._march.fence = foe_fence
		npc.march(PresaGround.from_bank(npc.global_position, post) + [PresaGround.spread(post, int(order["index"]))], ENGAGE)
	vanguard.clear()


func _man_north_tower() -> void:
	if not works.towers.has(NORTH):
		works.towers[NORTH] = WarSniper.perch(works, PresaGround.NORTH_TOWER, 0.0, PresaGround.NORTH_DECK)
	var tower := works.towers[NORTH] as WarSniper
	if not tower.is_manned():
		_man(tower, &"horda", PresaForces.POST_BRIDGE, false, &"mauser_m43")
		_tell("UN TIRADOR DE LA HORDA HA PUJAT A LA TORRE DE BIDONS", "damage")


func _call_champion() -> void:
	# Brama creua el pont darrere la seva muralla i hi mor, a quatre passes de l'aigua.
	var target := PresaForces.POST_BRIDGE
	var npc := _enter({"kind": &"matador", "index": 0, "post": target, "route": _from_camp(PresaForces.POST_BRIDGE, target)
		+ [PresaGround.centre(target)], "extra": {"display_name": "Cacic Brama", "attack_damage": 22.0, "troop": false}}, false)
	champion = WarChampion.lead(self, npc, &"brama")
	champion.called.connect(func(_phase: int) -> void:
		_send(_squad(PresaForces.BREACH_MORE), target, _from_camp(PresaForces.POST_BRIDGE, target)))
	champion.beaten.connect(_on_champion_beaten)


## Sense ell, cada colla torna a ser una colla i cap no vol ser l'última de morir.
## Última paraula, dos segons de silenci, i mor al pont: no hi ha tria, com no n'hi ha hagut mai.
func _on_champion_beaten(npc: NPC) -> void:
	_last_words("Cacic Brama", String(champion.sheet.get("last", "")))
	_silence_then(func() -> void:
		if is_instance_valid(npc) and not npc.is_dead():
			npc.take_damage(Attribute.VIOLENCIA, 9999.0)
		_tell("HA CAIGUT EL CACIC BRAMA. LA HORDA ES TRENCA")
		_sound(HORN, "La Horda toca retirada", PresaGround.HORN)
		_finish(PresaForces.SIDE_CDE))


# --- Llocs perduts --------------------------------------------------------------

func _on_post_fallen(post: StringName) -> void:
	_save(FALLEN_FLAG % post, true)
	if post == PresaForces.POST_HALL:
		_finish(PresaForces.SIDE_HORDA)
		return
	_tell("HA CAIGUT: %s. LA HORDA HI ABOCA GENT" % PresaGround.post_name(post).to_upper(), "damage")
	_sound(HORN, "Crits de victòria de la Horda", PresaGround.centre(post))
	for row in friends:
		if row["post"] == post and not (row["npc"] as NPC).station.is_valid():
			_redirect(row, PresaForces.POST_HALL, [])
	for row in foes:
		if row["post"] == post:
			_redirect(row, PresaForces.POST_HALL, PresaGround.between(post, PresaForces.POST_HALL))
	# El compte no torna a començar: recuperar i tornar a perdre un lloc no fa sortir gent de sota les pedres.
	if _breach.has(post):
		return
	_breach[post] = {"left": BREACH_EVERY, "sent": 1}
	_send(_squad(PresaForces.BREACH_FIRST), PresaForces.POST_HALL, _from_camp(post, PresaForces.POST_HALL))


## Mentre un lloc és seu i encara hi ha batalla, n'hi entren més.
func _press_breaches(step: float) -> void:
	if wave_index == 0:
		return
	for post: StringName in _breach:
		if not front.has_fallen(post):
			continue
		var row: Dictionary = _breach[post]
		row["left"] = float(row["left"]) - step
		if float(row["left"]) > 0.0 or int(row["sent"]) > MAX_BREACHES:
			continue
		row["left"] = BREACH_EVERY
		row["sent"] = int(row["sent"]) + 1
		_send(_squad(PresaForces.BREACH_MORE), PresaForces.POST_HALL, _from_camp(post, PresaForces.POST_HALL))
		_tell("ENTREN MÉS HOMES PER: %s" % PresaGround.post_name(post).to_upper(), "damage")


func _on_post_retaken(post: StringName) -> void:
	_save(FALLEN_FLAG % post, false)
	_tell("HEU RECUPERAT: %s" % PresaGround.post_name(post).to_upper())


## Tot el camí, des d'una tenda fins al lloc.
func _from_camp(post: StringName, target: StringName) -> Array:
	return PresaGround.from_camp(post, randi()) + PresaGround.march_through(post, target)


static func _squad(count: int) -> Array:
	var out: Array = []
	for i in count:
		out.append(&"matador" if i == 0 else &"horda")
	return out


# --- Reserva, metralladora i morters ---------------------------------------------

func _refill(step: float) -> void:
	_refill_left -= step
	if _refill_left > 0.0 or reserve.is_empty() or friends.size() + friend_queue.size() >= PresaForces.limit(PresaForces.MAX_FRIENDS):
		return
	_refill_left = REFILL_EVERY
	var thin: StringName = &""
	var missing := 0
	for post in PresaForces.POSTS:
		if front.has_fallen(post):
			continue
		var here := (friends + friend_queue).filter(func(row: Dictionary) -> bool: return row["post"] == post).size()
		if int(_quota[post]) - here > missing:
			missing = int(_quota[post]) - here
			thin = post
	if thin != &"":
		var index := _next_index(thin)
		_post(thin, PresaGround.from_city(thin) + [PresaGround.stand(thin, index)], index)


## Si el tirador cau, un altre l'agafa al cap d'una estona, mentre el pont sigui vostre.
func _tick_gun(step: float) -> void:
	if works.gun.is_manned() or front.has_fallen(PresaForces.POST_BRIDGE):
		_gun_left = REMAN_SECONDS
		return
	_gun_left -= step
	if _gun_left <= 0.0 and not reserve.is_empty() and not works.gun.is_contested():
		_gun_left = REMAN_SECONDS
		reserve.pop_front()
		_man(works.gun, &"cde", PresaForces.POST_BRIDGE, true, &"pistola_plom")


func _tick_mortars(step: float) -> void:
	if wave_index < MORTAR_WAVE or foes.is_empty() or PresaRaids.is_done(PresaRaids.POWDER):
		return
	_mortar_left -= step
	if _mortar_left > 0.0:
		return
	_mortar_left = randf_range(MORTAR_EVERY.x, MORTAR_EVERY.y)
	# Tiren al lloc on és el jugador si és en un lloc; si no, al pont.
	var aim := PresaForces.POST_BRIDGE
	for post in PresaForces.POSTS:
		if _player_gap(PresaGround.centre(post)) < float(PresaGround.POSTS[post]["radi"]):
			aim = post
	for i in SALVO:
		WarShell.drop(self, PresaGround.spread(aim, randi() % 10) + Vector3(randf_range(-1, 1), 0.0, randf_range(-1, 1)) * SCATTER * 0.3,
			2.4 + 0.7 * i)


func _medics() -> void:
	var doctor := String(_flags.get("govern_raso", "")) == "garcia"
	if not doctor and not bool(_flags.get("marxa_farmacioles", false)):
		return
	for row in friends:
		var npc := row["npc"] as NPC
		npc.health.set_current_hp(npc.health.current_hp() + npc.health.max_hp() * MEDIC_HEAL)
	GameState.health.set_current_hp(GameState.health.current_hp() + GameState.health.max_hp() * MEDIC_HEAL)
	_tell("LES LLITERES DEL DOCTOR GARCIA ARRIBEN A LA PRIMERA LÍNIA" if doctor
		else "LES FARMACIOLES ARRIBEN A LA PRIMERA LÍNIA")


func _on_flooded(_swept: int) -> void:
	_tell("LES COMPORTES S'HAN OBERT. LES TURBINES HAN PETAT.", "damage")


func _headline() -> String:
	if commands.gates_left >= 0.0:
		return "L'aigua baixa en %d s" % ceili(commands.gates_left)
	if foes_left() > 0:
		return "Onada %d de %d" % [wave_index, _waves.size()]
	return "Onada %d de %d en %d s" % [wave_index + 1, _waves.size(), ceili(maxf(0.0, _countdown))]

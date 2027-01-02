class_name PresaAssault
extends PresaBattle
## Prendre la Presa amb la Horda. Les colles surten de la riba nord en columnes i cada una va a un lloc; uns
## quants van amb el jugador. La Confederació té una metralladora al cap del pont, un franctirador a cada
## torre, morters i una guarnició a cada lloc, i contraataca quan en perd un. L'últim lloc el defensa la
## Capitana Gascón amb la seva guàrdia, i fins que no cau ella no cau la presa. Cal fer-ho abans que arribi
## la columna de l'Aljafería.

const RELIEF_SECONDS := 900.0
const RELIEF_WARNING := 150.0
const COLUMN_EVERY := 15.0
const COLUMN := 6
## Els que van amb el jugador i els que es queden a guardar cada lloc pres.
const ESCORT := 3
const HOLDERS := 2
## De cada tres columnes, una va a la passera mentre el pont aguanta.
const GATES_TURN := 3
## La ciutat cobreix les baixes dels llocs que encara té, de dos en dos.
const RELAY_EVERY := 7.0
const RELAY := 2
const REMAN_SECONDS := 35.0
const MAX_REMAN := 1
## Mentre la metralladora tira, la colla es queda darrere dels sacs; cada tant, uns quants ho proven.
const DASH_EVERY := 11.0
const DASH := 3
const PIN_LEASH := 4.0
## Per cada lloc pres, més colles s'atreveixen a creuar.
const EMBOLDENED := 11
const CAPTAIN_LEASH := 9.0
const MORTAR_EVERY := Vector2(12.0, 19.0)
const SALVO := 2
const SCATTER := 4.5
## Segons des que la Capitana crida «Obriu-ho tot!» fins que l'aigua baixa de debò.
const GATES_SECONDS := 22.0
## La Capitana surt de la sala, per la porta de la façana.
const HALL_DOOR: Array[Vector3] = [Vector3(-25.5, 5.1, 1.4)]
const CAPTAIN := {"display_name": "Capitana Gascón", "model_id": &"capitana_presa", "combat_weapon": &"cetme_c",
	"ranged_attack_range": 24.0, "attack_cooldown": 1.0, "attack_damage": 12.0, "ranged_hit_chance": 0.5,
	"persistent_id": &"presa_oficial", "death_flag": &"presa_oficial_mort", "troop": false}

## D'on surt la primera tongada.
var camp: HordaCamp
var champion: WarChampion
var captain: NPC
var _time_left := RELIEF_SECONDS
var _warned := false
var _column_left := 4.0
var _columns := 0
var _city := PresaForces.CITY_RESERVE
var _relay_left := RELAY_EVERY * 2.0
var _garrison := {}
var _gun_left := REMAN_SECONDS
var _remanned := 0
var _dash_left := DASH_EVERY
var _under_fire := false
var _mortar_left := 10.0
var _gates_left := -1.0
var _orbital_mirrored := false


func _begin() -> void:
	stage_hour = STAGE_HOUR_ASSAULT
	_time_left = float(_flags.get(TIME_FLAG, RELIEF_SECONDS))
	_garrison = PresaForces.garrison(_flags)
	var squads := _garrison
	for post in PresaForces.POSTS:
		if front.has_fallen(post):
			continue
		for i in (squads[post] as Array).size():
			_enter({"kind": squads[post][i], "index": i, "post": post, "holds": true, "route": [PresaGround.stand(post, i)],
				"yaw": PI if post == PresaForces.POST_HALL else 0.0}, false)
	for post: StringName in works.towers:
		if not front.has_fallen(post):
			_man(works.towers[post], &"cde", post, false, &"mauser_m43")
	_man(works.gun, &"horda" if front.has_fallen(PresaForces.POST_BRIDGE) else &"cde", PresaForces.POST_BRIDGE,
		front.has_fallen(PresaForces.POST_BRIDGE), &"pistola_plom")
	if front.has_fallen(PresaForces.POST_BRIDGE):
		works.gun.face(0.0)
	_muster()
	_sound(HORN, "La banya de la Horda", PresaGround.HORDA_MUSTER + Vector3.UP * 3.0)
	_tell("PREN ELS TRES LLOCS ABANS QUE ARRIBI LA COLUMNA DE L'ALJAFERÍA")
	_sound(SIREN, "La sirena de la presa", PresaGround.centre(PresaForces.POST_HALL) + Vector3.UP * 8.0)


## La primera tongada ja és formada a la vora del camí quan bufa la banya: són els de la colla del campament
## (`HordaCamp.company`); si en falten, surten de les tendes.
func _muster() -> void:
	var count := PresaForces.limit(PresaForces.MAX_FRIENDS) - 2
	for i in count:
		if reserve.is_empty():
			return
		var order := _order(reserve.pop_front(), i)
		var ready: NPC = camp.next_fighter() if camp != null else null
		if ready != null:
			ready.queue_free()
			var way: Array = order["route"]
			order["route"] = [ready.global_position] + PresaGround.MUSTER_ROAD + way.slice(PresaGround.CAMP_ROAD[&"pont"].size() + 1)
		if i < ESCORT:
			order["free"] = true
		_enter(order, true)


func _order(who: Dictionary, index: int) -> Dictionary:
	var post := _next_post(_columns)
	var hp := float(WarFighters.KINDS[who["kind"]]["vida"]) * (SUPPLIED_HP if bool(_flags.get("marxa_farmacioles", false)) else 1.0)
	return {"kind": who["kind"], "index": index, "post": post, "route": _from_camp(post, index) + [PresaGround.spread(post, index)], "yaw": PI,
		"extra": {"display_name": who["nom"], "max_hp": hp}}


## Lloc on va la columna `n`: el pont i la passera alhora, i la sala quan un dels dos és obert.
func _next_post(n: int) -> StringName:
	var bridge := front.has_fallen(PresaForces.POST_BRIDGE)
	var gates := front.has_fallen(PresaForces.POST_GATES)
	if not bridge:
		return PresaForces.POST_GATES if not gates and n % GATES_TURN == GATES_TURN - 1 else PresaForces.POST_BRIDGE
	if not gates and (n % 2 == 1 or front.has_fallen(PresaForces.POST_HALL)):
		return PresaForces.POST_GATES
	return PresaForces.POST_HALL


func _way_in(post: StringName) -> Array:
	if post == PresaForces.POST_HALL and front.has_fallen(PresaForces.POST_BRIDGE):
		return PresaGround.march_through(PresaForces.POST_BRIDGE, post)
	return PresaGround.MARCH_IN[post]


## Tot el camí, des d'una tenda.
func _from_camp(post: StringName, index: int) -> Array:
	var through := PresaForces.POST_BRIDGE if post == PresaForces.POST_HALL and front.has_fallen(PresaForces.POST_BRIDGE) else post
	return PresaGround.from_camp(through, index) + _way_in(post)


func _tick(step: float) -> void:
	_time_left -= step
	# Sense `set_flag`: és un rellotge, i no cal que les missions el tornin a mirar cada mig segon.
	DialogueManager.flags[TIME_FLAG] = _time_left
	if not _warned and _time_left < RELIEF_WARNING:
		_warned = true
		_tell("LA COLUMNA DE L'ALJAFERÍA JA SURT DE LA CIUTAT", "damage")
		_sound(SIREN, "Toc d'alarma de l'Aljafería", Vector3(20.0, 12.0, 60.0))
	_tick_gates(step)
	_send_column(step)
	_relay(step)
	_tick_gun(step)
	_press_bridge(step)
	_tick_mortars(step)
	for post in PresaForces.POSTS:
		if champion == null and not front.has_fallen(post) and not _is_held(post) and _count_friends().has(post):
			_capture(post)
	if champion == null and _remaining().size() == 1:
		_last_stand(_remaining()[0])
	if _time_left <= 0.0:
		_finish(PresaForces.SIDE_CDE)


func _remaining() -> Array:
	return PresaForces.POSTS.filter(func(post: StringName) -> bool: return not front.has_fallen(post))


func _is_held(post: StringName) -> bool:
	return foes.any(func(row: Dictionary) -> bool: return row["holds"] and row["post"] == post and _row_alive(row)) \
		or foe_queue.any(func(row: Dictionary) -> bool: return row.get("holds", false) and row["post"] == post)


func _send_column(step: float) -> void:
	_column_left -= step
	if _column_left > 0.0 or reserve.is_empty() or not friend_queue.is_empty():
		return
	var room := mini(COLUMN, PresaForces.limit(PresaForces.MAX_FRIENDS) - friends.size())
	if room < 2:
		return
	_column_left = COLUMN_EVERY
	_columns += 1
	_sound(DRUM, "El tambor de la Horda", PresaGround.HORDA_MUSTER + Vector3.UP * 3.0)
	for i in mini(room, reserve.size()):
		friend_queue.append(_order(reserve.pop_front(), _columns + i))


func _relay(step: float) -> void:
	_relay_left -= step
	if _relay_left > 0.0 or _city <= 0 or champion != null:
		return
	_relay_left = RELAY_EVERY
	for post in _remaining():
		var here := (foes + foe_queue).filter(func(row: Dictionary) -> bool: return row["post"] == post).size()
		if here > 0 and here < (_garrison[post] as Array).size() - 1:
			_city -= RELAY
			_send([&"cde", &"torn"], post, PresaGround.from_city(post), false, true)
			return


func _capture(post: StringName) -> void:
	front.force_fall(post)
	_save(FALLEN_FLAG % post, true)
	_tell("HEU PRES: %s" % PresaGround.post_name(post).to_upper(), "quest")
	_sound(HORN, "Crits de victòria de la Horda", PresaGround.centre(post))
	# Amb dos llocs presos, el cel és de l'altre bàndol: el Tecnat crema la teva rereguarda.
	if not _orbital_mirrored and orbital_ready() and _remaining().size() <= 1:
		_orbital_mirrored = true
		call_orbital(true)
	for i in EMBOLDENED:
		reserve.append({"kind": &"matador" if i % 5 == 0 else &"horda", "nom": "Colles que creuen el riu"})
	_clear_tower(post)
	if post == PresaForces.POST_BRIDGE:
		_turn_gun()
	var kept := 0
	for row in friends:
		if row["post"] != post or not (row["npc"] as NPC)._march.is_active():
			continue
		if kept < HOLDERS:
			kept += 1
			continue
		var next := _next_post(row["index"])
		_redirect(row, next, PresaGround.between(post, next))
	# La ciutat hi respon amb la gent que té a mà.
	var squad: Array = []
	for i in PresaForces.COUNTERATTACK:
		squad.append(&"torn" if i % 2 == 1 else &"cde")
	_send(squad, post, PresaGround.from_city(post))


## Perdut el lloc que cobria, el franctirador baixa i es replega a la sala.
func _clear_tower(post: StringName) -> void:
	var tower := works.towers.get(post) as WarSniper
	if tower == null or not tower.is_manned():
		return
	var npc := tower.gunner
	tower.leave()
	_put(npc, tower.foot())
	for row in foes:
		if row["npc"] == npc:
			_redirect(row, PresaForces.POST_HALL, PresaGround.between(post, PresaForces.POST_HALL))


## La metralladora canvia de mans i de banda.
func _turn_gun() -> void:
	works.gun.leave()
	works.gun.face(0.0)
	_man(works.gun, &"horda", PresaForces.POST_BRIDGE, true, &"pistola_casolana")
	_tell("LA METRALLADORA ÉS VOSTRA")


## De cara a la metralladora no hi passa ningú: els teus s'aturen als sacs fins que calla. Calla si mates el
## tirador o si, preses les comportes, els teus li arriben per l'esquena.
func _press_bridge(step: float) -> void:
	var firing := not front.has_fallen(PresaForces.POST_BRIDGE) and works.gun.is_manned()
	works.gun.stubborn = firing and not front.has_fallen(PresaForces.POST_GATES)
	if firing != _under_fire:
		_under_fire = firing
		if firing:
			_tell("LA METRALLADORA CLAVA ELS TEUS ALS SACS. BUSCA-LI L'ESQUENA", "damage")
		elif not front.has_fallen(PresaForces.POST_BRIDGE):
			_tell("LA METRALLADORA CALLA. TOTS ENDAVANT!", "quest")
			_sound(HORN, "La banya de la Horda", PresaGround.SACKS[1])
	_dash_left -= step
	var dash := 0
	if _dash_left <= 0.0:
		_dash_left = DASH_EVERY
		dash = DASH
	for row in friends:
		var npc := row["npc"] as NPC
		if row["post"] != PresaForces.POST_BRIDGE or npc.station.is_valid() or not npc._march.is_active():
			continue
		var pinned := bool(row.get("pinned", false))
		if firing and not pinned and not row.get("dashed", false) and npc.global_position.z < PresaGround.SACKS[0].z:
			_pin(row)
		elif pinned and (not firing or (dash > 0 and npc.has_marched())):
			row["pinned"] = false
			row["dashed"] = firing
			dash -= 1
			_redirect(row, PresaForces.POST_BRIDGE, [])


func _pin(row: Dictionary) -> void:
	row["pinned"] = true
	var spot := PresaGround.behind_sacks(int(row["index"]))
	var way: Array = PresaGround.MARCH_IN[PresaForces.POST_BRIDGE].filter(func(point: Vector3) -> bool: return point.z < spot.z - 1.0)
	(row["npc"] as NPC).march(way + [spot], ENGAGE, PIN_LEASH)


## Mentre el pont aguanti, algú de la guarnició torna a la metralladora.
func _tick_gun(step: float) -> void:
	if front.has_fallen(PresaForces.POST_BRIDGE) or works.gun.is_manned() or _remanned >= MAX_REMAN:
		_gun_left = REMAN_SECONDS
		return
	_gun_left -= step
	if _gun_left > 0.0:
		return
	for row in foes:
		var npc := row["npc"] as NPC
		if row["post"] == PresaForces.POST_BRIDGE and row["holds"] and not npc.station.is_valid() \
				and npc.global_position.distance_to(works.gun.seat()) < ENGAGE:
			_remanned += 1
			_gun_left = REMAN_SECONDS
			works.gun.man(npc)
			_tell("UN ALTRE AGAFA LA METRALLADORA", "damage")
			return


## Morters de la ciutat: busquen el jugador quan ja és damunt d'un dels passos.
func _tick_mortars(step: float) -> void:
	_mortar_left -= step
	if _mortar_left > 0.0 or champion != null:
		return
	_mortar_left = randf_range(MORTAR_EVERY.x, MORTAR_EVERY.y)
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null or player.global_position.z < -46.0 or player.global_position.y < PresaGround.DECK_Y:
		return
	for i in SALVO:
		var off := Vector3(randf_range(-1, 1), 0.0, randf_range(-1, 1)) * SCATTER
		# Sobre un pas estret, el que cau al riu no fa por a ningú.
		if absf(player.global_position.x) > 40.0 and player.global_position.z < 0.0:
			off.x *= 0.2
		WarShell.drop(self, player.global_position + off, 2.5 + 0.6 * i)


# --- La Capitana -----------------------------------------------------------------

func _last_stand(post: StringName) -> void:
	var route: Array = HALL_DOOR + ([] if post == PresaForces.POST_HALL else PresaGround.between(PresaForces.POST_HALL, post))
	captain = _enter({"kind": &"cde", "index": 0, "post": post, "holds": true, "route": route + [PresaGround.LAST_STAND[post]],
		"extra": CAPTAIN}, false)
	if captain == null or captain.is_dead():
		# Ja era morta d'abans: l'últim lloc cau com els altres.
		_finish(PresaForces.SIDE_HORDA)
		return
	captain.march(route.slice(1) + [PresaGround.LAST_STAND[post]], ENGAGE, CAPTAIN_LEASH)
	champion = WarChampion.lead(self, captain, &"gascon")
	# Es replega per fases: l'últim lloc, la sala i, al final, el quadre general.
	champion.stages = [PresaGround.LAST_STAND[post],
		PresaGround.centre(post).lerp(PresaGround.centre(PresaForces.POST_HALL), 0.6),
		PresaGround.stand(PresaForces.POST_HALL, 0)]
	champion.called.connect(func(phase: int) -> void:
		_guard(post, route)
		if phase >= 2:
			_arm_gates())
	champion.beaten.connect(_on_captain_beaten)
	_guard(post, route)
	for row in friends:
		if (row["npc"] as NPC)._march.is_active() and not (row["npc"] as NPC).station.is_valid() and row["post"] != post \
				and randf() < 0.7:
			_redirect(row, post, PresaGround.between(row["post"], post))
	_tell("LA CAPITANA GASCÓN DEFENSA L'ÚLTIM LLOC: %s" % PresaGround.post_name(post).to_upper(), "damage")


func _guard(post: StringName, route: Array) -> void:
	var squad: Array = []
	for i in PresaForces.CAPTAIN_GUARD:
		squad.append(&"cde")
	_send(squad, post, route, false, true)


## «Obriu-ho tot!» de debò: compte enrere i, si ningú no l'atura, baixa l'aigua.
func _arm_gates() -> void:
	if _gates_left >= 0.0 or bool(_flags.get("presa_comporta_oberta", false)):
		return
	_gates_left = GATES_SECONDS
	_sound(SIREN, "Les comportes s'obren", PresaGround.centre(PresaForces.POST_GATES) + Vector3.UP * 6.0)
	_tell("LA CAPITANA OBRIRÀ LES COMPORTES. ATURA-LA!", "damage")


func _tick_gates(step: float) -> void:
	if _gates_left < 0.0:
		return
	_gates_left -= step
	if _gates_left > 0.0:
		return
	_gates_left = -1.0
	_save("presa_comporta_oberta", true)
	var swept := _flood(true, true)
	_spray_gates()
	_sound(SIREN, "Les comportes s'obren", PresaGround.centre(PresaForces.POST_GATES) + Vector3.UP * 6.0)
	_tell("L'AIGUA HA BAIXAT PER LA PRESA. %d DELS TEUS NO HAN POGUT SORTIR-NE." % swept, "damage")
	for row in friends:
		var npc := row["npc"] as NPC
		if _alive(npc) and npc._march.is_active():
			_redirect(row, PresaForces.POST_HALL, [])


## Vençuda, no morta: la guàrdia deixa les armes i el que se'n fa és cosa del jugador.
## Dos segons de silenci abans que ningú no parli.
func _on_captain_beaten(npc: NPC) -> void:
	_gates_left = -1.0
	_last_words("Capitana Gascón", String(champion.sheet.get("last", "")))
	_silence_then(func() -> void: _captain_settled(npc))


func _captain_settled(npc: NPC) -> void:
	for post in _remaining():
		front.force_fall(post)
		_save(FALLEN_FLAG % post, true)
	_save("gascon_vencuda", true)
	foes = foes.filter(func(row: Dictionary) -> bool: return row["npc"] != npc)
	npc._march.cancel()
	npc.relentless = false
	npc.stand_down()
	npc.animator().set_stance(&"cower")
	npc.dialogue_id = &"gascon_vencuda"
	_finish(PresaForces.SIDE_HORDA)


func _foes_waiting() -> int:
	return _city if champion == null else 0


func _held_posts() -> Array:
	return PresaForces.POSTS.filter(_is_held)


func _headline() -> String:
	if _gates_left >= 0.0:
		return "Les comportes s'obren en %d s" % ceili(maxf(0.0, _gates_left))
	return "La columna de l'Aljafería arriba en %d:%02d" % [int(_time_left) / 60, int(_time_left) % 60]

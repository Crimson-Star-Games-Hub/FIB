extends Node
## Director del brot del virus.
##
## Quan el jugador torna a la planta baixa després de parlar amb el President,
## orquestra la seqüència final del col·lapse:
##   1. El Convidat Nerviós mor convulsionant (el cadàver queda a terra, sense
##      travessar el sòl ni quedar surant).
##   2. La planta baixa esclata en el caos: uns quants convidats s'arrapleguen
##      al voltant del cos (cada un al seu lloc, sense formar files), la resta
##      corre sense rumb amunt i avall, i un convidat intenta fugir cap a la
##      porta principal. Un guàrdia el intercepta i li diu que sortir és massa
##      perillós.
##   3. Els NPC moren en ordre i amb intervals aleatoris (de vegades dos alhora)
##      allà on són: corrent, a la porta o envoltant el cadàver.
##   4. El jugador va perdent salut fins a morir, amb la visió cada cop més
##      borrosa i doble.

# --- Comentaris ambientals (parlant → text), mostrats com a subtítols. --------
const SUBTITLES: Array = [
	["Directora Cendra", "Què li passa a aquell convidat? S'està... convulsionant!"],
	["Cambrer", "Déu meu... ha caigut a terra! No respira!"],
	["Guàrdia de Seguretat", "S'ha posat a tremolar! Que algú faci alguna cosa!"],
	["Viatgera", "Està mort? Què li passa a la pell?!"],
	["Cuinera", "És el virus! És real! Mireu-li la pell!"],
	["Mercadera", "No... no pot ser. Havíem de tenir més temps!"],
	["Directora Cendra", "Aquest cos... aquesta casa s'enfonsa!"],
	["Taverner", "Tanqueu les portes! Que no entri ningú més!"],
	["Guàrdia de Seguretat", "No us hi acosteu més! Aparteu-vos!"],
	["Mercadera", "Aparteu-vos! No em toqueu!"],
	["Directora Cendra", "Que algú faci alguna cosa! Que algú...!"],
	["Taverner", "És massa tard... és massa tard per a tots nosaltres."],
]

# Pensament del jugador quan comença a emmalaltir (sense parlant).
const PLAYER_SICK_TEXT := "Igual que els altres... tens calor, et tremolen les mans... i una gana que et consumeix per dins."

# Ritme de la malaltia del jugador.
const PLAYER_DAMAGE := 10.0
const PLAYER_DAMAGE_TICK := 1.0
const PLAYER_SICK_DELAY := 1.5

# --- Caos de la planta baixa --------------------------------------------------
const FLOOR_Y_LIMIT := 6.5
const GATHER_SPEED_MIN := 4.6
const GATHER_SPEED_MAX := 7.8
const RING_COUNT := 3
const RING_MIN_RADIUS := 1.35
const RING_MAX_RADIUS := 2.6
const RING_ARRIVE_TIMEOUT := 12.0
const RING_HOLD := 1.5
# Zona per on corren els que fugen sense rumb (passadís est del vestíbul, on
# cau el cos del Convidat Nerviós). Retalla la zona per no entrar a les parets.
const WANDER_BOUNDS := Rect2(Vector2(6.8, -1.5), Vector2(6.0, 21.0))

# Morts: comencen de seguida i van caient sense ordre ni compassos fixos.
const FIRST_DEATH_DELAY := 4.5
const DEATH_INTERVAL_MIN := 0.55
const DEATH_INTERVAL_MAX := 2.2
const DOUBLE_DEATH_CHANCE := 0.22

# Escena de la porta: un convidat vol sortir i el guàrdia el fa tornar.
const DOOR_POINT := Vector3(0.0, 0.0, 20.2)
const DOOR_GUARD_POINT := Vector3(0.0, 0.0, 21.7)
const DOOR_START_TIMEOUT := 9.0
const DOOR_SCENE_LIMIT := 22.0

# Punt de pas segur dins del vestíbul, al sud del monument.
const VESTIBULE_STAGE := Vector3(8.0, 0.0, 16.5)

# --- Línia temporal: [temps, acció, argument]. --------------------------------
#   "subtitle"  → índex de SUBTITLES
#   "mutant_die" → el Convidat Nerviós mor convulsionant i comença el caos
const TIMELINE: Array = [
	[0.0, "subtitle", 0],
	[1.8, "mutant_die"],
	[3.6, "subtitle", 1],
	[6.0, "subtitle", 2],
	[8.8, "subtitle", 3],
	[11.6, "subtitle", 4],
	[14.4, "subtitle", 5],
	[17.2, "subtitle", 6],
	[20.0, "subtitle", 7],
	[22.8, "subtitle", 8],
	[25.6, "subtitle", 9],
	[28.4, "subtitle", 10],
	[31.2, "subtitle", 11],
]

var _active := false
var _time := 0.0
var _event_i := 0
var _sick := false
var _damage_tick_t := 0.0
var _player_dead := false

# Caos i morts en cadena.
var _gather_phase := false
var _gather_started := 0.0
var _corpse_pos := Vector3.ZERO
var _death_queue: Array = []
var _death_phase := false
var _death_timer := 0.0
var _sick_delay := -1.0

# Roda que envolta el cadàver: entra a la cua de morts quan s'ha format (perquè
# l'espectador arribi a veure-la) i no abans.
var _ring_waiting: Array = []
var _ring_group: Array = []
var _ring_hold := -1.0

# Escena de la porta.
var _fugitive: NPC = null
var _door_guard: NPC = null
var _door_stage := 0
var _door_started := 0.0
var _door_timer := 0.0
var _door_lines: Array = []
var _door_line_i := 0
var _door_line_t := 0.0


func _ready() -> void:
	add_to_group("outbreak_director")


## Comença la seqüència (idempotent).
func start() -> void:
	if _active:
		return
	_active = true
	_time = 0.0
	_event_i = 0
	_sick = false
	_player_dead = false
	_damage_tick_t = 0.0
	_gather_phase = false
	_gather_started = 0.0
	_death_queue.clear()
	_death_phase = false
	_death_timer = 0.0
	_sick_delay = -1.0
	_ring_waiting.clear()
	_ring_group.clear()
	_ring_hold = -1.0
	_fugitive = null
	_door_guard = null
	_door_stage = 0
	_door_started = 0.0
	_door_timer = 0.0
	_door_lines.clear()
	_door_line_i = 0
	_door_line_t = 0.0
	_set_death_vision(0.0)


func _process(delta: float) -> void:
	if not _active:
		return
	_time += delta

	# Esdeveniments de la línia temporal.
	while _event_i < TIMELINE.size() and float(TIMELINE[_event_i][0]) <= _time:
		_run_event(TIMELINE[_event_i])
		_event_i += 1

	_update_gathering()
	_update_ring(delta)
	_update_door(delta)
	_update_deaths(delta)
	_update_sickness(delta)


func _run_event(ev: Array) -> void:
	match String(ev[1]):
		"subtitle":
			# Mentre el guàrdia i el convidat discuteixen a la porta, no hi
			# posem els comentaris de fons a sobre.
			if _door_stage == 1 or _door_stage == 2:
				return
			_show_subtitle(int(ev[2]))
		"mutant_die":
			var m := _find_npc("mutant")
			if m != null:
				var corpse: Vector3 = m.global_position
				m.die(true)
				_start_gathering(corpse)


## Reparteix els NPC vius de la planta baixa entre els papers del caos.
func _start_gathering(corpse: Vector3) -> void:
	_corpse_pos = Vector3(corpse.x, 0.0, corpse.z)
	_gather_started = _time
	_gather_phase = true
	_death_queue.clear()
	_ring_waiting.clear()
	_ring_group.clear()
	_ring_hold = -1.0
	_fugitive = null
	_door_guard = null
	_door_stage = 0
	_door_started = _time
	_door_timer = 0.0
	_door_lines.clear()
	_door_line_i = 0

	var tree := get_tree()
	if tree == null:
		return
	var alive: Array = []
	for n in tree.get_nodes_in_group("npcs"):
		var npc := n as NPC
		if npc == null or npc.is_dead() or npc.dialogue_id == &"mutant":
			continue
		# Només la planta baixa (els convidats del pis superior no baixen).
		if npc.global_position.y >= FLOOR_Y_LIMIT:
			continue
		alive.append(npc)
	if alive.is_empty():
		return

	# Un guàrdia viu es planta a la porta si algú intenta fugir.
	_door_guard = _pick_guard(alive)
	# Un convidat/servei viu fuig cap a la porta i el guàrdia el fa tornar.
	_fugitive = _pick_fugitive(alive, _door_guard)

	# La resta es reparteix sense ordre: uns quants envolten el cos, la resta
	# corren sense rumb per la zona. Ningú no ocupa un lloc fix ni fa fila.
	var others: Array = []
	for n in alive:
		var npc := n as NPC
		if npc == _fugitive or npc == _door_guard:
			continue
		others.append(npc)
	others.sort_custom(func(a, b): return (a as NPC).global_position.distance_to(_corpse_pos) < (b as NPC).global_position.distance_to(_corpse_pos))

	var ring_count: int = mini(RING_COUNT, others.size())
	var ring: Array = others.slice(0, ring_count)
	var wanderers: Array = others.slice(ring_count)

	var ring_slots: Array = []
	for i in range(ring.size()):
		var npc := ring[i] as NPC
		var slot := _ring_slot(ring_slots)
		ring_slots.append(slot)
		npc.gather_at(_corpse_pos, _route_to_vestibule(npc), randf_range(GATHER_SPEED_MAX * 0.8, GATHER_SPEED_MAX), 0.35, slot, _corpse_pos)
		_ring_group.append(npc)
		_ring_waiting.append({"npc": npc, "slot": slot, "t": 0.0})

	for w in wanderers:
		var npc := w as NPC
		npc.panic_wander(_corpse_pos, randf_range(3.0, 5.5), randf_range(GATHER_SPEED_MIN, GATHER_SPEED_MAX), _route_to_vestibule(npc), WANDER_BOUNDS)

	if _fugitive != null:
		_fugitive.gather_at(DOOR_POINT, _route_to_vestibule(_fugitive), GATHER_SPEED_MAX, 0.5, null, DOOR_POINT)
	# El guàrdia no arrenca fins que el convidat és a la porta (vegeu _begin_door_scene).

	# Ordre de mort aleatori. Els dos actors de la porta i la roda del cadàver
	# entren a la cua més tard: així s'arriba a veure el grup envoltant el cos.
	for n in alive:
		var npc := n as NPC
		if npc == _fugitive or npc == _door_guard or _ring_group.has(npc):
			continue
		_death_queue.append(npc)
	_death_queue.shuffle()


## Tria el guàrdia que farà de barrera a la porta (si n'hi ha cap de viu).
func _pick_guard(alive: Array) -> NPC:
	var fallback: NPC = null
	for n in alive:
		var npc := n as NPC
		var id := String(npc.dialogue_id)
		if id == "guarda":
			return npc
		if id == "guarda_vip":
			fallback = npc
	if fallback != null:
		return fallback
	for n in alive:
		var npc := n as NPC
		if String(npc.dialogue_id).begins_with("guarda"):
			return npc
	return null


## Tria el convidat que intenta sortir: el cambrer si és viu, si no el que
## sigui més a prop de la porta.
func _pick_fugitive(alive: Array, guard: NPC) -> NPC:
	for n in alive:
		var npc := n as NPC
		if npc == guard:
			continue
		if String(npc.dialogue_id) == "cambrer":
			return npc
	var best: NPC = null
	var best_dist := INF
	for n in alive:
		var npc := n as NPC
		if npc == guard:
			continue
		var id := String(npc.dialogue_id)
		if id.begins_with("guarda") or id == "vip_magnat":
			continue
		var d: float = Vector2(npc.global_position.x - DOOR_POINT.x, npc.global_position.z - DOOR_POINT.z).length()
		if d < best_dist:
			best_dist = d
			best = npc
	return best


## Calcula un racó lliure al voltant del cadàver, sense encavalcar-se amb els
## altres ni ficar-se dins la plataforma del monument. Els candidats es reparteixen
## en una corona de vuit direccions i tres radis; així la roda no depèn de vint
## tirades aleatòries i no queden mai dos NPCs a tocar.
func _ring_slot(used: Array) -> Vector3:
	var step := TAU / 8.0
	var start := float(used.size()) * step
	for attempt in range(8):
		var ang := start + float(attempt) * step
		var radius_step := (RING_MAX_RADIUS - RING_MIN_RADIUS) / 2.0
		var rad := RING_MIN_RADIUS + float((used.size() + attempt) % 3) * radius_step
		var p: Vector3 = _corpse_pos + Vector3(cos(ang) * rad, 0.0, sin(ang) * rad)
		if _inside_monument(p) or _near_column(p):
			continue
		var ok := true
		for q in used:
			var qv: Vector3 = q
			if Vector2(qv.x - p.x, qv.z - p.z).length() < 1.0:
				ok = false
				break
		if ok:
			return p
	# Xarxa de seguretat: a un costat del cos, sense encavalcar-s'hi.
	var side := 1.0 if _corpse_pos.x >= 0.0 else -1.0
	return _corpse_pos + Vector3(side * randf_range(1.2, 2.0), 0.0, randf_range(-1.6, 1.6))


func _inside_monument(p: Vector3) -> bool:
	# Plataforma central (12x12 centrada a (0,9)) amb marge per a la càpsula.
	return p.x > -6.8 and p.x < 6.8 and p.z > 2.2 and p.z < 15.8


func _near_column(p: Vector3) -> bool:
	for cz in [-3.0, 9.0, 21.0]:
		for cx in [-11.0, 11.0]:
			if Vector2(p.x - cx, p.z - cz).length() < 1.7:
				return true
	for cx in [-6.0, 6.0]:
		if Vector2(p.x - cx, p.z - 21.0).length() < 1.7:
			return true
	return false


## Espera que la roda al voltant del cadàver s'hagi format (o s'esgoti el
## temps) i només llavors la deixa entrar a la cua de morts. Així el grup que
## envolta el cos es veu abans que caiguin.
func _update_ring(delta: float) -> void:
	for i in range(_ring_waiting.size() - 1, -1, -1):
		var entry: Dictionary = _ring_waiting[i]
		var npc := entry.get("npc") as NPC
		entry["t"] = float(entry.get("t", 0.0)) + delta
		if npc == null or not is_instance_valid(npc) or npc.is_dead():
			_ring_waiting.remove_at(i)
			continue
		var slot: Vector3 = entry.get("slot", _corpse_pos)
		var to := npc.global_position - slot
		if Vector2(to.x, to.z).length() <= 0.9 or float(entry["t"]) >= RING_ARRIVE_TIMEOUT:
			_ring_waiting.remove_at(i)

	if not _ring_waiting.is_empty() or _ring_group.is_empty():
		return
	if _ring_hold < 0.0:
		_ring_hold = RING_HOLD
		return
	_ring_hold -= delta
	if _ring_hold > 0.0:
		return
	for n in _ring_group:
		var npc := n as NPC
		if npc != null and is_instance_valid(npc) and not npc.is_dead() and not _death_queue.has(npc):
			_death_queue.append(npc)
	_ring_group.clear()
	_death_queue.shuffle()


## Només cal esperar un temps: les morts comencen encara que la gent estigui
## corrent, perquè el col·lapse no sembli una coreografia.
func _update_gathering() -> void:
	if not _gather_phase:
		return
	if _time - _gather_started >= FIRST_DEATH_DELAY:
		_gather_phase = false
		_death_phase = true
		_death_timer = 0.2


## Escena de la porta: el convidat hi arriba, el guàrdia el bloqueja i li
## explica que a fora és pitjor. Quan acaba, tots dos entren a la cua de morts.
func _update_door(delta: float) -> void:
	if _door_stage >= 3:
		return
	if _time - _door_started >= DOOR_SCENE_LIMIT:
		_finalize_door_scene()
		return
	if _fugitive == null or not is_instance_valid(_fugitive) or _fugitive.is_dead():
		_finalize_door_scene()
		return

	if _door_stage == 0:
		if _time - _door_started >= DOOR_START_TIMEOUT:
			_begin_door_scene()
			return
		var to := _fugitive.global_position - DOOR_POINT
		if Vector2(to.x, to.z).length() <= 1.4:
			_begin_door_scene()
		return

	if _door_stage == 1:
		_door_timer -= delta
		if (_door_timer <= 0.0 and _guard_at_door()) or _door_timer <= -2.5:
			_door_stage = 2
			_door_line_i = 0
			_door_line_t = 0.3
		return

	if _door_stage == 2:
		if _door_line_i >= _door_lines.size():
			_end_door_scene()
			return
		_door_line_t -= delta
		if _door_line_t <= 0.0:
			var line: Array = _door_lines[_door_line_i]
			_emit_subtitle(String(line[0]), String(line[1]), float(line[2]) + 0.6)
			_door_line_t = float(line[2])
			_door_line_i += 1


func _begin_door_scene() -> void:
	if _door_stage != 0:
		return
	_door_stage = 1
	_door_timer = 1.2
	if _fugitive != null and is_instance_valid(_fugitive) and not _fugitive.is_dead():
		_emit_subtitle(_fugitive.display_name, "Obriu! Obriu la porta! No em quedaré aquí dins!", 2.6)
	if _door_guard != null and is_instance_valid(_door_guard) and not _door_guard.is_dead():
		_door_guard.gather_at(DOOR_GUARD_POINT, _guard_route_to_door(_door_guard), GATHER_SPEED_MAX, 0.5, null, DOOR_POINT)
	_build_door_lines()


func _build_door_lines() -> void:
	var f_name := "Convidat"
	if _fugitive != null and is_instance_valid(_fugitive):
		f_name = _fugitive.display_name
	var g_name := "Guàrdia"
	if _door_guard != null and is_instance_valid(_door_guard):
		g_name = _door_guard.display_name
	_door_lines = [
		[g_name, "Quiet! Ningú no surt d'aquí. És massa perillós.", 2.6],
		[f_name, "Però allà fora hi ha el món! Aquí dins morirem tots!", 2.8],
		[g_name, "Allà fora ja no hi ha res. Si obres aquesta porta, deixes entrar la mort.", 3.6],
		[f_name, "Tinc por... Déu meu, tinc por.", 2.4],
	]


func _guard_route_to_door(npc: NPC) -> Array:
	# Si ve del rebedor, entra per l'obertura sud; si ja és al vestíbul, hi va
	# directe des del punt segur.
	if npc.global_position.z > 22.0:
		return [Vector3(0.0, 0.0, 23.0), DOOR_GUARD_POINT]
	return [Vector3(0.0, 0.0, 19.0), DOOR_GUARD_POINT]


func _guard_at_door() -> bool:
	if _door_guard == null or not is_instance_valid(_door_guard) or _door_guard.is_dead():
		return true
	return _door_guard.global_position.distance_to(DOOR_GUARD_POINT) <= 2.2


func _end_door_scene() -> void:
	if _door_stage >= 3:
		return
	_door_stage = 3
	if _fugitive != null and is_instance_valid(_fugitive) and not _fugitive.is_dead():
		_fugitive.panic_wander(_corpse_pos, 4.5, GATHER_SPEED_MAX, [], WANDER_BOUNDS)
		_emit_subtitle(_fugitive.display_name, "Està bé... està bé. Torno enrere.", 2.4)
	if _door_guard != null and is_instance_valid(_door_guard) and not _door_guard.is_dead():
		# El guàrdia es queda a la porta mirant la sala.
		_door_guard.gather_at(DOOR_GUARD_POINT, [], 2.5, 0.4, null, _corpse_pos)
	_queue_scripted_actors()


func _finalize_door_scene() -> void:
	if _door_stage >= 3:
		return
	_door_stage = 3
	_queue_scripted_actors()


func _queue_scripted_actors() -> void:
	for n in [_fugitive, _door_guard]:
		var npc := n as NPC
		if npc != null and is_instance_valid(npc) and not npc.is_dead() and not _death_queue.has(npc):
			_death_queue.append(npc)


## Treu un NPC viu a l'atzar de la cua (ningú no mor en un ordre prefixat).
func _take_random_alive() -> NPC:
	while not _death_queue.is_empty():
		var i := randi() % _death_queue.size()
		var n = _death_queue[i]
		_death_queue.remove_at(i)
		if is_instance_valid(n) and not (n as NPC).is_dead():
			return n as NPC
	return null


func _update_deaths(delta: float) -> void:
	if not _death_phase:
		return
	_death_timer -= delta
	if _death_timer > 0.0:
		return
	var n := _take_random_alive()
	if n != null:
		# Algunes morts són convulses, d'altres seques: tampoc no és uniforme.
		n.die(randf() < 0.3)
		_death_timer = randf_range(DEATH_INTERVAL_MIN, DEATH_INTERVAL_MAX)
		if randf() < DOUBLE_DEATH_CHANCE:
			_death_timer = 0.05
		return
	# Encara queden la roda i/o els actors de l'escena de la porta: no tanquem el brot.
	if _door_stage < 3 or not _ring_group.is_empty():
		_death_timer = 0.5
		return
	# Ja han caigut tots: al cap d'un moment comença la malaltia del jugador.
	_death_phase = false
	_sick_delay = PLAYER_SICK_DELAY


func _update_sickness(delta: float) -> void:
	if _sick_delay > 0.0:
		_sick_delay -= delta
		if _sick_delay <= 0.0:
			_sick_delay = -1.0
			_begin_sickness()
	if not _sick or _player_dead:
		return
	# La visió es degrada a mesura que baixa la salut.
	var gs := _game_state()
	if gs != null:
		var max_hp: float = gs.health.max_hp()
		var ratio: float = 0.0 if max_hp <= 0.0 else 1.0 - gs.health.current_hp() / max_hp
		_set_death_vision(ratio)
	_damage_tick_t -= delta
	if _damage_tick_t <= 0.0:
		_damage_tick_t = PLAYER_DAMAGE_TICK
		_damage_player()


func _begin_sickness() -> void:
	_sick = true
	_damage_tick_t = 0.0
	_emit_subtitle("", PLAYER_SICK_TEXT)
	_set_death_vision(0.12)


func _show_subtitle(i: int) -> void:
	var line: Array = SUBTITLES[i]
	_emit_subtitle(String(line[0]), String(line[1]))


func _emit_subtitle(speaker: String, text: String, duration: float = 4.0) -> void:
	var hud := _hud()
	if hud != null and hud.has_method("show_subtitle"):
		hud.show_subtitle(speaker, text, duration)


func _set_death_vision(strength: float) -> void:
	var hud := _hud()
	if hud != null and hud.has_method("set_death_vision"):
		hud.set_death_vision(strength)


func _damage_player() -> void:
	var gs := _game_state()
	if gs == null or gs.is_dead():
		_finish_player_death()
		return
	gs.take_damage(Attribute.ROVELL, PLAYER_DAMAGE)
	if gs.is_dead():
		_finish_player_death()


func _finish_player_death() -> void:
	if _player_dead:
		return
	_player_dead = true
	_sick = false
	_set_death_vision(1.0)
	var tree := get_tree()
	if tree == null:
		return
	var p := tree.get_first_node_in_group("player")
	if p != null and p.has_method("die_outbreak"):
		p.die_outbreak()
	_emit_subtitle("", "Has mort.")


# --- Rutes fins al vestíbul ----------------------------------------------------
#
# Els NPC surten de les seves sales per les obertures conegudes de la mansió:
#   - banquets ↔ vestíbul: arcades a x=-14 (z -1.5..3.5 i 11..16)
#   - saló de ball ↔ vestíbul: arcades a x=14 (z -1.5..3.5 i 11..16)
#   - cuina → banquet: porta a z=-5 (x -27..-24)
#   - rebedor → vestíbul: obertura a z=22 (x -8..8)
# A dins del vestíbul, tots passen per un punt segur al sud del monument.

func _route_to_vestibule(npc: NPC) -> Array:
	match String(npc.dialogue_id):
		"cambrer":
			# Banquet: baixa pel passadís oest, volta la taula pel sud i entra
			# per l'arcada est del banquet.
			return [
				Vector3(-27.0, 0.0, 25.5),
				Vector3(-16.0, 0.0, 25.5),
				Vector3(-16.0, 0.0, 13.5),
				Vector3(-11.0, 0.0, 14.5),
				Vector3(-11.0, 0.0, 16.5),
				VESTIBULE_STAGE,
			]
		"cuiner":
			# Cuina: surt cap a l'oest, puja pel passadís oest del banquet, el
			# volta pel sud i entra al vestíbul.
			var z := clampf(npc.global_position.z, -23.0, -17.0)
			return [
				Vector3(-30.0, 0.0, z),
				Vector3(-30.0, 0.0, -17.0),
				Vector3(-28.0, 0.0, -7.0),
				Vector3(-25.5, 0.0, -4.0),
				Vector3(-27.0, 0.0, 25.5),
				Vector3(-16.0, 0.0, 25.5),
				Vector3(-16.0, 0.0, 13.5),
				Vector3(-11.0, 0.0, 14.5),
				Vector3(-11.0, 0.0, 16.5),
				VESTIBULE_STAGE,
			]
		"mercader":
			return [
				Vector3(-16.0, 0.0, 25.5),
				Vector3(-16.0, 0.0, 13.5),
				Vector3(-11.0, 0.0, 14.5),
				Vector3(-11.0, 0.0, 16.5),
				VESTIBULE_STAGE,
			]
		"vip_directora", "viatger", "innkeeper":
			# Saló de ball: baixa pel passadís sud (fora de les columnes) i surt
			# per l'arcada oest.
			return [
				Vector3(20.0, 0.0, 17.5),
				Vector3(16.0, 0.0, 16.8),
				Vector3(14.5, 0.0, 14.5),
				Vector3(11.0, 0.0, 14.5),
				VESTIBULE_STAGE,
			]
		"guarda":
			# Rebedor: entra al vestíbul per l'obertura sud.
			return [
				Vector3(0.0, 0.0, 19.0),
				VESTIBULE_STAGE,
			]
		"guarda_vip":
			# Ja és al vestíbul, però passa pel punt segur per no creuar el monument.
			return [
				Vector3(0.0, 0.0, 19.0),
				VESTIBULE_STAGE,
			]
		_:
			return [VESTIBULE_STAGE]


## Busca un NPC viu pel seu dialogue_id.
func _find_npc(dialogue_id: String) -> NPC:
	var tree := get_tree()
	if tree == null:
		return null
	for n in tree.get_nodes_in_group("npcs"):
		var npc := n as NPC
		if npc != null and not npc.is_dead() and String(npc.dialogue_id) == dialogue_id:
			return npc
	return null


func _hud() -> CanvasLayer:
	var tree := get_tree()
	if tree == null:
		return null
	return tree.get_first_node_in_group("hud") as CanvasLayer


func _game_state() -> Node:
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("GameState")

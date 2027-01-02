@tool
extends McpTestSuite
## Viatge viu: els esdeveniments estan ben escrits i sempre tenen una sortida gratuïta, el sorteig no
## canvia en carregar partida, els efectes es noten i la pantalla de viatge arriba fins a la destinació.

const PDATA := preload("res://scripts/provincial_map_data.gd")
const CAR := VehicleCatalog.UTILITARI
const ROAD_TABLE := "res://scripts/travel/road/carretera_%s.gd"
const MODES := [Journey.WALK, Journey.VEHICLE, Journey.CARAVAN, Journey.TRAIN]
## Efectes dels nodes i les respostes que entén `TravelEvents` o `DialogueManager`.
const EFFECTS := ["hours", "litres", "wound", "item", "count", "take_item", "spend_vaines", "vaines", "xp", "once",
	"heal", "flag", "value", "faction_relation", "discover_location"]

var _reduced := false


func suite_name() -> String:
	return "travel_events"


func setup() -> void:
	_reduced = GameSettings.access[&"reduced_motion"]
	_restart()


func teardown() -> void:
	GameSettings.access[&"reduced_motion"] = _reduced
	GameState.cheat_free_travel = false
	GameState.take_pending_arrival()
	DayNight.day = 1
	DayNight.set_time(8.0)
	_restart()


func _restart() -> void:
	GameState.start_new_character("Prova viatges", GameState.GENDER_MALE, {})
	GameState.first_mission = false
	DialogueManager.flags.clear()
	QuestManager.load_quests()


## Surt d'El Raso (o d'on sigui el cotxe) cap a una capital, amb vehicle i ple.
func _drive(to := &"granada") -> Journey:
	GameState.discover_provincial_location(to)
	GameState.vehicles.grant(CAR, "raso", Vector3(70.0, 0.0, 74.0), 0.0, 30.0)
	return Journey.start(&"raso", to, CAR)


## Viatge de mentida per provar regles sense gastar res.
func _fake(from: StringName, to: StringName, mode: StringName) -> Journey:
	var out := Journey.new()
	out.from = from
	out.to = to
	out.mode = mode
	out.km = PDATA.distance_km(from, to)
	out.dice = GameState.road.dice("respostes")
	return out


func _stops(journey: Journey) -> Array[String]:
	var out: Array[String] = []
	for stop: Dictionary in TravelEvents.draw(journey):
		out.append(stop["id"])
	return out


func _effects_of(event: Dictionary) -> Array:
	var out: Array = []
	for node: Dictionary in event["nodes"].values():
		out.append_array(node.get("effects", []))
		for choice: Dictionary in node.get("choices", []):
			out.append_array(choice.get("effects", []))
	return out


## Pel port sempre es passa per davant de la venta; un cop ho saps, ja no hi ha avís.
func test_the_road_to_granada_always_passes_the_inn() -> void:
	const ID := "venta_del_port"
	var journey := _fake(&"ciudad_caos", &"granada", Journey.CARAVAN)
	assert_false(_stops(journey).has(ID), "Abans del setge, la casa és una casa més")
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	assert_eq(_stops(journey), [ID] as Array[String], "Hi és sempre, i sola")
	assert_eq(_stops(_fake(&"granada", &"ciudad_caos", Journey.CARAVAN)), [ID] as Array[String], "De tornada també")
	assert_false(_stops(_fake(&"ciudad_caos", &"zaragoza", Journey.CARAVAN)).has(ID), "Cap a un altre lloc no s'hi passa")
	DialogueManager.set_flag(DialogueManager.MAYOR_NEWS_FLAG, true)
	assert_false(_stops(journey).has(ID))


func test_stopping_halfway_leaves_you_and_the_car_there() -> void:
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	var journey := _drive()
	assert_true(journey != null)
	journey.divert(PDATA.LOCATION_VENTA)
	assert_eq(journey.to, PDATA.LOCATION_VENTA)
	assert_eq(GameState.vehicles.place(CAR), "venta_contador", "El cotxe es queda a l'era")
	assert_gt(GameState.vehicles.litres(CAR), 0.0, "La meitat del combustible no s'ha gastat")


# --- Els textos ------------------------------------------------------------------

func test_every_event_is_well_formed() -> void:
	assert_true(TravelEvents.all().size() >= 15, "N'hi ha d'haver quinze o més")
	for id: String in TravelEvents.all():
		var event: Dictionary = TravelEvents.all()[id]
		assert_false(String(event.get("title", "")).is_empty(), "%s: falta el títol" % id)
		assert_true(TravelEvents.WEIGHTS.has(TravelEvents.type_of(id)), "%s: mena desconeguda" % id)
		for mode: String in event["modes"]:
			assert_true(mode in MODES, "%s: el mitjà «%s» no existeix" % [id, mode])
		for province: String in event.get("provinces", []):
			assert_true(PDATA.PROVINCES.has(StringName(province)), "%s: la província «%s» no existeix" % [id, province])
		for province: String in event.get("between", []):
			assert_true(PDATA.PROVINCES.has(StringName(province)), "%s: la província «%s» no existeix" % [id, province])
		for node: Dictionary in event["nodes"].values():
			for choice: Dictionary in node.get("choices", []):
				if choice.has("divert"):
					var place := StringName(String(choice["divert"]))
					assert_true(PDATA.is_far(place), "%s: només es pot parar en un lloc de la carretera" % id)
					assert_false(Journey.WALK in event["modes"], "%s: a peu no s'hi desvia ningú" % id)
		for effect: Dictionary in _effects_of(event):
			for key: String in effect:
				assert_true(key in EFFECTS, "%s: l'efecte «%s» no existeix" % [id, key])
			for key in ["item", "take_item"]:
				assert_true(not effect.has(key) or ItemDB.by_id(StringName(effect[key])) != null, "%s: objecte desconegut a %s" % [id, effect])
			if effect.has("faction_relation"):
				assert_true(StringName(effect["faction_relation"]["faction"]) in Faction.ALL, "%s: facció desconeguda" % id)


func test_every_answer_leads_somewhere() -> void:
	for id: String in TravelEvents.all():
		var event: Dictionary = TravelEvents.all()[id]
		var nodes: Dictionary = event["nodes"]
		var reached := {TravelEvents.START: true}
		for node_id: String in nodes:
			var node: Dictionary = nodes[node_id]
			for mode: String in event["modes"]:
				assert_false(String(node.get("texts", {}).get(mode, node.get("text", ""))).is_empty(), "%s/%s: sense text (%s)" % [id, node_id, mode])
			for choice: Dictionary in node.get("choices", []):
				assert_true(choice.has("next"), "%s: «%s» no diu on porta" % [id, choice["label"]])
				for key in Journey.EXITS:
					if choice.get(key) != null:
						assert_true(nodes.has(choice[key]), "%s: el node «%s» no existeix" % [id, choice[key]])
						reached[choice[key]] = true
				if choice.has("check") or choice.has("chance"):
					assert_true(choice.has("next_fail") and choice["next_fail"] != choice["next"], "%s: fallar ha de portar a un altre lloc" % id)
				if choice.has("scene"):
					assert_true(ResourceLoader.exists(ROAD_TABLE % choice["scene"]), "%s: no hi ha la carretera «%s»" % [id, choice["scene"]])
					var open: bool = load(ROAD_TABLE % choice["scene"]).get_script_constant_map().get("OBERT", false)
					assert_eq(open, TravelEvents.type_of(id) == TravelEvents.PLACE, "%s: un lloc interessant no barra mai el pas" % id)
					assert_true(open or choice.has("next_turn"), "%s: a la carretera sempre s'ha de poder fer mitja volta" % id)
				if choice.has("check"):
					assert_true(StringName(choice["check"]["attr"]) in Attribute.ALL, "%s: atribut desconegut" % id)
		assert_eq(reached.size(), nodes.size(), "%s: hi ha nodes on no s'arriba mai" % id)


## Sense diners, racions, combustible ni atributs, cada esdeveniment s'ha de poder acabar.
func test_nobody_gets_stuck() -> void:
	GameState.inventory.vaines = 0
	for id: String in TravelEvents.all():
		var event: Dictionary = TravelEvents.all()[id]
		for kind: String in event["modes"]:
			var mode: StringName = {Journey.WALK: &"", Journey.VEHICLE: CAR, Journey.CARAVAN: TravelInfo.CARAVAN, Journey.TRAIN: TravelInfo.TRAIN}[kind]
			var to: StringName = &"raso" if kind == Journey.WALK else &"granada"
			var journey := _fake(&"ciudad_caos", to, mode)
			assert_eq(journey.kind(), kind)
			for node: Dictionary in event["nodes"].values():
				var options := TravelEvents.choices(node, journey)
				if node.has("choices"):
					assert_true(options.any(func(o: Dictionary) -> bool: return o["missing"] == "" and not o["choice"].has("scene")),
						"%s (%s): cal una resposta que no demani res ni obligui a lluitar" % [id, kind])


## Sigui on sigui i a l'hora que sigui, sempre hi ha més d'un esdeveniment que encaixa.
func test_every_road_has_events() -> void:
	for hour in [2.0, 8.0, 14.0, 20.0]:
		DayNight.set_time(hour)
		var trips: Array[Journey] = [_fake(&"raso", &"ciudad_caos", &""), _fake(&"ciudad_caos", &"puerto_hundido", TravelInfo.TRAIN)]
		for to: StringName in PDATA.capitals():
			if to != &"ciudad_caos":
				trips.append(_fake(&"ciudad_caos", to, CAR))
				trips.append(_fake(&"ciudad_caos", to, TravelInfo.CARAVAN))
		for journey in trips:
			for at in [0.25, 0.75]:
				var fitting := TravelEvents.all().values().filter(func(e: Dictionary) -> bool: return TravelEvents.fits(e, journey, at))
				assert_true(fitting.size() >= 2, "%s, %s a les %d: massa pocs esdeveniments" % [journey.kind(), journey.to, hour])


# --- El sorteig ------------------------------------------------------------------

func test_loading_does_not_change_the_draw() -> void:
	var saved := GameState.road.to_save_data()
	var parsed: Dictionary = JSON.parse_string(JSON.stringify(saved))
	var first := TravelEvents.draw(_fake(&"ciudad_caos", &"granada", CAR))
	assert_true(first.size() >= 1, "Un viatge llarg en té almenys un")
	GameState.road.restore(parsed)
	assert_eq(TravelEvents.draw(_fake(&"ciudad_caos", &"granada", CAR)), first)
	assert_ne(GameState.road.to_save_data(), saved, "El viatge següent ha de tenir una altra sort")


func test_draw_follows_the_distance_and_does_not_repeat() -> void:
	var short_trips := 0
	var doubles := 0
	for i in 300:
		short_trips += TravelEvents.draw(_fake(&"raso", &"ciudad_caos", &"")).size()
		var stops := TravelEvents.draw(_fake(&"ciudad_caos", &"zaragoza", CAR))
		assert_true(stops.size() in [1, 2])
		if stops.size() == 2:
			doubles += 1
			assert_true(stops[0]["at"] < stops[1]["at"] and stops[0]["id"] != stops[1]["id"])
	assert_true(short_trips > 70 and short_trips < 140, "Viatge curt: un 35 %% (%d de 300)" % short_trips)
	assert_true(doubles > 85 and doubles < 155, "Viatge llarg: un segon amb un 40 %% (%d de 300)" % doubles)


func test_events_do_not_repeat_until_all_have_come_out() -> void:
	var journey := _fake(&"ciudad_caos", &"barcelona", CAR)
	DayNight.set_time(12.0)
	var fitting := TravelEvents.all().keys().filter(func(id: String) -> bool: return TravelEvents.fits(TravelEvents.all()[id], journey, 0.3))
	var seen: Array[String] = []
	while seen.size() < fitting.size():
		for stop in TravelEvents.draw(journey):
			if seen.size() < fitting.size():
				assert_false(stop["id"] in seen, "%s ha sortit dos cops abans d'hora" % stop["id"])
				seen.append(stop["id"])


## De cada cent parades, unes 60 de text, 25 lluites i 15 llocs, i mai dues lluites en un viatge.
func test_draw_weighs_each_kind_and_never_fights_twice() -> void:
	var count := {TravelEvents.TEXT: 0, TravelEvents.FIGHT: 0, TravelEvents.PLACE: 0}
	var journey := _fake(&"ciudad_caos", &"zaragoza", CAR)
	DayNight.set_time(12.0)
	for i in 600:
		GameState.road.forget(TravelEvents.all().keys())
		var stops := TravelEvents.draw(journey)
		count[TravelEvents.type_of(stops[0]["id"])] += 1
		var fights := stops.filter(func(stop: Dictionary) -> bool: return TravelEvents.type_of(stop["id"]) == TravelEvents.FIGHT)
		assert_true(fights.size() <= 1, "Dues lluites en un viatge")
	assert_true(absi(count[TravelEvents.TEXT] - 360) < 60, str(count))
	assert_true(absi(count[TravelEvents.FIGHT] - 150) < 50, str(count))
	assert_true(absi(count[TravelEvents.PLACE] - 90) < 42, str(count))


func test_events_ask_for_place_and_hour() -> void:
	var horda: Dictionary = TravelEvents.all()["control_horda"]
	assert_true(TravelEvents.fits(horda, _fake(&"ciudad_caos", &"m_zero", CAR), 0.8))
	assert_false(TravelEvents.fits(horda, _fake(&"ciudad_caos", &"m_zero", CAR), 0.2), "Encara és a la província de sortida")
	assert_false(TravelEvents.fits(horda, _fake(&"ciudad_caos", &"granada", CAR), 0.8))
	var dogs: Dictionary = TravelEvents.all()["gossos_de_nit"]
	for case: Array in [[23.0, true], [3.0, true], [12.0, false]]:
		DayNight.set_time(case[0])
		assert_eq(TravelEvents.fits(dogs, _fake(&"raso", &"ciudad_caos", &""), 0.5), case[1], "Gossos a les %d" % case[0])


# --- El viatge -------------------------------------------------------------------

func test_the_trip_is_paid_when_leaving_and_shown_backwards() -> void:
	GameState.force_add_item(ItemDB.racio(), 3)
	var journey := _drive()
	assert_true(journey.result["ok"])
	assert_true(absf(journey.litres_at(0.0) - 30.0) < 0.01, "En sortir, el dipòsit és ple")
	assert_true(absf(journey.litres_at(1.0) - GameState.vehicles.litres(CAR)) < 0.01)
	assert_true(absf(journey.clock_at(0.0) - 8.0) < 0.01)
	assert_eq(journey.rations_at(0.0), 3)
	assert_eq(journey.rations_at(1.0), GameState.inventory.count_of(&"racio"))
	assert_true(journey.stops.size() >= 1)


func test_walking_takes_hours() -> void:
	GameState.discover_provincial_location(&"ciudad_caos")
	GameState.force_add_item(ItemDB.racio(), 2)
	var before: float = DayNight.total_hours()
	var journey := Journey.start(&"raso", &"ciudad_caos", TravelInfo.WALK)
	assert_true(journey.hours > 5.0 and journey.hours < 8.0, "%.1f hores" % journey.hours)
	assert_true(absf(DayNight.total_hours() - before) < 0.01, "En sortir encara no n'ha passat cap")
	journey.advance(0.5)
	assert_true(absf(DayNight.total_hours() - before - journey.hours * 0.5) < 0.01)
	assert_true(absf(journey.total_hours_at(1.0) - before - journey.hours) < 0.01)
	journey.advance(1.0)
	assert_true(absf(DayNight.total_hours() - before - journey.hours) < 0.01)
	assert_eq(journey.rations, 2)


func test_no_saving_halfway() -> void:
	GameState.woke_up = true
	assert_true(SaveGame.can_save())
	_drive()
	assert_false(SaveGame.can_save(), "El cotxe ja és a Granada i el jugador encara no")
	_restart()
	assert_false(GameState.road.travelling)


func test_effects_are_felt() -> void:
	var journey := _drive()
	var litres := GameState.vehicles.litres(CAR)
	var hour: float = DayNight.total_hours()
	var hp := GameState.health.current_hp()
	var lines := TravelEvents.apply([{"litres": -2}, {"hours": 3}, {"wound": 0.1}, {"item": "racio", "count": 2}], journey)
	assert_eq(lines.size(), 4, str(lines))
	assert_true(absf(GameState.vehicles.litres(CAR) - litres + 2.0) < 0.01)
	assert_true(absf(DayNight.total_hours() - hour - 3.0) < 0.01)
	assert_true(GameState.health.current_hp() < hp)
	assert_eq(GameState.inventory.count_of(&"racio"), 2)
	for i in 30:
		TravelEvents.apply([{"wound": 0.3}], journey)
	assert_true(GameState.health.current_hp() > 0.0, "El camí no mata")


func test_choices_show_what_they_cost() -> void:
	var journey := _drive()
	var choice := {"label": "Fer volta.", "effects": [{"litres": -4}, {"hours": 1}], "next": null}
	assert_eq(TravelEvents.choice_label(choice), "Fer volta (4 L, 1 hora).")
	assert_eq(TravelEvents.choice_label({"label": "Provar-ho.", "chance": 0.5}), "Provar-ho (arriscat).")
	assert_contains(TravelEvents.choice_label({"label": "Fer-ho.", "check": {"attr": "mecanica", "min": 12}}), "[ Mecànica 12 ]")
	GameState.vehicles.add_litres(CAR, -100.0)
	assert_eq(TravelEvents.missing(choice, journey), "et cal per arribar", "Sense combustible no es pot fer volta")
	GameState.inventory.vaines = 6
	assert_eq(TravelEvents.missing({"effects": [{"spend_vaines": 7}]}, journey), "no te n'arriben")
	assert_eq(TravelEvents.missing({"effects": [{"spend_vaines": 6}]}, journey), "")


func test_checks_give_experience_once() -> void:
	var journey := _drive()
	var choice := {"label": "", "check": {"attr": "mecanica", "min": 12}, "next": "be", "next_fail": "malament"}
	assert_eq(TravelEvents.resolve("prova", choice, journey), {"next": "malament", "lines": PackedStringArray()})
	GameState.stats.set_attribute(&"mecanica", 12)
	var passed := TravelEvents.resolve("prova", choice, journey)
	assert_eq(passed["next"], "be")
	assert_eq(passed["lines"].size(), 1)
	assert_eq(TravelEvents.resolve("prova", choice, journey)["lines"].size(), 0, "L'experiència només es dona un cop")


func test_free_travel_is_still_instant() -> void:
	GameState.cheat_free_travel = true
	assert_true(Journey.start(&"raso", &"granada", TravelInfo.WALK).instant)
	GameState.road.forced = "foc_de_cami"
	var journey := Journey.start(&"raso", &"granada", TravelInfo.WALK)
	assert_false(journey.instant, "Per provar un esdeveniment cal veure el viatge")
	assert_eq(journey.stops[0]["id"], "foc_de_cami")
	assert_eq(GameState.road.forced, "", "Només val per a un viatge")


# --- La pantalla -----------------------------------------------------------------

func _screen() -> TravelScreen:
	var screen := TravelScreen.new()
	track(screen)
	(Engine.get_main_loop() as SceneTree).root.add_child(screen)
	return screen


func test_screen_stops_at_events_and_arrives() -> void:
	GameSettings.access[&"reduced_motion"] = false
	GameState.road.forced = "arbre_caigut"
	var journey := _drive()
	# Una segona parada a la sort podria demanar una escena de carretera, i aquí no n'hi ha cap per obrir.
	journey.stops.resize(1)
	var arrivals: Array = []
	var screen := _screen()
	screen.arrived.connect(func(done: Journey) -> void: arrivals.append(done))
	screen.open_for(journey)
	var seconds := 0.0
	var answered := 0
	while arrivals.is_empty() and seconds < 30.0 and answered < 20:
		if screen.is_stopped():
			answered += 1
			for i in screen._panel._actions.size():
				if not (screen._panel._choices.get_child(i) as Button).disabled:
					screen._panel._actions[i].call()
					break
		else:
			screen._process(0.1)
			seconds += 0.1
	assert_eq(arrivals, [journey])
	assert_true(answered >= 2, "S'hi ha d'aturar i ensenyar què ha passat")
	assert_true(seconds >= TravelScreen.SECONDS.x and seconds <= TravelScreen.SECONDS.y + 0.5, "Dura de 6 a 10 segons (%.1f)" % seconds)


func test_reduced_motion_shows_a_summary() -> void:
	GameSettings.access[&"reduced_motion"] = true
	var journey := _drive()
	journey.stops.clear()
	var arrivals: Array = []
	var screen := _screen()
	screen.arrived.connect(func(done: Journey) -> void: arrivals.append(done))
	screen.open_for(journey)
	screen._reach()
	assert_true(screen.is_stopped(), "Ha de sortir el resum")
	assert_contains(screen._panel._text.text, "Granada")
	screen._panel._actions[0].call()
	assert_eq(arrivals, [journey])


## La carretera a peu fins a Ciudad Caos costa el mateix que des del mapa.
func test_the_road_opens_the_map() -> void:
	for path in ["res://scripts/raso_caos_gate.gd", "res://scripts/caos_arrabal_gate.gd"]:
		var gate: Dictionary = load(path).get_script_constant_map()
		assert_true(PDATA.has_location(gate["ROAD_TO"]), path)
		assert_true(SceneTransitions.ARRIVALS.has(gate["TURN_BACK"]), path)

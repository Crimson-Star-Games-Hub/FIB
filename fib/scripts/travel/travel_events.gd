class_name TravelEvents
extends RefCounted
## Esdeveniments de text del camí: quins hi ha (`travel_events/*.json`), quins toquen a cada viatge, quines
## respostes es poden triar i què passa en triar-les. Condicions, controls d'atribut i la majoria d'efectes
## són els de `DialogueManager`. Com se n'escriu un: `documentation/FIB/Escriure esdeveniments de viatge.md`.

const PDATA := preload("res://scripts/provincial_map_data.gd")
const DIR := "res://travel_events/"
const START := "inici"

## Per sota d'aquests quilòmetres, un viatge és curt.
const SHORT_KM := 100
const SHORT_CHANCE := 0.35
const SECOND_CHANCE := 0.40
## Part del camí on pot passar alguna cosa, segons quantes n'hi ha.
const ONE_STOP := [Vector2(0.35, 0.70)]
## On surten els que no van per sort: a mig camí.
const ALWAYS_AT := 0.5
const TWO_STOPS := [Vector2(0.22, 0.42), Vector2(0.60, 0.80)]

## Menes d'esdeveniment (camp `type`; sense, és de text) i què pesa cadascuna al sorteig.
const TEXT := "text"
const FIGHT := "lluita"
const PLACE := "lloc"
const WEIGHTS := {TEXT: 60, FIGHT: 25, PLACE: 15}

static var _all: Dictionary = {}


## Tots els esdeveniments, per id.
static func all() -> Dictionary:
	if _all.is_empty():
		var files := Array(DirAccess.get_files_at(DIR))
		files.sort()
		for file: String in files:
			if file.ends_with(".json"):
				var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + file))
				if data is Dictionary:
					_all[file.get_basename()] = data
				else:
					push_warning("TravelEvents: JSON invàlid a %s" % file)
	return _all


static func title(id: String) -> String:
	return String(all().get(id, {}).get("title", id))


static func type_of(id: String) -> String:
	return String(all().get(id, {}).get("type", TEXT))


# --- Sorteig -------------------------------------------------------------------

## Parades d'un viatge: `[{at, id}]`, de la primera a l'última, amb `at` de 0 a 1. Apunta el sorteig a
## `GameState.road`.
static func draw(journey: Journey) -> Array[Dictionary]:
	var road := GameState.road
	var dice := road.dice()
	var spans: Array = _spans(journey, dice)
	if road.forced != "" and spans.is_empty():
		spans = ONE_STOP
	var out: Array[Dictionary] = []
	# Qui va d'escorta no se n'escapa: la primera parada és sempre l'atac al camió.
	if journey.escort and spans.is_empty():
		spans = ONE_STOP
	var sure := _always(journey)
	if sure != "" and not journey.escort and road.forced == "":
		spans = []
	for i in spans.size():
		var at := dice.randf_range(spans[i].x, spans[i].y)
		var id := road.forced if i == 0 and road.forced != "" else _pick(journey, at, dice, out, journey.escort and i == 0)
		if id != "":
			out.append({"at": at, "id": id})
	if sure != "" and not out.any(func(stop: Dictionary) -> bool: return stop["id"] == sure):
		out.append({"at": ALWAYS_AT, "id": sure})
		out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["at"] < b["at"])
	road.close_draw(out.map(func(stop: Dictionary) -> String: return stop["id"]))
	return out


## Esdeveniment que no surt per sort, sinó perquè és al mig del camí (`"always": true`): mentre se'n compleixi
## la condició, tothom que hi passi se'l troba. Buit si no n'hi ha cap.
static func _always(journey: Journey) -> String:
	for id: String in all():
		if bool(all()[id].get("always", false)) and fits(all()[id], journey, ALWAYS_AT):
			return id
	return ""


static func _spans(journey: Journey, dice: RandomNumberGenerator) -> Array:
	if journey.km < SHORT_KM:
		return ONE_STOP if dice.randf() < SHORT_CHANCE else []
	return TWO_STOPS if dice.randf() < SECOND_CHANCE else ONE_STOP


## Un dels que encaixen i encara no han sortit: primer la mena, segons el pes, i després quin. Quan ja han
## sortit tots, es torna a començar. En un viatge no hi ha mai dues lluites. Els d'escorta (`"escort": true`)
## només surten quan es demanen.
static func _pick(journey: Journey, at: float, dice: RandomNumberGenerator, taken: Array[Dictionary], escort := false) -> String:
	var fought := taken.any(func(stop: Dictionary) -> bool: return type_of(stop["id"]) == FIGHT)
	var fitting := all().keys().filter(func(id: String) -> bool:
		return bool(all()[id].get("escort", false)) == escort and not all()[id].get("always", false) and not (fought and type_of(id) == FIGHT) and fits(all()[id], journey, at) and not taken.any(func(stop: Dictionary) -> bool: return stop["id"] == id))
	var fresh := fitting.filter(func(id: String) -> bool: return not GameState.road.is_seen(id))
	if fresh.is_empty():
		# Només queden lluites per veure i en aquest viatge ja n'hi ha hagut una: no es repeteix res.
		if fought and all().keys().any(func(id: String) -> bool:
				return type_of(id) == FIGHT and not all()[id].get("escort", false) and not GameState.road.is_seen(id) and fits(all()[id], journey, at)):
			return ""
		GameState.road.forget(fitting)
		fresh = fitting
	if fresh.is_empty():
		return ""
	var kind := _pick_type(fresh, dice)
	var same := fresh.filter(func(id: String) -> bool: return type_of(id) == kind)
	return same[dice.randi_range(0, same.size() - 1)]


static func _pick_type(ids: Array, dice: RandomNumberGenerator) -> String:
	var kinds := WEIGHTS.keys().filter(func(kind: String) -> bool:
		return ids.any(func(id: String) -> bool: return type_of(id) == kind))
	var total := 0
	for kind: String in kinds:
		total += WEIGHTS[kind]
	var left := dice.randi_range(1, total)
	for kind: String in kinds:
		left -= WEIGHTS[kind]
		if left <= 0:
			return kind
	return kinds[-1]


## Cert si un esdeveniment pot passar en aquell punt del camí: mitjà, província, hora i condició.
static func fits(event: Dictionary, journey: Journey, at: float) -> bool:
	if not journey.kind() in event["modes"] or (event.get("escort", false) and not journey.escort):
		return false
	if event.has("provinces") and not String(journey.province_at(at)) in event["provinces"]:
		return false
	if event.has("between") and not (_ends(journey) == event["between"] or _ends(journey) == [event["between"][1], event["between"][0]]):
		return false
	if event.has("hours"):
		var from := float(event["hours"][0])
		var length := fposmod(float(event["hours"][1]) - from, 24.0)
		if fposmod(journey.clock_at(at) - from, 24.0) > length:
			return false
	return DialogueManager.check_condition(event.get("condition", null))


## Províncies d'on surt i on va el viatge. Una punta a mig camí no compta: qui en surt ja hi ha estat.
static func _ends(journey: Journey) -> Array:
	return [journey.from, journey.to].map(func(id: StringName) -> String:
		return "" if PDATA.is_far(id) else String(PDATA.province_of(id)))


# --- Respostes -----------------------------------------------------------------

static func text(node: Dictionary, journey: Journey) -> String:
	return String(node.get("texts", {}).get(journey.kind(), node.get("text", "")))


## Respostes que es veuen: `[{choice, label, missing, check}]`. `missing` diu per què no es pot pagar, i és
## buit si es pot; `check` és null o si el control se superarà.
static func choices(node: Dictionary, journey: Journey) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for choice: Dictionary in node.get("choices", []):
		if journey.kind() in choice.get("modes", [journey.kind()]) and DialogueManager.check_condition(choice.get("condition", null)):
			out.append({"choice": choice, "label": choice_label(choice), "missing": missing(choice, journey),
				"check": DialogueManager.will_pass_check(choice["check"]) if choice.has("check") else null})
	return out


## El requisit i el preu surten de les dades: el botó no pot prometre res diferent del que passarà.
static func choice_label(choice: Dictionary) -> String:
	var out := String(choice["label"])
	if choice.has("check"):
		out = "[ %s %d ] %s" % [Attribute.display_name(StringName(choice["check"]["attr"])), int(choice["check"]["min"]), out]
	var cost := PackedStringArray()
	if choice.has("chance"):
		cost.append("arriscat")
	if choice.has("scene"):
		cost.append("a la carretera")
	for effect: Dictionary in choice.get("effects", []):
		var line := _cost_text(effect)
		if line != "":
			cost.append(line)
	return out if cost.is_empty() else "%s (%s)." % [out.trim_suffix("."), ", ".join(cost)]


static func _cost_text(effect: Dictionary) -> String:
	if effect.has("hours"):
		return _hours(int(effect["hours"]))
	if effect.has("litres"):
		return "%d L" % absi(int(effect["litres"]))
	if effect.has("spend_vaines"):
		return "%d Vaines" % int(effect["spend_vaines"])
	if effect.has("take_item"):
		return _counted(StringName(effect["take_item"]), int(effect.get("count", 1)))
	return ""


## Què falta per pagar una resposta. El que encara es gastarà en la resta del camí no compta com a teu.
static func missing(choice: Dictionary, journey: Journey) -> String:
	for effect: Dictionary in choice.get("effects", []):
		if effect.has("spend_vaines") and GameState.inventory.vaines < int(effect["spend_vaines"]):
			return "no te n'arriben"
		if effect.has("take_item") and not GameState.has_item(StringName(effect["take_item"]), int(effect.get("count", 1))):
			return "et cal per arribar" if effect["take_item"] == String(PDATA.RATION_ID) and journey.rations > 0 else "no en portes"
		if int(effect.get("litres", 0)) < 0 and GameState.vehicles.litres(journey.mode) < -float(effect["litres"]):
			return "et cal per arribar"
	return ""


## Tria una resposta: en paga el preu i en resol el control o la sort. Retorna `{next, lines}`: el node on
## porta (buit si s'acaba aquí) i el que s'ha guanyat o perdut. Si la resposta té `scene`, on porta ho decideix
## el que passi a la carretera (`Journey.enter_road()`).
static func resolve(event_id: String, choice: Dictionary, journey: Journey) -> Dictionary:
	var passed := true
	var effects: Array = choice.get("effects", []).duplicate()
	if choice.has("check"):
		passed = DialogueManager.will_pass_check(choice["check"])
		if passed:
			effects.append({"xp": XpRewards.for_check(choice["check"]), "once": "xp_viatge_" + event_id})
	elif choice.has("chance"):
		passed = journey.dice.randf() < float(choice["chance"])
	var next: Variant = choice.get("next") if passed else choice.get("next_fail", choice.get("next"))
	return {"next": "" if next == null else String(next), "lines": apply(effects, journey)}


# --- Efectes ---------------------------------------------------------------------

## Aplica una llista d'efectes i retorna el que s'ha de dir al jugador. Els propis del camí són `hours`,
## `litres`, `wound` (part de la salut màxima, que mai no mata) i `item`, que va al maleter si no hi ha
## lloc a sobre. La resta els aplica `DialogueManager`.
static func apply(effects: Array, journey: Journey) -> PackedStringArray:
	var out := PackedStringArray()
	for effect: Dictionary in effects:
		if effect.has("hours"):
			Rest.pass_hours(float(effect["hours"]))
			QuestManager.check_deadlines()
			out.append("+" + _hours(int(effect["hours"])))
		elif effect.has("litres"):
			var moved := GameState.vehicles.add_litres(journey.mode, float(effect["litres"]))
			if absf(moved) >= 0.05:
				out.append("%s%s L" % ["+" if moved > 0.0 else "-", TravelInfo.litres_text(absf(moved))])
		elif effect.has("wound"):
			var lost := GameState.travel_wound(float(effect["wound"]))
			GameState.lose_health_travelling(lost)
			if lost > 0.0:
				out.append("-%d de salut" % ceili(lost))
		elif effect.has("item"):
			out.append(_stow(StringName(effect["item"]), int(effect.get("count", 1)), journey))
		else:
			var line := _effect_text(effect)
			DialogueManager.apply_effects([effect])
			if line != "":
				out.append(line)
	return out


static func _effect_text(effect: Dictionary) -> String:
	if effect.has("once") and bool(DialogueManager.get_flag(String(effect["once"]), false)):
		return ""
	if effect.has("xp"):
		return "+%d XP" % int(effect["xp"])
	if effect.has("vaines"):
		return "+%d Vaines" % int(effect["vaines"])
	if effect.has("spend_vaines"):
		return "-%d Vaines" % int(effect["spend_vaines"])
	if effect.has("take_item"):
		return "-" + _counted(StringName(effect["take_item"]), int(effect.get("count", 1)))
	if effect.has("faction_relation"):
		var change: Dictionary = effect["faction_relation"]
		return "%+d amb %s" % [int(change["delta"]), Faction.display_name(StringName(change["faction"]))]
	if effect.has("discover_location"):
		var place := StringName(effect["discover_location"])
		if not GameState.is_provincial_location_discovered(place):
			return "Nou lloc al mapa: %s" % PDATA.display_name(place)
	return ""


static func _stow(id: StringName, count: int, journey: Journey) -> String:
	var line := "+" + _counted(id, count)
	if GameState.add_item(ItemDB.by_id(id), count):
		return line
	if VehicleCatalog.has(journey.mode) and VehicleTrunk.new(journey.mode).loot_put({"id": id, "count": count}):
		return line + " (al maleter)"
	return "%s: no hi cap i es queda allà" % _counted(id, count)


static func _counted(id: StringName, count: int) -> String:
	if id == PDATA.RATION_ID:
		return TravelInfo.rations_text(count)
	if id == VehicleCatalog.FUEL_ID:
		return "%d L de combustible" % count
	var name := ItemDB.by_id(id).display_name
	return name if count == 1 else "%d × %s" % [count, name]


static func _hours(count: int) -> String:
	return "1 hora" if count == 1 else "%d hores" % count

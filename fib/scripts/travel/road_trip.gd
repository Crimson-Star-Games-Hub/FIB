class_name RoadTrip
extends RefCounted
## Viatge amb vehicle propi: de qualsevol lloc amb aparcament (camp `parking` de la fitxa) a un altre que ja
## es conegui i que quedi dins de l'abast del dipòsit. Gasta litres, racions i hores, i el vehicle va amb
## el jugador. Si falten racions s'hi arriba malferit, com a la marxa forçada; si falten litres, no se surt.

const PDATA := preload("res://scripts/provincial_map_data.gd")
const Registry := preload("res://scripts/locations/location_registry.gd")

## Una ració per cada tram d'hores començat.
const HOURS_PER_RATION := 8.0
const EPSILON := 0.001


## Què costa el viatge, sense gastar res: `ok`, `reason`, `km`, `hours`, `litres`, `rations`,
## `missing_litres`, `missing_rations`, `health_loss`, `late`, `arrival`, `scene_path` i `title`.
static func evaluate(vehicle: StringName, to_id: StringName) -> Dictionary:
	var out := {"ok": false, "reason": "", "km": 0, "hours": 0.0, "litres": 0.0, "rations": 0,
		"missing_litres": 0, "missing_rations": 0, "health_loss": 0.0, "late": [], "arrival": &"",
		"scene_path": "", "title": ""}
	var from_id := place_of(vehicle)
	if from_id == &"":
		out["reason"] = "Aquí no hi ha cap vehicle."
	elif from_id == to_id:
		out["reason"] = "Ja hi ets."
	elif not GameState.is_provincial_location_discovered(to_id):
		out["reason"] = "Encara no saps que existeix."
	elif parking(to_id).is_empty():
		out["reason"] = "Amb cotxe no s'hi arriba."
	if out["reason"] != "":
		return out
	var free := GameState.cheat_free_travel
	var km := PDATA.distance_km(from_id, to_id)
	var data := PDATA.location(to_id)
	out["km"] = km
	out["hours"] = 0.0 if free else km / float(VehicleCatalog.TYPES[vehicle]["speed"])
	out["litres"] = 0.0 if free else VehicleCatalog.litres_for(vehicle, km)
	out["rations"] = ceili(out["hours"] / HOURS_PER_RATION)
	out["missing_litres"] = maxi(0, ceili(out["litres"] - GameState.vehicles.litres(vehicle) - EPSILON))
	out["missing_rations"] = maxi(0, int(out["rations"]) - GameState.inventory.count_of(PDATA.RATION_ID))
	if out["missing_rations"] > 0:
		out["health_loss"] = GameState.travel_wound(GameState.MARCH_HP_PER_RATION * out["missing_rations"])
	out["late"] = Caravan.quests_lost_in(out["hours"])
	out["arrival"] = PDATA.travel_arrival(from_id, to_id)
	out["scene_path"] = SceneTransitions.scene_path(String(data["scene_id"]))
	out["title"] = String(data["travel_title"])
	if out["missing_litres"] > 0:
		out["reason"] = "No hi arribes amb el que queda al dipòsit."
	else:
		out["ok"] = true
	return out


## Gasta els litres, les racions i les hores, aparca el vehicle a la destinació i deixa l'arribada a punt.
static func depart(vehicle: StringName, to_id: StringName) -> Dictionary:
	var trip := evaluate(vehicle, to_id)
	if not trip["ok"]:
		return trip
	var from_id := place_of(vehicle)
	var eaten := int(trip["rations"]) - int(trip["missing_rations"])
	if eaten > 0:
		GameState.remove_item(PDATA.RATION_ID, eaten)
	GameState.lose_health_travelling(trip["health_loss"])
	GameState.vehicles.add_litres(vehicle, -float(trip["litres"]))
	var spot := parking(to_id)
	GameState.vehicles.park(vehicle, String(PDATA.location(to_id)["scene_id"]), spot["position"], spot["yaw"])
	# D'on se surt sempre se sap tornar.
	GameState.discover_provincial_location(from_id)
	GameState.set_pending_arrival(trip["arrival"])
	if trip["hours"] > 0.0:
		Rest.pass_hours(trip["hours"])
		QuestManager.check_deadlines()
	return trip


## Lloc del mapa on és el vehicle, o buit si no n'hi ha.
static func place_of(vehicle: StringName) -> StringName:
	return PDATA.location_for_map_id(GameState.vehicles.place(vehicle))


## Aparcament d'un lloc del mapa: `{position, yaw}`, o buit si no s'hi pot arribar amb cotxe.
static func parking(location_id: StringName) -> Dictionary:
	var def := Registry.by_id(String(PDATA.location(location_id).get("scene_id", "")))
	return def.parking if def != null else {}


# --- Combustible ---------------------------------------------------------------

## Litres que el jugador té a mà per repostar: a l'inventari i al maleter.
static func fuel_at_hand(vehicle: StringName) -> int:
	var total := GameState.inventory.count_of(VehicleCatalog.FUEL_ID)
	for entry: Dictionary in GameState.vehicles.cargo(vehicle):
		if StringName(String(entry["id"])) == VehicleCatalog.FUEL_ID:
			total += int(entry["count"])
	return total


## Aboca al dipòsit tot el que hi càpiga: primer el que es porta a sobre i després el del maleter.
static func refuel(vehicle: StringName) -> int:
	var wanted := mini(GameState.vehicles.room(vehicle), fuel_at_hand(vehicle))
	if wanted <= 0:
		return 0
	var carried := mini(wanted, GameState.inventory.count_of(VehicleCatalog.FUEL_ID))
	if carried > 0:
		GameState.remove_item(VehicleCatalog.FUEL_ID, carried)
	var left := wanted - carried
	var trunk := VehicleTrunk.new(vehicle)
	var entries := trunk.loot_entries()
	for i in range(entries.size() - 1, -1, -1):
		if left > 0 and StringName(String(entries[i]["id"])) == VehicleCatalog.FUEL_ID:
			left -= int(trunk.loot_take_at(i, left)["count"])
	GameState.vehicles.add_litres(vehicle, wanted)
	return wanted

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
## Un vehicle ocupa una plaça si és a menys d'aquesta distància del centre.
const SPOT_RADIUS := 2.0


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
	elif free_spot(String(PDATA.location(to_id)["scene_id"]), vehicle).is_empty():
		out["reason"] = "Els teus altres vehicles ja hi ocupen tot el lloc."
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


## Gasta els litres i les racions (les hores les fa passar `Journey`), aparca el vehicle a la destinació i deixa l'arribada a punt.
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
	var to_place := String(PDATA.location(to_id)["scene_id"])
	var spot := free_spot(to_place, vehicle)
	GameState.vehicles.park(vehicle, to_place, spot["position"], spot["yaw"])
	# D'on se surt sempre se sap tornar.
	GameState.discover_provincial_location(from_id)
	GameState.set_pending_arrival(trip["arrival"])
	return trip


## Lloc del mapa on és el vehicle, o buit si no n'hi ha.
static func place_of(vehicle: StringName) -> StringName:
	return PDATA.location_for_map_id(GameState.vehicles.place(vehicle))


## Aparcament d'un lloc del mapa: `{position, yaw}`, o buit si no s'hi pot arribar amb cotxe.
static func parking(location_id: StringName) -> Dictionary:
	var def := Registry.by_id(String(PDATA.location(location_id).get("scene_id", "")))
	return def.parking if def != null else {}


## Totes les places d'un lloc (id de fitxa), de la millor a la pitjor: `parking` i després `parking_more`.
static func spots(place: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var def := Registry.by_id(place)
	if def == null or def.parking.is_empty():
		return out
	out.append(def.parking)
	for row: Array in def.parking_more:
		out.append({"position": Vector3(row[0], row[1], row[2]), "yaw": deg_to_rad(row[3])})
	return out


## Primera plaça on no hi ha cap altre vehicle, o buit si és ple.
static func free_spot(place: String, vehicle: StringName) -> Dictionary:
	var state := GameState.vehicles
	for spot in spots(place):
		if not state.ids_at(place).any(func(other: StringName) -> bool:
				return other != vehicle and state.position(other).distance_to(spot["position"]) < SPOT_RADIUS):
			return spot
	return {}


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

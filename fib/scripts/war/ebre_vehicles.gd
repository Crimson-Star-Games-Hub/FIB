class_name EbreVehicles
extends RefCounted
## Cotxes del jugador atrapats a la riba nord de Zaragoza quan la pren la Horda.

## Cota a partir de la qual un cotxe aparcat és a la riba nord.
const NORTH_Z := -50.0


## Els cotxes del jugador que s'han quedat a la riba perduda: la gent de la ciutat els ha portat a l'Aljafería.
## Retorna quants n'ha mogut.
static func rescue() -> int:
	if not EbreFront.detour(DialogueManager.flags):
		return 0
	var moved := 0
	for id in GameState.vehicles.ids_at("zaragoza"):
		var spot := RoadTrip.free_spot("zaragoza_aljaferia", id)
		if GameState.vehicles.position(id).z < NORTH_Z and not spot.is_empty():
			GameState.vehicles.park(id, "zaragoza_aljaferia", spot["position"], spot["yaw"])
			moved += 1
	return moved

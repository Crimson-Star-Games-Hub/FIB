class_name VehicleCatalog
extends RefCounted
## Taula de vehicles. Un vehicle nou és una fila: model del kit de reserva, dipòsit (L), consum (L cada
## 100 km), maleter (kg), velocitat de creuer (km/h) i `found`, on és quan el jugador l'aconsegueix:
##   - `place` i `litres`, i prou: te'l donen i t'espera a l'aparcament del lloc
##   - `position` i `yaw`: en un punt concret
##   - `dialogue`: a més, abans de ser teu ja hi és, espatllat (`StrandedVehicle`)

const UTILITARI := &"utilitari"
const MOTO := &"moto"
const PICKUP := &"pickup"
const FURGONETA := &"furgoneta"
const BERLINA := &"berlina"
const CAMIO := &"camio"

const TYPES := {
	UTILITARI: {"name": "Utilitari", "model": "RV_CarMini60", "tank": 30.0, "per_100_km": 10.0,
		"trunk": 60.0, "speed": 50.0,
		"found": {"place": "raso", "position": Vector3(73.0, 0.02, 28.9), "yaw": PI * 0.5, "litres": 10.0}},
	MOTO: {"name": "Moto amb sidecar", "model": "RV_MotorcycleSidecar", "tank": 18.0, "per_100_km": 5.0,
		"trunk": 40.0, "speed": 55.0, "found": {"place": "caos_arrabal", "litres": 6.0}},
	PICKUP: {"name": "Camioneta", "model": "RV_PickupOld", "tank": 60.0, "per_100_km": 15.0,
		"trunk": 250.0, "speed": 45.0,
		"found": {"place": "granada", "position": Vector3(-19.0, 0.02, 47.2), "yaw": PI * 0.5, "litres": 12.0,
			"dialogue": "camioneta_granada"}},
	FURGONETA: {"name": "Furgoneta de repartiment", "model": "RV_VanDelivery", "tank": 70.0, "per_100_km": 16.0,
		"trunk": 450.0, "speed": 45.0, "found": {"place": "caos_arrabal", "litres": 30.0}},
	BERLINA: {"name": "Berlina oficial", "model": "RV_CarLimoDeco", "tank": 80.0, "per_100_km": 20.0,
		"trunk": 120.0, "speed": 65.0, "found": {"place": "raso", "litres": 40.0}},
	CAMIO: {"name": "Camió militar", "model": "RV_TruckMilitary", "tank": 150.0, "per_100_km": 30.0,
		"trunk": 900.0, "speed": 40.0,
		"found": {"place": "m_zero", "position": Vector3(23.0, 0.02, 56.0), "yaw": 0.0, "litres": 30.0,
			"dialogue": "camio_m_zero"}},
}

const FUEL_ID := &"combustible"


static func has(id: StringName) -> bool:
	return TYPES.has(id)


static func display_name(id: StringName) -> String:
	return String((TYPES.get(id, {}) as Dictionary).get("name", ""))


static func litres_for(id: StringName, km: float) -> float:
	return km * float(TYPES[id]["per_100_km"]) / 100.0


static func range_km(id: StringName, litres: float) -> int:
	return floori(litres * 100.0 / float(TYPES[id]["per_100_km"]))

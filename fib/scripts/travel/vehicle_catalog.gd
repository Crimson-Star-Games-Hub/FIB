class_name VehicleCatalog
extends RefCounted
## Taula de vehicles. Un vehicle nou és una fila: model del kit de reserva, dipòsit (L), consum (L cada
## 100 km), maleter (kg), velocitat de creuer (km/h) i `found`, on és quan el jugador l'aconsegueix.

const UTILITARI := &"utilitari"

const TYPES := {
	UTILITARI: {"name": "Utilitari", "model": "RV_CarMini60", "tank": 30.0, "per_100_km": 10.0,
		"trunk": 60.0, "speed": 50.0,
		"found": {"place": "raso", "position": Vector3(73.0, 0.02, 28.9), "yaw": PI * 0.5, "litres": 10.0}},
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

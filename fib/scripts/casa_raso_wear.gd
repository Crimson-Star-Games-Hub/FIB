class_name CasaRasoWear
extends RefCounted
## Perfils de desgast de les **sis cases dels veïns d'El Raso**.
##
## Cada casa té un grau de brutícia i unes peces gastades o trencades pròpies
## (taula, cuina, sofà, nevera, cadira a terra, ampolla trencada i danys de
## paret) perquè no totes sis tinguin exactament el mateix aspecte. La closca
## (`casa_raso_shell.gd`) fa servir `level`, `damp` i els comptadors de danys;
## el mobiliari (`casa_raso_props.gd`) tria les variants `*_worn` o `*_dirty`.

const DEFAULT_PROFILE := {
	"level": 0.5, "damp": false, "table_worn": false, "stove_dirty": false,
	"sofa_worn": false, "base_worn": false, "fridge_broken": false,
	"chair_broken": false, "bottle_broken": false,
	"peels": 1, "cracks": 1, "bricks": 0, "molds": 0, "rubble": 0,
}

const PROFILES := {
	"remedios": {
		"level": 0.72, "damp": false, "table_worn": true, "stove_dirty": false,
		"sofa_worn": true, "base_worn": false, "fridge_broken": false,
		"chair_broken": false, "bottle_broken": false,
		"peels": 2, "cracks": 2, "bricks": 0, "molds": 0, "rubble": 1,
	},
	"gabriel": {
		"level": 0.42, "damp": false, "table_worn": false, "stove_dirty": true,
		"sofa_worn": false, "base_worn": false, "fridge_broken": false,
		"chair_broken": true, "bottle_broken": true,
		"peels": 1, "cracks": 1, "bricks": 0, "molds": 0, "rubble": 0,
	},
	"roque": {
		"level": 0.90, "damp": true, "table_worn": true, "stove_dirty": true,
		"sofa_worn": true, "base_worn": true, "fridge_broken": false,
		"chair_broken": true, "bottle_broken": true,
		"peels": 2, "cracks": 2, "bricks": 1, "molds": 1, "rubble": 2,
	},
	"pilar": {
		"level": 0.32, "damp": false, "table_worn": false, "stove_dirty": false,
		"sofa_worn": false, "base_worn": false, "fridge_broken": false,
		"chair_broken": false, "bottle_broken": false,
		"peels": 1, "cracks": 1, "bricks": 0, "molds": 0, "rubble": 0,
	},
	"tono": {
		"level": 0.86, "damp": true, "table_worn": true, "stove_dirty": true,
		"sofa_worn": true, "base_worn": true, "fridge_broken": true,
		"chair_broken": true, "bottle_broken": false,
		"peels": 2, "cracks": 2, "bricks": 1, "molds": 1, "rubble": 2,
	},
	"joaquin": {
		"level": 0.78, "damp": true, "table_worn": true, "stove_dirty": true,
		"sofa_worn": true, "base_worn": false, "fridge_broken": false,
		"chair_broken": false, "bottle_broken": true,
		"peels": 2, "cracks": 1, "bricks": 0, "molds": 2, "rubble": 1,
	},
}


static func profile(house_id: StringName) -> Dictionary:
	var found: Dictionary = PROFILES.get(String(house_id), DEFAULT_PROFILE)
	return found


static func flag(house_id: StringName, key: String) -> bool:
	return bool(profile(house_id).get(key, false))


static func level(house_id: StringName) -> float:
	return clampf(float(profile(house_id).get("level", 0.5)), 0.0, 1.0)


static func count(house_id: StringName, key: String) -> int:
	return int(profile(house_id).get(key, 0))

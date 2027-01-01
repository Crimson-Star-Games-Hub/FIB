extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: Hospital Universitari de Terrassa · Planta baixa (interior).
## El món surt de `scripts/ciutats/maqueta_hospital_universitari_interior.gd`.


func _init() -> void:
	_ciutat("hospital_universitari_interior", "Hospital Universitari de Terrassa · Planta baixa", &"hospital_universitari", {
		"primary": Color(0.62, 0.64, 0.58), "secondary": Color(0.66, 0.68, 0.62),
		"accent": Color(0.16, 0.36, 0.44), "light": Color(0.86, 0.94, 0.88),
		"glow": Color(0.70, 0.92, 0.74), "dark": Color(0.09, 0.11, 0.10),
	})
	weather_zone = ""
	ambience = &"interior"
	_planol([-14.0, 14.0, -12.0, 12.0], [
		_sala("Vestíbul i recepció", [-13.4, 13.4, 4.0, 11.4], "Recepció", "room", "Entrada de l'hospital: taulell, cadires d'espera i bàscula mèdica.", {"icon": "hospital"}),
		_sala("Consultes externes", [-13.4, -1.9, -3.4, 3.4], "Consultes", "room", "Exploracions i raigs X, a ponent del passadís."),
		_sala("Laboratori i farmàcia", [1.9, 13.4, -3.4, 3.4], "Laboratori", "room", "Laboratori, autoclau i farmàcia, a llevant del passadís."),
		_sala("Sala de llits A", [-13.4, -1.9, -11.4, -4.0], "Llits A", "room", "Sala de llits de ponent, amb les lliteres de campanya."),
		_sala("Sala de llits B", [1.9, 13.4, -11.4, -4.0], "Llits B", "room", "Sala de llits de llevant."),
		_sala("Passadís central", [-1.6, 1.6, -11.4, 4.0], "Passadís", "room", "Passadís que uneix el vestíbul amb les sales del fons."),
	], [])
	map["floors"] = ["PLANTA BAIXA"]
	visit_zones = [{"map": "hospital_universitari", "room": "Edifici principal"}]
	default_arrival = &"hospital_universitari_interior_from_exterior"
	people = "res://scripts/hospital_universitari_interior_spawner.gd"
	arrivals = {
		"hospital_universitari_interior_from_exterior": {"position": Vector3(0.0, 0.2, 8.0), "yaw": 0.0},
	}
	_portal(
		["hospital_universitari_interior", "hospital_universitari", -4.0, -35.4, "Hospital Universitari"],
		[0.0, 11.4, "Sortida a l'accés"])
	soundscape = {
		"loops": [
			["hum", "FluorescentsVestibul", Vector3(0.0, 5.0, 8.0), -19.0, 4.0, 26.0, []],
			["hum", "FluorescentsPassadis", Vector3(0.0, 5.0, -4.0), -20.0, 4.0, 24.0, []],
			["drip", "DegoteigLaboratori", Vector3(9.0, 1.0, -2.0), -21.0, 4.0, 20.0, []],
			["generator", "GrupDeFons", Vector3(0.0, 2.0, -11.0), -23.0, 4.0, 22.0, []],
			["water", "Canonades", Vector3(-9.0, 1.0, -9.0), -22.0, 4.0, 20.0, []],
		],
		"calls": [
			["cough", "TosSalaLlits", Vector3(5.0, 1.5, -9.0), -21.0, 4.0, 22.0, [], [30.0, 80.0], [0.95, 1.05]],
		],
	}
	ambient_life = {
		"seed": 4347, "wall_h": 6.0, "dust": 3, "steam": 0, "drips": 1, "lamps": 3,
		"lamp_kind": "cold", "cables": 0, "drawers": 0, "hum_lamps": true,
	}
	decals = {"seed": 4347, "wall_h": 6.0, "walls": 0, "floors": 0, "posters": [], "graffiti": 0, "blood": 0,
		"oil": 0.0, "damp": 0.0, "moss": 0.0, "rust": 0.0}
	dressing = {"seed": 4347, "papers": 2, "cables": 0, "weeds": 0, "tarps": 0, "drapes": 0, "panels": 0}
	light_shafts = [
		{"from": Vector3(0.0, 3.0, 11.6), "to": Vector3(0.0, 0.2, 8.5), "width": 1.6, "density": 0.01, "color": "light", "emission": 0.012},
	]

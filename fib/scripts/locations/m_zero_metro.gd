extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: M-Zero · El Metro. El món surt de `scripts/ciutats/maqueta_m_zero_metro.gd`.


func _init() -> void:
	_ciutat("m_zero_metro", "M-Zero · El Metro", &"m_zero", {
		"primary": Color(0.36, 0.32, 0.30), "secondary": Color(0.50, 0.32, 0.24),
		"accent": Color(0.62, 0.14, 0.10), "light": Color(1.00, 0.82, 0.62),
		"glow": Color(1.00, 0.46, 0.18), "dark": Color(0.06, 0.05, 0.045),
	})
	weather_zone = ""
	ambience = &"interior"
	light_projector = &"street"
	_planol([-42.0, 42.0, -9.0, 9.0], [
		_sala("Túnel Oeste", [-40.0, -16.4, -3.8, 3.8], "Túnel", "room", "Túnel per on s'hi entra.", {"icon": "gate"}),
		_sala("Andén Sur", [-16.0, 16.0, 4.1, 8.4], "Andén sur", "room", "Andana on acampen els penitents.", {"icon": "camp"}),
		_sala("Vías", [-16.0, 16.0, -3.7, 3.7], "Vías", "room", "La via, amb un forat al sostre."),
		_sala("Andén Norte", [-16.0, 16.0, -8.4, -4.1], "Andén norte", "room", "Andana del nord."),
		_sala("Túnel Este", [16.4, 40.0, -3.8, 3.8], "Derrumbe", "room", "Túnel que acaba en una esllavissada."),
	], [])
	map["floors"] = ["PLANTA ÚNICA"]
	visit_zones = [{"map": "m_zero", "room": "Boca de Metro"}]
	default_arrival = &"m_zero_metro_from_m_zero"
	arrivals = {
		"m_zero_metro_from_m_zero": {"position": Vector3(-36.4, 0.4, 1.0), "yaw": -PI * 0.5},
	}
	_portal(["m_zero_metro", "m_zero", 20.0, 45.8, "El Metro"], [-39.6, 0.0, "Sortida a la plaça"])
	soundscape = {
		"loops": [
			[&"fire", "FocCamp", Vector3(-4.6, 1.0, 0.2), -15.0, 5.0, 34.0, []],
			[&"drip", "DegoteigPonent", Vector3(-28.0, 3.0, 0.0), -17.0, 5.0, 34.0, []],
			[&"drip", "DegoteigLlevant", Vector3(28.0, 3.0, 0.0), -17.0, 5.0, 34.0, []],
			[&"wind", "VentForat", Vector3(7.5, 5.0, 0.5), -19.0, 5.0, 34.0, []],
			[&"crowd", "VeusPenitents", Vector3(2.0, 2.4, 5.8), -23.0, 5.0, 34.0, []],
		],
		"calls": [
			[&"chain", "CadenesAndana", Vector3(-8.0, 2.0, -5.8), -20.0, 5.0, 44.0, [], [20.0, 60.0], [0.9, 1.05]],
		],
	}
	ambient_life = {
		"seed": 4333, "wall_h": 5.4, "dust": 2, "steam": 0, "drips": 0, "lamps": 0,
		"lamp_kind": "warm", "cables": 0, "drawers": 0, "hum_lamps": false,
	}
	decals = {"seed": 4333, "wall_h": 5.4, "walls": 0, "floors": 0, "posters": [], "graffiti": 0, "blood": 0,
		"oil": 0.0, "damp": 0.0, "moss": 0.0, "rust": 0.0}
	dressing = {"seed": 4333, "papers": 0, "cables": 0, "weeds": 0, "tarps": 0, "drapes": 0, "panels": 0}
	light_shafts = [
		{"from": Vector3(7.5, 5.4, 0.5), "to": Vector3(7.0, 0.2, 0.0), "width": 3.4, "density": 0.01, "color": "light", "emission": 0.014},
	]

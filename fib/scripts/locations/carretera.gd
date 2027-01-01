extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: un tros de carretera a mig viatge. No és a cap mapa provincial: s'hi baixa des d'un
## esdeveniment del camí (`TravelEvents`) i el que hi ha surt de `scripts/travel/road/carretera_<id>.gd`.


func _init() -> void:
	_ciutat("carretera", "Carretera · A mig camí", &"", {
		"primary": Color(0.42, 0.35, 0.25), "secondary": Color(0.60, 0.53, 0.40),
		"accent": Color(0.55, 0.22, 0.12), "light": Color(1.00, 0.86, 0.66),
		"glow": Color(1.00, 0.62, 0.30), "dark": Color(0.06, 0.055, 0.045),
	})
	ambience = &"exterior"
	_planol([-31.0, 31.0, -72.0, 72.0], [
		_sala("Carretera", [-9.0, 9.0, -70.0, 70.0], "Carretera", "street", "Asfalt vell que ningú no ha tornat a refer."),
		_sala("Voral de ponent", [-31.0, -9.0, -70.0, 70.0], false, "terrain", "Mur de pedra seca i mates: s'hi pot passar ajupit."),
		_sala("Voral de llevant", [9.0, 31.0, -70.0, 70.0], false, "terrain", "Bancals abandonats a la dreta de la carretera."),
	], [])
	default_arrival = &"carretera"
	arrivals = {"carretera": {"position": Vector3(3.0, 0.2, 60.0), "yaw": 0.0}}
	soundscape = {
		"loops": [
			[&"wind", "VentCarretera", Vector3(0.0, 5.0, 0.0), -15.0, 14.0, 120.0, []],
			[&"birds", "OcellsBancal", Vector3(24.0, 4.0, 18.0), -19.0, 5.0, 40.0, [[6.0, 20.0]]],
			[&"crickets", "GrillsPonent", Vector3(-20.0, 0.6, -6.0), -18.0, 5.0, 40.0, [[20.0, 6.0]]],
			[&"crickets", "GrillsLlevant", Vector3(22.0, 0.6, 30.0), -19.0, 5.0, 40.0, [[20.0, 6.0]]],
		],
		"calls": [
			[&"raven", "CorbCarretera", Vector3(-26.0, 7.0, -30.0), -20.0, 7.0, 90.0, [[6.0, 20.0]], [25.0, 70.0], [0.9, 1.1]],
		],
	}
	_ambient(1951, [Vector3(0.0, 2.0, 40.0), Vector3(0.0, 2.0, -20.0)], [Vector3(-14.0, 0.8, 10.0)], [[-3.5, -70.0, 3.5, 70.0]])
	# Pols il·luminada al voral de llevant, on la carretera fa el revolt.
	light_shafts = [
		{"from": Vector3(14.0, 6.0, -26.0), "to": Vector3(14.0, 0.2, -23.0), "width": 6.0, "density": 0.007, "color": "light", "emission": 0.010},
	]
	puddles = [RoadTerrain.at(-1.8, 34.0, 0.01), RoadTerrain.at(1.4, 6.0, 0.01), RoadTerrain.at(-1.2, -32.0, 0.01)]

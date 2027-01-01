extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: M-Zero · La Monumental i Los Corrales. El món surt de `scripts/ciutats/maqueta_m_zero_monumental.gd`.

const MAP_BLOCKS: Array = [
	[-3.6, 3.6, -28.2, -18.7], [8.9, 15.1, 24.4, 29.6], [-18.1, -13.2, 33.9, 38.5], [15.2, 20.1, 34.5, 39.1],
	[-29.2, -18.6, 16.8, 27.4], [-31.8, -22.0, 26.8, 36.4], [-21.6, -16.8, 25.8, 31.5], [18.4, 24.8, 18.5, 24.7],
	[6.3, 11.7, 44.6, 48.9], [-48.9, -43.2, -46.3, -41.7], [-58.1, -53.9, -41.0, -36.5], [-53.5, -49.3, -46.0, -41.5],
	[-52.0, -45.1, 38.0, 50.2], [-46.0, -38.0, 7.9, 12.9], [-54.2, -46.2, 7.9, 12.9], [36.0, 44.0, -25.1, -20.1],
	[43.0, 56.9, 14.6, 29.4], [42.5, 49.6, 35.0, 45.0], [47.1, 52.1, 47.0, 55.0], [48.2, 51.9, 1.8, 8.9],
	[45.3, 54.8, -47.8, -39.3], [3.8, 19.6, -14.7, 1.7], [9.3, 25.7, -20.2, -4.4], [13.5, 27.9, -26.3, -13.4],
	[13.5, 27.9, -34.6, -21.7], [9.3, 25.7, -43.6, -27.8], [3.8, 19.6, -49.7, -33.3], [-2.3, 10.6, -51.9, -37.5],
	[-10.6, 2.3, -51.9, -37.5], [-19.6, -3.8, -49.7, -33.3], [-25.7, -9.3, -43.6, -27.8], [-27.9, -13.5, -34.6, -21.7],
	[-27.9, -13.5, -26.3, -13.4], [-25.7, -9.3, -20.2, -4.4], [-19.6, -3.8, -14.7, 1.7],
]


func _init() -> void:
	_ciutat("m_zero_monumental", "M-Zero · La Monumental i Los Corrales", &"m_zero", {
		"primary": Color(0.36, 0.32, 0.30), "secondary": Color(0.50, 0.32, 0.24),
		"accent": Color(0.62, 0.14, 0.10), "light": Color(1.00, 0.82, 0.62),
		"glow": Color(1.00, 0.46, 0.18), "dark": Color(0.06, 0.05, 0.045),
	})
	title = "LA MONUMENTAL"
	_planol([-63.0, 63.0, -59.0, 66.0], [
		_sala("Explanada", [-32.0, 30.0, 8.0, 66.0], "Explanada", "plaza", "Mercat i iurtes davant de la plaça de toros."),
		_sala("Puerta Grande", [-10.5, 10.5, -4.9, 6.1], "Puerta Grande", "building", "La porta gran de la Monumental.", {"icon": "gate", "reach": 2.0}),
		_sala("La Arena", [-13.6, 13.6, -37.6, -10.4], "La Arena", "plaza", "Arena on lluita el Gran Matador.", {"icon": "camp"}),
		_sala("Los Corrales", [-59.9, -32.1, -32.0, 0.0], "Los Corrales", "building", "Nau d'estació feta estable.", {"icon": "factory", "reach": 2.0}),
		_sala("Sala del Trono", [35.5, 44.5, -20.0, -4.0], "Trono", "building", "Sala del tron del Gran Matador.", {"icon": "palace", "reach": 2.0}),
		_sala("Presidio", [49.0, 56.0, -17.0, 10.0], "Presidio", "plaza", "Gàbies dels presoners."),
		_sala("Barrio de la Corrala", [42.5, 57.0, 14.6, 55.0], "La Corrala", "street", "Cases on viuen els de la Horda."),
	], MAP_BLOCKS)
	default_arrival = &"m_zero_monumental_from_m_zero"
	people = "res://scripts/m_zero_spawner.gd"
	quest_areas = [[&"arena_monumental", Vector3(0.0, 0.2, -24.0), 7.0]]
	arrivals = {
		"m_zero_monumental_from_m_zero": {"position": Vector3(0.0, 0.2, 57.0), "yaw": 0.0},
		"m_zero_monumental_from_metro": {"position": Vector3(24.0, 0.2, 53.4), "yaw": PI},
	}
	_portal(["m_zero_monumental", "m_zero", 45.6, 41.0, "La Monumental"], [0.0, 63.6, "Sortida a la Vía de los Trofeos"])
	soundscape = {
		"loops": [
			[&"crowd", "VeusArena", Vector3(0.0, 3.0, -24.0), -16.0, 5.0, 34.0, []],
			[&"fire", "FocArenaPonent", Vector3(-6.4, 1.0, -30.0), -15.0, 5.0, 34.0, []],
			[&"fire", "FocArenaLlevant", Vector3(6.4, 1.0, -30.0), -15.0, 5.0, 34.0, []],
			[&"market_chatter", "VeusExplanada", Vector3(-16.0, 1.8, 30.0), -19.0, 5.0, 34.0, [[7.0, 21.0]]],
			[&"machine", "ForjaCorrals", Vector3(-46.0, 2.0, -40.0), -16.0, 5.0, 34.0, []],
			[&"wind", "VentExplanada", Vector3(20.0, 5.0, 50.0), -19.0, 5.0, 34.0, []],
		],
		"calls": [
			[&"iron", "FerrosCorrals", Vector3(-46.0, 1.6, -16.0), -20.0, 5.0, 44.0, [], [20.0, 60.0], [0.9, 1.05]],
			[&"chain", "CadenesPresidio", Vector3(52.0, 1.6, -9.0), -20.0, 5.0, 44.0, [], [20.0, 60.0], [0.9, 1.05]],
		],
	}
	_ambient(4332, [Vector3(0.0, 2.6, 30.0), Vector3(0.0, 2.6, -24.0)], [Vector3(-50.0, 1.4, 30.0)], [[-28.0, 52.0, 28.0, 60.0]])
	light_shafts = [
		{"from": Vector3(-46.0, 9.0, -14.0), "to": Vector3(-46.0, 0.2, -14.0), "width": 5.0, "density": 0.01, "color": "light", "emission": 0.014},
	]
	puddles = [Vector3(-6.0, 0.05, 54.0), Vector3(10.0, 0.05, 55.0), Vector3(-20.0, 0.05, 52.0), Vector3(4.0, 0.05, 34.0)]

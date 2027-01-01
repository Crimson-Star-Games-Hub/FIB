extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: M-Zero · Vía de los Trofeos i Zona Cero. El món surt de `scripts/ciutats/maqueta_m_zero.gd`.

const MAP_BLOCKS: Array = [
	[-3.6, 3.6, 26.8, 36.3], [-21.7, -17.1, 48.5, 53.4], [-42.9, -29.0, 42.6, 57.4], [30.7, 35.7, 52.0, 60.0],
	[30.7, 35.7, 43.8, 51.8], [-32.2, -7.5, 19.8, 44.5], [-14.3, -9.0, 6.9, 15.1], [-14.3, -7.2, -5.2, 6.8],
	[-14.3, -9.3, -13.4, -5.4], [10.3, 25.9, 15.7, 36.7], [9.1, 14.3, 1.0, 13.0], [7.9, 15.0, -9.4, 0.6],
	[4.9, 9.3, -1.4, 3.4], [5.3, 10.7, -14.9, -10.6], [-34.4, -19.6, 0.7, 14.6], [-44.0, -36.0, 9.5, 14.5],
	[-32.0, -20.0, -11.3, -6.0], [-39.5, -35.3, -13.5, -9.0], [35.7, 42.6, 0.2, 12.4], [38.3, 42.9, -11.5, -5.8],
	[20.3, 27.7, -10.7, -3.1], [27.2, 37.5, -15.1, -4.7], [32.0, 36.2, 16.0, 20.8], [13.2, 21.2, -12.4, -7.1],
	[-2.2, 2.3, -49.3, -45.1], [5.9, 10.3, -48.2, -42.2], [-12.8, -6.9, -50.1, -42.2], [29.2, 49.3, -36.8, -16.5],
	[-46.1, -26.9, -43.7, -25.1], [28.4, 36.9, -50.4, -40.9], [-38.6, -29.3, -56.3, -48.7], [36.3, 41.6, -60.0, -48.0],
]


func _init() -> void:
	_ciutat("m_zero", "M-Zero · Vía de los Trofeos i Zona Cero", &"m_zero", {
		"primary": Color(0.36, 0.32, 0.30), "secondary": Color(0.50, 0.32, 0.24),
		"accent": Color(0.62, 0.14, 0.10), "light": Color(1.00, 0.82, 0.62),
		"glow": Color(1.00, 0.46, 0.18), "dark": Color(0.06, 0.05, 0.045),
	})
	title = "M-ZERO"
	_planol([-48.0, 48.0, -77.0, 63.0], [
		_sala("Plaza de la Independencia", [-29.0, 30.0, 40.0, 63.0], "Independencia", "plaza", "La plaça de la Puerta de Alcalá, per on s'entra a la capital de la Horda."),
		_sala("Puerta de Alcalá", [-13.7, 14.4, 45.3, 52.4], "Alcalá", "building", "La porta, coberta de trofeus.", {"icon": "gate", "reach": 2.0}),
		_sala("Boca de Metro", [17.7, 22.3, 41.9, 49.6], "Metro", "building", "Escala que baixa al metro.", {"icon": "gate", "reach": 2.0}),
		_sala("Vía de los Trofeos", [-9.0, 9.0, -14.0, 40.0], "Vía de los Trofeos", "street", "L'antiga Gran Vía, amb el botí de la Horda."),
		_sala("La Corrala", [-44.0, -14.3, -13.0, 19.0], "La Corrala", "plaza", "Pati de veïns i cuines de la Horda."),
		_sala("Corrales y Forjas", [15.0, 46.0, -15.0, 37.0], "Forjas", "plaza", "Iurtes, forges i estables.", {"icon": "factory"}),
		_sala("Paso de los Toros", [30.0, 48.0, 37.0, 43.8], false, "street", "Carrer cap a la Monumental.", {"icon": "gate"}),
		_sala("Zona Cero", [-24.0, 24.0, -68.0, -20.0], "Zona Cero", "plaza", "Cràter vitrificat on prediquen els penitents.", {"icon": "church"}),
	], MAP_BLOCKS)
	default_arrival = &"fast_travel_m_zero"
	quest_areas = [[&"zona_cero_penitencia", Vector3(0.0, 0.2, -40.0), 7.0]]
	caravan = {"position": Vector3(11.0, 0.05, 58.0), "yaw": PI * 0.5, "look": 6104}
	parking = {"position": Vector3(-7.0, 0.0, 57.0), "yaw": 0.0}
	parking_more = [[-11.0, 0.0, 57.0, 0.0], [-15.0, 0.0, 57.0, 0.0], [-19.0, 0.0, 57.0, 0.0]]
	arrivals = {
		"fast_travel_m_zero": {"position": Vector3(0.0, 0.2, 57.4), "yaw": 0.0},
		"m_zero_from_monumental": {"position": Vector3(41.6, 0.2, 41.0), "yaw": PI * 0.5},
		"m_zero_from_metro": {"position": Vector3(20.0, 0.2, 52.6), "yaw": PI},
	}
	_cami(0.0, 61.4)
	soundscape = {
		"loops": [
			[&"fire", "FocVia", Vector3(2.4, 1.0, -7.4), -13.0, 5.0, 34.0, []],
			[&"fire", "FocForja", Vector3(27.6, 1.2, 1.6), -14.0, 5.0, 34.0, []],
			[&"machine", "ForjaVagons", Vector3(38.6, 3.0, 6.4), -16.0, 5.0, 34.0, []],
			[&"crowd", "VeusHorda", Vector3(0.0, 1.8, 10.0), -18.0, 5.0, 34.0, []],
			[&"crowd", "VeusPenitents", Vector3(0.0, 1.8, -40.0), -20.0, 5.0, 34.0, []],
			[&"wind", "VentCrater", Vector3(0.0, 6.0, -50.0), -15.0, 5.0, 34.0, []],
			[&"radio", "RadioPlaca", Vector3(-19.6, 1.6, 50.6), -21.0, 5.0, 34.0, [[7.0, 21.0]]],
		],
		"calls": [
			[&"iron", "FerrosForja", Vector3(38.0, 1.6, 0.0), -20.0, 5.0, 44.0, [], [20.0, 60.0], [0.9, 1.05]],
			[&"bell", "CampanaPurgatorio", Vector3(-9.6, 6.0, -45.6), -20.0, 5.0, 44.0, [], [20.0, 60.0], [0.9, 1.05]],
			[&"dog", "GosCorrala", Vector3(-38.0, 0.8, 18.0), -20.0, 5.0, 44.0, [[19.0, 7.0]], [20.0, 60.0], [0.9, 1.05]],
		],
	}
	_ambient(4331, [Vector3(0.0, 2.6, 30.0), Vector3(0.0, 2.6, -44.0)], [Vector3(36.0, 1.4, 14.0)], [[-28.0, 53.0, 28.0, 58.0]])
	light_shafts = [
		{"from": Vector3(0.0, 12.0, 4.0), "to": Vector3(0.0, 0.2, 4.0), "width": 6.0, "density": 0.01, "color": "light", "emission": 0.014},
	]
	puddles = [Vector3(-4.0, 0.05, 57.0), Vector3(8.0, 0.05, 58.0), Vector3(-20.0, 0.05, 58.0), Vector3(26.0, 0.05, 56.0)]

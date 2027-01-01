extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: Granada · La Alhambra i el Albaicín, capital del Tecnat d'Al-Andalus.
## El món surt de `scripts/ciutats/maqueta_granada.gd`; les coordenades del plànol, també.

const ROOMS_Z := 65.0
const MAP_BLOCKS: Array = [
	[-46.5, -36.5, 37.1, 44.9], [-35.5, -12.7, 37.6, 44.9], [12.7, 27.9, 37.6, 44.9],
	[-28.5, -5.7, 53.6, 60.9], [13.7, 28.9, 53.6, 60.9], [-41.1, -30.0, 52.0, 63.5], [30.4, 41.5, 52.0, 63.5],
	[-17.8, -6.4, 24.5, 33.2], [-30.8, -19.4, 24.5, 33.2], [7.2, 18.6, 24.5, 33.2], [35.2, 46.6, 24.5, 33.2],
	[-21.1, -6.8, 6.0, 12.1], [6.1, 20.4, 6.0, 12.1], [-36.7, -22.4, 6.0, 12.1], [-47.3, -37.9, 6.5, 13.9],
	[-46.0, -42.1, -14.5, -11.6], [-28.2, -5.8, -14.5, -11.6], [5.8, 46.5, -14.5, -11.6],
	[46.5, 49.0, -62.6, -14.6], [-49.0, -46.5, -62.6, -14.6], [-48.0, 48.0, -65.0, -62.5],
	[-41.7, -37.7, -46.4, -30.4], [12.0, 36.0, -61.0, -57.0],
]


func _init() -> void:
	_ciutat("granada", "Granada · La Alhambra i el Albaicín", &"granada", {
		"primary": Color(0.62, 0.40, 0.28), "secondary": Color(0.82, 0.78, 0.70),
		"accent": Color(0.10, 0.42, 0.36), "light": Color(1.00, 0.88, 0.68),
		"glow": Color(1.00, 0.70, 0.40), "dark": Color(0.07, 0.06, 0.055),
	})
	title = "GRANADA"
	_planol([-49.0, 49.0, -65.0, 67.0], [
		_sala("Puerta del Sur", [-6.0, 6.0, 61.0, 67.0], "Puerta", "street", "Porta del sud, per on arriben els viatgers.", {"icon": "gate"}),
		_sala("Calle Mayor del Albaicín", [-46.5, 46.5, 45.0, 53.5], "El Albaicín", "street", "Carrer major del barri dels humans, amb repartiment i serveis."),
		_sala("Costanilla", [-46.5, 46.5, 33.2, 37.6], false, "street", "Carrer de les cases velles, al peu de la costa."),
		_sala("Lavadero", [5.3, 12.7, 39.1, 43.7], false, "building", "Safareig del barri.", {"reach": 2.0}),
		_sala("Baño Público", [30.9, 41.1, 36.8, 44.8], "Baño", "building", "Bany públic, amb torn per a tothom.", {"reach": 2.5}),
		_sala("Terraza de los Cármenes", [-49.0, 49.0, 12.1, 22.0], "Cármenes", "street", "Cases amb hort i jardí, a mitja costa."),
		_sala("Puerta entre Niveles", [-4.2, 4.2, 18.7, 21.4], false, "building", "Porta que separa el barri dels humans i el nivell dels mutants.", {"icon": "gate", "reach": 2.0}),
		_sala("Terraza del Generalife", [-49.0, 49.0, -9.8, 6.0], "Generalife", "plaza", "Jardins i hivernacles dels mutants."),
		_sala("Puerta de la Justicia", [-5.8, 5.8, -19.0, -10.1], "Justicia", "building", "Porta de la muralla de la Alhambra.", {"icon": "gate", "reach": 2.0}),
		_sala("Torre de la Vela", [-42.1, -29.4, -25.7, -11.0], "La Vela", "building", "Torre de guaita, a ponent.", {"icon": "tower", "reach": 3.0}),
		_sala("Avenida de los Palacios", [-7.0, 7.0, -62.0, -19.0], "Avenida", "street", "Avinguda amb un canal que refrigera les màquines."),
		_sala("Consejo del Tecnat", [-20.2, -9.1, -29.8, -18.7], "Consejo", "building", "Sala on es reuneix el Consell del Tecnat.", {"icon": "town_hall", "reach": 2.0}),
		_sala("Patio de los Leones", [-21.8, -7.4, -54.2, -33.8], "Leones", "building", "Pati de la font, al cor dels palaus.", {"icon": "palace", "reach": 2.0}),
		_sala("Patio de los Arrayanes", [-37.7, -24.0, -47.5, -30.0], false, "plaza", "Pati de la bassa, davant de la torre de Comares."),
		_sala("Torre de Comares", [-37.0, -25.0, -60.5, -48.0], "Comares", "building", "La torre més alta dels palaus.", {"icon": "tower", "reach": 3.0}),
		_sala("Palacio de Carlos V", [8.6, 40.6, -54.6, -22.6], "Carlos V", "building", "Palau amb pati rodó, on el Tecnat té el seu laboratori.", {"icon": "palace", "reach": 2.0}),
		_sala("Raíl de Cápsulas", [40.6, 46.5, -62.0, -15.0], false, "street", "Rail de càpsules de transport, arran de muralla."),
	], MAP_BLOCKS)
	default_arrival = &"fast_travel_granada"
	caravan = {"position": Vector3(12.6, 0.05, 51.1), "yaw": PI, "look": 6101}
	people = "res://scripts/granada_spawner.gd"
	parking = {"position": Vector3(5.0, 0.0, 58.0), "yaw": 0.0}
	parking_more = [[9.0, 0.0, 61.5, 0.0], [15.0, 0.0, 62.0, 90.0], [-9.5, 0.0, 62.0, 90.0]]
	arrivals = {
		"fast_travel_granada": {"position": Vector3(0.0, 0.2, 61.5), "yaw": 0.0},
		"granada_from_vega": {"position": Vector3(-43.0, 0.2, 48.0), "yaw": -PI * 0.5},
		"granada_from_sacromonte": {"position": Vector3(43.0, 0.2, 48.0), "yaw": PI * 0.5},
	}
	_cami(0.0, 65.5)
	soundscape = {
		"loops": [
			[&"fountain", "FontLeones", Vector3(-14.6, 7.4, -44.0), -13.0, 3.5, 26.0, []],
			[&"fountain", "BassaArrayanes", Vector3(-31.0, 6.8, -38.4), -17.0, 3.0, 18.0, []],
			[&"fountain", "BassaGeneralife", Vector3(34.0, 4.8, -4.6), -16.0, 3.0, 20.0, []],
			[&"fountain", "AljibeCarrer", Vector3(-9.4, 0.8, 43.6), -18.0, 2.5, 14.0, []],
			[&"hum", "NodeAvinguda", Vector3(0.0, 7.6, -39.0), -17.0, 4.0, 26.0, []],
			[&"hum", "LaboratoriCarlosV", Vector3(24.6, 7.6, -38.6), -18.0, 5.0, 26.0, []],
			[&"crowd", "VeusCarrerMajor", Vector3(4.0, 1.8, 50.0), -19.0, 5.0, 32.0, [[7.0, 22.0]]],
			[&"birds", "OcellsCarmenes", Vector3(-24.0, 6.0, 14.0), -18.0, 5.0, 30.0, [[6.0, 20.0]]],
			[&"birds", "OcellsGeneralife", Vector3(22.0, 8.0, -3.0), -19.0, 5.0, 28.0, [[6.0, 20.0]]],
			[&"crickets", "GrillsTerrassa", Vector3(28.0, 2.6, 14.0), -19.0, 5.0, 30.0, [[20.0, 6.0]]],
		],
		"calls": [
			[&"hammer", "ObraAlbaicin", Vector3(34.0, 1.2, 35.0), -18.0, 4.0, 30.0, [[8.0, 18.0]], [9.0, 28.0], [0.9, 1.1]],
			[&"dog", "GosCarmenes", Vector3(-40.0, 2.6, 18.0), -23.0, 7.0, 60.0, [[19.0, 8.0]], [45.0, 120.0], [0.85, 1.0]],
		],
	}
	_ambient(4301, [Vector3(0.0, 3.0, 49.0), Vector3(0.0, 9.0, -30.0), Vector3(24.6, 8.5, -38.6)],
		[Vector3(-13.6, 3.2, 16.0), Vector3(34.0, 5.2, -4.6)], [[-46.0, 45.0, 46.0, 53.0]])
	light_shafts = [
		{"from": Vector3(24.6, 15.0, -38.6), "to": Vector3(24.6, 6.4, -38.6), "width": 7.0, "density": 0.008, "color": "light", "emission": 0.012},
	]
	focal_lights = [
		{"name": "FocalPortaJusticia", "pos": Vector3(0.0, 11.0, -3.0), "target": Vector3(0.0, 11.0, -10.0), "color": "glow", "energy": 1.3, "range": 18.0, "angle": 46.0, "projector": &"deco", "volumetric": 0.8},
	]
	puddles = [Vector3(-8.0, 0.05, 48.0), Vector3(16.0, 0.05, 50.0), Vector3(-24.0, 0.05, 35.4), Vector3(22.0, 0.05, 35.6)]

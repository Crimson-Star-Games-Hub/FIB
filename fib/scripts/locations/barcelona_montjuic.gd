extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: Barcelona · Montjuïc. El món surt de `scripts/ciutats/maqueta_barcelona_montjuic.gd`.

const MAP_BLOCKS: Array = [
	[-12.3, -7.7, 37.1, 42.3], [-36.1, -31.8, 47.9, 52.1], [6.2, 11.3, -24.2, -19.8], [13.4, 18.5, -22.0, -17.9],
	[20.5, 26.8, -25.7, -18.4], [-26.2, -13.1, -23.9, -17.5], [-26.2, -13.1, -32.9, -26.5], [-26.2, -13.1, -41.9, -35.5],
	[-9.1, -0.1, -43.4, -38.6],
]


func _init() -> void:
	_ciutat("barcelona_montjuic", "Barcelona · Montjuïc", &"barcelona", {
		"primary": Color(0.52, 0.46, 0.38), "secondary": Color(0.66, 0.54, 0.40),
		"accent": Color(0.16, 0.36, 0.44), "light": Color(1.00, 0.90, 0.74),
		"glow": Color(1.00, 0.76, 0.46), "dark": Color(0.06, 0.055, 0.05),
	})
	_planol([-49.0, 49.0, -59.0, 66.0], [
		_sala("Jardins Morts", [-48.0, 48.0, 22.0, 66.0], "Jardins", "plaza", "Jardins secs i control de la Confederació."),
		_sala("Control de Montjuïc", [-4.0, 4.2, 41.2, 45.8], "Control", "building", "Control de la pujada al castell.", {"icon": "gate", "reach": 2.0}),
		_sala("Torre del Telefèric", [31.2, 45.4, 42.8, 53.3], "Telefèric", "building", "Torre del telefèric del port.", {"icon": "tower", "reach": 2.0}),
		_sala("Mirador", [-48.0, 48.0, 2.0, 22.0], "Mirador", "plaza", "Terrassa amb vistes a la ciutat i al port."),
		_sala("Porta del Castell", [-5.0, 5.0, -14.2, 2.0], "Porta", "street", "Pont i porta del castell.", {"icon": "gate"}),
		_sala("Pati d'Armes", [-30.0, 30.0, -46.0, -14.2], "Pati d'armes", "plaza", "Pati del castell, amb la guarnició.", {"icon": "camp"}),
	], MAP_BLOCKS)
	default_arrival = &"barcelona_montjuic_from_barcelona"
	people = "res://scripts/barcelona_montjuic_spawner.gd"
	quest_areas = [[&"montjuic_control", Vector3(0.0, 0.2, 43.0), 5.0],
		[&"torre_telefonic", Vector3(38.0, 0.2, 48.0), 5.0]]
	arrivals = {
		"barcelona_montjuic_from_barcelona": {"position": Vector3(0.0, 0.2, 58.6), "yaw": 0.0},
	}
	_portal(["barcelona_montjuic", "barcelona", -53.0, 5.0, "Montjuïc"], [0.0, 63.4, "Sortida a l'Eixample"])
	soundscape = {
		"loops": [
			[&"wind", "VentMirador", Vector3(0.0, 6.0, 12.0), -15.0, 5.0, 34.0, []],
			[&"wind", "VentMuralla", Vector3(-30.0, 12.0, -30.0), -17.0, 5.0, 34.0, []],
			[&"generator", "TransformadorCastell", Vector3(16.0, 5.6, -20.0), -15.0, 5.0, 34.0, []],
			[&"radio", "RadioCastell", Vector3(9.0, 6.0, -23.0), -19.0, 5.0, 34.0, []],
			[&"fountain", "FontMirador", Vector3(12.0, 3.0, 14.0), -17.0, 5.0, 34.0, []],
			[&"crickets", "GrillsJardins", Vector3(-30.0, 1.0, 36.0), -18.0, 5.0, 34.0, [[19.0, 7.0]]],
		],
		"calls": [
			[&"raven", "CorbMuralla", Vector3(20.0, 13.0, -12.0), -20.0, 5.0, 44.0, [[7.0, 21.0]], [20.0, 60.0], [0.9, 1.05]],
			[&"dog", "GosCastell", Vector3(-20.0, 5.0, -34.0), -20.0, 5.0, 44.0, [[19.0, 7.0]], [20.0, 60.0], [0.9, 1.05]],
		],
	}
	_ambient(4344, [Vector3(0.0, 2.4, 52.0), Vector3(0.0, 6.4, -28.0)], [Vector3(-30.0, 1.4, 38.0)], [[-12.0, 46.5, 12.0, 58.0]])
	light_shafts = [
		{"from": Vector3(0.0, 8.0, -12.2), "to": Vector3(0.0, 4.4, -12.2), "width": 2.6, "density": 0.01, "color": "light", "emission": 0.014},
	]
	puddles = [Vector3(5.0, 0.05, 56.0), Vector3(-6.0, 0.05, 48.0), Vector3(9.0, 0.05, 38.0), Vector3(-8.0, 0.05, 36.0)]

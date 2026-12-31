extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: Barcelona · La Ciutat Vella. El món surt de `scripts/ciutats/maqueta_barcelona_vella.gd`.

const MAP_BLOCKS: Array = [
	[4.9, 16.4, 45.2, 55.6], [-16.3, -4.8, 45.2, 55.6], [4.6, 16.1, 32.6, 43.0], [-16.2, -4.7, 32.6, 43.0],
	[-31.2, -20.8, 19.2, 30.7], [-31.2, -20.8, 6.8, 18.3], [10.6, 16.5, 9.1, 15.0], [-6.0, 6.0, -27.1, -18.9],
	[-3.6, 3.6, -37.6, -30.4], [28.9, 35.2, 33.9, 39.2], [34.7, 42.5, 43.4, 50.5], [15.7, 27.2, -28.2, -17.8],
	[36.9, 48.4, -29.2, -18.8], [15.7, 27.2, -41.2, -30.8], [27.9, 39.4, -41.2, -30.8], [-30.8, -19.3, -7.2, 3.2],
	[-42.8, -31.3, -7.2, 3.2], [-30.7, -19.2, -30.8, -20.4], [-42.7, -31.2, -30.8, -20.4], [23.8, 40.2, 21.8, 28.2],
	[23.8, 40.2, 15.8, 22.2], [23.8, 40.2, 9.8, 16.2], [23.8, 40.2, 3.8, 10.2], [23.8, 40.2, -2.2, 4.2],
	[23.8, 40.2, -8.2, -1.8], [23.7, 28.5, 49.6, 60.4], [28.4, 33.3, 49.6, 60.4], [33.1, 38.0, 49.6, 60.4],
	[37.8, 42.6, 49.6, 60.4], [42.5, 47.3, 49.6, 60.4], [47.2, 52.0, 49.6, 60.4], [-29.4, -18.6, 32.0, 36.9],
	[-29.4, -18.6, 36.8, 41.6], [-29.4, -18.6, 41.5, 46.3], [-29.4, -18.6, 46.1, 51.0], [-29.4, -18.6, 50.8, 55.7],
	[42.6, 53.4, 25.7, 30.5], [42.6, 53.4, 21.0, 25.8], [42.6, 53.4, 16.3, 21.1], [42.6, 53.4, 11.6, 16.5],
	[42.6, 53.4, 6.9, 11.8], [42.6, 53.4, 2.2, 7.0], [42.6, 53.4, -2.5, 2.4], [42.6, 53.4, -7.2, -2.3],
	[-47.4, -36.6, 6.5, 11.3], [-47.4, -36.6, 11.1, 16.0], [-47.4, -36.6, 15.9, 20.7], [-47.4, -36.6, 20.5, 25.4],
	[-47.4, -36.6, 25.3, 30.1],
]


func _init() -> void:
	_ciutat("barcelona_vella", "Barcelona · La Ciutat Vella", &"barcelona", {
		"primary": Color(0.52, 0.46, 0.38), "secondary": Color(0.66, 0.54, 0.40),
		"accent": Color(0.16, 0.36, 0.44), "light": Color(1.00, 0.90, 0.74),
		"glow": Color(1.00, 0.76, 0.46), "dark": Color(0.06, 0.055, 0.05),
	})
	_planol([-55.0, 55.0, -45.0, 67.0], [
		_sala("Carreró Cobert", [-4.6, 4.6, 30.8, 55.3], "Carreró", "street", "Carreró estret i cobert."),
		_sala("Portal de la Ciutat Vella", [-24.0, 24.0, 56.0, 67.0], false, "street", "Entrada des de l'Eixample.", {"icon": "gate"}),
		_sala("Plaça de Santa Maria", [-18.0, 22.0, 4.0, 31.0], "Plaça de Santa Maria", "plaza", "Plaça davant de l'església."),
		_sala("Santa Maria del Mar", [-10.7, 10.7, -5.4, 3.2], "Santa Maria", "building", "Façana de l'església.", {"icon": "church", "reach": 2.0}),
		_sala("Nau Ensorrada", [-11.5, 11.5, -39.5, -5.4], "La nau", "plaza", "La nau sense sostre, feta hort i mercat."),
		_sala("Mercat del Born", [23.8, 40.2, -8.2, 28.2], "El Born", "market", "Mercat de ferro del Sindicat.", {"icon": "market"}),
		_sala("Casino del Sindicat", [27.8, 36.2, -26.7, -13.6], "Casino", "building", "Casino modernista del Sindicat Comercial.", {"icon": "palace", "reach": 2.0}),
		_sala("Carrerons de Ponent", [-45.0, -15.0, -18.5, -8.5], "Carrerons", "street", "Carrerons coberts, de nit molt foscos."),
	], MAP_BLOCKS)
	default_arrival = &"barcelona_vella_from_barcelona"
	arrivals = {
		"barcelona_vella_from_metro": {"position": Vector3(-15.5, 0.2, 15.2), "yaw": -PI * 0.5},
		"barcelona_vella_from_barcelona": {"position": Vector3(0.0, 0.2, 60.0), "yaw": 0.0},
	}
	_portal(["barcelona_vella", "barcelona", 52.8, 0.0, "La Ciutat Vella"], [0.0, 65.0, "Sortida a l'Eixample"])
	soundscape = {
		"loops": [
			[&"fountain", "FontSantaMaria", Vector3(-10.0, 1.0, 20.0), -16.0, 5.0, 34.0, []],
			[&"market_chatter", "VeusBorn", Vector3(32.0, 1.8, 10.0), -17.0, 5.0, 34.0, [[7.0, 21.0]]],
			[&"radio", "RadioCasino", Vector3(32.0, 2.4, -18.0), -18.0, 5.0, 34.0, [[17.0, 3.0]]],
			[&"crowd", "VeusNau", Vector3(0.0, 1.8, -23.0), -20.0, 5.0, 34.0, [[7.0, 21.0]]],
			[&"pigeons", "ColomsSantaMaria", Vector3(0.0, 10.0, 4.0), -17.0, 5.0, 34.0, [[7.0, 21.0]]],
			[&"drip", "DegoteigCarrero", Vector3(0.0, 3.0, 43.0), -19.0, 5.0, 34.0, []],
		],
		"calls": [
			[&"bell", "CampanaSantaMaria", Vector3(0.0, 20.0, 0.0), -20.0, 5.0, 44.0, [[7.0, 21.0]], [20.0, 60.0], [0.9, 1.05]],
			[&"cloth", "RobaCarrerons", Vector3(-24.0, 5.0, -13.0), -20.0, 5.0, 44.0, [[7.0, 21.0]], [20.0, 60.0], [0.9, 1.05]],
		],
	}
	_ambient(4342, [Vector3(0.0, 2.4, 18.0), Vector3(32.0, 2.4, 10.0)], [Vector3(0.0, 1.4, -12.0)], [[-16.0, 8.0, 18.0, 28.0]])
	light_shafts = [
		{"from": Vector3(32.0, 9.0, 10.0), "to": Vector3(32.0, 0.2, 10.0), "width": 5.0, "density": 0.01, "color": "light", "emission": 0.014},
	]
	puddles = [Vector3(-3.0, 0.05, 26.0), Vector3(6.0, 0.05, 28.0), Vector3(-14.0, 0.05, 28.0), Vector3(0.0, 0.05, 58.0)]

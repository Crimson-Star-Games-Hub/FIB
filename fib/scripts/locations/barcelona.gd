extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: Barcelona · L'Eixample. El món surt de `scripts/ciutats/maqueta_barcelona.gd`.

const MAP_BLOCKS: Array = [
	[-22.1, -9.1, -22.1, -9.1], [9.1, 22.1, -22.1, -9.1], [-21.9, -7.4, 6.5, 21.1], [9.1, 22.1, 9.1, 22.1],
	[-2.1, 2.1, -2.1, 2.2], [-14.0, -9.1, -26.0, -18.0], [-14.0, -8.9, -38.1, -25.9], [-14.0, -9.1, -46.0, -38.0],
	[-14.0, -9.1, -54.0, -46.0], [-14.0, -9.1, 18.0, 26.0], [-14.0, -9.1, 26.0, 34.0], [-23.1, -9.0, 34.0, 44.4],
	[-14.0, -9.1, 44.4, 52.4], [9.1, 14.0, -26.0, -18.0], [8.9, 14.0, -38.1, -25.9], [9.1, 14.0, -46.0, -38.0],
	[9.1, 14.0, -54.0, -46.0], [9.1, 14.0, 18.0, 26.0], [8.9, 14.0, 25.9, 38.1], [9.1, 14.0, 38.0, 46.0],
	[9.1, 14.0, 46.0, 54.0], [-26.0, -18.0, -14.0, -9.1], [-30.0, -26.0, -14.0, -9.4], [-38.0, -30.0, -14.0, -9.1],
	[-50.1, -37.9, -14.0, -8.9], [42.0, 50.0, -14.0, -9.1], [-26.0, -18.0, 9.1, 14.0], [-38.1, -25.9, 8.9, 14.0],
	[-46.0, -38.0, 9.1, 14.0], [-54.0, -46.0, 9.1, 14.0], [18.0, 26.0, 9.1, 14.0], [25.9, 38.1, 8.9, 14.0],
	[38.0, 46.0, 9.1, 14.0], [46.0, 54.0, 9.1, 14.0], [-48.9, -42.5, -8.5, 4.6], [29.3, 34.7, 5.5, 9.0],
	[38.7, 44.0, -4.6, 1.8], [-49.6, -39.5, -43.7, -33.6], [-34.0, -22.0, -28.1, -19.9], [27.9, 36.1, -72.0, -60.0],
	[29.3, 34.6, -83.2, -76.8], [21.1, 27.7, -60.9, -56.0], [-26.9, -21.0, -61.5, -55.6], [-19.8, -14.0, -44.0, -35.6],
	[-19.8, -14.0, -36.0, -27.6], [-19.8, -14.0, -28.0, -19.6], [-54.0, -48.2, -44.4, -36.0], [-54.0, -48.2, -36.4, -28.0],
	[-54.0, -48.2, -28.4, -20.0], [-42.0, -33.6, -48.0, -42.2], [-34.0, -25.6, -48.0, -42.2], [-26.4, -18.0, -19.8, -14.0],
	[-46.4, -38.0, -19.8, -14.0], [-38.4, -30.0, -19.8, -14.0], [-50.0, -42.0, -52.9, -48.0], [-42.0, -34.0, -52.9, -48.0],
	[-34.0, -26.0, -52.9, -48.0], [-26.0, -18.0, -52.9, -48.0], [14.0, 22.0, -52.9, -48.0], [22.0, 30.0, -52.9, -48.0],
	[30.0, 38.0, -52.9, -48.0], [38.0, 46.0, -52.9, -48.0], [46.0, 54.0, -52.9, -48.0],
]


func _init() -> void:
	_ciutat("barcelona", "Barcelona · L'Eixample", &"barcelona", {
		"primary": Color(0.52, 0.46, 0.38), "secondary": Color(0.66, 0.54, 0.40),
		"accent": Color(0.16, 0.36, 0.44), "light": Color(1.00, 0.90, 0.74),
		"glow": Color(1.00, 0.76, 0.46), "dark": Color(0.06, 0.055, 0.05),
	})
	title = "BARCELONA"
	_planol([-55.0, 55.0, -99.0, 68.0], [
		_sala("Arc de Triomf", [-9.1, 9.1, 53.7, 60.3], "L'Arc", "building", "Arc de maó, a l'entrada del carrer gran.", {"icon": "gate", "reach": 2.0}),
		_sala("Carrer Gran", [-9.0, 9.0, -52.0, 68.0], "Carrer gran", "street", "Carrer de vint metres, de l'arc al temple."),
		_sala("Braç de la Confederació", [-55.0, -22.0, -9.0, 9.0], "Confederació", "street", "Control i racions de la Confederació.", {"icon": "gate"}),
		_sala("Braç del Sindicat", [22.0, 55.0, -9.0, 9.0], "Sindicat", "street", "Casino, canvi i caravanes del Sindicat Comercial.", {"icon": "market"}),
		_sala("Casa de les Onades", [18.8, 41.6, -25.1, -10.2], "Les Onades", "building", "Casa de pedra ondulada.", {"reach": 2.0}),
		_sala("Pati d'Illa", [-48.0, -20.0, -42.0, -20.0], "Pati d'illa", "plaza", "Horts i mercat a dins d'una illa de cases."),
		_sala("Temple Inacabat", [-18.6, 11.5, -94.4, -66.3], "El Temple", "building", "El temple que ningú no va acabar.", {"icon": "church", "reach": 2.0}),
		_sala("Plaça del Temple", [-54.0, 54.0, -99.0, -53.0], "Plaça del Temple", "plaza", "Plaça amb parades i una subhasta."),
	], MAP_BLOCKS)
	default_arrival = &"fast_travel_barcelona"
	caravan = {"position": Vector3(10.5, 0.05, 62.6), "yaw": PI * 0.5, "look": 6105}
	parking = {"position": Vector3(-6.0, -0.16, 62.5), "yaw": PI * 0.5}
	parking_more = [[-12.0, 0.0, 62.0, 0.0], [-16.0, 0.0, 62.0, 0.0]]
	arrivals = {
		"barcelona_from_metro": {"position": Vector3(4.0, 0.1, 39.0), "yaw": PI},
		"fast_travel_barcelona": {"position": Vector3(0.0, 0.1, 63.0), "yaw": 0.0},
		"barcelona_from_port": {"position": Vector3(0.0, 0.1, 63.0), "yaw": 0.0},
		"barcelona_from_montjuic": {"position": Vector3(-50.0, 0.1, 6.6), "yaw": -PI * 0.5},
		"barcelona_from_vella": {"position": Vector3(46.0, 0.1, 0.9), "yaw": PI * 0.5},
	}
	soundscape = {
		"loops": [
			[&"fountain", "FontCantonada", Vector3(-8.6, 1.0, -8.6), -17.0, 5.0, 34.0, []],
			[&"radio", "RadioCasino", Vector3(32.0, 2.4, 9.0), -19.0, 5.0, 34.0, [[17.0, 3.0]]],
			[&"crowd", "VeusSindicat", Vector3(32.0, 1.8, 0.0), -19.0, 5.0, 34.0, [[7.0, 21.0]]],
			[&"market_chatter", "VeusPati", Vector3(-28.0, 1.8, -24.0), -19.0, 5.0, 34.0, [[7.0, 21.0]]],
			[&"pigeons", "ColomsTemple", Vector3(0.0, 8.0, -62.0), -17.0, 5.0, 34.0, [[7.0, 21.0]]],
			[&"hum", "TransformadorControl", Vector3(-46.0, 2.0, -2.0), -20.0, 5.0, 34.0, []],
			[&"birds", "OcellsPati", Vector3(-36.0, 4.0, -36.0), -19.0, 5.0, 34.0, [[6.0, 20.0]]],
			[&"wind", "VentCarrer", Vector3(0.0, 8.0, 40.0), -20.0, 5.0, 34.0, []],
		],
		"calls": [
			[&"hammer", "ObraTemple", Vector3(0.0, 4.0, -70.0), -20.0, 5.0, 44.0, [[7.0, 21.0]], [20.0, 60.0], [0.9, 1.05]],
			[&"dog", "GosEixample", Vector3(40.0, 0.8, -60.0), -20.0, 5.0, 44.0, [[19.0, 7.0]], [20.0, 60.0], [0.9, 1.05]],
		],
	}
	_ambient(4341, [Vector3(0.0, 2.6, 20.0), Vector3(-32.0, 2.4, -30.0)], [Vector3(-34.0, 1.4, -36.0)], [[-5.0, 38.0, 5.0, 52.0]])
	light_shafts = [
		{"from": Vector3(0.0, 14.0, -30.0), "to": Vector3(0.0, 0.1, -30.0), "width": 6.0, "density": 0.01, "color": "light", "emission": 0.014},
	]
	puddles = [Vector3(3.0, -0.11, 48.0), Vector3(-3.0, -0.11, 20.0), Vector3(3.0, -0.11, -20.0), Vector3(-20.0, -0.11, 1.0)]

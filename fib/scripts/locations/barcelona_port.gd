extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: Barcelona · El Port. El món surt de `scripts/ciutats/maqueta_barcelona_port.gd`.

const MAP_BLOCKS: Array = [
	[-2.1, 2.1, -52.2, -47.9], [-2.1, 2.1, -38.2, -33.9], [-6.0, 6.0, -19.0, -7.0], [-3.2, 3.2, 35.3, 40.6],
	[12.9, 19.1, 0.3, 5.6], [-14.0, -9.1, -62.0, -54.0], [-14.0, -9.1, -54.0, -46.0], [-14.0, -9.1, -46.0, -38.0],
	[-14.0, -9.1, -38.0, -30.0], [9.1, 14.0, -62.0, -54.0], [9.1, 14.0, -54.0, -46.0], [9.1, 14.0, -46.0, -38.0],
	[9.1, 14.0, -38.0, -30.0], [-26.0, -18.0, -34.0, -29.1], [16.7, 21.5, -18.4, -7.6], [21.4, 26.3, -18.4, -7.6],
	[26.1, 30.9, -18.4, -7.6], [30.8, 35.6, -18.4, -7.6], [35.5, 40.3, -18.4, -7.6], [40.2, 45.0, -18.4, -7.6],
	[44.9, 49.7, -18.4, -7.6], [49.6, 54.4, -18.4, -7.6], [16.7, 21.5, -36.4, -25.6], [21.4, 26.3, -36.4, -25.6],
	[26.1, 30.9, -36.4, -25.6], [30.8, 35.6, -36.4, -25.6], [35.5, 40.3, -36.4, -25.6], [40.2, 45.0, -36.4, -25.6],
	[44.9, 49.7, -36.4, -25.6], [49.6, 54.4, -36.4, -25.6], [16.7, 21.5, -54.4, -43.6], [21.4, 26.3, -54.4, -43.6],
	[26.1, 30.9, -54.4, -43.6], [30.8, 35.6, -54.4, -43.6], [35.5, 40.3, -54.4, -43.6], [40.2, 45.0, -54.4, -43.6],
	[44.9, 49.7, -54.4, -43.6], [49.6, 54.4, -54.4, -43.6],
]


func _init() -> void:
	_ciutat("barcelona_port", "Barcelona · El Port", &"barcelona", {
		"primary": Color(0.52, 0.46, 0.38), "secondary": Color(0.66, 0.54, 0.40),
		"accent": Color(0.16, 0.36, 0.44), "light": Color(1.00, 0.90, 0.74),
		"glow": Color(1.00, 0.76, 0.46), "dark": Color(0.06, 0.055, 0.05),
	})
	_planol([-59.0, 59.0, -68.0, 49.0], [
		_sala("La Rambla", [-9.0, 9.0, -68.0, -24.0], "La Rambla", "street", "Passeig amb quioscos i plàtans morts."),
		_sala("La Barceloneta", [16.0, 55.0, -55.0, -7.0], "La Barceloneta", "street", "Tres fileres de cases estretes."),
		_sala("La Foneria", [-57.3, -34.7, -40.8, -28.9], "Foneria", "building", "Foneria de les tres xemeneies.", {"icon": "factory", "reach": 2.0}),
		_sala("Plaça de Colom", [-13.0, 13.0, -24.0, 8.0], "Colom", "plaza", "Plaça de la columna, davant del mar."),
		_sala("Magatzems del Port", [-56.3, -13.7, -14.8, -1.8], "Magatzems", "building", "Magatzems on el Sindicat guarda la mercaderia.", {"reach": 2.0}),
		_sala("Moll del Sindicat", [-6.0, 6.0, 8.0, 45.0], "El moll", "plaza", "Espigó amb gavarres; d'aquí surt el vaixell de Puerto Hundido.", {"icon": "market"}),
		_sala("Torre del Telefèric", [38.2, 52.4, 20.8, 31.3], "Telefèric", "building", "Torre del telefèric, al dic.", {"icon": "tower", "reach": 2.0}),
	], MAP_BLOCKS)
	default_arrival = &"barcelona_port_from_barcelona"
	arrivals = {
		"barcelona_port_from_metro": {"position": Vector3(-11.8, 0.2, 3.0), "yaw": -PI * 0.5},
		"barcelona_port_from_barcelona": {"position": Vector3(0.0, 0.2, -61.0), "yaw": PI},
	}
	_portal(["barcelona_port", "barcelona", 0.0, 66.6, "El Port"], [0.0, -66.4, "Sortida a l'Eixample"])
	_portal(["dique_barcelona_port", "puerto_hundido_dique", -10.0, -17.0, "Vaixell de Barcelona"], [0.0, 43.0, "Vaixell a Puerto Hundido"])
	soundscape = {
		"loops": [
			[&"water", "AiguaMoll", Vector3(-9.0, -0.6, 24.0), -11.0, 5.0, 34.0, []],
			[&"water", "AiguaDic", Vector3(28.0, -0.6, 22.0), -11.0, 5.0, 34.0, []],
			[&"fountain", "FontRambla", Vector3(0.0, 1.0, -43.0), -17.0, 5.0, 34.0, []],
			[&"crowd", "VeusMoll", Vector3(0.0, 1.8, 2.0), -19.0, 5.0, 34.0, [[7.0, 21.0]]],
			[&"machine", "Foneria", Vector3(-46.0, 3.0, -36.0), -16.0, 5.0, 34.0, []],
			[&"pigeons", "ColomsRambla", Vector3(0.0, 6.0, -50.0), -18.0, 5.0, 34.0, [[7.0, 21.0]]],
			[&"wind", "VentMar", Vector3(20.0, 8.0, 36.0), -17.0, 5.0, 34.0, []],
		],
		"calls": [
			[&"hammer", "FeinaMagatzem", Vector3(-24.0, 2.0, -9.0), -20.0, 5.0, 44.0, [[7.0, 21.0]], [20.0, 60.0], [0.9, 1.05]],
			[&"iron", "FerrosFoneria", Vector3(-46.0, 2.0, -30.0), -20.0, 5.0, 44.0, [[7.0, 21.0]], [20.0, 60.0], [0.9, 1.05]],
		],
	}
	_ambient(4343, [Vector3(0.0, 2.6, -46.0), Vector3(0.0, 2.6, -4.0)], [Vector3(36.0, 1.4, -22.0)], [[-6.0, -28.0, 6.0, -21.0]])
	light_shafts = [
		{"from": Vector3(0.0, 12.0, -43.0), "to": Vector3(0.0, 0.2, -43.0), "width": 5.0, "density": 0.01, "color": "light", "emission": 0.014},
	]
	puddles = [Vector3(4.0, 0.05, -58.0), Vector3(-3.0, 0.05, -26.0), Vector3(8.0, 0.05, -2.0), Vector3(-8.0, 0.05, -20.0)]

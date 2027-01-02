extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: Zaragoza · La Aljafería. El món surt de `scripts/ciutats/maqueta_zaragoza_aljaferia.gd`.

const MAP_BLOCKS: Array = [
	[-26.2, -13.1, 3.1, 9.5], [-42.2, -29.1, 3.1, 9.5], [-26.2, -13.1, -5.5, 0.9], [-42.2, -29.1, -5.5, 0.9],
	[-26.2, -13.1, -14.1, -7.7], [-42.2, -29.1, -14.1, -7.7], [-26.2, -13.1, -22.7, -16.3], [-42.2, -29.1, -22.7, -16.3],
	[-26.2, -13.1, -31.3, -24.9], [-42.2, -29.1, -31.3, -24.9], [-26.2, -13.1, -39.9, -33.5], [-42.2, -29.1, -39.9, -33.5],
	[-49.0, -12.2, 20.5, 21.2], [12.2, 49.0, 20.5, 21.2], [-49.0, -4.0, 49.5, 50.2], [4.2, 49.0, 49.5, 50.2],
	[-22.9, -13.1, -52.2, -45.8], [40.9, 45.0, -40.5, -35.5], [39.8, 46.2, -51.7, -44.4], [21.2, 34.5, -52.5, -35.5],
	[-15.3, -10.7, 42.7, 47.9], [10.7, 15.3, 42.7, 47.9], [-47.3, -42.7, 14.1, 19.3], [42.7, 47.3, 14.1, 19.3],
]


func _init() -> void:
	_ciutat("zaragoza_aljaferia", "Zaragoza · La Aljafería", &"zaragoza", {
		"primary": Color(0.46, 0.47, 0.47), "secondary": Color(0.62, 0.48, 0.36),
		"accent": Color(0.14, 0.30, 0.46), "light": Color(0.92, 0.94, 0.98),
		"glow": Color(1.00, 0.84, 0.60), "dark": Color(0.05, 0.055, 0.06),
	})
	_planol([-50.0, 50.0, -58.0, 70.0], [
		_sala("Explanada", [-49.0, 49.0, 50.2, 70.0], "Explanada", "street", "Esplanada on fan cua els que no són ciutadans."),
		_sala("Control Exterior", [-4.0, 4.2, 47.2, 51.8], "Control", "building", "Control d'entrada a la caserna.", {"icon": "gate", "reach": 2.0}),
		_sala("Foso", [-49.0, 49.0, 24.0, 34.0], "Foso", "street", "Fossat eixut, amb un pont a l'eix."),
		_sala("Palacio de la Aljafería", [-12.0, 12.0, 14.1, 22.9], "Aljafería", "building", "El palau fortificat i la porta de ferradura.", {"icon": "palace", "reach": 2.0}),
		_sala("Torre del Trovador", [15.1, 22.9, 8.1, 15.9], false, "building", "Torre de maó de la caserna.", {"icon": "tower", "reach": 2.0}),
		_sala("Patio de Instrucción", [-10.0, 10.0, -30.0, 9.0], "Instrucción", "plaza", "Patis de formació, al mig de la quadrícula."),
		_sala("Barracones", [-42.2, -13.1, -39.9, 9.5], "Barracones", "building", "Dotze barracons iguals, tots a la mateixa distància.", {"reach": 2.0}),
		_sala("Comedor", [21.3, 32.4, -8.5, 6.5], "Comedor", "building", "Menjador de la tropa.", {"reach": 2.0}),
		_sala("Almacén de Raciones", [21.0, 32.9, -32.0, -13.5], "Almacén", "building", "Magatzem de racions, segellat i comptat.", {"reach": 2.0}),
		_sala("Bloque de Mando", [-8.5, 8.5, -47.3, -35.8], "Mando", "building", "Bloc de formigó dels comandaments.", {"icon": "town_hall", "reach": 2.0}),
	], MAP_BLOCKS)
	default_arrival = &"zaragoza_aljaferia_from_zaragoza"
	arrivals = {
		"zaragoza_aljaferia_from_zaragoza": {"position": Vector3(0.0, 0.2, 60.5), "yaw": 0.0},
		"zaragoza_aljaferia_cami": {"position": Vector3(-42.0, 0.2, 59.0), "yaw": -PI * 0.5},
	}
	_cami(-48.0, 59.0)
	# La parada i l'aparcament de Zaragoza mentre la Horda té la riba nord (`EbreFront.detour()`).
	caravan = {"position": Vector3(-32.5, 0.05, 63.0), "yaw": PI * 0.5, "look": 6102, "away": [],
		"here": EbreFront.detour, "truck": [Vector3(-29.0, 0.0, 63.2), 90.0]}
	parking = {"position": Vector3(32.0, 0.0, 56.0), "yaw": 0.0}
	parking_more = [[36.0, 0.0, 56.0, 0.0], [40.0, 0.0, 56.0, 0.0]]
	_portal(["zaragoza_aljaferia", "zaragoza", -66.0, 62.0, "La Aljafería"], [0.0, 66.5, "Sortida a la Ribera"])
	soundscape = {
		"loops": [
			[&"generator", "TransformadorCaserna", Vector3(43.0, 1.4, -38.0), -15.0, 4.0, 28.0, []],
			[&"machine", "GaratgeCaserna", Vector3(28.0, 2.0, -44.0), -17.0, 5.0, 28.0, [[7.0, 20.0]]],
			[&"crowd", "VeusCua", Vector3(16.0, 1.6, 59.0), -21.0, 5.0, 28.0, [[7.0, 20.0]]],
			[&"crowd", "VeusMenjador", Vector3(27.0, 1.8, -1.0), -20.0, 4.0, 22.0, [[7.0, 9.0], [13.0, 15.0], [20.0, 22.0]]],
			[&"radio", "RadioComandament", Vector3(0.0, 2.0, -35.0), -21.0, 3.0, 20.0, []],
			[&"wind", "VentFossat", Vector3(0.0, 4.0, 29.0), -20.0, 10.0, 60.0, []],
			[&"crickets", "GrillsFossat", Vector3(-24.0, -1.8, 29.0), -20.0, 6.0, 34.0, [[20.0, 6.0]]],
		],
		"calls": [
			[&"iron", "FerrosGaratge", Vector3(28.0, 1.6, -40.0), -18.0, 5.0, 36.0, [[7.0, 20.0]], [10.0, 30.0], [0.9, 1.1]],
			[&"dog", "GosCaserna", Vector3(-45.0, 0.8, 10.0), -23.0, 7.0, 60.0, [[19.0, 8.0]], [45.0, 120.0], [0.8, 0.92]],
		],
	}
	_ambient(4312, [Vector3(0.0, 2.4, 56.0), Vector3(0.0, 2.4, -8.0)], [Vector3(-20.0, 0.6, 29.0)], [[-46.0, 52.0, 46.0, 65.0]])
	light_shafts = [
		{"from": Vector3(0.0, 6.0, 18.6), "to": Vector3(0.0, 0.3, 18.6), "width": 2.6, "density": 0.01, "color": "light", "emission": 0.014},
	]
	puddles = [Vector3(-8.0, 0.05, 60.0), Vector3(10.0, 0.05, 40.0), Vector3(-11.5, 0.05, -12.0), Vector3(16.0, 0.05, -24.0)]

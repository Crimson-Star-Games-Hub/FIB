extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: Zaragoza · La Ribera, capital de la Confederació de l'Ebre.
## El món surt de `scripts/ciutats/maqueta_zaragoza.gd`; les coordenades del plànol, també.

const MAP_BLOCKS: Array = [
	[-34.1, -23.8, -65.7, -56.5], [16.2, 30.4, -68.4, -55.2], [-63.2, -50.1, -62.9, -56.5], [-63.2, -50.1, -70.9, -64.5], [33.7, 38.3, -69.3, -64.1],
	[-39.3, -17.1, -12.9, 1.3], [-36.6, -27.4, 27.4, 36.6], [27.4, 36.6, 27.4, 36.6], [-36.6, -27.4, 11.4, 20.6], [27.4, 36.6, 11.4, 20.6],
	[56.4, 67.4, -123.2, -110.8], [56.4, 67.4, -140.2, -127.8], [56.4, 68.8, 20.9, 36.3], [56.4, 68.8, 4.7, 20.1], [-59.1, -53.7, 24.0, 56.0],
	[13.5, 28.5, 79.2, 90.3], [31.0, 49.5, 78.1, 90.0], [54.3, 65.2, 76.4, 91.2], [-29.0, -12.2, 77.5, 90.8], [-42.9, -33.1, 79.8, 86.2],
	[-63.2, -52.3, 76.8, 91.6], [15.5, 32.5, 92.2, 103.7], [-32.5, -15.5, 92.2, 103.7], [38.8, 45.2, 93.7, 101.0], [-55.5, -48.5, 93.9, 99.8],
]


func _init() -> void:
	_ciutat("zaragoza", "Zaragoza · La Ribera", &"zaragoza", {
		"primary": Color(0.46, 0.47, 0.47), "secondary": Color(0.62, 0.48, 0.36),
		"accent": Color(0.14, 0.30, 0.46), "light": Color(0.92, 0.94, 0.98),
		"glow": Color(1.00, 0.84, 0.60), "dark": Color(0.05, 0.055, 0.06),
	})
	title = "ZARAGOZA"
	_planol([-70.0, 70.0, -150.0, 106.0], [
		_sala("Camino del Norte", [42.5, 49.5, -150.0, -91.0], "Camino del Norte", "street", "La carretera que baixa de Ciudad Caos."),
		_sala("Extramuros", [-70.0, 42.5, -150.0, -91.0], "Extramuros", "street", "L'erm de fora muralla, davant del mur nord."),
		_sala("Control Norte", [41.0, 51.0, -90.0, -69.0], "Control", "street", "Control d'entrada de la Confederació, per on arriben els viatgers.", {"icon": "gate"}),
		_sala("Orilla Izquierda", [-70.0, 70.0, -69.0, -52.0], "Orilla izquierda", "street", "Barracons, bombeig i aqüeducte."),
		_sala("Puente de Piedra", [39.1, 52.9, -52.0, 0.0], "Puente", "street", "El pont que creua l'Ebre cap al Pilar."),
		_sala("Presa y Esclusa", [-56.5, -39.4, -52.3, 0.0], "Presa", "building", "Assut i resclosa que donen aigua i llum a la ciutat.", {"icon": "factory", "reach": 3.0}),
		_sala("Paseo de la Ribera", [-70.0, 70.0, 1.3, 11.4], "Paseo de la Ribera", "street", "Passeig arran de riu."),
		_sala("Basílica del Pilar", [-28.6, 28.6, 11.4, 40.5], "El Pilar", "building", "La basílica, amb les quatre torres dempeus.", {"icon": "church", "reach": 2.0}),
		_sala("Torre Mudéjar", [-59.9, -52.1, 12.1, 19.9], false, "building", "Torre de maó, al cap de la muralla romana.", {"icon": "tower", "reach": 2.0}),
		_sala("Plaza del Pilar", [-53.0, 46.0, 41.0, 65.0], "Plaza del Pilar", "plaza", "La plaça on la Confederació forma, vota i reparteix."),
		_sala("Asamblea de la Confederación", [46.3, 68.3, 39.0, 66.9], "Asamblea", "building", "Seu de l'Assemblea de la Confederació de l'Ebre.", {"icon": "town_hall", "reach": 2.0}),
		_sala("Puerta de la Aljafería", [-70.0, -59.5, 57.0, 67.0], false, "street", "Porta de ponent, cap a la caserna.", {"icon": "gate"}),
		_sala("Pórticos", [-44.2, 44.2, 65.3, 75.1], false, "building", "Porxos amb els serveis de la plaça.", {"reach": 2.0}),
		_sala("Mercado Central", [-8.6, 8.6, 77.7, 102.3], "Mercado", "market", "Mercat de ferro, amb repartiment per torns.", {"icon": "market", "reach": 2.0}),
	], MAP_BLOCKS)
	default_arrival = &"fast_travel_zaragoza"
	people = "res://scripts/zaragoza_batalla_spawner.gd"
	caravan = {"position": Vector3(54.5, 5.05, -79.0), "yaw": PI * 0.5, "look": 6102,
		"here": EbreFront.north_open,
		"away": [["marxa_riba_armada", "marxa_riba_caigut"], ["escaramussa_armada", "escaramussa_guanyada"], ["batalla_presa_armada", "batalla_presa_resolta"]]}
	parking = {"position": Vector3(39.0, 5.0, -79.0), "yaw": 0.0}
	parking_more = [[35.0, 5.0, -79.0, 0.0], [31.0, 5.0, -79.0, 0.0]]
	arrivals = {
		"fast_travel_zaragoza": {"position": Vector3(46.0, 5.2, -80.0), "yaw": PI},
		"zaragoza_cami_nord": {"position": Vector3(46.0, 5.2, -136.5), "yaw": PI},
		"zaragoza_campament": {"position": Vector3(46.0, 5.2, -122.0), "yaw": PI},
		"zaragoza_from_aljaferia": {"position": Vector3(-60.0, 5.2, 62.0), "yaw": -PI * 0.5},
		"zaragoza_from_asamblea": {"position": Vector3(44.5, 5.2, 49.0), "yaw": 0.6},
	}
	_cami(46.0, -146.0)
	soundscape = {
		"loops": [
			[&"water", "AiguaAssut", Vector3(-48.0, 3.0, -20.0), -8.0, 8.0, 60.0, []],
			[&"water", "AiguaPont", Vector3(46.0, 2.0, -24.0), -16.0, 6.0, 36.0, []],
			[&"machine", "Turbines", Vector3(-28.0, 4.0, -6.0), -14.0, 6.0, 34.0, []],
			[&"machine", "Bombeig", Vector3(-30.0, 6.4, -61.0), -17.0, 4.0, 26.0, []],
			[&"generator", "TurbinaTaller", Vector3(-52.0, 6.4, 97.0), -17.0, 4.0, 28.0, []],
			[&"fountain", "FontPlacaPonent", Vector3(-12.0, 6.0, 52.0), -18.0, 2.5, 16.0, []],
			[&"fountain", "FontPlacaLlevant", Vector3(12.0, 6.0, 52.0), -18.0, 2.5, 16.0, []],
			[&"pigeons", "ColomsPilar", Vector3(0.0, 14.0, 41.0), -17.0, 6.0, 36.0, [[7.0, 20.0]]],
			[&"crowd", "VeusPlaca", Vector3(20.0, 6.8, 58.0), -20.0, 5.0, 30.0, [[7.0, 21.0]]],
			[&"market_chatter", "VeusMercat", Vector3(0.0, 6.8, 88.0), -18.0, 5.0, 28.0, [[7.0, 20.0]]],
			[&"wind", "VentRiu", Vector3(0.0, 10.0, -26.0), -20.0, 12.0, 70.0, []],
		],
		"calls": [
			[&"hammer", "FeinaTaller", Vector3(-20.6, 7.0, 84.0), -17.0, 5.0, 36.0, [[7.0, 19.0]], [8.0, 24.0], [0.9, 1.05]],
			[&"bell", "CampanaPilar", Vector3(32.0, 40.0, 32.0), -16.0, 20.0, 140.0, [[7.0, 22.0]], [180.0, 360.0], [0.72, 0.78]],
		],
	}
	_ambient(4311, [Vector3(0.0, 8.0, 52.0), Vector3(0.0, 8.0, 88.0), Vector3(46.0, 7.0, -60.0)],
		[Vector3(-11.0, 6.4, -66.0)], [[-50.0, 42.0, 34.0, 64.0]])
	light_shafts = [
		{"from": Vector3(0.0, 15.0, 90.0), "to": Vector3(0.0, 5.4, 90.0), "width": 6.0, "density": 0.008, "color": "light", "emission": 0.012},
	]
	focal_lights = [
		{"name": "FocalAsamblea", "pos": Vector3(41.0, 13.0, 53.0), "target": Vector3(50.0, 10.0, 53.0), "color": "glow", "energy": 1.3, "range": 18.0, "angle": 46.0, "projector": &"deco", "volumetric": 0.7},
	]
	puddles = [Vector3(-6.0, 5.05, 58.0), Vector3(24.0, 5.05, 50.0), Vector3(-20.0, 5.05, 6.0), Vector3(47.0, 5.05, -60.0)]

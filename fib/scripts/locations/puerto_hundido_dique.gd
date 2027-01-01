extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: Puerto Hundido · El Dique. El món surt de `scripts/ciutats/maqueta_puerto_hundido_dique.gd`.

const MAP_BLOCKS: Array = [
	[-6.3, -1.7, -48.9, -43.7], [-44.1, -33.8, -42.7, -33.5], [-44.1, -33.8, -52.0, -42.8], [-51.0, -45.9, -40.0, -35.9],
	[10.5, 16.8, -41.7, -34.4], [-23.5, -16.5, -49.1, -43.2], [-44.3, -31.7, -30.2, -17.8], [-30.3, -17.7, -30.2, -17.8],
	[7.7, 20.3, -30.2, -17.8], [21.7, 34.3, -30.2, -17.8], [35.7, 48.3, -30.2, -17.8], [-9.2, 17.6, 12.5, 19.5],
	[-30.3, -15.4, 6.9, 13.9], [32.7, 44.4, -12.6, 3.8], [-38.5, -28.7, 25.6, 34.1], [-28.1, -16.0, 22.0, 26.1],
	[-13.6, -5.6, 24.0, 28.0],
]


func _init() -> void:
	_ciutat("puerto_hundido_dique", "Puerto Hundido · El Dique", &"puerto_hundido", {
		"primary": Color(0.36, 0.46, 0.46), "secondary": Color(0.74, 0.62, 0.46),
		"accent": Color(0.12, 0.42, 0.48), "light": Color(1.00, 0.88, 0.70),
		"glow": Color(1.00, 0.74, 0.44), "dark": Color(0.05, 0.06, 0.065),
	})
	_planol([-54.0, 54.0, -68.0, 45.0], [
		_sala("Control del Dique", [1.8, 10.0, -68.0, -49.2], "Control", "street", "Control de la Confederació.", {"icon": "gate"}),
		_sala("Pati de Bombes", [-51.0, -16.0, -52.0, -33.0], "Bombes", "plaza", "Bombes i turbina que volen treure l'aigua de la ciutat.", {"icon": "factory"}),
		_sala("Barracons", [29.8, 42.9, -48.9, -33.5], "Barracons", "building", "Barracons de la guarnició.", {"reach": 2.0}),
		_sala("Tinglados", [-44.3, 48.3, -30.2, -17.8], "Tinglados", "street", "Magatzems oberts de ran de moll."),
		_sala("Vaixell Encallat", [-3.2, 26.7, -7.3, 7.7], "El vaixell", "building", "Un portacontenidors tombat al port.", {"reach": 3.0}),
		_sala("Mercat del Port", [-13.6, 36.0, 19.5, 28.0], "Mercat", "market", "Passeres amb parades i un hort flotant.", {"icon": "market"}),
		_sala("Far del Port", [36.9, 44.9, 18.0, 26.0], "Far", "building", "Far curt, a la bocana.", {"icon": "tower", "reach": 2.0}),
	], MAP_BLOCKS)
	default_arrival = &"puerto_hundido_dique_from_puerto_hundido"
	people = "res://scripts/puerto_dique_spawner.gd"
	quest_areas = [[&"dique_control", Vector3(5.9, 0.8, -58.0), 6.0]]
	arrivals = {
		"puerto_hundido_dique_from_puerto_hundido": {"position": Vector3(6.0, 0.8, -60.0), "yaw": PI},
		"puerto_hundido_dique_from_barcelona": {"position": Vector3(-10.0, 0.8, -19.0), "yaw": 0.0},
	}
	_portal(["puerto_hundido_dique", "puerto_hundido", 45.6, -48.0, "El Dique"], [6.0, -65.0, "Sortida al Cabanyal"])
	soundscape = {
		"loops": [
			[&"machine", "Bombes", Vector3(-40.0, 2.0, -42.0), -12.0, 5.0, 34.0, []],
			[&"generator", "TurbinaDique", Vector3(-20.0, 2.0, -46.0), -15.0, 5.0, 34.0, []],
			[&"water", "AiguaPort", Vector3(0.0, 0.6, 14.0), -11.0, 5.0, 34.0, []],
			[&"water", "AiguaBocana", Vector3(34.0, 0.6, 30.0), -11.0, 5.0, 34.0, []],
			[&"market_chatter", "VeusPort", Vector3(6.0, 1.8, 23.0), -20.0, 5.0, 34.0, [[7.0, 21.0]]],
			[&"wind", "VentPort", Vector3(20.0, 8.0, 34.0), -18.0, 5.0, 34.0, []],
		],
		"calls": [
			[&"hammer", "FeinaTinglados", Vector3(14.0, 2.0, -24.0), -20.0, 5.0, 44.0, [[7.0, 21.0]], [20.0, 60.0], [0.9, 1.05]],
			[&"raven", "CorbGrua", Vector3(4.0, 6.0, 16.0), -20.0, 5.0, 44.0, [[7.0, 21.0]], [20.0, 60.0], [0.9, 1.05]],
		],
	}
	_ambient(4323, [Vector3(6.0, 2.4, -44.0), Vector3(-10.0, 2.0, -20.0)], [Vector3(-42.0, 1.4, 8.0)], [[-50.0, -34.0, 50.0, -31.0]])
	light_shafts = [
		{"from": Vector3(14.0, 6.0, -24.0), "to": Vector3(14.0, 0.8, -24.0), "width": 4.0, "density": 0.01, "color": "light", "emission": 0.014},
	]
	puddles = [Vector3(0.0, 0.55, -34.0), Vector3(8.0, 0.55, -44.0), Vector3(-12.0, 0.55, -34.0), Vector3(25.0, 0.55, -40.5)]

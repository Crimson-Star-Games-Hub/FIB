extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: Barcelona · El Metro. El món surt de `scripts/ciutats/maqueta_barcelona_metro.gd`.


func _init() -> void:
	_ciutat("barcelona_metro", "Barcelona · El Metro", &"barcelona", {
		"primary": Color(0.40, 0.38, 0.34), "secondary": Color(0.52, 0.44, 0.34),
		"accent": Color(0.16, 0.40, 0.36), "light": Color(1.00, 0.86, 0.66),
		"glow": Color(1.00, 0.56, 0.26), "dark": Color(0.05, 0.05, 0.05),
	})
	weather_zone = ""
	ambience = &"interior"
	light_projector = &"street"
	_planol([-34.0, 75.0, -20.0, 130.0], [
		_sala("Estació de l'Arc de Triomf", [-15.0, 15.0, -7.2, 7.2], "Arc de Triomf", "room", "Estació de rajola crema i verda, sota el carrer gran de l'Eixample.", {"icon": "gate"}),
		_sala("Escala de l'Eixample", [-1.5, 1.5, -17.8, -7.2], false, "room", "Escala que puja a l'Eixample."),
		_sala("Ramal de l'Arc", [-31.0, -15.0, -3.7, 3.7], false, "room", "Túnel d'una altra línia, tapat per la runa."),
		_sala("Túnel de l'Arc", [15.0, 31.0, -3.7, 3.7], "Túnel", "room", "Via entre l'Arc de Triomf i Santa Maria."),
		_sala("Cambra de Manteniment", [16.4, 21.6, 4.0, 7.3], false, "room", "Cambra dels antics treballadors del metro."),
		_sala("Corba de Llevant", [31.0, 58.7, -3.7, 24.0], false, "room", "La via tomba cap al sud."),
		_sala("Cotxe Encallat", [51.3, 58.7, 24.0, 40.0], "Cotxe", "room", "Un cotxe de metro abandonat a mitja via."),
		_sala("Estació de Santa Maria", [47.8, 62.2, 40.0, 70.0], "Santa Maria", "room", "Estació de la Ciutat Vella, amb un campament buit.", {"icon": "camp"}),
		_sala("Escala de la Ciutat Vella", [62.2, 72.8, 53.5, 56.5], false, "room", "Escala que puja a la Ciutat Vella."),
		_sala("Esfondrament", [51.3, 58.7, 70.0, 86.0], "Esfondrament", "room", "La volta ha caigut damunt la via."),
		_sala("Galeria de Servei", [59.0, 61.4, 78.0, 86.0], false, "room", "Passadís que esquiva l'esfondrament."),
		_sala("Corba de Ponent", [31.0, 58.7, 86.0, 113.7], false, "room", "La via tomba cap al port."),
		_sala("Túnel de Colom", [15.0, 31.0, 106.3, 113.7], "Túnel", "room", "Via entre Santa Maria i Colom."),
		_sala("Cambra del Port", [16.4, 21.6, 102.7, 106.0], false, "room", "Cambra amb un generador de pedals."),
		_sala("Estació de Colom", [-15.0, 15.0, 102.8, 117.2], "Colom", "room", "Estació del port, on s'hi han refugiat pescadors.", {"icon": "gate"}),
		_sala("Escala del Port", [-1.5, 1.5, 117.2, 127.8], false, "room", "Escala que puja al Port."),
		_sala("Ramal de Colom", [-31.0, -15.0, 106.3, 113.7], false, "room", "Túnel inundat que no porta enlloc."),
	], [])
	map["floors"] = ["PLANTA ÚNICA"]
	visit_zones = [
		{"map": "barcelona", "room": "Carrer Gran"},
		{"map": "barcelona_vella", "room": "Plaça de Santa Maria"},
		{"map": "barcelona_port", "room": "Plaça de Colom"},
	]
	default_arrival = &"barcelona_metro_from_eixample"
	arrivals = {
		"barcelona_metro_from_eixample": {"position": Vector3(0.0, 3.8, -14.0), "yaw": PI},
		"barcelona_metro_from_vella": {"position": Vector3(69.0, 3.8, 55.0), "yaw": PI * 0.5},
		"barcelona_metro_from_port": {"position": Vector3(0.0, 3.8, 124.0), "yaw": 0.0},
	}
	_portal(["barcelona_metro", "barcelona", 4.0, 33.0, "El Metro"], [0.0, -17.0, "Sortida a l'Eixample"])
	_portal(["barcelona_vella_metro", "barcelona_vella", -15.5, 9.0, "El Metro"], [72.0, 55.0, "Sortida a la Ciutat Vella"])
	_portal(["barcelona_port_metro", "barcelona_port", -10.0, 2.0, "El Metro"], [0.0, 127.0, "Sortida al Port"])
	soundscape = {
		"loops": [
			[&"fire", "FocArc", Vector3(9.6, 2.0, 5.4), -15.0, 5.0, 26.0, []],
			[&"fire", "FocSantaMaria", Vector3(60.4, 2.0, 63.0), -15.0, 5.0, 26.0, []],
			[&"fire", "FocColom", Vector3(-9.4, 2.0, 115.0), -15.0, 5.0, 26.0, []],
			[&"drip", "DegoteigCorba", Vector3(48.0, 3.0, 7.0), -15.0, 5.0, 30.0, []],
			[&"drip", "DegoteigEsfondrament", Vector3(55.0, 3.0, 78.0), -15.0, 5.0, 30.0, []],
			[&"water", "AiguaRamal", Vector3(-20.0, 0.6, 110.0), -20.0, 4.0, 22.0, []],
			[&"wind", "VentTunelLlevant", Vector3(47.0, 2.5, 102.0), -20.0, 6.0, 36.0, []],
			[&"wind", "VentTunelArc", Vector3(24.0, 2.5, 0.0), -20.0, 6.0, 36.0, []],
		],
		"calls": [
			[&"iron", "FerrosTunel", Vector3(55.0, 2.0, 30.0), -22.0, 6.0, 60.0, [], [35.0, 90.0], [0.7, 0.85]],
			[&"chain", "CadenesRamal", Vector3(-26.0, 2.0, 0.0), -22.0, 5.0, 44.0, [], [40.0, 100.0], [0.8, 0.95]],
		],
	}
	ambient_life = {
		"seed": 4345, "wall_h": 4.8, "dust": 2, "steam": 0, "drips": 0, "lamps": 0,
		"lamp_kind": "warm", "cables": 0, "drawers": 0, "hum_lamps": false,
	}
	decals = {"seed": 4345, "wall_h": 4.8, "walls": 0, "floors": 0, "posters": [], "graffiti": 0, "blood": 0,
		"oil": 0.0, "damp": 0.0, "moss": 0.0, "rust": 0.0}
	dressing = {"seed": 4345, "papers": 0, "cables": 0, "weeds": 0, "tarps": 0, "drapes": 0, "panels": 0}
	light_shafts = [
		{"from": Vector3(0.0, 6.0, -16.6), "to": Vector3(0.0, 2.4, -10.0), "width": 1.6, "density": 0.01, "color": "light", "emission": 0.012},
	]

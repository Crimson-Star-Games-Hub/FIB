extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: Puerto Hundido · La Llotja de la Seda. El món surt de `scripts/ciutats/maqueta_puerto_hundido_llotja.gd`.


func _init() -> void:
	_ciutat("puerto_hundido_llotja", "Puerto Hundido · La Llotja de la Seda", &"puerto_hundido", {
		"primary": Color(0.36, 0.46, 0.46), "secondary": Color(0.74, 0.62, 0.46),
		"accent": Color(0.12, 0.42, 0.48), "light": Color(1.00, 0.88, 0.70),
		"glow": Color(1.00, 0.74, 0.44), "dark": Color(0.05, 0.06, 0.065),
	})
	weather_zone = ""
	ambience = &"interior"
	light_projector = &"deco"
	_planol([-16.0, 16.0, -10.0, 14.0], [
		_sala("Embarcador", [0.0, 6.0, 9.95, 14.0], "Entrada", "room", "Porta i embarcador de la Llotja.", {"icon": "gate"}),
		_sala("Sala de Columnes", [-15.0, 15.0, -6.9, 9.0], "Sala de Columnes", "room", "Quinze trams de columnes amb un pam d'aigua.", {"icon": "market"}),
		_sala("Taula del Canvi", [-5.0, 5.0, -9.0, -6.95], "El canvi", "room", "Estrada on es canvia moneda."),
	], [])
	map["floors"] = ["PLANTA ÚNICA"]
	visit_zones = [{"map": "puerto_hundido", "room": "Llotja de la Seda"}]
	default_arrival = &"puerto_hundido_llotja_from_puerto_hundido"
	arrivals = {
		"puerto_hundido_llotja_from_puerto_hundido": {"position": Vector3(3.0, 0.8, 10.2), "yaw": 0.0},
	}
	_portal(["puerto_hundido_llotja", "puerto_hundido", -36.8, -42.0, "La Llotja"], [3.0, 13.4, "Sortida a La Isla"])
	soundscape = {
		"loops": [
			[&"water", "AiguaSala", Vector3(0.0, 0.4, 0.0), -18.0, 5.0, 34.0, []],
			[&"water", "AiguaPorta", Vector3(3.0, 0.4, 13.0), -18.0, 5.0, 34.0, []],
			[&"drip", "DegoteigNord", Vector3(-10.0, 6.0, -6.0), -19.0, 5.0, 34.0, []],
			[&"drip", "DegoteigLlevant", Vector3(12.0, 6.0, 6.0), -19.0, 5.0, 34.0, []],
			[&"market_chatter", "VeusParades", Vector3(8.0, 1.8, 2.0), -22.0, 5.0, 34.0, [[7.0, 21.0]]],
		],
		"calls": [
			[&"plates", "FeinaParades", Vector3(9.0, 1.2, 3.0), -20.0, 5.0, 44.0, [[7.0, 21.0]], [20.0, 60.0], [0.9, 1.05]],
		],
	}
	ambient_life = {
		"seed": 4324, "wall_h": 5.4, "dust": 2, "steam": 0, "drips": 0, "lamps": 0,
		"lamp_kind": "warm", "cables": 0, "drawers": 0, "hum_lamps": false,
	}
	decals = {"seed": 4324, "wall_h": 5.4, "walls": 0, "floors": 0, "posters": [], "graffiti": 0, "blood": 0,
		"oil": 0.0, "damp": 0.0, "moss": 0.0, "rust": 0.0}
	dressing = {"seed": 4324, "papers": 0, "cables": 0, "weeds": 0, "tarps": 0, "drapes": 0, "panels": 0}
	light_shafts = [
		{"from": Vector3(9.0, 6.4, 8.0), "to": Vector3(6.0, 0.4, 2.0), "width": 2.4, "density": 0.01, "color": "light", "emission": 0.014},
	]

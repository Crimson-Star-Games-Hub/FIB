extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Casa de El Raso.

# --- Plànol de les cases dels veïns de El Raso (interior reutilitzable) --------
# Coordenades de `scripts/casa_raso_layout.gd` (X −7,2..+7,2, Z −6,2..+6,2).
# Totes les cases comparteixen aquesta planta: menjador al sud, cuina al
# nord-oest i habitació al nord-est.
const MAP_ROOMS: Array = [
	{"name": "Menjador", "floor": 0, "x0": -7.2, "x1": 7.2, "z0": 0.0, "z1": 6.2, "kind": "room", "desc": "Menjador de la casa, al sud."},
	{"name": "Cuina", "floor": 0, "x0": -7.2, "x1": 0.0, "z0": -6.2, "z1": 0.0, "kind": "room", "desc": "Cuina de la casa, al nord-oest."},
	{"name": "Habitació", "floor": 0, "x0": 0.0, "x1": 7.2, "z0": -6.2, "z1": 0.0, "kind": "room", "desc": "Habitació de la casa, al nord-est."},
]


func _init() -> void:
	id = "casa_raso"
	scene = "res://scenes/casa_raso.tscn"
	title = "CASA DE EL RASO"
	card_title = "Casa de El Raso"
	zone = "casa_raso"
	footsteps = &"wood"
	ambience = &"exterior"
	provincial = &"raso"

	map = {
		"name": "Casa de El Raso",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -7.6, "x1": 7.6, "z0": -6.6, "z1": 6.6},
		"rooms": MAP_ROOMS,
		"stairs": [],
		"voids": {},
	}

	arrivals = {
		# Entrada a l'interior reutilitzable de les cases. L'escena el sobreescriu
		# amb l'entrada exacta de la casa; el punt és només una salvaguarda.
		"casa_raso": {
			"position": Vector3(0.0, 0.2, 4.6),
			"yaw": 0.0,
		},
	}

	palette = {
		"name": "Cases d'El Raso",
		"colors": {
			"primary": Color(0.44, 0.39, 0.31), "secondary": Color(0.36, 0.27, 0.19),
			"accent": Color(0.56, 0.28, 0.15), "light": Color(0.98, 0.88, 0.70),
			"glow": Color(0.96, 0.72, 0.38), "dark": Color(0.10, 0.085, 0.07),
		},
	}
	zone_aliases = ["house", "casa"]
	light_projector = &"industrial"
	gi = {"pos": Vector3(0.0, 1.8, 0.0), "size": Vector3(15.0, 4.4, 13.8), "subdiv": 1}
	light_shafts = [
		{"from": Vector3(-7.0, 1.78, 1.7), "to": Vector3(2.5, 0.5, 1.7), "width": 1.5, "density": 0.018, "color": "light", "emission": 0.02},
		{"from": Vector3(7.0, 1.78, -2.6), "to": Vector3(-1.5, 0.6, -2.6), "width": 1.4, "density": 0.016, "color": "light", "emission": 0.018},
		{"from": Vector3(-1.0, 2.86, 2.6), "to": Vector3(-1.0, 0.5, 2.6), "width": 1.6, "density": 0.020, "color": "glow", "emission": 0.025},
	]
	focal_lights = [
		{"name": "FocalMenjador", "pos": Vector3(-1.0, 2.85, 2.6), "color": "glow", "energy": 1.7, "range": 8.0, "angle": 50.0, "projector": &"industrial", "shadow": true, "volumetric": 1.2},
		{"name": "FocalCuina", "pos": Vector3(-3.9, 3.05, -2.5), "color": "light", "energy": 0.9, "range": 7.0, "angle": 38.0, "projector": &"industrial", "volumetric": 1.0},
	]
	ambient_life = {
		"seed": 4106, "wall_h": 2.95, "dust": 1, "steam": 0, "drips": 0, "lamps": 1,
		"lamp_kind": "warm", "cables": 0, "drawers": 1, "hum_lamps": false,
	}
	decals = {
		"seed": 1106, "wall_h": 2.95, "walls": 12, "floors": 3,
		"posters": ["poster_mercado"], "graffiti": 0, "blood": 0,
		"oil": 0.0, "damp": 0.3, "moss": 0.0, "rust": 0.0,
	}
	dressing = {
		"seed": 3106, "papers": 3, "cables": 1, "weeds": 0, "tarps": 0, "drapes": 1, "panels": 0,
	}

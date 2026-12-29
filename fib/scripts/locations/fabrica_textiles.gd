extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Textiles Ruiz.

const MAP_ROOMS: Array = [
	{"name": "Oficina d'entrada", "floor": 0, "x0": -14.75, "x1": -9.0, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Oficina d'entrada de la fàbrica, al nord-oest."},
	{"name": "Vestidor", "floor": 0, "x0": -9.0, "x1": -4.0, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Vestidor del personal."},
	{"name": "Moll de càrrega", "floor": 0, "x0": -4.0, "x1": 4.0, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Moll de càrrega, al centre de la franja de serveis."},
	{"name": "Tintoreria", "floor": 0, "x0": 4.0, "x1": 14.75, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Tintoreria de la fàbrica tèxtil."},
	{"name": "Nau de telers", "floor": 0, "x0": -14.75, "x1": 14.75, "z0": -5.0, "z1": 9.75, "icon": "factory", "kind": "room", "desc": "Nau gran dels telers."},
]


func _init() -> void:
	id = "fabrica_textiles"
	scene = "res://scenes/fabrica_textiles.tscn"
	title = "TEXTILES RUIZ"
	card_title = "Textiles Ruiz"
	zone = "fabrica_textiles"
	footsteps = &"wood"
	ambience = &"factory"
	default_arrival = &"fabrica_textiles_from_raso"

	map = {
		"name": "Textiles Ruiz",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -15.0, "x1": 15.0, "z0": -10.0, "z1": 10.0},
		"rooms": MAP_ROOMS,
		"stairs": [],
		"voids": {},
	}
	visit_zones = [{"map": "raso", "room": "Fàbrica Textiles Ruiz"}]

	arrivals = {
		"fabrica_textiles_from_raso": {
			"position": Vector3(-11.5, 0.2, -8.1),
			"yaw": PI,
		},
	}
	portals = [
		{
			"id": "raso_fabrica_textiles",
			"a": {"map": "raso", "floor": 0, "x": 32.5, "z": 78.6, "label": "Textiles Ruiz"},
			"b": {"map": "fabrica_textiles", "floor": 0, "x": -11.5, "z": -9.1, "label": "Sortida a El Raso"},
		},
	]

	palette = {
		"name": "Fàbrica tèxtil",
		"colors": {
			"primary": Color(0.39, 0.37, 0.40), "secondary": Color(0.48, 0.38, 0.34),
			"accent": Color(0.64, 0.26, 0.34), "light": Color(0.92, 0.88, 0.78),
			"glow": Color(0.88, 0.58, 0.62), "dark": Color(0.08, 0.075, 0.085),
		},
	}
	light_projector = &"industrial"
	gi = {"pos": Vector3(0.0, 5.9, 0.0), "size": Vector3(31.0, 12.8, 29.2), "subdiv": 0}
	light_shafts = [
		{"from": Vector3(-6.0, 10.8, 2.0), "to": Vector3(-5.0, 0.3, 2.5), "width": 3.2, "density": 0.018, "color": "light", "emission": 0.022},
		{"from": Vector3(6.0, 10.8, 2.0), "to": Vector3(5.0, 0.3, 2.5), "width": 3.2, "density": 0.018, "color": "light", "emission": 0.022},
		{"from": Vector3(0.0, 10.8, 7.0), "to": Vector3(0.0, 0.3, 6.0), "width": 2.8, "density": 0.016, "color": "glow", "emission": 0.02},
		{"from": Vector3(6.0, 7.8, 2.0), "to": Vector3(5.0, 0.3, 2.0), "width": 2.6, "density": 0.022, "color": "light", "emission": 0.028},
	]
	focal_lights = [
		{"name": "FocalNauOest", "pos": Vector3(-8.0, 6.65, -4.0), "color": "glow", "energy": 1.2, "range": 13.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.3},
		{"name": "FocalNauEst", "pos": Vector3(8.0, 6.65, -4.0), "color": "glow", "energy": 1.2, "range": 13.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.3},
		{"name": "FocalNauSud", "pos": Vector3(0.0, 6.65, 4.0), "color": "light", "energy": 1.2, "range": 13.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.3},
	]
	ambient_life = {
		"seed": 4112, "wall_h": 4.4, "dust": 3, "steam": 1, "drips": 2, "lamps": 2,
		"lamp_kind": "cold", "cables": 1, "drawers": 0, "machine_loop": 1, "hum_lamps": true,
	}
	decals = {
		"seed": 1112, "wall_h": 4.4, "walls": 16, "floors": 10,
		"posters": ["poster_mercado"], "graffiti": 1, "blood": 0,
		"oil": 0.5, "damp": 0.8, "moss": 0.4, "rust": 0.5,
	}
	dressing = {
		"seed": 3112, "papers": 4, "cables": 2, "weeds": 1, "tarps": 1, "drapes": 2, "panels": 1,
	}

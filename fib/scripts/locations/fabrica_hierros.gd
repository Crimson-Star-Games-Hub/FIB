extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Hierros del Mar.

const MAP_ROOMS: Array = [
	{"name": "Oficina d'entrada", "floor": 0, "x0": -14.75, "x1": -9.0, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Oficina d'entrada de la fàbrica, al nord-oest."},
	{"name": "Vestidor", "floor": 0, "x0": -9.0, "x1": -4.0, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Vestidor del personal."},
	{"name": "Moll de càrrega", "floor": 0, "x0": -4.0, "x1": 4.0, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Moll de càrrega, al centre de la franja de serveis."},
	{"name": "Tall de ferro", "floor": 0, "x0": 4.0, "x1": 14.75, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Tall de ferro de la fàbrica metal·lúrgica."},
	{"name": "Nau de forja", "floor": 0, "x0": -14.75, "x1": 14.75, "z0": -5.0, "z1": 9.75, "icon": "factory", "kind": "room", "desc": "Nau gran de forja."},
]


func _init() -> void:
	id = "fabrica_hierros"
	scene = "res://scenes/fabrica_hierros.tscn"
	title = "HIERROS DEL MAR"
	card_title = "Hierros del Mar"
	zone = "fabrica_hierros"
	footsteps = &"metal"
	ambience = &"factory"
	default_arrival = &"fabrica_hierros_from_raso"

	map = {
		"name": "Hierros del Mar",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -15.0, "x1": 15.0, "z0": -10.0, "z1": 10.0},
		"rooms": MAP_ROOMS,
		"stairs": [],
		"voids": {},
	}
	visit_zones = [{"map": "raso", "room": "Fàbrica Hierros del Mar"}]

	arrivals = {
		"fabrica_hierros_from_raso": {
			"position": Vector3(-11.5, 0.2, -8.1),
			"yaw": PI,
		},
	}
	portals = [
		{
			"id": "raso_fabrica_hierros",
			"a": {"map": "raso", "floor": 0, "x": -11.5, "z": 78.6, "label": "Hierros del Mar"},
			"b": {"map": "fabrica_hierros", "floor": 0, "x": -11.5, "z": -9.1, "label": "Sortida a El Raso"},
		},
	]

	palette = {
		"name": "Fàbrica de ferros",
		"colors": {
			"primary": Color(0.25, 0.26, 0.28), "secondary": Color(0.35, 0.30, 0.25),
			"accent": Color(0.62, 0.28, 0.14), "light": Color(0.86, 0.83, 0.74),
			"glow": Color(0.92, 0.60, 0.32), "dark": Color(0.045, 0.05, 0.055),
		},
	}
	light_projector = &"industrial"
	gi = {"pos": Vector3(0.0, 5.9, 0.0), "size": Vector3(31.0, 12.8, 29.2), "subdiv": 0}
	light_shafts = [
		{"from": Vector3(-6.0, 10.8, 2.0), "to": Vector3(-5.0, 0.3, 2.5), "width": 3.2, "density": 0.018, "color": "light", "emission": 0.022},
		{"from": Vector3(6.0, 10.8, 2.0), "to": Vector3(5.0, 0.3, 2.5), "width": 3.2, "density": 0.018, "color": "light", "emission": 0.022},
		{"from": Vector3(0.0, 10.8, 7.0), "to": Vector3(0.0, 0.3, 6.0), "width": 2.8, "density": 0.016, "color": "glow", "emission": 0.02},
		{"from": Vector3(10.4, 3.6, 2.4), "to": Vector3(8.4, 0.3, 2.4), "width": 2.2, "density": 0.022, "color": "accent", "emission": 0.035},
	]
	focal_lights = [
		{"name": "FocalNauOest", "pos": Vector3(-8.0, 6.65, -4.0), "color": "glow", "energy": 1.2, "range": 13.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.3},
		{"name": "FocalNauEst", "pos": Vector3(8.0, 6.65, -4.0), "color": "glow", "energy": 1.2, "range": 13.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.3},
		{"name": "Focal Forja", "pos": Vector3(10.7, 3.2, 2.4), "color": "accent", "energy": 1.4, "range": 10.0, "angle": 44.0, "projector": &"torch", "volumetric": 1.5},
		{"name": "FocalNauSud", "pos": Vector3(0.0, 6.65, 4.0), "color": "light", "energy": 1.2, "range": 13.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.3},
	]
	ambient_life = {
		"seed": 4111, "wall_h": 4.4, "dust": 3, "steam": 2, "drips": 1, "lamps": 1,
		"lamp_kind": "warm", "cables": 2, "drawers": 0, "machine_loop": 1, "hum_lamps": true,
	}
	decals = {
		"seed": 1111, "wall_h": 4.4, "walls": 16, "floors": 10,
		"posters": [], "graffiti": 1, "blood": 1,
		"oil": 0.8, "damp": 0.7, "moss": 0.3, "rust": 1.0,
	}
	dressing = {
		"seed": 3111, "papers": 5, "cables": 2, "weeds": 0, "tarps": 2, "drapes": 0, "panels": 2,
	}

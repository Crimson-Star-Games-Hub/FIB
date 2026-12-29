extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Catacumbes.

# --- Plànol de les catacumbes de l'església (interior) -----------------------
# Coordenades de `scripts/catacumbes_world.gd` (X −13..+13, Z −21..+29).
const MAP_ROOMS: Array = [
	{"name": "Escala de l'església", "floor": 0, "x0": -3.0, "x1": 3.0, "z0": 20.0, "z1": 28.0, "kind": "stairs", "desc": "Escala que baixa de l'església a les catacumbes."},
	{"name": "Galeria central", "floor": 0, "x0": -3.0, "x1": 3.0, "z0": -8.0, "z1": 20.0, "kind": "corridor", "desc": "Galeria central de les catacumbes."},
	{"name": "Cripta dels capellans", "floor": 0, "x0": -13.0, "x1": -3.0, "z0": 2.0, "z1": 12.0, "kind": "room", "desc": "Cripta dels capellans, a l'oest de la galeria."},
	{"name": "Osari", "floor": 0, "x0": 3.0, "x1": 13.0, "z0": 2.0, "z1": 12.0, "kind": "room", "desc": "Osari, a l'est de la galeria."},
	{"name": "Cambra dels màrtirs", "floor": 0, "x0": -8.0, "x1": 8.0, "z0": -20.0, "z1": -8.0, "kind": "room", "desc": "Cambra dels màrtirs, al fons de la galeria."},
]


func _init() -> void:
	id = "catacumbes"
	scene = "res://scenes/catacumbes.tscn"
	title = "CATACUMBES"
	card_title = "Catacumbes"
	zone = "catacumbes"
	footsteps = &"stone"
	ambience = &"interior"
	default_arrival = &"catacumbes_entrada"

	map = {
		"name": "Catacumbes de El Raso",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -13.5, "x1": 13.5, "z0": -21.0, "z1": 29.0},
		"rooms": MAP_ROOMS,
		"stairs": [],
		"voids": {},
	}
	visit_zones = [{"map": "raso", "room": "Església"}]

	arrivals = {
		"catacumbes_from_esglesia": {
			"position": Vector3(0.0, 0.2, 25.0),
			"yaw": 0.0,
		},
		# Només per obrir l'escena directament (editor o proves).
		"catacumbes_entrada": {
			"position": Vector3(0.0, 0.2, 24.6),
			"yaw": 0.0,
		},
	}
	portals = [
		{
			"id": "esglesia_catacumbes",
			"a": {"map": "esglesia", "floor": 0, "x": 4.0, "z": -15.0, "label": "Porta de les catacumbes"},
			"b": {"map": "catacumbes", "floor": 0, "x": 0.0, "z": 26.9, "label": "Sortida a l'església"},
		},
	]

	palette = {
		"name": "Catacumbes",
		"colors": {
			"primary": Color(0.24, 0.23, 0.20), "secondary": Color(0.33, 0.28, 0.22),
			"accent": Color(0.38, 0.46, 0.26), "light": Color(0.86, 0.82, 0.64),
			"glow": Color(0.72, 0.76, 0.42), "dark": Color(0.035, 0.035, 0.03),
		},
	}
	light_projector = &"slit"
	gi = {"pos": Vector3(0.0, 2.5, 1.5), "size": Vector3(27.6, 6.0, 55.0), "subdiv": 0}
	light_shafts = [
		{"from": Vector3(0.0, 3.1, 27.2), "to": Vector3(0.0, 0.2, 27.2), "width": 2.2, "density": 0.028, "color": "light", "emission": 0.035},
		{"from": Vector3(0.0, 3.3, -5.0), "to": Vector3(0.0, 0.2, -5.0), "width": 1.6, "density": 0.018, "color": "glow", "emission": 0.02},
		{"from": Vector3(0.0, 3.3, 14.0), "to": Vector3(0.0, 0.2, 14.0), "width": 1.6, "density": 0.018, "color": "glow", "emission": 0.02},
	]
	focal_lights = [
		{"name": "FocalGaleriaNord", "pos": Vector3(0.0, 3.05, -13.5), "color": "glow", "energy": 0.9, "range": 8.0, "angle": 36.0, "projector": &"slit", "volumetric": 1.2},
		{"name": "FocalGaleriaSud", "pos": Vector3(0.0, 3.05, 7.0), "color": "glow", "energy": 0.9, "range": 8.0, "angle": 36.0, "projector": &"slit", "volumetric": 1.2},
	]
	ambient_life = {
		"seed": 4107, "wall_h": 3.2, "dust": 2, "steam": 0, "drips": 3, "lamps": 2,
		"lamp_kind": "warm", "cables": 0, "drawers": 0, "water_loop": 1, "hum_lamps": false,
	}
	decals = {
		"seed": 1107, "wall_h": 3.2, "walls": 18, "floors": 9,
		"posters": [], "graffiti": 0, "blood": 2,
		"oil": 0.0, "damp": 1.0, "moss": 1.0, "rust": 0.2,
	}
	dressing = {
		"seed": 3107, "papers": 1, "cables": 0, "weeds": 0, "tarps": 1, "drapes": 1, "panels": 1,
	}

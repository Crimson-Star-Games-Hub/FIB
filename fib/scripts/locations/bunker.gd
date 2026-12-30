extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Búnker de l'Inhibidor.

# --- Plànol del búnker secret de l'Inhibidor --------------------------------
# Coordenades de `scripts/bunker_world.gd` (X −18..+18, Z −28..+16).
const MAP_ROOMS: Array = [
	{"name": "Túnel de ventilació", "floor": 0, "x0": -2.0, "x1": 2.0, "z0": 8.0, "z1": 16.0, "kind": "corridor", "desc": "Túnel de ventilació que dona accés al búnquer."},
	{"name": "Vestíbul de seguretat", "floor": 0, "x0": -8.0, "x1": 8.0, "z0": -6.0, "z1": 8.0, "kind": "room", "desc": "Vestíbul de seguretat, darrere del túnel."},
	{"name": "Passadís de control", "floor": 0, "x0": -4.0, "x1": 4.0, "z0": -12.0, "z1": -6.0, "kind": "corridor", "desc": "Passadís de control entre el vestíbul i la sala de control."},
	{"name": "Sala de control", "floor": 0, "x0": -14.0, "x1": 14.0, "z0": -28.0, "z1": -12.0, "icon": "bunker", "kind": "room", "desc": "Sala de control principal del búnquer."},
	{"name": "Magatzem", "floor": 0, "x0": -18.0, "x1": -8.0, "z0": -6.0, "z1": 6.0, "kind": "room", "desc": "Magatzem del búnquer, a l'oest del vestíbul."},
	{"name": "Sala de generadors", "floor": 0, "x0": 8.0, "x1": 18.0, "z0": -6.0, "z1": 6.0, "kind": "room", "desc": "Sala de generadors, a l'est del vestíbul."},
]


func _init() -> void:
	id = "bunker"
	scene = "res://scenes/bunker.tscn"
	title = "BÚNKER DE L'INHIBIDOR"
	card_title = "Búnker de l'Inhibidor"
	zone = "bunker"
	footsteps = &"metal"
	ambience = &"bunker"

	map = {
		"name": "Búnker de l'Inhibidor",
		"floors": ["BÚNKER"],
		"bounds": {"x0": -19.0, "x1": 19.0, "z0": -29.0, "z1": 17.0},
		"rooms": MAP_ROOMS,
		"stairs": [],
		"voids": {},
	}

	arrivals = {
		# Túnel de ventilació, mirant cap al fons del búnker (−Z).
		"bunker_from_clavegueram": {
			"position": Vector3(0.0, 0.2, 14.4),
			"yaw": 0.0,
		},
	}
	portals = [
		{
			"id": "clavegueram_bunker",
			"a": {"map": "clavegueram", "floor": 0, "x": 24.8, "z": 0.0, "label": "Porta del búnker"},
			"b": {"map": "bunker", "floor": 0, "x": 0.0, "z": 15.0, "label": "Sortida al clavegueram"},
		},
	]

	palette = {
		"name": "Búnquer",
		"colors": {
			"primary": Color(0.25, 0.27, 0.22), "secondary": Color(0.33, 0.31, 0.25),
			"accent": Color(0.66, 0.17, 0.13), "light": Color(0.92, 0.78, 0.58),
			"glow": Color(1.00, 0.26, 0.18), "dark": Color(0.05, 0.055, 0.045),
		},
	}
	light_projector = &"emergency"
	gi = {"pos": Vector3(0.0, 1.7, -6.0), "size": Vector3(37.2, 4.4, 45.4), "subdiv": 1}
	light_shafts = [
		{"from": Vector3(0.0, 3.7, 7.4), "to": Vector3(0.0, 0.2, 7.4), "width": 1.8, "density": 0.022, "color": "accent", "emission": 0.03},
		{"from": Vector3(0.0, 3.7, -8.15), "to": Vector3(0.0, 0.2, -8.15), "width": 1.8, "density": 0.022, "color": "accent", "emission": 0.03},
		{"from": Vector3(0.0, 3.5, -25.4), "to": Vector3(0.0, 0.2, -25.4), "width": 2.2, "density": 0.020, "color": "glow", "emission": 0.028},
	]
	focal_lights = [
		{"name": "FocalControlOest", "pos": Vector3(-8.8, 3.85, -16.4), "color": "accent", "energy": 1.3, "range": 10.0, "angle": 40.0, "projector": &"emergency", "volumetric": 1.4},
		{"name": "FocalControlEst", "pos": Vector3(8.8, 3.85, -16.4), "color": "accent", "energy": 1.3, "range": 10.0, "angle": 40.0, "projector": &"emergency", "volumetric": 1.4},
		{"name": "FocalVestibul", "pos": Vector3(0.0, 3.85, 7.4), "color": "accent", "energy": 1.1, "range": 9.0, "angle": 40.0, "projector": &"emergency", "volumetric": 1.3},
	]
	ambient_life = {
		"seed": 4109, "wall_h": 3.6, "dust": 2, "steam": 2, "drips": 0, "lamps": 2,
		"lamp_kind": "red", "cables": 2, "drawers": 1, "machine_loop": 1, "hum_lamps": true,
	}
	decals = {
		"seed": 1109, "wall_h": 3.6, "walls": 16, "floors": 8,
		"posters": [], "graffiti": 1, "blood": 0,
		"oil": 0.2, "damp": 0.8, "moss": 0.6, "rust": 0.6,
	}
	dressing = {
		"seed": 3109, "papers": 3, "cables": 2, "weeds": 0, "tarps": 1, "drapes": 0, "panels": 1,
	}

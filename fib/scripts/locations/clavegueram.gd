extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Clavegueram de El Raso.

# --- Plànol del clavegueram de El Raso (interior) ----------------------------
# Coordenades de `scripts/clavegueram_world.gd` (X −26..+26, Z −36..+32) i
# de les sales laterals de `scripts/clavegueram_chambers.gd`.
const MAP_ROOMS: Array = [
	{"name": "Boca del clavegueram", "floor": 0, "x0": -5.0, "x1": 5.0, "z0": 24.0, "z1": 32.0, "kind": "corridor", "desc": "Boca d'entrada al clavegueram, al sud."},
	{"name": "Galeria principal nord", "floor": 0, "x0": -5.0, "x1": 5.0, "z0": 0.0, "z1": 24.0, "kind": "corridor", "desc": "Galeria principal nord, entre la boca i el creuament."},
	{"name": "Galeria principal sud", "floor": 0, "x0": -5.0, "x1": 5.0, "z0": -30.0, "z1": 0.0, "kind": "corridor", "desc": "Galeria principal sud, cap a la sala de decantació."},
	{"name": "Sala de manteniment", "floor": 0, "x0": 5.0, "x1": 13.0, "z0": 15.0, "z1": 23.0, "kind": "room", "desc": "Sala de manteniment de les canonades."},
	{"name": "Magatzem de neteja", "floor": 0, "x0": -13.0, "x1": -5.0, "z0": 6.0, "z1": 14.0, "kind": "room", "desc": "Magatzem de neteja, a l'oest de la galeria."},
	{"name": "Sala de decantació", "floor": 0, "x0": -5.0, "x1": 5.0, "z0": -36.0, "z1": -30.0, "kind": "room", "desc": "Sala de decantació, al fons sud."},
	{"name": "Galeria de bombes (est)", "floor": 0, "x0": 5.0, "x1": 26.0, "z0": -4.0, "z1": 4.0, "kind": "corridor", "desc": "Galeria de bombes de l'ala est."},
	{"name": "Túnel de ventilació", "floor": 0, "x0": 23.0, "x1": 26.0, "z0": -1.5, "z1": 1.5, "kind": "corridor", "desc": "Túnel de ventilació, a l'extrem est."},
	{"name": "Galeria oest (enderroc)", "floor": 0, "x0": -26.0, "x1": -5.0, "z0": -22.0, "z1": -14.0, "kind": "rubble", "desc": "Galeria oest, enrunada i sense sortida."},
]


func _init() -> void:
	id = "clavegueram"
	scene = "res://scenes/clavegueram.tscn"
	title = "CLAVEGUERAM DE EL RASO"
	card_title = "Clavegueram de El Raso"
	zone = "clavegueram"
	footsteps = &"stone"
	ambience = &"interior"

	map = {
		"name": "Clavegueram de El Raso",
		"floors": ["CLAVEGUERAM"],
		"bounds": {"x0": -27.0, "x1": 27.0, "z0": -37.0, "z1": 33.0},
		"rooms": MAP_ROOMS,
		"stairs": [],
		"voids": {},
	}

	arrivals = {
		# Peu de l'escala de gat, sota la tapa del Carrer Major, mirant cap al fons
		# de la galeria (−Z).
		"clavegueram_from_raso": {
			"position": Vector3(2.55, 0.5, 27.5),
			"yaw": 0.0,
		},
		# Davant de la porta del túnel de ventilació, mirant cap a la galeria
		# principal (oest).
		"clavegueram_from_bunker": {
			"position": Vector3(23.0, 0.2, 0.0),
			"yaw": PI * 0.5,
		},
	}
	portals = [
		{
			"id": "raso_clavegueram",
			"a": {"map": "raso", "floor": 0, "x": 2.5, "z": 58.0, "label": "Tapa del clavegueram"},
			"b": {"map": "clavegueram", "floor": 0, "x": 3.4, "z": 27.5, "label": "Sortida a El Raso"},
		},
	]

	palette = {
		"name": "Clavegueram",
		"colors": {
			"primary": Color(0.19, 0.26, 0.23), "secondary": Color(0.30, 0.27, 0.18),
			"accent": Color(0.58, 0.38, 0.16), "light": Color(0.72, 0.90, 0.78),
			"glow": Color(0.46, 0.84, 0.62), "dark": Color(0.035, 0.055, 0.05),
		},
	}
	zone_aliases = ["sewer"]
	light_projector = &"grate"
	gi = {"pos": Vector3(0.0, 2.25, -1.9), "size": Vector3(53.5, 5.4, 69.5), "subdiv": 0}
	light_shafts = [
		{"from": Vector3(3.4, 4.2, 27.5), "to": Vector3(3.4, 0.4, 27.5), "width": 2.4, "density": 0.030, "color": "light", "emission": 0.038},
		{"from": Vector3(-3.45, 4.26, 14.0), "to": Vector3(-3.45, 0.4, 14.0), "width": 1.8, "density": 0.022, "color": "glow", "emission": 0.025},
		{"from": Vector3(3.45, 4.26, -12.0), "to": Vector3(3.45, 0.4, -12.0), "width": 1.8, "density": 0.022, "color": "glow", "emission": 0.025},
	]
	focal_lights = [
		{"name": "FocalGaleriaOest", "pos": Vector3(0.0, 4.1, -8.0), "color": "glow", "energy": 1.1, "range": 9.0, "angle": 42.0, "projector": &"grate", "volumetric": 1.4},
		{"name": "FocalGaleriaEst", "pos": Vector3(0.0, 4.1, 12.0), "color": "glow", "energy": 1.1, "range": 9.0, "angle": 42.0, "projector": &"grate", "volumetric": 1.4},
	]
	ambient_life = {
		"seed": 4108, "wall_h": 3.6, "dust": 1, "steam": 3, "drips": 4, "lamps": 2,
		"lamp_kind": "red", "cables": 2, "drawers": 0, "water_loop": 1, "hum_lamps": true,
	}
	decals = {
		"seed": 1108, "wall_h": 3.6, "walls": 14, "floors": 8,
		"posters": [], "graffiti": 1, "blood": 0,
		"oil": 0.1, "damp": 1.0, "moss": 1.0, "rust": 0.8,
	}
	dressing = {
		"seed": 3108, "papers": 2, "cables": 2, "weeds": 0, "tarps": 1, "drapes": 0, "panels": 2,
	}

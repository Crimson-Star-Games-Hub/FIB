extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Església de El Raso.

# --- Plànol de l'església de El Raso (interior) -------------------------------
# Coordenades de `scripts/esglesia_world.gd` (X −12..+12, Z −16..+16).
# La nau central i el presbiteri són al mig; les naus laterals i la sagristia
# queden als costats. La porta de les catacumbes és al darrere de l'altar.
const MAP_ROOMS: Array = [
	{"name": "Entrada", "floor": 0, "x0": -3.0, "x1": 3.0, "z0": 12.0, "z1": 16.0, "kind": "corridor", "desc": "Entrada de l'església, al sud."},
	{"name": "Nau central", "floor": 0, "x0": -8.0, "x1": 8.0, "z0": -8.0, "z1": 12.0, "icon": "church", "kind": "room", "desc": "Nau central de l'església."},
	{"name": "Presbiteri", "floor": 0, "x0": -8.0, "x1": 8.0, "z0": -16.0, "z1": -8.0, "kind": "room", "desc": "Presbiteri, amb l'altar; al darrere hi ha la porta de les catacumbes."},
	{"name": "Nau lateral oest", "floor": 0, "x0": -12.0, "x1": -8.0, "z0": -10.0, "z1": 10.0, "kind": "room", "desc": "Nau lateral de ponent."},
	{"name": "Nau lateral est", "floor": 0, "x0": 8.0, "x1": 12.0, "z0": -10.0, "z1": 10.0, "kind": "room", "desc": "Nau lateral de llevant."},
	{"name": "Capella del Santíssim", "floor": 0, "x0": -12.0, "x1": -8.0, "z0": -16.0, "z1": -10.0, "kind": "room", "desc": "Capella del Santíssim, a ponent del presbiteri."},
	{"name": "Sagristia", "floor": 0, "x0": 8.0, "x1": 12.0, "z0": -16.0, "z1": -10.0, "kind": "room", "desc": "Sagristia, a llevant del presbiteri."},
]


func _init() -> void:
	id = "esglesia"
	scene = "res://scenes/esglesia.tscn"
	title = "ESGLÉSIA DE EL RASO"
	card_title = "Església de El Raso"
	zone = "esglesia"
	footsteps = &"stone"
	ambience = &"interior"
	default_arrival = &"esglesia_from_raso"

	map = {
		"name": "Església de El Raso",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -12.5, "x1": 12.5, "z0": -16.5, "z1": 16.5},
		"rooms": MAP_ROOMS,
		"stairs": [],
		"voids": {},
	}
	visit_zones = [{"map": "raso", "room": "Església"}]

	arrivals = {
		"esglesia_from_raso": {
			"position": Vector3(0.0, 0.2, 14.2),
			"yaw": 0.0,
		},
		"esglesia_from_catacumbes": {
			"position": Vector3(4.0, 0.8, -13.8),
			"yaw": PI,
		},
	}
	portals = [
		{
			"id": "raso_esglesia",
			"a": {"map": "raso", "floor": 0, "x": -28.0, "z": -30.3, "label": "Església"},
			"b": {"map": "esglesia", "floor": 0, "x": 0.0, "z": 15.0, "label": "Sortida a El Raso"},
		},
	]

	palette = {
		"name": "Església",
		"colors": {
			"primary": Color(0.34, 0.30, 0.27), "secondary": Color(0.42, 0.31, 0.20),
			"accent": Color(0.55, 0.14, 0.12), "light": Color(1.00, 0.88, 0.66),
			"glow": Color(1.00, 0.72, 0.34), "dark": Color(0.07, 0.06, 0.06),
		},
	}
	zone_aliases = ["church"]
	light_projector = &"stained"
	gi = {"pos": Vector3(0.0, 5.5, 0.0), "size": Vector3(25.5, 12.2, 33.8), "subdiv": 1}
	light_shafts = [
		{"from": Vector3(0.0, 8.1, 14.9), "to": Vector3(0.0, 4.77, 5.47), "width": 2.4, "density": 0.030, "color": "light", "emission": 0.04},
		{"from": Vector3(-7.2, 7.35, -6.0), "to": Vector3(0.8, 0.4, -6.0), "width": 1.8, "density": 0.026, "color": "light", "emission": 0.035},
		{"from": Vector3(7.2, 7.35, -6.0), "to": Vector3(-0.8, 0.4, -6.0), "width": 1.8, "density": 0.026, "color": "light", "emission": 0.035},
		{"from": Vector3(-7.2, 7.35, 6.0), "to": Vector3(0.8, 0.4, 6.0), "width": 1.8, "density": 0.026, "color": "light", "emission": 0.035},
		{"from": Vector3(7.2, 7.35, 6.0), "to": Vector3(-0.8, 0.4, 6.0), "width": 1.8, "density": 0.026, "color": "light", "emission": 0.035},
		{"from": Vector3(0.0, 8.4, -6.0), "to": Vector3(0.0, 0.4, -6.0), "width": 2.0, "density": 0.014, "color": "glow", "emission": 0.018},
		{"from": Vector3(0.0, 8.4, 6.0), "to": Vector3(0.0, 0.4, 6.0), "width": 2.0, "density": 0.014, "color": "glow", "emission": 0.018},
	]
	ambient_life = {
		"seed": 4103, "wall_h": 8.0, "dust": 3, "steam": 0, "drips": 1, "lamps": 2,
		"lamp_kind": "warm", "cables": 0, "drawers": 0, "hum_lamps": false,
	}
	decals = {
		"seed": 1103, "wall_h": 8.0, "walls": 18, "floors": 9,
		"posters": ["poster_voluntarios"], "graffiti": 0, "blood": 0,
		"oil": 0.0, "damp": 0.8, "moss": 0.5, "rust": 0.0,
	}
	dressing = {
		"seed": 3103, "papers": 2, "cables": 0, "weeds": 2, "tarps": 0, "drapes": 0, "panels": 1,
	}

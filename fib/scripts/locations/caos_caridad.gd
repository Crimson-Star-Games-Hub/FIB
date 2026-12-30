extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Ciudad Caos · Hospital de la Caridad.

# --- Plànol de l'Hospital de la Caridad (interior, Fase 2) -------------------
const MAP_ROOMS: Array = [
	{"name": "Rebedor", "floor": 0, "x0": -7.0, "x1": -4.0, "z0": -2.0, "z1": 2.0, "label": "Rebedor", "kind": "room", "desc": "Rebedor de l'hospital de la Caridad."},
	{"name": "Nau de la Caritat", "floor": 0, "x0": -4.0, "x1": 7.0, "z0": -6.0, "z1": 6.0, "label": "Hospital de la Caridad", "icon": "hospital", "kind": "room", "desc": "Nau de l'hospital de la Caridad."},
]


func _init() -> void:
	id = "caos_caridad"
	scene = "res://scenes/caos_caridad.tscn"
	title = "HOSPITAL DE LA CARIDAD"
	card_title = "Ciudad Caos · Hospital de la Caridad"
	zone = "caos_caridad"
	ambience = &"interior"
	provincial = &"ciudad_caos"
	default_arrival = &"caos_caridad_from_casco"

	map = {
		"name": "Hospital de la Caridad",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -7.0, "x1": 7.0, "z0": -6.0, "z1": 6.0},
		"rooms": MAP_ROOMS,
		"stairs": [],
		"voids": {},
	}
	visit_zones = [{"map": "caos_casco", "room": "Hospital de la Caridad"}]

	arrivals = {
		"caos_caridad_from_casco": {
			"position": Vector3(-5.6, 0.2, 0.0),
			"yaw": -PI * 0.5,
		},
	}
	portals = [
		{
			"id": "casco_caridad",
			"a": {"map": "caos_casco", "floor": 0, "x": 20.7, "z": 4.0, "label": "Hospital de la Caridad"},
			"b": {"map": "caos_caridad", "floor": 0, "x": -6.8, "z": 0.0, "label": "Sortida al Casco Viejo"},
		},
	]

	palette = {
		"name": "Hospital de la Caridad",
		"colors": {
			"primary": Color(0.40, 0.34, 0.27), "secondary": Color(0.44, 0.30, 0.20),
			"accent": Color(0.60, 0.18, 0.14), "light": Color(1.00, 0.86, 0.64),
			"glow": Color(1.00, 0.72, 0.38), "dark": Color(0.07, 0.055, 0.045),
		},
	}
	zone_aliases = ["caridad"]
	light_projector = &"stained"
	gi = {"pos": Vector3(0.0, 3.1, 0.0), "size": Vector3(15.4, 6.6, 13.4), "subdiv": 1}
	light_shafts = [
		{"from": Vector3(-3.4, 4.9, -5.6), "to": Vector3(-2.6, 0.2, -1.8), "width": 1.2, "density": 0.022, "color": "light", "emission": 0.03},
		{"from": Vector3(0.0, 4.9, -5.6), "to": Vector3(0.0, 0.2, -1.8), "width": 1.2, "density": 0.022, "color": "light", "emission": 0.03},
		{"from": Vector3(3.4, 4.9, -5.6), "to": Vector3(2.6, 0.2, -1.8), "width": 1.2, "density": 0.022, "color": "glow", "emission": 0.028},
	]
	focal_lights = [
		{"name": "FocalAltarCaridad", "pos": Vector3(4.6, 4.1, 0.0), "target": Vector3(5.9, 1.0, 0.0), "color": "glow", "energy": 1.2, "range": 10.0, "angle": 44.0, "projector": &"stained", "volumetric": 1.2},
	]
	ambient_life = {
		"seed": 4113, "wall_h": 6.2, "dust": 3, "steam": 0, "drips": 1, "lamps": 2,
		"lamp_kind": "warm", "cables": 0, "drawers": 0, "hum_lamps": true,
	}
	decals = {
		"seed": 1113, "wall_h": 6.2, "walls": 16, "floors": 8,
		"posters": ["poster_voluntarios"], "graffiti": 0, "blood": 0,
		"oil": 0.15, "damp": 0.85, "moss": 0.4, "rust": 0.15,
	}
	dressing = {
		"seed": 3113, "papers": 2, "cables": 0, "weeds": 1, "tarps": 1,
		"drapes": 2, "panels": 0,
	}

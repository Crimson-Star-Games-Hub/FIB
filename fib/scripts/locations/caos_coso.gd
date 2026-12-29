extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Ciudad Caos · El Coso.

# --- Plànol d'El Coso (interior, Fase 2) -------------------------------------
const MAP_ROOMS: Array = [
	{"name": "Arena", "floor": 0, "x0": -10.0, "x1": 10.0, "z0": -10.0, "z1": 10.0, "label": "Arena", "icon": "arena", "kind": "sand", "desc": "Arena de El Coso, al centre."},
	{"name": "Grada Nord", "floor": 0, "x0": -16.0, "x1": 16.0, "z0": -16.0, "z1": -10.0, "label": "Grada nord", "kind": "room", "desc": "Grada nord de l'arena."},
	{"name": "Grada Oest", "floor": 0, "x0": -16.0, "x1": -10.0, "z0": -10.0, "z1": 10.0, "label": false, "kind": "room", "desc": "Grada de ponent de l'arena."},
	{"name": "Grada Est", "floor": 0, "x0": 10.0, "x1": 16.0, "z0": -10.0, "z1": 10.0, "label": false, "kind": "room", "desc": "Grada de llevant de l'arena."},
	{"name": "Entrada", "floor": 0, "x0": -2.0, "x1": 2.0, "z0": 10.0, "z1": 16.0, "label": "Entrada", "kind": "corridor", "desc": "Entrada de El Coso, al sud."},
	{"name": "Grada Sud Oest", "floor": 0, "x0": -16.0, "x1": -2.0, "z0": 10.0, "z1": 16.0, "label": false, "kind": "room", "desc": "Grada sud-oest de l'arena."},
	{"name": "Grada Sud Est", "floor": 0, "x0": 2.0, "x1": 16.0, "z0": 10.0, "z1": 16.0, "label": false, "kind": "room", "desc": "Grada sud-est de l'arena."},
]


func _init() -> void:
	id = "caos_coso"
	scene = "res://scenes/caos_coso.tscn"
	title = "EL COSO"
	card_title = "Ciudad Caos · El Coso"
	zone = "caos_coso"
	ambience = &"interior"
	provincial = &"ciudad_caos"
	default_arrival = &"caos_coso_from_casco"

	map = {
		"name": "El Coso",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -16.0, "x1": 16.0, "z0": -16.0, "z1": 16.0},
		"rooms": MAP_ROOMS,
		"stairs": [],
		"voids": {},
	}
	visit_zones = [{"map": "caos_casco", "room": "El Coso"}]

	arrivals = {
		"caos_coso_from_casco": {
			"position": Vector3(0.0, 0.2, 13.0),
			"yaw": 0.0,
		},
	}
	portals = [
		{
			"id": "casco_coso",
			"a": {"map": "caos_casco", "floor": 0, "x": 27.0, "z": -14.5, "label": "Plaza de Toros · El Coso"},
			"b": {"map": "caos_coso", "floor": 0, "x": 0.0, "z": 15.6, "label": "Sortida al Casco Viejo"},
		},
	]

	palette = {
		"name": "El Coso",
		"colors": {
			"primary": Color(0.38, 0.24, 0.17), "secondary": Color(0.32, 0.24, 0.16),
			"accent": Color(0.62, 0.16, 0.11), "light": Color(1.00, 0.78, 0.52),
			"glow": Color(1.00, 0.50, 0.24), "dark": Color(0.06, 0.04, 0.032),
		},
	}
	zone_aliases = ["coso"]
	light_projector = &"torch"
	gi = {"pos": Vector3(0.0, 4.1, 0.0), "size": Vector3(34.6, 8.8, 35.0), "subdiv": 0}
	light_shafts = [
		{"from": Vector3(0.0, 7.2, -10.6), "to": Vector3(0.0, 0.4, -8.8), "width": 3.2, "density": 0.016, "color": "glow", "emission": 0.024},
		{"from": Vector3(-7.0, 4.2, 0.0), "to": Vector3(-5.0, 0.3, 1.0), "width": 2.4, "density": 0.014, "color": "accent", "emission": 0.026},
		{"from": Vector3(7.0, 4.2, 0.0), "to": Vector3(5.0, 0.3, 1.0), "width": 2.4, "density": 0.014, "color": "accent", "emission": 0.026},
	]
	focal_lights = [
		{"name": "FocalPalcoCoso", "pos": Vector3(0.0, 6.0, -8.8), "target": Vector3(0.0, 0.2, -8.8), "color": "glow", "energy": 1.6, "range": 16.0, "angle": 48.0, "projector": &"torch", "shadow": true, "volumetric": 1.5},
		{"name": "FocalArenaCoso", "pos": Vector3(0.0, 8.0, 2.0), "target": Vector3(0.0, 0.0, 2.0), "color": "light", "energy": 1.1, "range": 18.0, "angle": 60.0, "projector": &"torch", "volumetric": 1.2},
	]
	ambient_life = {
		"seed": 4114, "wall_h": 5.5, "dust": 3, "steam": 0, "drips": 0, "lamps": 2,
		"lamp_kind": "warm", "cables": 0, "drawers": 0, "hum_lamps": true,
	}
	decals = {
		"seed": 1114, "wall_h": 5.0, "walls": 18, "floors": 12,
		"posters": [], "graffiti": 2, "blood": 5,
		"oil": 0.2, "damp": 0.45, "moss": 0.25, "rust": 0.35,
	}
	dressing = {
		"seed": 3114, "papers": 3, "cables": 0, "weeds": 0, "tarps": 1,
		"drapes": 2, "panels": 1,
	}

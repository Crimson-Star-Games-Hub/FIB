extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Ciudad Caos · Embaixada de la CdE.

const MAP_ROOMS: Array = [
	{"name": "Vestíbulo", "floor": 0, "x0": -6.0, "x1": 6.0, "z0": 4.0, "z1": 10.0, "label": "Vestíbulo", "kind": "room", "desc": "Vestíbul de l'Embaixada de la CdE."},
	{"name": "Salón Principal", "floor": 0, "x0": -12.0, "x1": 12.0, "z0": -10.0, "z1": 4.0, "label": "Salón Principal", "icon": "palace", "kind": "room", "desc": "Saló principal de l'Embaixada."},
]


func _init() -> void:
	id = "caos_embajada"
	scene = "res://scenes/caos_embajada.tscn"
	title = "EMBAJADA DE LA CONFEDERACIÓN DEL EBRO"
	card_title = "Ciudad Caos · Embaixada de la CdE"
	zone = "caos_embajada"
	ambience = &"interior"
	provincial = &"ciudad_caos"
	default_arrival = &"caos_embajada_from_ensanche"

	map = {
		"name": "Embaixada de la Confederació de l'Ebre",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -12.0, "x1": 12.0, "z0": -10.0, "z1": 10.0},
		"rooms": MAP_ROOMS,
		"stairs": [],
		"voids": {},
	}
	visit_zones = [{"map": "caos_ensanche", "room": "Embajada de la CdE"}]

	arrivals = {
		"caos_embajada_from_ensanche": {
			"position": Vector3(0.0, 0.2, 8.2),
			"yaw": 0.0,
		},
	}
	portals = [
		{
			"id": "ensanche_embajada",
			"a": {"map": "caos_ensanche", "floor": 0, "x": 0.0, "z": -27.8, "label": "Embaixada de la Confederació de l'Ebre"},
			"b": {"map": "caos_embajada", "floor": 0, "x": 0.0, "z": 9.9, "label": "Sortida a El Ensanche"},
		},
	]

	palette = {
		"name": "Embaixada de la Confederació de l'Ebre",
		"colors": {
			"primary": Color(0.07, 0.07, 0.09), "secondary": Color(0.20, 0.14, 0.08),
			"accent": Color(0.85, 0.65, 0.26), "light": Color(1.00, 0.82, 0.50),
			"glow": Color(1.00, 0.72, 0.34), "dark": Color(0.025, 0.022, 0.025),
		},
	}
	zone_aliases = ["embajada", "embajada_cde"]
	light_projector = &"deco"
	gi = {"pos": Vector3(0.0, 3.6, 0.0), "size": Vector3(25.4, 7.6, 21.4), "subdiv": 1}
	light_shafts = [
		{"from": Vector3(0.0, 7.1, 4.2), "to": Vector3(0.0, 0.2, 4.2), "width": 4.2, "density": 0.016, "color": "glow", "emission": 0.022},
		{"from": Vector3(0.0, 7.1, -2.2), "to": Vector3(0.0, 0.2, -2.2), "width": 4.0, "density": 0.014, "color": "light", "emission": 0.02},
		{"from": Vector3(0.0, 6.8, -7.2), "to": Vector3(0.0, 0.3, -7.2), "width": 3.2, "density": 0.013, "color": "accent", "emission": 0.018},
	]
	focal_lights = [
		{"name": "FocalSalonEmbajada", "pos": Vector3(0.0, 5.8, 4.2), "target": Vector3(0.0, 0.4, 4.2), "color": "glow", "energy": 1.9, "range": 16.0, "angle": 52.0, "projector": &"deco", "shadow": true, "volumetric": 1.5},
		{"name": "FocalDespachoEmbajada", "pos": Vector3(0.0, 5.4, -7.4), "target": Vector3(0.0, 0.6, -7.4), "color": "accent", "energy": 1.4, "range": 12.0, "angle": 46.0, "projector": &"deco", "volumetric": 1.2},
	]
	ambient_life = {
		"seed": 4115, "wall_h": 7.2, "dust": 3, "steam": 0, "drips": 0, "lamps": 2,
		"lamp_kind": "warm", "cables": 0, "drawers": 0, "hum_lamps": false,
	}
	decals = {
		"seed": 1115, "wall_h": 7.2, "walls": 8, "floors": 5,
		"posters": [], "graffiti": 0, "blood": 0,
		"oil": 0.08, "damp": 0.12, "moss": 0.04, "rust": 0.06,
	}
	dressing = {
		"seed": 3115, "papers": 0, "cables": 0, "weeds": 0, "tarps": 0,
		"drapes": 0, "panels": 0,
	}

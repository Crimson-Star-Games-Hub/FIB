extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Ciudad Caos · Almacén de la Estación.

# --- Plànol de l'Almacén de la Estación (interior, Fase 4) -------------------
const MAP_ROOMS: Array = [
	{"name": "Muelle de Descarga", "floor": 0, "x0": -12.0, "x1": 12.0, "z0": -8.0, "z1": -2.0, "label": false, "kind": "corridor", "desc": "Moll de descàrrega i accés del magatzem."},
	{"name": "Nave del Almacén", "floor": 0, "x0": -12.0, "x1": 12.0, "z0": -2.0, "z1": 8.0, "label": "Almacén de la Estación", "kind": "room", "desc": "Nau del magatzem amb prestatgeries, caixes i gàbia."},
]


func _init() -> void:
	id = "caos_almacen"
	scene = "res://scenes/caos_almacen.tscn"
	title = "ALMACÉN DE LA ESTACIÓN"
	card_title = "Ciudad Caos · Almacén de la Estación"
	zone = "caos_almacen"
	ambience = &"interior"
	provincial = &"ciudad_caos"
	default_arrival = &"caos_almacen_from_estacion"
	# L'edifici del carrer queda explorat en ser a dins.
	visit_zones = [{"map": "caos_estacion", "room": "Almacén de la Estación"}]

	map = {
		"name": "Almacén de la Estación",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -12.0, "x1": 12.0, "z0": -8.0, "z1": 8.0},
		"rooms": MAP_ROOMS,
		"stairs": [],
		"voids": {},
	}

	arrivals = {
		"caos_almacen_from_estacion": {
			"position": Vector3(0.0, 0.2, -6.0),
			"yaw": PI,
		},
	}
	portals = [
		{
			"id": "estacion_almacen",
			"a": {"map": "caos_estacion", "floor": 0, "x": 28.0, "z": 31.8, "label": "Almacén de la Estación"},
			"b": {"map": "caos_almacen", "floor": 0, "x": 0.0, "z": -8.0, "label": "Sortida a La Estación"},
		},
	]

	palette = {
		"name": "Almacén de la Estación",
		"colors": {
			"primary": Color(0.24, 0.20, 0.17), "secondary": Color(0.30, 0.24, 0.18),
			"accent": Color(0.62, 0.28, 0.12), "light": Color(0.80, 0.86, 0.92),
			"glow": Color(0.75, 0.86, 1.00), "dark": Color(0.04, 0.045, 0.05),
		},
	}
	zone_aliases = ["estacion_almacen", "almacen"]
	light_projector = &"industrial"
	gi = {"pos": Vector3(0.0, 3.25, 0.0), "size": Vector3(25.4, 6.9, 17.4), "subdiv": 1}
	light_shafts = [
		{"from": Vector3(-11.8, 4.9, -3.0), "to": Vector3(-1.0, 0.2, -1.0), "width": 2.4, "density": 0.013, "color": "light", "emission": 0.018},
		{"from": Vector3(11.8, 4.9, 1.0), "to": Vector3(1.2, 0.2, 2.0), "width": 2.4, "density": 0.013, "color": "light", "emission": 0.018},
		{"from": Vector3(0.0, 6.3, 5.0), "to": Vector3(0.0, 0.2, 5.0), "width": 4.0, "density": 0.012, "color": "accent", "emission": 0.016},
	]
	focal_lights = [
		{"name": "FocalNauAlmacen", "pos": Vector3(0.0, 5.8, 2.5), "target": Vector3(0.0, 0.4, 2.0), "color": "accent", "energy": 1.3, "range": 16.0, "angle": 54.0, "projector": &"industrial", "volumetric": 1.3},
		{"name": "FocalJaulaAlmacen", "pos": Vector3(6.0, 4.8, 5.6), "target": Vector3(9.0, 0.6, 5.6), "color": "light", "energy": 1.1, "range": 11.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.0},
	]
	ambient_life = {
		"seed": 4116, "wall_h": 6.5, "dust": 3, "steam": 1, "drips": 2, "lamps": 2,
		"lamp_kind": "cold", "cables": 1, "drawers": 2, "hum_lamps": true,
	}
	decals = {
		"seed": 1116, "wall_h": 6.5, "walls": 14, "floors": 9,
		"posters": [], "graffiti": 1, "blood": 1,
		"oil": 0.7, "damp": 0.6, "moss": 0.3, "rust": 0.6,
	}
	dressing = {
		"seed": 3116, "papers": 4, "cables": 2, "weeds": 0, "tarps": 2,
		"drapes": 1, "panels": 1,
	}

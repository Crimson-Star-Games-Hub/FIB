extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Ciudad Caos · El Arrabal.

# --- Plànol de Ciudad Caos · El Arrabal (exterior) ---------------------------
# Coordenades de `scripts/caos_arrabal_world.gd` (X −44..+44, Z −38..+46).
# El jugador arriba pel sud (Control de la Carretera) i camina cap al nord:
# el mercat queda a l'oest, les barraques a l'est i la posada al nord-est.
const MAP_ROOMS: Array = [
	{"name": "Control de la Carretera", "floor": 0, "x0": -12.0, "x1": 12.0, "z0": 32.0, "z1": 46.0, "label": "Control", "icon": "gate", "kind": "building", "desc": "Control d'accés a Ciudad Caos, al sud."},
	{"name": "Carrer de la Carretera", "floor": 0, "x0": -8.0, "x1": 8.0, "z0": 22.0, "z1": 32.0, "label": false, "kind": "street", "desc": "Carrer que puja del control cap al mercat."},
	{"name": "Mercado de la Chapa", "floor": 0, "x0": -34.0, "x1": 4.0, "z0": -8.0, "z1": 22.0, "label": "Mercado", "icon": "market", "kind": "building", "desc": "Mercado de la Chapa, a l'oest."},
	{"name": "Cobertizo", "floor": 0, "x0": -44.0, "x1": -34.0, "z0": -8.0, "z1": 18.0, "label": "Cobertizo", "icon": "house", "kind": "building", "desc": "Cobertizo, al costat de ponent del mercat."},
	{"name": "Plaza del Arrabal", "floor": 0, "x0": 4.0, "x1": 16.0, "z0": -12.0, "z1": 24.0, "label": false, "icon": "plaza", "kind": "plaza", "desc": "Plaça del Arrabal, al centre."},
	{"name": "Barracas del Barranco", "floor": 0, "x0": 16.0, "x1": 44.0, "z0": -12.0, "z1": 24.0, "label": "Barracas", "icon": "tent", "kind": "building", "desc": "Barracas del Barranco, a l'est."},
	{"name": "Posada", "floor": 0, "x0": 4.0, "x1": 30.0, "z0": -38.0, "z1": -12.0, "label": "Posada", "icon": "motel", "kind": "building", "desc": "Posada del Arrabal, al nord-est."},
	{"name": "Paso al Casco Viejo", "floor": 0, "x0": -4.0, "x1": 4.0, "z0": -38.0, "z1": -8.0, "label": false, "kind": "street", "desc": "Pas que surt cap al Casco Viejo."},
]


func _init() -> void:
	id = "caos_arrabal"
	scene = "res://scenes/caos_arrabal.tscn"
	title = "CIUDAD CAOS"
	card_title = "Ciudad Caos · El Arrabal"
	zone = "caos_arrabal"
	weather_zone = "ciudad_caos"
	ambience = &"exterior"
	provincial = &"ciudad_caos"
	default_arrival = &"caos_arrabal_from_raso"

	map = {
		"name": "Ciudad Caos · El Arrabal",
		"floors": ["EXTERIORS"],
		"bounds": {"x0": -44.0, "x1": 44.0, "z0": -38.0, "z1": 46.0},
		"rooms": MAP_ROOMS,
		"stairs": [],
		"voids": {},
	}

	arrivals = {
		# Ciudad Caos: el jugador arriba a El Arrabal pel control de la carretera
		# (sud del districte) mirant cap al nord, i en torna a El Raso cap a la
		# carretera de llevant.
		"caos_arrabal_from_raso": {
			"position": Vector3(0.0, 0.2, 40.5),
			"yaw": 0.0,
		},
		"caos_arrabal_from_epilogue": {
			"position": Vector3(0.0, 0.2, 40.5),
			"yaw": 0.0,
		},
		"fast_travel_caos": {
			"position": Vector3(0.0, 0.2, 40.5),
			"yaw": 0.0,
		},
		"caos_arrabal_from_casco": {
			"position": Vector3(0.0, 0.2, -30.0),
			"yaw": PI,
		},
	}
	portals = [
		{
			"id": "raso_ciudad_caos",
			"a": {"map": "raso", "floor": 0, "x": 79.4, "z": 76.0, "label": "Ciudad Caos"},
			"b": {"map": "caos_arrabal", "floor": 0, "x": 0.0, "z": 40.5, "label": "Carretera de El Raso"},
		},
	]

	palette = {
		"name": "Ciudad Caos · El Arrabal",
		"colors": {
			"primary": Color(0.36, 0.34, 0.30), "secondary": Color(0.42, 0.30, 0.20),
			"accent": Color(0.68, 0.30, 0.14), "light": Color(0.98, 0.86, 0.66),
			"glow": Color(1.00, 0.68, 0.34), "dark": Color(0.065, 0.06, 0.055),
		},
	}
	zone_aliases = ["ciudad_caos", "caos"]
	light_projector = &"street"
	light_shafts = [
		{"from": Vector3(-14.0, 4.2, 5.5), "to": Vector3(-14.0, 0.2, 5.5), "width": 3.2, "density": 0.011, "color": "glow", "emission": 0.014},
		{"from": Vector3(0.0, 5.0, 28.0), "to": Vector3(0.0, 0.2, 28.0), "width": 2.6, "density": 0.010, "color": "light", "emission": 0.012},
	]
	focal_lights = [
		{"name": "FocalMercadoArrabal", "pos": Vector3(-14.0, 4.6, 5.5), "target": Vector3(-14.0, 0.0, 5.5), "color": "glow", "energy": 1.1, "range": 14.0, "angle": 58.0, "projector": &"street"},
		{"name": "FocalControlArrabal", "pos": Vector3(0.0, 5.2, 36.0), "target": Vector3(0.0, 0.0, 36.0), "color": "light", "energy": 0.9, "range": 13.0, "angle": 56.0, "projector": &"street"},
	]
	ambient_life = {
		"seed": 4204, "exterior": true, "dust": 3, "insects": 2, "steam": 0, "drips": 0,
		"insect_amount": 18, "insect_radius": 4.5,
		"dust_centers": [Vector3(-14.0, 3.2, 6.0), Vector3(22.0, 2.8, 4.0),
			Vector3(0.0, 3.0, 34.0)],
		"insect_centers": [Vector3(24.0, 1.0, 10.0), Vector3(-20.0, 1.0, 16.0)],
		"audio_focus": [
			[&"fire", Vector3(-15.0, 1.0, 8.0), -13.0, 4.0, 20.0],
			[&"wind", Vector3(0.0, 3.2, 16.0), -18.0, 7.0, 46.0],
			[&"hum", Vector3(26.0, 2.0, 2.0), -24.0, 4.0, 14.0],
		],
	}
	decals = {
		"seed": 1204, "exterior": true, "floors": 26,
		"floor_rects": [[-30.0, -6.0, 4.0, 22.0], [-6.0, 22.0, 6.0, 44.0],
			[16.0, -12.0, 40.0, 22.0], [4.0, -20.0, 26.0, -12.0]],
		"floor_kinds": ["oil_stain", "crack", "damp_stain", "blood_stain",
			"crack", "damp_stain", "oil_stain", "blood_stain"],
	}
	dressing = {
		"seed": 3204, "exterior": true,
		"floor_rects": [[-30.0, -6.0, 4.0, 22.0], [16.0, -12.0, 40.0, 22.0],
			[-10.0, 22.0, 10.0, 42.0]],
		"papers": 8, "cables": 0, "weeds": 11, "tarps": 2, "drapes": 0, "panels": 0,
	}
	puddles = [
		Vector3(-10.0, 0.05, 16.0), Vector3(2.0, 0.05, 28.0),
		Vector3(-18.0, 0.05, 6.0), Vector3(24.0, 0.05, 4.0),
		Vector3(16.0, 0.05, -12.0), Vector3(0.0, 0.05, 38.0),
	]

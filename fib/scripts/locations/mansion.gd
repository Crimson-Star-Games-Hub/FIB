extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Mansió · El Banquet.

# --- Plànol de la mansió (introducció) ---------------------------------------
const MAP_ROOMS: Array = [
	# ---- Planta baixa (0) ----
	{"name": "Vestíbul", "floor": 0, "x0": -14.0, "x1": 14.0, "z0": -5.0, "z1": 22.0, "kind": "room", "desc": "Rebedor principal de la mansió; l'escala puja a la galeria de la planta primera."},
	{"name": "Sala de banquets", "floor": 0, "x0": -34.0, "x1": -14.0, "z0": -5.0, "z1": 28.0, "kind": "room", "desc": "Sala de banquets de l'ala oest, preparada per al sopar de la introducció."},
	{"name": "Saló de ball", "floor": 0, "x0": 14.0, "x1": 34.0, "z0": -5.0, "z1": 28.0, "kind": "room", "desc": "Gran saló de ball de l'ala est, obert al vestíbul."},
	{"name": "Rebedor", "floor": 0, "x0": -14.0, "x1": 14.0, "z0": 22.0, "z1": 28.0, "kind": "room", "desc": "Rebedor posterior entre el vestíbul i el darrere de la casa."},
	{"name": "Cuina", "floor": 0, "x0": -34.0, "x1": -3.0, "z0": -33.0, "z1": -5.0, "kind": "room", "desc": "Cuina de la planta baixa, al nord-oest."},
	{"name": "Rebost", "floor": 0, "x0": 3.0, "x1": 34.0, "z0": -33.0, "z1": -5.0, "kind": "room", "desc": "Rebost i magatzem de queviures, al nord-est."},
	{"name": "Passadís de servei", "floor": 0, "x0": -3.0, "x1": 3.0, "z0": -33.0, "z1": -5.0, "kind": "corridor", "desc": "Passadís estret que uneix la cuina, el rebost i el vestíbul."},
	# ---- Planta primera (1) ----
	{"name": "Galeria nord", "floor": 1, "x0": -14.0, "x1": 14.0, "z0": -8.0, "z1": -5.0, "kind": "corridor", "desc": "Galeria de la planta primera que recorre la façana nord."},
	{"name": "Galeria sud", "floor": 1, "x0": -14.0, "x1": 14.0, "z0": 22.0, "z1": 28.0, "kind": "corridor", "desc": "Galeria de la planta primera que recorre la façana sud."},
	{"name": "Galeria oest", "floor": 1, "x0": -17.0, "x1": -14.0, "z0": -8.0, "z1": 28.0, "kind": "corridor", "desc": "Galeria oest de la planta primera, sobre les sales de banquets i el rebedor."},
	{"name": "Galeria est", "floor": 1, "x0": 14.0, "x1": 17.0, "z0": -8.0, "z1": 28.0, "kind": "corridor", "desc": "Galeria est de la planta primera, sobre el saló de ball."},
	{"name": "Despatx privat (VIP)", "floor": 1, "x0": -34.0, "x1": -3.0, "z0": -33.0, "z1": -8.0, "kind": "room", "desc": "Despatx privat de la planta primera, a l'ala nord-oest."},
	{"name": "Passadís planta alta", "floor": 1, "x0": -3.0, "x1": 3.0, "z0": -33.0, "z1": -8.0, "kind": "corridor", "desc": "Passadís de la planta alta que mena a les habitacions del nord."},
	{"name": "Convidats NE·oest", "floor": 1, "x0": 3.0, "x1": 18.0, "z0": -33.0, "z1": -8.0, "kind": "room", "desc": "Habitació de convidats al nord-est, banda oest."},
	{"name": "Convidats NE·est", "floor": 1, "x0": 18.0, "x1": 34.0, "z0": -33.0, "z1": -8.0, "kind": "room", "desc": "Habitació de convidats al nord-est, banda est."},
	{"name": "Convidats oest·nord", "floor": 1, "x0": -34.0, "x1": -17.0, "z0": -8.0, "z1": 9.0, "kind": "room", "desc": "Habitació de convidats al nord de l'ala oest."},
	{"name": "Convidats oest·sud", "floor": 1, "x0": -34.0, "x1": -17.0, "z0": 9.0, "z1": 28.0, "kind": "room", "desc": "Habitació de convidats al sud de l'ala oest."},
	{"name": "Convidats est·nord", "floor": 1, "x0": 17.0, "x1": 34.0, "z0": -8.0, "z1": 9.0, "kind": "room", "desc": "Habitació de convidats al nord de l'ala est."},
	{"name": "Convidats est·sud", "floor": 1, "x0": 17.0, "x1": 34.0, "z0": 9.0, "z1": 28.0, "kind": "room", "desc": "Habitació de convidats al sud de l'ala est."},
]

# Buit del vestíbul (doble alçada) vist des de la planta primera.
const MAP_VOID := {"x0": -14.0, "x1": 14.0, "z0": -5.0, "z1": 22.0}

# Escales, per orientar-se en pujar/baixar.
const MAP_STAIRS: Array = [
	{"floor": 0, "x0": -5.0, "x1": 5.0, "z0": -5.0, "z1": 2.0, "label": "Escala ↑", "desc": "Escala principal que puja del vestíbul a la planta primera.", "to": 1},
	{"floor": 1, "x0": -5.0, "x1": 5.0, "z0": -8.0, "z1": -5.0, "label": "Escala ↓", "desc": "Escala que baixa de la galeria nord al vestíbul.", "to": 0},
]


func _init() -> void:
	id = "mansion"
	scene = "res://scenes/main.tscn"
	title = "EL BANQUET"
	card_title = "Mansió · El Banquet"
	zone = "mansion"
	footsteps = &"wood"
	ambience = &"interior"

	map = {
		"name": "Mansió del Banquet",
		"floors": ["PLANTA BAIXA", "PLANTA PRIMERA"],
		"bounds": {"x0": -34.0, "x1": 34.0, "z0": -33.0, "z1": 28.0},
		"rooms": MAP_ROOMS,
		"stairs": MAP_STAIRS,
		"voids": {1: MAP_VOID},
		"void_label": "Vestíbul (buit)",
	}

	palette = {
		"name": "Mansió",
		"colors": {
			"primary": Color(0.16, 0.14, 0.13), "secondary": Color(0.28, 0.22, 0.16),
			"accent": Color(0.72, 0.50, 0.20), "light": Color(1.00, 0.86, 0.64),
			"glow": Color(1.00, 0.74, 0.38), "dark": Color(0.055, 0.048, 0.045),
		},
	}
	zone_aliases = ["mansion_scene"]
	light_projector = &"deco"
	gi = {"pos": Vector3(0.0, 6.7, -2.5), "size": Vector3(68.5, 14.0, 62.5), "subdiv": 0}
	light_shafts = [
		{"from": Vector3(-24.0, 4.2, 27.3), "to": Vector3(-20.5, 0.6, 20.5), "width": 2.6, "density": 0.020, "color": "light", "emission": 0.025},
		{"from": Vector3(24.0, 4.2, 27.3), "to": Vector3(20.5, 0.6, 20.5), "width": 2.6, "density": 0.020, "color": "light", "emission": 0.025},
		{"from": Vector3(-33.3, 4.2, 10.0), "to": Vector3(-27.0, 0.8, 10.0), "width": 2.2, "density": 0.018, "color": "glow", "emission": 0.02},
		{"from": Vector3(33.3, 4.2, 10.0), "to": Vector3(27.0, 0.8, 10.0), "width": 2.2, "density": 0.018, "color": "glow", "emission": 0.02},
		{"from": Vector3(-33.3, 10.4, -2.0), "to": Vector3(-26.0, 6.2, -2.0), "width": 2.0, "density": 0.016, "color": "glow", "emission": 0.018},
	]
	focal_lights = [
		{"name": "FocalBanquet", "pos": Vector3(-24.0, 5.9, 11.5), "color": "light", "energy": 1.5, "range": 16.0, "angle": 46.0, "projector": &"deco", "volumetric": 1.2},
		{"name": "FocalBall", "pos": Vector3(24.0, 5.9, 11.5), "color": "light", "energy": 1.5, "range": 16.0, "angle": 46.0, "projector": &"deco", "volumetric": 1.2},
	]
	ambient_life = {
		"seed": 4101, "wall_h": 5.2, "dust": 3, "steam": 0, "drips": 0, "lamps": 1,
		"lamp_kind": "warm", "cables": 0, "drawers": 1, "hearth": true, "hum_lamps": true,
	}
	decals = {
		"seed": 1101, "wall_h": 5.2, "walls": 20, "floors": 9,
		"posters": ["poster_voluntarios"], "graffiti": 0, "blood": 0,
		"oil": 0.2, "damp": 0.5, "moss": 0.25, "rust": 0.1,
	}
	dressing = {
		"seed": 3101, "papers": 5, "cables": 1, "weeds": 0, "tarps": 1, "drapes": 3,
		"panels": 1, "hearth_room": "Vestíbul", "hearth_attempts": 18,
	}

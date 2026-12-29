extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Ajuntament de El Raso.

# --- Plànol de l'Ajuntament de El Raso (interior, 4 plantes) ------------------
# Coordenades de `scripts/ajuntament_world.gd` (X −10..+10, Z −9..+9). El buit
# central (atri) és obert de la planta primera cap amunt i l'escala ocupa
# l'ala oest.
const MAP_ROOMS: Array = [
	# ---- Planta baixa (0) ----
	{"name": "Vestíbul", "floor": 0, "x0": -10.0, "x1": 10.0, "z0": 4.0, "z1": 9.0, "kind": "room", "desc": "Vestíbul de l'ajuntament, davant del carrer."},
	{"name": "Hall central", "floor": 0, "x0": -3.0, "x1": 3.0, "z0": -4.0, "z1": 4.0, "kind": "corridor", "desc": "Hall central, sota l'atri."},
	{"name": "Oficina de registre", "floor": 0, "x0": 3.0, "x1": 10.0, "z0": -4.0, "z1": 4.0, "kind": "room", "desc": "Oficina de registre municipal."},
	{"name": "Sala de plens", "floor": 0, "x0": -10.0, "x1": 10.0, "z0": -9.0, "z1": -4.0, "kind": "room", "desc": "Sala de plens, al fons de la planta baixa."},
	# ---- Planta primera (1) ----
	{"name": "Secretaria", "floor": 1, "x0": -10.0, "x1": 10.0, "z0": -9.0, "z1": -4.0, "kind": "room", "desc": "Secretaria municipal, al fons de la primera planta."},
	{"name": "Galeria oest (1a)", "floor": 1, "x0": -5.9, "x1": -3.0, "z0": -4.0, "z1": 4.0, "kind": "corridor", "desc": "Galeria oest de la planta primera, vora l'atri."},
	{"name": "Despatx de regidors", "floor": 1, "x0": 3.0, "x1": 10.0, "z0": -4.0, "z1": 4.0, "kind": "room", "desc": "Despatx dels regidors, a l'est de l'atri."},
	{"name": "Sala de reunions", "floor": 1, "x0": -10.0, "x1": 10.0, "z0": 4.0, "z1": 9.0, "kind": "room", "desc": "Sala de reunions de la primera planta."},
	# ---- Planta segona (2) ----
	{"name": "Biblioteca municipal", "floor": 2, "x0": -10.0, "x1": 10.0, "z0": -9.0, "z1": -4.0, "kind": "room", "desc": "Biblioteca municipal, al fons de la segona planta."},
	{"name": "Galeria oest (2a)", "floor": 2, "x0": -5.9, "x1": -3.0, "z0": -4.0, "z1": 4.0, "kind": "corridor", "desc": "Galeria oest de la planta segona, vora l'atri."},
	{"name": "Oficina d'urbanisme", "floor": 2, "x0": 3.0, "x1": 10.0, "z0": -4.0, "z1": 4.0, "kind": "room", "desc": "Oficina d'urbanisme, a l'est de l'atri."},
	{"name": "Sala d'exposicions", "floor": 2, "x0": -10.0, "x1": 10.0, "z0": 4.0, "z1": 9.0, "kind": "room", "desc": "Sala d'exposicions de la segona planta."},
	# ---- Planta tercera (3), la de dalt de tot ----
	{"name": "Despatx de l'Alcalde", "floor": 3, "x0": -10.0, "x1": 10.0, "z0": -9.0, "z1": -4.0, "icon": "town_hall", "kind": "room", "desc": "Despatx de l'Alcalde, al fons de la planta de dalt."},
	{"name": "Galeria oest (3a)", "floor": 3, "x0": -5.9, "x1": -3.0, "z0": -4.0, "z1": 4.0, "kind": "corridor", "desc": "Galeria oest de la tercera planta, vora l'atri."},
	{"name": "Antesala de l'Alcalde", "floor": 3, "x0": 3.0, "x1": 10.0, "z0": -4.0, "z1": 4.0, "kind": "room", "desc": "Antesala del despatx de l'Alcalde."},
	{"name": "Sala de descans", "floor": 3, "x0": -10.0, "x1": 10.0, "z0": 4.0, "z1": 9.0, "kind": "room", "desc": "Sala de descans de la planta de dalt."},
]

const MAP_VOID := {"x0": -3.0, "x1": 3.0, "z0": -4.0, "z1": 4.0}

const MAP_STAIRS: Array = [
	{"floor": 0, "x0": -9.9, "x1": -5.9, "z0": -4.4, "z1": 0.6, "label": "Escala ↑", "desc": "Escala que puja de la planta baixa a la primera.", "to": 1},
	{"floor": 1, "x0": -9.9, "x1": -5.9, "z0": -4.4, "z1": 0.6, "label": "Escala ↕", "desc": "Escala entre la primera i la segona planta, a l'ala oest de l'atri.", "to": 2},
	{"floor": 2, "x0": -9.9, "x1": -5.9, "z0": -4.4, "z1": 0.6, "label": "Escala ↕", "desc": "Escala entre la segona i la tercera planta, a l'ala oest de l'atri.", "to": 3},
	{"floor": 3, "x0": -9.9, "x1": -5.9, "z0": -4.4, "z1": 0.6, "label": "Escala ↓", "desc": "Escala que baixa de la planta de dalt.", "to": 2},
]


func _init() -> void:
	id = "ajuntament"
	scene = "res://scenes/ajuntament.tscn"
	title = "AJUNTAMENT DE EL RASO"
	card_title = "Ajuntament de El Raso"
	zone = "ajuntament"
	footsteps = &"stone"
	ambience = &"interior"

	map = {
		"name": "Ajuntament de El Raso",
		"floors": ["PLANTA BAIXA", "PLANTA PRIMERA", "PLANTA SEGONA", "PLANTA TERCERA"],
		"bounds": {"x0": -10.0, "x1": 10.0, "z0": -9.0, "z1": 9.0},
		"rooms": MAP_ROOMS,
		"stairs": MAP_STAIRS,
		"voids": {1: MAP_VOID, 2: MAP_VOID, 3: MAP_VOID},
		"void_label": "Atri (buit)",
		"floor_height": 3.8,
	}
	visit_zones = [{"map": "raso", "room": "Ajuntament"}]

	arrivals = {
		# Vestíbul, just endins de la porta principal.
		"ajuntament_from_raso": {
			"position": Vector3(0.0, 0.2, 7.2),
			"yaw": 0.0,
		},
	}
	portals = [
		{
			"id": "raso_ajuntament",
			"a": {"map": "raso", "floor": 0, "x": 19.0, "z": -30.3, "label": "Ajuntament"},
			"b": {"map": "ajuntament", "floor": 0, "x": 0.0, "z": 8.15, "label": "Sortida a El Raso"},
		},
	]

	palette = {
		"name": "Ajuntament",
		"colors": {
			"primary": Color(0.30, 0.31, 0.30), "secondary": Color(0.38, 0.30, 0.20),
			"accent": Color(0.68, 0.48, 0.18), "light": Color(0.98, 0.90, 0.72),
			"glow": Color(0.95, 0.76, 0.42), "dark": Color(0.075, 0.075, 0.07),
		},
	}
	light_projector = &"skylight"
	gi = {"pos": Vector3(0.0, 7.6, 0.0), "size": Vector3(22.0, 16.4, 22.0), "subdiv": 1}
	light_shafts = [
		{"from": Vector3(0.0, 15.2, 0.0), "to": Vector3(0.0, 4.2, 0.0), "width": 5.0, "density": 0.018, "color": "light", "emission": 0.025},
		{"from": Vector3(-9.7, 7.0, 4.6), "to": Vector3(-5.5, 2.0, 4.6), "width": 2.0, "density": 0.016, "color": "glow", "emission": 0.018},
	]
	focal_lights = [
		{"name": "FocalAtrium", "pos": Vector3(0.0, 14.6, 0.0), "color": "light", "energy": 2.0, "range": 24.0, "angle": 48.0, "projector": &"skylight", "shadow": true, "volumetric": 2.2},
	]
	ambient_life = {
		"seed": 4104, "wall_h": 3.35, "dust": 2, "steam": 0, "drips": 1, "lamps": 1,
		"lamp_kind": "warm", "cables": 0, "drawers": 1, "hum_lamps": true,
	}
	decals = {
		"seed": 1104, "wall_h": 3.35, "walls": 16, "floors": 8,
		"posters": ["poster_voluntarios", "poster_mercado"], "graffiti": 1, "blood": 0,
		"oil": 0.0, "damp": 0.6, "moss": 0.3, "rust": 0.0,
	}
	dressing = {
		"seed": 3104, "papers": 4, "cables": 1, "weeds": 0, "tarps": 0, "drapes": 1, "panels": 1,
	}

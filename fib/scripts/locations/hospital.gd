extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Hospital Central.

# --- Plànol de l'Hospital Central (joc principal) ----------------------------
# Coordenades del món de `scripts/game_world.gd` (X −32..+32, Z −28..+28).
# Si es canvia l'estructura de l'hospital, actualitzar aquestes sales.
const MAP_ROOMS: Array = [
	{"name": "Magatzem oest", "floor": 0, "x0": -32.0, "x1": -8.0, "z0": -28.0, "z1": -6.0, "kind": "room", "desc": "Magatzem de subministraments de l'ala oest de l'hospital."},
	{"name": "Sala de recuperació", "floor": 0, "x0": -32.0, "x1": -8.0, "z0": -6.0, "z1": 14.0, "kind": "room", "desc": "Sala de llits de l'ala oest, entre els magatzems i el passadís central."},
	{"name": "Sala de recuperació sud", "floor": 0, "x0": -20.0, "x1": -8.0, "z0": 14.0, "z1": 28.0, "kind": "room", "desc": "Ampliació sud de la sala de recuperació, vora la consulta externa."},
	{"name": "Consulta externa", "floor": 0, "x0": -32.0, "x1": -20.0, "z0": 14.0, "z1": 28.0, "kind": "room", "desc": "Consulta per a pacients externs, a l'extrem sud-oest."},
	{"name": "Passadís central", "floor": 0, "x0": -8.0, "x1": 8.0, "z0": -28.0, "z1": 28.0, "kind": "corridor", "desc": "Passadís central que travessa l'hospital de nord a sud."},
	{"name": "Quiròfan", "floor": 0, "x0": 8.0, "x1": 32.0, "z0": -28.0, "z1": -6.0, "kind": "room", "desc": "Quiròfan de l'ala est, al costat de la recepció."},
	{"name": "Recepció", "floor": 0, "x0": 8.0, "x1": 32.0, "z0": -6.0, "z1": 14.0, "icon": "hospital", "kind": "room", "desc": "Recepció de l'hospital, entre el quiròfan i la sala d'espera."},
	{"name": "Sala d'espera", "floor": 0, "x0": 8.0, "x1": 20.0, "z0": 14.0, "z1": 28.0, "kind": "room", "desc": "Sala d'espera de l'ala sud-est."},
	{"name": "Magatzem est", "floor": 0, "x0": 20.0, "x1": 32.0, "z0": 14.0, "z1": 28.0, "kind": "room", "desc": "Magatzem de l'extrem sud-est de l'hospital."},
]

# L'Hospital Central només té accessible la planta baixa. L'escala cap a la
# planta 1 existeix, però el desprendiment la talla; els ascensors no funcionen.
const MAP_STAIRS: Array = [
	{"floor": 0, "x0": -8.0, "x1": -4.2, "z0": -2.5, "z1": 7.5, "label": "Escala tallada ▲", "desc": "Escala cap a la planta superior, tallada pel desprendiment."},
]


func _init() -> void:
	id = "hospital"
	scene = "res://scenes/game.tscn"
	title = "HOSPITAL CENTRAL"
	card_title = "Hospital Central"
	zone = "hospital"
	footsteps = &"concrete"
	ambience = &"interior"

	map = {
		"name": "Hospital Central",
		"floors": ["PLANTA BAIXA"],
		"bounds": {"x0": -32.0, "x1": 32.0, "z0": -28.0, "z1": 28.0},
		"rooms": MAP_ROOMS,
		"stairs": MAP_STAIRS,
		"voids": {},
	}
	visit_zones = [{"map": "raso", "room": "Hospital General"}]

	arrivals = {
		# Dins del passadís central, davant de la porta de sortida.
		"hospital_from_raso": {
			"position": Vector3(-6.0, 0.2, 25.6),
			"yaw": PI,
		},
	}
	portals = [
		{
			"id": "raso_hospital",
			"a": {"map": "raso", "floor": 0, "x": -6.0, "z": -70.3, "label": "Hospital General"},
			"b": {"map": "hospital", "floor": 0, "x": -6.0, "z": 26.9, "label": "Sortida a El Raso"},
		},
	]

	palette = {
		"name": "Hospital",
		"colors": {
			"primary": Color(0.42, 0.50, 0.46), "secondary": Color(0.55, 0.56, 0.52),
			"accent": Color(0.56, 0.18, 0.16), "light": Color(0.80, 0.94, 0.86),
			"glow": Color(0.58, 0.92, 0.74), "dark": Color(0.10, 0.15, 0.14),
		},
	}
	zone_aliases = ["hospital_scene"]
	light_projector = &"industrial"
	gi = {"pos": Vector3(0.0, 3.8, 0.0), "size": Vector3(65.0, 8.2, 57.0), "subdiv": 1}
	light_shafts = [
		{"from": Vector3(20.0, 6.6, -16.0), "to": Vector3(20.0, 0.3, -16.0), "width": 2.6, "density": 0.028, "color": "light", "emission": 0.035},
		{"from": Vector3(-31.4, 4.5, -2.0), "to": Vector3(-26.5, 0.5, -2.0), "width": 2.2, "density": 0.018, "color": "light", "emission": 0.02},
		{"from": Vector3(-12.0, 4.6, 27.4), "to": Vector3(-12.0, 0.5, 22.5), "width": 2.4, "density": 0.018, "color": "light", "emission": 0.02},
		{"from": Vector3(0.0, 5.2, 27.4), "to": Vector3(0.0, 0.5, 22.5), "width": 2.2, "density": 0.016, "color": "glow", "emission": 0.018},
	]
	focal_lights = [
		{"name": "FocalPassadisNord", "pos": Vector3(0.0, 5.45, -8.0), "color": "light", "energy": 0.95, "range": 9.0, "angle": 40.0, "projector": &"industrial", "volumetric": 1.2},
		{"name": "FocalPassadisSud", "pos": Vector3(0.0, 5.45, 14.0), "color": "light", "energy": 0.95, "range": 9.0, "angle": 40.0, "projector": &"industrial", "volumetric": 1.2},
	]
	ambient_life = {
		"seed": 4102, "wall_h": 6.2, "dust": 3, "steam": 0, "drips": 2, "lamps": 2,
		"lamp_kind": "cold", "cables": 0, "drawers": 1, "hum_lamps": true,
	}
	decals = {
		"seed": 1102, "wall_h": 6.2, "walls": 26, "floors": 12,
		"posters": ["poster_hospital", "poster_hospital", "poster_voluntarios"],
		"graffiti": 1, "blood": 2,
		"oil": 0.5, "damp": 0.9, "moss": 0.45, "rust": 0.6,
	}
	dressing = {
		"seed": 3102, "papers": 7, "cables": 3, "weeds": 0, "tarps": 0, "drapes": 2, "panels": 0,
	}

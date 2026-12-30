extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Motel de El Raso.

# --- Plànol del Motel de El Raso (interior) ----------------------------------
# Coordenades de `scripts/motel_world.gd` i `scripts/motel_upper_floor.gd`
# (X −18..15, Z −14..14) en dues plantes. Planta baixa: recepció a l'oest,
# passadís central i habitacions 1..6 (la 3 és d'en Jonatan). Planta alta: replà
# sobre la recepció amb l'escala interior al racó nord-oest i la porta del
# balcó, passadís i habitacions 7..12.
const MAP_ROOMS: Array = [
	{"name": "Recepció", "floor": 0, "x0": -18.0, "x1": -6.0, "z0": -14.0, "z1": 14.0, "icon": "motel", "kind": "room", "desc": "Recepció del motel, a ponent; l'escala puja al replà de la planta alta."},
	{"name": "Passadís", "floor": 0, "x0": -6.0, "x1": 15.0, "z0": -3.0, "z1": 3.0, "kind": "corridor", "desc": "Passadís de la planta baixa, amb les habitacions 1 a 6."},
	{"name": "Habitació 1", "floor": 0, "x0": -6.0, "x1": 1.0, "z0": 3.0, "z1": 14.0, "kind": "room", "desc": "Habitació 1 de la planta baixa."},
	{"name": "Habitació 2", "floor": 0, "x0": 1.0, "x1": 8.0, "z0": 3.0, "z1": 14.0, "kind": "room", "desc": "Habitació 2 de la planta baixa."},
	{"name": "Habitació 3 (Jonatan)", "floor": 0, "x0": 8.0, "x1": 15.0, "z0": 3.0, "z1": 14.0, "kind": "room", "desc": "Habitació 3 de la planta baixa, al fons del passadís (hi és en Jonatan)."},
	{"name": "Habitació 4", "floor": 0, "x0": -6.0, "x1": 1.0, "z0": -14.0, "z1": -3.0, "kind": "room", "desc": "Habitació 4 de la planta baixa."},
	{"name": "Habitació 5", "floor": 0, "x0": 1.0, "x1": 8.0, "z0": -14.0, "z1": -3.0, "kind": "room", "desc": "Habitació 5 de la planta baixa."},
	{"name": "Habitació 6", "floor": 0, "x0": 8.0, "x1": 15.0, "z0": -14.0, "z1": -3.0, "kind": "room", "desc": "Habitació 6 de la planta baixa. S'hi pot construir."},
	{"name": "Replà de l'escala", "floor": 1, "x0": -18.0, "x1": -6.0, "z0": -14.0, "z1": 14.0, "kind": "corridor", "desc": "Replà de l'escala a la planta alta, sobre la recepció."},
	{"name": "Passadís (planta alta)", "floor": 1, "x0": -6.0, "x1": 15.0, "z0": -3.0, "z1": 3.0, "kind": "corridor", "desc": "Passadís de la planta alta, amb les habitacions 7 a 12."},
	{"name": "Habitació 7", "floor": 1, "x0": -6.0, "x1": 1.0, "z0": 3.0, "z1": 14.0, "kind": "room", "desc": "Habitació 7 de la planta alta."},
	{"name": "Habitació 8", "floor": 1, "x0": 1.0, "x1": 8.0, "z0": 3.0, "z1": 14.0, "kind": "room", "desc": "Habitació 8 de la planta alta."},
	{"name": "Habitació 9", "floor": 1, "x0": 8.0, "x1": 15.0, "z0": 3.0, "z1": 14.0, "kind": "room", "desc": "Habitació 9 de la planta alta."},
	{"name": "Habitació 10", "floor": 1, "x0": -6.0, "x1": 1.0, "z0": -14.0, "z1": -3.0, "kind": "room", "desc": "Habitació 10 de la planta alta."},
	{"name": "Habitació 11", "floor": 1, "x0": 1.0, "x1": 8.0, "z0": -14.0, "z1": -3.0, "kind": "room", "desc": "Habitació 11 de la planta alta."},
	{"name": "Habitació 12", "floor": 1, "x0": 8.0, "x1": 15.0, "z0": -14.0, "z1": -3.0, "kind": "room", "desc": "Habitació 12 de la planta alta."},
]

const MAP_VOID := {"x0": -18.0, "x1": -11.9, "z0": -14.0, "z1": -11.25}

const MAP_STAIRS: Array = [
	{"floor": 0, "x0": -18.0, "x1": -11.9, "z0": -14.0, "z1": -11.25, "label": "Escala ▲", "desc": "Escala interior que puja al replà de la planta alta.", "to": 1},
	{"floor": 1, "x0": -18.0, "x1": -11.9, "z0": -14.0, "z1": -11.25, "label": "Escala ▼", "desc": "Escala que baixa al vestíbul de la recepció.", "to": 0},
]


func _init() -> void:
	id = "motel"
	scene = "res://scenes/motel.tscn"
	title = "MOTEL"
	card_title = "Motel de El Raso"
	zone = "motel"
	footsteps = &"carpet"
	ambience = &"interior"
	default_arrival = &"motel_from_raso"

	map = {
		"name": "Motel de El Raso",
		"floors": ["PLANTA BAIXA", "PLANTA ALTA"],
		"bounds": {"x0": -18.0, "x1": 15.0, "z0": -14.0, "z1": 14.0},
		"rooms": MAP_ROOMS,
		"stairs": MAP_STAIRS,
		"voids": {1: MAP_VOID},
		"void_label": "Escala (buit)",
		"floor_height": 4.4,
	}
	visit_zones = [{"map": "raso", "room": "Motel"}]

	arrivals = {
		# Motel: accés ràpid a la planta alta per l'escala exterior i sortida al
		# balcó des de la porta única de dalt. La posició de tornada queda sobre la
		# llosa del balcó (y = 4,31 + marge), així que no s'ha d'ajustar al terreny.
		"motel_upper_from_raso": {
			"position": Vector3(-17.0, 4.6, 10.0),
			"yaw": -PI * 0.5,
		},
		# Recepció, mirant cap al passadís (est).
		"motel_from_raso": {
			"position": Vector3(-17.0, 0.2, 0.0),
			"yaw": -PI * 0.5,
		},
	}
	portals = [
		{
			"id": "raso_motel",
			"a": {"map": "raso", "floor": 0, "x": 34.6, "z": 5.0, "label": "Motel"},
			"b": {"map": "motel", "floor": 0, "x": -17.3, "z": 0.0, "label": "Sortida a El Raso"},
		},
		{
			"id": "raso_motel_upper",
			"a": {"map": "raso", "floor": 0, "x": 35.0, "z": 12.0, "label": "Motel (balcó)"},
			"b": {"map": "motel", "floor": 1, "x": -17.3, "z": 10.0, "label": "Sortida al balcó"},
		},
	]

	palette = {
		"name": "Motel",
		"colors": {
			"primary": Color(0.30, 0.22, 0.20), "secondary": Color(0.46, 0.34, 0.24),
			"accent": Color(0.78, 0.26, 0.42), "light": Color(1.00, 0.82, 0.66),
			"glow": Color(1.00, 0.38, 0.58), "dark": Color(0.085, 0.06, 0.07),
		},
	}
	light_projector = &"industrial"
	gi = {"pos": Vector3(-1.5, 3.9, 0.0), "size": Vector3(34.0, 9.2, 29.0), "subdiv": 0}
	light_shafts = [
		{"from": Vector3(-11.5, 3.35, 0.0), "to": Vector3(-11.5, 0.2, 0.0), "width": 2.2, "density": 0.020, "color": "glow", "emission": 0.025},
		{"from": Vector3(-3.5, 2.85, 0.0), "to": Vector3(-3.5, 0.2, 0.0), "width": 1.5, "density": 0.018, "color": "glow", "emission": 0.022},
		{"from": Vector3(8.5, 2.85, 0.0), "to": Vector3(8.5, 0.2, 0.0), "width": 1.5, "density": 0.018, "color": "glow", "emission": 0.022},
		{"from": Vector3(-17.4, 2.2, -2.5), "to": Vector3(-12.8, 0.4, -2.5), "width": 1.6, "density": 0.016, "color": "light", "emission": 0.018},
	]
	focal_lights = [
		{"name": "FocalRecepcio", "pos": Vector3(-11.5, 3.45, 0.0), "color": "glow", "energy": 1.35, "range": 11.0, "angle": 42.0, "projector": &"industrial", "volumetric": 1.3},
		{"name": "FocalPassadisOest", "pos": Vector3(-1.5, 2.85, 0.0), "color": "glow", "energy": 0.9, "range": 8.0, "angle": 38.0, "projector": &"industrial", "volumetric": 1.1},
		{"name": "FocalPassadisEst", "pos": Vector3(9.0, 2.85, 0.0), "color": "glow", "energy": 0.9, "range": 8.0, "angle": 38.0, "projector": &"industrial", "volumetric": 1.1},
	]
	ambient_life = {
		"seed": 4105, "wall_h": 2.95, "dust": 1, "steam": 0, "drips": 1, "lamps": 2,
		"lamp_kind": "warm", "cables": 0, "drawers": 1, "hum_lamps": true,
	}
	decals = {
		"seed": 1105, "wall_h": 2.95, "walls": 16, "floors": 8,
		"posters": ["poster_mercado"], "graffiti": 1, "blood": 1,
		"oil": 0.0, "damp": 0.7, "moss": 0.0, "rust": 0.0,
	}
	dressing = {
		"seed": 3105, "papers": 3, "cables": 1, "weeds": 0, "tarps": 0, "drapes": 0, "panels": 0,
	}

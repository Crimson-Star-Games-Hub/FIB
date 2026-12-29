extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Conserves del Mar.

# --- Plànols de les tres fàbriques bessones del polígon (interiors) ----------
# Coordenades de `scripts/factory_world.gd` i `scripts/factory_layout.gd`
# (X −14,75..+14,75, Z −9,75..+9,75). Les tres comparteixen la franja de
# serveis del nord (oficina, vestidor, moll i sala tècnica) i la nau gran del
# sud; només canvien els noms de la sala tècnica i de la nau de producció.
# Cada fàbrica canvia els dos noms que la identifiquen; la resta de zones és
# idèntica. Així el mapa no repeteix cinc sales per cada nau.
const MAP_ROOMS: Array = [
	{"name": "Oficina d'entrada", "floor": 0, "x0": -14.75, "x1": -9.0, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Oficina d'entrada de la fàbrica, al nord-oest."},
	{"name": "Vestidor", "floor": 0, "x0": -9.0, "x1": -4.0, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Vestidor del personal."},
	{"name": "Moll de càrrega", "floor": 0, "x0": -4.0, "x1": 4.0, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Moll de càrrega, al centre de la franja de serveis."},
	{"name": "Cambra freda", "floor": 0, "x0": 4.0, "x1": 14.75, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Cambra freda de la fàbrica de conserves."},
	{"name": "Nau d'enllaunat", "floor": 0, "x0": -14.75, "x1": 14.75, "z0": -5.0, "z1": 9.75, "icon": "factory", "kind": "room", "desc": "Nau gran de producció i enllaunat."},
]


func _init() -> void:
	id = "fabrica_conserves"
	scene = "res://scenes/fabrica_conserves.tscn"
	title = "CONSERVES DEL MAR"
	card_title = "Conserves del Mar"
	zone = "fabrica_conserves"
	footsteps = &"metal"
	ambience = &"factory"
	default_arrival = &"fabrica_conserves_from_raso"

	map = {
		"name": "Conserves del Mar",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -15.0, "x1": 15.0, "z0": -10.0, "z1": 10.0},
		"rooms": MAP_ROOMS,
		"stairs": [],
		"voids": {},
	}
	visit_zones = [{"map": "raso", "room": "Fàbrica Conserves del Mar"}]

	arrivals = {
		# Interiors de les tres fàbriques bessones. S'entra per la porta de la
		# façana nord (X = centre de la nau − 11,5) i es surt a l'esplanada.
		"fabrica_conserves_from_raso": {
			"position": Vector3(-11.5, 0.2, -8.1),
			"yaw": PI,
		},
	}
	portals = [
		{
			"id": "raso_fabrica_conserves",
			"a": {"map": "raso", "floor": 0, "x": -55.5, "z": 78.6, "label": "Conserves del Mar"},
			"b": {"map": "fabrica_conserves", "floor": 0, "x": -11.5, "z": -9.1, "label": "Sortida a El Raso"},
		},
	]

	palette = {
		"name": "Fàbrica de conserves",
		"colors": {
			"primary": Color(0.34, 0.40, 0.36), "secondary": Color(0.46, 0.36, 0.24),
			"accent": Color(0.70, 0.32, 0.16), "light": Color(0.90, 0.90, 0.78),
			"glow": Color(0.94, 0.74, 0.44), "dark": Color(0.075, 0.085, 0.08),
		},
	}
	zone_aliases = ["factory", "fabrica"]
	light_projector = &"industrial"
	gi = {"pos": Vector3(0.0, 5.9, 0.0), "size": Vector3(31.0, 12.8, 29.2), "subdiv": 0}
	light_shafts = [
		{"from": Vector3(-6.0, 10.8, 2.0), "to": Vector3(-5.0, 0.3, 2.5), "width": 3.2, "density": 0.018, "color": "light", "emission": 0.022},
		{"from": Vector3(6.0, 10.8, 2.0), "to": Vector3(5.0, 0.3, 2.5), "width": 3.2, "density": 0.018, "color": "light", "emission": 0.022},
		{"from": Vector3(0.0, 10.8, 7.0), "to": Vector3(0.0, 0.3, 6.0), "width": 2.8, "density": 0.016, "color": "glow", "emission": 0.02},
		{"from": Vector3(-8.0, 3.4, -6.0), "to": Vector3(-8.0, 0.3, -6.0), "width": 2.2, "density": 0.016, "color": "glow", "emission": 0.02},
	]
	focal_lights = [
		{"name": "FocalNauOest", "pos": Vector3(-8.0, 6.65, -4.0), "color": "glow", "energy": 1.2, "range": 13.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.3},
		{"name": "FocalNauEst", "pos": Vector3(8.0, 6.65, -4.0), "color": "glow", "energy": 1.2, "range": 13.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.3},
		{"name": "FocalNauSud", "pos": Vector3(0.0, 6.65, 4.0), "color": "light", "energy": 1.2, "range": 13.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.3},
	]
	ambient_life = {
		"seed": 4110, "wall_h": 4.4, "dust": 3, "steam": 2, "drips": 2, "lamps": 2,
		"lamp_kind": "cold", "cables": 2, "drawers": 0, "machine_loop": 1, "hum_lamps": true,
	}
	decals = {
		"seed": 1110, "wall_h": 4.4, "walls": 16, "floors": 10,
		"posters": ["poster_mercado"], "graffiti": 1, "blood": 1,
		"oil": 0.6, "damp": 0.8, "moss": 0.4, "rust": 0.8,
	}
	dressing = {
		"seed": 3110, "papers": 5, "cables": 2, "weeds": 1, "tarps": 2, "drapes": 1, "panels": 1,
	}

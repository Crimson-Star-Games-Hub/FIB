extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Ciudad Caos · El Casco Viejo.

# --- Plànol de Ciudad Caos · El Casco Viejo (exterior, Fase 2) ---------------
# Coordenades de `scripts/caos_casco_world.gd` (X −44..+44, Z −42..+44).
# Portal sud des d'El Arrabal, plaça del Cardenal al centre, catedral al nord,
# Palacio Episcopal a ponent, Hospital de la Caridad a llevant, El Coso al
# nord-est, Adoberías a sud-oest i el pas tallat a l'Ensanche a l'oest.
const MAP_ROOMS: Array = [
	{"name": "Portal del Casco", "floor": 0, "x0": -10.0, "x1": 10.0, "z0": 30.0, "z1": 44.0, "label": "Portal", "icon": "gate", "kind": "building", "desc": "Portal sud del Casco Viejo."},
	{"name": "Calle Mayor", "floor": 0, "x0": -6.0, "x1": 6.0, "z0": 20.0, "z1": 30.0, "label": false, "kind": "street", "desc": "Carrer que puja del portal cap a la plaça."},
	{"name": "Plaza del Cardenal", "floor": 0, "x0": -20.0, "x1": 20.0, "z0": -10.0, "z1": 20.0, "label": "Plaza", "icon": "plaza", "kind": "plaza", "desc": "Plaça del Cardenal, centre del Casco Viejo."},
	{"name": "Atrio de la Catedral", "floor": 0, "x0": -20.0, "x1": 20.0, "z0": -26.0, "z1": -10.0, "label": false, "kind": "plaza", "desc": "Atri davant de la catedral."},
	{"name": "Catedral de Santa María", "floor": 0, "x0": -14.0, "x1": 14.0, "z0": -42.0, "z1": -26.0, "label": "Catedral", "icon": "church", "kind": "building", "desc": "Catedral de Santa María, al nord."},
	{"name": "Palacio Episcopal", "floor": 0, "x0": -44.0, "x1": -20.0, "z0": -34.0, "z1": -10.0, "label": "Palacio Episcopal", "icon": "palace", "kind": "building", "desc": "Palacio Episcopal, a ponent."},
	{"name": "Paso al Ensanche", "floor": 0, "x0": -44.0, "x1": -20.0, "z0": -10.0, "z1": 2.0, "label": false, "kind": "street", "desc": "Pas oest cap a l'Ensanche."},
	{"name": "Calle de las Adoberías", "floor": 0, "x0": -44.0, "x1": -20.0, "z0": 2.0, "z1": 8.0, "label": false, "kind": "street", "desc": "Carrer de les adoberies."},
	{"name": "Barrio de las Adoberías", "floor": 0, "x0": -44.0, "x1": -20.0, "z0": 8.0, "z1": 34.0, "label": "Adoberías", "icon": "factory", "kind": "terrain", "desc": "Barri de les adoberies, al sud-oest."},
	{"name": "Hospital de la Caridad", "floor": 0, "x0": 20.0, "x1": 44.0, "z0": -6.0, "z1": 14.0, "label": "Hospital de la Caridad", "icon": "hospital", "kind": "building", "desc": "Hospital de la Caridad, a llevant."},
	{"name": "Calle del Coso", "floor": 0, "x0": 20.0, "x1": 44.0, "z0": -12.0, "z1": -6.0, "label": false, "kind": "street", "desc": "Carrer que porta a El Coso."},
	{"name": "El Coso", "floor": 0, "x0": 16.0, "x1": 44.0, "z0": -42.0, "z1": -12.0, "label": "El Coso", "icon": "arena", "kind": "building", "desc": "El Coso, al nord-est."},
]


func _init() -> void:
	id = "caos_casco"
	scene = "res://scenes/caos_casco.tscn"
	title = "CASCO VIEJO"
	card_title = "Ciudad Caos · El Casco Viejo"
	zone = "caos_casco"
	weather_zone = "casco"
	ambience = &"exterior"
	provincial = &"ciudad_caos"
	default_arrival = &"caos_casco_from_arrabal"

	map = {
		"name": "Ciudad Caos · El Casco Viejo",
		"floors": ["EXTERIORS"],
		"bounds": {"x0": -44.0, "x1": 44.0, "z0": -42.0, "z1": 44.0},
		"rooms": MAP_ROOMS,
		"stairs": [],
		"voids": {},
	}

	arrivals = {
		# El Casco Viejo (Fase 2): s'hi entra pel portal nord d'El Arrabal i es
		# torna a sortir per la mateixa porta. L'Hospital de la Caridad i El Coso
		# són interiors amb porta pròpia al Casco.
		"caos_casco_from_arrabal": {
			"position": Vector3(0.0, 0.2, 38.0),
			"yaw": 0.0,
		},
		"caos_casco_from_caridad": {
			"position": Vector3(19.4, 0.2, 4.0),
			"yaw": PI * 0.5,
		},
		"caos_casco_from_coso": {
			"position": Vector3(27.0, 0.2, -13.2),
			"yaw": PI,
		},
		"caos_casco_from_ensanche": {
			"position": Vector3(-40.0, 0.2, -3.0),
			"yaw": -PI * 0.5,
		},
	}
	portals = [
		{
			"id": "arrabal_casco",
			"a": {"map": "caos_arrabal", "floor": 0, "x": 0.0, "z": -36.5, "label": "Casco Viejo"},
			"b": {"map": "caos_casco", "floor": 0, "x": 0.0, "z": 40.0, "label": "Sortida a El Arrabal"},
		},
	]

	palette = {
		"name": "Ciudad Caos · El Casco Viejo",
		"colors": {
			"primary": Color(0.42, 0.36, 0.29), "secondary": Color(0.36, 0.27, 0.20),
			"accent": Color(0.56, 0.20, 0.14), "light": Color(0.98, 0.86, 0.66),
			"glow": Color(1.00, 0.70, 0.38), "dark": Color(0.075, 0.065, 0.055),
		},
	}
	zone_aliases = ["casco", "casco_viejo"]
	light_projector = &"street"
	light_shafts = [
		{"from": Vector3(-12.0, 5.4, 28.0), "to": Vector3(-12.0, 0.2, 28.0), "width": 3.4, "density": 0.011, "color": "glow", "emission": 0.014},
		{"from": Vector3(0.0, 5.2, 36.0), "to": Vector3(0.0, 0.2, 36.0), "width": 3.0, "density": 0.010, "color": "light", "emission": 0.012},
		{"from": Vector3(12.6, 5.2, 12.6), "to": Vector3(12.6, 0.2, 12.6), "width": 2.6, "density": 0.010, "color": "glow", "emission": 0.012},
	]
	focal_lights = [
		{"name": "FocalCatedralCasco", "pos": Vector3(0.0, 8.0, -19.5), "target": Vector3(0.0, 3.0, -27.0), "color": "glow", "energy": 1.2, "range": 26.0, "angle": 52.0, "projector": &"street", "volumetric": 1.1},
		{"name": "FocalPlazaCasco", "pos": Vector3(0.0, 6.5, 8.0), "target": Vector3(0.0, 0.0, 8.0), "color": "light", "energy": 1.0, "range": 20.0, "angle": 58.0, "projector": &"street", "volumetric": 1.0},
	]
	ambient_life = {
		"seed": 4205, "exterior": true, "dust": 3, "insects": 2, "steam": 0, "drips": 0,
		"insect_amount": 18, "insect_radius": 4.5,
		"dust_centers": [Vector3(-8.0, 3.4, 8.0), Vector3(16.0, 3.0, 8.0),
			Vector3(0.0, 3.2, 30.0), Vector3(-30.0, 2.8, 18.0)],
		"insect_centers": [Vector3(-28.0, 1.0, 18.0), Vector3(18.0, 1.0, 8.0),
			Vector3(-6.0, 1.0, -18.0)],
		"audio_focus": [
			[&"wind", Vector3(0.0, 3.2, 10.0), -18.0, 7.0, 48.0],
			[&"hum", Vector3(24.0, 2.2, 0.0), -24.0, 4.0, 14.0],
			[&"crickets", Vector3(-30.0, 1.2, 20.0), -18.0, 4.0, 26.0],
		],
	}
	decals = {
		"seed": 1205, "exterior": true, "floors": 30,
		"floor_rects": [[-20.0, -26.0, 20.0, 22.0], [-6.0, 22.0, 6.0, 44.0],
			[18.0, -15.0, 36.0, 14.0], [-44.0, -8.0, -20.0, 36.0]],
		"floor_kinds": ["damp_stain", "crack", "moss_patch", "oil_stain",
			"blood_stain", "crack", "damp_stain", "moss_patch"],
	}
	dressing = {
		"seed": 3205, "exterior": true,
		"floor_rects": [[-20.0, -26.0, 20.0, 22.0], [-6.0, 22.0, 6.0, 42.0],
			[18.0, -15.0, 36.0, 14.0], [-44.0, 4.0, -24.0, 32.0]],
		"papers": 9, "cables": 0, "weeds": 12, "tarps": 2, "drapes": 0, "panels": 0,
	}
	puddles = [
		Vector3(-8.0, 0.05, 12.0), Vector3(0.0, 0.05, 30.0),
		Vector3(14.0, 0.05, 5.0), Vector3(-18.0, 0.05, -18.0),
		Vector3(21.0, 0.05, -10.0), Vector3(-28.0, 0.05, 22.0),
	]

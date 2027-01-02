extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Platja del Naufragi.

# --- Plànol de la Platja del Naufragi (exterior) -----------------------------
# Coordenades de `scripts/platja_naufragi_world.gd`: el camí baixa de Z 78 a
# Z 10 entre penyasegats (X −7..+15) i la cala s'obre de Z −24 a Z 12. El buc
# encallat ocupa la meitat est de la cala i el far és al promontori oest.
const MAP_ROOMS: Array = [
	{"name": "Mar", "floor": 0, "x0": -56.0, "x1": 56.0, "z0": -38.0, "z1": -22.0, "label": "Mar", "kind": "water", "desc": "El mar, al sud de la cala."},
	{"name": "Cala del Naufragi", "floor": 0, "x0": -48.0, "x1": 48.0, "z0": -24.0, "z1": 12.0, "label": "Cala", "icon": "beach", "kind": "sand", "desc": "Sorra de la cala del Naufragi."},
	{"name": "Naufragi", "floor": 0, "x0": 4.0, "x1": 30.0, "z0": -24.0, "z1": 6.0, "label": "Naufragi", "icon": "shipwreck", "kind": "building", "desc": "Buc del vaixell encallat a la cala."},
	{"name": "Far", "floor": 0, "x0": -48.0, "x1": -30.0, "z0": -38.0, "z1": -22.0, "label": "Far", "icon": "lighthouse", "kind": "building", "desc": "Far del promontori oest."},
	{"name": "Embarcador", "floor": 0, "x0": -25.5, "x1": -18.5, "z0": -38.0, "z1": -13.5, "label": "Embarcador", "icon": "anchor", "kind": "building", "desc": "Embarcador de la Confraria, a ponent."},
	{"name": "Caseta de la costa", "floor": 0, "x0": -32.0, "x1": -22.0, "z0": -2.0, "z1": 6.5, "label": "Caseta", "icon": "house", "kind": "building", "desc": "Caseta de la Confraria, a la vora del camí."},
	{"name": "Camí de la costa", "floor": 0, "x0": -7.0, "x1": 15.0, "z0": 10.0, "z1": 80.0, "kind": "street", "desc": "Camí que baixa del poble fins a la cala."},
]


func _init() -> void:
	id = "platja_naufragi"
	scene = "res://scenes/platja_naufragi.tscn"
	title = "PLATJA DEL NAUFRAGI"
	card_title = "Platja del Naufragi"
	zone = "platja"
	weather_zone = "platja"
	footsteps = &"sand"
	ambience = &"exterior"
	provincial = &"naufragi"
	default_arrival = &"platja_naufragi_from_raso"
	people = "res://scripts/platja_peca_spawner.gd"
	# El punt de recollida de la peça orbital (missió `estela_peca`).
	quest_areas = [[&"recollida_peca", Vector3(-9.0, 0.5, -9.0), 9.0]]

	map = {
		"name": "Platja del Naufragi",
		"floors": ["EXTERIORS"],
		"bounds": {"x0": -56.0, "x1": 56.0, "z0": -38.0, "z1": 80.0},
		"rooms": MAP_ROOMS,
		"stairs": [],
		"voids": {},
	}

	arrivals = {
		# Platja del Naufragi: s'hi surt pel portal de llevant de El Raso i
		# s'arriba darrere del portal de pedra, mirant cap a la cala (nord).
		"platja_naufragi_from_raso": {
			"position": Vector3(0.0, 3.65, 74.0),
			"yaw": 0.0,
		},
		# Viatge ràpid al Naufragi: s'arriba a la sorra, vora la fita de pedra i
		# fora del trigger de tornada cap a El Raso.
		"fast_travel_naufragi": {
			"position": Vector3(-8.0, 0.25, 14.5),
			"yaw": 0.0,
		},
	}
	portals = [
		{
			"id": "raso_platja_naufragi",
			"a": {"map": "raso", "floor": 0, "x": 79.4, "z": -31.0, "label": "Platja del Naufragi"},
			"b": {"map": "platja_naufragi", "floor": 0, "x": 0.0, "z": 75.8, "label": "Tornar a El Raso"},
		},
	]

	palette = {
		"name": "Platja",
		"colors": {
			"primary": Color(0.72, 0.63, 0.46), "secondary": Color(0.28, 0.42, 0.46),
			"accent": Color(0.66, 0.30, 0.16), "light": Color(1.00, 0.92, 0.74),
			"glow": Color(1.00, 0.60, 0.30), "dark": Color(0.09, 0.13, 0.15),
		},
	}
	zone_aliases = ["beach"]
	light_projector = &"lighthouse"
	# Sense feix sobre la foguera del campament: la caixa del FogVolume es veia
	# com un requadre taronja al voltant de la flama. La llum de `camp_fire.gd`
	# (pampalluga + partícules) ja fa la resplendor.
	light_shafts = [
		{"from": Vector3(-38.0, 18.5, -28.0), "to": Vector3(6.0, 2.0, -12.0), "width": 5.8, "density": 0.012, "color": "glow", "emission": 0.028},
	]
	focal_lights = [
		{"name": "FocalFar", "pos": Vector3(-38.0, 18.7, -28.0), "target": Vector3(10.0, 1.5, -10.0),
			"color": "glow", "energy": 4.2, "range": 95.0, "angle": 16.0, "angle_attenuation": 0.8,
			"projector": &"lighthouse", "volumetric": 4.0},
	]
	ambient_life = {
		"seed": 4202, "exterior": true, "dust": 2, "insects": 4, "steam": 0, "drips": 0,
		"insect_amount": 28, "insect_radius": 5.5,
		"dust_centers": [Vector3(9.0, 2.4, -6.0), Vector3(-8.0, 2.0, 8.0)],
		"insect_centers": [Vector3(-18.0, 1.0, 8.0), Vector3(8.0, 1.0, 12.0),
			Vector3(22.0, 1.0, -4.0), Vector3(-6.0, 1.2, 24.0)],
		"audio_focus": [
			[&"insects", Vector3(4.0, 1.4, 6.0), -16.0, 4.0, 28.0],
			[&"crickets", Vector3(-16.0, 1.4, 14.0), -17.0, 4.0, 26.0],
			[&"wind", Vector3(0.0, 2.5, 0.0), -19.0, 6.0, 42.0],
		],
	}
	decals = {
		"seed": 1202, "exterior": true, "floors": 3,
		"floor_rects": [[-18.0, -8.0, 22.0, 15.0]],
		"floor_kinds": ["oil_stain"],
	}
	dressing = {
		"seed": 3202, "exterior": true, "floor_rects": [[-18.0, -8.0, 22.0, 15.0]],
		"papers": 3, "cables": 0, "weeds": 7, "tarps": 0, "drapes": 0, "panels": 0,
	}
	puddles = [
		Vector3(-8.0, 0.04, 9.0), Vector3(7.0, 0.04, 7.0),
		Vector3(17.0, 0.04, 6.0), Vector3(-3.0, 0.08, 15.0),
		Vector3(12.0, 0.04, 2.0), Vector3(-14.0, 0.05, 4.0),
	]

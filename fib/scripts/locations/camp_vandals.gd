extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Camp dels Vàndalos.

# --- Plànol del Camp dels Vàndalos (interior) --------------------------------
# Coordenades de `scripts/camp_terrain.gd` i `scripts/camp_interior.gd`
# (bosc de X -44..44 i Z -55..56; clariana oval al centre i camí de terra).
const MAP_ROOMS: Array = [
	{"name": "Camp dels Vàndalos", "floor": 0, "x0": -27.0, "x1": 27.0, "z0": -35.0, "z1": 19.0, "label": "Camp", "icon": "camp", "kind": "terrain", "desc": "Clariana central del camp dels Vàndalos."},
	{"name": "Camí del bosc", "floor": 0, "x0": -8.0, "x1": 8.0, "z0": 19.0, "z1": 55.0, "label": false, "kind": "street", "desc": "Camí del bosc que entra al camp pel sud."},
	{"name": "Torre de guaita", "floor": 0, "x0": 3.0, "x1": 9.5, "z0": 10.5, "z1": 16.5, "label": "Torre", "icon": "tower", "kind": "building", "desc": "Torre de guaita des de la qual es controla el camp."},
	{"name": "Tugurio de la droga", "floor": 0, "x0": -21.0, "x1": -8.0, "z0": -22.0, "z1": -8.0, "label": "Tugurio", "kind": "building", "desc": "Tugurio de la droga, a l'oest del camp."},
	{"name": "Clos de baralles", "floor": 0, "x0": 6.5, "x1": 16.5, "z0": -12.0, "z1": -2.0, "label": "Clos", "icon": "arena", "kind": "building", "desc": "Clos de baralles, a l'est de la foguera."},
	{"name": "Tron del líder", "floor": 0, "x0": -11.0, "x1": 10.0, "z0": -32.0, "z1": -21.0, "label": "Tron", "icon": "palace", "kind": "building", "desc": "Tron del líder, al fons del camp."},
	{"name": "Foguera central", "floor": 0, "x0": -4.0, "x1": 7.0, "z0": -9.0, "z1": 1.0, "label": false, "kind": "terrain", "desc": "Foguera central del camp."},
	{"name": "Tendes", "floor": 0, "x0": -17.0, "x1": -6.0, "z0": -1.0, "z1": 9.0, "label": false, "icon": "tent", "kind": "terrain", "desc": "Tendes de campament, a l'oest de la foguera."},
]


func _init() -> void:
	id = "camp_vandals"
	scene = "res://scenes/camp_vandals.tscn"
	title = "CAMP DELS VÀNDALOS"
	card_title = "Camp dels Vàndalos"
	zone = "camp_vandals"
	footsteps = &"sand"
	ambience = &"interior"
	provincial = &"camp_vandals"
	default_arrival = &"camp_vandals_from_raso"

	map = {
		"name": "Camp dels Vàndalos",
		"floors": ["EXTERIORS"],
		"bounds": {"x0": -44.0, "x1": 44.0, "z0": -55.0, "z1": 56.0},
		"rooms": MAP_ROOMS,
		"stairs": [],
		"voids": {},
	}

	arrivals = {
		# Camp dels Vàndalos: s'hi arriba pel camí de terra de ponent d'El Raso i
		# el jugador apareix al sud del bosc, mirant cap al camp (nord, yaw 0).
		"camp_vandals_from_raso": {
			"position": Vector3(-3.1, 0.4, 51.2),
			"yaw": 0.0,
		},
	}
	portals = [
		{
			"id": "raso_camp_vandals",
			"a": {"map": "raso", "floor": 0, "x": -79.4, "z": 64.5, "label": "Camp dels Vàndalos"},
			"b": {"map": "camp_vandals", "floor": 0, "x": -3.1, "z": 51.2, "label": "Tornar a El Raso"},
		},
	]

	palette = {
		"name": "Camp dels Vàndalos",
		"colors": {
			"primary": Color(0.21, 0.18, 0.12), "secondary": Color(0.37, 0.27, 0.17),
			"accent": Color(0.64, 0.16, 0.11), "light": Color(1.00, 0.78, 0.50),
			"glow": Color(1.00, 0.56, 0.24), "dark": Color(0.05, 0.045, 0.038),
		},
	}
	zone_aliases = ["camp", "vandals", "campamento"]
	light_projector = &"torch"
	light_shafts = [
		{"from": Vector3(2.2, 2.4, -4.2), "to": Vector3(2.2, 0.2, -4.2), "width": 2.8, "density": 0.014, "color": "accent", "emission": 0.03},
		{"from": Vector3(-3.55, 3.6, -23.9), "to": Vector3(-3.55, 0.3, -23.9), "width": 1.5, "density": 0.013, "color": "glow", "emission": 0.022},
		{"from": Vector3(2.55, 3.6, -23.9), "to": Vector3(2.55, 0.3, -23.9), "width": 1.5, "density": 0.013, "color": "glow", "emission": 0.022},
		{"from": Vector3(-5.75, 3.4, 19.3), "to": Vector3(-5.75, 0.3, 19.3), "width": 1.4, "density": 0.012, "color": "glow", "emission": 0.02},
		{"from": Vector3(4.25, 3.4, 22.4), "to": Vector3(4.25, 0.3, 22.4), "width": 1.4, "density": 0.012, "color": "glow", "emission": 0.02},
	]
	focal_lights = [
		{"name": "FocalFoguera", "pos": Vector3(2.2, 2.4, -4.2), "color": "accent", "energy": 1.8, "range": 9.0, "angle": 55.0, "projector": &"torch", "volumetric": 1.6},
		{"name": "FocalTorxaTron", "pos": Vector3(-3.55, 3.6, -23.9), "color": "glow", "energy": 1.3, "range": 9.0, "angle": 46.0, "projector": &"torch", "volumetric": 1.3},
		{"name": "FocalTorxaTronEst", "pos": Vector3(2.55, 3.6, -23.9), "color": "glow", "energy": 1.3, "range": 9.0, "angle": 46.0, "projector": &"torch", "volumetric": 1.3},
	]
	ambient_life = {
		"seed": 4203, "exterior": true, "dust": 2, "insects": 3, "steam": 0, "drips": 0,
		"insect_amount": 24, "insect_radius": 5.5,
		"dust_centers": [Vector3(2.6, 2.8, -4.2), Vector3(0.0, 2.6, 25.0)],
		"insect_centers": [Vector3(-8.0, 1.0, 24.0), Vector3(7.0, 1.0, 34.0),
			Vector3(9.0, 1.0, -22.0)],
		"audio_focus": [
			[&"fire", Vector3(2.2, 1.1, -4.2), -11.0, 4.0, 22.0],
			[&"crickets", Vector3(-10.0, 1.4, 16.0), -17.0, 4.0, 28.0],
			[&"wind", Vector3(0.0, 3.0, 24.0), -19.0, 7.0, 46.0],
		],
	}
	decals = {
		"seed": 1203, "exterior": true, "floors": 18,
		"floor_rects": [[-18.0, -27.0, 18.0, 8.0], [-8.0, 16.0, 8.0, 50.0]],
		"floor_kinds": ["oil_stain", "damp_stain", "blood_stain", "moss_patch",
			"crack", "blood_stain", "damp_stain"],
	}
	dressing = {
		"seed": 3203, "exterior": true,
		"floor_rects": [[-9.0, -21.0, 7.0, -12.0], [-18.0, -25.0, 16.0, -14.0]],
		"papers": 3, "cables": 0, "weeds": 3, "tarps": 0, "drapes": 0, "panels": 0,
	}

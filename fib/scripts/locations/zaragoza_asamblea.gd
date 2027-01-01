extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: interior de l'Assemblea de la Confederació, a Zaragoza.
## El món surt de `scripts/ciutats/maqueta_zaragoza_asamblea.gd`.

const WALL_H := 9.0


func _init() -> void:
	_ciutat("zaragoza_asamblea", "Zaragoza · Asamblea de la Confederación", &"zaragoza", {
		"primary": Color(0.70, 0.66, 0.58), "secondary": Color(0.34, 0.22, 0.14),
		"accent": Color(0.78, 0.60, 0.30), "light": Color(1.00, 0.93, 0.82),
		"glow": Color(1.00, 0.82, 0.54), "dark": Color(0.06, 0.05, 0.045),
	})
	weather_zone = ""
	ambience = &"interior"
	light_projector = &"deco"
	_planol([-14.2, 14.2, -9.0, 21.4], [
		_sala("Vestíbulo", [-4.0, 4.0, 15.4, 20.8], "Vestíbulo", "room", "Vestíbul de l'Assemblea.", {"icon": "gate"}),
		_sala("Hemiciclo", [-13.6, 13.6, -1.5, 15.4], "Hemiciclo", "room", "Els escons on vota la Confederació.", {"icon": "town_hall"}),
		_sala("Estrado", [-13.6, 13.6, -8.4, -1.5], "Estrado", "room", "Estrada de la presidència."),
	], [])
	map["floors"] = ["PLANTA ÚNICA"]
	visit_zones = [{"map": "zaragoza", "room": "Asamblea de la Confederación"}]
	people = "res://scripts/zaragoza_asamblea_spawner.gd"
	quest_areas = [[&"asamblea_cde_zaragoza", Vector3(0.0, 1.0, 12.0), 4.0]]
	default_arrival = &"zaragoza_asamblea_from_zaragoza"
	arrivals = {
		"zaragoza_asamblea_from_zaragoza": {"position": Vector3(0.0, 0.2, 17.0), "yaw": 0.0},
	}
	_portal(["zaragoza_asamblea", "zaragoza", 50.4, 53.0, "Asamblea de la Confederación"], [0.0, 20.6, "Sortida a la plaça"])
	soundscape = {
		"loops": [
			[&"hum", "LlumsHemicicle", Vector3(0.0, 7.0, 4.0), -24.0, 5.0, 24.0, []],
			[&"hum", "LlumsVestibul", Vector3(0.0, 4.0, 18.4), -25.0, 2.0, 9.0, []],
			[&"wires", "ColumnesLlum", Vector3(6.0, 2.0, -5.6), -26.0, 2.0, 10.0, []],
			[&"wind", "VentClaraboia", Vector3(0.0, 9.0, 4.5), -27.0, 6.0, 24.0, []],
			[&"crowd", "VeusDeLaPlaca", Vector3(0.0, 1.8, 20.4), -26.0, 2.0, 12.0, [[8.0, 20.0]]],
		],
		"calls": [
			[&"cough", "EcoSala", Vector3(-9.0, 2.4, 7.0), -27.0, 4.0, 24.0, [[9.0, 20.0]], [60.0, 160.0], [0.9, 1.05]],
		],
	}
	ambient_life = {
		"seed": 4313, "wall_h": WALL_H, "dust": 2, "steam": 0, "drips": 0, "lamps": 0,
		"lamp_kind": "warm", "cables": 0, "drawers": 0, "hum_lamps": false,
	}
	decals = {"seed": 4313, "wall_h": WALL_H, "walls": 0, "floors": 0, "posters": [], "graffiti": 0, "blood": 0,
		"oil": 0.0, "damp": 0.0, "moss": 0.0, "rust": 0.0}
	dressing = {"seed": 4313, "papers": 0, "cables": 0, "weeds": 0, "tarps": 0, "drapes": 0, "panels": 0}
	light_shafts = [
		{"from": Vector3(0.0, 8.8, 4.5), "to": Vector3(0.0, 0.5, 3.0), "width": 7.0, "density": 0.012, "color": "light", "emission": 0.016},
	]
	focal_lights = [
		{"name": "FocalEstrada", "pos": Vector3(0.0, 8.0, 1.0), "target": Vector3(0.0, 2.0, -6.0), "color": "glow", "energy": 1.4, "range": 14.0, "angle": 40.0, "projector": &"deco", "volumetric": 0.8},
	]

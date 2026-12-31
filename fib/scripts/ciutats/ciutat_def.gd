extends "res://scripts/locations/location_def.gd"
## Base de les fitxes de les ciutats muntades amb una taula (`maqueta_<id>.gd`).
## Posa els camps que totes comparteixen; cada fitxa hi afegeix nom, plànol, arribades i so.
## Una ciutat jugable: `scenes/<id>.tscn` + `scripts/locations/<id>.gd` que hereta d'aquí.


## Omple identitat i aspecte. `colors` són els sis de `ZonePalette`.
func _ciutat(new_id: String, nom: String, provincia: StringName, colors: Dictionary) -> void:
	id = new_id
	scene = "res://scenes/%s.tscn" % new_id
	title = nom.get_slice(" · ", 1).to_upper()
	card_title = nom
	zone = new_id
	weather_zone = new_id
	ambience = &"city"
	footsteps = &"stone"
	provincial = provincia
	palette = {"name": nom, "colors": colors}
	light_projector = &"street"


## Plànol d'una sola planta. `limits` és `[x0, x1, z0, z1]`.
func _planol(limits: Array, rooms: Array, blocks: Array) -> void:
	map = {
		"name": card_title,
		"floors": ["EXTERIORS"],
		"bounds": {"x0": limits[0], "x1": limits[1], "z0": limits[2], "z1": limits[3]},
		"rooms": rooms, "blocks": blocks, "stairs": [], "voids": {},
	}


## Vida ambiental discreta: pols en suspensió als punts donats i res escampat per terra,
## perquè les peces dels kits ja porten el seu propi desgast.
## `carrers` són els rectangles `[x0, z0, x1, z1]` on hi podria haver taques; ara no se n'hi posa cap.
func _ambient(llavor: int, pols: Array, insectes: Array, carrers: Array) -> void:
	ambient_life = {
		"seed": llavor, "exterior": true, "dust": pols.size(), "insects": insectes.size(), "steam": 0, "drips": 0,
		"insect_amount": 10, "insect_radius": 4.0, "dust_centers": pols, "insect_centers": insectes,
	}
	decals = {"seed": llavor, "exterior": true, "floors": 0, "floor_rects": carrers, "floor_kinds": ["crack"]}
	dressing = {"seed": llavor, "exterior": true, "floor_rects": carrers,
		"papers": 0, "cables": 0, "weeds": 0, "tarps": 0, "drapes": 0, "panels": 0}


static func _sala(nom: String, rect: Array, etiqueta: Variant, tipus: String, desc: String, extra := {}) -> Dictionary:
	var out := {"name": nom, "floor": 0, "x0": rect[0], "x1": rect[1], "z0": rect[2], "z1": rect[3],
		"label": etiqueta, "kind": tipus, "desc": desc}
	out.merge(extra)
	return out


## Portal cap a un lloc que ja és al registre: `[id, mapa, x, z, rètol]` allà i `[x, z, rètol]` aquí.
func _portal(alla: Array, aqui: Array) -> void:
	portals.append({
		"id": alla[0],
		"a": {"map": alla[1], "floor": 0, "x": alla[2], "z": alla[3], "label": alla[4]},
		"b": {"map": id, "floor": 0, "x": aqui[0], "z": aqui[1], "label": aqui[2]},
	})


## Porta de camí al plànol: per aquí se surt de la ciutat i s'obre el mapa global. Va després de `_planol()`.
func _cami(x: float, z: float) -> void:
	map["camins"] = [{"floor": 0, "x": x, "z": z, "label": "Camí cap a fora"}]

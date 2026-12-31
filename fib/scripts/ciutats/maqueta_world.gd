extends "res://scripts/district_world.gd"
## Munta la **maqueta** d'una ciutat a partir d'una taula de dades (`maqueta_<ciutat>.gd`).
## Aquí no hi va res de cap ciutat concreta: qui en vulgui una de nova escriu una taula.
## Guia pas a pas: `documentation/FIB/Guia per muntar les ciutats.md`.
##
## La taula és un script amb aquestes constants (només `TERRES` i `PECES` són obligatòries):
##   LIMITS   := [mitja_x, z_nord, z_sud]            parets invisibles que tanquen el lloc
##   ARRIBADA := [x, y, z, gir]                      on apareix el jugador (gir 0 = mira al nord)
##   HORA     := 17.0                                hora del dia de les captures
##   TERRES   := [[x0, x1, z0, z1, dalt, material, baix, material_costats], ...]
##   FILERES  := [[quantes, dx, dy, dz, fila de TERRES], ...]  el mateix bloc repetit (pilastres, bigues, graons)
##   INTERIOR := true                                llums sempre encesos; l'escena hereta de `maqueta_interior.tscn`
##   SOL      := [alçada, gir, energia]              sol d'un interior, en graus (gir 0 = entra pel sud)
##   PASSOS   := [[x, y, z], ...]                    punts on s'ha de poder arribar a peu (els interiors en necessiten)
##   LLUMS    := [[x, y, z, abast, energia, color], ...]  llums solts, sense ombra
##   PECES    := [["GRX_Carmen", x, y, z, gir], ...] sisè camp opcional, amb qualsevol de:
##               {"pinta": {material: material}, "colors": n, "fons": true, "clavada": true}
##               fons: sense col·lisió ni comprovacions · clavada: la cota és volguda (clavada a terra, o damunt d'uns pilars)
##   TIRES    := [["GRX_MuroTapial", x, y, z, gir, quantes, pas], ...]  la peça es repeteix cap a la seva dreta;
##               si `pas` és [dx, dy, dz], en aquesta direcció del món. Vuitè camp: opcions, com a PECES
##   RODES    := [["MZ_BordeCrater", centre x, y, z, radi, quantes, primera, última, gir], ...]  peces en cercle:
##               la 0 és al sud i es compta cap a l'est; miren enfora, o endins amb gir 180. Desè camp: opcions, i {"desfasa": graus}
##   AIGUA    := [[x0, x1, z0, z1, y, "mar" o material], ...]
##   FONS     := {"terra": material, "forat": [x0, x1, z0, z1], "y": 0.0, "serra": {...}, "barri": {...}}   barri: maqueta_far.gd
##   SORTIDES := [[id de la ubicació, arribada, títol, x, y, z, ample X, fons Z], ...]  passos cap a un altre lloc del joc;
##               ["mapa", &"", "", ...] és una porta de camí: obre el mapa global per triar destinació
##   DESCOBREIX := &"id"                            lloc del mapa provincial que es descobreix en arribar-hi
##   VISTES   := {"nom": [càmera x, y, z, mira x, y, z]}               captures

const HORTA := preload("res://scripts/caos_horta.gd")
const BUILDER := preload("res://scripts/ciutats/maqueta_builder.gd")
const FAR := preload("res://scripts/ciutats/maqueta_far.gd")
const BATCHER := preload("res://scripts/static_batcher.gd")
const SLICES := preload("res://scripts/world_slices.gd")
const SHADOWS := preload("res://scripts/district_shadows.gd")
const EXIT := preload("res://scripts/scene_exit_trigger.gd")
const GATE := preload("res://scripts/ciutats/city_gate.gd")
const SEAMLESS := preload("res://scripts/ciutats/seamless_exit.gd")
const UNIO := preload("res://scripts/ciutats/districte_unio.gd")
const VEI_AREA := preload("res://scripts/ciutats/districte_area.gd")
const LANDMARK := preload("res://scripts/travel_landmark.gd")
const TRANSITIONS := preload("res://scripts/scene_transitions.gd")
const DESGAST := preload("res://scripts/ciutats/ciutat_desgast.gd")

const BOUND_HEIGHT := 60.0
const EXIT_HEIGHT := 4.0
const LANDMARK_RADIUS := 8.0
const FAR_SIZE := 460.0
const FAR_Y := -0.35
## Mil·lisegons per fotograma quan el món es munta a trossos (`per_trams`).
const SLICE_MS := 5.0
const LAMP_RANGE := 7.0
const LAMP_ENERGY := 1.6
const LAMP_COLOR := Color(1.0, 0.72, 0.42)
const LAMP_FADE := 34.0

## Script amb les dades de la ciutat.
@export var dades: Script
## Fusiona les malles i les ombres. Les comprovacions ho apaguen per llegir cada peça.
@export var fusiona := true

## Munta el món a trossos, uns mil·lisegons per fotograma (`districte_transit.gd`), i avisa amb `acabat`.
var per_trams := false
var muntat := false
signal acabat

var _slice_start := 0

## Peces posades: [{nom, node, fons, clavada}]. Ho llegeixen les comprovacions i les captures.
var posades: Array[Dictionary] = []


func _ready() -> void:
	if dades == null:
		push_warning("Maqueta: falta la taula de dades")
		return
	DESGAST.begin(self)
	_b = BUILDER.new(self)
	for row: Array in taula("TERRES", []):
		_b.terra(row)
		if per_trams: await _respira()
		if FeinaAPart.tancant: return
	for row: Array in taula("FILERES", []):
		_b.filera(row)
	for row: Array in taula("LLUMS", []):
		_omni(self, Vector3(row[0], row[1], row[2]), row[3], row[5]).light_energy = row[4]
	for row: Array in taula("AIGUA", []):
		_b.aigua(row)
	for row: Array in taula("PECES", []):
		_posa(row[0], Vector3(row[1], row[2], row[3]), row[4], row[5] if row.size() > 5 else {})
		if per_trams: await _respira()
		if FeinaAPart.tancant: return
	for row: Array in taula("TIRES", []):
		_tira(row)
		if per_trams: await _respira()
		if FeinaAPart.tancant: return
	for row: Array in taula("RODES", []):
		_roda(row)
		if per_trams: await _respira()
		if FeinaAPart.tancant: return
	for row: Array in taula("SORTIDES", []):
		_sortida(row)
	await _fons(taula("FONS", {}))
	if FeinaAPart.tancant: return
	if fusiona:
		if per_trams: await _respira()
		if FeinaAPart.tancant: return
		await _veins()
		if FeinaAPart.tancant: return
	_descobreix(taula("DESCOBREIX", &""))
	_sol(taula("SOL", []))
	var limits: Array = taula("LIMITS", [])
	if not limits.is_empty():
		_build_bounds(limits[0], limits[1], limits[2], BOUND_HEIGHT)
	if per_trams:
		await DESGAST.finish_in_slices(self, _respira)
		if FeinaAPart.tancant: return
	else:
		DESGAST.finish(self)
	_apply_night_lights()
	if fusiona and per_trams:
		await SLICES.finish(self, _respira)
		if FeinaAPart.tancant: return
	elif fusiona:
		BATCHER.bake_deferred(self)
		SHADOWS.build_deferred(self)
	muntat = true
	acabat.emit()


## Cedeix el fotograma si ja s'ha gastat el temps que toca.
func _respira() -> void:
	if not per_trams:
		return
	if Time.get_ticks_usec() - _slice_start > SLICE_MS * 1000.0:
		await FeinaAPart.tic(get_tree())
		if FeinaAPart.tancant: return
		_slice_start = Time.get_ticks_usec()


func _id() -> String:
	return dades.resource_path.get_file().trim_suffix(".gd").trim_prefix("maqueta_") if dades != null else ""


## Els districtes del costat, vistos des d'aquí (`districte_vei.gd`).
func _veins() -> void:
	var taken: Array[Rect2] = []
	for piece in posades:
		if not piece["fons"] and not String(piece["nom"]).begins_with("RV_"):
			var box: AABB = (piece["node"] as Node3D).transform * CityKit.bounds(piece["nom"])
			taken.append(Rect2(box.position.x, box.position.z, box.size.x, box.size.z))
	var order := 0
	for link in UNIO.links(_id()):
		var data := link.duplicate()
		data["fons_y"] = FAR_Y + float((taula("FONS", {}) as Dictionary).get("y", 0.0))
		var other: Node3D = (load("res://scripts/ciutats/districte_vei.gd") as GDScript).new()
		other.name = "Vei_%s" % link["id"]
		other.set("dades", load(UNIO.TABLE % link["id"]))
		other.set("unio", data)
		other.set("ordre", order)
		other.set("a_part", per_trams)
		other.set("ocupat", taken)
		add_child(other)
		for task: Callable in other.call("tasques"):
			await task.call()
			if FeinaAPart.tancant: return
			if per_trams: await _respira()
			if FeinaAPart.tancant: return
		order += 1


## Sol d'un interior amb claraboia: `[alçada, gir, energia]`.
func _sol(sol: Array) -> void:
	var sun := get_node_or_null("../Sunlight") as DirectionalLight3D
	if sol.is_empty() or sun == null:
		return
	sun.rotation_degrees = Vector3(-float(sol[0]), sol[1], 0.0)
	sun.light_energy = sol[2]


## Constant de la taula, o `other` si la ciutat no la declara.
func taula(key: String, other: Variant) -> Variant:
	return dades.get_script_constant_map().get(key, other) if dades != null else other


func _posa(nom: String, pos: Vector3, gir: float, opcions: Dictionary) -> void:
	var fons: bool = opcions.get("fons", false)
	var node := ReservaAssets.spawn(self, nom, pos, gir) if nom.begins_with("RV_") \
		else CityKit.spawn(self, nom, pos, gir, not fons)
	if node == null:
		return
	if opcions.has("pinta"):
		CityKit.paint(node, opcions["pinta"])
	if opcions.has("colors"):
		CityKit.vary(node, opcions["colors"])
	posades.append({"nom": nom, "node": node, "fons": fons, "clavada": opcions.get("clavada", false)})
	if not fons and not nom.begins_with("RV_"):
		_llum(node, nom)


## Repeteix una peça cap a la seva dreta (l'eix X de la peça, ja girat).
func _tira(row: Array) -> void:
	var pas: Vector3
	if row[6] is Array:
		pas = Vector3(row[6][0], row[6][1], row[6][2])
	else:
		pas = Vector3.RIGHT.rotated(Vector3.UP, deg_to_rad(row[4])) * float(row[6])
	for i in int(row[5]):
		_posa(row[0], Vector3(row[1], row[2], row[3]) + pas * i, row[4],
			row[7] if row.size() > 7 else {})


## Reparteix una peça en cercle; `primera` i `última` deixen un tram obert.
func _roda(row: Array) -> void:
	var opcions: Dictionary = row[9] if row.size() > 9 else {}
	for i in range(int(row[6]), int(row[7]) + 1):
		var angle := 360.0 / float(row[5]) * i + float(opcions.get("desfasa", 0.0))
		var out := Vector3(0, 0, row[4]).rotated(Vector3.UP, deg_to_rad(angle))
		_posa(row[0], Vector3(row[1], row[2], row[3]) + out, angle + float(row[8]), opcions)


## Pas cap a un altre lloc: s'hi va travessant-lo, sense cap tecla.
func _sortida(row: Array) -> void:
	if row[0] == "mapa":
		var gate := GATE.new()
		gate.name = "PortaCami"
		gate.position = Vector3(row[3], float(row[4]) + EXIT_HEIGHT * 0.5, row[5])
		gate.size = Vector3(row[6], EXIT_HEIGHT, row[7])
		add_child(gate)
		return
	var trigger := EXIT.new()
	if fusiona:
		for link in UNIO.links(_id()):
			if link["id"] == row[0] and link["arrival"] == row[1]:
				trigger = SEAMLESS.new()
				trigger.unio = link
	trigger.name = "Sortida_%s" % row[0]
	trigger.scene_path = TRANSITIONS.scene_path(row[0])
	trigger.arrival_id = row[1]
	trigger.transition_title = row[2]
	trigger.position = Vector3(row[3], float(row[4]) + EXIT_HEIGHT * 0.5, row[5])
	trigger.size = Vector3(row[6], EXIT_HEIGHT, row[7])
	add_child(trigger, true)


## Fita del mapa provincial a l'arribada.
func _descobreix(lloc: StringName) -> void:
	var at: Array = taula("ARRIBADA", [])
	if lloc == &"" or at.is_empty():
		return
	var fita := LANDMARK.new()
	fita.name = "FitaViatge"
	fita.location_id = lloc
	fita.radius = LANDMARK_RADIUS
	fita.position = Vector3(at[0], at[1] + 1.4, at[2])
	add_child(fita)


## Una llum de nit sense ombra al primer punt de llum de la peça.
func _llum(node: Node3D, nom: String) -> void:
	var punts := CityKit.anchors(nom, "light")
	if punts.is_empty():
		return
	var lamp := _omni(node, punts[0]["position"], LAMP_RANGE, taula("COLOR_LLUM", LAMP_COLOR))
	lamp.light_energy = LAMP_ENERGY
	if not taula("INTERIOR", false):
		_b.night_lights.append({"light": lamp, "energy": LAMP_ENERGY})


func _omni(parent: Node3D, pos: Vector3, abast: float, color: Color) -> OmniLight3D:
	var lamp := OmniLight3D.new()
	lamp.position = pos
	lamp.light_color = color
	lamp.omni_range = abast
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = LAMP_FADE
	lamp.distance_fade_length = 6.0
	parent.add_child(lamp)
	return lamp


func _fons(cfg: Dictionary) -> void:
	if cfg.has("terra"):
		var hole: Array = cfg.get("forat", [0.0, 0.0, 0.0, 0.0])
		for r: Array in [[-FAR_SIZE, FAR_SIZE, -FAR_SIZE, hole[2]], [-FAR_SIZE, FAR_SIZE, hole[3], FAR_SIZE],
				[-FAR_SIZE, hole[0], hole[2], hole[3]], [hole[1], FAR_SIZE, hole[2], hole[3]]]:
			if r[1] <= r[0] or r[3] <= r[2]:
				continue
			for free: Rect2 in _sense_mar(Rect2(r[0], r[2], r[1] - r[0], r[3] - r[2]), float(cfg.get("y", 0.0))):
				_b.lamina(free, FAR_Y + float(cfg.get("y", 0.0)), cfg["terra"], "TerraLluny")
	if cfg.has("barri"):
		var barri := _barri(cfg["barri"])
		var forat: Array = cfg.get("forat", [0.0, 0.0, 0.0, 0.0])
		if per_trams:
			var shapes: Array = []
			await FeinaAPart.fes(get_tree(), func() -> void: shapes.assign(FAR.shape(barri, forat)))
			if FeinaAPart.tancant: return
			FAR.place(self, barri, shapes, "Ciutat")
			await _respira()
			if FeinaAPart.tancant: return
		else:
			FAR.build(self, barri, forat)
	if cfg.has("serra"):
		var s: Dictionary = cfg["serra"]
		var root := Node3D.new()
		root.name = "Serra"
		root.rotation_degrees.y = s.get("gir", 180.0)
		add_child(root)
		var haze: Material = _b.boirina(s.get("color", Color(0.50, 0.53, 0.57)))
		var radi: float = s.get("radi", 270.0)
		var height := Vector2(s.get("baix", 40.0), s.get("alt", 80.0))
		var arc: float = s.get("arc", 1.4)
		if per_trams:
			var arrays: Array = []
			await FeinaAPart.fes(get_tree(), func() -> void: arrays.assign(HORTA.sierra_arrays(radi, 80.0, height, arc)))
			if FeinaAPart.tancant: return
			HORTA.place_sierra(root, haze, arrays)
			await _respira()
			if FeinaAPart.tancant: return
		else:
			HORTA.sierra(root, haze, radi, 80.0, height, arc)


## El barri del fons, sense cases on hi ha un districte de veritat, ni al mar, ni al camí que se'n va.
func _barri(cfg: Dictionary) -> Dictionary:
	var out := cfg.duplicate()
	var closed: Array = cfg.get("sense", []).duplicate()
	var rects: Array[Rect2] = []
	if fusiona:
		for link in UNIO.links(_id()):
			rects.append(VEI_AREA.empremta(link))
			rects.append_array(VEI_AREA.mars(link))
	for row: Array in taula("SORTIDES", []):
		if row[0] == "mapa":
			rects.append(VEI_AREA.cami(row, taula("LIMITS", [50.0, -50.0, 50.0])))
	for row: Array in taula("AIGUA", []):
		rects.append(Rect2(row[0], row[2], row[1] - row[0], row[3] - row[2]))
	for r in rects:
		closed.append([r.position.x, r.end.x, r.position.y, r.end.y])
	out["sense"] = closed
	return out


## Trossos de `area` que no cauen damunt del mar d'un districte veí, si aquest mar és més avall.
func _sense_mar(area: Rect2, y: float) -> Array[Rect2]:
	var pieces: Array[Rect2] = [area]
	if not fusiona:
		return pieces
	for link in UNIO.links(_id()):
		for sea: Rect2 in VEI_AREA.mars(link, FAR_Y + y):
			var next: Array[Rect2] = []
			for p in pieces:
				next.append_array(VEI_AREA.resta(p, sea))
			pieces = next
	return pieces

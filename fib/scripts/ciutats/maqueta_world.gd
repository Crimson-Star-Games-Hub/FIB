extends "res://scripts/district_world.gd"
## Munta la **maqueta** d'una ciutat a partir d'una taula de dades (`maqueta_<ciutat>.gd`).
## Aquí no hi va res de cap ciutat concreta: qui en vulgui una de nova escriu una taula.
## Guia pas a pas: `documentation/FIB/Guia per muntar les ciutats.md`.
##
## La taula és un script amb aquestes constants (només `TERRES` i `PECES` són obligatòries):
##   LIMITS   := [mitja_x, z_nord, z_sud]            on s'acaba el lloc; el que es veu hi és a PERIMETRE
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
##   RELLEU   := [[x, z, radi x, radi z, alçada], ...]  turons i clots; LLIT := {...} fons de l'aigua (ciutat_relleu.gd)
##   PERIMETRE := [...]                              què tanca el lloc, a la vista (ciutat_perimetre.gd)
##   AIGUA    := [[x0, x1, z0, z1, y, "mar" o material], ...]
##   CAMPS    := [[x0, x1, z0, z1, conreu], ...]   maqueta_camps.gd: solcs i plantes, dins o fora de LIMITS
##   FONS     := {"terra": material, "forat": [x0, x1, z0, z1], "y": 0.0, "serra": {...}, "barri": {...}}   barri: maqueta_far.gd
##   SORTIDES := [[id de la ubicació, arribada, títol, x, y, z, ample X, fons Z], ...]  passos cap a un altre lloc del joc;
##               ["mapa", &"", "", ...] és una porta de camí: obre el mapa global per triar destinació
##               Un novè valor "porta" vol dir porta tancada d'un edifici: s'hi entra amb [E] (`SceneDoor`)
##   DESCOBREIX := &"id"                            lloc del mapa provincial que es descobreix en arribar-hi
##   VISTES   := {"nom": [càmera x, y, z, mira x, y, z]}               captures

const HORTA := preload("res://scripts/caos_horta.gd")
const BUILDER := preload("res://scripts/ciutats/maqueta_builder.gd")
const FAR := preload("res://scripts/ciutats/maqueta_far.gd")
const BATCHER := preload("res://scripts/static_batcher.gd")
const SLICES := preload("res://scripts/world_slices.gd")
const SHADOWS := preload("res://scripts/district_shadows.gd")
const EXIT := preload("res://scripts/scene_exit_trigger.gd")
const DOOR := preload("res://scripts/scene_door.gd")
const GATE := preload("res://scripts/ciutats/city_gate.gd")
const SEAMLESS := preload("res://scripts/ciutats/seamless_exit.gd")
const UNIO := preload("res://scripts/ciutats/districte_unio.gd")
const VEI_AREA := preload("res://scripts/ciutats/districte_area.gd")
const LANDMARK := preload("res://scripts/travel_landmark.gd")
const TRANSITIONS := preload("res://scripts/scene_transitions.gd")
const CAMPS := preload("res://scripts/ciutats/maqueta_camps.gd")
const PERIMETRE := preload("res://scripts/ciutats/ciutat_perimetre.gd")
const DESGAST := preload("res://scripts/ciutats/ciutat_desgast.gd")

const BOUND_HEIGHT := 60.0
const EXIT_HEIGHT := 4.0
const LANDMARK_RADIUS := 8.0
const FAR_SIZE := 460.0
const FAR_Y := -0.35
const LAMP_RANGE := 7.0
const LAMP_ENERGY := 1.6
const LAMP_COLOR := Color(1.0, 0.72, 0.42)
const LAMP_FADE := 34.0

## Script amb les dades de la ciutat.
@export var dades: Script
## Fusiona les malles i les ombres. Les comprovacions ho apaguen per llegir cada peça.
@export var fusiona := true

signal acabat

## Peces posades: [{nom, node, fons, clavada}]. Ho llegeixen les comprovacions i les captures.
var posades: Array[Dictionary] = []
## Turons, clots i fons de l'aigua, o null si el lloc és pla.
var relleu: CiutatRelleu


func _ready() -> void:
	if dades == null:
		push_warning("Maqueta: falta la taula de dades")
		return
	DESGAST.begin(self)
	_b = BUILDER.new(self)
	await _prepara_relleu(dades)
	if FeinaAPart.tancant: return
	relleu = CiutatRelleu.de(dades)
	_b.relleu = relleu
	_b.aigues = taula("AIGUA", [])
	for row: Array in taula("TERRES", []):
		_b.terra(row)
		if per_trams: await _respira()
		if FeinaAPart.tancant: return
	for row: Array in taula("FILERES", []):
		_b.filera(row)
	for row: Array in taula("LLUMS", []):
		_omni(self, puja(Vector3(row[0], row[1], row[2])), row[3], row[5]).light_energy = row[4]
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
	PERIMETRE.build(self)
	if per_trams: await _respira()
	if FeinaAPart.tancant: return
	CAMPS.build(self, taula("CAMPS", []))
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
		var net := vora()
		_build_bounds(limits[0] + net, limits[1] - net, limits[2] + net, BOUND_HEIGHT)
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
		await _prepara_relleu(load(UNIO.TABLE % link["id"]))
		if FeinaAPart.tancant: return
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


## Calcula el relleu d'una taula fora del fil principal si el lloc es munta mentre es juga.
func _prepara_relleu(table: Script) -> void:
	if per_trams and not CiutatRelleu.fet(table):
		CityKit.catalog()
		await FeinaAPart.fes(get_tree(), func() -> void: CiutatRelleu.de(table))


## El mateix punt de la taula, amb el relleu del terreny.
func puja(pos: Vector3) -> Vector3:
	return pos if relleu == null else pos + Vector3.UP * relleu.alcada(pos.x, pos.z)


## Posa sobre el relleu algú que s'ha col·locat amb la cota plana de la taula.
func assenta_un(node: Node3D) -> void:
	if relleu != null and relleu.has_land:
		node.global_position = puja(node.global_position)


func _posa(nom: String, pos: Vector3, gir: float, opcions: Dictionary) -> void:
	var fons: bool = opcions.get("fons", false)
	var lift := puja(pos).y - pos.y
	pos.y += lift
	var node := ReservaAssets.spawn(self, nom, pos, gir, 1.0, opcions.get("solida", false)) if nom.begins_with("RV_") \
		else CityKit.spawn(self, nom, pos, gir, not fons)
	if node == null:
		return
	if opcions.has("pinta"):
		CityKit.paint(node, opcions["pinta"])
	if opcions.has("colors"):
		CityKit.vary(node, opcions["colors"])
	if fusiona:
		FlagWind.animate(node)
	posades.append({"nom": nom, "node": node, "fons": fons, "clavada": opcions.get("clavada", false), "puja": lift})
	if not fons:
		_llum(node, nom)


## Repeteix una peça en fila o en cercle.
func _tira(row: Array) -> void:
	for p in CiutatRelleu.tira(row):
		_posa(p["nom"], p["pos"], p["gir"], p["opcions"])


func _roda(row: Array) -> void:
	for p in CiutatRelleu.roda(row):
		_posa(p["nom"], p["pos"], p["gir"], p["opcions"])


## Pas cap a un altre lloc: s'hi va travessant-lo, sense cap tecla.
func _sortida(row: Array) -> void:
	if row[0] == "mapa":
		var gate := GATE.new()
		gate.name = "PortaCami"
		gate.position = Vector3(row[3], float(row[4]) + EXIT_HEIGHT * 0.5, row[5])
		gate.size = Vector3(row[6], EXIT_HEIGHT, row[7])
		add_child(gate)
		return
	# Un edifici amb la porta tancada: s'hi entra mirant-la i prement [E], com a tot arreu.
	if row.size() > 8 and row[8] == "porta":
		var door := DOOR.new()
		door.name = "Porta_%s" % row[0]
		door.scene_path = TRANSITIONS.scene_path(row[0])
		door.arrival_id = row[1]
		door.transition_title = row[2]
		door.prompt = DOOR.PROMPT_OUT if taula("INTERIOR", false) else DOOR.PROMPT
		door.size = Vector3(row[6], EXIT_HEIGHT, row[7])
		door.position = Vector3(row[3], float(row[4]) + EXIT_HEIGHT * 0.5, row[5])
		add_child(door)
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
	# Els focs ja porten la seva llum pampallugant (AmbientFx en néixer la peça).
	if node.find_child("LlumFlama", true, false) != null:
		return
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
		var haze: Material = HORTA.sierra_material(s.get("color", Color(0.50, 0.53, 0.57)), s.get("alt", 80.0), s.get("neu", 2.0))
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


## Metres de LIMITS fins a la caixa invisible que hi ha darrere del perímetre.
func vora() -> float:
	return PERIMETRE.net(self)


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
	for row: Array in taula("CAMPS", []):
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

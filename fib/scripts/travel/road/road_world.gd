extends "res://scripts/ciutats/maqueta_world.gd"
## Munta una **escena de carretera** amb la mateixa mena de taula que les ciutats. Hi afegeix el que totes
## comparteixen: el terreny (`road_terrain.gd`), les peces de `carretera_base.gd` i la natura del voral.
##
## Diferències amb una ciutat:
##   - Totes les posicions són en coordenades de carretera (`RoadTerrain`): `x` metres a la dreta de l'eix,
##     `z` al llarg i `y` a partir del terra, sigui a la cota que sigui.
##   - Les peces `RV_*` tenen col·lisió, si no porten `{"pas": true}`. També n'hi pot haver del kit d'El Raso
##     (`RB_` i la clau de `RasoAssets`).
##   - FOCS   := [[x, y, z, mida], ...]   foc de veritat: flama, fum i llum
##   - NATURA := [[peça, quantes per 1.000 m², distància mínima i màxima a l'eix, escala mínima i màxima,
##                 "tronc", "bloc" o "", fins on es veu], ...]
##   VAQUES := [[x, z, gir], ...]       vaca morta, que topa
##   TAQUES := [[mena de `DecalLibrary`, x, z, ample, llarg, gir], ...]   taques a terra
##   RETOLS := [[text de `CaosSigns`, x, y, z, gir, ample], ...]          rètols de planxa
##   PINTATS := [[text, x, y, z, gir, alçada de la lletra], ...]          lletres pintades a la paret
##   SOLIDS := [[x, y, z, ample, alt, fons], ...]    topalls invisibles dels models que no en porten
##   RECTA  := true                     sense corba: x i z són les del món (cal si hi ha un edifici)
##   TREPITJAT := [[x0, x1, z0, z1]]    on no surt herba perquè hi passa gent
##   ESPLANADA := [x0, x1, z0, z1]      tros pla al costat de la carretera; només amb `RECTA`. El que la
##                                      base posa a tot arreu (murs, mates...) no hi entra

const BASE := preload("res://scripts/travel/road/carretera_base.gd")
const CAMP_FIRE := preload("res://scripts/camp_fire.gd")
const SIGNS := preload("res://scripts/caos_signs.gd")
const SIGN_MESH := preload("res://scripts/caos_facade_mesh.gd")
const SIGN_MATERIALS := preload("res://scripts/caos_facade_materials.gd")
## Taules que se sumen a les de la base en lloc de substituir-les.
const ADDED: Array[String] = ["PECES", "TIRES", "FOCS", "NATURA"]
## Tros on creix alguna cosa: més ample i llarg que el que es trepitja.
const WILD := Vector2(62.0, 116.0)
## Pas que la natura deixa lliure al voltant de cada peça, enemic i pas.
const CLEAR := 1.4
const WALK_CLEAR := 2.2
const TRUNK_RADIUS := 0.07
## Mig pas que els filats deixen obert per a la carretera.
const ROAD_GAP := 6.0
const ROAD_TAIL := 6.0
## Herba seca de la mateixa mata que els solars d'El Raso: quantes, a clapes, i fins on es veuen.
const GRASS := 5200
const GRASS_FROM := 5.0
const GRASS_CHUNK := 26.0
const GRASS_SEE := 62.0
const GRASS_SIZE := Vector2(0.5, 1.3)
const FIRE_COLOR := Color(1.0, 0.56, 0.24)
const FIRE_RANGE := 13.0
const FIRE_ENERGY := 3.0
const COW_BOX := Vector3(1.3, 0.75, 2.3)
const STAIN_LIFT := 0.05
const PAINT_PIXELS := 96
const PAINT_COLOR := Color(0.36, 0.13, 0.08, 0.82)
## Sang vella, gairebé negra, i la que xopa el ventre obert de la vaca.
const DRY_BLOOD := Color(0.30, 0.10, 0.08)
const WOUND := Color(0.62, 0.02, 0.02)
const WOUND_SIZE := Vector3(2.2, 1.3, 2.2)
## La pose de mort de la vaca queda aixecada de terra: se l'abaixa.
const COW_SINK := 0.13


var _paved: Array = []


func _ready() -> void:
	RoadTerrain.shape_for(taula("RECTA", false), taula("ESPLANADA", []))
	RoadTerrain.build(self)
	await super()
	for row: Array in taula("FOCS", []):
		_foc(RoadTerrain.at(row[0], row[2], row[1]), row[3])
	for row: Array in taula("VAQUES", []):
		_vaca(RoadTerrain.at(row[0], row[1]), float(row[2]) + RoadTerrain.yaw_at(row[1]))
	for row: Array in taula("TAQUES", []):
		_taca(self, row[0], RoadTerrain.at(row[1], row[2], STAIN_LIFT), Vector2(row[3], row[4]), row[5])
	var signs = SIGN_MESH.new(self, "Retols", SIGN_MATERIALS.pieces())
	for row: Array in taula("RETOLS", []):
		SIGNS.place(self, signs, row[0], RoadTerrain.at(row[1], row[3], row[2]),
			Basis(Vector3.UP, deg_to_rad(float(row[4]) + RoadTerrain.yaw_at(row[3]))), row[5])
	signs.commit()
	for row: Array in taula("PINTATS", []):
		_pintat(row[0], RoadTerrain.at(row[1], row[3], row[2]), float(row[4]) + RoadTerrain.yaw_at(row[3]), row[5])
	for row: Array in taula("SOLIDS", []):
		_b.add_collision_box(self, Vector3(row[3], row[4], row[5]), RoadTerrain.at(row[0], row[2], row[1]))
	_natura()


func taula(key: String, other: Variant) -> Variant:
	var shared: Dictionary = (BASE as Script).get_script_constant_map()
	var own: Variant = super(key, shared.get(key, other))
	if ADDED.has(key):
		var common: Array = shared.get(key, [])
		if key in ["PECES", "TIRES"]:
			common = common.filter(func(row: Array) -> bool: return not _in_yard(row))
		own = common + (own as Array) if dades != BASE and _own_has(key) else common
	match key:
		"PERIMETRE":
			return _filats()
		"CAPS_OBERTS":
			var lim: Array = taula("LIMITS", [])
			return [lim[1], lim[2]].map(func(z: float) -> Rect2:
				return Rect2(RoadTerrain.center(z) - ROAD_GAP, z - 7.0, ROAD_GAP * 2.0, 14.0))
		"PASSOS":
			return (own as Array).map(func(p: Array) -> Array:
				var at := RoadTerrain.at(p[0], p[2], p[1])
				return [at.x, at.y, at.z])
		"ARRIBADA":
			var at := RoadTerrain.at(own[0], own[2], own[1])
			return [at.x, at.y, at.z, float(own[3]) + RoadTerrain.yaw_at(own[2])]
	return own


## El que tanca l'escena a la vista: un filat de finca a banda i banda, obert només on passa la carretera.
func _filats() -> Dictionary:
	var lim: Array = taula("LIMITS", [])
	var far: float = lim[0]
	var out := {"ponent": [["filat", float(lim[1]) - 1.0, float(lim[2]) + 1.0]], "llevant": [["filat", float(lim[1]) - 1.0, float(lim[2]) + 1.0]]}
	for side: Array in [["nord", lim[1]], ["sud", lim[2]]]:
		var middle := RoadTerrain.center(side[1])
		out[side[0]] = [["filat", -far - 1.0, middle - ROAD_GAP], ["filat", middle + ROAD_GAP, far + 1.0]]
		# El filat segueix la carretera enllà dels caps: des de l'asfalt tampoc no es pot fer la volta.
		var a := minf(side[1], float(side[1]) + signf(side[1]) * ROAD_TAIL)
		var b := maxf(side[1], float(side[1]) + signf(side[1]) * ROAD_TAIL)
		out["ponent"].append(["filat", a, b, {"linia": middle - ROAD_GAP}])
		out["llevant"].append(["filat", a, b, {"linia": middle + ROAD_GAP}])
	return out


func cota_terra(p: Vector2) -> float:
	return RoadTerrain.ground(p.x, p.y)


## Si una fila de la base (una peça o una tira sencera) aniria a parar a l'esplanada.
func _in_yard(row: Array) -> bool:
	var yard: Array = super.taula("ESPLANADA", [])
	if yard.is_empty():
		return false
	var last: float = row[3]
	if row.size() > 6 and row[6] is Array:
		last += float(row[6][2]) * float(row[5])
	return row[1] >= yard[0] and row[1] <= yard[1] and maxf(row[3], last) >= yard[2] and minf(row[3], last) <= yard[3]


## Cert si el punt és dins d'un paviment o d'una esplanada: no hi neix res.
func _is_paved(at: Vector3) -> bool:
	for g: Array in _paved:
		if at.x > g[0] and at.x < g[1] and at.z > g[2] and at.z < g[3]:
			return true
	return false


func _own_has(key: String) -> bool:
	return dades != null and dades.get_script_constant_map().has(key)


func _posa(nom: String, pos: Vector3, gir: float, opcions: Dictionary) -> void:
	var at := RoadTerrain.at(pos.x, pos.z, pos.y)
	var yaw := gir + RoadTerrain.yaw_at(pos.z)
	if nom.begins_with("RB_"):
		posades.append({"nom": nom, "node": RasoAssets.spawn(self, nom.trim_prefix("RB_"), at, yaw, 1.0, not opcions.get("pas", false)),
			"fons": false, "clavada": true})
		return
	var before := posades.size()
	super(nom, at, yaw, opcions)
	if posades.size() == before or not nom.begins_with("RV_") or opcions.get("pas", false) or opcions.get("fons", false):
		return
	var node: Node3D = posades[-1]["node"]
	PropCollision.add_for_prop(node, MansionAssets.local_aabb(node.get_child(0)), nom)


func _foc(pos: Vector3, mida: float) -> void:
	DistrictShadows.limit_light(CAMP_FIRE.add_light(self, pos + Vector3.UP * 0.9, FIRE_COLOR, FIRE_ENERGY, FIRE_RANGE,
		true, false, 1.2, "LlumFoc"))
	CAMP_FIRE.add_particles(self, pos, mida * 0.6, true, 14)
	CAMP_FIRE.add_flame(self, pos, mida, 3.0, "Flama")


## Almagra sobre la calç, gastada per la pluja.
func _pintat(text: String, pos: Vector3, gir: float, mida: float) -> void:
	var label := Label3D.new()
	label.name = "Pintat"
	label.text = text
	label.font_size = PAINT_PIXELS
	label.pixel_size = mida / PAINT_PIXELS
	label.outline_size = 0
	label.modulate = PAINT_COLOR
	label.shaded = true
	label.double_sided = false
	label.position = pos
	label.rotation_degrees.y = gir
	label.set_meta(&"sign_text", text)
	add_child(label)


func _vaca(pos: Vector3, gir: float) -> void:
	var cow := RanchCowModel.new()
	cow.name = "VacaMorta"
	cow.position = pos + Vector3.DOWN * COW_SINK
	cow.rotation_degrees.y = gir
	add_child(cow)
	cow.show_death_pose()
	PropCollision.add_box(cow, COW_BOX, Vector3(0.0, COW_BOX.y * 0.5, 0.0))
	for kind: String in ["blood_stain", "blood_stain", "blood_splat"]:
		var wound := _taca(cow, kind, Vector3(0.0, WOUND_SIZE.y * 0.5 + COW_SINK, 0.1), Vector2(WOUND_SIZE.x, WOUND_SIZE.z), 0.0)
		wound.size.y = WOUND_SIZE.y
		wound.modulate = WOUND
		wound.normal_fade = 0.0
		wound.upper_fade = 0.01
		wound.lower_fade = 0.01


func _taca(parent: Node3D, kind: String, pos: Vector3, mida: Vector2, gir: float) -> Decal:
	var stain := DecalDresser.make_floor(kind, pos, mida, deg_to_rad(gir))
	if kind.begins_with("blood"):
		stain.modulate = DRY_BLOOD
	parent.add_child(stain)
	return stain


# --- Natura ------------------------------------------------------------------------

func _natura() -> void:
	var root := Node3D.new()
	root.name = "Natura"
	root.set_meta(StaticBatcher.KEEP_META, true)
	add_child(root)
	var body := StaticBody3D.new()
	body.name = "NaturaCol"
	root.add_child(body)
	var taken := _taken()
	_paved = (taula("TERRES", []) as Array) + ([taula("ESPLANADA", [])] if not (taula("ESPLANADA", []) as Array).is_empty() else [])
	var rng := RandomNumberGenerator.new()
	rng.seed = 1951
	for row: Array in taula("NATURA", []):
		var entries: Array = []
		var area := (float(row[3]) - float(row[2])) * WILD.y * 4.0
		for i in roundi(area / 1000.0 * float(row[1])):
			var side := -1.0 if rng.randf() < 0.5 else 1.0
			var at := RoadTerrain.at(side * rng.randf_range(row[2], row[3]), rng.randf_range(-WILD.y, WILD.y))
			var size := rng.randf_range(row[4], row[5])
			var yaw := rng.randf() * TAU
			var radius: float = CiutatDesgast._size(row[0]).x * size * 0.4
			var here := Vector2(at.x, at.z)
			if RoadTerrain.distance(at.x, at.z) < row[2] or _is_paved(at) or taken.any(func(t: Array) -> bool:
					return here.distance_to(t[0]) < t[1] + radius):
				continue
			taken.append([here, radius])
			# Una mica clavada: el terreny fa pendent i cap mata no s'hi ha d'aguantar per un costat.
			at.y -= 0.05 * size
			entries.append([Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * size), at), Color.WHITE])
			_topa(body, row[6], CiutatDesgast._size(row[0]) * size, at, yaw)
		if not entries.is_empty():
			CiutatDesgast.multi(root, row[0], entries, row[7])
	_herba(root, rng)


## Herba a clapes. No topa ni fa ombra.
func _herba(root: Node3D, rng: RandomNumberGenerator) -> void:
	var patches := FastNoiseLite.new()
	patches.seed = 77
	patches.frequency = 0.09
	_paved = (taula("TERRES", []) as Array) + (taula("TREPITJAT", []) as Array)
	var entries: Array = []
	for i in GRASS:
		var side := -1.0 if rng.randf() < 0.5 else 1.0
		# Més espessa a prop de la carretera, que és on es mira.
		var away := lerpf(GRASS_FROM, WILD.x - 8.0, pow(rng.randf(), 1.6))
		var at := RoadTerrain.at(side * away, rng.randf_range(-WILD.y, WILD.y), -0.02)
		if patches.get_noise_2d(at.x, at.z) < -0.08 or RoadTerrain.distance(at.x, at.z) < GRASS_FROM or _is_paved(at):
			continue
		var size := rng.randf_range(GRASS_SIZE.x, GRASS_SIZE.y)
		entries.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * size), at), Color.WHITE])
	ChunkedMultiMesh.build(root, "Herba", entries, GRASS_CHUNK,
		[{"mesh": RasoYards.weed_mesh(), "suffix": "LOD0", "range_end": GRASS_SEE}])


## On ja hi ha alguna cosa o hi ha de passar algú: [[punt, radi], ...].
func _taken() -> Array:
	var out: Array = []
	for piece in posades:
		var node: Node3D = piece["node"]
		var box := MansionAssets.local_aabb(node.get_child(0))
		var middle: Vector3 = node.transform * box.get_center()
		out.append([Vector2(middle.x, middle.z), Vector2(box.size.x, box.size.z).length() * 0.5 + CLEAR])
	for p: Array in taula("PASSOS", []) + [taula("ARRIBADA", [])]:
		out.append([Vector2(p[0], p[2]), WALK_CLEAR])
	for enemy: Dictionary in taula("ENEMICS", []):
		for p: Array in enemy["ruta"]:
			var at := RoadTerrain.at(p[0], p[1])
			out.append([Vector2(at.x, at.z), WALK_CLEAR])
	return out


func _topa(body: StaticBody3D, kind: String, size: Vector3, at: Vector3, yaw: float) -> void:
	if kind == "":
		return
	var shape := CollisionShape3D.new()
	if kind == "tronc":
		var trunk := CylinderShape3D.new()
		trunk.radius = clampf(maxf(size.x, size.z) * TRUNK_RADIUS, 0.12, 0.45)
		trunk.height = minf(size.y, 3.0)
		shape.shape = trunk
		shape.position = at + Vector3.UP * trunk.height * 0.5
	else:
		var box := BoxShape3D.new()
		box.size = Vector3(size.x * 0.75, size.y * 0.8, size.z * 0.75)
		shape.shape = box
		shape.position = at + Vector3.UP * box.size.y * 0.5
		shape.rotation.y = yaw
	body.add_child(shape)

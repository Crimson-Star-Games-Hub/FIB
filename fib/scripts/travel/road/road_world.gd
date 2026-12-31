extends "res://scripts/ciutats/maqueta_world.gd"
## Munta una **escena de carretera** amb la mateixa mena de taula que les ciutats. Hi afegeix el que totes
## comparteixen: el terreny (`road_terrain.gd`), les peces de `carretera_base.gd` i la natura del voral.
##
## Diferències amb una ciutat:
##   - Totes les posicions són en coordenades de carretera (`RoadTerrain`): `x` metres a la dreta de l'eix,
##     `z` al llarg i `y` a partir del terra, sigui a la cota que sigui.
##   - Les peces `RV_*` tenen col·lisió, si no porten `{"pas": true}`.
##   - FOCS   := [[x, y, z, mida], ...]   foc de veritat: flama, fum i llum
##   - NATURA := [[peça, quantes per 1.000 m², distància mínima i màxima a l'eix, escala mínima i màxima,
##                 "tronc", "bloc" o "", fins on es veu], ...]

const BASE := preload("res://scripts/travel/road/carretera_base.gd")
const CAMP_FIRE := preload("res://scripts/camp_fire.gd")
## Taules que se sumen a les de la base en lloc de substituir-les.
const ADDED: Array[String] = ["PECES", "TIRES", "FOCS", "NATURA"]
## Tros on creix alguna cosa: més ample i llarg que el que es trepitja.
const WILD := Vector2(62.0, 116.0)
## Pas que la natura deixa lliure al voltant de cada peça, enemic i pas.
const CLEAR := 1.4
const WALK_CLEAR := 2.2
const TRUNK_RADIUS := 0.07
## Herba seca de la mateixa mata que els solars d'El Raso: quantes, a clapes, i fins on es veuen.
const GRASS := 5200
const GRASS_FROM := 5.0
const GRASS_CHUNK := 26.0
const GRASS_SEE := 62.0
const GRASS_SIZE := Vector2(0.5, 1.3)
const FIRE_COLOR := Color(1.0, 0.56, 0.24)
const FIRE_RANGE := 13.0
const FIRE_ENERGY := 3.0


func _ready() -> void:
	RoadTerrain.build(self)
	await super()
	for row: Array in taula("FOCS", []):
		_foc(RoadTerrain.at(row[0], row[2], row[1]), row[3])
	_natura()


func taula(key: String, other: Variant) -> Variant:
	var shared: Dictionary = (BASE as Script).get_script_constant_map()
	var own: Variant = super(key, shared.get(key, other))
	if ADDED.has(key):
		own = (shared.get(key, []) as Array) + (own as Array) if dades != BASE and _own_has(key) else own
	match key:
		"PASSOS":
			return (own as Array).map(func(p: Array) -> Array:
				var at := RoadTerrain.at(p[0], p[2], p[1])
				return [at.x, at.y, at.z])
		"ARRIBADA":
			var at := RoadTerrain.at(own[0], own[2], own[1])
			return [at.x, at.y, at.z, float(own[3]) + RoadTerrain.yaw_at(own[2])]
	return own


func _own_has(key: String) -> bool:
	return dades != null and dades.get_script_constant_map().has(key)


func _posa(nom: String, pos: Vector3, gir: float, opcions: Dictionary) -> void:
	var before := posades.size()
	super(nom, RoadTerrain.at(pos.x, pos.z, pos.y), gir + RoadTerrain.yaw_at(pos.z), opcions)
	if posades.size() == before or not nom.begins_with("RV_") or opcions.get("pas", false) or opcions.get("fons", false):
		return
	var node: Node3D = posades[-1]["node"]
	PropCollision.add_for_prop(node, MansionAssets.local_aabb(node.get_child(0)), nom)


func _foc(pos: Vector3, mida: float) -> void:
	DistrictShadows.limit_light(CAMP_FIRE.add_light(self, pos + Vector3.UP * 0.9, FIRE_COLOR, FIRE_ENERGY, FIRE_RANGE,
		true, false, 1.2, "LlumFoc"))
	CAMP_FIRE.add_particles(self, pos, mida * 0.6, true, 14)
	CAMP_FIRE.add_flame(self, pos, mida, 3.0, "Flama")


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
			if RoadTerrain.distance(at.x, at.z) < row[2] or taken.any(func(t: Array) -> bool:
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
	var entries: Array = []
	for i in GRASS:
		var side := -1.0 if rng.randf() < 0.5 else 1.0
		# Més espessa a prop de la carretera, que és on es mira.
		var away := lerpf(GRASS_FROM, WILD.x - 8.0, pow(rng.randf(), 1.6))
		var at := RoadTerrain.at(side * away, rng.randf_range(-WILD.y, WILD.y), -0.02)
		if patches.get_noise_2d(at.x, at.z) < -0.08 or RoadTerrain.distance(at.x, at.z) < GRASS_FROM:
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

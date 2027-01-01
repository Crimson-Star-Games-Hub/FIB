extends RefCounted
## **Skyline compartit de Ciudad Caos 2.0**: el que es veu més enllà dels
## edificis on s'arriba caminant. La ciutat no s'acaba al límit del mapa.
##
## Tot plegat són unes poques malles sense col·lisió ni ombra: es fusionen aquí
## mateix, a part del món, perquè la mida de l'skyline no faci descartar els
## oclusors del districte (`StaticOccluder.MAX_WORLD_EXTENT`).
##
## `cfg`:
##   - `seed`: llavor de la ciutat de fons
##   - `hole`: [x0, z0, x1, z1] que ja omple el districte
##   - `landmarks`: {"cathedral": Vector3, "concrete": Vector3, ...}
##   - `river` (opcional): [z0, z1] sense terra ni cases
##   - `acabat` (opcional): cert si el fons porta finestres i colors, com el districte
##   - `fields_from` (opcional): Z a partir de la qual no hi ha ciutat, sinó horta

const HORTA := preload("res://scripts/caos_horta.gd")
const KIT := preload("res://scripts/caos_facade_kit.gd")
const LANDMARKS := preload("res://scripts/caos_landmarks.gd")

const MESH := preload("res://scripts/caos_facade_mesh.gd")
const FACE := preload("res://scripts/caos_facade_face.gd")
const MATERIALS := preload("res://scripts/caos_facade_materials.gd")

## Façanes de la ciutat de fons: [estil, color].
const FAR_LOOKS := [
	[&"popular_mao", Color(0.52, 0.36, 0.27)], [&"avinguda_guix", Color(0.76, 0.68, 0.53)],
	[&"popular_guix", Color(0.72, 0.58, 0.44)], [&"avinguda_mao", Color(0.60, 0.46, 0.35)],
	[&"popular_formigo", Color(0.58, 0.55, 0.49)],
]
const FAR_ROOF := Color(0.46, 0.42, 0.37)
const LANDMARK_STONE := Color(0.70, 0.62, 0.47)
const FAR_CONCRETE := Color(0.52, 0.50, 0.45)
const CELL := 27.0
const RADIUS := 235.0
const NEAR_RADIUS := 125.0
const SKIP_CHANCE := 0.16
const NEAR_HEIGHT := Vector2(15.0, 34.0)
const FAR_HEIGHT := Vector2(9.0, 24.0)
## Els edificis que taparien una fita vista des del centre del districte.
const LOW_HEIGHT := 11.0
const SIGHT_HALF_WIDTH := 24.0
const GROUND_SIZE := 1000.0
const GROUND_Y := -0.3
const FIELD_STEP := 9.0
const FIELD_HALF_X := 110.0
const FIELD_DEPTH := 100.0
## Carrascoy i la Cresta del Gallo, sempre al sud.
const SIERRA_RADIUS := 270.0
const SIERRA_DEPTH := 70.0
const SIERRA_HEIGHT := Vector2(34.0, 62.0)
const SIERRA_ARC := 1.25
const SIERRA_STEPS := 72
## La boira del joc, pensada per a carrers, se la menjaria del tot: porta la
## calitja pintada al color.
const SIERRA_COLOR := Color(0.50, 0.53, 0.57)
const MONTEAGUDO_POS := Vector3(230.0, 0.0, -300.0)

static var _paints: Dictionary = {}


static func build(b, parent: Node3D, cfg: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "SkylineCiutat"
	parent.add_child(root)
	_ground(b, root, cfg)
	await b.respira()
	var finished := bool(cfg.get("acabat", false))
	await _city(b, root, cfg, MESH.new(root, "Fons", MATERIALS.pieces()) if finished else null)
	await b.respira()
	if finished and cfg.has("fields_from"):
		var from := float(cfg["fields_from"])
		b.add_mesh_box(Vector3(FIELD_HALF_X * 2.4, 0.2, FIELD_DEPTH * 1.6), Vector3(0.0, GROUND_Y + 0.12, from + FIELD_DEPTH * 0.8),
			_far_paint("MAT_CaosBancal", HORTA.EARTH), Vector3.ZERO, root)
		var rng := RandomNumberGenerator.new()
		rng.seed = int(cfg.get("seed", 1)) + 7
		var grove = MESH.new(root, "Horta", MATERIALS.pieces())
		await HORTA.grove(grove, rng, from + 6.0, FIELD_HALF_X, FIELD_DEPTH, FIELD_STEP * 0.72, b.respira)
		await b.respira()
		grove.commit()
		await b.respira()
		HORTA.sierra(root, _haze_material(), SIERRA_RADIUS, SIERRA_DEPTH, SIERRA_HEIGHT, SIERRA_ARC)
	else:
		if cfg.has("fields_from"):
			_fields(b, root, cfg)
		_sierra(root)
	await b.respira()
	var marks: Dictionary = cfg.get("landmarks", {})
	if marks.has("cathedral"):
		var tower := LANDMARKS.cathedral_tower(b, root, marks["cathedral"])
		if finished:
			for mi: MeshInstance3D in tower.find_children("*", "MeshInstance3D", true, false):
				mi.material_override = _stone()
	await b.respira()
	if marks.has("concrete"):
		var block := LANDMARKS.concrete_tower(b, root, marks["concrete"])
		if finished:
			for mi: MeshInstance3D in block.find_children("*", "MeshInstance3D", true, false):
				mi.material_override = _far_paint("MAT_CaosFormigoLlunya", FAR_CONCRETE)
	await b.respira()
	LANDMARKS.monteagudo(b, root, MONTEAGUDO_POS)
	KIT.merge(root, false)
	return root


static func _ground(b, root: Node3D, cfg: Dictionary) -> void:
	var half := GROUND_SIZE * 0.5
	var strips := [[-half, half]]
	if cfg.has("river"):
		strips = [[-half, float(cfg["river"][0])], [float(cfg["river"][1]), half]]
	for strip: Array in strips:
		var depth := float(strip[1]) - float(strip[0])
		b.add_mesh_box(Vector3(GROUND_SIZE, 0.3, depth),
			Vector3(0.0, GROUND_Y, float(strip[0]) + depth * 0.5), KIT.grey(0.36), Vector3.ZERO, root)


static func _city(b, root: Node3D, cfg: Dictionary, skin = null) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(cfg.get("seed", 1))
	var hole: Array = cfg["hole"]
	var steps := int(ceil(RADIUS / CELL))
	for ix in range(-steps, steps + 1):
		await b.respira()
		for iz in range(-steps, steps + 1):
			var pos := Vector3((ix + 0.5) * CELL, 0.0, (iz + 0.5) * CELL)
			# Els valors es treuen sempre: canviar el forat no canvia la resta.
			var size := Vector3(rng.randf_range(13.0, 22.0), 0.0, rng.randf_range(12.0, 20.0))
			var level := rng.randf()
			var tone := rng.randi_range(0, 2)
			if rng.randf() < SKIP_CHANCE or not _is_free(pos, size, hole, cfg):
				continue
			var span := NEAR_HEIGHT if pos.length() < NEAR_RADIUS else FAR_HEIGHT
			size.y = lerpf(span.x, span.y, level * level)
			if _hides_landmark(pos, cfg):
				size.y = minf(size.y, LOW_HEIGHT)
			if skin != null:
				_finished_block(skin, AABB(pos - Vector3(size.x * 0.5, 0.4, size.z * 0.5), size), ix * 7 + iz * 3)
				continue
			b.add_mesh_box(size, pos + Vector3(0.0, size.y * 0.5 - 0.4, 0.0),
				KIT.grey([0.42, 0.52, 0.6][tone]), Vector3.ZERO, root)
			b.add_mesh_box(Vector3(3.5, 2.6, 3.5), pos + Vector3(size.x * 0.2, size.y + 0.8, 0.0),
				KIT.grey([0.42, 0.52, 0.6][tone]), Vector3.ZERO, root)
	if skin != null:
		await b.respira()
		skin.commit()


## Edifici de fons amb finestres: quatre cares, coberta i casetó.
static func _finished_block(skin, box: AABB, index: int) -> void:
	var look: Array = FAR_LOOKS[posmod(index, FAR_LOOKS.size())]
	var hut := AABB(Vector3(box.get_center().x, box.end.y - 0.1, box.get_center().z), Vector3(3.5, 2.6, 3.5))
	for part: Array in [[box, look[0]], [hut, &"terrat"]]:
		var body: AABB = part[0]
		for side: String in ["n", "s", "e", "w"]:
			FACE.new(body, side).skin(skin, part[1], body.position.y, body.end.y, body.position.y, look[1], fposmod(index * 0.137, 0.97))
		var y := body.end.y
		skin.quad(&"pell", Vector3(body.position.x, y, body.end.z), Vector3(body.end.x, y, body.end.z),
			Vector3(body.end.x, y, body.position.z), Vector3(body.position.x, y, body.position.z), FAR_ROOF,
			Vector2.ZERO, Vector2.ONE, Vector2(float(MATERIALS.style_index(&"coberta")), 4.0))


static func _stone() -> StandardMaterial3D:
	return _far_paint("MAT_CaosPedraLlunyana", LANDMARK_STONE)


static func _far_paint(mat_name: String, color: Color) -> StandardMaterial3D:
	if not _paints.has(mat_name):
		var mat := MATERIALS.PBR.make(&"paint_white")
		mat.albedo_color = color
		mat.resource_name = mat_name
		_paints[mat_name] = mat
	return _paints[mat_name]


static func _is_free(pos: Vector3, size: Vector3, hole: Array, cfg: Dictionary) -> bool:
	if pos.length() > RADIUS:
		return false
	var hx := size.x * 0.5 + 2.0
	var hz := size.z * 0.5 + 2.0
	if pos.x + hx > float(hole[0]) and pos.x - hx < float(hole[2]) \
			and pos.z + hz > float(hole[1]) and pos.z - hz < float(hole[3]):
		return false
	if cfg.has("river") and pos.z + hz > float(cfg["river"][0]) and pos.z - hz < float(cfg["river"][1]):
		return false
	if cfg.has("fields_from") and pos.z + hz > float(cfg["fields_from"]):
		return false
	for mark: Vector3 in (cfg.get("landmarks", {}) as Dictionary).values():
		if absf(pos.x - mark.x) < hx + 9.0 and absf(pos.z - mark.z) < hz + 9.0:
			return false
	return true


static func _hides_landmark(pos: Vector3, cfg: Dictionary) -> bool:
	for mark: Vector3 in (cfg.get("landmarks", {}) as Dictionary).values():
		var along := pos.dot(mark.normalized())
		if along > 0.0 and along < mark.length() \
				and (pos - mark.normalized() * along).length() < SIGHT_HALF_WIDTH:
			return true
	return false


## Horta morta: fileres de tarongers secs.
static func _fields(b, root: Node3D, cfg: Dictionary) -> void:
	var z0 := float(cfg["fields_from"]) + 6.0
	var rng := RandomNumberGenerator.new()
	rng.seed = int(cfg.get("seed", 1)) + 7
	var x := -FIELD_HALF_X
	while x <= FIELD_HALF_X:
		var z := z0
		while z < z0 + FIELD_DEPTH:
			if rng.randf() > 0.3:
				var h := rng.randf_range(1.2, 2.4)
				b.add_mesh_box(Vector3(h * 0.9, h, h * 0.8), Vector3(x, h * 0.5 - 0.2, z),
					KIT.grey(0.3), Vector3(0.0, rng.randf() * PI, 0.0), root)
			z += FIELD_STEP
		x += FIELD_STEP


## Serra al sud: una faixa de triangles amb la carena irregular.
static func _sierra(root: Node3D) -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 1905
	noise.frequency = 1.0
	noise.fractal_octaves = 4
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var rows: Array = []
	for i in SIERRA_STEPS + 1:
		var a := lerpf(-SIERRA_ARC, SIERRA_ARC, float(i) / SIERRA_STEPS)
		var fade := smoothstep(0.0, 0.18, 1.0 - absf(a) / SIERRA_ARC)
		var crest := lerpf(SIERRA_HEIGHT.x, SIERRA_HEIGHT.y,
			clampf(noise.get_noise_1d(a * 2.6) * 0.9 + 0.5, 0.0, 1.0)) * fade
		crest += noise.get_noise_1d(a * 17.0 + 40.0) * 8.0 * fade
		var dir := Vector3(sin(a), 0.0, cos(a))
		var wobble := noise.get_noise_1d(a * 23.0 + 90.0) * 16.0
		rows.append([dir * SIERRA_RADIUS + Vector3(0.0, -2.0, 0.0),
			dir * (SIERRA_RADIUS + SIERRA_DEPTH * 0.5 + wobble) + Vector3(0.0, crest * 0.5, 0.0),
			dir * (SIERRA_RADIUS + SIERRA_DEPTH) + Vector3(0.0, crest, 0.0)])
	for i in SIERRA_STEPS:
		for k in 2:
			var a0: Vector3 = rows[i][k]
			var a1: Vector3 = rows[i][k + 1]
			var b0: Vector3 = rows[i + 1][k]
			var b1: Vector3 = rows[i + 1][k + 1]
			# Cara cap al nord, on hi ha la ciutat.
			for p: Vector3 in [a0, b0, a1, b0, b1, a1]:
				st.add_vertex(p)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = "Sierra"
	mi.mesh = st.commit()
	mi.material_override = _haze_material()
	root.add_child(mi)


static func _haze_material() -> Material:
	return HORTA.sierra_material(SIERRA_COLOR, SIERRA_HEIGHT.y)

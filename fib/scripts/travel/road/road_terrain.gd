class_name RoadTerrain
extends RefCounted
## Relleu i traçat de les **escenes de carretera**: asfalt vell amb una mica de corba, vorals de terra,
## cunetes i turons que tanquen la vista. Passats els dos caps la carretera continua i es perd rere un turó.
##
## Les taules parlen en **coordenades de carretera**: `x` metres a la dreta de l'eix mirant al nord i `z` al
## llarg (sud +, nord -). `at()` i `yaw_at()` les passen a coordenades del món, i `height()` en diu la cota.

const HALF_WIDTH := 3.7
const ASPHALT_Y := 0.05
const PAINT_Y := 0.056
## Corba suau dins del tros que es juga i revolt fort després.
const SWAY := 5.0
const SWAY_FREQ := 0.035
const BEND_Z := 74.0
const BEND := 0.011

# --- Relleu, segons la distància a l'eix -------------------------------------
const SHOULDER := 5.6
const DITCH := 7.4
const DITCH_DEPTH := 0.28
const ROLL := 0.45
const HILL_IN := 17.0
const HILL_OUT := 46.0
const HILL := 7.0

# --- Malla --------------------------------------------------------------------
const CELL := 1.5
const AREA := Rect2(-90.0, -141.0, 180.0, 282.0)
const ROAD_END := 138.0
const ROAD_STEP := 1.5
const EDGE_LINE := 3.35
const LINE_WIDTH := 0.11
const DASH := 3.0
const DASH_GAP := 6.0
## Part de la pintura que ha sobreviscut un segle i mig.
const PAINT_LEFT := 0.62

const DUST := {"folder": "ground080", "tint": Color(0.52, 0.50, 0.44), "scale": 0.42, "roughness": 0.96, "normal": 0.6}
const SCRUB := {"folder": "ground054", "tint": Color(0.30, 0.292, 0.198), "gain": 1.5, "scale": 0.4, "roughness": 0.97, "normal": 0.9}
const GRAVEL := "gravel043"
const GRAVEL_TINT := Vector3(0.50, 0.46, 0.39)
## Clapes de terra nua entre el matoll.
const BARE := 0.55

## Cota d'una esplanada i metres en què torna al relleu natural.
const YARD_Y := 0.0
const YARD_FADE := 8.0

static var _noise: FastNoiseLite
## Traçat de l'escena que es veu (`shape_for()`): amplada de la corba i esplanada plana al costat.
static var _sway := SWAY
static var _yard := Rect2()


## Traçat d'una escena: `straight` fa la carretera recta (amb un edifici al costat, les coordenades de
## carretera són les del món) i `yard` és l'esplanada `[x0, x1, z0, z1]`.
static func shape_for(straight: bool, yard: Array) -> void:
	_sway = 0.0 if straight else SWAY
	_yard = Rect2(yard[0], yard[2], yard[1] - yard[0], yard[3] - yard[2]) if yard.size() == 4 else Rect2()


## Eix de la carretera a cada `z`.
static func center(z: float) -> float:
	var over := maxf(absf(z) - BEND_Z, 0.0)
	return _sway * sin(z * SWAY_FREQ) + BEND * over * over


static func slope(z: float) -> float:
	return (center(z + 0.05) - center(z - 0.05)) / 0.1


## De coordenades de carretera a coordenades del món, amb la cota del terra. `y` és a partir del terra.
static func at(x: float, z: float, y := 0.0) -> Vector3:
	var across := Vector2(1.0, -slope(z)).normalized() * x
	var p := Vector2(center(z) + across.x, z + across.y)
	return Vector3(p.x, ground(p.x, p.y) + y, p.y)


## Gir de la carretera en un punt, en graus: 0 si va recta cap al nord.
static func yaw_at(z: float) -> float:
	return rad_to_deg(atan(slope(z)))


## Distància a l'eix.
static func distance(x: float, z: float) -> float:
	var s := slope(z)
	return absf(x - center(z)) / sqrt(1.0 + s * s)


## Cota del terra que es trepitja: l'asfalt o la terra.
static func ground(x: float, z: float) -> float:
	return ASPHALT_Y if distance(x, z) <= HALF_WIDTH else height(x, z)


## Cota de la terra (sota l'asfalt, una mica enfonsada).
static func height(x: float, z: float) -> float:
	var d := distance(x, z)
	if d < HALF_WIDTH - 0.6:
		return -0.12
	var out := lerpf(-0.12, 0.03, smoothstep(HALF_WIDTH - 0.6, HALF_WIDTH + 0.3, d))
	out -= DITCH_DEPTH * smoothstep(SHOULDER, DITCH, d) * (1.0 - smoothstep(DITCH, DITCH + 2.6, d))
	var wild := smoothstep(DITCH, DITCH + 6.0, d)
	if _noise == null:
		_noise = FastNoiseLite.new()
		_noise.seed = 1951
		_noise.frequency = 0.035
		_noise.fractal_octaves = 3
	if wild > 0.0:
		out += wild * ROLL * (_noise.get_noise_2d(x, z) + 0.35)
		var hill := smoothstep(HILL_IN, HILL_OUT, d)
		out += hill * HILL * (1.0 + 0.45 * _noise.get_noise_2d(x * 0.4 + 90.0, z * 0.4))
	return lerpf(out, YARD_Y, _yard_part(x, z))


## 1 dins de l'esplanada i 0 lluny. Només n'hi ha a les escenes de carretera recta.
static func _yard_part(x: float, z: float) -> float:
	if not _yard.has_area():
		return 0.0
	var out := Vector2(maxf(_yard.position.x - x, x - _yard.end.x), maxf(_yard.position.y - z, z - _yard.end.y))
	return 1.0 - smoothstep(0.0, YARD_FADE, out.max(Vector2.ZERO).length())


## Vermell: pols del voral (1) o mata baixa (0). Verd: roderes dels vorals.
static func _color(x: float, z: float) -> Color:
	var d := distance(x, z)
	var dust := 1.0 - smoothstep(SHOULDER - 0.4, DITCH + 1.4, d)
	dust = maxf(dust, BARE * smoothstep(-0.05, 0.3, _noise.get_noise_2d(x * 2.1 - 40.0, z * 2.1)))
	return Color(dust, 0.75 * exp(-pow((d - 4.7) / 0.4, 2.0)), 0.0)


static func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "Terreny"
	parent.add_child(root)
	var body := StaticBody3D.new()
	body.name = "ColisioTerreny"
	root.add_child(body)
	GroundMesh.patch(root, body, "Terra", AREA, CELL, GroundMaterial.make(DUST, SCRUB,
		{"yard_detail": 1.0, "tint_c": GRAVEL_TINT, "track_amount": 0.45, "sand_grey": 0.45,
		"macro_variation": 0.26, "edge_noise": 0.85, "puddle_amount": 0.35,
		"albedo_c": PbrShaderMaterial.load_tex(GRAVEL, "color"),
		"normal_c": PbrShaderMaterial.load_tex(GRAVEL, "normal")}), height, _color)
	var asphalt := _strip(root, "Asfalt", -HALF_WIDTH, HALF_WIDTH, -ROAD_END, ROAD_END, ASPHALT_Y, 8,
		RasoRoadBuilder.asphalt_material())
	var shape := CollisionShape3D.new()
	shape.shape = asphalt.mesh.create_trimesh_shape()
	body.add_child(shape)
	_paint(root)


## Ratlles gastades: la del mig, a trossos, i les dues de les vores.
static func _paint(root: Node3D) -> void:
	var mat := CityMaterialLibrary.get_material("MAT_KcConcretePale")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1951
	var z := -ROAD_END + 1.0
	while z < ROAD_END - DASH:
		for x: float in [0.0, -EDGE_LINE, EDGE_LINE]:
			if rng.randf() < PAINT_LEFT:
				var from := z + rng.randf_range(0.0, 0.8)
				_strip(root, "Ratlla", x - LINE_WIDTH * 0.5, x + LINE_WIDTH * 0.5, from,
					from + rng.randf_range(DASH * 0.4, DASH), PAINT_Y, 1, mat)
		z += DASH + DASH_GAP * (0.5 if absf(z) > BEND_Z else 1.0)


## Cinta que segueix l'eix, de `x0` a `x1` i de `z0` a `z1`.
static func _strip(root: Node3D, node_name: String, x0: float, x1: float, z0: float, z1: float, y: float,
		cols: int, mat: Material) -> MeshInstance3D:
	var rows := maxi(1, ceili((z1 - z0) / ROAD_STEP))
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var index := PackedInt32Array()
	for r in rows + 1:
		var z := lerpf(z0, z1, float(r) / rows)
		var across := Vector2(1.0, -slope(z)).normalized()
		for c in cols + 1:
			var x := lerpf(x0, x1, float(c) / cols)
			verts.append(Vector3(center(z) + across.x * x, y, z + across.y * x))
			normals.append(Vector3.UP)
			uvs.append(Vector2(x, z) * 0.25)
	for r in rows:
		for c in cols:
			var a := r * (cols + 1) + c
			var b := a + cols + 1
			index.append_array([a, a + 1, b + 1, a, b + 1, b])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = index
	return GroundMesh.add_mesh(root, node_name, arrays, mat)

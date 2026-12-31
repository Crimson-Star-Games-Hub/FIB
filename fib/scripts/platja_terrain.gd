class_name PlatjaTerrain
extends RefCounted
## Relleu de la **Platja del Naufragi**: una sola malla contínua per al camí
## del congost, la sorra amb dunes i la vora que s'enfonsa sota l'aigua.
##
## `height()` és l'única font de veritat de les cotes: la fan servir la malla,
## la col·lisió, els props i els arbres. Els colors de vèrtex diuen a
## `ground_blend.gdshader` on hi ha sorra (R alt) o grava del camí (R baix) i
## on el terra és trepitjat (G); la sorra molla surt sola de l'alçada.

# --- Camí d'aproximació (sud -> nord) ---------------------------------------
const PATH_HALF_WIDTH := 3.5
const PATH_POINTS := [
	Vector3(0.0, 3.6, 78.0),
	Vector3(1.04, 3.3, 72.4),
	Vector3(3.59, 3.0, 66.8),
	Vector3(6.77, 2.7, 61.2),
	Vector3(9.25, 2.4, 55.6),
	Vector3(10.0, 2.1, 50.0),
	Vector3(8.65, 1.8, 44.4),
	Vector3(5.63, 1.5, 38.8),
	Vector3(2.01, 1.2, 33.2),
	Vector3(-0.89, 0.9, 27.6),
	Vector3(-2.0, 0.6, 22.0),
	Vector3(-2.0, 0.4, 16.0),
	Vector3(-2.0, 0.1, 10.0),
]
## Tram passada la sortida (nord -> sud): el congost gira cap a ponent i les
## parets en tapen el final.
const PATH_BEYOND := [
	Vector3(0.0, 3.6, 78.0),
	Vector3(-1.4, 3.8, 83.8),
	Vector3(-5.2, 4.0, 89.4),
	Vector3(-11.6, 4.2, 93.6),
	Vector3(-20.0, 4.4, 96.2),
	Vector3(-30.0, 4.5, 97.2),
	Vector3(-42.0, 4.6, 96.6),
]
## Fins on el terreny manté la cota del camí i on torna a ser pla (ja sota la roca).
const PATH_BANK_IN := 4.6
const PATH_BANK_OUT := 9.0
const PATH_FADE_Z := 3.0

# --- Vora del mar -----------------------------------------------------------
## Perfil de la platja: z (amb ondulació) -> cota.
const SHORE_PROFILE := [
	Vector2(-40.0, -1.55), Vector2(-32.0, -1.30), Vector2(-25.0, -0.92),
	Vector2(-18.3, -0.32), Vector2(-14.5, -0.10), Vector2(-10.5, 0.0),
]
const SEABED_Y := -1.35

# --- Dunes: x, z, radi x, radi z, alçada ------------------------------------
const DUNES := [
	[-34.5, 7.4, 4.2, 1.9, 0.55], [31.8, 8.8, 5.0, 2.5, 0.85], [-8.6, 9.3, 2.6, 1.4, 0.42],
	[16.0, 12.4, 4.0, 1.6, 0.55], [-39.5, -2.5, 4.4, 5.5, 0.75], [39.5, -3.0, 4.6, 6.5, 0.85],
	[-19.5, 7.8, 3.0, 1.5, 0.38], [6.0, 12.8, 3.0, 1.4, 0.45], [33.0, 3.4, 2.8, 2.2, 0.40],
	[-13.2, 5.6, 1.7, 1.2, 0.20],
]

# --- Buc encallat (coordenades de `platja_naufragi_world.gd`) ----------------
const WRECK_ORIGIN := Vector3(16.0, 0.0, -14.0)
const WRECK_YAW := 0.15
const CAMPFIRE := Vector2(4.8, 4.0)

# --- Malla ------------------------------------------------------------------
const CELL := 0.6
const COVE := Rect2(-50.4, -40.0, 100.8, 54.0)
const GORGE := Rect2(-14.4, 14.0, 37.2, 70.2)
const BEYOND := Rect2(-49.2, 84.2, 72.0, 33.0)
const FAR_HALF_X := 58.0
const FAR_Z1 := 84.2

const SAND := {"folder": "coast_sand_02", "tint": Color(0.95, 0.92, 0.92), "gain": 1.4, "scale": 0.42, "roughness": 0.96, "normal": 1.0}
const GRAVEL := {"folder": "gravel043", "tint": Color(0.86, 0.79, 0.69), "scale": 0.52, "roughness": 0.95, "normal": 1.0}
const OPTIONS := {
	"sand_grey": 0.55, "track_amount": 0.42, "shore_amount": 1.0, "shore_level": -0.05, "shore_blend": 0.15,
	"macro_variation": 0.13, "edge_noise": 0.75, "puddle_amount": 0.25,
}

static var _noise: FastNoiseLite
static var _beyond: Array[Vector3] = []


static func _wobble(x: float, z: float) -> float:
	if _noise == null:
		_noise = FastNoiseLite.new()
		_noise.seed = 4107
		_noise.frequency = 0.11
		_noise.fractal_octaves = 3
	return _noise.get_noise_2d(x, z)


## Centre del camí (x, cota) i pendent lateral a la fila `z`.
static func path_at(z: float) -> Vector3:
	var n := PATH_POINTS.size()
	if z >= PATH_POINTS[0].z:
		return Vector3(PATH_POINTS[0].x, PATH_POINTS[0].y, 0.0)
	if z <= PATH_POINTS[n - 1].z:
		return Vector3(PATH_POINTS[n - 1].x, PATH_POINTS[n - 1].y, 0.0)
	var i := 0
	while PATH_POINTS[i + 1].z > z:
		i += 1
	var a: Vector3 = PATH_POINTS[i]
	var b: Vector3 = PATH_POINTS[i + 1]
	var t := (a.z - z) / (a.z - b.z)
	var p := a.cubic_interpolate(b, PATH_POINTS[maxi(i - 1, 0)], PATH_POINTS[mini(i + 2, n - 1)], t)
	return Vector3(p.x, p.y, (b.x - a.x) / (b.z - a.z))


## Distància horitzontal aproximada a l'eix del camí.
static func path_distance(x: float, z: float) -> float:
	return path_near(x, z).x


## Distància a l'eix del camí i cota del punt més proper. Passada la sortida el
## camí gira prou perquè ja no es pugui descriure fila a fila com fa `path_at`.
static func path_near(x: float, z: float) -> Vector2:
	if z <= PATH_BEYOND[0].z:
		var p := path_at(z)
		return Vector2(absf(x - p.x) / sqrt(1.0 + p.z * p.z), p.y)
	if _beyond.is_empty():
		var last := PATH_BEYOND.size() - 1
		for i in range(last):
			for k in range(4):
				_beyond.append(PATH_BEYOND[i].cubic_interpolate(PATH_BEYOND[i + 1],
					PATH_BEYOND[maxi(i - 1, 0)], PATH_BEYOND[mini(i + 2, last)], k / 4.0))
		_beyond.append(PATH_BEYOND[last])
	var at := Vector2(x, z)
	var best := Vector2(INF, PATH_BEYOND[0].y)
	for i in range(_beyond.size() - 1):
		var a := _beyond[i]
		var b := _beyond[i + 1]
		var ab := Vector2(b.x - a.x, b.z - a.z)
		var t := clampf((at - Vector2(a.x, a.z)).dot(ab) / ab.length_squared(), 0.0, 1.0)
		var d := at.distance_to(Vector2(a.x, a.z) + ab * t)
		if d < best.x:
			best = Vector2(d, lerpf(a.y, b.y, t))
	return best


static func _shore(x: float, z: float) -> float:
	var s := z + 1.3 * sin(x * 0.085 + 0.6) + 0.55 * sin(x * 0.21 + 2.0)
	var last := SHORE_PROFILE.size() - 1
	if s >= SHORE_PROFILE[last].x:
		return SHORE_PROFILE[last].y
	if s <= SHORE_PROFILE[0].x:
		return SHORE_PROFILE[0].y
	for i in range(last):
		var a: Vector2 = SHORE_PROFILE[i]
		var b: Vector2 = SHORE_PROFILE[i + 1]
		if s < b.x:
			var before: Vector2 = SHORE_PROFILE[maxi(i - 1, 0)]
			var after: Vector2 = SHORE_PROFILE[mini(i + 2, last)]
			return cubic_interpolate(a.y, b.y, before.y, after.y, (s - a.x) / (b.x - a.x))
	return 0.0


## Distància cap enfora del casc (negativa a dins) i posició al llarg del buc.
static func wreck_offset(x: float, z: float) -> Vector2:
	var d := Vector2(x - WRECK_ORIGIN.x, z - WRECK_ORIGIN.z)
	var along := d.x * sin(WRECK_YAW) + d.y * cos(WRECK_YAW)
	var side := d.x * cos(WRECK_YAW) - d.y * sin(WRECK_YAW)
	var bow := clampf((along - 9.0) / 12.5, 0.0, 1.0)
	var half := 5.0 * (1.0 - bow * bow)
	var out := absf(side) - half
	if along > 21.5:
		out = Vector2(side, along - 21.5).length()
	elif along < -23.0:
		out = maxf(out, -23.0 - along)
	return Vector2(out, along)


static func height(x: float, z: float) -> float:
	var y := _shore(x, z)
	var n := _wobble(x, z)
	var dry := clampf((z + 15.0) / 6.0, 0.0, 1.0)
	if z < 15.0:
		for dune: Array in DUNES:
			var u: float = (x - dune[0]) / dune[2]
			var v: float = (z - dune[1]) / dune[3]
			var r := u * u + v * v
			if r < 5.0:
				y += float(dune[4]) * exp(-r) * (1.0 + 0.5 * n)
		var rim := smoothstep(33.0, 46.0, absf(x))
		y += (rim * (0.55 + 0.5 * n) + 0.09 * n) * dry
		# Sorra que el buc va empènyer: cavalló als costats i un munt a proa.
		var w := wreck_offset(x, z)
		if w.x < 7.0 and w.y > -26.0:
			var bow := smoothstep(6.0, 21.0, w.y)
			var bank := exp(-pow((w.x - 0.7) / lerpf(1.1, 2.1, bow), 2.0))
			y += bank * lerpf(0.26, 0.95, bow) * (1.0 + 0.7 * n) * (0.35 + 0.65 * dry)
			y -= 0.13 * exp(-pow((w.x - 3.4) / 0.9, 2.0)) * dry * (1.0 - bow)
	# Camí: la seva cota mana prop de l'eix i s'esvaeix en arribar a la cala.
	var near := path_near(x, z)
	var d := near.x
	var into := smoothstep(PATH_FADE_Z, 14.0, z)
	if into > 0.0 and d < PATH_BANK_OUT:
		var hold := (1.0 - smoothstep(PATH_BANK_IN, PATH_BANK_OUT, d)) * into
		var ruts := -0.035 * exp(-pow((d - 0.85) / 0.32, 2.0))
		var bank := 0.16 * smoothstep(2.9, 4.4, d) * (1.0 + n)
		y = lerpf(y, near.y + ruts + bank + 0.05 * n, hold)
	return y


## Cota on reposa una peça de radi `radius`: la més baixa de la petjada, perquè
## no quedi cap cantonada enlaire.
static func rest(x: float, z: float, radius := 0.0) -> float:
	var low := height(x, z)
	if radius > 0.0:
		for i in range(8):
			var a := TAU * float(i) / 8.0
			low = minf(low, height(x + cos(a) * radius, z + sin(a) * radius))
	return low


static func _color(x: float, z: float) -> Color:
	var d := path_distance(x, z)
	var gravel := (1.0 - smoothstep(1.9, 3.6, d + 0.5 * _wobble(x * 2.0, z * 2.0))) \
		* smoothstep(7.0, 15.0, z)
	var track := 0.75 * exp(-pow((d - 0.85) / 0.42, 2.0)) * smoothstep(0.0, 9.0, z)
	track = maxf(track, 1.0 - smoothstep(1.2, 4.2, Vector2(x, z).distance_to(CAMPFIRE)))
	return Color(1.0 - gravel, clampf(track, 0.0, 1.0), 0.0)


func build(parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "Terra"
	parent.add_child(root)
	var body := StaticBody3D.new()
	body.name = "ColisioTerra"
	root.add_child(body)
	var mat := GroundMaterial.make(SAND, GRAVEL, OPTIONS)
	GroundMesh.patch(root, body, "SorraDeLaCala", COVE, CELL, mat, height, _color)
	GroundMesh.patch(root, body, "CamiDelCongost", GORGE, CELL, mat, height, _color)
	GroundMesh.patch(root, body, "CamiMesEnlla", BEYOND, CELL, mat, height, _color)
	# Darrere dels penya-segats i mar endins: pla i de poques cares.
	_plane(root, body, "SorraDelFons", Rect2(-FAR_HALF_X, -8.0, FAR_HALF_X * 2.0, FAR_Z1 + 8.0), -0.22, mat)
	_plane(root, body, "FonsMari", Rect2(-300.0, -330.0, 600.0, 320.0), SEABED_Y, mat)
	return root


func _plane(root: Node3D, body: StaticBody3D, node_name: String, area: Rect2, y: float, mat: Material) -> void:
	var a := area.position
	var b := area.end
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(a.x, y, a.y), Vector3(b.x, y, a.y), Vector3(b.x, y, b.y), Vector3(a.x, y, b.y)])
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	arrays[Mesh.ARRAY_COLOR] = PackedColorArray([Color(1, 0, 0), Color(1, 0, 0), Color(1, 0, 0), Color(1, 0, 0)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	GroundMesh.add_mesh(root, node_name, arrays, mat)
	var box := BoxShape3D.new()
	box.size = Vector3(area.size.x, 0.4, area.size.y)
	var col := CollisionShape3D.new()
	col.shape = box
	col.position = Vector3(area.get_center().x, y - 0.2, area.get_center().y)
	body.add_child(col)

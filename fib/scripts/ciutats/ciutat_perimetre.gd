extends RefCounted
## El que tanca una ciutat de taula, sempre a la vista: fins aquí es pot anar i es veu per què.
## Cap límit no pot ser un mur invisible; `MaquetaCheck` avisa (VORA) de tot tram que quedi obert.
##
##   PERIMETRE := {"nord": "runa", "sud": "", "ponent": [["terra", -58, 10], ["roques", 10, 66, {"alt": 4.0}]], ...}
##
## Cada costat de LIMITS porta un estil, o una llista de trams [estil, d'on, fins on, opcions] sobre
## l'eix X (nord i sud) o Z (ponent i llevant). Davant de cada sortida hi queda el pas lliure.
##   runa      carena de blocs ensorrats, massa dreta per pujar-hi
##   terra     marge de terra amb mates i pedres
##   roques    escullera, a terra o sortint de l'aigua
##   estacada  pals clavats al fons, per a l'aigua
##   filat     tanca de pals i filferro: deixa veure el que hi ha enllà
##   mur       una peça repetida: {"peca": "CDE_Mur", "pas": 4.0, "gir": graus de més}
## Opcions comunes: "alt", "mig" (mitja amplada), "linia" (coordenada del tram), "cases": [peces] a darrere.

const SIDES: Array[String] = ["nord", "sud", "ponent", "llevant"]
## Distància del costat a la carena, cap enfora.
const OUT := 1.0
## Una sortida a menys d'això del costat és una porta del perímetre: la carena hi passa per sobre la línia.
const GATE_NEAR := 6.0
const GATE_GAP := 0.35
## Mitja amplada d'una `CDE_PortaControl`, amb la garita.
const GATE_HALF := 4.4
const CORNER := 2.5
const STEP := 0.9
const ACROSS: Array[float] = [-1.0, -0.86, -0.70, -0.52, -0.30, 0.0, 0.30, 0.52, 0.70, 0.86, 1.0]
const FOOT_SINK := 0.35
## estil -> [material, alçada, mitja amplada, rugositat de la carena]
const RIDGES := {
	"runa": ["MAT_KcRubblework", 3.5, 3.3, 0.55],
	"terra": ["MAT_KcEarth", 3.0, 3.2, 0.30],
	"roques": ["MAT_KcLimestoneDark", 3.2, 3.2, 0.70],
}
## estil -> [[peça, quantes per cada 10 m, escala mínima, màxima, on (0 peu, 1 carena)]]
const DRESS := {
	"runa": [["RV_RubbleLarge", 4.5, 1.1, 1.9, 0.35], ["RV_RubbleMedium", 6.0, 1.2, 2.1, 0.45], ["RV_BrickHeap", 2.6, 1.0, 1.8, 0.1],
		["RV_SlabFallen", 2.2, 1.0, 1.6, 0.5], ["RV_BeamsCrossed", 0.8, 0.9, 1.3, 0.8], ["RV_WallBrokenStraight", 0.9, 0.9, 1.3, 0.95],
		["RV_WallBrokenCorner", 0.6, 0.9, 1.3, 0.95], ["RV_SteelBeamBent", 0.8, 1.0, 1.5, 0.7], ["RV_CorniceFallen", 1.5, 1.0, 1.6, 0.4],
		["RV_ThistlesDry", 1.6, 0.7, 1.2, 0.4]],
	"terra": [["RV_ThistlesDry", 6.0, 0.7, 1.4, 0.5], ["RV_Esparto", 7.0, 0.7, 1.5, 0.6], ["RV_RocksSmall", 3.0, 0.8, 1.8, 0.3],
		["RV_RockBig", 1.6, 0.6, 1.3, 0.35], ["RV_PricklyPearBig", 0.8, 0.8, 1.3, 0.9], ["RV_CrackWeeds", 9.0, 1.0, 2.2, 0.4]],
	"roques": [["RV_RockBig", 6.5, 0.9, 1.9, 0.35], ["RV_RockBig", 4.0, 0.8, 1.5, 0.85], ["RV_RockSlabs", 2.5, 0.9, 1.6, 0.5],
		["RV_RocksSmall", 2.5, 1.2, 2.2, 0.2]],
}
## Part del que vesteix la carena que va a la cara que es veu des de dins.
const INNER_SHARE := 0.78
## Metres dels extrems de cada tram sense vestit: allà la carena cau a terra i una pila
## hi quedaria sencera davant del buit (una porta del perímetre, una cantonada).
const DRESS_END := 3.0
const PILE_STEP := 0.42
const PILE_TOP := 1.7
const PILE_RADIUS := 0.13
const FENCE_STEP := 3.0
const FENCE_TOP := 2.15
const FENCE_WIRES := 7
const FAR_HOUSE := 3.6

## Darrere del perímetre hi queda una caixa invisible per si de cas. Va prou enfora perquè no s'hi arribi.
const NET := 4.0

var world: Node3D
var _solid: bool
var _noise := FastNoiseLite.new()
var _rng := RandomNumberGenerator.new()
var _dress := {}


## Quant s'allunya de LIMITS la caixa invisible: gens si la taula no té perímetre (un interior).
static func net(owner: Node3D) -> float:
	return 0.0 if (owner.call("taula", "PERIMETRE", {}) as Dictionary).is_empty() else NET


## Munta el perímetre de la taula de `world` (un `maqueta_world.gd`). Sense `solid`, només es veu.
static func build(owner: Node3D, solid := true) -> void:
	var sides: Dictionary = owner.call("taula", "PERIMETRE", {})
	var lim: Array = owner.call("taula", "LIMITS", [])
	if sides.is_empty() or lim.is_empty():
		return
	var work := new()
	work.world = owner
	work._solid = solid
	work._noise.seed = 5
	work._noise.frequency = 0.42
	work._rng.seed = hash(owner.name + str(lim))
	for side: String in SIDES:
		for run in work._runs(side, sides.get(side, ""), lim):
			work._run(run)
	work._scatter()


## Trams d'un costat, ja partits a les sortides: [{estil, a, b (Vector2), fora (Vector2), opcions}].
func _runs(side: String, value: Variant, lim: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var flat := side in ["nord", "sud"]
	var away: Vector2 = {"nord": Vector2(0, -1), "sud": Vector2(0, 1), "ponent": Vector2(-1, 0), "llevant": Vector2(1, 0)}[side]
	var edge: float = {"nord": lim[1], "sud": lim[2], "ponent": -lim[0], "llevant": lim[0]}[side]
	var ends := Vector2(-lim[0], lim[0]) if flat else Vector2(lim[1], lim[2])
	var line := edge + (away.x + away.y) * OUT
	var gaps: Array[Vector2] = []
	for row: Array in world.call("taula", "SORTIDES", []):
		var across := float(row[5]) if flat else float(row[3])
		if absf(across - edge) > GATE_NEAR or (row[6] < row[7]) == flat:
			continue
		line = across
		var centre := float(row[3]) if flat else float(row[5])
		var half := float(row[6] if flat else row[7]) * 0.5 + GATE_GAP
		half = maxf(half, GATE_HALF if world.call("taula", "PECES", []).any(func(p: Array) -> bool:
			return p[0] == "CDE_PortaControl" and Vector2(p[1] - row[3], p[3] - row[5]).length() < 1.0) else 0.0)
		gaps.append(Vector2(centre - half, centre + half))
	var rows: Array = value if value is Array else ([[value, ends.x - CORNER, ends.y + CORNER]] if String(value) != "" else [])
	for row: Array in rows:
		var options: Dictionary = row[3] if row.size() > 3 else {}
		var at: float = options.get("linia", line)
		var spans: Array[Vector2] = [Vector2(row[1], row[2])]
		for gap in gaps:
			var cut: Array[Vector2] = []
			for s in spans:
				if gap.y <= s.x or gap.x >= s.y:
					cut.append(s)
					continue
				cut.append_array([Vector2(s.x, gap.x), Vector2(gap.y, s.y)])
			spans = cut
		for s in spans:
			if s.y - s.x > 0.5:
				out.append({"estil": row[0], "opcions": options, "fora": away,
					"a": Vector2(s.x, at) if flat else Vector2(at, s.x), "b": Vector2(s.y, at) if flat else Vector2(at, s.y)})
	return out


func _run(run: Dictionary) -> void:
	match String(run["estil"]):
		"estacada":
			_piles(run)
		"filat":
			_fence(run)
		"mur":
			_wall(run)
		_:
			_ridge(run)
	_houses(run)


## Cota del terra (o del fons de l'aigua) en un punt de la taula, ja amb el relleu.
func _ground(p: Vector2) -> float:
	if world.has_method("cota_terra"):
		return world.call("cota_terra", p)
	var best := -INF
	var relleu: CiutatRelleu = world.get("relleu")
	var inside := p.clamp(Vector2(-INF, -INF), Vector2(INF, INF))
	for g: Array in world.call("taula", "TERRES", []):
		if p.x >= g[0] and p.x <= g[1] and p.y >= g[2] and p.y <= g[3]:
			var top := float(g[4])
			if relleu != null and relleu.has_bed and top < _water(p):
				top = relleu.fons(inside.x, inside.y)
			elif relleu != null:
				top += relleu.alcada(p.x, p.y)
			best = maxf(best, top)
	if best == -INF:
		best = float((world.call("taula", "FONS", {}) as Dictionary).get("y", 0.0)) - 0.35
	return best


func _water(p: Vector2) -> float:
	for w: Array in world.call("taula", "AIGUA", []):
		if w[5] == "mar" and p.x >= w[0] and p.x <= w[1] and p.y >= w[2] and p.y <= w[3]:
			return w[4]
	return -INF


# --- Carenes -----------------------------------------------------------------------------

func _ridge(run: Dictionary) -> void:
	var spec: Array = RIDGES[run["estil"]]
	var options: Dictionary = run["opcions"]
	var tall: float = options.get("alt", spec[1])
	var half: float = options.get("mig", spec[2])
	var a: Vector2 = run["a"]
	var b: Vector2 = run["b"]
	var dir := (b - a).normalized()
	var side := Vector2(-dir.y, dir.x)
	var count := maxi(3, int(ceilf(a.distance_to(b) / STEP)) + 1)
	var seen := PackedVector3Array()
	var solid := PackedVector3Array()
	var tops: Array = []
	for i in count:
		var s := a.distance_to(b) * i / (count - 1)
		var from_end := minf(s, a.distance_to(b) - s)
		var c := a + dir * s
		# La carena puja i baixa, i als extrems cau dreta contra el que hi ha al costat.
		var rise := tall * (1.0 + 0.16 * _noise.get_noise_2d(c.x * 0.35, c.y * 0.35)) * smoothstep(-0.9, 0.6, from_end)
		var wide := half * (1.0 + 0.14 * _noise.get_noise_2d(c.y * 0.6 + 40.0, c.x * 0.6))
		var base := _ground(c)
		var wet := _water(c)
		if wet > base:
			rise += wet - base
			wide += (wet - base) * 0.35
		tops.append([c, base, rise, wide])
		for t in ACROSS:
			var p := c + side * t * wide
			var h := rise * (1.0 - smoothstep(0.34, 1.0, absf(t)))
			var y := (_ground(p) if absf(t) > 0.8 else base) + h - (FOOT_SINK if absf(t) > 0.95 else 0.0)
			solid.append(Vector3(p.x, y, p.y))
			var rough: float = spec[3] * (0.25 + 0.75 * minf(h / rise * 2.0, 1.0))
			var n := Vector3(_noise.get_noise_3d(p.x * 2.0, y * 2.0, p.y * 2.0), _noise.get_noise_3d(p.y * 2.0, p.x * 2.0, y * 2.0 + 9.0),
				_noise.get_noise_3d(y * 2.0 + 30.0, p.y * 2.0, p.x * 2.0))
			seen.append(Vector3(p.x, y, p.y) + n * rough * 1.6)
	# Els dos extrems, tapats: la carena no pot ser buida per dins.
	for i: int in [0, count - 1]:
		for j in ACROSS.size():
			var k := i * ACROSS.size() + j
			solid.append(Vector3(solid[k].x, float(tops[i][1]) - FOOT_SINK, solid[k].z))
			seen.append(Vector3(seen[k].x, float(tops[i][1]) - FOOT_SINK, seen[k].z))
	var index := PackedInt32Array()
	var n := ACROSS.size()
	for i in count - 1:
		for j in n - 1:
			var q := i * n + j
			index.append_array([q, q + n, q + n + 1, q, q + n + 1, q + 1] if (i + j) % 2 == 0 else [q, q + n, q + 1, q + 1, q + n, q + n + 1])
	for j in n - 1:
		var q := count * n + j
		index.append_array([j, j + 1, q + 1, j, q + 1, q])
		var e := (count - 1) * n + j
		q += n
		index.append_array([e, q + 1, e + 1, e, q, q + 1])
	_mesh(seen, index, spec[0], "Perimetre")
	if _solid:
		var faces := PackedVector3Array()
		for k in index:
			faces.append(solid[k])
		_body(faces)
	_dress_ridge(run["estil"], tops, side, -signf(side.dot(run["fora"])))


func _dress_ridge(style: String, tops: Array, side: Vector2, inner: float) -> void:
	var long := (tops[0][0] as Vector2).distance_to(tops[-1][0])
	for spec: Array in DRESS[style]:
		var wanted := long / 10.0 * float(spec[1])
		var copies := int(wanted + _rng.randf())
		for k in copies:
			# Una a cada tros, perquè no quedi cap pany de carena pelat; als extrems, però, no: hi taparia el buit.
			var part := (k + _rng.randf()) / copies
			if part * long < DRESS_END or (1.0 - part) * long < DRESS_END:
				continue
			var row: Array = tops[clampi(int(part * tops.size()), 0, tops.size() - 1)]
			var wall_side := inner if _rng.randf() < INNER_SHARE else -inner
			var t: float = lerpf(0.92, 0.1, clampf(float(spec[4]) + _rng.randf_range(-0.2, 0.2), 0.0, 1.0)) * wall_side
			var p: Vector2 = row[0] + side * t * float(row[3])
			var h: float = float(row[2]) * (1.0 - smoothstep(0.34, 1.0, absf(t)))
			var lean := smoothstep(0.3, 0.7, absf(t)) * 0.55 * signf(t)
			var up := Vector3(side.x * lean, 1.0, side.y * lean).normalized()
			var yaw := _rng.randf() * TAU
			var x := Vector3(cos(yaw), 0.0, sin(yaw))
			x = (x - up * x.dot(up)).normalized()
			var basis := Basis(x, up, x.cross(up)).scaled(Vector3.ONE * _rng.randf_range(spec[2], spec[3]))
			_dress.get_or_add(spec[0], []).append([Transform3D(basis, Vector3(p.x, float(row[1]) + h - 0.22, p.y)), Color.WHITE])


func _scatter() -> void:
	for nom: String in _dress:
		CiutatDesgast.multi(world, nom, _dress[nom], 110.0)


# --- Estacada i filat ---------------------------------------------------------------------

func _piles(run: Dictionary) -> void:
	var a: Vector2 = run["a"]
	var b: Vector2 = run["b"]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := int(a.distance_to(b) / PILE_STEP)
	var low := INF
	var high := -INF
	for i in count + 1:
		var c := a.lerp(b, float(i) / count) + Vector2(_rng.randf_range(-0.07, 0.07), _rng.randf_range(-0.07, 0.07))
		var base := _ground(c) - 0.5
		var top := maxf(_water(c), base + 0.5) + float(run["opcions"].get("alt", PILE_TOP)) * _rng.randf_range(0.82, 1.12)
		low = minf(low, base)
		high = maxf(high, top)
		_pole(st, Vector3(c.x, base, c.y), Vector3(c.x + _rng.randf_range(-0.10, 0.10), top, c.y + _rng.randf_range(-0.10, 0.10)),
			PILE_RADIUS * _rng.randf_range(0.8, 1.15), 7)
	# Dos travessers lligats per la banda de dins.
	var inside: Vector2 = -(run["fora"] as Vector2) * (PILE_RADIUS + 0.06)
	var wet := maxf(_water((a + b) * 0.5), _ground((a + b) * 0.5))
	for y: float in [0.45, 1.1]:
		for k in int(ceilf(a.distance_to(b) / 5.0)):
			var p := a.move_toward(b, k * 5.0 - 0.2) + inside
			var q := a.move_toward(b, k * 5.0 + 5.2) + inside
			_pole(st, Vector3(p.x, wet + y + _rng.randf_range(-0.06, 0.06), p.y), Vector3(q.x, wet + y + _rng.randf_range(-0.06, 0.06), q.y), 0.065, 6)
	_commit(st, "MAT_KcPlanksGrey", "Estacada")
	_slab(a, b, low, high, 0.3)


func _fence(run: Dictionary) -> void:
	var a: Vector2 = run["a"]
	var b: Vector2 = run["b"]
	var tall: float = run["opcions"].get("alt", FENCE_TOP)
	var posts := SurfaceTool.new()
	posts.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wires := SurfaceTool.new()
	wires.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := maxi(1, roundi(a.distance_to(b) / FENCE_STEP))
	var last := Vector3.ZERO
	for i in count + 1:
		var c := a.lerp(b, float(i) / count)
		var foot := Vector3(c.x, _ground(c), c.y)
		_pole(posts, foot - Vector3.UP * 0.3, foot + Vector3(_rng.randf_range(-0.04, 0.04), tall + _rng.randf_range(0.0, 0.12), _rng.randf_range(-0.04, 0.04)), 0.07, 7)
		if i > 0:
			for w in FENCE_WIRES:
				var y := tall * (0.10 + 0.86 * w / (FENCE_WIRES - 1))
				var sag := (last + foot) * 0.5 + Vector3.UP * (y - 0.03)
				_pole(wires, last + Vector3.UP * y, sag, 0.008, 3)
				_pole(wires, sag, foot + Vector3.UP * y, 0.008, 3)
			# Llates creuades: de lluny també es veu que està tancat.
			_pole(wires, last + Vector3.UP * 0.1, foot + Vector3.UP * tall * 0.96, 0.008, 3)
			_pole(wires, last + Vector3.UP * tall * 0.96, foot + Vector3.UP * 0.1, 0.008, 3)
			if _solid:
				_box_between(last, foot, tall)
		last = foot
	_commit(posts, "MAT_KcPlanksGrey", "FilatPals")
	_commit(wires, "MAT_KcSteelDark" if CityMaterialLibrary.has_material("MAT_KcSteelDark") else "MAT_KcCorrugatedZinc", "FilatFils")


func _box_between(p: Vector3, q: Vector3, tall: float) -> void:
	var flat := Vector2(q.x - p.x, q.z - p.z)
	var mid := (p + q) * 0.5
	(world.get("_b") as RefCounted).call("add_collision_box", world, Vector3(flat.length() + 0.1, tall + 0.3 + absf(q.y - p.y), 0.16),
		mid + Vector3.UP * (tall * 0.5), -flat.angle(), "PerimetreCol")


func _slab(a: Vector2, b: Vector2, low: float, high: float, thick: float) -> void:
	if not _solid:
		return
	var mid := (a + b) * 0.5
	(world.get("_b") as RefCounted).call("add_collision_box", world, Vector3(a.distance_to(b), high - low, thick),
		Vector3(mid.x, (low + high) * 0.5, mid.y), -(b - a).angle(), "PerimetreCol")


## Pal de `sides` cares entre dos punts.
func _pole(st: SurfaceTool, from: Vector3, to: Vector3, radius: float, sides: int) -> void:
	var axis := (to - from).normalized()
	var u := axis.cross(Vector3.RIGHT if absf(axis.x) < 0.8 else Vector3.UP).normalized()
	var v := axis.cross(u)
	for k in sides:
		var d := [u * cos(TAU * k / sides) + v * sin(TAU * k / sides), u * cos(TAU * (k + 1) / sides) + v * sin(TAU * (k + 1) / sides)]
		var ring := [from + d[0] * radius, from + d[1] * radius, to + d[1] * radius * 0.9, to + d[0] * radius * 0.9]
		for q: Array in [[0, 0], [1, 1], [2, 1], [0, 0], [2, 1], [3, 0]]:
			st.set_normal(d[q[1]])
			st.add_vertex(ring[q[0]])
		if radius > 0.03:
			for p: Vector3 in [to, ring[3], ring[2]]:
				st.set_normal(axis)
				st.add_vertex(p)


# --- Peces -------------------------------------------------------------------------------

func _wall(run: Dictionary) -> void:
	var options: Dictionary = run["opcions"]
	var a: Vector2 = run["a"]
	var b: Vector2 = run["b"]
	var step: float = options.get("pas", 4.0)
	var count := maxi(1, int(ceilf(a.distance_to(b) / step - 0.05)))
	var inside: Vector2 = -run["fora"]
	var yaw := rad_to_deg(atan2(inside.x, inside.y)) + float(options.get("gir", 0.0))
	for i in count:
		var c := a + (b - a).normalized() * step * (i + 0.5)
		world.call("_posa", options["peca"], Vector3(c.x, options.get("y", _table_ground(c)), c.y), yaw, {"clavada": true, "fons": not _solid})


## Cases rebentades darrere de la carena: el perímetre és la ciutat que va caure, no una tanca.
func _houses(run: Dictionary) -> void:
	var list: Array = run["opcions"].get("cases", [])
	if list.is_empty():
		return
	var a: Vector2 = run["a"]
	var b: Vector2 = run["b"]
	var away: Vector2 = run["fora"]
	var at := 0.0
	var k := _rng.randi() % list.size()
	var inside := -away
	var yaw := rad_to_deg(atan2(inside.x, inside.y))
	while true:
		var nom: String = list[k % list.size()]
		k += 1
		var size := CityKit.bounds(nom).size
		if at + size.x > a.distance_to(b):
			break
		var c := a + (b - a).normalized() * (at + size.x * 0.5) + away * (FAR_HOUSE + size.z * 0.5)
		world.call("_posa", nom, Vector3(c.x, _table_ground(c) - 0.1, c.y), yaw, {"fons": true})
		at += size.x + _rng.randf_range(0.5, 5.0)


## Cota de la taula, sense relleu: `_posa` ja l'hi suma.
func _table_ground(p: Vector2) -> float:
	var relleu: CiutatRelleu = world.get("relleu")
	return _ground(p) - (relleu.alcada(p.x, p.y) if relleu != null else 0.0)


func _mesh(points: PackedVector3Array, index: PackedInt32Array, material: String, node_name: String) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in points:
		st.add_vertex(p)
	for i in index:
		st.add_index(i)
	st.generate_normals()
	_commit(st, material, node_name)


func _commit(st: SurfaceTool, material: String, node_name: String) -> void:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	# Les ombres del districte (`DistrictShadows`) necessiten malles amb índexs.
	st.index()
	mi.mesh = st.commit()
	mi.material_override = CityMaterialLibrary.get_material(material)
	world.add_child(mi)


func _body(faces: PackedVector3Array) -> void:
	var body := StaticBody3D.new()
	body.name = "PerimetreCol"
	var shape := CollisionShape3D.new()
	var solid := ConcavePolygonShape3D.new()
	solid.backface_collision = true
	solid.set_faces(faces)
	shape.shape = solid
	body.add_child(shape)
	world.add_child(body)

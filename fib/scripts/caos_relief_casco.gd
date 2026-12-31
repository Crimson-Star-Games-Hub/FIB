extends RefCounted
## Façanes d'**El Casco Viejo**: miradors de fusta i vidre, balcons de ferro amb la
## persiana per damunt de la barana, porticons, cadenes de cantonada, torrelles de
## xamfrà i botigues de fusta pintada. L'edifici modern de la plaça és a
## `build_modern()`: forjats de pedra i pilars que no cauen mai al mateix lloc.

const FACE := preload("res://scripts/caos_facade_face.gd")
const LIFE := preload("res://scripts/caos_facade_life.gd")
const SHOPS := preload("res://scripts/caos_shopfront.gd")
const STONE := preload("res://scripts/caos_stonework.gd")

const TRIM := Color(0.76, 0.70, 0.58)
const BALCONY := 0.62
const RAIL := 0.98
const BAR_EVERY := 0.17
const MIRADOR := Vector2(1.95, 0.78)
const BAY_FOOT := 0.55
const QUOIN := Vector2(0.62, 0.10)
const PIER_HEIGHT := 4.12
const BLIND_SHARE := 0.34
const SHUTTER_SHARE := 0.42
const POTS_SHARE := 0.24
const AIRCON_SHARE := 0.10
const FASCIA_OUT := 0.055
const TURRET_SIDES := 16

const FIN_WIDTH := Vector2(0.30, 0.95)
const FIN_GAP := Vector2(0.50, 1.75)
const FIN_DEPTH := 0.62
const SLAB := 0.52


static func build(node: Node3D, mesh, face, look: Dictionary, rng: RandomNumberGenerator, first: float,
		floor_h: float, floors: int, style: Dictionary) -> void:
	var cells: int = FACE.cells_for(face.length, look["style"])
	var step: float = face.length / cells
	var half := float(style["opening"][1]) * 0.5
	var head := float(style["opening"][2]) + float(style["opening"][3])
	var stone: Color = look.get("trim", TRIM)
	var bays: Array = (look.get("miradors", {}) as Dictionary).get(face.side, [])
	_ground(node, mesh, face, look, stone)
	# Cota pròpia per edifici: a les cantonades, dues motllures veïnes no coincideixen.
	var shift := 0.03 * float(look["seed"])
	var hidden: Array = (look.get("hidden", {}) as Dictionary).get(face.side, [])
	for f in floors:
		var y := first + floor_h * f
		face.box(mesh, &"obra", face.length * 0.5, y - 0.03 + shift, 0.06, Vector3(face.length - 0.03, 0.20 if f > 0 else 0.34, 0.18 if f > 0 else 0.30), stone)
		for c in cells:
			var u := step * (c + 0.5)
			if _behind(face, u, half + 0.4, hidden):
				continue
			if c in bays and f < floors - 1:
				_mirador(mesh, face, u, y, floor_h, f == 0, look)
				continue
			_window(mesh, face, look, rng, u, y, half, head, f, floors, c in bays)
	for s: float in [0.0, 1.0]:
		if _behind(face, face.length * s, 0.3, hidden):
			continue
		_quoins(mesh, face, s, first + 0.2, face.top - 0.7, stone)
	face.box(mesh, &"obra", face.length * 0.5, face.top - 0.16 + shift, 0.34, Vector3(face.length + 0.30, 0.20, 0.76), stone)
	face.box(mesh, &"obra", face.length * 0.5, face.top - 0.37 + shift, 0.20, Vector3(face.length + 0.10, 0.24, 0.44), stone)
	for i in int(face.length / 0.9):
		face.box(mesh, &"obra", 0.45 + 0.9 * i, face.top - 0.60, 0.16, Vector3(0.18, 0.26, 0.30), stone)


## El punt `u` de la cara queda dins d'un edifici veí? `hidden` és el tram, en
## coordenades del món.
static func _behind(face, u: float, margin: float, hidden: Array) -> bool:
	if hidden.is_empty():
		return false
	var p: Vector3 = face.at(u, 0.0)
	var x: float = p.x if face.side in "ns" else p.z
	return x + margin > float(hidden[0]) and x - margin < float(hidden[1])


## Baixos: sòcol de pedra, i un marc de fusta pintada a cada botiga.
static func _ground(node: Node3D, mesh, face, look: Dictionary, stone: Color) -> void:
	var shops: Array = (look.get("shops", {}) as Dictionary).get(face.side, [])
	var at_street := look.duplicate()
	at_street["shops"] = shops
	at_street["pier"] = stone.darkened(0.22)
	SHOPS.build(node, mesh, face, at_street, PIER_HEIGHT)
	var cells: int = FACE.cells_for(face.length, look.get("base", &"botiga"))
	var step: float = face.length / cells
	for c in mini(cells, shops.size()):
		var text := String(shops[c])
		if text.is_empty() or text == "portal" or SHOPS.SIGNS.is_blade(text):
			continue
		var wood: Color = look["wood"] if c % 2 == 0 else look.get("wood_b", look["wood"])
		var u := step * (c + 0.5)
		face.box(mesh, &"metall", u, 3.60, FASCIA_OUT, Vector3(step - 0.30, 0.96, 0.10), wood)
		face.box(mesh, &"metall", u, 4.10, FASCIA_OUT + 0.10, Vector3(step - 0.18, 0.10, 0.32), wood.lightened(0.06))
		face.box(mesh, &"metall", u, 0.28, FASCIA_OUT, Vector3(step - 0.72, 0.66, 0.10), wood)
		for s: float in [-1.0, 1.0]:
			face.box(mesh, &"metall", u + s * (step * 0.5 - 0.40), 1.69, FASCIA_OUT + 0.01, Vector3(0.24, 3.56, 0.14), wood.lightened(0.04))


static func _window(mesh, face, look: Dictionary, rng: RandomNumberGenerator, u: float, y: float, half: float,
		head: float, level: int, floors: int, over_bay: bool) -> void:
	var stone: Color = look.get("trim", TRIM)
	for s: float in [-1.0, 1.0]:
		face.box(mesh, &"obra", u + s * (half + 0.09), y + 0.08 + head * 0.5, 0.03, Vector3(0.18, head - 0.02, 0.12), stone)
	face.box(mesh, &"obra", u, y + head + 0.12, 0.05, Vector3(half * 2.0 + 0.46, 0.22, 0.16), stone)
	if level < floors - 1:
		face.box(mesh, &"obra", u, y + head + 0.28, 0.12, Vector3(half * 2.0 + 0.66, 0.09, 0.32), stone)
	# A dalt de tot, barana a ran de paret; sota, balcó amb llosa.
	var reach := 0.16 if level == floors - 1 and not over_bay else (MIRADOR.y if over_bay else BALCONY)
	var width := half * 2.0 + (0.24 if reach < 0.2 else 0.66)
	if over_bay:
		width = MIRADOR.x - 0.08
	elif reach > 0.2:
		face.box(mesh, &"obra", u, y + 0.03, reach * 0.5, Vector3(width, 0.12, reach), stone)
		for s: float in [-1.0, 1.0]:
			face.box(mesh, &"obra", u + s * width * 0.32, y - 0.14, reach * 0.32, Vector3(0.12, 0.22, reach * 0.66), stone)
	_rail(mesh, face, u, y + 0.09, reach - 0.06, width - 0.08)
	var shade: Color = look.get("shutter", look["wood"])
	if rng.randf() < BLIND_SHARE and reach > 0.2:
		_blind(mesh, face, u, y + head, y + 0.09 + RAIL, reach, half * 2.0 - 0.06, shade)
	elif rng.randf() < SHUTTER_SHARE:
		for s: float in [-1.0, 1.0]:
			if rng.randf() < 0.12:
				continue
			var at := u + s * (half * 1.5 + 0.20)
			face.box(mesh, &"metall", at, y + 0.12 + head * 0.5, 0.125, Vector3(half - 0.02, head - 0.10, 0.05), shade)
			for k in 2:
				face.box(mesh, &"metall", at, y + 0.12 + head * (0.27 + 0.48 * k), 0.153, Vector3(half - 0.16, head * 0.40, 0.02), shade.darkened(0.25))
	if rng.randf() < POTS_SHARE and reach > 0.2:
		LIFE.pots(mesh, face, u - 0.4, y + 0.09, reach - 0.24, rng)
	elif rng.randf() < AIRCON_SHARE:
		LIFE.aircon(mesh, face, u + half + 0.62, y + 1.9, 0.02)


## Barana de ferro amb el passamà bombat i els costats tancats.
static func _rail(mesh, face, u: float, y: float, out: float, width: float) -> void:
	face.box(mesh, &"metall", u, y + RAIL, out, Vector3(width + 0.04, 0.045, 0.06), LIFE.IRON)
	face.box(mesh, &"metall", u, y + 0.10, out, Vector3(width, 0.03, 0.03), LIFE.IRON)
	var count := maxi(2, roundi(width / BAR_EVERY))
	for i in count + 1:
		face.box(mesh, &"metall", u - width * 0.5 + width * i / count, y + RAIL * 0.5 + 0.03, out, Vector3(0.016, RAIL - 0.08, 0.016), LIFE.IRON, true)
	if out < 0.2:
		return
	for s: float in [-1.0, 1.0]:
		face.box(mesh, &"metall", u + s * width * 0.5, y + RAIL - 0.004, out * 0.5, Vector3(0.045, 0.04, out), LIFE.IRON)
		for k in 3:
			face.box(mesh, &"metall", u + s * width * 0.5, y + RAIL * 0.5, out * (k + 0.5) / 3.0, Vector3(0.016, RAIL - 0.08, 0.016), LIFE.IRON, true)


## Persiana de corda: penja de la llinda i cau per fora de la barana.
static func _blind(mesh, face, u: float, top: float, rail: float, reach: float, width: float, color: Color) -> void:
	var a := u - width * 0.5
	var b := u + width * 0.5
	var pts := [Vector2(0.08, top), Vector2(reach + 0.02, rail + 0.05), Vector2(reach + 0.05, rail - 0.62)]
	for i in 2:
		var steps := 5 if i == 0 else 3
		for k in steps:
			var p: Vector2 = pts[i].lerp(pts[i + 1], float(k) / steps)
			var q: Vector2 = pts[i].lerp(pts[i + 1], float(k + 1) / steps)
			mesh.quad(&"tela", face.at(a, q.y, q.x), face.at(b, q.y, q.x), face.at(b, p.y, p.x), face.at(a, p.y, p.x), color.darkened(0.14 * (k % 2)))
	face.box(mesh, &"metall", u, pts[2].y, pts[2].x, Vector3(width + 0.04, 0.05, 0.04), color.darkened(0.3))


## Un pis de mirador: caixa de fusta i vidre que vola damunt del carrer.
static func _mirador(mesh, face, u: float, y: float, h: float, lowest: bool, look: Dictionary) -> void:
	var wood: Color = look.get("bay", Color(0.80, 0.77, 0.68))
	var w := MIRADOR.x
	var d := MIRADOR.y
	if lowest:
		face.box(mesh, &"obra", u, y - 0.10, d * 0.5, Vector3(w + 0.16, 0.22, d + 0.06), look.get("trim", TRIM))
		face.box(mesh, &"obra", u, y - 0.32, d * 0.36, Vector3(w - 0.20, 0.24, d * 0.72), look.get("trim", TRIM))
	var y0 := y + 0.012
	face.box(mesh, &"metall", u, y0 + BAY_FOOT * 0.5, d * 0.5, Vector3(w - 0.06, BAY_FOOT, d - 0.06), wood)
	face.box(mesh, &"metall", u, y0 + h - 0.24, d * 0.5, Vector3(w - 0.04, 0.46, d - 0.04), wood)
	face.box(mesh, &"vidre", u, y0 + h * 0.5 + 0.05, d * 0.5, Vector3(w - 0.14, h - BAY_FOOT - 0.40, d - 0.14), Color.WHITE)
	for k in 4:
		face.box(mesh, &"metall", u + (w - 0.08) * (k / 3.0 - 0.5), y0 + h * 0.5, d - 0.05, Vector3(0.08, h - 0.10, 0.08), wood, true)
	for s: float in [-1.0, 1.0]:
		face.box(mesh, &"metall", u + s * (w * 0.5 - 0.045), y0 + h * 0.5, d * 0.45, Vector3(0.07, h - 0.10, 0.07), wood, true)
	for v: float in [BAY_FOOT, h * 0.70]:
		face.box(mesh, &"metall", u, y0 + v, d * 0.5, Vector3(w + 0.02, 0.07, d + 0.03), wood.lightened(0.05))
	face.box(mesh, &"metall", u, y0 + h - 0.10, d * 0.5 + 0.03, Vector3(w + 0.20, 0.12, d + 0.14), wood.lightened(0.05))


static func _quoins(mesh, face, end: float, y0: float, y1: float, stone: Color) -> void:
	var i := 0
	var y := y0
	while y + 0.5 < y1:
		var w := QUOIN.x if i % 2 == 0 else QUOIN.x * 0.66
		face.box(mesh, &"obra", lerpf(w * 0.5 + 0.01, face.length - w * 0.5 - 0.01, end), y + 0.24, QUOIN.y * 0.4, Vector3(w, 0.46, QUOIN.y), stone)
		y += 0.5
		i += 1


## Torrella rodona penjada d'una cantonada, amb finestres i cúpula de zinc.
static func turret(mesh, corner: Vector3, y0: float, y1: float, radius: float, look: Dictionary) -> void:
	var stone: Color = look.get("trim", TRIM)
	var wall: Color = look["wall"]
	var foot := Vector3(corner.x, 0.0, corner.z)
	STONE.lathe(mesh, &"obra", foot, [[0.10, y0 - 1.7], [radius * 0.42, y0 - 1.25], [radius * 0.55, y0 - 0.9], [radius * 0.95, y0 - 0.32], [radius + 0.10, y0 - 0.20], [radius + 0.10, y0]], stone, TURRET_SIDES)
	STONE.lathe(mesh, &"obra", foot, [[radius, y0], [radius, y1]], wall, TURRET_SIDES)
	var level := 3.4
	var floors := maxi(1, roundi((y1 - y0) / level))
	for f in floors:
		var y := y0 + (y1 - y0) * f / floors
		for i in 8:
			var turn := Basis(Vector3.UP, TAU * i / 8.0)
			var f3 := Transform3D(turn, foot + turn.z * (radius - 0.02))
			STONE.window(mesh, f3, STONE.opening(0.0, 0.62, y + 0.75, 1.75, 0.31, 6), 0.03, stone, look["wood"])
		if f > 0:
			STONE.lathe(mesh, &"obra", foot, [[radius - 0.02, y - 0.12], [radius + 0.12, y - 0.08], [radius + 0.12, y + 0.08], [radius - 0.02, y + 0.12]], stone, TURRET_SIDES)
	STONE.lathe(mesh, &"obra", foot, [[radius, y1 - 0.45], [radius + 0.14, y1 - 0.36], [radius + 0.16, y1 - 0.12], [radius + 0.42, y1], [radius + 0.42, y1 + 0.14], [radius * 0.9, y1 + 0.20]], stone, TURRET_SIDES)
	var zinc := Color(0.34, 0.38, 0.38)
	STONE.lathe(mesh, &"xapa", foot, [[radius + 0.06, y1 + 0.16], [radius + 0.02, y1 + 0.75], [radius * 0.86, y1 + 1.45], [radius * 0.52, y1 + 2.15], [0.20, y1 + 2.6], [0.24, y1 + 2.85], [0.06, y1 + 3.1], [0.03, y1 + 4.2], [0.004, y1 + 4.25]], zinc, TURRET_SIDES)


## Consistori modern: lloses de pedra i un ritme de pilars que canvia a cada planta.
static func build_modern(mesh, face, look: Dictionary, rng: RandomNumberGenerator, first: float, floor_h: float, floors: int) -> void:
	var stone: Color = look["wall"]
	for f in floors + 1:
		var y: float = first + floor_h * f if f < floors else face.top
		face.box(mesh, &"obra", face.length * 0.5, y - 0.02, FIN_DEPTH * 0.5 - 0.02, Vector3(face.length - 0.02, SLAB, FIN_DEPTH + 0.04), stone.lightened(0.04))
		if f == floors:
			break
		var x := 0.0
		while x < face.length:
			var w := rng.randf_range(FIN_WIDTH.x, FIN_WIDTH.y)
			w = minf(w, face.length - x)
			if w > 0.2:
				face.box(mesh, &"obra", clampf(x + w * 0.5, w * 0.5 + 0.03, face.length - w * 0.5 - 0.03), y + floor_h * 0.5,
					FIN_DEPTH * 0.5 - 0.03, Vector3(w, floor_h - SLAB + 0.10, FIN_DEPTH), stone.darkened(rng.randf() * 0.10))
			x += w + rng.randf_range(FIN_GAP.x, FIN_GAP.y)
		face.box(mesh, &"obra", face.length - 0.25, y + floor_h * 0.5, FIN_DEPTH * 0.5 - 0.034, Vector3(0.42, floor_h - SLAB + 0.08, FIN_DEPTH), stone)
	# Baixos massissos amb un porxo i la porta de vidre.
	var door: float = face.length * 0.36
	face.box(mesh, &"obra", face.length * 0.5, 0.24, 0.05, Vector3(face.length - 0.06, 0.60, 0.18), stone.darkened(0.25))
	SHOPS.doorway(mesh, face, door, 2.6, stone)
	for k in 4:
		var u: float = face.length * 0.58 + 1.45 * k
		if u < face.length - 0.8:
			face.box(mesh, &"vidre", u, 2.2, 0.04, Vector3(0.55, 2.6, 0.06), Color.WHITE)
			for s: float in [-1.0, 1.0]:
				face.box(mesh, &"obra", u + s * 0.40, 2.2, 0.10, Vector3(0.24, 3.0, 0.26), stone)

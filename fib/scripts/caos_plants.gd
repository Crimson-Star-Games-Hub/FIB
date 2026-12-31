extends RefCounted
## **Vegetació de Ciudad Caos**: palmeres datileres, tarongers de carrer i
## buguenvíl·lees. Són malles pròpies amb l'atles `plants.png`; tot un districte
## queda en dues crides de dibuix (fulles i troncs).

const TRUNK := Color(0.40, 0.32, 0.24)
const BARK := Color(0.34, 0.29, 0.23)
const DRY := Color(1.45, 1.05, 0.62)
const ORANGE := Color(0.86, 0.42, 0.08)
const PALM_UV := Rect2(0.0, 0.0, 1.0, 0.5)
const CITRUS_UV := Rect2(0.04, 0.54, 0.42, 0.42)
const FLOWER_UV := Rect2(0.56, 0.54, 0.38, 0.40)

const FRONDS := 30
const FROND_STEPS := 6
const FROND_LENGTH := 3.5
const FROND_WIDTH := 0.95
const TRUNK_RINGS := 40
const TRUNK_FLARE := 0.022
const CACTUS := Color(0.33, 0.42, 0.24)
const PAD_SIDES := 7
const SOIL := Color(0.23, 0.17, 0.12)
const MULBERRY_CARDS := 170
const CANOPY_CARDS := 120
const CANOPY_FRUIT := 22


## `dead`: palmera sense reg, amb poques palmes, totes seques i caigudes.
static func palm(mesh, pos: Vector3, height: float, rng: RandomNumberGenerator, dead := false) -> void:
	var lean := Vector3(rng.randf_range(-0.5, 0.5), 0.0, rng.randf_range(-0.5, 0.5))
	# Bases de les palmes tallades: cada tram s'eixampla i el de sobre hi entra.
	for i in TRUNK_RINGS:
		var t0 := float(i) / TRUNK_RINGS
		var t1 := float(i + 1) / TRUNK_RINGS
		var r := lerpf(0.23, 0.17, minf(1.0, t0 * 1.6)) + 0.08 * pow(1.0 - t0, 8.0)
		var low := pos + lean * t0 * t0 + Vector3.UP * (height * t0 - 0.06)
		var high := pos + lean * t1 * t1 + Vector3.UP * (height * t1 - 0.06)
		var tone := TRUNK.darkened(0.05 + 0.22 * (i % 2) + rng.randf() * 0.12)
		mesh.loft(&"obra", [mesh.ring(low, r, 9), mesh.ring(high, r + TRUNK_FLARE, 9)], tone)
		mesh.loft(&"menut", [mesh.ring(high, r + TRUNK_FLARE, 9), mesh.ring(high + Vector3.UP * 0.03, r - 0.005, 9)], tone.darkened(0.3), true, false)
	var top := pos + lean + Vector3.UP * (height - 0.05)
	mesh.cylinder(&"obra", top - Vector3.UP * 0.75, 0.20, 0.85, TRUNK.darkened(0.2), 9, 0.30)
	for i in FRONDS:
		var turn := TAU * i * 0.381966 + rng.randf_range(-0.1, 0.1)
		var t := float(i) / FRONDS
		# De dalt (tendres i dretes) a baix (seques i penjant).
		var rise := lerpf(1.25, -0.75, t) + rng.randf_range(-0.08, 0.08)
		if dead:
			if i % 3 == 0:
				continue
			rise = lerpf(0.5, -1.25, t)
		_frond(mesh, top, turn, rise, FROND_LENGTH * rng.randf_range(0.86, 1.08),
			DRY.darkened(rng.randf() * 0.25) if dead else DRY if t > 0.80 else Color(1.0, 1.0, 1.0).darkened(rng.randf() * 0.18))


static func _frond(mesh, base: Vector3, turn: float, rise: float, length: float, color: Color) -> void:
	var dir := Vector3(cos(turn), 0.0, sin(turn))
	var side := Vector3(-dir.z, 0.0, dir.x)
	var p := base + dir * 0.12
	var angle := rise
	var step := length / FROND_STEPS
	var prev := [p, side, 0.0]
	for i in range(1, FROND_STEPS + 1):
		var t := float(i) / FROND_STEPS
		p += (dir * cos(angle) + Vector3.UP * sin(angle)) * step
		angle -= 0.16 + 0.17 * t
		var now := [p, side, t]
		var up := (Vector3.UP * cos(angle) - dir * sin(angle)).normalized()
		for s: float in [-1.0, 1.0]:
			# Les dues meitats fan una V oberta cap amunt.
			var wing: Vector3 = (side * s + up * 0.42).normalized() * FROND_WIDTH * 0.62
			var facing := (up + dir * 0.35 - side * s * 0.25).normalized()
			var v_mid := PALM_UV.position.y + PALM_UV.size.y * 0.5
			var v_edge := v_mid - s * PALM_UV.size.y * 0.5
			mesh.quad(&"fulla", prev[0], now[0], now[0] + wing, prev[0] + wing, color,
				Vector2(prev[2], v_mid), Vector2(t, v_edge), Vector2.ZERO, facing)
		prev = now


static func orange_tree(mesh, pos: Vector3, radius: float, rng: RandomNumberGenerator) -> void:
	var fork := pos + Vector3.UP * 1.45
	mesh.loft(&"obra", [mesh.ring(pos - Vector3.UP * 0.05, 0.14, 8), mesh.ring(pos + Vector3(0.03, 0.7, 0.0), 0.095, 8),
		mesh.ring(fork, 0.11, 8)], BARK)
	var center := pos + Vector3.UP * (1.35 + radius)
	for i in 4:
		var a := TAU * i / 4.0 + 0.4
		mesh.rod(&"obra", fork - Vector3.UP * 0.06, center + Vector3(cos(a), -0.1, sin(a)) * radius * 0.6, 0.045, BARK, 5)
	for i in CANOPY_CARDS:
		var y := 1.0 - 2.0 * (i + 0.5) / CANOPY_CARDS
		var a := i * 2.399963
		var out := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
		var r := radius * (0.55 if i % 4 == 0 else rng.randf_range(0.80, 0.98))
		_card(mesh, center + out * Vector3(r, r * 0.92, r), out, radius * rng.randf_range(0.62, 0.80), CITRUS_UV,
			Color.WHITE.darkened(clampf(0.35 - y * 0.35, 0.0, 0.6)), rng)
	for i in CANOPY_FRUIT:
		var a := rng.randf() * TAU
		var y := rng.randf_range(-0.75, 0.55)
		var out := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
		var c := center + out * radius * 0.99
		mesh.loft(&"obra", [mesh.ring(c - Vector3.UP * 0.045, 0.012, 6), mesh.ring(c, 0.045, 6),
			mesh.ring(c + Vector3.UP * 0.045, 0.012, 6)], ORANGE.darkened(rng.randf() * 0.15))


## Morera de vorera: tronc gruixut, tres branques i copa ampla sense fruita.
static func mulberry(mesh, pos: Vector3, radius: float, trunk: float, rng: RandomNumberGenerator) -> void:
	var fork := pos + Vector3.UP * trunk
	mesh.loft(&"obra", [mesh.ring(pos - Vector3.UP * 0.05, 0.24, 9), mesh.ring(pos + Vector3(0.04, trunk * 0.35, 0.02), 0.17, 9),
		mesh.ring(fork, 0.19, 9)], BARK)
	var center := fork + Vector3.UP * radius * 0.72
	for i in 5:
		var a := TAU * i / 5.0 + 0.7
		mesh.rod(&"obra", fork - Vector3.UP * 0.08, center + Vector3(cos(a), -0.05, sin(a)) * radius * 0.62, 0.07, BARK, 5)
	for i in MULBERRY_CARDS:
		var y := 1.0 - 1.75 * (i + 0.5) / MULBERRY_CARDS
		var a := i * 2.399963
		var out := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
		var r := radius * (0.55 if i % 4 == 0 else rng.randf_range(0.78, 1.02))
		_card(mesh, center + out * Vector3(r, r * 0.66, r), out, radius * rng.randf_range(0.46, 0.62), CITRUS_UV,
			Color(1.05, 1.0, 0.72).darkened(clampf(0.30 - y * 0.35, 0.0, 0.6)), rng)


## Figuera de pala: pales ovalades que broten unes de les altres.
static func prickly_pear(mesh, pos: Vector3, size: float, rng: RandomNumberGenerator) -> void:
	for i in 5:
		var a := TAU * i / 5.0 + rng.randf_range(-0.4, 0.4)
		_pad(mesh, pos + Vector3(cos(a), 0.0, sin(a)) * 0.22 * size, Vector3(cos(a) * 0.45, 1.0, sin(a) * 0.45).normalized(), size * 0.62, 2, rng)


static func _pad(mesh, base: Vector3, up: Vector3, tall: float, more: int, rng: RandomNumberGenerator) -> void:
	var turn := rng.randf() * TAU
	var flat := Vector3(cos(turn), 0.0, sin(turn))
	var side := (flat - up * flat.dot(up)).normalized()
	var thin := side.cross(up)
	var rings: Array = []
	for k: Array in [[-0.02, 0.12], [0.24, 0.66], [0.62, 0.98], [0.90, 0.58], [1.0, 0.08]]:
		var ring: Array = []
		for j in PAD_SIDES:
			var b := TAU * j / PAD_SIDES
			ring.append(base + up * tall * float(k[0]) + (side * cos(b) * tall * 0.36 - thin * sin(b) * tall * 0.075) * float(k[1]))
		rings.append(ring)
	mesh.loft(&"obra", rings, CACTUS.darkened(rng.randf() * 0.22))
	var top := base + up * tall
	if more > 0:
		for i in 2 + rng.randi() % 2:
			var lean := (up + side * rng.randf_range(-0.9, 0.9) + thin * rng.randf_range(-0.5, 0.5)).normalized()
			_pad(mesh, top - up * tall * rng.randf_range(0.05, 0.22) + side * rng.randf_range(-0.2, 0.2) * tall, lean, tall * rng.randf_range(0.66, 0.85), more - 1, rng)
	else:
		for i in rng.randi_range(1, 3):
			var p := top + side * (0.10 * i - 0.2) * tall * 1.4 - up * 0.02
			mesh.loft(&"menut", [mesh.ring(p, 0.024, 4), mesh.ring(p + up * 0.05, 0.034, 4), mesh.ring(p + up * 0.085, 0.010, 4)], Color(0.62, 0.20, 0.14))


## Filera d'hort de `from` a `to`: cavalló de terra i mates. Amb `canes`, tomaqueres
## enfilades en canyes.
static func crop_row(mesh, from: Vector3, to: Vector3, canes: bool, rng: RandomNumberGenerator) -> void:
	var dir := (to - from).normalized()
	var side := Vector3(-dir.z, 0.0, dir.x)
	var rings: Array = []
	for p: Vector3 in [from, to]:
		rings.append([p - side * 0.42 - Vector3.UP * 0.03, p - side * 0.20 + Vector3.UP * 0.15, p + side * 0.20 + Vector3.UP * 0.15, p + side * 0.42 - Vector3.UP * 0.03])
	mesh.loft(&"menut", rings, SOIL)
	var count := maxi(1, roundi(from.distance_to(to) / (0.72 if canes else 0.46)))
	for i in count:
		var p := from.lerp(to, (i + 0.5) / count) + Vector3.UP * 0.14
		if not canes:
			for k in 5:
				var a := TAU * k / 5.0 + rng.randf()
				_card(mesh, p + Vector3(cos(a) * 0.09, 0.11, sin(a) * 0.09), Vector3(cos(a), 0.8, sin(a)).normalized(), 0.34, CITRUS_UV, Color(1.15, 1.35, 0.85).darkened(rng.randf() * 0.25), rng, 0.3)
			continue
		var tip := p + Vector3.UP * 1.45
		for s: float in [-1.0, 1.0]:
			mesh.rod(&"obra", p + side * 0.30 * s - Vector3.UP * 0.1, tip + side * -0.05 * s, 0.014, Color(0.62, 0.52, 0.32), 4)
		for k in 9:
			var h := rng.randf_range(0.10, 1.25)
			_card(mesh, p + Vector3(rng.randf_range(-0.16, 0.16), h, rng.randf_range(-0.16, 0.16)), Vector3(rng.randf() - 0.5, 0.4, rng.randf() - 0.5).normalized(), 0.46, CITRUS_UV, Color(1.0, 1.1, 0.8).darkened(rng.randf() * 0.3), rng)
		for k in 3:
			var c := p + Vector3(rng.randf_range(-0.2, 0.2), rng.randf_range(0.35, 1.0), rng.randf_range(-0.2, 0.2))
			mesh.loft(&"menut", [mesh.ring(c - Vector3.UP * 0.04, 0.012, 5), mesh.ring(c, 0.042, 5), mesh.ring(c + Vector3.UP * 0.035, 0.012, 5)], Color(0.68, 0.15, 0.08))


static func _card(mesh, c: Vector3, out: Vector3, size: float, uv: Rect2, color: Color,
		rng: RandomNumberGenerator, tilt := 0.7) -> void:
	var aim := (out + Vector3(rng.randf_range(-tilt, tilt), rng.randf_range(-tilt, tilt), rng.randf_range(-tilt, tilt))).normalized()
	var side := aim.cross(Vector3.UP if absf(aim.y) < 0.95 else Vector3.RIGHT).normalized()
	var spin := rng.randf() * TAU
	var x := (side * cos(spin) + aim.cross(side) * sin(spin)) * size * 0.5
	var y := aim.cross(x.normalized()) * size * 0.5
	mesh.quad(&"fulla", c - x - y, c + x - y, c + x + y, c - x + y, color,
		uv.position, uv.end, Vector2.ZERO, (out + Vector3.UP * 0.25).normalized())


## Buguenvíl·lea penjada al llarg d'un mur, de `from` a `to`, amb `drop` de caiguda.
static func bougainvillea(mesh, from: Vector3, to: Vector3, normal: Vector3, drop: float,
		rng: RandomNumberGenerator) -> void:
	var count := int(from.distance_to(to) * 11.0)
	for i in count:
		var fall := rng.randf() * rng.randf()
		var p := from.lerp(to, rng.randf()) + Vector3.DOWN * drop * fall + normal * rng.randf_range(0.02, 0.30 - 0.15 * fall)
		var flower := rng.randf() < 0.72
		_card(mesh, p + Vector3.UP * 0.22, (normal + Vector3.UP * 0.6).normalized(), rng.randf_range(0.50, 0.78),
			FLOWER_UV if flower else CITRUS_UV, Color.WHITE.darkened(fall * 0.3), rng)


## Bardissa retallada dins d'una jardinera: nucli opac i fulles a la pell.
static func hedge(mesh, box: AABB, rng: RandomNumberGenerator) -> void:
	mesh.box(&"obra", box.get_center(), box.size, Color(0.13, 0.17, 0.08))
	var area := (box.size.x + box.size.z) * box.size.y * 2.0 + box.size.x * box.size.z
	for i in int(area * 13.0):
		var out := Vector3.UP
		var pick := rng.randf()
		var p := box.position + Vector3(rng.randf(), rng.randf(), rng.randf()) * box.size
		if pick < 0.4:
			p.y = box.end.y
		elif pick < 0.7:
			out = Vector3.BACK if rng.randf() < 0.5 else Vector3.FORWARD
			p.z = box.end.z if out.z > 0.0 else box.position.z
		else:
			out = Vector3.RIGHT if rng.randf() < 0.5 else Vector3.LEFT
			p.x = box.end.x if out.x > 0.0 else box.position.x
		_card(mesh, p, out, rng.randf_range(0.32, 0.46), CITRUS_UV, Color.WHITE.darkened(rng.randf() * 0.2), rng, 0.35)

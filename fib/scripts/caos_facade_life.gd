extends RefCounted
## **La vida dels blocs**: tendals, roba estesa, aparells d'aire, tancaments
## d'alumini fets a casa, antenes i baranes. Cada peça és una funció que afegeix
## vèrtexs a una malla compartida (`caos_facade_mesh.gd`) sobre una cara
## (`caos_facade_face.gd`).

const ALUMINIUM := Color(0.62, 0.62, 0.60)
const IRON := Color(0.17, 0.16, 0.15)
const DARK := Color(0.10, 0.10, 0.10)
const APPLIANCE := Color(0.70, 0.68, 0.61)
const CLOTHES: Array[Color] = [
	Color(0.80, 0.78, 0.72), Color(0.42, 0.50, 0.62), Color(0.62, 0.28, 0.24), Color(0.74, 0.62, 0.36),
	Color(0.36, 0.44, 0.36), Color(0.66, 0.52, 0.56), Color(0.26, 0.28, 0.36), Color(0.78, 0.72, 0.60),
]
const BAR_EVERY := 0.13
const AWNING_DROP := 0.80
const STRIPE := 0.28


## Tendal desplegat. `u`, `y` i `out` són l'eix de dalt, enganxat a la paret o al forjat.
static func awning(mesh, face, u: float, y: float, out: float, width: float, reach: float,
		color: Color, striped := false) -> void:
	var count := maxi(1, roundi(width / STRIPE)) if striped else 1
	var step := width / count
	for i in count:
		var u0 := u - width * 0.5 + step * i
		var c := color if i % 2 == 0 else Color(0.78, 0.74, 0.64)
		mesh.quad(&"tela", face.at(u0, y - AWNING_DROP, out + reach), face.at(u0 + step, y - AWNING_DROP, out + reach),
			face.at(u0 + step, y, out), face.at(u0, y, out), c)
		mesh.quad(&"tela", face.at(u0, y - AWNING_DROP - 0.20, out + reach + 0.01),
			face.at(u0 + step, y - AWNING_DROP - 0.20, out + reach + 0.01),
			face.at(u0 + step, y - AWNING_DROP, out + reach), face.at(u0, y - AWNING_DROP, out + reach), c.darkened(0.08))
	for s: float in [-1.0, 1.0]:
		mesh.rod(&"metall", face.at(u + s * (width * 0.5 - 0.04), y - 0.10, out),
			face.at(u + s * (width * 0.5 - 0.04), y - AWNING_DROP - 0.02, out + reach - 0.02), 0.014, ALUMINIUM, 4)


## Barana de barrots entre dues cotes.
static func bars(mesh, face, u: float, y: float, out: float, width: float, height: float, color: Color) -> void:
	face.box(mesh, &"metall", u, y + height - 0.02, out, Vector3(width, 0.045, 0.05), color)
	face.box(mesh, &"metall", u, y + 0.10, out, Vector3(width, 0.03, 0.03), color)
	var count := maxi(2, roundi(width / BAR_EVERY))
	for i in count + 1:
		face.box(mesh, &"metall", u - width * 0.5 + 0.02 + (width - 0.04) * i / count, y + height * 0.5 + 0.03, out,
			Vector3(0.016, height - 0.10, 0.016), color, true)


## Galeria tancada amb alumini i vidre, del capdamunt de l'ampit al forjat de sobre.
static func enclosure(mesh, face, u: float, y: float, out: float, width: float, height: float, color: Color) -> void:
	face.box(mesh, &"vidre", u, y + height * 0.5, out, Vector3(width - 0.05, height - 0.04, 0.02), Color.WHITE)
	var leaves := maxi(2, roundi(width / 0.9))
	for i in leaves + 1:
		face.box(mesh, &"metall", u - width * 0.5 + 0.03 + (width - 0.06) * i / leaves, y + height * 0.5, out,
			Vector3(0.05, height, 0.055), color, true)
	for v: float in [0.025, height * 0.70, height - 0.025]:
		face.box(mesh, &"metall", u, y + v, out, Vector3(width, 0.05, 0.062), color)


## Roba estesa en una corda.
static func laundry(mesh, face, u: float, y: float, out: float, width: float, rng: RandomNumberGenerator) -> void:
	face.box(mesh, &"metall", u, y, out, Vector3(width, 0.012, 0.012), ALUMINIUM, true)
	var x := u - width * 0.5 + 0.08
	while x < u + width * 0.5 - 0.35:
		var w := rng.randf_range(0.32, 0.75)
		if x + w > u + width * 0.5:
			break
		var h := rng.randf_range(0.42, 1.0)
		var sway := rng.randf_range(-0.06, 0.10)
		mesh.quad(&"tela", face.at(x + 0.02, y - h, out + sway), face.at(x + w - 0.02, y - h * 0.97, out + sway * 0.6),
			face.at(x + w, y, out), face.at(x, y, out), CLOTHES[rng.randi() % CLOTHES.size()])
		x += w + rng.randf_range(0.04, 0.22)


## Aparell d'aire condicionat amb suport, tub de desguàs i regalim.
static func aircon(mesh, face, u: float, y: float, out: float) -> void:
	face.box(mesh, &"metall", u, y, out + 0.20, Vector3(0.80, 0.55, 0.30), APPLIANCE)
	face.box(mesh, &"metall", u + 0.12, y, out + 0.353, Vector3(0.44, 0.44, 0.012), DARK)
	for i in 4:
		face.box(mesh, &"metall", u + 0.12, y - 0.15 + 0.10 * i, out + 0.362, Vector3(0.46, 0.018, 0.012), APPLIANCE)
	for s: float in [-0.28, 0.28]:
		face.box(mesh, &"metall", u + s, y - 0.30, out + 0.18, Vector3(0.04, 0.04, 0.38), IRON)
	face.box(mesh, &"metall", u - 0.46, y - 0.55, out + 0.03, Vector3(0.03, 1.1, 0.03), APPLIANCE, true)


## Antena parabòlica: plat, braç i receptor.
static func dish(mesh, face, u: float, y: float, out: float, radius := 0.38) -> void:
	var aim: Vector3 = (face.normal + Vector3.UP * 0.55 + face.along * 0.3).normalized()
	var side: Vector3 = aim.cross(Vector3.UP).normalized()
	var frame := Basis(side, aim, side.cross(aim))
	var c: Vector3 = face.at(u, y, out + 0.42)
	var tone := Color(0.66, 0.64, 0.58)
	mesh.loft(&"metall", [mesh.ring(c - aim * 0.10, 0.05, 14, frame), mesh.ring(c + aim * 0.02, radius, 14, frame),
		mesh.ring(c + aim * 0.035, radius - 0.015, 14, frame), mesh.ring(c - aim * 0.07, 0.03, 14, frame)], tone)
	mesh.rod(&"metall", face.at(u, y - 0.12, out), c - aim * 0.08, 0.025, IRON)
	mesh.rod(&"metall", c - frame.z * radius * 0.9, c + aim * 0.42, 0.012, IRON, 4)
	mesh.box(&"metall", c + aim * 0.42, Vector3(0.08, 0.08, 0.10), tone, frame)


## Antena de televisió de terrat.
static func antenna(mesh, base: Vector3, height: float, turn: float) -> void:
	mesh.rod(&"metall", base, base + Vector3.UP * height, 0.022, IRON, 5)
	var dir := Vector3(cos(turn), 0.0, sin(turn))
	var cross := Vector3(-dir.z, 0.0, dir.x)
	var top := base + Vector3.UP * (height - 0.12)
	mesh.rod(&"metall", top - dir * 0.6, top + dir * 0.9, 0.012, ALUMINIUM, 4)
	for i in 7:
		var c := top + dir * (-0.5 + 0.22 * i)
		var half := 0.42 - 0.035 * i
		mesh.rod(&"metall", c - cross * half, c + cross * half, 0.007, ALUMINIUM, 4)


## Lona o plàstic que tapa una galeria.
static func sheet(mesh, face, u: float, y: float, out: float, width: float, height: float, color: Color) -> void:
	var folds := 5
	for i in folds:
		var a := u - width * 0.5 + width * i / folds
		var b := a + width / folds
		var za := out + (0.03 if i % 2 == 0 else 0.10)
		var zb := out + (0.10 if i % 2 == 0 else 0.03)
		mesh.quad(&"tela", face.at(a, y - height, za + 0.05), face.at(b, y - height * 0.94, zb + 0.05), face.at(b, y, zb),
			face.at(a, y, za), color)


## Testos de balcó amb una mata.
static func pots(mesh, face, u: float, y: float, out: float, rng: RandomNumberGenerator) -> void:
	for i in rng.randi_range(1, 3):
		var x := u + 0.34 * i
		mesh.cylinder(&"obra", face.at(x, y, out), 0.09, 0.20, Color(0.55, 0.27, 0.17), 8, 0.12)
		for k in 3:
			var a := rng.randf() * PI
			var half: Vector3 = (face.along * cos(a) + face.normal * sin(a)) * 0.24
			var c: Vector3 = face.at(x, y + 0.18, out)
			mesh.quad(&"fulla", c - half, c + half, c + half + Vector3.UP * 0.48, c - half + Vector3.UP * 0.48,
				Color.WHITE, Vector2(0.02, 0.98), Vector2(0.48, 0.52))

extends RefCounted
## Edificis Art Déco de **La Colonia**: pedra clara neta, sòcol de granit negre,
## aletes verticals, plafons de llautó i un cos central esglaonat. Tot és simètric
## i res no està trencat: és el contrast amb els blocs populars.

const FACE := preload("res://scripts/caos_facade_face.gd")
const LIFE := preload("res://scripts/caos_facade_life.gd")
const SIGNS := preload("res://scripts/caos_signs.gd")

const FIN := Vector2(0.40, 0.26)
const PYLON := Vector2(0.62, 0.62)
const BRASS := Color.WHITE
const STONE := Color(0.80, 0.75, 0.64)
const BAND := 0.42
const DOOR_HEIGHT := 3.0


static func build(node: Node3D, mesh, face, look: Dictionary, ground: float, floor_h: float, floors: int) -> void:
	var cells: int = FACE.cells_for(face.length, look["style"])
	var step: float = face.length / cells
	var mid := cells / 2
	var center: float = face.length * 0.5
	var stone: Color = look.get("wall", STONE)
	# Cada edifici a una cota una mica diferent: a les cantonades es toquen.
	var foot := ground + 0.11 + 0.02 * float(look["seed"])
	# Sòcol: cornisa de granit amb filet de llautó.
	face.box(mesh, &"granit", center, ground - 0.12, 0.14, Vector3(face.length + 0.24, 0.34, 0.38), BRASS)
	face.box(mesh, &"llauto", center, ground + 0.09, 0.16, Vector3(face.length + 0.20, 0.07, 0.35), BRASS)
	for c in cells + 1:
		var u := clampf(step * c, FIN.x * 0.5 + 0.02, face.length - FIN.x * 0.5 - 0.02)
		var center_fin := c == mid or c == mid + 1
		var size := PYLON if center_fin else FIN
		var rise := 2.6 if center_fin else 0.55
		var h: float = face.top + rise - foot
		face.box(mesh, &"obra", u, foot + h * 0.5, size.y * 0.5 - 0.03, Vector3(size.x, h, size.y), stone.lightened(0.06))
		face.box(mesh, &"llauto", u, ground + 0.5 + (h - 1.0) * 0.5, size.y - 0.01, Vector3(0.09, h - 1.0, 0.05), BRASS)
		if center_fin:
			# Esglaons al capdamunt dels dos pilars centrals.
			for i in 3:
				face.box(mesh, &"obra", u, foot + h + 0.16 + 0.30 * i, size.y * 0.5 - 0.05 - 0.06 * i,
					Vector3(size.x - 0.14 * (i + 1), 0.32, size.y - 0.14 * (i + 1)), stone.lightened(0.10))
			face.box(mesh, &"granit", u, ground * 0.5 - 0.05, size.y * 0.5 - 0.02, Vector3(size.x + 0.10, ground - 0.24, size.y + 0.06), BRASS)
	for f in floors:
		var y := ground + floor_h * f
		for c in cells:
			var u := step * (c + 0.5)
			# Plafó de llautó sota cada finestra, amb tres nervis.
			face.box(mesh, &"granit", u, y + 0.36, 0.05, Vector3(1.62, 0.40, 0.14), BRASS)
			for k in 3:
				face.box(mesh, &"llauto", u - 0.42 + 0.42 * k, y + 0.36, 0.125, Vector3(0.10, 0.30 + 0.08 * (1 - absi(k - 1)), 0.04), BRASS)
	# Coronació.
	face.box(mesh, &"obra", center, face.top - 0.18, 0.18, Vector3(face.length + 0.36, BAND, 0.46), stone.lightened(0.08))
	face.box(mesh, &"llauto", center, face.top - 0.46, 0.12, Vector3(face.length + 0.18, 0.08, 0.27), BRASS)
	_entrance(node, mesh, face, look, center, step - PYLON.x, ground)


static func _entrance(node: Node3D, mesh, face, look: Dictionary, u: float, width: float, ground: float) -> void:
	face.box(mesh, &"granit", u, ground * 0.5 - 0.10, 0.06, Vector3(width + 0.10, ground - 0.30, 0.16), BRASS)
	for s: float in [-1.0, 1.0]:
		var c := u + s * width * 0.245
		var w := width * 0.45
		face.box(mesh, &"vidre", c, DOOR_HEIGHT * 0.5 + 0.12, 0.16, Vector3(w - 0.12, DOOR_HEIGHT - 0.3, 0.03), BRASS)
		for e: float in [-1.0, 1.0]:
			face.box(mesh, &"llauto", c + e * (w * 0.5 - 0.05), DOOR_HEIGHT * 0.5 + 0.10, 0.17, Vector3(0.10, DOOR_HEIGHT, 0.08), BRASS)
		# Ventall de tres barres a cada fulla.
		for k in 3:
			face.box(mesh, &"llauto", c + (k - 1) * w * 0.24, DOOR_HEIGHT * 0.5 + 0.10, 0.172, Vector3(0.03, DOOR_HEIGHT - 0.2, 0.05), BRASS, true)
		for y: float in [0.24, 1.05, DOOR_HEIGHT + 0.02]:
			face.box(mesh, &"llauto", c, y, 0.168, Vector3(w - 0.03, 0.16, 0.07), BRASS)
		# Fanals d'aplic a banda i banda.
		face.box(mesh, &"llauto", u + s * (width * 0.5 + 0.30), 2.35, 0.68, Vector3(0.20, 0.10, 0.20), BRASS)
		face.box(mesh, &"llum", u + s * (width * 0.5 + 0.30), 2.62, 0.68, Vector3(0.14, 0.46, 0.14), BRASS)
		face.box(mesh, &"llauto", u + s * (width * 0.5 + 0.30), 2.88, 0.68, Vector3(0.20, 0.08, 0.20), BRASS)
	# Marquesina de granit amb cantell de llautó.
	face.box(mesh, &"granit", u, DOOR_HEIGHT + 0.42, 0.80, Vector3(width + 1.6, 0.20, 1.5), BRASS)
	face.box(mesh, &"llauto", u, DOOR_HEIGHT + 0.42, 1.56, Vector3(width + 1.64, 0.26, 0.06), BRASS)
	for s: float in [-1.0, 1.0]:
		face.box(mesh, &"llauto", u + s * (width * 0.5 + 0.81), DOOR_HEIGHT + 0.42, 0.80, Vector3(0.05, 0.27, 1.46), BRASS)
	face.box(mesh, &"llum", u, DOOR_HEIGHT + 0.31, 0.80, Vector3(width * 0.7, 0.03, 0.7), BRASS)
	if look.has("name"):
		SIGNS.place(node, null, look["name"], face.at(u, DOOR_HEIGHT + 0.95, 0.22), face.basis, width - 0.05, 0.10)
	face.box(mesh, &"granit", u, 0.03, 0.80, Vector3(width + 1.2, 0.20, 1.5), BRASS)

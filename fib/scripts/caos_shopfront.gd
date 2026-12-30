extends RefCounted
## **Baixos comercials i portals**. Els aparadors els dibuixa el shader (estil
## `botiga`); aquí hi ha els pilars, els rètols, els tendals i les portes.

const FACE := preload("res://scripts/caos_facade_face.gd")
const LIFE := preload("res://scripts/caos_facade_life.gd")
const SIGNS := preload("res://scripts/caos_signs.gd")

const SIGN_Y := 3.62
const SIGN_OUT := 0.16
const SIGN_MARGIN := 0.35
const BLADE_Y := 3.55
const BLADE_SIZE := 0.72
const PIER := Vector3(0.42, 4.34, 0.16)
## Rètols sota la primera galeria dels blocs populars.
const SMALL_SIGN_Y := 2.90
const SMALL_MARGIN := 0.40
## [mida, alçada, separació de la paret]
const SMALL_BLADE := Vector3(0.52, 2.78, 0.46)
const DOOR := Color(0.23, 0.18, 0.13)
const DOOR_HEIGHT := 2.45


## Botigues d'un tram. `shops` són textos de `caos_signs.gd`; "" deixa la cel·la
## sense rètol i "portal" hi posa la porta de l'edifici.
static func build(node: Node3D, mesh, face, look: Dictionary, pier_height := PIER.y) -> void:
	var cells: int = FACE.cells_for(face.length, look.get("base", &"botiga"))
	var step: float = face.length / cells
	var shops: Array = look.get("shops", [])
	for c in cells + 1:
		face.box(mesh, &"formigo", clampf(step * c, PIER.x * 0.5 + 0.02, face.length - PIER.x * 0.5 - 0.02), pier_height * 0.5 - 0.05,
			0.07, Vector3(PIER.x, pier_height + 0.10, PIER.z), look.get("pier", Color(0.42, 0.40, 0.37)))
	for c in mini(cells, shops.size()):
		var text := String(shops[c])
		var u := step * (c + 0.5)
		if text == "portal":
			doorway(mesh, face, u, 1.7, look["parapet"])
		elif SIGNS.is_blade(text):
			SIGNS.blade(node, mesh, text, face.at(step * c, BLADE_Y, 0.68), face.basis, BLADE_SIZE)
		elif not text.is_empty():
			SIGNS.place(node, mesh, text, face.at(u, SIGN_Y, SIGN_OUT), face.basis, step - SIGN_MARGIN)
			if (c + shops.size()) % 3 == 0:
				LIFE.awning(mesh, face, u, SIGN_Y - 0.45, 0.02, step - 0.7, 1.15, look["awning"], true)


## Comerços als baixos d'un bloc popular: rètol curt sota la galeria. `queue` es
## va buidant, i cada nom surt un sol cop encara que l'edifici tingui diversos cossos.
static func small_shops(node: Node3D, mesh, face, queue: Array, taken: Array) -> void:
	var cells: int = FACE.cells_for(face.length, &"local")
	var step: float = face.length / cells
	for c in cells:
		if queue.is_empty():
			return
		if c in taken:
			continue
		var text := String(queue.pop_front())
		if SIGNS.is_blade(text):
			SIGNS.blade(node, mesh, text, face.at(step * c, SMALL_BLADE.y, SMALL_BLADE.z), face.basis, SMALL_BLADE.x)
			if not queue.is_empty():
				text = String(queue.pop_front())
		if not text.is_empty():
			SIGNS.place(node, mesh, text, face.at(step * (c + 0.5), SMALL_SIGN_Y, 0.07), face.basis, step - SMALL_MARGIN)


## Portal: marc de marbre, porta de ferro i vidre, graó i porter automàtic.
static func doorway(mesh, face, u: float, width: float, surround: Color) -> void:
	var half := width * 0.5
	for s: float in [-1.0, 1.0]:
		face.box(mesh, &"obra", u + s * (half + 0.14), DOOR_HEIGHT * 0.5 + 0.05, 0.09, Vector3(0.28, DOOR_HEIGHT + 0.30, 0.22), surround.lightened(0.15))
	face.box(mesh, &"obra", u, DOOR_HEIGHT + 0.32, 0.12, Vector3(width + 0.70, 0.26, 0.30), surround.lightened(0.15))
	face.box(mesh, &"obra", u, DOOR_HEIGHT * 0.5 + 0.10, 0.02, Vector3(width, DOOR_HEIGHT + 0.18, 0.06), DOOR.darkened(0.5))
	for s: float in [-1.0, 1.0]:
		var c := u + s * half * 0.5
		var w := half - 0.03
		face.box(mesh, &"vidre", c, DOOR_HEIGHT * 0.5 + 0.35, 0.07, Vector3(w - 0.10, DOOR_HEIGHT - 0.85, 0.02), Color.WHITE)
		for e: float in [-1.0, 1.0]:
			face.box(mesh, &"metall", c + e * (w * 0.5 - 0.04), DOOR_HEIGHT * 0.5 + 0.08, 0.075, Vector3(0.08, DOOR_HEIGHT, 0.05), DOOR)
		for v: Array in [[0.32, 0.50], [DOOR_HEIGHT - 0.02, 0.12], [1.45, 0.05], [1.85, 0.05]]:
			face.box(mesh, &"metall", c, float(v[0]), 0.077, Vector3(w - 0.02, float(v[1]), 0.045), DOOR)
		face.box(mesh, &"metall", u + s * 0.08, 1.15, 0.13, Vector3(0.03, 0.34, 0.05), LIFE.ALUMINIUM)
	face.box(mesh, &"metall", u + half + 0.14, 1.42, 0.215, Vector3(0.13, 0.30, 0.03), LIFE.ALUMINIUM)
	face.box(mesh, &"formigo", u, 0.03, 0.24, Vector3(width + 0.5, 0.20, 0.46), Color(0.48, 0.46, 0.42))

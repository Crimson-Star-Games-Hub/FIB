extends RefCounted
## Façanes de l'**avinguda** (anys seixanta i setanta) i dels edificis **vells**.
## Els balcons segueixen la graella de finestres: mai no cauen davant d'un pilar.

const FACE := preload("res://scripts/caos_facade_face.gd")
const LIFE := preload("res://scripts/caos_facade_life.gd")

const DEPTH := 1.05
const SLAB := 0.18
const RAIL := 1.0
const CANOPY_DEPTH := 1.5
const CORNICE := 0.55
const SMALL_DEPTH := 0.60
const AWNING_SHARE := 0.34
const AIRCON_SHARE := 0.16
const POTS_SHARE := 0.12
const TRIM := Color(0.66, 0.63, 0.56)


static func build(mesh, face, look: Dictionary, rng: RandomNumberGenerator, first: float, floor_h: float,
		floors: int) -> void:
	var cells: int = FACE.cells_for(face.length, look["style"])
	var step: float = face.length / cells
	# Marquesina correguda damunt de les botigues.
	face.box(mesh, &"formigo", face.length * 0.5, first - 0.14, CANOPY_DEPTH * 0.5 - 0.02,
		Vector3(face.length - 0.08, 0.26, CANOPY_DEPTH), look.get("trim", TRIM))
	face.box(mesh, &"metall", face.length * 0.5, first - 0.14, CANOPY_DEPTH - 0.005,
		Vector3(face.length - 0.10, 0.32, 0.05), LIFE.ALUMINIUM.darkened(0.25))
	for f in floors:
		var y := first + floor_h * f
		match look.get("balcony", &"parelles"):
			&"corregut":
				_balcony(mesh, face, look, rng, face.length * 0.5, y, face.length - 0.10, step, 0, floor_h)
			&"parelles":
				# La porta és a les cel·les parells: balcó de dues cel·les, una sí i una no.
				var c := posmod(floori(look["seed"] * 97.0), 2)
				while c < cells:
					var wide := 2 if c + 1 < cells and (c / 2 + f) % 3 != 2 else 1
					_balcony(mesh, face, look, rng, step * (c + wide * 0.5), y, step * wide - 0.25, step, f, floor_h)
					c += 2
			&"cinta":
				for c in cells + 1:
					face.box(mesh, &"obra", clampf(step * c, 0.12, face.length - 0.12), y + floor_h * 0.5, 0.08,
						Vector3(0.20, floor_h - 0.002, 0.20), look.get("trim", TRIM))
				face.box(mesh, &"obra", face.length * 0.5, y + 0.967, 0.06, Vector3(face.length - 0.05, 0.08, 0.26), look.get("trim", TRIM))
				if rng.randf() < 0.5:
					LIFE.aircon(mesh, face, step * (rng.randi() % cells + 0.5), y + 0.45, 0.02)
	face.box(mesh, &"obra", face.length * 0.5, face.top - 0.30, CORNICE * 0.5 - 0.03,
		Vector3(face.length - 0.04, 0.42, CORNICE), look.get("trim", TRIM))


static func _balcony(mesh, face, look: Dictionary, rng: RandomNumberGenerator, u: float, y: float,
		width: float, step: float, level: int, floor_h: float) -> void:
	face.box(mesh, &"formigo", u, y - SLAB * 0.5 + 0.02, DEPTH * 0.5 - 0.02, Vector3(width, SLAB, DEPTH), look.get("trim", TRIM))
	var y0 := y + 0.02
	var bays := maxi(1, roundi(width / step))
	var bay := width / bays
	match look.get("rail", &"obra"):
		&"obra":
			face.box(mesh, &"obra", u, y0 + 0.42, DEPTH - 0.10, Vector3(width, 0.84, 0.12), look["parapet"])
			face.box(mesh, &"metall", u, y0 + RAIL, DEPTH - 0.10, Vector3(width, 0.05, 0.06), LIFE.ALUMINIUM)
			for i in bays + 1:
				face.box(mesh, &"metall", clampf(u - width * 0.5 + bay * i, u - width * 0.5 + 0.05, u + width * 0.5 - 0.05),
					y0 + 0.92, DEPTH - 0.10, Vector3(0.04, 0.16, 0.04), LIFE.ALUMINIUM, true)
		&"barrots":
			LIFE.bars(mesh, face, u, y0, DEPTH - 0.08, width, RAIL, LIFE.IRON)
		&"vidre":
			face.box(mesh, &"vidre", u, y0 + 0.48, DEPTH - 0.08, Vector3(width - 0.04, 0.80, 0.02), Color.WHITE)
			face.box(mesh, &"metall", u, y0 + 0.93, DEPTH - 0.08, Vector3(width, 0.06, 0.07), LIFE.ALUMINIUM)
			for i in bays * 2 + 1:
				face.box(mesh, &"metall", clampf(u - width * 0.5 + bay * 0.5 * i, u - width * 0.5 + 0.03, u + width * 0.5 - 0.03),
					y0 + 0.46, DEPTH - 0.08, Vector3(0.05, 0.92, 0.05), LIFE.ALUMINIUM, true)
	for s: float in [-1.0, 1.0]:
		face.box(mesh, &"obra", u + s * (width * 0.5 - 0.05), y0 + 0.47, DEPTH * 0.5 - 0.10,
			Vector3(0.09, 0.93, DEPTH - 0.18), look["parapet"])
	for i in bays:
		var at := u - width * 0.5 + bay * (i + 0.5)
		if i > 0 and i % 2 == 0:
			face.box(mesh, &"obra", at - bay * 0.5, y0 + (floor_h - SLAB) * 0.5, DEPTH * 0.42,
				Vector3(0.08, floor_h - SLAB - 0.03, DEPTH * 0.88), look["parapet"])
		if rng.randf() < AWNING_SHARE:
			LIFE.awning(mesh, face, at, y0 + floor_h - SLAB - 0.10, 0.10 if level < 0 else DEPTH * 0.45, bay - 0.30, 1.05,
				look["awning"], look.get("stripes", false))
		if rng.randf() < AIRCON_SHARE:
			LIFE.aircon(mesh, face, at + 0.25 * bay, y0 + 2.35, 0.0)
		if rng.randf() < POTS_SHARE:
			LIFE.pots(mesh, face, at - 0.5, y0 + 0.0, DEPTH - 0.30, rng)


## Edifici vell: emmarcats, guardapols, balcons de ferro i cornisa amb mènsules.
static func build_historic(mesh, face, look: Dictionary, rng: RandomNumberGenerator, first: float,
		floor_h: float, floors: int, style: Dictionary) -> void:
	var cells: int = FACE.cells_for(face.length, look["style"])
	var step: float = face.length / cells
	var half := float(style["opening"][1]) * 0.5
	var head := float(style["opening"][2]) + float(style["opening"][3])
	var stone: Color = look.get("trim", TRIM)
	for f in floors + 1:
		var y := first + floor_h * (f - 1)
		face.box(mesh, &"obra", face.length * 0.5, y - 0.02, 0.07, Vector3(face.length - 0.03, 0.22, 0.20), stone)
		for c in cells:
			var u := step * (c + 0.5)
			for s: float in [-1.0, 1.0]:
				face.box(mesh, &"obra", u + s * (half + 0.10), y + 0.10 + head * 0.5, 0.04, Vector3(0.20, head - 0.02, 0.14), stone)
			face.box(mesh, &"obra", u, y + head + 0.13, 0.06, Vector3(half * 2.0 + 0.52, 0.24, 0.18), stone)
			face.box(mesh, &"obra", u, y + head + 0.29, 0.12, Vector3(half * 2.0 + 0.70, 0.09, 0.32), stone)
			face.box(mesh, &"obra", u, y + 0.03, SMALL_DEPTH * 0.5, Vector3(half * 2.0 + 0.62, 0.13, SMALL_DEPTH), stone)
			LIFE.bars(mesh, face, u, y + 0.10, SMALL_DEPTH - 0.06, half * 2.0 + 0.52, 0.98, LIFE.IRON)
			for s: float in [-1.0, 1.0]:
				face.box(mesh, &"metall", u + s * (half + 0.26), y + 1.05, SMALL_DEPTH * 0.5 - 0.03, Vector3(0.03, 0.04, SMALL_DEPTH - 0.06), LIFE.IRON)
				face.box(mesh, &"metall", u + s * (half + 0.26), y + 0.60, SMALL_DEPTH * 0.5, Vector3(0.018, 0.90, 0.018), LIFE.IRON, true)
			if rng.randf() < 0.3:
				LIFE.pots(mesh, face, u - 0.4, y + 0.10, SMALL_DEPTH - 0.22, rng)
	face.box(mesh, &"obra", face.length * 0.5, face.top - 0.16, 0.34, Vector3(face.length + 0.30, 0.20, 0.76), stone)
	face.box(mesh, &"obra", face.length * 0.5, face.top - 0.36, 0.20, Vector3(face.length + 0.10, 0.22, 0.44), stone)
	for i in int(face.length / 0.62):
		face.box(mesh, &"obra", 0.35 + 0.62 * i, face.top - 0.56, 0.18, Vector3(0.16, 0.22, 0.32), stone)

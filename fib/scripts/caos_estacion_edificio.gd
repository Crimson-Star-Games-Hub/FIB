extends RefCounted
## **Edifici de La Estación 2.0**: façana ocre de dues plantes amb emmarcats blancs,
## balustrada i frontó amb rellotge, com l'estació del Carmen. Dues ales i, al mig,
## el pas cobert amb taulells. El vestíbul és a `caos_estacion_vestibul.gd`; aquí hi
## ha també la tanca nord amb el trigger de tornada a l'Ensanche.

const EXIT_TRIGGER_SCRIPT := preload("res://scripts/scene_exit_trigger.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const STONE := preload("res://scripts/caos_stonework.gd")
const SIGNS := preload("res://scripts/caos_signs.gd")
const PALACES := preload("res://scripts/caos_casco_palaces.gd")
const HALL := preload("res://scripts/caos_estacion_vestibul.gd")

## Ales: de `WING_X.x` a `WING_X.y` a banda i banda del pas.
const WING_X := Vector2(6.0, 26.0)
const NORTH_Z := -33.0
const SOUTH_Z := -23.0
const WING_TOP := 9.0
const BAYS := 5
const BALUSTRADE := 1.0
## Cos central: sobresurt de les ales i té un arc a cada banda.
const CORE_HALF := 6.45
const CORE_OUT := 0.36
const CORE_TOP := 11.4
const PIER_DEEP := 1.1
const ARCH := Vector3(9.0, 6.9, 2.6)
const CLOCK_Y := 13.25
const CLOCK_RADIUS := 1.12
## Hora en què es va aturar.
const STOPPED := Vector2(8.0, 17.0)

const NORTH_WALL_Z := -41.0
const FENCE_X := Vector2(4.6, 44.0)
const FENCE_LOW := 1.15
const FENCE_TOP := 3.05
const PIER_EVERY := 4.9
const EXIT_TRIGGER_Z := -42.5
const EXIT_ARRIVAL := &"caos_ensanche_from_estacion"

const OCHRE := Color(0.78, 0.57, 0.29)
const TRIM := Color(0.84, 0.80, 0.70)
const GREY_STONE := Color(0.58, 0.54, 0.46)
const WOOD := Color(0.21, 0.33, 0.26)
const IRON := Color(0.13, 0.17, 0.15)
const DARK := Color(0.08, 0.08, 0.08)
const DECK := Color(0.44, 0.41, 0.36)

## Rètol de cada porta: [nord ponent, nord llevant, sud ponent, sud llevant], dues per ala.
const DOOR_SIGNS := {
	"n-": ["CONSIGNA", "FACTURACIÓN DE EQUIPAJES"], "n+": ["Quiosco Levante", "PAQUETERÍA EXPRÉS"],
	"s-": ["JEFE DE ESTACIÓN", "SALA DE ESPERA"], "s+": ["CANTINA", ""],
}

var _b


func _init(builder) -> void:
	_b = builder


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "EdificioEstacion"
	parent.add_child(root)
	for side: float in [-1.0, 1.0]:
		_wing(root, side)
	_core(root)
	HALL.new(_b).build(root)
	_north_fence(root)
	_exit(root)


func _wing(root: Node3D, side: float) -> void:
	var node := Node3D.new()
	node.name = "AlaPonent" if side < 0.0 else "AlaLlevant"
	root.add_child(node)
	var size := Vector3(WING_X.y - WING_X.x, WING_TOP, SOUTH_Z - NORTH_Z)
	var center := Vector3(side * (WING_X.x + WING_X.y) * 0.5, WING_TOP * 0.5, (NORTH_Z + SOUTH_Z) * 0.5)
	var mesh = MESH.new(node, "Ala", MATERIALS.pieces())
	var half := size.x * 0.5
	for normal: Vector3 in [Vector3.FORWARD, Vector3.BACK]:
		var south := normal.z > 0.0
		var f := STONE.frame(Vector3(center.x, 0.0, SOUTH_Z if south else NORTH_Z), normal)
		STONE.wall(mesh, f, -half, half, -0.06, WING_TOP, &"mitgera", OCHRE, 0.34)
		_front(node, mesh, f, half, DOOR_SIGNS[("s" if south else "n") + ("-" if side < 0.0 else "+")], south, side)
	# Testera: tres finestres per planta.
	var end := STONE.frame(Vector3(side * WING_X.y, 0.0, center.z), Vector3(side, 0.0, 0.0))
	var deep := size.z * 0.5
	STONE.wall(mesh, end, -deep, deep, -0.06, WING_TOP, &"mitgera", OCHRE, 0.52)
	for i in 3:
		var x := (i - 1.0) * 3.1
		_low_window(mesh, end, x)
		_high_window(mesh, end, x, i == 1)
	_mouldings(mesh, end, deep - 0.012, [[-deep + 0.012, deep - 0.012]])
	var a := Vector3(center.x - half, WING_TOP, center.z + deep)
	mesh.quad(&"pell", a, a + Vector3(size.x, 0, 0), a + Vector3(size.x, 0, -size.z), a + Vector3(0, 0, -size.z), DECK,
		Vector2.ZERO, Vector2.ONE, Vector2(float(MATERIALS.style_index(&"coberta")), 4.0))
	mesh.commit()
	_b.add_collision_box(node, size, center, 0.0, "ColisioAlaEstacion")


func _front(node: Node3D, mesh, f: Transform3D, half: float, names: Array, platform: bool, side: float) -> void:
	var step := half * 2.0 / BAYS
	var doors: Array[float] = []
	for i in BAYS:
		var x := (i - (BAYS - 1) * 0.5) * step
		if i % 2 == 1:
			doors.append(x)
			_door(mesh, f, x, platform)
		else:
			_low_window(mesh, f, x)
		_high_window(mesh, f, x, (i + int(platform)) % 3 != 1)
	for i in BAYS + 1:
		var x := clampf((i - BAYS * 0.5) * step, -half + 0.30, half - 0.30)
		PALACES.pilaster(mesh, f, x, 0.95, 4.78, 0.46, 0.17, TRIM)
		PALACES.pilaster(mesh, f, x, 5.05, 8.55, 0.42, 0.15, TRIM)
	_mouldings(mesh, f, half + 0.15, [[-half - 0.12, doors[0] - 1.18], [doors[0] + 1.18, doors[1] - 1.18], [doors[1] + 1.18, half + 0.12]])
	_balustrade(mesh, f, half, step)
	for k in 2:
		if not String(names[k]).is_empty():
			SIGNS.place(node, mesh, names[k], f * Vector3(doors[k], 4.50, 0.12), f.basis, 2.05, 0.06)
	if platform and side > 0.0:
		SIGNS.blade(node, mesh, "BAR LA VÍA", f * Vector3(doors[0] - 2.0, 3.35, 0.78), f.basis, 0.74)


## Sòcol (per trams, perquè les portes arribin a terra), imposta i cornisa.
func _mouldings(mesh, f: Transform3D, reach: float, plinth: Array) -> void:
	for part: Array in plinth:
		STONE.sweep(mesh, &"obra", f, STONE.straight(part[0], part[1]), -0.05, STONE.band(1.0, 0.16), GREY_STONE)
	STONE.sweep(mesh, &"obra", f, STONE.straight(-reach, reach), 4.76, STONE.cornice(0.34, 0.28), TRIM)
	STONE.sweep(mesh, &"obra", f, STONE.straight(-reach - 0.02, reach + 0.02), 8.50, STONE.cornice(0.62, 0.52), TRIM)


func _low_window(mesh, f: Transform3D, x: float) -> void:
	STONE.window(mesh, f, STONE.opening(x, 1.50, 1.30, 2.75, 0.75), 0.0, TRIM, WOOD)
	PALACES.grille(mesh, f, x, 1.34, 3.40, 1.38, 0.19)


func _high_window(mesh, f: Transform3D, x: float, shutter: bool) -> void:
	STONE.window(mesh, f, STONE.opening(x, 1.20, 5.60, 2.20, 0.16, 8), 0.0, TRIM, WOOD, WOOD.lightened(0.06) if shutter else Color.TRANSPARENT)
	STONE.box(mesh, &"obra", f, Vector3(x, 8.16, 0.10), Vector3(0.34, 0.42, 0.28), TRIM)


## Porta de dos batents amb muntant d'arc. A l'andana, algunes són mig obertes.
func _door(mesh, f: Transform3D, x: float, ajar: bool) -> void:
	var path := STONE.opening(x, 1.80, 0.05, 4.00, 0.90)
	STONE.fill(mesh, &"obra", f, path, 0.02, DARK)
	STONE.trail(mesh, &"obra", f, path, 0.24, -0.06, 0.20, TRIM)
	STONE.box(mesh, &"obra", f, Vector3(x, 4.08, 0.12), Vector3(0.30, 0.46, 0.30), TRIM)
	STONE.box(mesh, &"metall", f, Vector3(x, 2.98, 0.07), Vector3(1.78, 0.14, 0.12), WOOD)
	for k in 5:
		var a := PI * (k + 1) / 6.0
		mesh.rod(&"metall", f * Vector3(x, 3.05, 0.07), f * Vector3(x - cos(a) * 0.88, 3.05 + sin(a) * 0.92, 0.07), 0.022, WOOD, 4)
	for s: float in [-1.0, 1.0]:
		var turn := f.basis * Basis(Vector3.UP, (-s * 0.55) if ajar and s > 0.0 else 0.0)
		var hinge := f * Vector3(x + s * 0.88, 0.0, 0.07)
		var at := func(u: float, y: float, out: float) -> Vector3: return hinge + turn * Vector3(-s * u, y, out)
		mesh.box(&"metall", at.call(0.43, 1.48, 0.0), Vector3(0.85, 2.86, 0.06), WOOD, turn)
		mesh.box(&"vidre", at.call(0.43, 2.05, 0.035), Vector3(0.58, 1.30, 0.02), Color.WHITE, turn)
		mesh.box(&"metall", at.call(0.43, 0.70, 0.04), Vector3(0.60, 0.86, 0.04), WOOD.lightened(0.07), turn)
		mesh.box(&"llauto", at.call(0.79, 1.30, 0.06), Vector3(0.04, 0.34, 0.06), Color.WHITE, turn)
	STONE.box(mesh, &"formigo", f, Vector3(x, 0.02, 0.26), Vector3(2.2, 0.16, 0.56), GREY_STONE)


func _balustrade(mesh, f: Transform3D, half: float, step: float) -> void:
	var y := WING_TOP + 0.10
	STONE.box(mesh, &"obra", f, Vector3(0.0, y + 0.06, 0.02), Vector3(half * 2.0 - 0.02, 0.16, 0.34), TRIM)
	STONE.box(mesh, &"obra", f, Vector3(0.0, y + BALUSTRADE - 0.07, 0.02), Vector3(half * 2.0 - 0.02, 0.15, 0.36), TRIM)
	for i in BAYS + 1:
		var x := clampf((i - BAYS * 0.5) * step, -half + 0.30, half - 0.30)
		STONE.box(mesh, &"obra", f, Vector3(x, y + 0.5, 0.02), Vector3(0.50, 1.02, 0.46), TRIM)
		STONE.box(mesh, &"obra", f, Vector3(x, y + 1.06, 0.02), Vector3(0.64, 0.12, 0.60), TRIM)
		if i % 2 == 0:
			STONE.lathe(mesh, &"obra", f * Vector3(x, y + 1.12, 0.02), [[0.20, 0.0], [0.20, 0.10], [0.08, 0.20], [0.24, 0.52], [0.25, 0.66], [0.10, 0.84], [0.13, 0.90], [0.004, 1.04]], TRIM, 10)
		if i == BAYS:
			continue
		var next := clampf((i + 1 - BAYS * 0.5) * step, -half + 0.30, half - 0.30)
		var count := 9
		for k in count:
			# Falten uns quants balustres.
			if (i * 5 + k * 3) % 13 == 4:
				continue
			STONE.lathe(mesh, &"obra", f * Vector3(lerpf(x + 0.42, next - 0.42, (k + 0.5) / count), y + 0.14, 0.02), [[0.08, 0.0], [0.045, 0.10], [0.105, 0.30], [0.045, 0.58], [0.08, 0.72]], TRIM, 6)


func _core(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "CosCentral"
	root.add_child(node)
	var mesh = MESH.new(node, "Centre", MATERIALS.pieces())
	var arch := STONE.opening(0.0, ARCH.x, 0.0, ARCH.y, ARCH.z, 18)
	arch[0].y = -0.06
	arch[-1].y = -0.06
	for normal: Vector3 in [Vector3.FORWARD, Vector3.BACK]:
		var z := (SOUTH_Z + CORE_OUT) if normal.z > 0.0 else (NORTH_Z - CORE_OUT)
		var f := STONE.frame(Vector3(0.0, 0.0, z), normal)
		STONE.pierced_wall(mesh, f, -CORE_HALF, CORE_HALF, -0.06, CORE_TOP, arch, &"mitgera", OCHRE, PIER_DEEP, TRIM.darkened(0.12), 0.20)
		_core_front(node, mesh, f, arch)
		_b.add_sign("ESTACIÓN", f * Vector3(0.0, 9.35, 0.05), 0.0 if normal.z > 0.0 else 180.0, 62, Color(0.92, 0.88, 0.74), node)
		for s: float in [-1.0, 1.0]:
			_b.add_collision_box(node, Vector3(1.5, 7.3, PIER_DEEP), f * Vector3(s * 5.25, 3.65, -PIER_DEEP * 0.5), 0.0, "ColisioPilarEstacion")
	# Costats per damunt de les ales, i els dos retorns que en sobresurten.
	var deep := (SOUTH_Z - NORTH_Z) * 0.5 + CORE_OUT
	for s: float in [-1.0, 1.0]:
		var f := STONE.frame(Vector3(s * CORE_HALF, 0.0, (NORTH_Z + SOUTH_Z) * 0.5), Vector3(s, 0.0, 0.0))
		STONE.wall(mesh, f, -deep, deep, -0.06, CORE_TOP, &"mitgera", OCHRE, 0.66)
		STONE.sweep(mesh, &"obra", f, STONE.straight(-deep + 0.012, deep - 0.012), 10.70, STONE.cornice(0.74, 0.60), TRIM)
	STONE.box(mesh, &"formigo", Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, (NORTH_Z + SOUTH_Z) * 0.5)), Vector3(0.0, CORE_TOP - 0.035, 0.0), Vector3(CORE_HALF * 2.0 - 0.1, 0.12, deep * 2.0 - 0.1), DECK)
	mesh.commit()


func _core_front(node: Node3D, mesh, f: Transform3D, arch: Array) -> void:
	STONE.trail(mesh, &"obra", f, arch, 0.42, -0.14, 0.16, TRIM)
	STONE.trail(mesh, &"obra", f, STONE.opening(0.0, ARCH.x + 0.84, 0.0, ARCH.y + 0.42, ARCH.z + 0.26, 18), 0.12, -0.08, 0.24, TRIM)
	STONE.box(mesh, &"obra", f, Vector3(0.0, ARCH.y + 0.24, 0.20), Vector3(0.66, 1.0, 0.46), TRIM)
	for s: float in [-1.0, 1.0]:
		STONE.box(mesh, &"obra", f, Vector3(s * 5.92, 0.50, 0.34), Vector3(0.94, 1.14, 0.76), GREY_STONE)
		STONE.column(mesh, f * Vector3(s * 5.92, 1.05, 0.36), 6.35, 0.27, TRIM, f.basis)
		STONE.box(mesh, &"obra", f, Vector3(s * 5.98, 9.35, 0.08), Vector3(0.60, 2.70, 0.30), TRIM)
	STONE.sweep(mesh, &"obra", f, STONE.straight(-CORE_HALF - 0.05, CORE_HALF + 0.05, 0.16), 7.40, STONE.cornice(0.58, 0.66), TRIM)
	STONE.sweep(mesh, &"obra", f, STONE.straight(-CORE_HALF - 0.10, CORE_HALF + 0.10), 10.66, STONE.cornice(0.80, 0.70), TRIM)
	for s: float in [-1.0, 1.0]:
		STONE.window(mesh, f, STONE.opening(s * 3.75, 1.15, 8.35, 1.95, 0.57), 0.0, TRIM, WOOD)
		# Aletes i gerros a banda i banda del frontó.
		var wing: Array = []
		for i in 9:
			var t := i / 8.0
			wing.append(Vector3(s * lerpf(5.75, 3.15, t), 11.46 + 2.1 * t * t, 0.0))
		if s > 0.0:
			wing.reverse()
		STONE.trail(mesh, &"obra", f, wing, 0.24, -0.62, 0.02, TRIM)
		var low := wing.duplicate()
		STONE.fill(mesh, &"obra", f, [Vector3(low[0].x, 11.30, 0.0)] + low + [Vector3(low[-1].x, 11.30, 0.0)], -0.10, OCHRE)
		STONE.lathe(mesh, &"obra", f * Vector3(s * 5.95, 11.46, -0.30), [[0.30, 0.0], [0.30, 0.16], [0.12, 0.30], [0.34, 0.76], [0.34, 0.92], [0.12, 1.16], [0.004, 1.44]], TRIM, 12)
	# Frontó amb el rellotge.
	var gable := STONE.opening(0.0, 6.3, 11.40, 3.95, 1.75, 18)
	STONE.fill(mesh, &"obra", f, gable, 0.0, OCHRE)
	STONE.trail(mesh, &"obra", f, gable, 0.30, -0.75, 0.30, TRIM)
	var back := STONE.frame(f * Vector3(0.0, 0.0, -0.70), -f.basis.z)
	STONE.fill(mesh, &"obra", back, gable, 0.0, OCHRE.darkened(0.15))
	clock(mesh, f * Vector3(0.0, CLOCK_Y, 0.0), f.basis, CLOCK_RADIUS)
	mesh.rod(&"metall", f * Vector3(0.0, 15.4, -0.35), f * Vector3(0.0, 19.2, -0.35), 0.045, IRON, 6)
	STONE.lathe(mesh, &"llauto", f * Vector3(0.0, 19.2, -0.35), [[0.02, 0.0], [0.11, 0.10], [0.004, 0.22]], Color.WHITE, 8)


## Rellotge aturat: cèrcol, esfera, dotze marques i dues agulles.
static func clock(mesh, c: Vector3, basis: Basis, r: float) -> void:
	var n := basis.z
	STONE.spin(mesh, &"obra", c, n, [[r * 1.18, -0.05], [r * 1.18, r * 0.16], [r * 1.02, r * 0.20], [r, 0.04]], TRIM, 28)
	STONE.spin(mesh, &"obra", c, n, [[r * 1.01, 0.04], [0.002, 0.041]], Color(0.80, 0.77, 0.66), 28)
	for i in 12:
		var a := TAU * i / 12.0
		var turn := basis * Basis(Vector3.BACK, -a)
		mesh.box(&"metall", c + turn.y * r * 0.82 + n * 0.045, Vector3(r * (0.09 if i % 3 == 0 else 0.05), r * 0.20, 0.02), DARK, turn)
	for hand: Array in [[TAU * (STOPPED.x + STOPPED.y / 60.0) / 12.0, 0.52, 0.10], [TAU * STOPPED.y / 60.0, 0.80, 0.07]]:
		var turn := basis * Basis(Vector3.BACK, -float(hand[0]))
		mesh.box(&"metall", c + turn.y * r * (float(hand[1]) * 0.5 - 0.06) + n * (0.070 - float(hand[2]) * 0.1), Vector3(r * float(hand[2]), r * float(hand[1]), 0.015), DARK, turn)
	STONE.spin(mesh, &"metall", c, n, [[r * 0.08, 0.04], [r * 0.06, 0.09], [0.002, 0.092]], DARK, 10)


## Tanca del pati de viatgers: muret, pilars i reixa de ferro amb punxes.
func _north_fence(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "TancaNord"
	root.add_child(node)
	var mesh = MESH.new(node, "Tanca", MATERIALS.pieces())
	var z := NORTH_WALL_Z
	for side: float in [-1.0, 1.0]:
		var width := FENCE_X.y - FENCE_X.x
		var cx := (FENCE_X.x + FENCE_X.y) * 0.5 * side
		for n: Vector3 in [Vector3.FORWARD, Vector3.BACK]:
			STONE.wall(mesh, STONE.frame(Vector3(cx, 0.0, z) + n * 0.22, n), -width * 0.5, width * 0.5, -0.06, FENCE_LOW, &"mitgera", OCHRE.darkened(0.08), 0.58)
		mesh.box(&"obra", Vector3(cx, FENCE_LOW + 0.05, z), Vector3(width, 0.16, 0.58), GREY_STONE)
		mesh.box(&"obra", Vector3(cx, 0.12, z), Vector3(width, 0.36, 0.52), GREY_STONE)
		var spans := roundi(width / PIER_EVERY)
		for i in spans + 1:
			var x := side * (FENCE_X.x + width * i / spans)
			var gate := i == 0
			var h := 4.3 if gate else FENCE_TOP + 0.10
			var w := 1.0 if gate else 0.56
			mesh.box(&"obra", Vector3(x, h * 0.5 - 0.04, z), Vector3(w, h, w), TRIM.darkened(0.06))
			mesh.box(&"obra", Vector3(x, 0.40, z), Vector3(w + 0.18, 0.96, w + 0.18), GREY_STONE)
			mesh.box(&"obra", Vector3(x, h + 0.02, z), Vector3(w + 0.26, 0.20, w + 0.26), TRIM)
			if gate:
				STONE.lathe(mesh, &"obra", Vector3(x, h + 0.10, z), [[0.30, 0.0], [0.14, 0.14], [0.42, 0.52], [0.40, 0.72], [0.004, 1.02]], TRIM, 12)
			if i == spans:
				continue
			var x1 := side * (FENCE_X.x + width * (i + 1) / spans)
			for y: float in [FENCE_LOW + 0.30, FENCE_TOP - 0.35]:
				mesh.box(&"metall", Vector3((x + x1) * 0.5, y, z), Vector3(absf(x1 - x), 0.05, 0.05), IRON)
			var bars := 26
			for k in range(1, bars):
				# Algun barrot arrencat.
				if (i * 11 + k * 7) % 37 == 0:
					continue
				var bx := lerpf(x, x1, float(k) / bars)
				mesh.box(&"metall", Vector3(bx, (FENCE_LOW + FENCE_TOP) * 0.5 + 0.05, z), Vector3(0.026, FENCE_TOP - FENCE_LOW - 0.12, 0.026), IRON, Basis.IDENTITY, true)
				mesh.cylinder(&"metall", Vector3(bx, FENCE_TOP - 0.03, z), 0.030, 0.15, IRON, 4, 0.002)
		# Full de la porta, oberta cap endins.
		var hinge := Vector3(side * (FENCE_X.x - 0.55), 0.0, z + 0.10)
		var turn := Basis(Vector3.UP, side * PI * 0.42)
		for k in 17:
			mesh.box(&"metall", hinge + turn * Vector3(-side * 0.13 * (k + 0.5), 1.60, 0.0), Vector3(0.026, 2.7, 0.026), IRON, turn, true)
		for y: float in [0.28, 1.25, 2.85]:
			mesh.box(&"metall", hinge + turn * Vector3(-side * 1.12, y, 0.0), Vector3(2.24, 0.06, 0.05), IRON, turn)
		_b.add_collision_box(node, Vector3(width, 3.1, 0.6), Vector3(cx, 1.55, z), 0.0, "ColisioTancaNordEstacion")
		_b.add_collision_box(node, Vector3(1.2, 4.7, 1.2), Vector3(side * FENCE_X.x, 2.35, z), 0.0, "ColisioPilarNordEstacion")
		SIGNS.place(node, mesh, "MURCIA DEL CARMEN" if side < 0.0 else "FERROCARRILES DE LEVANTE", Vector3(side * 9.5, 2.35, z + 0.10), Basis.IDENTITY, 3.6, 0.05)
	mesh.commit()


func _exit(root: Node3D) -> void:
	var trigger = EXIT_TRIGGER_SCRIPT.new()
	trigger.name = "SortidaElEnsanche"
	trigger.scene_path = SceneTransitionsScript.scene_path("caos_ensanche")
	trigger.transition_title = "EL ENSANCHE"
	trigger.arrival_id = EXIT_ARRIVAL
	trigger.size = Vector3(8.0, 4.0, 1.5)
	trigger.position = Vector3(0.0, 2.0, EXIT_TRIGGER_Z)
	root.add_child(trigger)

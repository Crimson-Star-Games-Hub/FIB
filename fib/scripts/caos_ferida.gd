extends RefCounted
## **Ferides dels edificis de Ciudad Caos**: el forat que hi va fer un obús, un incendi o un segle i mig
## d'aigua, amb els pisos a la vista i la runa al peu.
##
## La façana no es retalla: `caos_facade_ferida.gdshader` deixa de dibuixar el que cau dins d'un el·lipsoide amb la
## vora trencada, i `caos_facade_mesh.gd` hi treu els balcons i les baranes. Aquí es fa el que hi ha al
## darrere (forjats escantellats, envans, parets amb el color de cada pis, ferros) i la muntanya de runa.
##
## Les ferides de cada edifici són a `caos_ruina.gd`: [cara, lloc al llarg (0-1), cota, mig ample, mig alt, runa].

const RAW := Color(0.50, 0.48, 0.44)
const RUST := Color(0.34, 0.17, 0.09)
const PAPERS: Array[Color] = [Color(0.60, 0.52, 0.40), Color(0.40, 0.50, 0.47), Color(0.62, 0.45, 0.38), Color(0.55, 0.56, 0.50), Color(0.44, 0.42, 0.52)]
const DEPTH := 4.6
const SLAB := 0.26
## Ample de cada dent de la vora d'un forjat i fins on pot faltar.
const TOOTH := 0.75
const BITE := 1.5
const WALL := 0.14
const EDGE := 0.02
## Radi cap endins de l'edifici: més que el gruix de façana i menys que el fons de la sala.
const INWARD := 3.4
const HEAP := "MAT_KcRubblework"
const HEAP_STEP := 0.55
## Trossos damunt de la runa: [peça, quants per cada metre de radi, escala].
const DEBRIS := [["RV_RubbleLarge", 1.1, 1.3], ["RV_RubbleMedium", 1.8, 1.5], ["RV_BrickHeap", 0.9, 1.2], ["RV_SlabFallen", 0.7, 1.1],
	["RV_BeamsCrossed", 0.35, 1.1], ["RV_SteelBeamBent", 0.3, 1.1], ["RV_CrackWeeds", 1.2, 1.6]]
const LEFTOVERS: Array[String] = ["RV_FurniturePile", "RV_MattressRotten", "RV_ShelfCollapsed", "RV_TVBurst"]


## Passa una ferida de la taula a món: {"centre", "radis", "cara", "u"}.
static func situa(box: AABB, row: Array, face) -> Dictionary:
	var u: float = face.length * float(row[1])
	var radii := Vector3(row[3], row[4], INWARD)
	var along_x: bool = face.side in "ns"
	return {"centre": face.at(u, row[2]), "radis": radii if along_x else Vector3(INWARD, radii.y, radii.x), "cara": face, "u": u,
		"ample": float(row[3]), "alt": float(row[4]), "cota": float(row[2]), "runa": float(row[5]) if row.size() > 5 else 0.0, "box": box}


## Cert si un punt cau dins d'alguna de les ferides (sense la vora trencada del shader).
static func dins(wounds: Array, p: Vector3) -> bool:
	for w: Dictionary in wounds:
		if (((p - w["centre"]) as Vector3) / (w["radis"] as Vector3)).length_squared() < 1.0:
			return true
	return false


## L'interior que es veu pel forat. `floors` són les cotes de trepitjada, de baix a dalt, amb la coberta.
static func interior(mesh, wound: Dictionary, floors: Array, rng: RandomNumberGenerator) -> void:
	var face = wound["cara"]
	var half: float = wound["ample"] + 0.7
	var u0 := maxf(0.15, float(wound["u"]) - half)
	var u1 := minf(face.length - 0.15, float(wound["u"]) + half)
	var low: float = float(wound["cota"]) - float(wound["alt"]) - 0.5
	var high: float = float(wound["cota"]) + float(wound["alt"]) + 0.5
	for i in floors.size():
		var y: float = floors[i]
		var next: float = floors[i + 1] if i + 1 < floors.size() else y
		if next < low or y > high + 3.2:
			continue
		if i > 0:
			_slab(mesh, face, u0, u1, y, rng)
		if i + 1 >= floors.size():
			continue
		var paper := PAPERS[rng.randi() % PAPERS.size()]
		_room(mesh, face, u0, u1, y, next - SLAB, paper, rng)


static func _slab(mesh, face, u0: float, u1: float, y: float, rng: RandomNumberGenerator) -> void:
	var u := u0
	# Una llosa sí i una no, uns mil·límetres més avall i més curta: les vores no comparteixen cap pla.
	var odd := 0.0
	while u < u1 - 0.05:
		var w := minf(TOOTH * rng.randf_range(0.7, 1.4), u1 - u)
		var back := EDGE + BITE * pow(rng.randf(), 1.6)
		var deep := DEPTH - back - odd
		face.box(mesh, &"formigo", u + w * 0.5, y - SLAB * 0.5 - odd - rng.randf_range(0.0, 0.004), -back - deep * 0.5, Vector3(w + 0.004, SLAB, deep), RAW.darkened(rng.randf_range(0.0, 0.22)))
		for k in 2:
			var from: Vector3 = face.at(u + w * (0.25 + 0.5 * k), y - SLAB * 0.55, -back - 0.1)
			var tip: Vector3 = face.at(u + w * (0.25 + 0.5 * k) + rng.randf_range(-0.2, 0.2), y - SLAB * 0.5 - rng.randf_range(0.0, 0.55), -back + rng.randf_range(0.25, 0.85))
			mesh.rod(&"metall", from, tip, 0.012, RUST, 4)
		u += w
		odd = 0.007 - odd


## Parets d'un pis: la del fons, amb un forat de porta, i les dels costats; alguna ha caigut a mitges.
static func _room(mesh, face, u0: float, u1: float, y0: float, y1: float, paper: Color, rng: RandomNumberGenerator) -> void:
	var tall := y1 - y0
	var door := lerpf(u0 + 0.8, u1 - 0.8, rng.randf())
	var bare := RAW.darkened(0.25)
	var out := -DEPTH + WALL * 0.5
	for part: Array in [[u0, door - 0.45, y0, y1], [door + 0.45, u1, y0, y1], [door - 0.45, door + 0.45, y0 + 2.05, y1]]:
		if part[1] - part[0] > 0.05 and part[3] - part[2] > 0.05:
			face.box(mesh, &"obra", (part[0] + part[1]) * 0.5, (part[2] + part[3]) * 0.5, out, Vector3(part[1] - part[0], part[3] - part[2], WALL), paper)
	face.box(mesh, &"obra", door, y0 + 1.02, out - 0.5, Vector3(0.9, 2.05, 0.1), Color(0.03, 0.03, 0.03))
	# Sòcol i una franja de rajola trencada: és el que fa que es llegeixi com una casa.
	face.box(mesh, &"obra", (u0 + u1) * 0.5, y0 + 0.07, out + WALL * 0.5 + 0.007, Vector3(u1 - u0 - 0.3, 0.14, 0.034), paper.darkened(0.55))
	var walls := [u0 + WALL * 0.5, u1 - WALL * 0.5]
	if u1 - u0 > 5.0:
		walls.append(lerpf(u0, u1, rng.randf_range(0.35, 0.65)))
	for k in walls.size():
		var back := rng.randf_range(0.5, 1.4)
		var steps := 4
		for s in steps:
			# Vora esglaonada, com trenca un envà de maó.
			var d0: float = -DEPTH + WALL + (DEPTH - WALL - back) * s / steps
			var d1: float = -DEPTH + WALL + (DEPTH - WALL - back) * (s + 1) / steps
			var h := tall * (1.0 if s < 2 or k < 2 and rng.randf() < 0.5 else rng.randf_range(0.35, 0.85))
			face.box(mesh, &"obra", walls[k], y0 + h * 0.5, (d0 + d1) * 0.5, Vector3(WALL, h - 0.002 * s, d1 - d0), paper if s < 3 else bare)


## Mobles que hi han quedat, un pis sí i un no.
static func restes(node: Node3D, wound: Dictionary, floors: Array, rng: RandomNumberGenerator) -> void:
	var face = wound["cara"]
	for i in range(1, floors.size() - 1):
		var y: float = floors[i]
		if absf(y + 1.0 - float(wound["cota"])) > float(wound["alt"]) or rng.randf() < 0.35:
			continue
		var u := clampf(float(wound["u"]) + rng.randf_range(-0.5, 0.5) * float(wound["ample"]), 1.2, face.length - 1.2)
		ReservaAssets.spawn(node, LEFTOVERS[rng.randi() % LEFTOVERS.size()], face.at(u, y, -2.9), rng.randf() * 360.0)


## Muntanya de runa al peu de la ferida: s'hi pot pujar fins on deixa el pendent. Torna el rectangle que ocupa.
static func munt(node: Node3D, wound: Dictionary, rng: RandomNumberGenerator) -> Rect2:
	var radius: float = wound["runa"]
	if radius <= 0.0:
		return Rect2()
	var face = wound["cara"]
	var tall := radius * 0.62
	var half_u := maxf(radius, float(wound["ample"]) * 0.9)
	var noise := FastNoiseLite.new()
	noise.seed = rng.randi() % 9999
	noise.frequency = 0.45
	var nu := int(ceilf(half_u * 2.6 / HEAP_STEP))
	var nd := int(ceilf(radius * 1.3 / HEAP_STEP))
	var height := func(u: float, d: float) -> float:
		var r := Vector2(u / (half_u * 1.15), d / (radius * 1.15)).length()
		return tall * pow(maxf(0.0, 1.0 - r), 0.85) * (1.0 + 0.5 * noise.get_noise_2d(u * 1.7, d * 1.7)) - 0.06 * smoothstep(0.8, 1.0, r)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces := PackedVector3Array()
	for i in nu:
		for k in nd:
			var q: Array[Vector3] = []
			for c: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var u := -half_u * 1.3 + (i + c.x) * HEAP_STEP
				var d := (k + c.y) * HEAP_STEP
				var rough := Vector3(noise.get_noise_2d(u * 5.0, d * 5.0), 0.0, noise.get_noise_2d(u * 5.0 + 40.0, d * 5.0)) * 0.22
				if k + c.y == 0:
					rough = Vector3.ZERO
				q.append(face.at(float(wound["u"]) + u + rough.x, height.call(u, d), d + rough.z - 0.05))
			for p: Vector3 in [q[0], q[2], q[1], q[0], q[3], q[2]]:
				st.set_uv(Vector2(p.x + p.y, p.z))
				st.set_smooth_group(0)
				st.add_vertex(p)
				faces.append(p)
	st.index()
	st.generate_normals()
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = "Runa"
	mi.mesh = st.commit()
	mi.material_override = CityMaterialLibrary.get_material(HEAP)
	node.add_child(mi)
	var body := StaticBody3D.new()
	body.name = "ColisioRuna"
	var shape := CollisionShape3D.new()
	var tri := ConcavePolygonShape3D.new()
	tri.set_faces(faces)
	tri.backface_collision = true
	shape.shape = tri
	body.add_child(shape)
	node.add_child(body)
	for spec: Array in DEBRIS:
		var copies: Array = []
		for n in int(ceilf(float(spec[1]) * radius)):
			var u := rng.randf_range(-1.0, 1.0) * half_u
			var d := rng.randf_range(0.15, 1.0) * radius
			var size := float(spec[2]) * rng.randf_range(0.7, 1.15)
			var basis := Basis.from_euler(Vector3(rng.randf_range(-0.1, 0.1), rng.randf() * TAU, rng.randf_range(-0.1, 0.1))).scaled(Vector3.ONE * size)
			# Encastats al pendent: amb el centre just a la superfície, els
			# trossos plans (lloses, bigues) pontifiquen i semblen flotar.
			copies.append([Transform3D(basis, face.at(float(wound["u"]) + u, maxf(height.call(u, d), 0.0) - 0.12 - size * 0.22, d)), Color.WHITE])
		CiutatDesgast.multi(node, spec[0], copies)
	var a: Vector3 = face.at(float(wound["u"]) - half_u * 1.2, 0.0)
	var b: Vector3 = face.at(float(wound["u"]) + half_u * 1.2, 0.0, radius * 1.2)
	return Rect2(Vector2(a.x, a.z), Vector2.ZERO).expand(Vector2(b.x, b.z))

extends "res://scripts/caos_facade_kit.gd"
## Edificis **acabats** de Ciudad Caos 2.0: els mateixos volums i col·lisions que
## `caos_facade_kit.gd`, amb finestres, colors, balcons, botigues i terrats.
##
## Les mides surten de la fitxa de l'edifici i l'aspecte, d'una taula com la de
## `caos_ensanche_looks.gd`. Un districte passa de gris a acabat canviant
## `KIT.new(builder)` per `DETAIL.new(builder, LOOKS)`.

const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const FACE := preload("res://scripts/caos_facade_face.gd")
const POPULAR := preload("res://scripts/caos_relief_popular.gd")
const AVENUE := preload("res://scripts/caos_relief_avenue.gd")
const DECO := preload("res://scripts/caos_relief_deco.gd")
const CASCO := preload("res://scripts/caos_relief_casco.gd")
const SHOPS := preload("res://scripts/caos_shopfront.gd")
const RUINA := preload("res://scripts/caos_ruina.gd")
const FERIDA := preload("res://scripts/caos_ferida.gd")
const ROOF := preload("res://scripts/caos_roofscape.gd")

const ROOF_COLOR := Color(0.44, 0.41, 0.36)
const RAW := Color(0.56, 0.54, 0.49)
const FALLBACK := {"style": &"popular_mao", "wall": Color(0.6, 0.4, 0.3), "side": Color(0.7, 0.62, 0.48),
	"parapet": Color(0.68, 0.61, 0.48), "awning": Color(0.20, 0.36, 0.24)}
## Torrella de xamfrà: plantes que ocupa i radi.
const TURRET_FLOORS := 2
const TURRET_RADIUS := 1.45
const FOOT := 0.06
const MURAL_GAP := 0.012
## Alçada dels aparadors als baixos d'un bloc aixecat.
const PLINTH_SHOP := 4.6
## Estil dels baixos de cada família.
const BASES := {&"popular": &"baix_popular", &"avinguda": &"botiga", &"deco": &"deco_baix"}

var _looks: Dictionary
var _look: Dictionary = {}
var _mesh = null
var _mesh_node: Node3D = null
var _rng := RandomNumberGenerator.new()
var _bodies: Array[AABB] = []
## Cada edifici queda uns mil·límetres més amunt que l'anterior: les cornises de dos veïns de la mateixa
## alçada s'encreuen a la cantonada i, al mateix pla, parpellejarien.
const RISES := 17
const RISE_STEP := 0.0013
var _built := 0
var _wounds: Array = []
var _mats: Dictionary = {}


func _init(builder, looks: Dictionary) -> void:
	super(builder)
	_looks = looks


func build(parent: Node3D, spec: Dictionary) -> Node3D:
	var id := String(spec["n"])
	_look = (_looks.get(id, FALLBACK) as Dictionary).duplicate()
	_rng.seed = hash(id)
	_look["seed"] = float(absi(hash(id)) % 97) / 97.0
	if spec["fam"] == &"popular" and _look.get("shops") is Dictionary:
		_look["queue"] = (_look["shops"] as Dictionary).duplicate(true)
	_bodies.clear()
	_wounds = RUINA.of(id).map(func(row: Array) -> Dictionary:
		return FERIDA.situa(_box_of(spec), row, FACE.new(_box_of(spec), row[0])))
	_mats = MATERIALS.pieces()
	if not _wounds.is_empty():
		_mats = _mats.duplicate()
		_mats[&"pell"] = MATERIALS.wounded_skin(_wounds)
	var node: Node3D = await super(parent, spec)
	await _b.respira()
	node.position.y += _built % RISES * RISE_STEP
	_built += 1
	for side: String in _look.get("mural", {}):
		_mural(node, _box_of(spec), side, _look["mural"][side])
	if _mesh != null:
		_mesh.commit()
		await _b.respira()
	_mesh = null
	if not _wounds.is_empty():
		await _open_wounds(node, spec)
	_wounds = []
	return node


## El que es veu pels forats i la runa del peu. Va a part: no s'ha de retallar.
func _open_wounds(node: Node3D, spec: Dictionary) -> void:
	var fam: Dictionary = FAMILIES[spec["fam"]]
	var box := _box_of(spec)
	var floors: Array[float] = [box.position.y]
	var y := box.position.y + float(fam["floor"] if box.position.y > 0.0 else fam["ground"])
	while y < box.end.y + 0.05:
		floors.append(y)
		y += float(fam["floor"])
	var mesh = MESH.new(node, "Interior", MATERIALS.pieces())
	for wound: Dictionary in _wounds:
		FERIDA.interior(mesh, wound, floors, _rng)
		await _b.respira()
		FERIDA.restes(node, wound, floors, _rng)
		await _b.respira()
		FERIDA.munt(node, wound, _rng)
		await _b.respira()
	mesh.commit()


## Pintura en una mitgera: [text, amplada, cota de baix].
func _mural(node: Node3D, box: AABB, side: String, spec: Array) -> void:
	var face = FACE.new(box, side)
	SHOPS.SIGNS.mural(node, spec[0], face.at(face.length * 0.5, float(spec[2]) + float(spec[1]), MURAL_GAP), face.basis, float(spec[1]))


## Baixos sota un bloc aixecat: aparadors a les cares `fronts`, mitgera a les
## altres i una llosa al capdamunt. L'aspecte és a la mateixa taula d'edificis.
func plinth(parent: Node3D, id: String, box: AABB, fronts: String) -> Node3D:
	_look = (_looks[id] as Dictionary).duplicate()
	_rng.seed = hash(id)
	var node := Node3D.new()
	node.name = id
	parent.add_child(node)
	var seed_value := float(absi(hash(id)) % 97) / 97.0
	var skin = MESH.new(node, "Cos", MATERIALS.pieces(), box.get_center(), box.size)
	var mesh = _detail(node)
	for side: String in ["n", "s", "e", "w"]:
		var face = FACE.new(box, side)
		var first: float = box.position.y - FOOT
		if side in fronts:
			first = PLINTH_SHOP
			face.skin(skin, &"botiga", box.position.y - FOOT, first, 0.0, _look["wall"], seed_value)
			var look := _look.duplicate()
			look["shops"] = (_look.get("shops", {}) as Dictionary).get(side, [])
			SHOPS.build(node, mesh, face, look)
			face.box(mesh, &"formigo", face.length * 0.5, first + 0.06, 0.05, Vector3(face.length - 0.04, 0.22, 0.24), RAW)
		face.skin(skin, &"mitgera", first, face.top, 0.0, _look["wall"], seed_value)
	var a := box.position
	var b := box.end
	skin.quad(&"pell", Vector3(a.x, b.y, b.z), b, Vector3(b.x, b.y, a.z), Vector3(a.x, b.y, a.z), ROOF_COLOR,
		Vector2.ZERO, Vector2.ONE, Vector2(float(MATERIALS.style_index(&"coberta")), 4.0))
	skin.commit()
	mesh.commit()
	_mesh = null
	_b.add_collision_box(node, box.size, box.get_center(), 0.0, "ColisioBaixos")
	return node


## Pilotis de formigó encofrat, amb la vora aixamfranada.
func _pilotis(node: Node3D, spec: Dictionary, box: AABB) -> void:
	var h := box.position.y
	var skip: Array = spec.get("peu_salta", [])
	for side in String(spec.get("peu", "")) if h > 0.0 else "":
		var face = FACE.new(box, side)
		for u in _spread(face.length, PILOTI_EVERY, 0.6):
			var p: Vector3 = face.at(face.length * 0.5 + u, h * 0.5, -PILOTI)
			var along: float = p.x if side in "ns" else p.z
			if skip.size() == 2 and along > float(skip[0]) and along < float(skip[1]):
				continue
			var mesh = _detail(node)
			mesh.box(&"formigo", p + Vector3.DOWN * 0.02, Vector3(PILOTI, h + 0.08, PILOTI), RAW)
			mesh.box(&"formigo", Vector3(p.x, h - 0.22, p.z), Vector3(PILOTI + 0.5, 0.46, PILOTI + 0.5), RAW.darkened(0.08))
			_b.add_collision_box(node, Vector3(PILOTI, h, PILOTI), p, 0.0, "ColisioPiloti")


## Malla de detalls de l'edifici que s'està fent.
func _detail(node: Node3D):
	if _mesh == null or _mesh_node != node:
		_mesh = MESH.new(node, "Detall", MATERIALS.pieces())
		_mesh.wounds = _wounds
		_mesh_node = node
	return _mesh


## Cos massís: quatre cares amb el seu estil i la coberta.
func _mass(node: Node3D, spec: Dictionary, box: AABB) -> void:
	_bodies.append(box)
	_body(node, spec, box, String(spec.get("cares", "")))
	if not bool(spec.get("fons", false)):
		_b.add_collision_box(node, box.size, box.get_center(), 0.0, "ColisioVolum")


func _body(node: Node3D, spec: Dictionary, box: AABB, fronts: String) -> void:
	# Amb un forat, l'edifici ja no tapa el que hi ha a dins.
	var skin = MESH.new(node, "Cos", _mats, box.get_center(), box.size if _wounds.is_empty() else Vector3.ZERO)
	var fam: Dictionary = FAMILIES[spec["fam"]]
	var grounded := box.position.y <= 0.01
	var y0 := box.position.y - (FOOT if grounded else 0.0)
	var seed_value: float = _look["seed"]
	for side: String in ["n", "s", "e", "w"]:
		var face = FACE.new(box, side)
		if not side in fronts:
			face.skin(skin, &"mitgera", y0, face.top, 0.0, _look.get("side", _look["wall"]), seed_value)
			continue
		var first := box.position.y
		if grounded:
			first = float(fam["ground"])
			var base: StringName = _look.get("base", BASES.get(spec["fam"], &"botiga"))
			face.skin(skin, base, y0, first, 0.0, _base_color(spec["fam"]), seed_value)
		face.skin(skin, _look["style"], first, face.top, first, _look["wall"], seed_value)
	var a := box.position
	var b := box.end
	var flat := Vector2(float(MATERIALS.style_index(&"coberta")), 4.0)
	skin.quad(&"pell", Vector3(a.x, b.y, b.z), Vector3(b.x, b.y, b.z), Vector3(b.x, b.y, a.z), Vector3(a.x, b.y, a.z),
		ROOF_COLOR, Vector2.ZERO, Vector2.ONE, flat)
	if not grounded:
		skin.quad(&"pell", a, Vector3(b.x, a.y, a.z), Vector3(b.x, a.y, b.z), Vector3(a.x, a.y, b.z),
			RAW, Vector2.ZERO, Vector2.ONE, flat)
	skin.commit()


func _base_color(family: StringName) -> Color:
	match family:
		&"deco": return Color(0.13, 0.13, 0.15)
		&"popular": return (_look["side"] as Color).darkened(0.12)
	return _look.get("base_color", Color(0.36, 0.33, 0.30))


func _relief(node: Node3D, spec: Dictionary, box: AABB, side: String) -> void:
	var fam: Dictionary = FAMILIES[spec["fam"]]
	var raised := box.position.y > 0.0
	var floor_h := float(fam["floor"])
	var first := box.position.y + (floor_h if raised else float(fam["ground"]))
	var floors := int(spec["pl"]) - 1
	var face = FACE.new(box, side)
	var mesh = _detail(node)
	match spec["fam"]:
		&"popular":
			for tower: AABB in POPULAR.build(node, mesh, face, _look, _rng, first, floor_h, floors):
				_b.add_collision_box(node, tower.size, tower.get_center(), 0.0, "ColisioEscala")
		&"historic":
			var style: Dictionary = MATERIALS.STYLES[_look["style"]]
			if _look.has("wood"):
				CASCO.build(node, mesh, face, _look, _rng, first, floor_h, floors, style)
			else:
				AVENUE.build_historic(mesh, face, _look, _rng, first, floor_h, floors, style)
		&"modern":
			CASCO.build_modern(mesh, face, _look, _rng, first, floor_h, floors)
		_:
			AVENUE.build(mesh, face, _look, _rng, first, floor_h, floors)
			if not raised:
				var look := _look.duplicate()
				if _look.get("shops") is Dictionary:
					look["shops"] = (_look["shops"] as Dictionary).get(side, [])
				SHOPS.build(node, mesh, face, look)


## Cada cos té el seu terrat. El primer és el nucli; els altres són ales que hi
## entren 1 m, i el seu ampit s'atura on comença el nucli.
func _roof(node: Node3D, spec: Dictionary, box: AABB) -> void:
	var core := _bodies[0]
	if _look.has("turret"):
		var place := String(_look["turret"])
		var corner := Vector3(box.end.x if "e" in place else box.position.x, 0.0, box.end.z if "s" in place else box.position.z)
		var floor_h := float(FAMILIES[spec["fam"]]["floor"])
		CASCO.turret(_detail(node), corner, box.end.y - floor_h * TURRET_FLOORS, box.end.y + 1.5, TURRET_RADIUS, _look)
	ROOF.build(_detail(node), core, _look, _rng)
	for wing: AABB in _bodies.slice(1):
		var shared := wing.intersection(core)
		var back := ""
		if shared.size.z < shared.size.x:
			back = "s" if shared.end.z >= wing.end.z - 0.01 else "n"
			wing.size.z -= shared.size.z
			wing.position.z += shared.size.z if back == "n" else 0.0
		else:
			back = "e" if shared.end.x >= wing.end.x - 0.01 else "w"
			wing.size.x -= shared.size.x
			wing.position.x += shared.size.x if back == "w" else 0.0
		ROOF.parapets(_detail(node), wing, _look, back)


## Art Déco: el mateix cos baix i les dues reculades del volum aprovat.
func _stepped(node: Node3D, spec: Dictionary, box: AABB) -> void:
	var fam: Dictionary = FAMILIES[&"deco"]
	var floor_h := float(fam["floor"])
	var fronts := String(spec.get("cares", ""))
	var low := box
	low.size.y -= floor_h * 2.0
	_body(node, spec, low, fronts)
	_b.add_collision_box(node, low.size, low.get_center(), 0.0, "ColisioVolum")
	var mesh = _detail(node)
	for side in fronts:
		DECO.build(node, mesh, FACE.new(low, side), _look, float(fam["ground"]), floor_h, int(spec["pl"]) - 3)
		await _b.respira()
	var tier := low
	var stone: Color = (_look["wall"] as Color).lightened(0.08)
	for i in 2:
		var inset := minf(DECO_STEP, minf(box.size.x, box.size.z) * 0.12) * (i + 1)
		tier = AABB(Vector3(box.position.x + inset, tier.end.y, box.position.z + inset),
			Vector3(box.size.x - inset * 2.0, floor_h, box.size.z - inset * 2.0))
		for side: String in ["n", "s", "e", "w"]:
			FACE.new(tier, side).skin(mesh, &"deco", tier.position.y - 0.05, tier.end.y, tier.position.y, _look["wall"], _look["seed"])
		var c := tier.get_center()
		mesh.box(&"obra", Vector3(c.x, tier.end.y + 0.02, c.z), Vector3(tier.size.x + DECO_CROWN, 0.38, tier.size.z + DECO_CROWN), stone)
		mesh.box(&"llauto", Vector3(c.x, tier.end.y - 0.22, c.z), Vector3(tier.size.x + 0.22, 0.08, tier.size.z + 0.22), Color.WHITE)
	# Terrassa del primer cos i pinacle.
	var c := box.get_center()
	for i in 3:
		mesh.box(&"obra", Vector3(c.x, box.end.y + 0.45 + 0.5 * i, c.z), Vector3(3.0 - 0.8 * i, 0.52, 3.0 - 0.8 * i), stone)
	mesh.cylinder(&"llauto", Vector3(c.x, box.end.y + 1.7, c.z), 0.09, 2.6, Color.WHITE, 8, 0.015)


## L'obra aturada: formigó encofrat, ferros d'espera i maons a mig posar.
func _skeleton(node: Node3D, spec: Dictionary, box: AABB) -> void:
	var fam: Dictionary = FAMILIES[spec["fam"]]
	var mesh = _detail(node)
	var c := box.get_center()
	_b.add_collision_box(node, box.size, c, 0.0, "ColisioVolum")
	var h := box.size.y + 1.1
	for f in int(spec["pl"]):
		var y := float(fam["ground"]) + float(fam["floor"]) * f
		mesh.box(&"formigo", Vector3(c.x, y - 0.15, c.z), Vector3(box.size.x, 0.3, box.size.z), RAW)
		await _b.respira()
		if f > 2:
			continue
		# Envans de maó començats, cada un a una alçada diferent.
		for side: String in ["s", "e", "w"]:
			var face = FACE.new(box, side)
			var cells := maxi(1, floori(face.length / COLUMN_EVERY))
			for k in cells:
				var tall := _rng.randf_range(0.6, 2.7)
				if _rng.randf() < 0.45:
					continue
				var w := COLUMN_EVERY - 1.0
				var u: float = (k + 0.5) * face.length / cells
				var sub := AABB(face.at(u - w * 0.5, y, -0.45), Vector3.ZERO).expand(face.at(u + w * 0.5, y + tall, -0.32))
				for s: String in ["n", "s", "e", "w"]:
					FACE.new(sub, s).skin(mesh, &"maons", sub.position.y, sub.end.y, sub.position.y, Color(0.58, 0.32, 0.21), 0.2)
	for ux in _spread(box.size.x + COLUMN_EVERY, COLUMN_EVERY, 0.5):
		for uz in _spread(box.size.z + COLUMN_EVERY, COLUMN_EVERY, 0.5):
			var px := clampf(ux, -box.size.x * 0.5 + 0.5, box.size.x * 0.5 - 0.5)
			var pz := clampf(uz, -box.size.z * 0.5 + 0.5, box.size.z * 0.5 - 0.5)
			mesh.box(&"formigo", Vector3(c.x + px, h * 0.5 - 0.05, c.z + pz), Vector3(COLUMN, h + 0.1, COLUMN), RAW.darkened(0.06))
			for k in 4:
				var bar := Vector3(c.x + px + (0.18 if k % 2 == 0 else -0.18), h - 0.1, c.z + pz + (0.18 if k < 2 else -0.18))
				mesh.rod(&"metall", bar, bar + Vector3(_rng.randf_range(-0.15, 0.15), 1.2, _rng.randf_range(-0.15, 0.15)), 0.014, Color(0.34, 0.17, 0.09), 4)
	mesh.box(&"formigo", Vector3(c.x, (h + 1.0) * 0.5 - 0.04, c.z), Vector3(3.2, h + 1.08, 3.2), RAW.darkened(0.1))

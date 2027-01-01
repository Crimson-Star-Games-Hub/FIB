extends RefCounted
## **Edificis de Ciudad Caos 2.0** a partir d'una fitxa de dades.
##
## Fase 1 del pla: volums grisos a escala real, sense finestres ni textures
## pròpies. Cada família té la seva alçada de planta i un relleu mínim (galeries,
## balcons, cornises, reculades) perquè es llegeixi la mida i la classe social de
## l'edifici. El detall de les fases següents s'afegeix aquí, sense tocar les
## fitxes dels districtes.
##
## Fitxa d'un edifici:
##   - `n`: nom del node · `x`: [x0, x1] · `z`: [z0, z1] · `pl`: plantes
##   - `fam`: `popular`, `avinguda`, `historic`, `deco` o `modern`
##   - `cares`: façanes amb relleu, amb les lletres `n`, `s`, `e` i `w`
##   - `y` (0): cota on comença; per damunt de zero l'edifici va sobre pilotis
##   - `peu` (""): costats on hi ha pilotis, amb les mateixes lletres
##   - `peu_salta` (opcional): [a, b] del costat on el pilotis faria nosa
##   - `moduls` (1): a la primera cara, quants cossos sobresurten (doble H)
##   - `estat` (`habitat`): `esquelet` deixa només forjats i pilars
##   - `fons` (false): sense col·lisió, per a edificis fora de l'àrea jugable

const PBR := preload("res://scripts/pbr_material_library.gd")

const FAMILIES := {
	&"popular": {"grey": 0.40, "floor": 2.9, "ground": 3.4, "relief": &"galeria"},
	&"avinguda": {"grey": 0.54, "floor": 3.1, "ground": 4.6, "relief": &"balco"},
	&"historic": {"grey": 0.64, "floor": 3.4, "ground": 4.2, "relief": &"cornisa"},
	&"deco": {"grey": 0.80, "floor": 3.7, "ground": 4.8, "relief": &"esglaonat"},
	&"modern": {"grey": 0.70, "floor": 4.0, "ground": 4.6, "relief": &"pilars"},
}
## Gris dels elements que encara no tenen forma final (tramvia, palmeres...).
const PLACEHOLDER_GREY := 0.30
## Separació entre la vora d'una façana i el seu relleu: evita cares coplanars.
const EDGE := 0.35

const GALLERY_DEPTH := 1.25
const GALLERY_PARAPET := 1.05
const SLAB := 0.2
const STAIR_WIDTH := 2.8
const STAIR_DEPTH := 2.2
const STAIR_EVERY := 19.0
const BALCONY_WIDTH := 3.2
const BALCONY_DEPTH := 0.95
const BALCONY_EVERY := 6.2
const SMALL_BALCONY_WIDTH := 1.5
const SMALL_BALCONY_DEPTH := 0.55
const SMALL_BALCONY_EVERY := 3.6
const EAVE := 0.6
const FIN_EVERY := 3.4
const DECO_STEP := 1.7
const DECO_CROWN := 0.45
const MODULE_RECESS := 3.2
const MODULE_FILL := 0.64
const PILOTI := 0.7
const PILOTI_EVERY := 6.0
const COLUMN := 0.55
const COLUMN_EVERY := 5.2

static var _materials: Dictionary = {}

var _b


func _init(builder) -> void:
	_b = builder


static func grey(value: float) -> Material:
	var key := roundi(value * 100.0)
	if not _materials.has(key):
		var mat := PBR.make(&"concrete")
		mat.albedo_color = Color(value, value, value * 0.985)
		mat.resource_name = "VolumGris%02d" % key
		_materials[key] = mat
	return _materials[key]


static func material_for(family: StringName) -> Material:
	return grey(float(FAMILIES[family]["grey"]))


## Fusiona un grup sencer d'edificis en una malla per material, a part del món.
## Cada grup té així el seu oclusor (`StaticOccluder.MAX_WORLD_EXTENT`) i costa
## poques crides de dibuix. Les proves, que marquen l'escena com a
## ja fusionada, continuen veient les peces soltes.
static func merge(root: Node3D, casts_shadow: bool = true) -> void:
	root.set_meta(StaticBatcher.KEEP_META, true)
	var above: Node = root
	while above != null and not above.has_meta(StaticBatcher.BATCH_META):
		above = above.get_parent()
	if not casts_shadow:
		for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if above == null and not _in_slices(root):
		StaticBatcher.bake_deferred(root, 0.0)


## Si el districte es munta mentre es juga, el grup espera que el fusionin a trossos (`WorldSlices`).
static func _in_slices(root: Node3D) -> bool:
	var above: Node = root
	while above != null:
		if above.get("per_trams") == true:
			root.set_meta(WorldSlices.GROUP_META, true)
			return true
		above = above.get_parent()
	return false


## Alçada total de l'edifici, comptada des del terra.
static func height_of(spec: Dictionary) -> float:
	var fam: Dictionary = FAMILIES[spec["fam"]]
	var base := float(spec.get("y", 0.0))
	var floors := int(spec["pl"])
	if base > 0.0:
		return base + float(fam["floor"]) * floors
	return float(fam["ground"]) + float(fam["floor"]) * (floors - 1)


## Caixa grisa. Les que arrenquen del terra hi entren uns centímetres, cada gris a
## una fondària diferent: així dues bases mai no comparteixen pla.
func _put(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> void:
	if absf(pos.y - size.y * 0.5) < 0.05:
		var foot := 0.05 + 0.1 * (mat as BaseMaterial3D).albedo_color.r
		size.y += foot
		pos.y -= foot * 0.5
	_b.add_mesh_box(size, pos, mat, Vector3.ZERO, parent)


func build_all(parent: Node3D, specs: Array) -> void:
	for spec: Dictionary in specs:
		await build(parent, spec)
		await _b.respira()


func build(parent: Node3D, spec: Dictionary) -> Node3D:
	var node := Node3D.new()
	node.name = String(spec["n"])
	parent.add_child(node)
	var box := _box_of(spec)
	if spec.get("estat", &"habitat") == &"esquelet":
		await _skeleton(node, spec, box)
		return node
	if spec["fam"] == &"deco":
		await _stepped(node, spec, box)
		return node
	var fronts := _masses(node, spec, box)
	for front: Array in fronts:
		await _b.respira()
		await _relief(node, spec, front[0], front[1])
	await _b.respira()
	_roof(node, spec, box)
	_pilotis(node, spec, box)
	return node


static func _box_of(spec: Dictionary) -> AABB:
	var x: Array = spec["x"]
	var z: Array = spec["z"]
	var y0 := float(spec.get("y", 0.0))
	return AABB(Vector3(float(x[0]), y0, float(z[0])),
		Vector3(float(x[1]) - float(x[0]), height_of(spec) - y0, float(z[1]) - float(z[0])))


func _mass(node: Node3D, spec: Dictionary, box: AABB) -> void:
	_put(node, box.size, box.get_center(), material_for(spec["fam"]))
	if not bool(spec.get("fons", false)):
		_b.add_collision_box(node, box.size, box.get_center(), 0.0, "ColisioVolum")


## Cossos de l'edifici. Retorna les façanes on va el relleu: [caixa, cara].
func _masses(node: Node3D, spec: Dictionary, box: AABB) -> Array:
	var sides := String(spec.get("cares", ""))
	var modules := int(spec.get("moduls", 1))
	var fronts: Array = []
	if modules <= 1 or sides.is_empty():
		_mass(node, spec, box)
		for side in sides:
			fronts.append([box, side])
		return fronts
	# Doble H: un cos continu al darrere i `modules` cossos que surten endavant.
	var main := sides[0]
	var spine := box
	match main:
		"n": spine = AABB(box.position + Vector3(0, 0, MODULE_RECESS), box.size - Vector3(0, 0, MODULE_RECESS))
		"s": spine.size.z -= MODULE_RECESS
		"w": spine = AABB(box.position + Vector3(MODULE_RECESS, 0, 0), box.size - Vector3(MODULE_RECESS, 0, 0))
		"e": spine.size.x -= MODULE_RECESS
	_mass(node, spec, spine)
	var along_x := main in "ns"
	var length := box.size.x if along_x else box.size.z
	var pitch := length / modules
	for i in modules:
		var bar := box
		# Les ales són una mica més baixes que el nucli: les cobertes no coincideixen.
		bar.size.y -= 0.6
		var start := pitch * i + pitch * (1.0 - MODULE_FILL) * 0.5
		if along_x:
			bar.position.x += start
			bar.size.x = pitch * MODULE_FILL
		else:
			bar.position.z += start
			bar.size.z = pitch * MODULE_FILL
		# L'ala entra 1 m dins del cos del darrere.
		var depth := MODULE_RECESS + 1.0
		match main:
			"n": bar.size.z = depth
			"s": bar = AABB(bar.position + Vector3(0, 0, box.size.z - depth), Vector3(bar.size.x, bar.size.y, depth))
			"w": bar.size.x = depth
			"e": bar = AABB(bar.position + Vector3(box.size.x - depth, 0, 0), Vector3(depth, bar.size.y, bar.size.z))
		_mass(node, spec, bar)
		fronts.append([bar, main])
	for side in sides.substr(1):
		fronts.append([spine, side])
	return fronts


## Peça enganxada a una façana: `u` és la posició al llarg, `out` la distància
## del seu centre al pla de façana.
func _on_face(node: Node3D, box: AABB, side: String, u: float, y: float, out: float,
		length: float, height: float, depth: float, mat: Material) -> void:
	var c := box.get_center()
	var pos := Vector3.ZERO
	var size := Vector3(length, height, depth)
	match side:
		"n": pos = Vector3(c.x + u, y, box.position.z - out)
		"s": pos = Vector3(c.x + u, y, box.end.z + out)
		"w": pos = Vector3(box.position.x - out, y, c.z + u)
		"e": pos = Vector3(box.end.x + out, y, c.z + u)
	if side in "we":
		size = Vector3(depth, height, length)
	_put(node, size, pos, mat)


static func _face_length(box: AABB, side: String) -> float:
	return box.size.x if side in "ns" else box.size.z


## Posicions repartides i centrades al llarg d'una façana.
static func _spread(length: float, every: float, margin: float) -> Array[float]:
	var out: Array[float] = []
	var count := maxi(1, int(floor((length - margin * 2.0) / every)))
	for i in count:
		out.append((float(i) - (count - 1) * 0.5) * every)
	return out


func _relief(node: Node3D, spec: Dictionary, box: AABB, side: String) -> void:
	var fam: Dictionary = FAMILIES[spec["fam"]]
	var mat := material_for(spec["fam"])
	var length := _face_length(box, side)
	var raised := box.position.y > 0.0
	var first := box.position.y + float(fam["floor"] if raised else fam["ground"])
	var floor_h := float(fam["floor"])
	var floors := int(spec["pl"]) - 1
	match fam["relief"]:
		&"galeria":
			for f in floors:
				var y := first + floor_h * f
				_on_face(node, box, side, 0.0, y - SLAB * 0.5, GALLERY_DEPTH * 0.5 - 0.03,
					length - EDGE, SLAB, GALLERY_DEPTH, mat)
				_on_face(node, box, side, 0.0, y + GALLERY_PARAPET * 0.5 - 0.05, GALLERY_DEPTH - 0.2,
					length - EDGE * 1.5, GALLERY_PARAPET, 0.18, mat)
			if length > STAIR_EVERY * 0.9:
				for u in _spread(length, STAIR_EVERY, 2.0):
					var h := box.size.y + 1.8
					_on_face(node, box, side, u, box.position.y + h * 0.5, STAIR_DEPTH * 0.5 - 0.1,
						STAIR_WIDTH, h, STAIR_DEPTH, mat)
		&"balco":
			_on_face(node, box, side, 0.0, first - 0.15, 0.62, length - EDGE, 0.3, 1.3, mat)
			for f in floors:
				for u in _spread(length, BALCONY_EVERY, 1.0):
					_on_face(node, box, side, u, first + floor_h * f + 0.55, BALCONY_DEPTH * 0.5 - 0.03,
						BALCONY_WIDTH, 1.05, BALCONY_DEPTH, mat)
			_on_face(node, box, side, 0.0, box.end.y - 0.35, 0.3, length - EDGE, 0.5, 0.7, mat)
		&"cornisa":
			for f in floors:
				var y := first + floor_h * f
				_on_face(node, box, side, 0.0, y, 0.05, length - EDGE, 0.16, 0.2, mat)
				for u in _spread(length, SMALL_BALCONY_EVERY, 0.6):
					_on_face(node, box, side, u, y + 0.52, SMALL_BALCONY_DEPTH * 0.5 - 0.02,
						SMALL_BALCONY_WIDTH, 0.95, SMALL_BALCONY_DEPTH, mat)
			_on_face(node, box, side, 0.0, box.end.y - 0.2, EAVE * 0.5 - 0.03, length - 0.1, 0.24, EAVE, mat)
		&"pilars":
			for f in int(spec["pl"]):
				var y := box.position.y + (0.0 if f == 0 else first + floor_h * (f - 1))
				var h := (first if f == 0 else floor_h) - 0.4
				# Pilars de pedra a ritme irregular, com la façana de Moneo.
				var u := -length * 0.5 + 0.8
				var k := f
				while u < length * 0.5 - 0.6:
					_on_face(node, box, side, u, y + h * 0.5, 0.32, 0.42, h, 0.7, mat)
					u += [1.4, 2.3, 1.1, 1.8, 2.7][k % 5]
					k += 1
				_on_face(node, box, side, 0.0, y + h + 0.2, 0.38, length - EDGE * 0.5, 0.38, 0.86, mat)


## Casetó de l'ascensor i dipòsits: trenquen la línia de coberta.
func _roof(node: Node3D, spec: Dictionary, box: AABB) -> void:
	if box.size.x < 6.0 or box.size.z < 6.0:
		return
	var mat := material_for(spec["fam"])
	var along_x := box.size.x >= box.size.z
	var length := box.size.x if along_x else box.size.z
	var c := box.get_center()
	for u in _spread(length, 15.0, 1.0):
		var pos := Vector3(c.x + u, box.end.y + 1.2, c.z) if along_x \
				else Vector3(c.x, box.end.y + 1.2, c.z + u)
		_put(node, Vector3(3.4, 2.5, 3.0), pos, mat)


func _pilotis(node: Node3D, spec: Dictionary, box: AABB) -> void:
	var h := box.position.y
	if h <= 0.0:
		return
	var skip: Array = spec.get("peu_salta", [])
	var mat := material_for(spec["fam"])
	for side in String(spec.get("peu", "")):
		for u in _spread(_face_length(box, side), PILOTI_EVERY, 0.6):
			var along := u + (box.get_center().x if side in "ns" else box.get_center().z)
			if skip.size() == 2 and along > float(skip[0]) and along < float(skip[1]):
				continue
			var c := box.get_center()
			var pos := Vector3(c.x + u, 0.0, c.z + u)
			match side:
				"n": pos.z = box.position.z + PILOTI
				"s": pos.z = box.end.z - PILOTI
				"w": pos.x = box.position.x + PILOTI
				"e": pos.x = box.end.x - PILOTI
			pos.y = h * 0.5 + 0.02
			_put(node, Vector3(PILOTI, h + 0.04, PILOTI), pos, mat)
			_b.add_collision_box(node, Vector3(PILOTI, h, PILOTI), pos, 0.0, "ColisioPiloti")


## Art Déco: cos baix, dues reculades i coronació, amb aletes verticals.
func _stepped(node: Node3D, spec: Dictionary, box: AABB) -> void:
	var fam: Dictionary = FAMILIES[&"deco"]
	var mat := material_for(&"deco")
	var floor_h := float(fam["floor"])
	var low := box
	low.size.y -= floor_h * 2.0
	_mass(node, spec, low)
	var tier := low
	for i in 2:
		var inset := minf(DECO_STEP, minf(box.size.x, box.size.z) * 0.12) * (i + 1)
		tier = AABB(Vector3(box.position.x + inset, tier.end.y - 0.05, box.position.z + inset),
			Vector3(box.size.x - inset * 2.0, floor_h + 0.05, box.size.z - inset * 2.0))
		_put(node, tier.size, tier.get_center(), mat)
		_put(node, Vector3(tier.size.x + DECO_CROWN, 0.35, tier.size.z + DECO_CROWN),
			Vector3(tier.get_center().x, tier.end.y - 0.1, tier.get_center().z), mat)
	_put(node, Vector3(low.size.x + DECO_CROWN, 0.45, low.size.z + DECO_CROWN),
		Vector3(low.get_center().x, low.end.y - 0.12, low.get_center().z), mat)
	for side in String(spec.get("cares", "")):
		for u in _spread(_face_length(low, side), FIN_EVERY, 0.4):
			_on_face(node, low, side, u, low.position.y + low.size.y * 0.5, 0.14,
				0.5, low.size.y - 0.8, 0.36, mat)
		var center := low.end.y + 0.9
		_on_face(node, low, side, 0.0, center * 0.5, 0.35, 3.0, center, 0.9, mat)


func _skeleton(node: Node3D, spec: Dictionary, box: AABB) -> void:
	var fam: Dictionary = FAMILIES[spec["fam"]]
	var mat := material_for(spec["fam"])
	var c := box.get_center()
	if not bool(spec.get("fons", false)):
		_b.add_collision_box(node, box.size, c, 0.0, "ColisioVolum")
	for f in int(spec["pl"]):
		var y := float(fam["ground"]) + float(fam["floor"]) * f
		_put(node, Vector3(box.size.x, 0.3, box.size.z), Vector3(c.x, y - 0.15, c.z), mat)
	var h := box.size.y + 1.1
	for ux in _spread(box.size.x + COLUMN_EVERY, COLUMN_EVERY, 0.5):
		for uz in _spread(box.size.z + COLUMN_EVERY, COLUMN_EVERY, 0.5):
			var px := clampf(ux, -box.size.x * 0.5 + 0.5, box.size.x * 0.5 - 0.5)
			var pz := clampf(uz, -box.size.z * 0.5 + 0.5, box.size.z * 0.5 - 0.5)
			_put(node, Vector3(COLUMN, h, COLUMN), Vector3(c.x + px, h * 0.5, c.z + pz), mat)
	# Nucli d'escala.
	_put(node, Vector3(3.2, h + 1.0, 3.2), Vector3(c.x, (h + 1.0) * 0.5, c.z), mat)


# --- Elements urbans provisionals ---------------------------------------------

func palm(parent: Node3D, x: float, z: float, height: float = 9.0) -> void:
	var mat := grey(PLACEHOLDER_GREY)
	var node := Node3D.new()
	node.name = "Palmera"
	parent.add_child(node)
	_b.add_mesh_cylinder(0.24, height, Vector3(x, height * 0.5, z), mat, Vector3.ZERO, node)
	for i in 4:
		_b.add_mesh_box(Vector3(5.4, 0.12 + 0.02 * i, 0.55), Vector3(x, height + 0.1 * i, z), mat,
			Vector3(0.0, PI * 0.25 * i, 0.0), node)
	_b.add_collision_box(node, Vector3(0.6, 3.0, 0.6), Vector3(x, 1.5, z), 0.0, "ColisioPalmera")


func round_tree(parent: Node3D, x: float, z: float, radius: float = 1.4) -> void:
	var mat := grey(PLACEHOLDER_GREY)
	var node := Node3D.new()
	node.name = "Arbre"
	parent.add_child(node)
	_b.add_mesh_cylinder(0.14, 1.9, Vector3(x, 0.95, z), mat, Vector3.ZERO, node)
	var crown := MeshInstance3D.new()
	crown.mesh = MeshFactory.sphere(radius, radius * 1.8, 12, 6)
	crown.material_override = mat
	crown.position = Vector3(x, 1.7 + radius * 0.8, z)
	node.add_child(crown)
	_b.add_collision_box(node, Vector3(0.5, 2.0, 0.5), Vector3(x, 1.0, z), 0.0, "ColisioArbre")


## Mur o caixa provisional amb col·lisió.
func block(parent: Node3D, size: Vector3, pos: Vector3, value: float = PLACEHOLDER_GREY,
		collide: bool = true) -> void:
	_put(parent, size, pos, grey(value))
	if collide:
		_b.add_collision_box(parent, size, pos, 0.0, "ColisioProvisional")

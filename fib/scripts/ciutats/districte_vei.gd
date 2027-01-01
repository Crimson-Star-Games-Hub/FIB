extends "res://scripts/ciutats/maqueta_world.gd"
## El districte del costat, vist des d'aquest: la mateixa taula, muntada amb poc detall.
##
## A prop de la porta i a les fites hi ha les peces de veritat, sense col·lisió, ombra ni llums; més
## enllà, volums amb finestres de la mida de cada edifici. No és cap còpia: si la taula canvia, això també.

const NEAR := 46.0
const LANDMARK_HEIGHT := 17.0
const MASS_MIN := 4.0
const LOD_BIAS := 0.3
const SMALL_EDGE := 2.2
const SMALL_RANGE := 34.0
const MEDIUM_EDGE := 6.0
const MEDIUM_RANGE := 75.0
## El veí queda una mica més avall: on se solapa amb el terra d'aquí, mana el d'aquí.
const SINK := 0.03
const SIDE := 8.0
const GATE_BAND := 1.6
## Fins aquí endins del veí, les banderes també onegen.
const FLAG_BAND := 40.0

## Unió (`districte_unio.gd`) amb el districte que l'ensenya.
var unio: Dictionary = {}
var ordre := 0
## Els volums de lluny es calculen en un altre fil: el món es munta mentre es juga.
var a_part := false
## Rectangles ocupats pel districte que l'ensenya, en coordenades seves.
var ocupat: Array[Rect2] = []
var _masses: Array[Dictionary] = []


## Terres i aigua sense col·lisió: aquí no s'hi camina mai.
class Lleuger extends "res://scripts/ciutats/maqueta_builder.gd":
	func add_collision_box(_parent: Node3D, _size: Vector3, _pos: Vector3, _yaw := 0.0, _name := "Col") -> StaticBody3D:
		return null

	func terreny_toca() -> bool:
		return false


func _ready() -> void:
	set_process(false)
	transform = unio["transform"]
	position.y -= SINK * (ordre + 1)
	_b = Lleuger.new(self)
	relleu = CiutatRelleu.de(dades)
	_b.relleu = relleu
	_b.aigues = taula("AIGUA", [])
	for row: Array in taula("TERRES", []):
		_terra(row)
	for row: Array in taula("FILERES", []):
		_b.filera(row)
	for row: Array in taula("AIGUA", []):
		var r := VEI_AREA.tall(row, unio["twin"])
		if r[1] > r[0] and r[3] > r[2]:
			_b.aigua(r)


## Totes les peces, per qui les vulgui anar posant a trossos.
func tasques() -> Array[Callable]:
	var list: Array[Callable] = []
	for row: Array in taula("PECES", []):
		list.append(func() -> void: _posa(row[0], Vector3(row[1], row[2], row[3]), row[4], row[5] if row.size() > 5 else {}))
	for row: Array in taula("TIRES", []):
		list.append(_tira.bind(row))
	for row: Array in taula("RODES", []):
		list.append(_roda.bind(row))
	list.append(_munta_masses)
	list.append(_alleugereix)
	return list


## Metres endins del veí, comptats des de la porta.
func fondaria(p: Vector3) -> float:
	return -(p - unio["twin"]["at"]).dot(unio["twin"]["out"])


func _posa(nom: String, pos: Vector3, gir: float, opcions: Dictionary) -> void:
	if opcions.get("fons", false):
		return
	var box := AABB(Vector3(-0.8, 0, -0.8), Vector3(1.6, 1.6, 1.6)) if nom.begins_with("RV_") else CityKit.bounds(nom)
	var depth := fondaria(pos)
	var edge := maxf(box.size.x, maxf(box.size.y, box.size.z))
	var here := transform * Transform3D(Basis(Vector3.UP, deg_to_rad(gir)), pos) * box
	var foot := Rect2(here.position.x, here.position.z, here.size.x, here.size.z)
	for other in ocupat:
		if foot.intersection(other).get_area() > foot.get_area() * 0.3:
			return
	if depth > NEAR and box.size.y < LANDMARK_HEIGHT:
		if edge >= MASS_MIN and box.size.y > 2.6:
			_masses.append({"at": puja(pos), "gir": gir, "box": box})
		return
	pos = puja(pos)
	var node := ReservaAssets.spawn(self, nom, pos, gir) if nom.begins_with("RV_") \
		else CityKit.spawn(self, nom, pos, gir, depth < GATE_BAND)
	if node == null:
		return
	if opcions.has("pinta"):
		CityKit.paint(node, opcions["pinta"])
	if opcions.has("colors"):
		CityKit.vary(node, opcions["colors"])
	if depth < FLAG_BAND and not nom.begins_with("RV_"):
		FlagWind.animate(node)
	for raw in node.find_children("*", "GeometryInstance3D", true, false):
		var mi := raw as GeometryInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.lod_bias = LOD_BIAS
		if edge < MEDIUM_EDGE:
			mi.visibility_range_end = SMALL_RANGE if edge < SMALL_EDGE else MEDIUM_RANGE
			mi.visibility_range_end_margin = 2.0


func _munta_masses() -> void:
	var cfg: Dictionary = (taula("FONS", {}) as Dictionary).get("barri", {})
	if not _masses.is_empty() and not cfg.is_empty():
		if a_part:
			var shapes: Array = []
			await FeinaAPart.fes(get_tree(), func() -> void: shapes.assign(FAR.shape_masses(_masses, cfg)))
			if FeinaAPart.tancant: return
			FAR.place(self, cfg, shapes, "Masses")
		else:
			FAR.masses(self, _masses, cfg)


func _alleugereix() -> void:
	for child in get_children():
		if child is GeometryInstance3D:
			(child as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _terra(row: Array) -> void:
	var r := _retalla(row, 170.0)
	if r[1] > r[0] and r[3] > r[2]:
		r[6] = minf(r[6], float(unio.get("fons_y", 0.0)) - position.y - 1.0)
		_b.terra(r)


## Retalla un rectangle [x0, x1, z0, z1, ...] al que es veu del veí: enllà de la porta i d'ample limitat.
func _retalla(row: Array, far: float) -> Array:
	var r := row.duplicate()
	var out: Vector3 = unio["twin"]["out"]
	var at: Vector3 = unio["twin"]["at"]
	var lim: Array = taula("LIMITS", [60.0, -60.0, 60.0])
	var box := [-lim[0] - SIDE, lim[0] + SIDE, lim[1] - SIDE, lim[2] + SIDE]
	if float(row[1]) - float(row[0]) > 400.0:
		if absf(out.z) > 0.5:
			box[2 if out.z > 0.0 else 3] = at.z - out.z * far
		else:
			box[0 if out.x > 0.0 else 1] = at.x - out.x * far
	if out.z > 0.5: box[3] = at.z
	elif out.z < -0.5: box[2] = at.z
	elif out.x > 0.5: box[1] = at.x
	else: box[0] = at.x
	r[0] = maxf(r[0], box[0]); r[1] = minf(r[1], box[1])
	r[2] = maxf(r[2], box[2]); r[3] = minf(r[3], box[3])
	return r

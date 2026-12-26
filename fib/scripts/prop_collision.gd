class_name PropCollision
extends RefCounted
## Col·lisions automàtiques per a props i decoració estàtica.
##
## El joc genera la major part del mobiliari i de la decoració amb caixes,
## cilindres i models importats. Abans, només les parets i els terres tenien
## `StaticBody3D`, de manera que el jugador podia travessar taules, cadires,
## armaris, cotxes i arbres. Aquest mòdul centralitza la regla:
##
## - Tot objecte amb prou entitat física rep un collider ajustat a la seva
##   caixa (o al tronc, en el cas dels arbres).
## - Les coses petites (ampolles, llaunes, llibres, maons petits, plats...) i
##   les superfícies planes (catifes, marques de terra, quadres, decals) queden
##   travessables: no han de bloquejar el pas ni fer entrebancar el jugador.
##
## Els llindars viuen aquí com a constants perquè tots els constructors de món
## i els dressers facin servir exactament el mateix criteri.

## Costat més gran per sota del qual l'objecte es considera "petit" i no
## bloqueja (ampolla de cervesa, llauna, got, maó petit...).
const MIN_SOLID_EDGE := 0.40
## Gruix mínim en qualsevol eix: descarta catifes, marques viàries, quadres i
## altres superfícies planes que no han de fer de paret.
const MIN_SOLID_THICKNESS := 0.06
## Alçada per sota de la qual la peça és un graó o un vorada que el jugador ha
## de poder trepitjar. Sense aquest marge, les voreres de 10 cm d'El Raso es
## convertirien en parets invisibles.
const MAX_STEP_HEIGHT := 0.13
## Volum mínim per evitar colliders inútils en peces molt fines o molt buides.
const MIN_SOLID_VOLUME := 0.012
## Radi mínim i màxim del collider de tronc dels arbres.
const TRUNK_MIN_RADIUS := 0.18
const TRUNK_MAX_RADIUS := 0.55
## Fracció de l'amplada de l'AABB que es fa servir com a radi del tronc.
const TRUNK_RADIUS_RATIO := 0.07
## Paraules que identifiquen un arbre (collider de tronc, no de copa).
const TRUNK_TOKENS: Array[String] = ["trees/", "tree_", "pine", "spruce"]


## Cert si una caixa és prou gran i gruixuda perquè el jugador no la pugui
## travessar. Els eixos es miren en l'espai local de la peça: una catifa de
## 4 × 0.02 × 3 m queda fora pel gruix, encara que sigui molt ampla.
static func is_solid_size(size: Vector3) -> bool:
	var dims := [absf(size.x), absf(size.y), absf(size.z)]
	var smallest: float = dims.min()
	var largest: float = dims.max()
	if smallest < MIN_SOLID_THICKNESS:
		return false
	if absf(size.y) < MAX_STEP_HEIGHT:
		return false
	if largest < MIN_SOLID_EDGE:
		return false
	return absf(size.x * size.y * size.z) >= MIN_SOLID_VOLUME


## Afegeix una col·lisió de caixa al `parent` si `size` passa els llindars.
## La peça visual pot continuar sent un `MeshInstance3D` fill del mateix pare:
## el `StaticBody3D` queda com a germà perquè el fusionador pugui eliminar la
## malla sense endur-se'n el collider.
static func add_box(parent: Node3D, size: Vector3, pos := Vector3.ZERO,
		rot := Vector3.ZERO) -> StaticBody3D:
	if parent == null or not is_solid_size(size):
		return null
	var body := StaticBody3D.new()
	body.name = "Collision"
	body.position = pos
	body.rotation = rot
	parent.add_child(body)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	return body


## Igual que `add_box`, però amb un cilindre (columnes, fanals, canonades,
## troncs...). Els discs plans queden fora pel gruix en l'eix Y local.
static func add_cylinder(parent: Node3D, radius: float, height: float,
		pos := Vector3.ZERO, rot := Vector3.ZERO) -> StaticBody3D:
	var size := Vector3(radius * 2.0, height, radius * 2.0)
	if parent == null or not is_solid_size(size):
		return null
	var body := StaticBody3D.new()
	body.name = "Collision"
	body.position = pos
	body.rotation = rot
	parent.add_child(body)
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = radius
	cylinder.height = height
	shape.shape = cylinder
	body.add_child(shape)
	return body


## Afegeix una col·lisió esfèrica si l'esfera és prou gran.
static func add_sphere(parent: Node3D, radius: float, pos := Vector3.ZERO) -> StaticBody3D:
	if parent == null or not is_solid_size(Vector3.ONE * radius * 2.0):
		return null
	var body := StaticBody3D.new()
	body.name = "Collision"
	body.position = pos
	parent.add_child(body)
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = radius
	shape.shape = sphere
	body.add_child(shape)
	return body


## Afegeix la col·lisió d'un prop importat a partir del seu AABB local (el que
## calcula `PropDresser` abans d'escalar-lo). El cos és fill del mateix node,
## així hereta l'escala, el gir i la posició final.
##
## `path` serveix per distingir arbres (collider prim i alt de tronc) de la
## resta de props (collider de caixa completa).
static func add_for_prop(node: Node3D, authored: AABB, path := "") -> StaticBody3D:
	if node == null or authored.size.length_squared() < 0.0001:
		return null
	if _is_flat_decor(path):
		return null
	if _is_tree(path):
		return _add_trunk(node, authored)
	if not is_solid_size(authored.size):
		return null
	var body := StaticBody3D.new()
	body.name = "Collision"
	node.add_child(body)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = authored.size
	shape.shape = box
	shape.position = authored.get_center()
	body.add_child(shape)
	return body


## Arbres, arbustos i mates: només el tronc bloqueja. Així es pot passar per
## sota la copa sense quedar atrapat dins d'una caixa de 4 × 6 × 4 metres.
static func _add_trunk(node: Node3D, authored: AABB) -> StaticBody3D:
	var height := authored.size.y
	if height < 0.6:
		return null
	var footprint := maxf(authored.size.x, authored.size.z)
	var radius := clampf(footprint * TRUNK_RADIUS_RATIO,
		TRUNK_MIN_RADIUS, TRUNK_MAX_RADIUS)
	var trunk_height := minf(height * 0.85, 3.2)
	var body := StaticBody3D.new()
	body.name = "Collision"
	node.add_child(body)
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = radius
	cylinder.height = trunk_height
	shape.shape = cylinder
	shape.position = Vector3(authored.get_center().x,
		authored.position.y + trunk_height * 0.5, authored.get_center().z)
	body.add_child(shape)
	return body


static func _is_tree(path: String) -> bool:
	var lower := path.to_lower()
	for token in TRUNK_TOKENS:
		if lower.contains(token):
			return true
	return false


## Catifes, quadres, cobwebs, marques i decals: són plans o estan penjats a la
## paret, que ja té col·lisió pròpia.
static func _is_flat_decor(path: String) -> bool:
	var lower := path.to_lower()
	for token in ["carpet", "rug", "painting", "clock", "cobweb", "decal",
			"doormat", "poster", "grass", "fern", "algae", "moss"]:
		if lower.contains(token):
			return true
	return false

class_name BuildZone
extends Node3D
## Zona on el jugador pot construir: un volum rectangular amb terra, quatre
## parets i sostre. L'origen del node és el centre del terra i tot es calcula en
## les seves coordenades.
##
## Per crear-ne una: `BuildZone.create(pare, {...})` amb `id`, `title`, `pos`,
## `size` i, si cal, `defaults` (mobles que ja hi ha), `clear_boxes` (volums que
## han de quedar lliures, com el pas d'una porta) i els límits. El mode de
## construcció (`BuildMode`) el porta la mateixa zona.

const GROUP := &"build_zones"
const DEFAULT_PIECE_LIMIT := 90
const DEFAULT_LIGHT_LIMIT := 10
## Marge perquè el jugador compti com a dins quan és arran de paret.
const PLAYER_MARGIN := 0.15

var id: StringName = &""
var title := ""
var size := Vector3(4.0, 3.0, 4.0)
var piece_limit := DEFAULT_PIECE_LIMIT
var light_limit := DEFAULT_LIGHT_LIMIT
## Volums locals que no es poden ocupar: {"box": AABB, "flat_ok": bool}.
var clear_boxes: Array[Dictionary] = []
var mode: BuildMode
var _defaults: Array = []
var _pieces: Dictionary = {}


static func create(parent: Node, spec: Dictionary) -> BuildZone:
	var zone := BuildZone.new()
	zone.id = StringName(spec["id"])
	zone.name = "ZonaConstruccio_%s" % zone.id
	zone.title = String(spec.get("title", ""))
	zone.position = spec["pos"]
	zone.size = spec["size"]
	zone.piece_limit = int(spec.get("piece_limit", DEFAULT_PIECE_LIMIT))
	zone.light_limit = int(spec.get("light_limit", DEFAULT_LIGHT_LIMIT))
	zone._defaults = spec.get("defaults", [])
	for box in spec.get("clear_boxes", []):
		# Per terra, una catifa no barra el pas.
		zone.clear_boxes.append({"box": box, "flat_ok": true})
	zone.set_meta(StaticBatcher.KEEP_META, true)
	parent.add_child(zone)
	return zone


func _ready() -> void:
	add_to_group(GROUP)
	GameState.building.start(id, _defaults)
	for record in GameState.building.pieces(id):
		_spawn(record)
	mode = BuildMode.new()
	mode.name = "ModeConstruccio"
	mode.zone = self
	add_child(mode)


## Reserva el lloc d'un element fix de la sala (finestra, radiador, llum).
func add_obstacle(node: Node3D) -> void:
	if node == null:
		return
	var box := MansionAssets.local_aabb(node)
	# `local_aabb` ja aplica la transformació del node dins del seu pare.
	var parent := node.get_parent() as Node3D
	var to_zone := global_transform.affine_inverse()
	if parent != null:
		to_zone = to_zone * parent.global_transform
	clear_boxes.append({"box": to_zone * box, "flat_ok": false})


## Volum de la zona en coordenades locals.
func bounds() -> AABB:
	return AABB(Vector3(-size.x * 0.5, 0.0, -size.z * 0.5), size)


func contains(world_point: Vector3) -> bool:
	return bounds().grow(PLAYER_MARGIN).has_point(to_local(world_point))


# --- Consultes -----------------------------------------------------------------

func pieces() -> Array:
	return _pieces.values()


func piece(uid: int) -> BuildPiece:
	return _pieces.get(uid)


func piece_count() -> int:
	return _pieces.size()


func light_count() -> int:
	var count := 0
	for item in _pieces.values():
		if not (BuildCatalog.entry((item as BuildPiece).id)["light"] as Dictionary).is_empty():
			count += 1
	return count


func stored_count(piece_id: StringName) -> int:
	return GameState.building.stored_count(id, piece_id)


func stored_ids() -> Array[StringName]:
	return GameState.building.stored_ids(id)


## Per què no es pot construir una peça nova d'aquest tipus ("" si es pot).
func build_blocker(piece_id: StringName) -> String:
	if piece_count() >= piece_limit:
		return "La zona és plena"
	if not (BuildCatalog.entry(piece_id).get("light", {}) as Dictionary).is_empty() \
			and light_count() >= light_limit:
		return "Ja hi ha massa llums"
	if stored_count(piece_id) <= 0 and not BuildCosts.can_afford(piece_id):
		return "Et falten materials"
	return ""


# --- Canvis --------------------------------------------------------------------

## Construeix una peça nova. Gasta la del magatzem si n'hi ha; si no, materials.
func build(piece_id: StringName, xform: Transform3D, support := 0) -> BuildPiece:
	if not build_blocker(piece_id).is_empty():
		return null
	if not GameState.building.take_stored(id, piece_id) and not BuildCosts.pay(piece_id):
		return null
	var record := BuildState.make_record(piece_id, xform.origin, xform.basis.get_euler().y, support)
	GameState.building.add(id, record)
	return _spawn(record)


## Mou una peça i tot el que hi ha a sobre.
func move(uid: int, xform: Transform3D, support := 0) -> void:
	var target := piece(uid)
	if target == null:
		return
	var delta := xform * BuildState.record_transform(GameState.building.piece(id, uid)).affine_inverse()
	for other in GameState.building.dependents(id, uid):
		var record := GameState.building.piece(id, other)
		var moved := delta * BuildState.record_transform(record)
		_place(other, moved, int(record["support"]))
	_place(uid, xform, support)


func _place(uid: int, xform: Transform3D, support: int) -> void:
	GameState.building.move(id, uid, xform.origin, xform.basis.get_euler().y, support)
	var node := piece(uid)
	if node != null:
		node.transform = xform


## Per què no es pot treure una peça ("" si es pot).
func removal_blocker(uid: int) -> String:
	var target := piece(uid)
	if target != null and target.has_contents():
		return "Buida'l abans"
	for other in GameState.building.dependents(id, uid):
		if piece(other) != null and piece(other).has_contents():
			return "Buida abans el que hi ha a sobre"
	return ""


## Desa la peça al magatzem, amb tot el que hi ha a sobre.
func store(uid: int) -> bool:
	if piece(uid) == null or not removal_blocker(uid).is_empty():
		return false
	_store_dependents(uid)
	GameState.building.store(id, piece(uid).id)
	_drop(uid)
	return true


## Desmunta la peça i en torna els materials ({} si no s'ha pogut). El que hi
## havia a sobre va al magatzem.
func scrap(uid: int) -> Dictionary:
	if piece(uid) == null or not removal_blocker(uid).is_empty():
		return {}
	_store_dependents(uid)
	var refund := BuildCosts.give_refund(piece(uid).id)
	_drop(uid)
	return refund


func _store_dependents(uid: int) -> void:
	for other in GameState.building.dependents(id, uid):
		GameState.building.store(id, StringName(GameState.building.piece(id, other)["id"]))
		_drop(other)


func _drop(uid: int) -> void:
	GameState.building.remove(id, uid)
	var node := piece(uid)
	_pieces.erase(uid)
	if node != null:
		# Sense grups ni col·lisió: ja no hi és encara que s'alliberi més tard.
		remove_child(node)
		node.queue_free()


func _spawn(record: Dictionary) -> BuildPiece:
	var node := BuildPiece.create(self, id, record)
	_pieces[node.uid] = node
	return node

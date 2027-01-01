extends "res://scripts/ciutats/ciutat_desgast.gd"
## El desgast de les ciutats (`ciutat_desgast.gd`) als districtes de Ciudad Caos, que no són taules: les
## parets, els terres i els passos es llegeixen de les col·lisions ja muntades i de la fitxa del lloc.
## Les quantitats són a `ciutat_desgast_dades.gd` amb el nom del districte.

## Zones que es trepitgen: [x0, x1, z0, z1]. Ni el riu ni les vies.
const TERRES := {
	"caos_arrabal": [[-43.0, 43.0, -36.0, 42.0]],
	"caos_casco": [[-43.0, 43.0, -41.0, 49.0], [-43.0, 43.0, 79.5, 91.0]],
	"caos_ensanche": [[-43.0, 43.0, -43.0, 43.0]],
	"caos_estacion": [[-43.0, 43.0, -43.5, -4.0], [-43.0, 43.0, 29.0, 43.0]],
}
const GROUND := 0.03
## Una col·lisió més baixa que això és terra, no paret.
const STEP := 0.3
const DOOR := 2.2
const TRIGGER := 2.0
const PERSON := 1.3
const DOOR_SCRIPT := preload("res://scripts/door.gd")


static func escampa(world: Node3D, id: String, people: Node) -> void:
	if apagat or not DADES.CIUTATS.has(id):
		return
	var work := new(world, id)
	work._people(people)
	work._build(work.pla(id))


## El mateix mentre es juga: el repartiment, que és el que costa, es calcula en un altre fil.
static func escampa_a_trossos(world: Node3D, id: String, people: Object, pause: Callable) -> void:
	if apagat or not DADES.CIUTATS.has(id):
		return
	var work := new(world, id)
	await pause.call()
	if FeinaAPart.tancant: return
	work._people(people)
	_size("RV_")
	await pause.call()
	if FeinaAPart.tancant: return
	var items: Array[Dictionary] = []
	await FeinaAPart.fes(world.get_tree(), func() -> void: items.assign(work.pla(id)))
	if FeinaAPart.tancant: return
	await work._build(items, pause)


func _read_world(id: String) -> void:
	for r: Array in TERRES[id]:
		_grounds.append([Rect2(r[0], r[2], r[1] - r[0], r[3] - r[2]), GROUND])
	for raw in _world.find_children("*", "CollisionShape3D", true, false):
		var node := raw as CollisionShape3D
		var xf := _local(node)
		if node.get_parent() is Area3D:
			_keep.append([Vector2(xf.origin.x, xf.origin.z), TRIGGER, false])
			continue
		var half := Vector3.ONE * 0.5
		if node.shape is BoxShape3D:
			half = (node.shape as BoxShape3D).size * 0.5
		elif node.shape is ConcavePolygonShape3D:
			# Una muntanya de runa: tot el que ocupa és ple.
			var box := (node.shape as ConcavePolygonShape3D).get_debug_mesh().get_aabb()
			half = box.size * 0.5
			xf = xf * Transform3D(Basis.IDENTITY, box.get_center())
		elif node.shape != null:
			half = node.shape.get_debug_mesh().get_aabb().size * 0.5
		if xf.origin.y + half.y > STEP:
			_add_box(Transform3D(xf.basis.orthonormalized(), xf.origin), half * xf.basis.get_scale())
	for node in _world.find_children("*", "Node3D", true, false):
		if node.get_script() == DOOR_SCRIPT:
			var at := _local(node as Node3D)
			for d: float in [-1.0, 0.0, 1.0]:
				var p := at * Vector3(0.0, 0.0, d * DOOR)
				_keep.append([Vector2(p.x, p.z), DOOR, false])
	var arrivals: Dictionary = preload("res://scripts/locations/location_registry.gd").by_id(id).arrivals
	for key: Variant in arrivals:
		var at: Vector3 = arrivals[key]["position"]
		_keep.append([Vector2(at.x, at.z), ARRIVAL_CLEAR, false])


## La gent i per on passeja: no ha de quedar ningú dins d'una pila de runa.
func _people(spawner: Object) -> void:
	if spawner == null or not spawner.has_method("roster"):
		return
	for who: Dictionary in spawner.call("roster"):
		var route: Array = who.get("patrol_route", [who["position"]])
		for i in route.size():
			var a: Vector3 = route[i]
			var b: Vector3 = route[(i + 1) % route.size()]
			for k in maxi(1, int(a.distance_to(b))):
				var p := a.move_toward(b, k)
				_keep.append([Vector2(p.x, p.z), PERSON, false])


## Transformació respecte del món: aquí encara pot no ser a l'arbre.
func _local(node: Node3D) -> Transform3D:
	var xf := node.transform
	var up := node.get_parent()
	while up is Node3D and up != _world:
		xf = (up as Node3D).transform * xf
		up = up.get_parent()
	return xf

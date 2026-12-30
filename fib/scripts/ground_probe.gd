class_name GroundProbe
extends RefCounted
## Alçada del terra que es veu sota un punt.
##
## La col·lisió d'alguns paviments és fins a 11 cm per sota de la malla: qui s'hi
## refiava quedava amb els peus enterrats. Es busca la col·lisió i, a partir
## d'allà, la malla visible (`VisibleMeshes`), que comparteixen tots els personatges.

const UP := 0.45
const DOWN := 0.5
## Més amunt d'això ja no és paviment: és un moble, una caixa o una planta.
const MAX_LIFT := 0.16
## Pendent màxim (component vertical de la normal) que es considera terra.
const MIN_UP := 0.6

static var _visible: VisibleMeshes
static var _scenario := RID()
static var _last_work := -1


## Retorna `y` i `normal` del terra, i `exact`: fals si encara no se sap si hi ha
## una malla per sobre de la col·lisió. Buit si no hi ha terra a prop.
static func at(world: World3D, point: Vector3, exclude: Array[RID], mask: int, skip: Node) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(
		point + Vector3.UP * UP, point + Vector3.DOWN * DOWN, mask, exclude)
	var ground := world.direct_space_state.intersect_ray(query)
	if ground.is_empty() or ground["collider"] is CharacterBody3D or (ground["normal"] as Vector3).y < MIN_UP:
		return {}
	var out := {"y": (ground["position"] as Vector3).y, "normal": ground["normal"], "exact": true}
	var visible := _shared(world)
	var from := Vector3(point.x, out["y"] + MAX_LIFT, point.z)
	var to := Vector3(point.x, out["y"] - 0.01, point.z)
	var meshes := visible.between(world, from, to, [skip] as Array[Node])
	visible.prepare(meshes)
	for mesh in meshes:
		if not visible.is_ready(mesh.mesh):
			out["exact"] = false
			continue
		var hit := visible.hit(mesh, from, to)
		if not hit.is_empty() and (hit["position"] as Vector3).y > out["y"] and (hit["normal"] as Vector3).y >= MIN_UP:
			out["y"] = (hit["position"] as Vector3).y
			out["normal"] = hit["normal"]
	return out


## Prepara les malles que hi ha a la cua, un cop per fotograma encara que ho
## demani tothom.
static func work() -> void:
	var frame := Engine.get_process_frames()
	if _visible != null and frame != _last_work:
		_last_work = frame
		_visible.work()


## En canviar d'escena es comença de nou, per no retenir les malles de l'anterior.
static func _shared(world: World3D) -> VisibleMeshes:
	if _visible == null or _scenario != world.scenario:
		_visible = VisibleMeshes.new()
		_scenario = world.scenario
	return _visible

class_name WaterLevel
extends RefCounted
## On hi ha aigua i fins on arriba. Qui fa una làmina d'aigua la registra amb `add()`, i el
## jugador pregunta quanta en té a sobre els peus: fins a la cintura alenteix, i més enllà neda.

## Fondària (del peu a la superfície) a partir de la qual l'aigua comença a frenar.
const WADE_FROM := 0.25
## Fondària a partir de la qual no es toca fons: el cos sura amb el cap fora.
const SWIM_DEPTH := 1.28
## Part de la velocitat que queda amb l'aigua al coll i nedant.
const WADE_SPEED := 0.5
const SWIM_SPEED := 0.42
## Metres per segon amunt i avall, com a molt, mentre es busca la línia de flotació.
const RISE := 1.6
const SINK := 2.6
const FLOAT_PULL := 4.0
## Fins on es pot pujar des de l'aigua a una vora: del peu del nedador cap amunt.
const CLIMB_OUT := 2.05

## [{world: identificador del node, area: Rect2, y: cota}], en coordenades del node.
static var _areas: Array[Dictionary] = []


static func add(world: Node3D, area: Rect2, y: float) -> void:
	_areas.append({"world": world.get_instance_id(), "area": area, "y": y})


## Fondària d'aigua damunt d'un punt del món; 0 si és sec.
static func depth(viewer: Node3D, at: Vector3) -> float:
	var best := 0.0
	for i in range(_areas.size() - 1, -1, -1):
		var row := _areas[i]
		var world := instance_from_id(row["world"]) as Node3D
		if world == null:
			_areas.remove_at(i)
			continue
		if not world.is_inside_tree() or world.get_viewport() != viewer.get_viewport():
			continue
		var local := world.to_local(at)
		if (row["area"] as Rect2).has_point(Vector2(local.x, local.z)):
			best = maxf(best, float(row["y"]) - local.y)
	return best


## Part de la velocitat de caminar que queda amb `deep` metres d'aigua.
static func speed_factor(deep: float) -> float:
	if deep >= SWIM_DEPTH:
		return SWIM_SPEED
	return lerpf(1.0, WADE_SPEED, smoothstep(WADE_FROM, SWIM_DEPTH * 0.8, deep))


## Velocitat vertical que porta un cos que neda cap a la línia de flotació.
static func float_speed(deep: float) -> float:
	return clampf((deep - SWIM_DEPTH) * FLOAT_PULL, -SINK, RISE)

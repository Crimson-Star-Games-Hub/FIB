class_name TravelLandmark
extends Area3D
## Fita física que descobreix una ubicació i permet viatjar-hi des del mapa
## provincial. S'usa a la fita de la Platja del Naufragi i a l'entrada del
## Camp dels Vàndalos: en apropar-s'hi el jugador, `GameState` marca el lloc
## com a descobert i desbloqueja les rutes corresponents.
##
## No té cap acció ni prompt: és una àrea passiva. El nom de la ubicació surt
## de `ProvincialMapData.LOCATIONS`.

## Ubicació que descobreix aquesta fita (`naufragi`, `camp_vandals`...).
@export var location_id: StringName = &""
## Radi de detecció al voltant del node.
@export var radius: float = 5.0

var _done := false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	var shape := CollisionShape3D.new()
	shape.name = "ZonaDescoberta"
	var sphere := SphereShape3D.new()
	sphere.radius = maxf(0.5, radius)
	shape.shape = sphere
	add_child(shape)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if _done or location_id == &"":
		return
	if body == null or not body.is_in_group("player"):
		return
	var gs := get_node_or_null("/root/GameState")
	if gs == null or not gs.has_method("discover_provincial_location"):
		return
	_done = true
	gs.call("discover_provincial_location", location_id)

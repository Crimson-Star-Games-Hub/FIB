class_name VehicleYard
extends Node3D
## Posa a l'escena els vehicles del jugador que són en aquest lloc, i els torna a col·locar si es mouen.
## El crea `location_scene.gd`.

## Id de la fitxa del lloc.
var place := ""


func _ready() -> void:
	GameState.vehicles.moved.connect(_rebuild)
	_rebuild()


func _rebuild() -> void:
	for old in get_children():
		remove_child(old)
		old.queue_free()
	for id: StringName in GameState.vehicles.ids_at(place):
		var car := ParkedVehicle.new()
		car.setup(id)
		car.position = GameState.vehicles.position(id)
		car.rotation.y = GameState.vehicles.yaw(id)
		add_child(car)

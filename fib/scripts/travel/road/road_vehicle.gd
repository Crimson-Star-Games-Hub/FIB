class_name RoadVehicle
extends ParkedVehicle
## El cotxe del jugador aturat en una escena de carretera. [E] obre el panell de la vora de la carretera: ja
## és de camí, i per tant ni es reposta ni es tria destí.

var encounter: RoadEncounter


func interact() -> void:
	get_tree().call_group("hud", "open_roadside", encounter.is_clear())

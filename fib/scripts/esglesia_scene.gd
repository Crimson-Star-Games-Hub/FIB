extends "res://scripts/location_scene.gd"
## Escena de l'**interior de l'església catòlica de El Raso**.
##
## El món el genera `scripts/esglesia_world.gd` (nau, altar, vitralls i la
## porta de les catacumbes) i els fidels `scripts/esglesia_spawner.gd` (el
## rector i la congregació). Aquesta escena només prepara l'estat de joc i
## aplica l'arribada declarada a `SceneTransitions`.


func _before_arrival() -> void:
	_connect_public_act_director()


## Quan el Rector Andrés ha de pronunciar un discurs davant la congregació,
## el [E] del jugador passa pel director de l'acte públic en lloc d'obrir el
## diàleg modal normal.
func _connect_public_act_director() -> void:
	var director := get_node_or_null("ActePublicDirector")
	var spawner := get_node_or_null("NPCs")
	if director == null or spawner == null:
		return
	var priest: Variant = spawner.get("capella")
	if priest is NPC:
		(priest as NPC).interact_override = Callable(director, "try_start_for_npc")

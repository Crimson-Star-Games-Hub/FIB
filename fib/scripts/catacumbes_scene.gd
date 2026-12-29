extends "res://scripts/location_scene.gd"
## Escena de les **catacumbes de l'església de El Raso**.
##
## El món el genera `scripts/catacumbes_world.gd` (galeria, cripta, osari i
## cambra dels màrtirs). Aquesta escena prepara l'estat, marca la visita perquè
## el rector en pugui parlar i aplica l'arribada de `SceneTransitions`.


func _enter_tree() -> void:
	super()
	var dm := get_node_or_null("/root/DialogueManager")
	if dm != null and dm.has_method("set_flag"):
		dm.set_flag("catacumbes_visitades", true)

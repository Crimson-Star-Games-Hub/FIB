extends Node
## Gestor central de la interacció [E] (acció `interact` de l'InputMap).
##
## Abans cada interactuable escoltava `interact` pel seu compte i, si el
## jugador en tenia dos a prop dins del con de visió, tots dos responien alhora
## (per exemple agafar la barra de ferro i obrir la porta de sortida). Ara tots
## els interactuables s'apunten al grup `interaction_targets` i exposen
## `interaction_score(camera)` i `interact()`; aquest gestor tria NOMÉS un
## objectiu per pulsació: el més centrat a la pantalla (producte escalar més
## alt) i, si hi ha empat, el més proper a la càmera.

## Grup on es registren tots els nodes que es poden interactuar amb [E].
const TARGET_GROUP := &"interaction_targets"
## Marge de producte escalar dins del qual dos objectius es consideren igual
## de centrats i decideix la distància a la càmera (evita que el mostreig
## discret de la graella faci guanyar un objecte que només és un pèl més alt).
const DOT_TIE_EPSILON := 0.01
const InteractionAimScript := preload("res://scripts/interaction_aim.gd")


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact"):
		return
	if press_interact():
		get_viewport().set_input_as_handled()


## Comprova que el joc admet interacció i executa la del millor objectiu.
## Retorna cert si ha interactuat amb algun objecte.
func press_interact() -> bool:
	if _input_blocked():
		return false
	var cam := InteractionAimScript.player_camera()
	if cam == null:
		return false
	var target := pick_target(cam)
	if target == null:
		return false
	target.call("interact")
	return true


func _input_blocked() -> bool:
	var tree := get_tree()
	if tree == null or tree.paused:
		return true
	return bool(GameState.modal_open)


## Tria l'únic objectiu a interactuar: la puntuació més alta (més a prop del
## centre de la pantalla) i, dins `DOT_TIE_EPSILON`, el més proper a la càmera.
## Els objectius no disponibles retornen una puntuació negativa.
func pick_target(cam: Camera3D) -> Node3D:
	if cam == null or not is_inside_tree():
		return null
	var best: Node3D = null
	var best_score := -1.0
	var best_distance := INF
	for node in get_tree().get_nodes_in_group(TARGET_GROUP):
		if node == null or not is_instance_valid(node) or node.is_queued_for_deletion():
			continue
		if not (node is Node3D):
			continue
		var target := node as Node3D
		if not target.has_method("interaction_score") or not target.has_method("interact"):
			continue
		var score := float(target.call("interaction_score", cam))
		if score < 0.0:
			continue
		var distance := _target_distance(target, cam)
		if best == null:
			best = target
			best_score = score
			best_distance = distance
			continue
		if score > best_score + DOT_TIE_EPSILON:
			best = target
			best_score = score
			best_distance = distance
		elif absf(score - best_score) <= DOT_TIE_EPSILON and distance < best_distance:
			best = target
			best_score = score
			best_distance = distance
	return best


func _target_distance(target: Node3D, cam: Camera3D) -> float:
	if target.has_method("interaction_distance"):
		return float(target.call("interaction_distance", cam))
	return cam.global_position.distance_to(target.global_position)

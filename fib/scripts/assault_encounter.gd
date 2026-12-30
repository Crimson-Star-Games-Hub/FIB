class_name AssaultEncounter
extends Node
## Director reusable d'un **assalt amb acompanyants**.
##
## Un encontre té un bàndol aliat (els acompanyants del jugador), un bàndol
## enemic (NPCs hostils) i dos flags persistents: `in_progress_flag` (l'assalt
## està actiu) i `victory_flag` (l'assalt s'ha guanyat). Quan moren tots els
## enemics, l'encontre tanca els acompanyants i activa el flag de victòria.
##
## El fan servir `ajuntament_spawner.gd` (assalt dels Vàndalos a l'Ajuntament)
## i `camp_spawner.gd` (assalt dels guàrdies del Raso al camp). Per afegir-ne
## un de nou només cal instanciar-lo, registrar enemics i acompanyants i cridar
## `begin()`.

signal victory(encounter: AssaultEncounter)

var encounter_id: StringName = &""
var ally_team: StringName = &"player"
var enemy_team: StringName = &"enemy"
var in_progress_flag := &""
var victory_flag := &""
var enemies: Array[NPC] = []
var companions: Array[NPC] = []
## Acompanyant que ha de quedar-se en un lloc concret per parlar en acabar.
var primary_companion: NPC = null
var post_victory_position := Vector3.ZERO
var post_victory_yaw := 0.0

var _active := false
var _finished := false


func configure(p_id: StringName, p_ally_team: StringName, p_enemy_team: StringName,
		p_in_progress_flag: StringName, p_victory_flag: StringName) -> void:
	encounter_id = p_id
	ally_team = p_ally_team
	enemy_team = p_enemy_team
	in_progress_flag = p_in_progress_flag
	victory_flag = p_victory_flag


## Registra un NPC com a enemic de l'encontre.
func track_enemy(npc: NPC) -> void:
	if npc == null or enemies.has(npc):
		return
	enemies.append(npc)
	# En una batalla tothom hi entra: ningú no es queda esperant que el trobin.
	npc.relentless = true
	if not npc.died.is_connected(_on_npc_died):
		npc.died.connect(_on_npc_died)


## Registra un NPC com a acompanyant. `essential` evita que mori (queda a 1 PV).
func track_companion(npc: NPC, essential: bool = false) -> void:
	if npc == null or companions.has(npc):
		return
	npc.make_companion(ally_team, essential)
	companions.append(npc)
	if not npc.died.is_connected(_on_npc_died):
		npc.died.connect(_on_npc_died)


func set_primary_companion(npc: NPC, end_position: Vector3 = Vector3.ZERO,
		end_yaw: float = 0.0) -> void:
	primary_companion = npc
	post_victory_position = end_position
	post_victory_yaw = end_yaw


## Comença el combat: tots els enemics vius es tornen hostils.
func begin() -> void:
	if _active or _finished:
		return
	_active = true
	for raw in enemies:
		var enemy := raw as NPC
		if enemy != null and is_instance_valid(enemy) and not enemy.is_dead():
			enemy.make_hostile()
	_check_victory()


func is_active() -> bool:
	return _active and not _finished


func is_finished() -> bool:
	return _finished


func alive_enemy_count() -> int:
	var alive := 0
	for raw in enemies:
		var enemy := raw as NPC
		if enemy != null and is_instance_valid(enemy) and not enemy.is_dead():
			alive += 1
	return alive


func _on_npc_died(_npc: Node) -> void:
	call_deferred("_check_victory")


func _check_victory() -> void:
	if not _active or _finished:
		return
	if alive_enemy_count() > 0:
		return
	_finish()


func _finish() -> void:
	_finished = true
	var dm := _dialogue_manager()
	if dm != null:
		if in_progress_flag != &"":
			dm.set_flag(String(in_progress_flag), false)
		if victory_flag != &"":
			dm.set_flag(String(victory_flag), true)
	for raw in companions:
		var companion := raw as NPC
		if companion == null or not is_instance_valid(companion) or companion.is_dead():
			continue
		companion.end_companion()
		if companion == primary_companion and post_victory_position != Vector3.ZERO:
			companion.global_position = post_victory_position
			companion.rotation.y = post_victory_yaw
	victory.emit(self)


func _dialogue_manager() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("DialogueManager")

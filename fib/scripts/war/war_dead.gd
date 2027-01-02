class_name WarDead
extends RefCounted
## Cossos d'un combat llarg: se'n queden a terra uns quants i, quan n'hi ha massa, es treuen els més vells que el
## jugador no té a prop.

const KEEP_NEAR := 16.0

var limit := 26
var _bodies: Array[NPC] = []


func _init(p_limit := 26) -> void:
	limit = p_limit


func add(npc: NPC, tree: SceneTree) -> void:
	_bodies.append(npc)
	if _bodies.size() <= limit:
		return
	var player := tree.get_first_node_in_group("player") as Node3D
	for i in _bodies.size() - limit / 2:
		var old := _bodies[i]
		if not is_instance_valid(old):
			_bodies.remove_at(i)
			return
		if player == null or old.global_position.distance_to(player.global_position) > KEEP_NEAR:
			_bodies.remove_at(i)
			if old.corpse_loot() != null:
				old.corpse_loot().queue_free()
			old.queue_free()
			return

class_name NpcPersistence
extends RefCounted
## Ajudant de persistència de mort per als NPCs amb `persistent_id`.
##
## Consulta el registre `GameState.dead_enemies` abans de crear un NPC:
##   - `"alive"`: no consta com a mort, es crea normalment.
##   - `"corpse"`: va morir en aquesta mateixa escena; es crea com a cadàver
##     saquejable a la posició on va caure.
##   - `"absent"`: va morir en una altra escena (p. ex. la Pilar, que apareix
##     al carrer i a l'església); aquí no s'ha de crear ni viu ni cadàver.

const DEFAULT_SCENE_KEY := ""


## Ruta de l'escena actual (buit en tests o escenes sense fitxer).
static func scene_path_for(node: Node) -> String:
	if node == null or not node.is_inside_tree():
		return DEFAULT_SCENE_KEY
	var tree := node.get_tree()
	if tree == null or tree.current_scene == null:
		return DEFAULT_SCENE_KEY
	return tree.current_scene.scene_file_path


## Aplica l'estat persistent a `npc` abans d'afegir-lo a l'arbre.
static func apply(npc: NPC, gs: Node, scene_path: String) -> String:
	if npc == null or npc.persistent_id == &"" or gs == null:
		return "alive"
	if not gs.has_method("get_dead_enemy"):
		return "alive"
	var record: Dictionary = gs.call("get_dead_enemy", npc.persistent_id)
	if record.is_empty():
		return "alive"
	var record_scene := String(record.get("scene", ""))
	if record_scene != "" and scene_path != "" and record_scene != scene_path:
		return "absent"
	npc.spawn_as_corpse = true
	npc.position = record.get("position", npc.position) as Vector3
	npc.rotation.y = float(record.get("yaw", npc.rotation.y))
	return "corpse"


## Cert si el registre de mort és d'aquesta escena (o d'un guardat antic sense escena).
static func died_in_scene(gs: Node, persistent_id: StringName, scene_path: String) -> bool:
	if gs == null or persistent_id == &"" or not gs.has_method("get_dead_enemy"):
		return false
	var record: Dictionary = gs.call("get_dead_enemy", persistent_id)
	if record.is_empty():
		return false
	var record_scene := String(record.get("scene", ""))
	return record_scene == "" or scene_path == "" or record_scene == scene_path

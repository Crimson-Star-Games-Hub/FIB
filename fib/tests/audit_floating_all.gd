extends SceneTree
## Auditoria general d'assets flotants.
##
## Instancia cada escena 3D del joc, espera que els builders i els dressers
## hagin creat els props i comprova que cada MeshInstance3D toqui el terra o
## una altra malla (parets, sostre, mobles, taules...). Els actors dinàmics
## (jugador, NPCs, gossos, HUD, postprocés) queden fora perquè no són decoració.
##
## Ús: godot --headless --path . --script res://tests/audit_floating_all.gd
## Sortida: una línia per escena i una línia per cada malla sospitosa.

const SCENES := [
	["mansió", "res://scenes/main.tscn"],
	["hospital", "res://scenes/game.tscn"],
	["El Raso", "res://scenes/raso.tscn"],
	["clavegueram", "res://scenes/clavegueram.tscn"],
	["búnker", "res://scenes/bunker.tscn"],
	["ajuntament", "res://scenes/ajuntament.tscn"],
	["motel", "res://scenes/motel.tscn"],
	["església", "res://scenes/esglesia.tscn"],
	["catacumbes", "res://scenes/catacumbes.tscn"],
	["fàbrica conserves", "res://scenes/fabrica_conserves.tscn"],
	["fàbrica hierros", "res://scenes/fabrica_hierros.tscn"],
	["fàbrica tèxtils", "res://scenes/fabrica_textiles.tscn"],
]
const EXCLUDE_NAMES := [
	"Player", "HUD", "PostProcess", "NPCs", "NPCSpawner", "GossosMutants",
	"MutantDogSpawner", "Sentinelles", "WeaponViewmodel", "Sunlight", "Moonlight",
]
const FLOOR_TOLERANCE := 0.06
const CONTACT_TOLERANCE := 0.05


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var total_floating := 0
	for entry in SCENES:
		var label: String = entry[0]
		var path: String = entry[1]
		if not ResourceLoader.exists(path):
			print("=== %s: no existeix %s" % [label, path])
			continue
		var packed: PackedScene = load(path)
		if packed == null:
			print("=== %s: no s'ha pogut carregar" % label)
			continue
		var scene: Node = packed.instantiate()
		root.add_child(scene)
		await process_frame
		await process_frame
		var boxes: Array = []
		_collect(scene, boxes)
		var floating: Array = []
		for i in range(boxes.size()):
			var a: AABB = boxes[i][0]
			if a.position.y <= FLOOR_TOLERANCE:
				continue
			var supported := false
			for j in range(boxes.size()):
				if i == j:
					continue
				var b: AABB = boxes[j][0]
				if b.grow(CONTACT_TOLERANCE).intersects(a):
					supported = true
					break
			if not supported:
				floating.append(boxes[i])
		print("=== %s: %d malles, %d flotants" % [label, boxes.size(), floating.size()])
		for item in floating:
			var a: AABB = item[0]
			printerr("FLOTANT %s | %s | parent=%s | minY=%.3f maxY=%.3f center=%s size=%s" % [
				label, item[1], item[2], a.position.y, a.end.y, str(a.get_center()), str(a.size),
			])
		total_floating += floating.size()
		root.remove_child(scene)
		scene.queue_free()
		await process_frame
	print("=== TOTAL FLOTANTS: %d ===" % total_floating)
	quit(0)


func _collect(node: Node, out: Array) -> void:
	var node_name := String(node.name)
	if node_name in EXCLUDE_NAMES:
		return
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null and mi.is_visible_in_tree():
			var world_aabb: AABB = mi.global_transform * mi.get_aabb()
			var parent_name := str(mi.get_parent().name) if mi.get_parent() != null else "?"
			out.append([world_aabb, str(mi.get_path()), parent_name])
	for child in node.get_children():
		_collect(child, out)

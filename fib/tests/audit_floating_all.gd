extends SceneTree
## Auditoria general d'assets flotants.
##
## Instancia cada escena 3D i recull les malles ABANS que el StaticBatcher les
## fusioni: després, una malla fa tota la sala i sempre toca alguna cosa. Les
## malles que es toquen s'ajunten en un grup; un grup que no arriba ni al terra
## ni a cap peça gran (paret, forjat, terreny) flota.
##
## Els actors dinàmics (jugador, NPCs, HUD...) i el que ha de volar (`FLYING`)
## queden fora.
##
## Ús: godot --headless --path . --script res://tests/audit_floating_all.gd -- [filtre]
## Sortida: una línia per escena i una línia per cada grup sospitós.

const LOCATIONS := preload("res://scripts/locations/location_registry.gd")
const EXCLUDE_NAMES := [
	"Player", "HUD", "PostProcess", "NPCs", "NPCSpawner", "GossosMutants",
	"MutantDogSpawner", "Sentinelles", "WeaponViewmodel", "Sunlight", "Moonlight",
	"ArrabalSpawner", "CascoSpawner", "EnsancheSpawner", "EstacionSpawner",
]
## Drons, cel, partícules i llums sense suport visible fet expressament.
const FLYING := ["Drone", "Cel", "Sky", "Ocell", "AmbientLife", "Fum", "Boira"]
## Conté «Cel» però és obra: el cel ras de l'hospital.
const NOT_FLYING := ["CelRas"]
const FLOOR_TOLERANCE := 0.06
## Marge dels separadors: un rètol a 10 cm del mur es veu muntat, no flotant.
const CONTACT_TOLERANCE := 0.10
## Una peça amb un costat així de llarg és estructura i aguanta les altres.
const ANCHOR_EDGE := 6.0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var filter := ""
	if OS.get_cmdline_user_args().size() > 0:
		filter = OS.get_cmdline_user_args()[0]
	var total := 0
	for def in LOCATIONS.all():
		var id := String(def.id)
		var path := String(def.scene)
		if filter != "" and not (path.contains(filter) or id.contains(filter)):
			continue
		var packed := load(path) as PackedScene
		if packed == null:
			continue
		var scene: Node = packed.instantiate()
		root.add_child(scene)
		var parts: Array = []
		_collect(scene, parts)
		var floating := _floating_groups(parts)
		print("=== %s: %d malles, %d flotants" % [id, parts.size(), floating.size()])
		for group in floating:
			var box: AABB = group[0]
			var gap := _nearest_gap(box, parts)
			print("FLOTANT %s | %s | %s | malles=%d | minY=%.2f centre=(%.2f, %.2f, %.2f) mida=(%.2f, %.2f, %.2f)" % [
				id, group[1], gap, group[2], box.position.y, box.get_center().x, box.get_center().y,
				box.get_center().z, box.size.x, box.size.y, box.size.z])
		total += floating.size()
		root.remove_child(scene)
		scene.queue_free()
		await process_frame
	print("=== TOTAL FLOTANTS: %d ===" % total)
	quit(0)


## Ajunta les peces que es toquen (ordenades per X per no comparar-les totes) i
## retorna [capsa, nom, nombre de malles] de cada grup sense suport.
func _floating_groups(parts: Array) -> Array:
	parts.sort_custom(func(a, b): return a[0].position.x < b[0].position.x)
	var parent := PackedInt32Array()
	for i in parts.size():
		parent.append(i)
	var active: Array[int] = []
	for i in parts.size():
		var box: AABB = (parts[i][0] as AABB).grow(CONTACT_TOLERANCE)
		var still: Array[int] = []
		for j in active:
			var other: AABB = parts[j][0]
			if other.end.x < box.position.x:
				continue
			still.append(j)
			if box.intersects(other):
				parent[_root_of(parent, i)] = _root_of(parent, j)
		still.append(i)
		active = still
	var groups := {}
	for i in parts.size():
		var r := _root_of(parent, i)
		var box: AABB = parts[i][0]
		var anchored := box.position.y <= FLOOR_TOLERANCE or maxf(box.size.x, box.size.z) >= ANCHOR_EDGE
		if not groups.has(r):
			groups[r] = [box, parts[i][1], 0, false]
		groups[r][0] = (groups[r][0] as AABB).merge(box)
		groups[r][2] += 1
		groups[r][3] = groups[r][3] or anchored
	return groups.values().filter(func(g): return not g[3])


## Separació per eixos (en cm) fins a la peça de fora del grup que té més a prop.
func _nearest_gap(box: AABB, parts: Array) -> String:
	var best := INF
	var out := Vector3.ZERO
	for part in parts:
		var other: AABB = part[0]
		if box.grow(0.001).encloses(other):
			continue
		var gap := Vector3.ZERO
		for axis in 3:
			if other.position[axis] > box.end[axis]:
				gap[axis] = other.position[axis] - box.end[axis]
			elif other.end[axis] < box.position[axis]:
				gap[axis] = other.end[axis] - box.position[axis]
		if gap.length() < best:
			best = gap.length()
			out = gap * 100.0
	return "a (%.0f, %.0f, %.0f) cm" % [out.x, out.y, out.z]


func _root_of(parent: PackedInt32Array, i: int) -> int:
	while parent[i] != i:
		i = parent[i]
	return i


func _collect(node: Node, out: Array) -> void:
	var node_name := String(node.name)
	if node_name in EXCLUDE_NAMES:
		return
	for word in FLYING:
		if node_name.contains(word) and not NOT_FLYING.any(func(w): return node_name.contains(w)):
			return
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null and mi.is_visible_in_tree():
			out.append([mi.global_transform * mi.get_aabb(), str(mi.get_path()).replace("/root/", "")])
	for child in node.get_children():
		_collect(child, out)

extends SceneTree
## Auditoria de col·locació d'assets (encavalcaments i pas per les portes).
##
## Instancia cada escena 3D i recull la geometria ABANS que el fusionador
## (StaticBatcher) la ajunti en una sola malla. Els props són els embolcalls
## marcats pels carregadors de kits amb el metacamp `fib_asset`; la resta de
## malles són estructurals.
##
## També comprova amb consultes físiques que les portes interactives tinguin
## un costat/pas lliure i que les obertures interiors de l'Hospital no quedin
## tapades per props.
##
## Ús: godot --headless --path . --script res://tests/audit_overlaps_all.gd [filtre]

const SCENES := [
	["mansió", "res://scenes/main.tscn"],
	["hospital", "res://scenes/game.tscn"],
	["El Raso", "res://scenes/raso.tscn"],
	["clavegueram", "res://scenes/clavegueram.tscn"],
	["búnker", "res://scenes/bunker.tscn"],
	["ajuntament", "res://scenes/ajuntament.tscn"],
	["casa Raso", "res://scenes/casa_raso.tscn"],
	["motel", "res://scenes/motel.tscn"],
	["església", "res://scenes/esglesia.tscn"],
	["catacumbes", "res://scenes/catacumbes.tscn"],
	["fàbrica conserves", "res://scenes/fabrica_conserves.tscn"],
	["fàbrica hierros", "res://scenes/fabrica_hierros.tscn"],
	["fàbrica tèxtils", "res://scenes/fabrica_textiles.tscn"],
	["platja", "res://scenes/platja_naufragi.tscn"],
	["camp dels Vàndalos", "res://scenes/camp_vandals.tscn"],
	["Ciudad Caos · El Arrabal", "res://scenes/caos_arrabal.tscn"],
	["Ciudad Caos · El Casco Viejo", "res://scenes/caos_casco.tscn"],
	["Ciudad Caos · Hospital de la Caridad", "res://scenes/caos_caridad.tscn"],
	["Ciudad Caos · El Coso", "res://scenes/caos_coso.tscn"],
	["Ciudad Caos · El Ensanche", "res://scenes/caos_ensanche.tscn"],
	["Ciudad Caos · Embaixada de la CdE", "res://scenes/caos_embajada.tscn"],
	["Ciudad Caos - La Estacion", "res://scenes/caos_estacion.tscn"],
	["Ciudad Caos - Almacen", "res://scenes/caos_almacen.tscn"],
]
const EXCLUDE_NAMES := [
	"Player", "HUD", "PostProcess", "NPCs", "NPCSpawner", "GossosMutants",
	"MutantDogSpawner", "WeaponViewmodel", "Sunlight", "Moonlight",
	"DroneFlyby", "DecalPass", "HeroDressing", "AmbientLife", "ArrabalSpawner",
	"CascoSpawner", "EnsancheSpawner", "EstacionSpawner",
]
const MIN_OVERLAP := 0.12
const MIN_VOLUME := 0.02
## Gaps interiors de l'Hospital Central (axis, coordenada del mur, inici, final).
const HOSPITAL_GAPS := [
	[0, -8.0, -20.0, -15.0], [0, -8.0, 8.0, 12.0], [0, -8.0, 20.0, 24.0],
	[0, 8.0, -22.0, -18.0], [0, 8.0, -5.0, -1.0], [0, 8.0, 10.0, 13.79], [0, 8.0, 23.0, 26.0],
	[1, -6.0, -24.0, -20.0], [1, -6.0, 16.0, 20.0],
	[1, 14.0, -26.0, -22.0], [1, 14.0, 12.0, 16.0],
	[0, 20.0, 18.0, 22.0],
	[0, -20.0, 18.0, 22.0],
]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var filter := ""
	if OS.get_cmdline_user_args().size() > 0:
		filter = OS.get_cmdline_user_args()[0]
	for entry in SCENES:
		var label: String = entry[0]
		var path: String = entry[1]
		if filter != "" and not (path.contains(filter) or label.contains(filter)):
			continue
		if not ResourceLoader.exists(path):
			continue
		var packed: PackedScene = load(path)
		if packed == null:
			continue
		var scene: Node = packed.instantiate()
		root.add_child(scene)
		# Recollim la geometria abans del `process_frame` en què StaticBatcher fusiona.
		var props: Array = []
		var structural: Array = []
		_collect_props(scene, props)
		_collect_structural(scene, structural)
		var hits: Array = []
		for i in range(props.size()):
			for j in range(i + 1, props.size()):
				var inter: AABB = (props[i][0] as AABB).intersection(props[j][0])
				if _clip(inter):
					hits.append(["prop-prop", props[i][1], props[j][1], inter])
		for i in range(props.size()):
			for j in range(structural.size()):
				var inter: AABB = (props[i][0] as AABB).intersection(structural[j][0])
				if _clip(inter):
					hits.append(["prop-struct", props[i][1], structural[j][1], inter])
		hits.sort_custom(func(a, b): return _volume(a[3]) > _volume(b[3]))
		print("=== %s: %d props, %d estructures, %d encavalcaments" % [
			label, props.size(), structural.size(), hits.size()])
		for h in hits:
			var inter: AABB = h[3]
			printerr("CLIP %s | %s | A=%s | B=%s | int=%s | vol=%.3f" % [
				label, h[0], h[1], h[2], _fmt(inter.size), _volume(inter)])
		await physics_frame
		await physics_frame
		var space := (scene as Node3D).get_world_3d().direct_space_state
		var blocked_doors := _check_doors(scene, space, label)
		if String(path).ends_with("game.tscn"):
			blocked_doors += _check_hospital_gaps(space)
		if blocked_doors > 0:
			printerr("PORTES BLOQUEJADES %s: %d" % [label, blocked_doors])
		root.remove_child(scene)
		scene.queue_free()
		await process_frame
	quit(0)


# ----------------------------------------------------------------------------
#  Recollida de geometria
# ----------------------------------------------------------------------------

func _collect_props(node: Node, out: Array) -> void:
	if _is_excluded(node):
		return
	if node is Node3D and node.has_meta(&"fib_asset"):
		var box := _subtree_aabb(node)
		if box.size.length_squared() > 0.0001:
			out.append([box, _prop_label(node)])
		return
	for child in node.get_children():
		_collect_props(child, out)


func _collect_structural(node: Node, out: Array) -> void:
	if _is_excluded(node):
		return
	if node.has_meta(&"fib_envelope"):
		_collect_envelope(node.get_parent(), out)
		return
	if node is Node3D and node.has_meta(&"fib_asset"):
		return
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null and mi.is_visible_in_tree():
			out.append([mi.global_transform * mi.get_aabb(), str(mi.get_path()).replace("/root/", "")])
	for child in node.get_children():
		_collect_structural(child, out)


## Una closca sencera (parets o cel ras en una sola malla) té un AABB que ocupa
## tota la sala: s'hi comproven les caixes de col·lisió que l'acompanyen.
func _collect_envelope(parent: Node, out: Array) -> void:
	for col in parent.find_children("*", "CollisionShape3D", true, false):
		var box := (col as CollisionShape3D).shape as BoxShape3D
		var label := str(col.get_path()).replace("/root/", "")
		if box != null and not _inside_prop(col) and not out.any(func(e): return e[1] == label):
			out.append([(col as Node3D).global_transform * AABB(-box.size * 0.5, box.size), label])


## La col·lisió d'un moble no és estructura: sempre es toca amb el mateix moble.
func _inside_prop(node: Node) -> bool:
	var parent := node.get_parent()
	while parent != null:
		if parent.has_meta(&"fib_asset"):
			return true
		parent = parent.get_parent()
	return false


func _subtree_aabb(node: Node) -> AABB:
	var out := AABB()
	var any := false
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			out = mi.global_transform * mi.get_aabb()
			any = true
	for child in node.get_children():
		var sub := _subtree_aabb(child)
		if sub.size.length_squared() > 0.0001:
			out = sub if not any else out.merge(sub)
			any = true
	return out


func _prop_label(node: Node) -> String:
	var inst := ""
	for child in node.get_children():
		if String(child.name).begins_with("Hero_"):
			inst = String(child.name)
			break
	if inst.is_empty():
		inst = String(node.name)
	var pos := (node as Node3D).global_position
	return "%s @%s" % [inst, _fmt(pos)]


func _is_excluded(node: Node) -> bool:
	var n := node
	while n != null:
		if String(n.name) in EXCLUDE_NAMES:
			return true
		n = n.get_parent()
	return false


# ----------------------------------------------------------------------------
#  Portes i obertures
# ----------------------------------------------------------------------------

func _check_doors(scene: Node, space: PhysicsDirectSpaceState3D, label: String) -> int:
	var blocked := 0
	for door in _find_doors(scene):
		var d3 := door as Node3D
		if d3 == null or absf(d3.global_transform.basis.x.y) > 0.3:
			continue
		var xf := d3.global_transform
		var width: float = float(d3.get("width"))
		var height: float = float(d3.get("height"))
		var scene_path := String(d3.get("scene_path")) if d3.get("scene_path") != null else ""
		var placeholder := String(d3.get("placeholder_message")) if d3.get("placeholder_message") != null else ""
		if not placeholder.is_empty():
			continue
		var max_lat := maxf(0.0, width * 0.5 - 0.35)
		var blockers := {}
		var passable := false
		if not scene_path.is_empty():
			passable = _side_clear(space, door, xf, height, max_lat, 7, [0.4, 0.8, 1.2], blockers) \
				or _side_clear(space, door, xf, height, max_lat, 7, [-0.4, -0.8, -1.2], blockers)
		else:
			passable = _side_clear(space, door, xf, height, max_lat, 7, [-1.0, -0.5, 0.0, 0.5, 1.0], blockers)
		if not passable:
			blocked += 1
			printerr("PORTAL BLOQUEJAT %s | %s @%s | %s" % [label, String(d3.name), _fmt(xf.origin), str(blockers.keys())])
	return blocked


func _side_clear(space: PhysicsDirectSpaceState3D, door: Node, xf: Transform3D,
		height: float, max_lat: float, lanes: int, zs: Array, blockers: Dictionary) -> bool:
	for li in range(lanes):
		var lx := 0.0 if lanes <= 1 else -max_lat + 2.0 * max_lat * float(li) / float(lanes - 1)
		var clear := true
		for z in zs:
			var p_world := xf * Vector3(lx, -height * 0.5 + 0.95, float(z))
			var sphere := SphereShape3D.new()
			sphere.radius = 0.30
			var query := PhysicsShapeQueryParameters3D.new()
			query.shape = sphere
			query.transform = Transform3D(Basis.IDENTITY, p_world)
			query.collision_mask = 1
			var hits: Array = space.intersect_shape(query, 8)
			for hit in hits:
				var collider = hit.get("collider")
				if collider == null or _is_descendant(collider, door):
					continue
				var n: Node = collider
				var dynamic := false
				while n != null:
					if String(n.name) in ["Player", "NPCs", "GossosMutants", "MutantDogSpawner"]:
						dynamic = true
						break
					n = n.get_parent()
				if dynamic:
					continue
				clear = false
				blockers[String(collider.get_path())] = true
		if clear:
			return true
	return false


func _find_doors(node: Node) -> Array:
	var out: Array = []
	if node.get_script() != null and node.has_method("_toggle") and node.get("width") != null:
		out.append(node)
	for child in node.get_children():
		out.append_array(_find_doors(child))
	return out


func _check_hospital_gaps(space: PhysicsDirectSpaceState3D) -> int:
	var blocked := 0
	for gap in HOSPITAL_GAPS:
		var axis: int = int(gap[0])
		var wall: float = float(gap[1])
		var lo: float = float(gap[2])
		var hi: float = float(gap[3])
		var max_lat := maxf(0.0, (hi - lo) * 0.5 - 0.35)
		var clear := false
		for li in range(11):
			var lat := 0.0 if max_lat <= 0.0 else -max_lat + 2.0 * max_lat * float(li) / 10.0
			var along := (lo + hi) * 0.5 + lat
			var lane_clear := true
			for d in [-1.2, -0.6, 0.0, 0.6, 1.2]:
				var p := Vector3(wall + float(d), 0.95, along) if axis == 0 else Vector3(along, 0.95, wall + float(d))
				var sphere := SphereShape3D.new()
				sphere.radius = 0.32
				var query := PhysicsShapeQueryParameters3D.new()
				query.shape = sphere
				query.transform = Transform3D(Basis.IDENTITY, p)
				query.collision_mask = 1
				var hits: Array = space.intersect_shape(query, 8)
				for hit in hits:
					var collider = hit.get("collider")
					if collider == null:
						continue
					var n: Node = collider
					var ignored := false
					while n != null:
						if String(n.name) in ["Player", "NPCs", "GossosMutants", "MutantDogSpawner"]:
							ignored = true
							break
						# Les portes interactives es poden obrir; el seu propi test
						# de portal comprova que el pas quedi lliure.
						if n.get_script() != null and n.has_method("_toggle") and n.get("width") != null:
							ignored = true
							break
						n = n.get_parent()
					if ignored:
						continue
					lane_clear = false
			if lane_clear:
				clear = true
				break
		if not clear:
			blocked += 1
			printerr("OBERTURA BLOQUEJADA hospital | axis=%d wall=%.1f range=[%.1f, %.1f]" % [axis, wall, lo, hi])
	return blocked


func _is_descendant(node: Node, ancestor: Node) -> bool:
	var n := node
	while n != null:
		if n == ancestor:
			return true
		n = n.get_parent()
	return false


func _clip(inter: AABB) -> bool:
	return inter.size.x >= MIN_OVERLAP and inter.size.y >= MIN_OVERLAP \
		and inter.size.z >= MIN_OVERLAP and _volume(inter) >= MIN_VOLUME


func _volume(a: AABB) -> float:
	return a.size.x * a.size.y * a.size.z


func _fmt(v: Vector3) -> String:
	return "(%.2f, %.2f, %.2f)" % [v.x, v.y, v.z]

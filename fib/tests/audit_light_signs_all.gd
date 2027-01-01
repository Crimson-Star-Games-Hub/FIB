extends SceneTree
## Auditoria de llums i rètols: cap aplic, làmpada, fanal ni llum no pot
## quedar dins, darrere o encavalcat amb un rètol, placa o cartell.
##
## Instancia cada escena 3D abans que StaticBatcher fusioni les malles, recull
## l'AABB de cada rètol (placa + text) i l'AABB de cada llum o peça d'enllumenat
## (embolcalls `fib_asset` amb un Light3D, o malles de llum/aplic identificades
## pel nom) i comprova que no es toquin.
##
## Ús: godot --headless --path . --script res://tests/audit_light_signs_all.gd [filtre]
## Exemple: ... -- motel   (només una escena)
## Sortida: una línia per escena i una línia per cada conflicte. Codi 1 si n'hi ha.

const SCENES := [
	["Carretera", "res://scenes/carretera.tscn"],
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
	"MutantDogSpawner", "Sentinelles", "WeaponViewmodel", "Sunlight", "Moonlight",
	"DroneFlyby", "DecalPass", "HeroDressing", "AmbientLife", "ArrabalSpawner",
	"CascoSpawner", "EnsancheSpawner", "EstacionSpawner",
]
## Mínim solapament per eix per considerar que una llum trepitja un rètol.
## Es petit perquè una peça de paret i una placa són primes i gairebé
## coplanars: un encavalcament de 2 cm ja es veu a la paret.
const MIN_OVERLAP := 0.01
## Noms d'embolcalls que identifiquen una peça d'enllumenat.
const FIXTURE_TOKENS := [
	"sconce", "ceilinglamp", "ceiling_lamp", "ceilinglight", "ceiling_light",
	"walllamp", "wall_lamp", "walllight", "wall_light", "emergencylight",
	"emergency_light", "lampada", "lantern", "lanterna", "chandelier",
	"lampadari", "lampshade", "aplique", "luminaire", "fanal", "farola",
	"lamp",
]
const CONTAINER_NAMES := [
	"llums", "lights", "lighting", "il·luminacio", "iluminacio",
]

var _total := 0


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
		var signs: Array = []
		var fixtures: Array = []
		var fixture_groups := {}
		_collect_light_fixture_groups(scene, fixture_groups)
		_collect_signs(scene, signs)
		_collect_fixtures(scene, fixtures, {}, fixture_groups)
		var hits: Array = []
		for s in signs:
			for f in fixtures:
				var inter: AABB = (s[0] as AABB).intersection(f[0] as AABB)
				if inter.size.x >= MIN_OVERLAP and inter.size.y >= MIN_OVERLAP \
						and inter.size.z >= MIN_OVERLAP:
					hits.append([s, f, inter])
		print("=== LLUMS/RÈTOLS %s: %d rètols, %d llums, %d encavalcaments" % [
			label, signs.size(), fixtures.size(), hits.size()])
		for h in hits:
			var s: Array = h[0]
			var f: Array = h[1]
			var inter: AABB = h[2]
			printerr("LLUM-DINS-RETOL %s | rètol='%s' @%s | llum=%s | int=%s" % [
				label, String(s[1]), _fmt((s[0] as AABB).get_center()),
				String(f[1]), _fmt(inter.size)])
		_total += hits.size()
		root.remove_child(scene)
		scene.queue_free()
		await process_frame
	print("=== TOTAL LLUMS SOBRE RÈTOLS: %d ===" % _total)
	quit(1 if _total > 0 else 0)


func _collect_signs(node: Node, out: Array) -> void:
	if _is_excluded(node):
		return
	if node is MeshInstance3D and node.has_meta(&"sign_text"):
		var face := node as MeshInstance3D
		var fm := face.material_override as StandardMaterial3D
		var is_billboard := fm != null and fm.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED
		if face.is_visible_in_tree() and face.mesh != null and not is_billboard:
			var text := String(face.get_meta(&"sign_text"))
			if not text.strip_edges().is_empty():
				out.append([_face_aabb(face), text])
	if node is Label3D:
		var label := node as Label3D
		if label.is_visible_in_tree() and not label.text.strip_edges().is_empty() \
				and label.billboard == BaseMaterial3D.BILLBOARD_DISABLED:
			out.append([_sign_aabb(label), label.text])
	for child in node.get_children():
		_collect_signs(child, out)


func _face_aabb(face: MeshInstance3D) -> AABB:
	var out: AABB = face.global_transform * face.get_aabb()
	var parent := face.get_parent() as Node3D
	if parent != null and not parent.has_meta(&"fib_asset"):
		var meshes := parent.find_children("*", "MeshInstance3D", true, false)
		if meshes.size() > 0 and meshes.size() <= 12 and parent.get_child_count() <= 16:
			var plate := AABB()
			var any := false
			for m in meshes:
				var mi := m as MeshInstance3D
				if mi.mesh == null:
					continue
				var a: AABB = mi.global_transform * mi.get_aabb()
				plate = a if not any else plate.merge(a)
				any = true
			if any and plate.size.x < 15.0 and plate.size.y < 8.0 and plate.size.z < 6.0:
				out = out.merge(plate)
	return out


func _sign_aabb(label: Label3D) -> AABB:
	# Caixa aproximada del text (les Label3D no exposen un AABB de malla).
	var font_h := maxf(0.12, float(label.font_size) * label.pixel_size)
	var lines := label.text.split("\n")
	var max_chars := 1
	for line in lines:
		max_chars = maxi(max_chars, line.length())
	var text_size := Vector3(maxf(0.25, float(max_chars) * font_h * 0.62),
		maxf(0.20, float(lines.size()) * font_h * 1.25), 0.08)
	var text_box := AABB(-text_size * 0.5, text_size)
	var out := _transformed_aabb(label.global_transform, text_box)
	# Si el pare és el node del rètol (placa + rivets + Label3D), l'AABB de la
	# placa És més fiable que l'estimació del text.
	var parent := label.get_parent() as Node3D
	if parent != null and not parent.has_meta(&"fib_asset"):
		var meshes := parent.find_children("*", "MeshInstance3D", true, false)
		if meshes.size() > 0 and meshes.size() <= 12 and parent.get_child_count() <= 16:
			var plate := AABB()
			var any := false
			for m in meshes:
				var mi := m as MeshInstance3D
				if mi.mesh == null:
					continue
				var a: AABB = mi.global_transform * mi.get_aabb()
				plate = a if not any else plate.merge(a)
				any = true
			if any and plate.size.x < 15.0 and plate.size.y < 8.0 and plate.size.z < 6.0:
				out = out.merge(plate)
	return out


## Marca com a peça d'enllumenat l'embolcall (o node amb nom de llum) que
## conté un Light3D, perquè després totes les seves malles formin un sol AABB.
func _collect_light_fixture_groups(node: Node, groups: Dictionary) -> void:
	if _is_excluded(node):
		return
	if node is OmniLight3D or node is SpotLight3D:
		var current: Node = node
		var depth := 0
		while current != null and depth < 6:
			if _is_fixture_name(String(current.name).to_lower()) \
					and current.get_child_count() <= 24:
				groups[current.get_instance_id()] = true
				break
			current = current.get_parent()
			depth += 1
	for child in node.get_children():
		_collect_light_fixture_groups(child, groups)


func _collect_fixtures(node: Node, out: Array, seen: Dictionary,
		light_groups: Dictionary) -> void:
	if _is_excluded(node):
		return
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null and mi.is_visible_in_tree():
			var group := _fixture_root(mi, light_groups)
			if group != null:
				_register_fixture(group, mi.global_transform * mi.get_aabb(), out, seen)
	elif node is OmniLight3D or node is SpotLight3D:
		var light := node as Light3D
		var group := _fixture_root(light, light_groups)
		if group == null:
			# Llum sense malla associada: la comprovem com un punt petit.
			var pos := light.global_position
			out.append([AABB(pos - Vector3(0.03, 0.03, 0.03), Vector3(0.06, 0.06, 0.06)),
				"Llum @" + _fmt(pos)])
		else:
			var pos := light.global_position
			_register_fixture(group, AABB(pos - Vector3(0.03, 0.03, 0.03),
				Vector3(0.06, 0.06, 0.06)), out, seen)
	for child in node.get_children():
		_collect_fixtures(child, out, seen, light_groups)


func _register_fixture(group: Node, box: AABB, out: Array, seen: Dictionary) -> void:
	var id := group.get_instance_id()
	if seen.has(id):
		var entry: Array = seen[id]
		entry[0] = (entry[0] as AABB).merge(box)
		return
	var entry := [box, "node:" + str(group.get_path())]
	seen[id] = entry
	out.append(entry)


func _fixture_root(node: Node, light_groups: Dictionary) -> Node:
	var current := node
	var depth := 0
	while current != null and depth < 6:
		if light_groups.has(current.get_instance_id()):
			return current
		if _is_fixture_name(String(current.name).to_lower()) \
				and current.get_child_count() <= 24:
			return current
		current = current.get_parent()
		depth += 1
	return null


func _is_fixture_name(lower: String) -> bool:
	if lower.is_empty() or (lower in CONTAINER_NAMES):
		return false
	if lower.contains("lighthouse") or lower.contains("lighting"):
		return false
	for token in FIXTURE_TOKENS:
		if lower.contains(token):
			return true
	return false


func _transformed_aabb(xf: Transform3D, box: AABB) -> AABB:
	var out := AABB()
	var any := false
	for i in range(8):
		var corner := box.get_endpoint(i)
		var p := xf * corner
		if not any:
			out = AABB(p, Vector3.ZERO)
			any = true
		else:
			out = out.expand(p)
	return out


func _is_excluded(node: Node) -> bool:
	var n := node
	while n != null:
		if String(n.name) in EXCLUDE_NAMES:
			return true
		n = n.get_parent()
	return false


func _fmt(v: Vector3) -> String:
	return "(%.2f, %.2f, %.2f)" % [v.x, v.y, v.z]

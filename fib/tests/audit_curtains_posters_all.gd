extends SceneTree
## Auditoria de cortines (`Dress_cloth_drape`) i cartells de paret:
##  - cap plec de cortina no pot quedar darrere del pla de la paret;
##  - cap decal de paret (cartell, pintada o brutícia) no pot projectar-se
##    sobre una cortina: la capa visual 2 queda exclosa del `cull_mask` dels
##    decals i `DecalPass` esquivà l'AABB de les cortines;
##  - cap cartell ni pintada no pot quedar encavalcat amb una cortina.
##
## Ús: godot --headless --path . --script res://tests/audit_curtains_posters_all.gd [filtre]
## Sortida: una línia per escena i una línia per cada conflicte. Codi 1 si n'hi ha.

const SCENES := [
	["Carretera", "res://scenes/carretera.tscn"],
	["Venta del Contador", "res://scenes/venta_contador.tscn"],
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
	["Granada", "res://scenes/granada.tscn"],
	["Granada · La Vega", "res://scenes/granada_vega.tscn"],
	["Granada · El Sacromonte", "res://scenes/granada_sacromonte.tscn"],
	["Zaragoza", "res://scenes/zaragoza.tscn"],
	["Zaragoza · La Aljafería", "res://scenes/zaragoza_aljaferia.tscn"],
	["Zaragoza · Asamblea", "res://scenes/zaragoza_asamblea.tscn"],
	["PuertoHundido", "res://scenes/puerto_hundido.tscn"],
	["PuertoHundidoCauce", "res://scenes/puerto_hundido_cauce.tscn"],
	["PuertoHundidoDique", "res://scenes/puerto_hundido_dique.tscn"],
	["PuertoHundidoLlotja", "res://scenes/puerto_hundido_llotja.tscn"],
	["MZero", "res://scenes/m_zero.tscn"],
	["MZeroMonumental", "res://scenes/m_zero_monumental.tscn"],
	["MZeroMetro", "res://scenes/m_zero_metro.tscn"],
	["Barcelona", "res://scenes/barcelona.tscn"],
	["BarcelonaVella", "res://scenes/barcelona_vella.tscn"],
	["BarcelonaPort", "res://scenes/barcelona_port.tscn"],
	["BarcelonaMontjuic", "res://scenes/barcelona_montjuic.tscn"],
	["BarcelonaMetro", "res://scenes/barcelona_metro.tscn"],
	["HospitalUniversitari", "res://scenes/hospital_universitari.tscn"],
	["HospitalUniversitariInterior", "res://scenes/hospital_universitari_interior.tscn"],
	["Ciudad Caos - La Estacion", "res://scenes/caos_estacion.tscn"],
	["Ciudad Caos - Almacen", "res://scenes/caos_almacen.tscn"],
]
const WALL_TOLERANCE := 0.005
const DECAL_MIN_OVERLAP := 0.02

var _total := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var filter := ""
	if OS.get_cmdline_user_args().size() > 0:
		filter = OS.get_cmdline_user_args()[0]
	# "0/8", "1/8"...: una part de les escenes, per passar-ne unes quantes alhora.
	var share := PackedStringArray(["0", "1"])
	if filter.contains("/") and filter.get_slice("/", 0).is_valid_int():
		share = filter.split("/")
		filter = ""
	var index := -1
	for entry in SCENES:
		index += 1
		if index % int(share[1]) != int(share[0]):
			continue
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
		# HeroDressing penja les cortines al segon frame de física i DecalPass
		# escampa els decals al tercer: esperem cinc frames i un de procés.
		for i in range(5):
			await physics_frame
		await process_frame
		var cloths: Array = []
		var decals: Array = []
		_collect_cloths(scene, cloths)
		_collect_decals(scene, decals)
		var conflicts: Array = []
		var space := (scene as Node3D).get_world_3d().direct_space_state
		for cloth in cloths:
			_check_cloth(cloth, space, conflicts)
		for decal in decals:
			_check_decal_mask(decal, conflicts)
			if _is_wall_sign(decal):
				_check_decal_against_cloths(decal, cloths, conflicts)
		print("=== CORTINES/CARTELLS %s: %d cortines, %d decals, %d conflictes" % [
			label, cloths.size(), decals.size(), conflicts.size()])
		for conflict in conflicts:
			printerr("CORTINA-CARTELL %s | %s" % [label, String(conflict)])
		_total += conflicts.size()
		root.remove_child(scene)
		scene.queue_free()
		await process_frame
	print("=== TOTAL CONFLICTES CORTINES/CARTELLS: %d ===" % _total)
	quit(1 if _total > 0 else 0)


func _collect_cloths(node: Node, out: Array) -> void:
	if node is Node3D and String(node.name).begins_with("Dress_cloth_drape"):
		var parent := node.get_parent()
		if parent == null or String(parent.name) != String(node.name):
			out.append(node)
	for child in node.get_children():
		_collect_cloths(child, out)


func _collect_decals(node: Node, out: Array) -> void:
	# Els impactes de bala i la sang han d'embrutar també la decoració.
	if node.name == &"ImpactEffects":
		return
	if node is Decal:
		out.append(node)
	for child in node.get_children():
		_collect_decals(child, out)


func _check_cloth(cloth: Node3D, space: PhysicsDirectSpaceState3D, conflicts: Array) -> void:
	var normal := cloth.global_transform.basis.z.normalized()
	if normal.length_squared() < 0.5:
		conflicts.append("cortina %s amb normal nul·la" % cloth.get_path())
		return
	var origin := cloth.global_position
	var query := PhysicsRayQueryParameters3D.create(origin, origin - normal * 0.9, 1)
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		# Una cortina pot quedar penjada d'un envà sense col·lisió darrere en
		# alguna zona; només comprovem l'encaix quan hi ha paret al darrere.
		return
	var wall_pos: Vector3 = hit["position"]
	var wall_n: Vector3 = hit["normal"]
	if wall_n.dot(normal) < 0.85:
		return
	var box := _subtree_aabb(cloth)
	if box.size.length_squared() < 0.0001:
		return
	var min_d := INF
	for i in range(8):
		var p := box.get_endpoint(i)
		min_d = minf(min_d, (p - wall_pos).dot(wall_n))
	if min_d < -WALL_TOLERANCE:
		conflicts.append("cortina %s incrustada %.3f m a la paret @%s" % [
			cloth.get_path(), -min_d, _fmt(origin)])
	for mesh in cloth.find_children("*", "MeshInstance3D", true, false):
		var mi := mesh as MeshInstance3D
		if mi.layers != DecalDresser.DECOR_SKIP_LAYER:
			conflicts.append("cortina %s amb capa visual %d (ha de ser %d)" % [
				mi.get_path(), mi.layers, DecalDresser.DECOR_SKIP_LAYER])
			break


func _check_decal_mask(decal: Decal, conflicts: Array) -> void:
	if (decal.cull_mask & DecalDresser.DECOR_SKIP_LAYER) != 0:
		conflicts.append("decal %s projecta sobre la capa de decoració mòbil" % decal.get_path())


func _is_wall_sign(decal: Decal) -> bool:
	var nm := String(decal.name)
	return nm.contains("poster") or nm.contains("graffiti")


func _check_decal_against_cloths(decal: Decal, cloths: Array, conflicts: Array) -> void:
	var decal_box := _decal_aabb(decal)
	for cloth in cloths:
		var cloth_box := _subtree_aabb(cloth as Node3D)
		if cloth_box.size.length_squared() < 0.0001:
			continue
		var inter := decal_box.intersection(cloth_box)
		if inter.size.x >= DECAL_MIN_OVERLAP and inter.size.y >= DECAL_MIN_OVERLAP \
				and inter.size.z >= DECAL_MIN_OVERLAP:
			conflicts.append("cartell %s @%s encavalcat amb cortina %s" % [
				decal.name, _fmt(decal.global_position), (cloth as Node).get_path()])


func _decal_aabb(decal: Decal) -> AABB:
	var half := decal.size * 0.5
	var box := AABB(-half, decal.size)
	var xf := decal.global_transform
	var out := AABB()
	var any := false
	for i in range(8):
		var p := xf * box.get_endpoint(i)
		if not any:
			out = AABB(p, Vector3.ZERO)
			any = true
		else:
			out = out.expand(p)
	return out


func _subtree_aabb(node: Node3D) -> AABB:
	var out := AABB()
	var any := false
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			out = mi.global_transform * mi.get_aabb()
			any = true
	for child in node.get_children():
		if child is Node3D:
			var sub := _subtree_aabb(child as Node3D)
			if sub.size.length_squared() > 0.0001:
				out = sub if not any else out.merge(sub)
				any = true
	return out


func _fmt(v: Vector3) -> String:
	return "(%.2f, %.2f, %.2f)" % [v.x, v.y, v.z]

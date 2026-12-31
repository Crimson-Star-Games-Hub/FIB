extends SceneTree
## Sala de mostra del Kit Ciudad i dels kits de ciutats i faccions: una làmina per peça amb la vista de davant i la de
## darrere, una figura d'1,8 m d'escala i la llum d'un exterior. Llegeix el GLB
## directament, sense passar per la importació: serveix just després de generar-lo.
##
##   godot --path fib --resolution 1920x1080 --script res://tools/city_kit_showroom.gd \
##     -- --sortida=C:/captures --peces=KC_Kiosco,KC_Farola [--modul=kit_casco] [--caixes] [--vista=az,el,zoom]
##
## `--caixes` pinta les col·lisions. `--vista` canvia les dues vistes per una de sola.
## `--colors` reparteix les combinacions de color. `--rapid` se salta l'informe
## i `--informe` se salta les làmines.
## `--peces=A+B+C` munta les peces al mateix origen, com les fites partides en trossos.
## `--conjunt=nom` posa totes les peces juntes, en files, en una sola làmina.
## També escriu els triangles, els materials que falten i les cares que parpellegen.

const KIT := preload("res://scripts/city_kit.gd")
const MATERIALS := preload("res://scripts/city_material_library.gd")
const FOV := 32.0
## Azimut i elevació de cada vista (graus; 0 = davant).
const VIEWS := [[-32.0, 14.0, 1.0], [148.0, 24.0, 1.0]]

var _args := {}


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		var bits := arg.trim_prefix("--").split("=", true, 1)
		_args[bits[0]] = bits[1] if bits.size() > 1 else "1"
	_run.call_deferred()


func _run() -> void:
	var settings := root.get_node("GameSettings")
	settings.auto_save = false
	settings.retro_filter = false
	var catalog := _read_catalog()
	var wanted: Array = String(_args.get("peces", "")).split(",", false)
	if wanted.is_empty():
		wanted = catalog.keys()
	var viewports: Array[SubViewport] = []
	var views: Array = VIEWS
	if _args.has("vista"):
		var v := String(_args["vista"]).split(",")
		views = [[float(v[0]), float(v[1]), float(v[2])]]
	var world := World3D.new()
	var size := Vector2i(1920 / views.size(), 1080 if views.size() == 1 else 860)
	for i in views.size():
		var vp := SubViewport.new()
		vp.size = size
		vp.world_3d = world
		vp.msaa_3d = Viewport.MSAA_2X
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(vp)
		var cam := Camera3D.new()
		cam.fov = FOV
		cam.far = 600.0
		vp.add_child(cam)
		cam.make_current()
		viewports.append(vp)
	var stage := Node3D.new()
	viewports[0].add_child(stage)
	_light(stage)
	if _args.has("conjunt"):
		await _shoot_group(stage, viewports, views, wanted, catalog)
		quit(0)
		return
	for asset in wanted:
		var model := _load_model(asset)
		if model == null:
			print("FALTA ", asset)
			continue
		stage.add_child(model)
		if _args.has("colors"):
			KIT.vary(model, wanted.find(asset))
		if not _args.has("rapid"):
			_report(asset, model)
		if _args.has("informe"):
			model.free()
			continue
		if _args.has("caixes"):
			_draw_solids(model, catalog.get(asset, {}))
		var box := MansionAssets.local_aabb(model)
		# Les peces que baixen sota el carrer (boques de metro) es miren amb el terra enretirat.
		var ground := box.position.y if box.position.y < -0.3 else 0.0
		stage.get_node("Terra").position.y = ground - 0.012
		stage.get_node("Figura").position = Vector3(box.end.x + 0.6, ground, box.end.z + 0.3)
		await _shoot(viewports, views, box, asset)
		model.free()
	quit(0)


func _shoot(viewports: Array[SubViewport], views: Array, box: AABB, file: String) -> void:
	var center := box.get_center()
	var radius := maxf(box.size.length() * 0.5, 0.5)
	for i in views.size():
		var az := deg_to_rad(float(views[i][0]))
		var el := deg_to_rad(float(views[i][1]))
		var dir := Vector3(sin(az) * cos(el), sin(el), cos(az) * cos(el))
		var cam := viewports[i].get_camera_3d()
		var dist := radius / tan(deg_to_rad(FOV * 0.5)) * 1.06 / float(views[i][2])
		cam.look_at_from_position(center + dir * dist, center)
	for _f in range(5):
		await process_frame
	await RenderingServer.frame_post_draw
	var sheet := Image.create(viewports[0].size.x * viewports.size(), viewports[0].size.y, false, Image.FORMAT_RGB8)
	for i in viewports.size():
		var img := viewports[i].get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(viewports[0].size.x * i, 0))
	sheet.save_png("%s/%s.png" % [_args.get("sortida", "user://"), file])


func _shoot_group(stage: Node3D, viewports: Array[SubViewport], views: Array, wanted: Array, catalog: Dictionary) -> void:
	var group := Node3D.new()
	stage.add_child(group)
	stage.get_node("Figura").visible = false
	var total := 0.0
	for asset in wanted:
		total += float(catalog.get(asset, {}).get("size", [4, 4, 4])[0]) + 2.0
	var width := maxf(40.0, sqrt(total * 22.0))
	var x := 0.0
	var z := 0.0
	var row := 0.0
	for asset in wanted:
		var model := _load_model(asset)
		if model == null:
			continue
		group.add_child(model)
		var box := MansionAssets.local_aabb(model)
		if x + box.size.x > width and x > 0.0:
			x = 0.0
			z -= row + 3.0
			row = 0.0
		model.position = Vector3(x - box.position.x, 0.0, z - box.end.z)
		x += box.size.x + 2.0
		row = maxf(row, box.size.z)
	await _shoot(viewports, views, MansionAssets.local_aabb(group), String(_args["conjunt"]))


func _load_model(asset: String) -> Node3D:
	if asset.contains("+"):
		var whole := Node3D.new()
		for part in asset.split("+"):
			var piece := _load_model(part)
			if piece == null:
				print("FALTA ", part)
			else:
				whole.add_child(piece)
		return whole
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(KIT.path_for(asset)), state) != OK:
		return null
	var scene := doc.generate_scene(state)
	var holder := Node3D.new()
	holder.add_child(scene)
	# Fora del joc els GLB porten malles d'importació.
	for raw in scene.find_children("*", "ImporterMeshInstance3D", true, false):
		var mi := MeshInstance3D.new()
		mi.mesh = raw.mesh.get_mesh()
		raw.get_parent().add_child(mi)
		mi.transform = raw.transform
		raw.free()
	KIT.apply_materials(holder)
	return holder


func _report(asset: String, model: Node3D) -> void:
	var tris := 0
	var missing := []
	for raw in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := (raw as MeshInstance3D).mesh
		for s in range(mesh.get_surface_count()):
			tris += mesh.surface_get_array_index_len(s) / 3
			var mat_name := mesh.surface_get_material(s).resource_name
			if (raw as MeshInstance3D).get_surface_override_material(s) == null:
				missing.append(mat_name)
	# Mateix criteri que `tests/audit_city_kit.gd`: dins d'una família de `SurfaceLift`, qui
	# guanya depèn de l'ordre de càrrega, i aquí podria semblar net sense ser-ho.
	var visible := []
	for hit in ZfightGuard.find_conflicts(model, {"max_conflicts": 4000}):
		var mats: Array = hit["materials"]
		if SurfaceLift.family_of(mats[0]) == SurfaceLift.family_of(mats[1]) \
				and not (hit["axis"] == 1 and absf(hit["plane"]) < 0.1):
			visible.append("%s %s eix %d a %s" % [mats[0], mats[1], hit["axis"], hit["pos"]])
	print("PECA %s | %d tris | materials que falten: %s | parpelleig: %d" % [asset, tris, missing, visible.size()])
	for line in visible.slice(0, 5):
		print("   ", line)


func _draw_solids(model: Node3D, spec: Dictionary) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.1, 0.6, 0.35)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for raw in spec.get("solids", []):
		var mi := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(raw[3], raw[4], raw[5]) + Vector3.ONE * 0.02
		mi.mesh = box
		mi.material_override = mat
		mi.position = Vector3(raw[0], raw[1], raw[2])
		mi.rotation_degrees.y = raw[6]
		model.add_child(mi)


func _read_catalog() -> Dictionary:
	var out := {}
	for kit: Dictionary in KIT.KITS.values():
		var dir := ProjectSettings.globalize_path(String(kit["root"]) + "catalog")
		if not DirAccess.dir_exists_absolute(dir):
			continue
		for file in DirAccess.get_files_at(dir):
			if file.ends_with(".json") and (not _args.has("modul") or file.get_basename() in String(_args["modul"]).split(",")):
				out.merge(JSON.parse_string(FileAccess.get_file_as_string(dir + "/" + file)))
	return out


func _light(stage: Node3D) -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = SkyLibrary.get_sky("day")
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.7
	env.ssao_enabled = true
	env.adjustment_enabled = true
	env.adjustment_saturation = 0.92
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	stage.add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -52, 0)
	sun.light_energy = 1.5
	sun.light_color = Color(1.0, 0.94, 0.84)
	sun.shadow_enabled = true
	sun.shadow_blur = 1.4
	sun.directional_shadow_max_distance = 160.0
	stage.add_child(sun)
	# Claror de rebot: sense això la cara de darrere no es pot jutjar.
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-25, 130, 0)
	fill.light_energy = 0.5
	stage.add_child(fill)
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(600, 600)
	floor_mesh.mesh = plane
	floor_mesh.name = "Terra"
	floor_mesh.position.y = -0.012
	floor_mesh.material_override = MATERIALS.get_material("MAT_Dust")
	stage.add_child(floor_mesh)
	var figure := Node3D.new()
	figure.name = "Figura"
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.24
	capsule.height = 1.8
	body.mesh = capsule
	body.position.y = 0.9
	body.material_override = MaterialFactory.make_material(Color(0.55, 0.32, 0.12))
	figure.add_child(body)
	stage.add_child(figure)

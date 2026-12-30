extends SceneTree
## Sala de mostra de materials: panells de 3×3 m i el terra corresponent, sota
## una llum neutra i rasant, amb una figura d'1,8 m per jutjar-ne l'escala.
##
##   godot --path fib --resolution 1920x1080 --script res://tools/material_showroom.gd \
##     -- --sortida=C:/captures --grup=pbr

const PANEL := 3.0
const GAP := 0.25
const PER_ROW := 6
## `pbr` surt de `PbrMaterialLibrary`; `hero`, de les biblioteques `hero_pbr`.
const GROUPS := {
	"pbr": ["paint_white", "paint_green", "concrete", "concrete_dark", "stone", "ASPHALT",
		"marble", "wood", "gold", "steel", "church_terrazzo", "vinyl_tile"],
	"fusta": ["MAT_Wood", "MAT_WoodWarm", "MAT_Plywood", "MAT_DoorPanel", "MAT_CivicWood", "MAT_ChurchOak",
		"MAT_ChurchOakWorn", "MAT_CampWood", "MAT_CampWoodDark", "MAT_DriftWood", "MAT_DriftWoodDark", "MAT_CampBark"],
	"metall": ["MAT_Brass", "MAT_BrassAged", "MAT_Steel", "MAT_Iron", "MAT_PaintedMetal", "MAT_Chrome",
		"MAT_Rust", "MAT_StainedSteel", "MAT_CarBlue", "MAT_CarRust", "MAT_ContainerOrange", "MAT_CopperPatina"],
	"vidre": ["MAT_GlassWindow", "MAT_GlassDirty", "MAKE_GLASS", "MAT_GlassFrosted"],
	"hero": ["MAT_HospitalWhite", "MAT_HospitalGreen", "MAT_ConcreteRaw", "MAT_BrickRaw",
		"MAT_ChurchPlaster", "MAT_ChurchTerrazzo", "MAT_BoardConcrete", "MAT_PoolTile",
		"MAT_CivicTerrazzo", "MAT_PaintOchre", "MAT_AsphaltRoof", "MAT_CivicCream"],
}


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var out_dir := _arg("sortida", "")
	root.get_node("GameSettings").auto_save = false
	for group in _arg("grup", ",".join(GROUPS.keys())).split(",", false):
		var stage := Node3D.new()
		root.add_child(stage)
		_light(stage)
		var ids: Array = GROUPS[group]
		for i in ids.size():
			_panel(stage, _material(group, ids[i]), i)
		await create_timer(2.0).timeout
		if not out_dir.is_empty():
			root.get_texture().get_image().save_png("%s/mostra_%s.png" % [out_dir, group])
		stage.queue_free()
		await process_frame
	quit(0)


func _material(group: String, id: String) -> Material:
	if id == "ASPHALT":
		return RasoRoadBuilder.asphalt_material()
	if id == "MAKE_GLASS":
		return MaterialFactory.make_glass(Color(0.24, 0.31, 0.30, 0.5))
	if group == "pbr":
		return PbrMaterialLibrary.make(StringName(id))
	return RasoMaterialLibrary.get_material(id)


func _panel(stage: Node3D, material: Material, index: int) -> void:
	var row := index / PER_ROW
	var x := (index % PER_ROW - (PER_ROW - 1) * 0.5) * (PANEL + GAP)
	# La segona fila va més amunt i enrere, com una grada.
	var base := Vector3(x, row * PANEL, -row * PANEL)
	_box(stage, Vector3(PANEL, PANEL, 0.2), base + Vector3(0, PANEL * 0.5, -PANEL * 0.5), material)
	_box(stage, Vector3(PANEL, 0.2, PANEL), base + Vector3(0, -0.1, 0), material)
	if index == 0:
		var figure := CapsuleMesh.new()
		figure.radius = 0.22
		figure.height = 1.8
		var mi := MeshInstance3D.new()
		mi.mesh = figure
		mi.position = base + Vector3(-1.1, 0.9, 0.4)
		mi.material_override = MaterialFactory.make_material(Color(0.5, 0.5, 0.5))
		stage.add_child(mi)


func _box(stage: Node3D, size: Vector3, at: Vector3, material: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.beveled_box(size)
	mi.position = at
	mi.material_override = material
	stage.add_child(mi)


func _light(stage: Node3D) -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	env.ssao_enabled = true
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	stage.add_child(world_env)
	var sun := DirectionalLight3D.new()
	# Rasant: és la llum que delata un relleu exagerat.
	sun.rotation_degrees = Vector3(-38, 62, 0)
	sun.shadow_enabled = true
	stage.add_child(sun)
	var camera := Camera3D.new()
	camera.fov = 40.0
	stage.add_child(camera)
	camera.position = Vector3(0, 4.6, 14.5)
	camera.look_at(Vector3(0, 2.3, -1.5))
	camera.make_current()


func _arg(key: String, fallback: String) -> String:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--%s=" % key):
			return arg.get_slice("=", 1)
	return fallback

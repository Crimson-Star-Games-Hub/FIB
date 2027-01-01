extends SceneTree
## Sala de mostra d'armes: captures de cada arma per les dues cares i en tres
## quarts amb llum neutra, i tal com es veu en primera persona (repòs i apuntant).
##
##   godot --path fib --resolution 1600x900 --script res://tools/weapon_showroom.gd \
##     -- --sortida=C:/captures [--armes=pistola_plom,arc_voltage] [--vistes=dreta,repos]
##
## Amb `--escena=hospital` (una vista de `benchmark_gpu.gd`) les captures en
## primera persona es fan dins del joc, amb la llum i el post-processat reals.
## `--roba=camisa_blava`, `--pell=0..5` i `--genere=dona` canvien els braços, i les
## vistes `buida20`..`buida90` (amb el carregador buit), `tret05`..`tret90` (centèsimes
## de segon després de disparar) i `recarrega20`..`recarrega90` capturen aquell percentatge de la recàrrega.
## Una arma amb millores s'escriu `m4a1+mira_variable`, i les vistes `mira1`, `mira2`...
## miren pel tub amb aquell augment; `--hora=23` canvia l'hora de l'escena i `--gir=90`
## i `--puja=5`, cap on es mira (graus).

const VIEWS := {
	"dreta": Vector3(1.0, 0.12, 0.0),
	"esquerra": Vector3(-1.0, 0.12, 0.0),
	"tres_quarts": Vector3(0.75, 0.55, 0.75),
	"davant": Vector3(0.65, 0.35, -0.9),
}
const FIRST_PERSON := ["repos", "apuntant"]
const FIRST_PERSON_FOV := 75.0

var _camera: Camera3D
var _out := ""
## Es carreguen en marxa: abans d'iniciar-se l'arbre els autoloads encara no existeixen.
var _library: GDScript
var _assets: GDScript
var _viewmodel_script: GDScript


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_out = _arg("sortida", "")
	# Sense acumulació temporal: les captures no han d'arrossegar l'arma anterior.
	root.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	root.scaling_3d_scale = 1.0
	root.use_taa = false
	root.msaa_3d = Viewport.MSAA_4X
	root.mesh_lod_threshold = 1.0
	root.get_node("GameSettings").auto_save = false
	_library = load("res://scripts/hero_weapon_library.gd")
	_assets = load("res://scripts/mansion_assets.gd")
	_viewmodel_script = load("res://scripts/weapon_viewmodel.gd")
	var scene := _arg("escena", "")
	if scene.is_empty():
		_build_stage()
	else:
		await _enter_scene(scene)
	var ids := _arg("armes", ",".join(_library.model_ids())).split(",", false)
	var views := _arg("vistes", ",".join(VIEWS.keys() + FIRST_PERSON)).split(",", false)
	for id in ids:
		for view in views:
			if FIRST_PERSON.has(view) or view.begins_with("recarrega") or view.begins_with("buida") or view.begins_with("tret") \
					or view.begins_with("mira"):
				await _first_person(StringName(id), view)
			else:
				await _turntable(StringName(id), view)
	quit(0)


## Atura l'arma i les beines que hagi expulsat.
func _freeze(viewmodel: Node3D) -> void:
	viewmodel.process_mode = Node.PROCESS_MODE_DISABLED
	if viewmodel._casings != null:
		viewmodel._casings.process_mode = Node.PROCESS_MODE_DISABLED


## `m4a1+mira_variable` → la M4 amb aquesta mira muntada.
func _weapon(id: StringName) -> Resource:
	var parts := String(id).split("+")
	var base: Resource = load("res://scripts/item_db.gd").by_id(StringName(parts[0]))
	return base if parts.size() == 1 \
		else load("res://scripts/crafting.gd").make_modified_def(base, Array(parts.slice(1)))


## Mira pel tub amb l'augment número `step` (1, 2...).
func _through_scope(viewmodel: Node3D, weapon: Resource, step: int) -> Node:
	var scope: Node = load("res://scripts/scope_view.gd").create(_camera, viewmodel)
	for i in 20:
		scope.update(0.05, weapon, true)
	for i in step - 1:
		scope.change_zoom(1)
	_camera.fov = scope.target_fov(weapon, FIRST_PERSON_FOV)
	scope.update(0.5, weapon, true)
	return scope


func _turntable(id: StringName, view: String) -> void:
	var model: Node3D = load("res://scripts/item_model.gd").make(_weapon(id)) if String(id).contains("+") \
		else _library.make(id)
	root.add_child(model)
	var box: AABB = _assets.local_aabb(model)
	var center := box.get_center()
	var dir: Vector3 = (VIEWS[view] as Vector3).normalized()
	_camera.fov = 25.0
	var up := Vector3.UP
	# Les armes cos a cos són altes i estretes: es giren per omplir el quadre.
	if _library.is_melee(id):
		up = Vector3.BACK if absf(dir.z) < 0.5 else Vector3(-dir.z, 0.0, dir.x)
	var distance := box.size[box.size.max_axis_index()] * 0.62 / tan(deg_to_rad(12.5)) / 1.6 + 0.12
	_camera.position = center + dir * distance
	_camera.look_at(center, up)
	await _shot("%s_%s" % [id, view])
	model.queue_free()
	await process_frame


func _first_person(id: StringName, view: String) -> void:
	_camera.fov = FIRST_PERSON_FOV
	if _arg("escena", "").is_empty():
		_camera.transform = Transform3D.IDENTITY
	var state := root.get_node("GameState")
	state._equipped[state.SLOT_WEAPON] = _weapon(id).id
	state._equipped[state.SLOT_TOP] = StringName(_arg("roba", ""))
	state.character_skin_tone = int(_arg("pell", "1"))
	state.character_gender = StringName(_arg("genere", "home"))
	var viewmodel: Node3D = _viewmodel_script.new()
	_camera.add_child(viewmodel)
	viewmodel.set_aiming(view == "apuntant")
	await create_timer(0.6).timeout
	var weapon: Resource = state.equipped_weapon()
	state.reset_magazines()
	if view.begins_with("buida"):
		state._magazines.set_rounds(weapon, state._magazine_uid(weapon), 0)
	viewmodel.refresh()
	if view.begins_with("tret"):
		viewmodel.play_attack()
		await create_timer(int(view.trim_prefix("tret")) / 100.0).timeout
		_freeze(viewmodel)
	if view.begins_with("buida"):
		viewmodel.play_reload(3.0)
		await create_timer(3.0 * int(view.trim_prefix("buida")) / 100.0).timeout
		_freeze(viewmodel)
	if view.begins_with("recarrega"):
		viewmodel.play_reload(3.0)
		await create_timer(3.0 * int(view.trim_prefix("recarrega")) / 100.0).timeout
		_freeze(viewmodel)
	var scope: Node = null
	if view.begins_with("mira"):
		scope = _through_scope(viewmodel, weapon, int(view.trim_prefix("mira")))
	await _shot("%s_%s" % [id, view])
	if scope != null:
		scope.free()
	viewmodel.queue_free()
	await process_frame


func _shot(file: String) -> void:
	await create_timer(0.35).timeout
	if not _out.is_empty():
		root.get_texture().get_image().save_png("%s/%s.png" % [_out, file])


func _enter_scene(id: String) -> void:
	var view: Array = load("res://tools/benchmark_gpu.gd").VIEWS[id]
	var world := (load(view[0]) as PackedScene).instantiate()
	root.add_child(world)
	current_scene = world
	root.get_node("DayNight").set_time(float(_arg("hora", str(view[4]))))
	for layer in root.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false
	_camera = Camera3D.new()
	_camera.near = 0.02
	root.add_child(_camera)
	_camera.position = view[1]
	_camera.look_at(view[2])
	_camera.rotation_degrees += Vector3(float(_arg("puja", "0")), float(_arg("gir", "0")), 0.0)
	_camera.make_current()
	await create_timer(3.0).timeout


func _build_stage() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.20, 0.20, 0.21)
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	env.ssao_enabled = true
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	root.add_child(world_env)
	for spec in [[Vector3(-40, 55, 0), 1.3], [Vector3(-25, -120, 0), 0.7]]:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = spec[0]
		light.light_energy = spec[1]
		root.add_child(light)
	_camera = Camera3D.new()
	_camera.near = 0.02
	root.add_child(_camera)
	_camera.make_current()


func _arg(key: String, fallback: String) -> String:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--%s=" % key):
			return arg.get_slice("=", 1)
	return fallback

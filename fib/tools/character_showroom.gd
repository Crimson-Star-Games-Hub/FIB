extends SceneTree
## Aparador de personatges: retrats i cossos sencers amb llum de sala, per
## comparar pell, ulls, cabell i roba abans i després d'un canvi.
##
##   godot --path fib --resolution 1920x1080 --script res://tools/character_showroom.gd -- --sortida=<carpeta>

const CAST: Array[Dictionary] = [
	{"gender": "home", "skin_tone": 1, "hair_style": 0, "hair_tone": 1, "beard_style": 0, "age": 1},
	{"gender": "dona", "skin_tone": 0, "hair_style": 4, "hair_tone": 4, "age": 0},
	{"gender": "home", "skin_tone": 5, "hair_style": 2, "hair_tone": 2, "beard_style": 1, "age": 1},
	{"gender": "dona", "skin_tone": 4, "hair_style": 7, "hair_tone": 2, "age": 2},
	{"gender": "home", "skin_tone": 2, "hair_style": 1, "hair_tone": 5, "beard_style": 2, "age": 2, "scar": 1},
]
const SPACING := 0.62
const SETTLE_SECONDS := 1.0

var _out := "user://"


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--sortida="):
			_out = arg.trim_prefix("--sortida=")
	_run.call_deferred()


func _run() -> void:
	var settings := root.get_node("GameSettings")
	settings.auto_save = false
	settings.retro_filter = false
	settings.set_quality_preset(2)
	var world := Node3D.new()
	root.add_child(world)
	_build_stage(world)
	var tops := _items_for("top_")
	var bottoms := _items_for("bottom_")
	for i in CAST.size():
		var opts := CAST[i].duplicate()
		opts["top"] = tops[i * 3 % tops.size()]
		opts["bottom"] = bottoms[i * 2 % bottoms.size()]
		var character := ModularCharacter.new()
		world.add_child(character)
		character.setup(opts)
		character.position.x = (i - (CAST.size() - 1) * 0.5) * SPACING
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.make_current()
	var third := SPACING * 1.0
	for shot in [
		["retrat_a", Vector3(-third * 1.5, 1.6, 1.25), Vector3(-third * 1.5, 1.55, 0.0), 32.0],
		["retrat_b", Vector3(third * 1.5, 1.6, 1.25), Vector3(third * 1.5, 1.55, 0.0), 32.0],
		["ulls", Vector3(-third * 2.0, 1.66, 0.55), Vector3(-third * 2.0, 1.64, 0.0), 28.0],
		["cossos", Vector3(0.0, 1.1, 4.0), Vector3(0.0, 0.95, 0.0), 32.0],
	]:
		camera.fov = shot[3]
		camera.look_at_from_position(shot[1], shot[2])
		await create_timer(SETTLE_SECONDS).timeout
		root.get_texture().get_image().save_png("%s/personatges_%s.png" % [_out, shot[0]])
	quit()


func _items_for(prefix: String) -> Array[StringName]:
	var out: Array[StringName] = []
	for def in ItemDB.all():
		if String(def.outfit_mesh).begins_with(prefix):
			out.append(def.id)
	return out


func _build_stage(world: Node3D) -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.10, 0.10, 0.11)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.60, 0.70)
	env.ambient_light_energy = 0.35
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)
	_add_light(world, Vector3(-1.8, 2.6, 2.2), Color(1.0, 0.90, 0.78), 2.2, true)
	_add_light(world, Vector3(2.4, 1.8, 1.6), Color(0.75, 0.84, 1.0), 0.6, false)
	_add_light(world, Vector3(1.6, 2.4, -1.8), Color(1.0, 0.82, 0.62), 2.0, true)


func _add_light(world: Node3D, pos: Vector3, color: Color, energy: float, shadow: bool) -> void:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = 7.0
	light.light_size = 0.12
	light.shadow_enabled = shadow
	world.add_child(light)

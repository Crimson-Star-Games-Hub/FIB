extends SceneTree
## Aparador de personatges: fulls de contacte amb llum de sala, per comparar cares,
## pentinats, barbes, roba i armadures abans i després d'un canvi.
##
##   godot --path fib --fixed-fps 60 --resolution 1600x900 --script res://tools/character_showroom.gd -- \
##       --sortida=<carpeta> --fulls=cares,cabells,barbes,roba,armadures,barrets,gent
##
## `--cel=<fitxer.json>` en fa un de lliure: llista de {opcions de setup, "pla": "cara"}.
## `--escala=2` fa les captures el doble de grans.

## Pla: posició de la càmera, punt on mira i angle de visió. L'alçada és relativa
## al cim del cap, perquè homes i dones quedin igual d'enquadrats.
const SHOTS := {
	"cara": [Vector3(0.10, -0.10, 0.95), Vector3(0.0, -0.125, 0.05), 22.0],
	"tres_quarts": [Vector3(0.55, -0.08, 0.80), Vector3(0.0, -0.125, 0.03), 23.0],
	"perfil": [Vector3(0.98, -0.10, 0.06), Vector3(0.0, -0.125, 0.03), 23.0],
	"ulls": [Vector3(0.03, -0.105, 0.50), Vector3(0.0, -0.115, 0.08), 18.0],
	"nuca": [Vector3(-0.45, 0.02, -0.95), Vector3(0.0, -0.15, 0.0), 27.0],
	"bust": [Vector3(0.25, -0.18, 1.55), Vector3(0.0, -0.32, 0.0), 30.0],
	"cames": [Vector3(0.45, -1.10, 1.75), Vector3(0.0, -1.33, 0.0), 30.0],
	"cos": [Vector3(0.7, -0.55, 3.35), Vector3(0.0, -0.89, 0.0), 33.0],
	"esquena": [Vector3(-0.9, -0.5, -3.3), Vector3(0.0, -0.89, 0.0), 33.0],
}
const HEAD_TOP := {&"home": 1.80, &"dona": 1.62}
const CELL := Vector2i(400, 450)
const BODY_CELL := Vector2i(300, 560)
const SETTLE_FRAMES := 20
const DRAWN_FRAMES := 2

var _out := "user://"
var _sheets: PackedStringArray = ["cares", "cabells", "gent"]
var _custom := ""
var _view: SubViewport
var _camera: Camera3D
## Mida de cada captura respecte de la normal (`--escala=2`).
var _scale := 1.0
## Es carreguen en marxa: abans d'iniciar-se l'arbre els autoloads encara no existeixen.
var _styles: GDScript
var _gear: GDScript
var _items: GDScript
var _character: GDScript


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--sortida="):
			_out = arg.trim_prefix("--sortida=")
		elif arg.begins_with("--fulls="):
			_sheets = arg.trim_prefix("--fulls=").split(",")
		elif arg.begins_with("--cel="):
			_custom = arg.trim_prefix("--cel=")
		elif arg.begins_with("--escala="):
			_scale = float(arg.trim_prefix("--escala="))
	_run.call_deferred()


func _run() -> void:
	_styles = load("res://scripts/character_style_library.gd")
	_gear = load("res://scripts/gear_library.gd")
	_items = load("res://scripts/item_db.gd")
	_character = load("res://scripts/modular_character.gd")
	var settings := root.get_node("GameSettings")
	settings.auto_save = false
	settings.retro_filter = false
	settings.set_quality_preset(2)
	_view = SubViewport.new()
	_view.own_world_3d = true
	_view.msaa_3d = Viewport.MSAA_4X
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_view)
	_build_stage(_view)
	_camera = Camera3D.new()
	_view.add_child(_camera)
	_camera.make_current()
	if not _custom.is_empty():
		var cells: Array = JSON.parse_string(FileAccess.get_file_as_string(_custom))
		await _sheet(_custom.get_file().get_basename(), cells, 5)
	else:
		for sheet in _sheets:
			await _sheet(sheet, _cells_for(sheet), 6)
	quit()


func _cells_for(sheet: String) -> Array:
	var out: Array = []
	match sheet:
		"cares":
			for gender in ["home", "dona"]:
				for face in _styles.FACE_SHAPES.size():
					out.append({"gender": gender, "face_shape": face, "skin_tone": face % 3, "hair_style": 2 if gender == "home" else 12,
						"hair_tone": 1, "pla": "tres_quarts"})
		"cabells":
			for gender in ["home", "dona"]:
				for style in _styles.allowed_hair_styles(StringName(gender)):
					out.append({"gender": gender, "hair_style": style, "hair_tone": 1 + style % 4,
						"face_shape": style, "skin_tone": style % 4, "face_traits": style, "pla": "tres_quarts"})
		"nuques":
			for gender in ["home", "dona"]:
				for style in _styles.allowed_hair_styles(StringName(gender)):
					out.append({"gender": gender, "hair_style": style, "hair_tone": 1 + style % 4, "pla": "nuca"})
		"barbes":
			for beard in _styles.BEARD_NAMES.size():
				out.append({"gender": "home", "beard_style": beard, "hair_tone": 1 + beard % 5, "face_shape": beard, "pla": "cara"})
		"roba":
			for gender in ["home", "dona"]:
				var tops: Array[StringName] = _items_for("top_")
				var bottoms: Array[StringName] = _items_for("bottom_")
				for i in tops.size():
					out.append({"gender": gender, "top": tops[i], "bottom": bottoms[i % bottoms.size()], "face_shape": i,
						"hair_style": i, "hair_tone": 1 + i % 4, "skin_tone": i % 5, "pla": "cos"})
		"armadures":
			for gender in ["home", "dona"]:
				var armors: Array[StringName] = _gear.ids_for_slot(_gear.SLOT_ARMOR)
				var heads: Array[StringName] = _gear.ids_for_slot(_gear.SLOT_HEAD)
				for i in armors.size():
					out.append({"gender": gender, "armor": armors[i], "head": heads[i], "top": &"jersei_brut" if i % 2 else &"camisa_rustica",
						"bottom": &"pantalons_feina", "face_shape": i, "face_traits": i + 3, "hair_style": i, "hair_tone": 2, "skin_tone": i % 4, "pla": "cos"})
		"barrets":
			for gender in ["home", "dona"]:
				for id in _gear.ids_for_slot(_gear.SLOT_HEAD) + _gear.ids_for_slot(_gear.SLOT_FACE):
					out.append({"gender": gender, String(_gear.ITEMS[id]["slot"]): id, "top": &"camisa_rustica", "face_shape": out.size(),
						"face_traits": out.size() + 5, "hair_style": 0 if gender == "home" else 5, "hair_tone": 1 + out.size() % 3,
						"skin_tone": out.size() % 4, "pla": "tres_quarts"})
		"gent":
			for i in 24:
				var profile: Dictionary = _styles.habitant_profile(i * 7 + 3)
				profile["pla"] = "cos"
				out.append(profile)
	return out


func _sheet(sheet_name: String, cells: Array, columns: int) -> void:
	if cells.is_empty():
		return
	var body: bool = String(cells[0].get("pla", "cara")) in ["cos", "esquena"]
	var size := Vector2i(Vector2(BODY_CELL if body else CELL) * _scale)
	if body:
		columns += 2
	_view.size = size
	var rows := ceili(cells.size() / float(columns))
	var sheet := Image.create(size.x * mini(columns, cells.size()), size.y * rows, false, Image.FORMAT_RGB8)
	for i in cells.size():
		var opts: Dictionary = (cells[i] as Dictionary).duplicate()
		var shot: Array = SHOTS[String(opts.get("pla", "cara"))]
		opts["hair_style"] = _styles.sanitize_hair_style(
			int(opts.get("hair_style", 0)), StringName(opts.get("gender", "home")))
		var character: Node3D = _character.new()
		_view.add_child(character)
		character.setup(opts)
		# La postura del joc, no la del clip pelat. Es carrega aquí perquè necessita els autoloads.
		character.set_animator(load("res://scripts/character_animator.gd").new())
		var top := Vector3(0.0, HEAD_TOP[character.gender], 0.0)
		_camera.fov = shot[2]
		_camera.look_at_from_position(top + shot[0], top + shot[1])
		# Mentre s'assenta la postura no cal dibuixar: sense targeta gràfica, tot el
		# temps se n'hi anava. Demana `--fixed-fps 60` perquè els passos durin el mateix.
		RenderingServer.render_loop_enabled = false
		for f in SETTLE_FRAMES:
			await process_frame
		RenderingServer.render_loop_enabled = true
		for f in DRAWN_FRAMES:
			await process_frame
		await RenderingServer.frame_post_draw
		var image := _view.get_texture().get_image()
		image.convert(Image.FORMAT_RGB8)
		sheet.blit_rect(image, Rect2i(Vector2i.ZERO, size), Vector2i(i % columns, i / columns) * size)
		character.queue_free()
	sheet.save_png("%s/personatges_%s.png" % [_out, sheet_name])


func _items_for(prefix: String) -> Array[StringName]:
	var out: Array[StringName] = []
	for def in _items.all():
		if String(def.outfit_mesh).begins_with(prefix):
			out.append(def.id)
	return out


func _build_stage(world: Node) -> void:
	var sky := Sky.new()
	var gradient := ProceduralSkyMaterial.new()
	gradient.sky_top_color = Color(0.40, 0.45, 0.52)
	gradient.sky_horizon_color = Color(0.62, 0.60, 0.56)
	gradient.ground_bottom_color = Color(0.16, 0.14, 0.12)
	gradient.ground_horizon_color = Color(0.42, 0.38, 0.33)
	sky.sky_material = gradient
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.20, 0.20, 0.21)
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.ambient_light_energy = 0.45
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)
	_add_light(world, Vector3(-1.7, 2.7, 2.1), Color(1.0, 0.92, 0.82), 4.2, true)
	_add_light(world, Vector3(2.4, 1.7, 1.8), Color(0.78, 0.86, 1.0), 0.9, false)
	_add_light(world, Vector3(1.5, 2.5, -1.9), Color(1.0, 0.86, 0.70), 3.2, true)


func _add_light(world: Node, pos: Vector3, color: Color, energy: float, shadow: bool) -> void:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = 7.0
	light.light_size = 0.12
	light.shadow_enabled = shadow
	world.add_child(light)

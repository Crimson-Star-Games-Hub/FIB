extends SceneTree
## Aparador d'animacions: full de contactes amb un NPC de debò fent cada acció,
## en vuit instants seguits, per comparar poses abans i després d'un canvi.
##
##   godot --path fib --resolution 1600x900 --script res://tools/animation_showroom.gd -- --sortida=<carpeta> [--accions=corre,mort] [--arma=mauser_m43] [--a_prop]
##
## Cada acció surt a `anim_<acció>.png`: a dalt de costat, a baix de tres quarts.
## Els scripts del joc es carreguen en marxa: abans, els autoloads encara no hi són.
## El temps avança a mà, a 60 passos per segon: el resultat no depèn de l'ordinador.

const FRAMES := 8
const TICK := 1.0 / 60.0
const CELL := Vector2i(400, 450)

## Acció → [segons de preparació, segons entre fotogrames].
const ACTIONS := {
	"quiet": [0.5, 0.6], "camina": [1.5, 0.14], "corre": [1.5, 0.085],
	"enrere": [1.2, 0.14], "costat": [1.2, 0.14], "gira": [0.3, 0.12], "parla": [0.6, 0.45],
	"puny": [0.8, 0.07], "bat": [0.8, 0.09], "ganivet": [0.8, 0.08], "pistola": [0.8, 0.07],
	"escopeta": [0.8, 0.09], "cop": [0.8, 0.06], "mort": [0.5, 0.2], "cadaver": [0.5, 0.2], "amagat": [1.5, 0.3],
	"mans_enlaire": [1.2, 0.2], "recarrega": [0.8, 0.25], "ajupit": [1.2, 0.14],
	"ferit": [1.2, 0.14], "assenyala": [0.4, 0.15], "treballa": [1.0, 0.35], "recolzat": [1.0, 0.5],
	"guardia": [1.0, 0.3], "persegueix": [1.5, 0.085], "persegueix_bat": [1.5, 0.085],
	"envesteix": [1.5, 0.08], "planta_cara": [1.5, 0.12],
	"apunta": [1.0, 0.3], "apunta_corrent": [1.5, 0.085], "guardia_bat": [1.0, 0.3], "bat_lateral": [0.8, 0.09],
}
const WEAPONS := {"bat": &"bat_violencia", "ganivet": &"ganivet", "pistola": &"pistola_plom",
	"escopeta": &"escopeta_rovell", "recarrega": &"escopeta_rovell", "puny": &"", "cop": &"",
	"guardia": &"", "persegueix": &"", "persegueix_bat": &"bat_violencia", "envesteix": &"",
	"apunta": &"pistola_plom", "apunta_corrent": &"pistola_plom", "guardia_bat": &"bat_violencia",
	"bat_lateral": &"bat_violencia"}

var _out := "user://"
var _only: PackedStringArray = []
## Arma que substitueix la de cada acció armada.
var _weapon: StringName = &""
## Pla del tronc i les mans, en lloc del cos sencer.
var _close := false


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--sortida="):
			_out = arg.trim_prefix("--sortida=")
		elif arg.begins_with("--accions="):
			_only = arg.trim_prefix("--accions=").split(",")
		elif arg.begins_with("--arma="):
			_weapon = StringName(arg.trim_prefix("--arma="))
		elif arg == "--a_prop":
			_close = true
	_run.call_deferred()


func _run() -> void:
	var settings := root.get_node("GameSettings")
	settings.auto_save = false
	settings.retro_filter = false
	root.size = Vector2i(CELL.x * 2, CELL.y)
	var world := Node3D.new()
	root.add_child(world)
	_build_stage(world)
	var camera := Camera3D.new()
	camera.fov = 32.0
	if _close:
		camera.fov = 15.0
	world.add_child(camera)
	camera.make_current()
	for action: String in ACTIONS:
		if _only.is_empty() or action in _only:
			await _shoot(world, camera, action)
	quit()


func _shoot(world: Node3D, camera: Camera3D, action: String) -> void:
	var npc = load("res://scripts/npc.gd").new()
	npc.model_id = &"vandalo_guarda"
	npc.display_name = ""
	npc.use_default_weapon = false
	npc.combat_weapon = WEAPONS.get(action, &"")
	if _weapon != &"" and npc.combat_weapon != &"":
		npc.combat_weapon = _weapon
	npc.sleeps_at_night = false
	world.add_child(npc)
	npc.set_physics_process(false)
	npc.modular_character().process_mode = Node.PROCESS_MODE_DISABLED
	_begin(npc, action)
	var sheet := Image.create_empty(CELL.x * FRAMES, CELL.y * 2, false, Image.FORMAT_RGB8)
	_advance(npc, action, ACTIONS[action][0])
	_trigger(npc, action)
	for i in FRAMES:
		for view in 2:
			var focus: Vector3 = npc.global_position + (Vector3(0.0, 1.40, -0.18) if _close else Vector3(0.0, 0.9, 0.0))
			if npc.is_dead():
				var skel: Skeleton3D = npc.modular_character().skeleton()
				focus = skel.global_transform * skel.get_bone_global_pose(skel.find_bone("spine_02")).origin
			var from := Vector3(4.0, 0.3, 0.0) if view == 0 else Vector3(1.9, 1.9 if npc.is_dead() else 0.7, -3.5)
			camera.look_at_from_position(focus + from, focus)
			await process_frame
			await process_frame
			var shot := root.get_texture().get_image()
			shot.convert(Image.FORMAT_RGB8)
			sheet.blit_rect(shot, Rect2i(Vector2i(CELL.x / 2, 0), CELL), Vector2i(CELL.x * i, CELL.y * view))
		_advance(npc, action, ACTIONS[action][1])
		if npc.is_dead():
			await create_timer(ACTIONS[action][1]).timeout
	sheet.resize(sheet.get_width() / 2, sheet.get_height() / 2, Image.INTERPOLATE_LANCZOS)
	sheet.save_png("%s/anim_%s%s.png" % [_out, action, "_" + _weapon if _weapon != &"" else ""])
	npc.queue_free()
	await process_frame


func _begin(npc, action: String) -> void:
	if action in WEAPONS:
		npc._hostile = true
		npc._hostility.sync_combat_equipment()
	if npc.animator() == null:
		return
	match action:
		"parla":
			npc.set_speaking(true)
		"amagat", "planta_cara":
			_stance(npc, &"cower")
		"treballa":
			npc._routine.set_daily_pose(&"work")
		"recolzat":
			npc._routine.set_daily_pose(&"lean")
		"mans_enlaire":
			_stance(npc, &"hands_up")
		"ajupit":
			_stance(npc, &"crouch")


func _stance(npc, stance: StringName) -> void:
	if npc.animator().has_method("set_stance"):
		npc.animator().set_stance(stance)


func _trigger(npc, action: String) -> void:
	var animator = npc.animator()
	match action:
		"puny", "envesteix":
			animator.play_attack(&"punch")
		"planta_cara":
			npc.make_hostile()
		"bat", "ganivet":
			animator.play_attack(&"melee")
		"bat_lateral":
			# Els cops alternen: el segon és el de costat.
			animator.play_attack(&"melee")
			animator.play_attack(&"melee")
		"pistola", "escopeta":
			animator.play_attack(&"shoot")
		"cop":
			animator.play_hit(&"violencia", Vector3(0.5, 0.0, 1.0), 1.4)
		"recarrega":
			if animator.has_method("play_reload"):
				animator.play_reload(2.0)
		"assenyala":
			if animator.has_method("play_gesture"):
				animator.play_gesture(&"point", 1.2)
		"mort":
			# Amb física: cau en temps real.
			animator.play_hit(&"plom", Vector3(0.3, 0.0, 1.0), 1.4)
			npc.die(false)
		"cadaver":
			# Caiguda animada, la que fan servir els qui moren lluny.
			npc._corpse._prepare_corpse_state()
			npc._dead = true
			animator.play_death()
			npc._corpse._lay_down(false)


## Mou l'NPC i fa avançar clip i capa procedural pas a pas.
func _advance(npc, action: String, seconds: float) -> void:
	var speed := {"camina": Vector3(0, 0, -1.4), "corre": Vector3(0, 0, -4.6),
		"enrere": Vector3(0, 0, 1.8), "costat": Vector3(1.8, 0, 0), "ajupit": Vector3(0, 0, -1.6),
		"ferit": Vector3(0, 0, -1.8), "persegueix": Vector3(0, 0, -4.6),
		"persegueix_bat": Vector3(0, 0, -4.6), "apunta_corrent": Vector3(0, 0, -4.6), "envesteix": Vector3(0, 0, -4.6)}
	if action == "ferit" and npc.animator().has_method("set_wounded"):
		npc.animator().set_wounded(1.0)
	var character = npc.modular_character()
	if action == "envesteix" and npc.animator().current_attack() != &"":
		# En ser-hi a tocar, es planta i pega.
		speed.erase(action)
	elif action == "planta_cara" and npc.is_hostile():
		speed[action] = Vector3(0, 0, -4.6)
	for i in int(round(seconds / TICK)):
		npc.velocity = npc.global_basis * (speed.get(action, Vector3.ZERO) as Vector3)
		npc.global_position += npc.velocity * TICK
		if action == "gira":
			npc.rotation.y += 2.6 * TICK
		if not npc.is_dead():
			npc._body.animate(TICK)
			character.animation_player().advance(TICK)
		character._process(TICK)


func _build_stage(world: Node3D) -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.32, 0.33, 0.35)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.80, 0.90)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	var holder := WorldEnvironment.new()
	holder.environment = env
	world.add_child(holder)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, 40.0, 0.0)
	sun.light_energy = 1.4
	sun.shadow_enabled = true
	world.add_child(sun)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = WorldBoundaryShape3D.new()
	body.add_child(shape)
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60.0, 60.0)
	floor_mesh.mesh = plane
	var grid := ShaderMaterial.new()
	grid.shader = Shader.new()
	grid.shader.code = "shader_type spatial; varying vec3 w; void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;} void fragment(){vec2 c=floor(w.xz*4.0); ALBEDO=vec3(mix(0.20,0.27,mod(c.x+c.y,2.0))); ROUGHNESS=0.9;}"
	floor_mesh.material_override = grid
	body.add_child(floor_mesh)
	world.add_child(body)

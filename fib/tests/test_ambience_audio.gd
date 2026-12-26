@tool
extends McpTestSuite
## Tests dels sons d'ambient: portes (metall i dues fustes), brunzit continu de
## l'Inhibidor al búnker i bucle de passos mentre el jugador esprinta.

const Lib := preload("res://scripts/ambience_sound_library.gd")
const RunAudioScript := preload("res://scripts/run_audio.gd")
const LoopedAudio3DScript := preload("res://scripts/looped_audio_3d.gd")
const PLAYER_PATH := "res://scripts/player.gd"
const RUN_AUDIO_PATH := "res://scripts/run_audio.gd"
const DOOR_PATH := "res://scripts/door.gd"
const BUNKER_PATH := "res://scripts/bunker_world.gd"


func suite_name() -> String:
	return "ambience_audio"


func suite_teardown() -> void:
	Lib.clear_cache()


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _is_looped(stream: AudioStream) -> bool:
	if stream is AudioStreamMP3:
		return (stream as AudioStreamMP3).loop
	if stream is AudioStreamOggVorbis:
		return (stream as AudioStreamOggVorbis).loop
	return false


## Tots els sons declarats al registre han d'existir al disc i carregar-se.
func test_ambience_files_exist_and_load() -> void:
	var paths: Array[String] = [
		Lib.METAL_DOOR_OPEN_PATH,
		Lib.WOOD_DOOR_OPEN_PATHS[0],
		Lib.WOOD_DOOR_OPEN_PATHS[1],
		Lib.BUNKER_BUZZ_PATH,
		Lib.RUNNING_LOOP_PATH,
	]
	for path in paths:
		assert_true(ResourceLoader.exists(path), "Falta el so d'ambient: %s" % path)
		var stream := Lib.stream_for_path(path)
		assert_true(stream != null, "El so '%s' s'ha de poder carregar" % path)
		if stream != null:
			assert_gt(stream.get_length(), 0.0, "El so '%s' no pot estar buit" % path)


## Les portes metàl·liques tenen un sol so; les de fusta tenen dos sons
## diferents i la tria sempre cau dins del registre.
func test_door_sound_selection_follows_material() -> void:
	assert_eq(
		Lib.door_open_path(true), Lib.METAL_DOOR_OPEN_PATH,
		"Una porta metàl·lica ha de fer servir el so metàl·lic"
	)
	assert_eq(
		Lib.WOOD_DOOR_OPEN_PATHS.size(), 2,
		"Les portes de fusta han de tenir dos sons diferents"
	)
	assert_ne(
		Lib.WOOD_DOOR_OPEN_PATHS[0], Lib.WOOD_DOOR_OPEN_PATHS[1],
		"Els dos sons de fusta no poden ser el mateix fitxer"
	)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261118
	var seen := {}
	for i in range(40):
		var path := Lib.wood_door_open_path(rng)
		assert_true(
			Lib.WOOD_DOOR_OPEN_PATHS.has(path),
			"La tria de fusta ha de sortir del registre, no de '%s'" % path
		)
		seen[path] = true
	assert_eq(
		seen.size(), Lib.WOOD_DOOR_OPEN_PATHS.size(),
		"Amb prou intents han de sortir els dos sons de fusta"
	)


## Els bucles llargs (brunzit i córrer) han de quedar marcats com a loop.
func test_looping_streams_are_looped() -> void:
	var buzz := Lib.bunker_buzz_stream()
	assert_true(buzz != null, "El brunzit del búnker s'ha de carregar")
	if buzz != null:
		assert_true(_is_looped(buzz), "El brunzit del búnker ha de sonar en bucle")
	var running := Lib.running_stream()
	assert_true(running != null, "Els passos de cursa s'han de carregar")
	if running != null:
		assert_true(_is_looped(running), "Els passos de cursa han de sonar en bucle")


## Una porta metàl·lica real ha de quedar amb el reproductor 3D i el so
## metàl·lic carregat en obrir-se.
func test_metal_door_plays_its_sound_on_open() -> void:
	var door := Door.new()
	door.metal_door = true
	track(door)
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null:
		tree.root.add_child(door)
	door._toggle()
	assert_true(door._audio != null, "La porta ha de tenir un reproductor de so")
	if door._audio != null and door._audio.stream != null:
		assert_eq(
			door._audio.stream.resource_path, Lib.METAL_DOOR_OPEN_PATH,
			"En obrir una porta metàl·lica ha de sonar el clip metàl·lic"
		)


## El codi de la porta ha de tocar el so només en obrir, no en tancar.
func test_door_only_plays_sound_when_opening() -> void:
	var text := _read_text(DOOR_PATH)
	assert_contains(text, "@export var metal_door", "La porta ha de declarar el material del so")
	assert_contains(text, "AudioStreamPlayer3D", "El so de la porta ha de ser 3D")
	assert_contains(text, "_play_open_sound()", "La porta ha de tocar el so d'obrir")
	assert_contains(text, "door_open_stream(metal_door)", "El so ha de dependre del material")
	assert_contains(text, "if _open:", "El so només s'ha de disparar en obrir")


## Les portes que ja tenien panell metàl·lic han d'estar marcades per sonar com
## a metàl·liques.
func test_metal_doors_are_marked_in_builders() -> void:
	for path in [
		"res://scripts/bunker_world.gd",
		"res://scripts/clavegueram_world.gd",
		"res://scripts/factory_world.gd",
		"res://scripts/raso_world.gd",
		"res://scripts/manhole_door.gd",
	]:
		var text := _read_text(path)
		assert_contains(
			text, "metal_door = true",
			"El constructor '%s' ha de marcar la seva porta metàl·lica" % path
		)


## El búnker ha de crear el brunzit i arrencar-lo quan l'Inhibidor s'activa,
## també en tornar a l'escena amb el flag ja actiu.
func test_bunker_buzz_starts_with_the_inhibitor() -> void:
	var text := _read_text(BUNKER_PATH)
	assert_contains(text, "_build_buzz_audio()", "El búnker ha de crear el reproductor del brunzit")
	assert_contains(text, "bunker_buzz_stream()", "El búnker ha de carregar el brunzit del registre")
	assert_contains(text, "tt_inhib_dialeg", "Cal comprovar el flag de l'Inhibidor en tornar-hi")
	var start := text.find("func _on_inhibitor_activated")
	var next := text.find("\nfunc ", start + 1)
	assert_gt(start, -1, "Hi ha d'haver el gestor d'activació de l'Inhibidor")
	if start >= 0:
		var body := text.substr(start, (next - start) if next > start else text.length() - start)
		assert_contains(body, "_start_buzz()", "En activar l'Inhibidor ha d'arrencar el brunzit")


## El jugador ha d'engegar el bucle de passos només mentre esprinta de veritat i
## aturar-lo en morir o obrir una pantalla modal.
func test_player_wires_running_loop() -> void:
	var text := _read_text(PLAYER_PATH)
	assert_contains(text, "RunAudioScript", "El jugador ha de carregar el mòdul de passos de cursa")
	assert_contains(text, "_build_run_audio()", "El jugador ha de crear el bucle de passos")
	assert_contains(
		text, "var sprinting := not _crouching and Input.is_action_pressed(\"sprint\")",
		"Cal distingir quan el jugador esprinta"
	)
	assert_contains(text, "_set_running(", "El bucle s'ha d'engegar i apagar des del moviment")
	assert_contains(text, "is_on_floor()", "No ha de sonar córrer mentre el jugador és a l'aire")
	assert_gt(
		text.count("_set_running(false)"), 2,
		"Cal aturar el bucle en morir, en obrir una pantalla i en reviure"
	)
	var run_text := _read_text(RUN_AUDIO_PATH)
	assert_contains(run_text, "running_stream()", "Els passos han de venir del registre d'ambient")
	assert_contains(run_text, "set_running(on: bool)", "El mòdul ha d'exposar l'encesa i l'apagada")
	assert_contains(run_text, "tween_property", "El bucle ha d'entrar i sortir amb *fade*")


## Els mòduls de bucle han de recordar el seu estat i carregar el flux.
func test_loop_modules_manage_their_state() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var run := RunAudioScript.new()
	track(run)
	if tree != null:
		tree.root.add_child(run)
	run.set_running(true)
	assert_true(run.is_running(), "Els passos han de quedar en marxa mentre es corre")
	assert_true(run.stream != null, "Els passos han de tenir un flux carregat")
	run.set_running(false)
	assert_false(run.is_running(), "En aturar-se, el bucle ha de quedar apagat")

	var buzz := LoopedAudio3DScript.new()
	track(buzz)
	buzz.stream = Lib.bunker_buzz_stream()
	buzz.target_volume_db = -12.0
	if tree != null:
		tree.root.add_child(buzz)
	assert_false(buzz.is_looping(), "El brunzit no ha de sonar abans d'activar-lo")
	buzz.play_loop()
	assert_true(buzz.is_looping(), "El brunzit ha de quedar en marxa en activar-lo")
	buzz.stop_loop()
	assert_false(buzz.is_looping(), "El brunzit s'ha de poder aturar")

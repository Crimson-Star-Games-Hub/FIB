@tool
extends McpTestSuite
## La feina de fons passa tota per `FeinaAPart`: carregar uns quants models alhora amb
## `load_threaded_request()`, o sortir amb una tasca a mitges, tancava el joc de cop.

const OWNER := "feina_a_part.gd"
## La pantalla de càrrega llegeix una sola escena, i mentrestant atura `FeinaAPart`.
const LOADER := "loading_screen.gd"


func suite_name() -> String:
	return "feina_a_part"


func _sources(dir: String, out: Dictionary) -> Dictionary:
	for file in DirAccess.get_files_at(dir):
		if file.ends_with(".gd"):
			out[dir.path_join(file)] = FileAccess.get_file_as_string(dir.path_join(file))
	for sub in DirAccess.get_directories_at(dir):
		_sources(dir.path_join(sub), out)
	return out


func test_nobody_loads_or_starts_tasks_on_their_own() -> void:
	var sources := _sources("res://scripts", {})
	assert_gt(sources.size(), 100, "S'han de poder llegir els scripts")
	for path: String in sources:
		var file := path.get_file()
		if file == OWNER:
			continue
		assert_false("WorkerThreadPool." in sources[path], "%s ha de fer servir FeinaAPart.comenca()" % file)
		if file != LOADER:
			assert_false("load_threaded_request(" in sources[path], "%s ha de fer servir FeinaAPart.llegeix()" % file)
	assert_true("FeinaAPart.en_pausa = true" in sources["res://scripts/" + LOADER], "La càrrega d'escena ha d'aturar les altres lectures")


func test_quitting_waits_for_every_task() -> void:
	assert_true("FeinaAPart.tanca()" in FileAccess.get_file_as_string("res://scripts/quit_guard.gd"), "En sortir s'han d'esperar les tasques")
	var out: Array = []
	var id := FeinaAPart.comenca(func() -> void:
		OS.delay_msec(20)
		out.append(7))
	FeinaAPart.acaba_tot()
	assert_eq(out, [7], "La tasca ha d'haver acabat")
	assert_true(FeinaAPart.acabada(id), "Una tasca ja recollida consta com a acabada")
	FeinaAPart.recull(id)


func test_cities_share_the_generated_textures() -> void:
	var builder := load("res://scripts/ciutats/maqueta_builder.gd") as GDScript
	var a: RefCounted = builder.new(null)
	var b: RefCounted = builder.new(null)
	assert_eq(a.call("_sea_material"), b.call("_sea_material"), "L'aigua no s'ha de generar per a cada districte")
	assert_eq(a.call("boirina", Color.GRAY), b.call("boirina", Color.GRAY), "La boirina tampoc")


## Si algú espera `process_frame` en una feina llarga, sortir del joc en aquell moment el fa petar.
func test_long_work_stops_when_the_game_closes() -> void:
	for file: String in ["feina_a_part.gd", "world_slices.gd", "ciutats/districte_transit.gd", "ciutats/districte_vei.gd", "ciutats/maqueta_world.gd", "ciutats/ciutat_desgast.gd"]:
		assert_false("await get_tree().process_frame" in FileAccess.get_file_as_string("res://scripts/" + file), "%s ha d'esperar FeinaAPart.tic()" % file)
		assert_false("await _tree.process_frame" in FileAccess.get_file_as_string("res://scripts/" + file), "%s ha d'esperar FeinaAPart.tic()" % file)
	var done: Array = []
	var work := func() -> void:
		await FeinaAPart.tic(Engine.get_main_loop() as SceneTree)
		done.append(FeinaAPart.tancant)
	work.call()
	assert_eq(done, [], "Encara ha d'esperar")
	FeinaAPart.tanca()
	FeinaAPart.tancant = false
	assert_eq(done, [true], "En tancar ha de plegar de seguida")

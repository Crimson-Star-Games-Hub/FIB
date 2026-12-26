extends SceneTree
## Benchmark headless de les escenes principals.
##
## Ús:
##   godot --headless --path fib --script res://tools/benchmark.gd
##
## Carrega cada escena, deixa passar uns fotogrames d'escalfament, mostreja FPS,
## temps de fotograma, draw calls i memòria, i desa el resultat a
## `user://benchmark.csv`. No modifica cap escena ni cap opció del jugador.

const SCENES: Array[String] = [
	"res://scenes/main_menu.tscn",
	"res://scenes/main.tscn",
	"res://scenes/game.tscn",
	"res://scenes/raso.tscn",
	"res://scenes/platja_naufragi.tscn",
	"res://scenes/ajuntament.tscn",
	"res://scenes/clavegueram.tscn",
	"res://scenes/bunker.tscn",
	"res://scenes/motel.tscn",
	"res://scenes/esglesia.tscn",
	"res://scenes/catacumbes.tscn",
	"res://scenes/fabrica_conserves.tscn",
	"res://scenes/fabrica_hierros.tscn",
	"res://scenes/fabrica_textiles.tscn",
]
const WARMUP_FRAMES := 12
const SAMPLE_FRAMES := 60
const CSV_PATH := "user://benchmark.csv"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var rows: Array[Dictionary] = []
	for path in SCENES:
		if not ResourceLoader.exists(path):
			print("[benchmark] Ometent escena inexistent: ", path)
			continue
		var packed := load(path) as PackedScene
		if packed == null:
			print("[benchmark] No s'ha pogut carregar: ", path)
			continue
		var instance := packed.instantiate()
		if instance == null:
			print("[benchmark] No s'ha pogut instanciar: ", path)
			continue
		root.add_child(instance)
		current_scene = instance
		for _i in range(WARMUP_FRAMES):
			await process_frame
		var fps_sum := 0.0
		var frame_sum := 0.0
		var draw_sum := 0.0
		var vram_sum := 0.0
		var static_sum := 0.0
		for _i in range(SAMPLE_FRAMES):
			await process_frame
			fps_sum += Performance.get_monitor(Performance.TIME_FPS)
			frame_sum += Performance.get_monitor(Performance.TIME_PROCESS)
			draw_sum += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			vram_sum += Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)
			static_sum += Performance.get_monitor(Performance.MEMORY_STATIC)
		var samples := float(SAMPLE_FRAMES)
		var row := {
			"scene": path,
			"fps": fps_sum / samples,
			"frame_ms": frame_sum * 1000.0 / samples,
			"draw_calls": draw_sum / samples,
			"vram_mb": vram_sum / samples / 1048576.0,
			"memory_mb": static_sum / samples / 1048576.0,
		}
		rows.append(row)
		print("[benchmark] %s · %.1f FPS · %.1f ms · %.0f draw calls · %.0f MB VRAM" % [
			path.get_file(), row.fps, row.frame_ms, row.draw_calls, row.vram_mb,
		])
		current_scene = null
		instance.queue_free()
		await process_frame
	_write_csv(rows)
	print("[benchmark] Resultats desats a ", CSV_PATH)
	quit(0)


func _write_csv(rows: Array[Dictionary]) -> void:
	var file := FileAccess.open(CSV_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("[benchmark] No s'ha pogut escriure %s" % CSV_PATH)
		return
	file.store_line("scene,fps,frame_ms,draw_calls,vram_mb,memory_mb")
	for row in rows:
		file.store_line("%s,%.2f,%.3f,%.1f,%.1f,%.1f" % [
			_csv_escape(String(row.scene)),
			float(row.fps),
			float(row.frame_ms),
			float(row.draw_calls),
			float(row.vram_mb),
			float(row.memory_mb),
		])
	file.close()


func _csv_escape(value: String) -> String:
	if value.contains(",") or value.contains("\""):
		return "\"%s\"" % value.replace("\"", "\"\"")
	return value

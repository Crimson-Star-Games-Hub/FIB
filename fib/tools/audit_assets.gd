extends SceneTree
## Auditoria d'assets sense esborrar res.
##
## Ús:
##   godot --headless --path fib --script res://tools/audit_assets.gd
##
## Recorre `res://assets`, calcula la mida de cada recurs i marca si el seu nom
## apareix en alguna escena, script, recurs, diàleg o test. Desa el detall a
## `user://asset_audit.csv` i mostra un resum per extensió i els 20 fitxers més
## grossos. La columna `referenced` és orientativa: un `false` vol dir que cal
## revisar-lo, no que es pugui esborrar automàticament.

const ASSETS_ROOT := "res://assets"
const CSV_PATH := "user://asset_audit.csv"
const REFERENCE_ROOTS: Array[String] = [
	"res://scripts",
	"res://scenes",
	"res://dialogues",
	"res://quests",
	"res://shaders",
	"res://tests",
]
const ASSET_EXTENSIONS: Array[String] = [
	"png", "jpg", "jpeg", "webp", "tga", "exr", "hdr", "bmp",
	"glb", "gltf", "fbx", "obj", "blend",
	"wav", "mp3", "ogg", "flac",
	"ttf", "otf", "woff", "woff2",
]
const TEXT_EXTENSIONS: Array[String] = ["gd", "tscn", "tres", "json", "cfg", "md", "shader"]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var assets: Array[String] = []
	_collect_files(ASSETS_ROOT, assets)
	var references := _collect_references()
	var rows: Array[Dictionary] = []
	var totals := {}
	var total_bytes := 0
	var unreferenced := 0
	for path in assets:
		var ext := path.get_extension().to_lower()
		if not ASSET_EXTENSIONS.has(ext):
			continue
		var size := _file_size(path)
		var referenced := references.contains(path.get_file())
		rows.append({"path": path, "size": size, "ext": ext, "referenced": referenced})
		totals[ext] = int(totals.get(ext, 0)) + size
		total_bytes += size
		if not referenced:
			unreferenced += 1
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.size) > int(b.size)
	)
	_write_csv(rows)
	print("[audit] %d assets · %.2f GB · %d possibles no referenciats" % [
		rows.size(), total_bytes / 1073741824.0, unreferenced,
	])
	for ext in totals.keys():
		print("  %-5s %.2f GB" % [ext, int(totals[ext]) / 1073741824.0])
	print("[audit] 20 fitxers més grossos:")
	for i in range(mini(20, rows.size())):
		print("  %7.1f MB · %s%s" % [
			int(rows[i].size) / 1048576.0,
			String(rows[i].path),
			"" if bool(rows[i].referenced) else "  [revisar]",
		])
	print("[audit] Detall desat a ", CSV_PATH)
	quit(0)


func _collect_files(dir_path: String, out: Array[String]) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var name := dir.get_next()
	while not name.is_empty():
		if name != "." and name != "..":
			var path := dir_path.path_join(name)
			if dir.current_is_dir():
				_collect_files(path, out)
			else:
				out.append(path)
		name = dir.get_next()
	dir.list_dir_end()


func _collect_references() -> String:
	var text := ""
	var files: Array[String] = []
	for root in REFERENCE_ROOTS:
		_collect_files(root, files)
	for path in files:
		if not TEXT_EXTENSIONS.has(path.get_extension().to_lower()):
			continue
		var content := FileAccess.get_file_as_string(path)
		if not content.is_empty():
			text += content
	return text


func _file_size(path: String) -> int:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return 0
	var size := file.get_length()
	file.close()
	return size


func _write_csv(rows: Array[Dictionary]) -> void:
	var file := FileAccess.open(CSV_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("[audit] No s'ha pogut escriure %s" % CSV_PATH)
		return
	file.store_line("path,size_bytes,extension,referenced")
	for row in rows:
		file.store_line("%s,%d,%s,%s" % [
			_csv_escape(String(row.path)),
			int(row.size),
			String(row.ext),
			"true" if bool(row.referenced) else "false",
		])
	file.close()


func _csv_escape(value: String) -> String:
	if value.contains(",") or value.contains("\""):
		return "\"%s\"" % value.replace("\"", "\"\"")
	return value

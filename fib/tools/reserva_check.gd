extends SceneTree
## Comprova peces del kit de reserva directament del GLB, sense importar-les:
## materials coneguts, pressupost, base i cares coplanars.
##
##   godot --headless --path fib --script res://tools/reserva_check.gd -- RV_Nom|familia ...

const ROOT := "res://assets/models/reserva/"
const MAX_TRIS := 15000
const MAX_TRIS_VEHICLE := 30000
const MAX_SURFACES := 17


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var wanted := OS.get_cmdline_user_args()
	var bad := 0
	var count := 0
	for family in DirAccess.get_directories_at(ROOT):
		for file in DirAccess.get_files_at(ROOT + family):
			var id := file.get_basename()
			if not file.ends_with(".glb") or not (wanted.is_empty() or wanted.has(id) or wanted.has(family)):
				continue
			count += 1
			var problems := _check(ROOT + family + "/" + file, family)
			bad += int(not problems.is_empty())
			print("%s %s %s" % ["MALAMENT" if not problems.is_empty() else "CORRECTE", id, "; ".join(problems)])
	print("RESERVA: %d peces, %d amb problemes" % [count, bad])
	quit(1 if bad > 0 else 0)


func _check(path: String, family: String) -> PackedStringArray:
	var out := PackedStringArray()
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(path), state) != OK:
		return PackedStringArray(["no es pot llegir"])
	var inst := doc.generate_scene(state) as Node3D
	root.add_child(inst)
	var tris := 0
	var surfaces := 0
	for mi: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			surfaces += 1
			tris += (mi.mesh as ArrayMesh).surface_get_array_index_len(s) / 3
			var mat_name := String(mi.mesh.surface_get_material(s).resource_name)
			# Una textura encara no importada no compta com a material desconegut.
			var file := mat_name.substr(mat_name.find("_", 8) + 1)
			var printed := mat_name.begins_with("MAT_RvTex")
			if printed and not (FileAccess.file_exists("res://assets/materials/reserva/%s.png" % file) or FileAccess.file_exists("res://assets/materials/reserva/%s.jpg" % file)):
				out.append("falta la textura " + file)
			elif not printed and ReservaMaterialLibrary.get_material(mat_name) == null:
				out.append("material desconegut " + mat_name)
	var limit := MAX_TRIS_VEHICLE if family.begins_with("vehicles") else MAX_TRIS
	if tris > limit:
		out.append("%d triangles (màxim %d)" % [tris, limit])
	if surfaces > MAX_SURFACES:
		out.append("%d materials (màxim %d)" % [surfaces, MAX_SURFACES])
	for hit in ZfightGuard.find_conflicts(inst, {"max_conflicts": 3}):
		out.append("cares coplanars: %s" % str(hit).left(260))
	inst.free()
	return out

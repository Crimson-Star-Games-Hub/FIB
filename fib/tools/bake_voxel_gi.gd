extends SceneTree
## Eina per coure les dades de `VoxelGI` dels mons estàtics (Fase F).
##
## Godot 4.6 no permet coure VoxelGI en mode headless (el renderitzador dummy
## no executa el baker), però sí amb el renderitzador real. Per tant aquesta
## eina s'executa **sense `--headless`**:
##
##   godot --path fib --script res://tools/bake_voxel_gi.gd
##   godot --path fib --script res://tools/bake_voxel_gi.gd -- main esglesia
##
## Sense arguments cou tots els interiors de `AdvancedLighting.GI_CONFIG` i
## desa `res://assets/lighting/voxel_gi/<zone>.res`. Les escenes es munten amb
## els seus builders, s'espera que `StaticBatcher` acabi i es baixa cada zona
## amb la mateixa caixa que després carrega `AdvancedLighting` en joc. Si es
## canvia l'arquitectura o les llums fixes d'una zona, cal tornar a executar
## l'eina per a aquella zona.

const AdvancedLightingScript := preload("res://scripts/advanced_lighting.gd")

const ZONE_TO_SCENE := {
	"mansion": "main",
	"hospital": "game",
	"esglesia": "esglesia",
	"ajuntament": "ajuntament",
	"motel": "motel",
	"casa_raso": "casa_raso",
	"catacumbes": "catacumbes",
	"clavegueram": "clavegueram",
	"bunker": "bunker",
	"fabrica_conserves": "fabrica_conserves",
	"fabrica_hierros": "fabrica_hierros",
	"fabrica_textiles": "fabrica_textiles",
	"caos_caridad": "caos_caridad",
	"caos_coso": "caos_coso",
	"caos_embajada": "caos_embajada",
	"caos_almacen": "caos_almacen",
}
const GI_DIR := "res://assets/lighting/voxel_gi/"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	print("[bake_voxel_gi] renderitzador: ", RenderingServer.get_current_rendering_method(),
		" / ", DisplayServer.get_name())
	if DisplayServer.get_name() == "headless":
		push_error("[bake_voxel_gi] Cal executar-lo sense --headless perquè el VoxelGI baker necessita GPU.")
		quit(1)
		return
	var wanted := OS.get_cmdline_user_args()
	if wanted.is_empty():
		for z in AdvancedLightingScript.gi_zones():
			wanted.append(String(z))
	var saved := 0
	for zone in wanted:
		if not ZONE_TO_SCENE.has(zone):
			printerr("[bake_voxel_gi] zona desconeguda: ", zone)
			continue
		if await _bake_zone(String(zone)):
			saved += 1
	print("[bake_voxel_gi] fetes %d/%d zones" % [saved, wanted.size()])
	quit(0 if saved == wanted.size() else 1)


func _bake_zone(zone: String) -> bool:
	var t0 := Time.get_ticks_msec()
	var scene_name: String = ZONE_TO_SCENE[zone]
	var scene_path := "res://scenes/%s.tscn" % scene_name
	if not ResourceLoader.exists(scene_path):
		printerr("[bake_voxel_gi] no existeix ", scene_path)
		return false
	var packed := load(scene_path) as PackedScene
	if packed == null:
		printerr("[bake_voxel_gi] no es pot carregar ", scene_path)
		return false
	print("[bake_voxel_gi] %s (%s): muntant escena..." % [zone, scene_path])
	var inst := packed.instantiate() as Node3D
	if inst == null:
		return false
	get_root().add_child(inst)
	# Els builders munten la geometria a _ready; StaticBatcher i l'AmbientLife
	# acaben als primers fotogrames. Esperem prou fotogrames perquè el resultat
	# cuit inclogui tota la malla estàtica final.
	for i in range(5):
		await process_frame
	await physics_frame
	await process_frame
	# Si l'escena ja ha carregat una VoxelGI anterior, la traiem perquè no
	# interfereixi en el cuit nou.
	for old in inst.find_children("*", "VoxelGI", true, false):
		old.queue_free()
	await process_frame
	var cfg: Dictionary = AdvancedLightingScript.GI_CONFIG[zone]
	var vgi := VoxelGI.new()
	vgi.position = cfg["pos"]
	vgi.size = cfg["size"]
	vgi.subdiv = int(cfg.get("subdiv", 0))
	inst.add_child(vgi)
	await process_frame
	var tb := Time.get_ticks_msec()
	vgi.bake(inst, false)
	await process_frame
	if vgi.data == null:
		printerr("[bake_voxel_gi] %s: bake() no ha generat dades" % zone)
		inst.queue_free()
		return false
	vgi.data.interior = true
	vgi.data.use_two_bounces = true
	vgi.data.energy = 1.0
	vgi.data.dynamic_range = 4.0
	var out_dir := ProjectSettings.globalize_path(GI_DIR)
	DirAccess.make_dir_recursive_absolute(out_dir)
	var out_path := GI_DIR + zone + ".res"
	var err := ResourceSaver.save(vgi.data, out_path)
	var size := 0
	if FileAccess.file_exists(out_path):
		size = FileAccess.get_file_as_bytes(out_path).size()
	print("[bake_voxel_gi] %s: cuit en %d ms, desat %s (%d KB, err=%d, total %d ms)" % [
		zone, Time.get_ticks_msec() - tb, out_path, size / 1024, err, Time.get_ticks_msec() - t0])
	inst.queue_free()
	await process_frame
	return err == OK and size > 0

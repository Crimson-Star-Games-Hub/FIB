@tool
extends McpTestSuite
## Kit de reserva (`assets/models/reserva/`): peces fetes per avançat, encara sense
## lloc a cap escena. El catàleg i els GLB han de quadrar, i totes han de poder
## sortir al joc tal com estan.

const ROOT := "res://assets/models/reserva/"
const MOUNTS := ["terra", "paret", "sostre", "sobretaula"]
const MAX_TRIS := 15000
const MAX_TRIS_VEHICLE := 30000
const MAX_SURFACES := 17
const MIN_PIECES := 300
## Una peça de terra pot tenir l'origen com a molt a aquesta distància de la base.
const BASE_TOLERANCE := 0.03
## Les que no hi toquen a posta: mig enterrades a la sorra, o canonades sobre `RV_PipeSupport`.
const OFF_GROUND := ["RV_RowboatBeached", "RV_BoatSkeleton", "RV_SailboatAground", "RV_MusselPile", "RV_WhaleSkeleton",
	"RV_MutantJellyfish", "RV_PipeStraight", "RV_PipeElbow", "RV_PipeTee"]


func suite_name() -> String:
	return "reserva_assets"


func test_every_model_has_a_sheet_and_every_sheet_a_model() -> void:
	var found := {}
	for family in DirAccess.get_directories_at(ROOT):
		for file in DirAccess.get_files_at(ROOT + family):
			if file.ends_with(".glb"):
				found[file.get_basename()] = family
	var catalog := ReservaAssets.catalog()
	assert_true(catalog.size() >= MIN_PIECES, "El catàleg té %d peces" % catalog.size())
	for id: String in found:
		assert_true(catalog.has(id) and catalog[id].familia == found[id], "%s no té fitxa" % id)
	for id: String in catalog:
		assert_true(found.has(id), "%s té fitxa però no té model" % id)
		var sheet: Dictionary = catalog[id]
		assert_true(MOUNTS.has(sheet.muntatge), "%s: muntatge desconegut" % id)
		assert_true(not String(sheet.descripcio).is_empty() and not (sheet.etiquetes as Array).is_empty(), "%s sense descripció o etiquetes" % id)


func test_every_piece_is_ready_for_the_game() -> void:
	var holder := Node3D.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(holder)
	track(holder)
	var bad: Array[String] = []
	for id: String in ReservaAssets.catalog():
		var scene := load(ReservaAssets.path_for(id)) as PackedScene
		if scene == null:
			bad.append("%s: no es carrega" % id)
			continue
		var inst := scene.instantiate() as Node3D
		holder.add_child(inst)
		bad.append_array(_problems(id, ReservaAssets.catalog()[id], inst))
		inst.free()
	assert_true(bad.is_empty(), "\n".join(bad))


## Tot el que impediria fer servir la peça al joc.
func _problems(id: String, sheet: Dictionary, inst: Node3D) -> Array[String]:
	var bad: Array[String] = []
	var tris := 0
	var surfaces := 0
	for mi: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			surfaces += 1
			tris += mi.mesh.surface_get_array_index_len(s) / 3
			var mat_name := String(mi.mesh.surface_get_material(s).resource_name)
			if ReservaMaterialLibrary.get_material(mat_name) == null:
				bad.append("%s: material desconegut %s" % [id, mat_name])
	var limit := MAX_TRIS_VEHICLE if String(sheet.familia).begins_with("vehicles") else MAX_TRIS
	if tris <= 0 or tris > limit:
		bad.append("%s té %d triangles" % [id, tris])
	if surfaces > MAX_SURFACES:
		bad.append("%s té %d materials" % [id, surfaces])
	if sheet.muntatge in ["terra", "sobretaula"] and not OFF_GROUND.has(id):
		var base := MansionAssets.local_aabb(inst).position.y
		if absf(base) > BASE_TOLERANCE:
			bad.append("%s: la base és a %.3f m de l'origen" % [id, base])
	var hits := ZfightGuard.find_conflicts(inst, {"max_conflicts": 1})
	if not hits.is_empty():
		bad.append("%s: cares coplanars %s" % [id, str(hits)])
	return bad


func test_materials_are_textured_and_not_flat() -> void:
	for key: String in ReservaMaterialLibrary.ROWS:
		var mat := ReservaMaterialLibrary.get_material(ReservaMaterialLibrary.PREFIX + key) as ShaderMaterial
		assert_true(mat != null and mat.get_shader_parameter("albedo_tex") != null, "%s sense textura" % key)


func test_printed_faces_stay_in_front_of_their_board() -> void:
	var print_lift := SurfaceLift.of(ReservaMaterialLibrary.get_material("MAT_RvTex_carrer_rotulo_parque"))
	for key: String in ReservaMaterialLibrary.ROWS:
		var board := ReservaMaterialLibrary.get_material(ReservaMaterialLibrary.PREFIX + key)
		assert_true(print_lift > SurfaceLift.of(board), "%s taparia una cara impresa vista de lluny" % key)


func test_spawn_places_collides_and_recolours() -> void:
	var holder := Node3D.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(holder)
	track(holder)
	var wrapper := ReservaAssets.spawn(holder, "RV_ButaneOrange", Vector3(1, 0, 2), 90.0, 1.0, true,
		{"MAT_RvPaintOrange": "MAT_RvPaintNavy"})
	assert_true(wrapper.has_meta(&"fib_asset"), "Les auditories han de reconèixer la peça")
	assert_eq(wrapper.position, Vector3(1, 0, 2), "Ha de quedar al lloc demanat")
	assert_false(wrapper.find_children("*", "StaticBody3D", true, false).is_empty(), "Ha de tenir col·lisió")
	var names := []
	for mi: MeshInstance3D in wrapper.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			names.append(mi.get_active_material(s).resource_name)
	assert_true(names.has("MAT_RvPaintNavy") and not names.has("MAT_RvPaintOrange"), "El canvi de color s'ha d'aplicar")
	assert_true(ReservaAssets.find("vida").has("RV_ButaneOrange"), "S'ha de trobar per família")
	assert_true(ReservaAssets.find("cuina").has("RV_ButaneOrange"), "S'ha de trobar per etiqueta")

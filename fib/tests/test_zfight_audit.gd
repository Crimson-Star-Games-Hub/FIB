@tool
extends McpTestSuite
## Proves de l'auditoria de z-fighting estesa i de les correccions de cares
## coplanars a les closes de les zones (finestres, cornises, bigues, soleres,
## juntes, sòcols, decals i portes).


func suite_name() -> String:
	return "zfight_audit"


func test_audit_covers_all_3d_zones() -> void:
	var text := FileAccess.get_file_as_string("res://tests/audit_zfight.gd")
	for path in [
		"res://scenes/main.tscn", "res://scenes/game.tscn", "res://scenes/raso.tscn",
		"res://scenes/clavegueram.tscn", "res://scenes/bunker.tscn",
		"res://scenes/ajuntament.tscn", "res://scenes/motel.tscn",
		"res://scenes/esglesia.tscn", "res://scenes/catacumbes.tscn",
		"res://scenes/fabrica_conserves.tscn", "res://scenes/fabrica_hierros.tscn",
		"res://scenes/fabrica_textiles.tscn",
	]:
		assert_contains(text, path, "L'auditoria ha de cobrir %s" % path)
	assert_contains(text, "var indices := PackedInt32Array()",
		"L'auditoria ha de tolerar malles sense índexs (PackedInt32Array buit)")
	assert_contains(text, "if arrays[Mesh.ARRAY_INDEX] != null:",
		"L'auditoria ha de comprovar ARRAY_INDEX abans d'assignar-lo")
	assert_contains(text, "_tri_overlap", "L'auditoria ha de separar triangles coplanars per SAT")


func test_shell_fixes_sense_cares_coplanars() -> void:
	var church := FileAccess.get_file_as_string("res://scripts/church_shell.gd")
	for marker in ["var low_t := WALL_T + 0.02", "Vector3(2.34, 0.05, 0.06)",
			"Vector3(0.045, 1.04, 0.03)", "Z1 - Z0 - WALL_T + 0.04"]:
		assert_contains(church, marker, "ChurchShell ha de mantenir '%s'" % marker)

	var motel := FileAccess.get_file_as_string("res://scripts/motel_world.gd")
	for marker in ["FLOOR_H - 0.16", "FLOOR_H - 0.11", "X1 - X0 - WALL_T", "10.85"]:
		assert_contains(motel, marker, "MotelWorld ha de mantenir '%s'" % marker)

	var factory := FileAccess.get_file_as_string("res://scripts/factory_shell.gd")
	for marker in ["Vector3(width + 0.06, 0.07, 0.19)", "Vector3(0.07, height + 0.04, 0.20)",
			"Vector3(width + 0.04, 0.12, 0.56)", "Vector3(0.07, 0.010, Z_HALF * 2.0 - 0.4)"]:
		assert_contains(factory, marker, "FactoryShell ha de mantenir '%s'" % marker)
	var wear := FileAccess.get_file_as_string("res://scripts/factory_wear.gd")
	for marker in ["_placed_decals", "absf(float(d[\"u\"]) - along)"]:
		assert_contains(wear, marker, "FactoryWear ha de mantenir '%s'" % marker)
	var builder := FileAccess.get_file_as_string("res://scripts/factory_builder.gd")
	for marker in ["_stain_index", "var lift := 0.0009"]:
		assert_contains(builder, marker, "FactoryBuilder ha de mantenir '%s'" % marker)

	var bunker := FileAccess.get_file_as_string("res://scripts/bunker_shell.gd")
	for marker in ["func _wall_box", "var top := y_top + 0.03", "var bottom := -0.06 + float(_wall_seq % 37) * 0.002"]:
		assert_contains(bunker, marker, "BunkerShell ha de mantenir '%s'" % marker)

	var sewer := FileAccess.get_file_as_string("res://scripts/clavegueram_shell.gd")
	for marker in ["func wall_box", "face_sign * 0.026", "CEIL_H - 0.14, z_beam"]:
		assert_contains(sewer, marker, "ClavegueramShell ha de mantenir '%s'" % marker)

	var crypt := FileAccess.get_file_as_string("res://scripts/catacumbes_shell.gd")
	for marker in ["_floor_patch_rects", "func wall_box", "Vector3(fx, 0.426, mid)", "Vector3(2.38, 0.009, lz)"]:
		assert_contains(crypt, marker, "CatacumbesShell ha de mantenir '%s'" % marker)
	var crypt_wear := FileAccess.get_file_as_string("res://scripts/catacumbes_wear.gd")
	assert_contains(crypt_wear, "_placed_decals", "CatacumbesWear ha de descartar decals coincidents")

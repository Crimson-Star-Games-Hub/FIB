@tool
extends McpTestSuite
## Separació de profunditat entre materials (`SurfaceLift`).


func suite_name() -> String:
	return "surface_lift"


func test_trims_win_over_their_base() -> void:
	var brass := SurfaceLift.of(HeroMaterialLibrary.get_material("MAT_BrassAged"))
	var steel := SurfaceLift.of(HeroMaterialLibrary.get_material("MAT_Steel"))
	var wood := SurfaceLift.of(HeroMaterialLibrary.get_material("MAT_Wood"))
	var concrete := SurfaceLift.of(HeroMaterialLibrary.get_material("MAT_ConcreteDark"))
	assert_gt(brass, steel, "El llautó ha de quedar davant de l'acer")
	assert_gt(steel, wood, "L'acer ha de quedar davant de la fusta")
	assert_gt(wood, concrete, "La fusta ha de quedar davant del formigó")


## Parelles d'una mateixa peça que coincidien segons l'ordre de càrrega.
func test_known_pairs_never_share_a_family() -> void:
	for pair in [["MAT_Paper", "MAT_HazardYellow"], ["MAT_FactoryBrick", "MAT_ConcreteDark"]]:
		assert_gt(SurfaceLift.family_of(pair[0]), SurfaceLift.family_of(pair[1]),
			"%s ha de quedar davant de %s" % pair)


func test_lift_is_imperceptible() -> void:
	var most := SurfaceLift.amount(SurfaceLift.Family.PAPER)
	assert_gt(0.002, most * 5.0, "A 5 m no pot avançar més de 2 mm")
	assert_gt(0.005, most * 20.0, "A 20 m no pot tapar un text separat 5 mm de la placa")


## `z_clip_scale` creix amb el quadrat de la distància: travessava parets i rètols.
func test_no_material_uses_z_clip_scale() -> void:
	for mat in [MaterialFactory.make_metal(Color(0.5, 0.5, 0.5)),
			MaterialFactory.make_gold(Color(0.8, 0.6, 0.3)), PbrMaterialLibrary.make(&"wood")]:
		assert_false(mat.use_z_clip_scale, "Els materials estàndard no s'avancen")
		assert_false(mat.grow, "Inflar la malla obre escletxes a les arestes")
	var code := FileAccess.get_file_as_string("res://shaders/hero_pbr_body.gdshaderinc")
	assert_false(code.contains("Z_CLIP_SCALE ="), "L'ombrejador ha d'avançar en proporció a la distància")


## La qualitat Baix canvia d'ombrejador: la separació hi ha de ser igualment.
func test_both_hero_shaders_support_the_lift() -> void:
	for path in [PbrShaderMaterial.SHADER_PATH, PbrShaderMaterial.SIMPLE_SHADER_PATH]:
		var names := (load(path) as Shader).get_shader_uniform_list().map(func(u): return u.name)
		assert_true(String(SurfaceLift.SHADER_PARAM) in names, "%s no separa les superfícies" % path)

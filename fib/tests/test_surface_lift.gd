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


func test_same_material_keeps_its_place() -> void:
	assert_eq(SurfaceLift.amount(SurfaceLift.Family.WOOD, "MAT_Wood"),
		SurfaceLift.amount(SurfaceLift.Family.WOOD, "MAT_Wood"),
		"Un material no pot canviar de lloc d'una càrrega a l'altra")


func test_world_materials_are_all_different() -> void:
	var seen := []
	for i in SurfaceLift.ORDERS:
		var lift := SurfaceLift.of(MaterialFactory.make_material(Color(0.3, 0.3, 0.3)))
		for other in seen:
			assert_gt(absf(lift - float(other)), SurfaceLift.MIN_SEPARATION,
				"Dos materials seguits del mateix món no poden coincidir")
		seen.append(lift)


func test_shape_is_untouched() -> void:
	var mat := MaterialFactory.make_metal(Color(0.5, 0.5, 0.5))
	assert_false(mat.grow, "Inflar la malla obre escletxes a les arestes")
	assert_true(mat.use_z_clip_scale, "La separació ha de ser només de profunditat")
	assert_gt(0.001, 1.0 - mat.z_clip_scale, "Ha de ser imperceptible")
	var glass := MaterialFactory.make_glass(Color(0.5, 0.5, 0.5, 0.4))
	assert_eq(SurfaceLift.of(glass), 0.0, "El vidre ja té el seu propi ordre de pintat")


## Amb `z_clip_scale` directe, a 30 m una superfície tapava el que tenia 12 m al davant.
func test_far_surfaces_do_not_show_through_walls() -> void:
	var mat := MaterialFactory.make_metal(Color(0.5, 0.5, 0.5))
	var shift := 30.0 * 30.0 * (1.0 - mat.z_clip_scale) / SurfaceLift.CAMERA_NEAR
	assert_gt(shift, 0.0, "De lluny també s'han de separar")
	assert_gt(0.2, shift, "A 30 m no pot travessar una paret")
	var body := FileAccess.get_file_as_string("res://shaders/hero_pbr_body.gdshaderinc")
	assert_false(body.contains("Z_CLIP_SCALE"), "Al shader propi la separació ha de ser proporcional a la distància")


## De lluny, la placa s'avançava més que els mil·límetres que la separen del text.
func test_sign_faces_stay_in_front_of_their_plate() -> void:
	var face := SignLibrary.material_for("URGENCIAS", SignLibrary.style_for_hospital("URGENCIAS"))
	assert_true(face != null and face.use_z_clip_scale, "La cara del rètol també s'ha d'avançar")
	for plate in ["MAT_BrassAged", "MAT_Steel", "MAT_HazardYellow"]:
		assert_gt(SurfaceLift.of(face), SurfaceLift.of(HeroMaterialLibrary.get_material(plate)),
			"El text ha de quedar davant de %s" % plate)


## La qualitat Baix canvia d'ombrejador: la separació hi ha de ser igualment.
func test_both_hero_shaders_support_the_lift() -> void:
	for path in [PbrShaderMaterial.SHADER_PATH, PbrShaderMaterial.SIMPLE_SHADER_PATH]:
		var names := (load(path) as Shader).get_shader_uniform_list().map(func(u): return u.name)
		assert_true(String(SurfaceLift.SHADER_PARAM) in names, "%s no separa les superfícies" % path)


## Els materials que es toquen tenen un torn fix: abans depenia de quins llocs s'haguessin visitat.
func test_touching_materials_do_not_depend_on_the_visit_order() -> void:
	assert_gt(SurfaceLift.FIXED.size(), 50, "Falta la taula de torns")
	for id: String in SurfaceLift.FIXED:
		var n := int(SurfaceLift.FIXED[id])
		assert_true(n > 0 and n < SurfaceLift.ORDERS, "%s: torn fora de lloc" % id)
		var family := int(id.get_slice("/", 0)) as SurfaceLift.Family
		assert_eq(SurfaceLift.amount(family, id.trim_prefix("%d/" % family)), family * SurfaceLift.FAMILY_STEP + n * SurfaceLift.ORDER_STEP, "%s ha de fer servir el seu torn" % id)
	assert_gt(SurfaceLift.amount(SurfaceLift.Family.BASE, "MAT_ProvaSenseTorn"), 0.0, "Cap material amb nom no es pot quedar sense separar")

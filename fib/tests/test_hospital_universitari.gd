@tool
extends McpTestSuite
## Kit `HUT_` (Hospital Universitari de Terrassa): que els mòduls encaixin, que s'hi pugui entrar i que els rètols portin
## la seva textura. El que és comú a tots els kits ja ho mira `test_city_kit.gd`.

const BAY := 8.0
const ROOF := 14.4
## La façana pot sortir uns mil·límetres de la graella: el generador infla les peces.
const SLACK := 0.03


func test_facade_modules_tile_every_eight_metres() -> void:
	for row: Array in [["HUT_Facana", 1], ["HUT_FacanaVella", 1], ["HUT_Entrada", 2], ["HUT_Coberta", 1], ["HUT_CobertaTecnica", 1]]:
		var box := CityKit.bounds(row[0])
		assert_true(absf(box.size.x - BAY * int(row[1])) < SLACK, "%s fa %.3f m d'ample" % [row[0], box.size.x])
		assert_true(absf(box.get_center().x) < SLACK, "%s no és centrat" % row[0])


func test_facades_and_entrance_share_the_same_height() -> void:
	var top := CityKit.bounds("HUT_Facana").end.y
	assert_true(top > ROOF, "L'ampit ha de passar del terrat")
	for asset: String in ["HUT_FacanaVella", "HUT_Entrada"]:
		assert_true(absf(CityKit.bounds(asset).end.y - top) < SLACK, "%s no té la mateixa alçada" % asset)
	assert_true(CityKit.bounds("HUT_Cantonada").end.y > top, "La cantonada ha de tapar el cap de l'ampit")


## Del carrer a cada porta, per sota la marquesina, ha de passar una persona amb una llitera al costat.
func test_the_way_in_is_clear_under_the_canopy() -> void:
	var doors := CityKit.anchors("HUT_Entrada", "door")
	assert_eq(doors.size(), 2, "L'entrada té dues portes dobles")
	for door in doors:
		assert_true(float(door["width"]) >= 2.0, "La porta doble ha de deixar passar una llitera")
		var from: Vector3 = door["position"]
		var corridor := AABB(Vector3(from.x - 0.9, 0.1, 0.05), Vector3(1.8, 3.2, 7.0))
		for raw: Array in CityKit.catalog()["HUT_Entrada"]["solids"]:
			var size := Vector3(raw[3], raw[4], raw[5])
			assert_false(AABB(Vector3(raw[0], raw[1], raw[2]) - size * 0.5, size).intersects(corridor),
				"Una col·lisió tapa el camí de la porta x = %.2f" % from.x)


func test_signs_carry_their_painted_face() -> void:
	for asset: String in ["HUT_Placa", "HUT_Totem"]:
		var mat := CityMaterialLibrary.get_material("MAT_KcHut" + asset.trim_prefix("HUT_")) as StandardMaterial3D
		assert_true(mat != null, "%s no té material de rètol" % asset)
		if mat == null:
			continue
		assert_true(mat.albedo_texture != null and mat.normal_texture != null and mat.roughness_texture != null,
			"El rètol de %s ha de ser PBR" % asset)
		# La textura no es pot deformar: la cara i la imatge han de tenir la mateixa proporció.
		var box := CityKit.bounds(asset)
		var face := Vector2(3.2, 0.8) if asset == "HUT_Placa" else Vector2(1.6, 3.2)
		assert_true(box.size.x >= face.x and box.size.y >= face.y, "%s és més petit que la seva cara" % asset)
		assert_true(absf(mat.albedo_texture.get_size().aspect() - face.aspect()) < 0.01, "%s deforma el text" % asset)


func test_stretcher_fits_through_the_doors_and_a_ward() -> void:
	var box := CityKit.bounds("HUT_Llitera")
	assert_true(box.size.x < 1.0, "La llitera ha de passar per una fulla de porta (%.2f m)" % box.size.x)
	assert_true(box.size.y > 1.9 and box.size.y < 2.3, "El pal de sèrum no pot tocar el sostre")

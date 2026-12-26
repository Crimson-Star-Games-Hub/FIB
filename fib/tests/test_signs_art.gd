extends McpTestSuite
## Cares de rètol pintades (`SignLibrary` + `assets/materials/signs/`):
## manifest complet, totes les textures importables, proporcions coherents i
## creació de la cara amb el material il·luminat (PBR) i alpha scissor.

const ROOT := "res://assets/materials/signs/"

## Claus que han d'existir sí o sí (una per cada rètol físic del joc).
const REQUIRED_KEYS := [
	"plaza|PLAZA_MAYOR",
	"hospital_ext|HOSPITAL_GENERAL",
	"hospital_ext|SERVICIOS_GENERALES",
	"hospital_red|URGENCIAS",
	"market|APARCAMIENTO",
	"market|MERCADO",
	"gas|ANTIGUA_GASOLINERA",
	"motel_ext|RECEPCION",
	"factory|CONSERVAS_DEL_MAR",
	"factory|HIERROS_DEL_MAR",
	"factory|TEXTILES_RUIZ",
	"factory|MUELLE_DE_CARGA",
	"factory|OFICINA",
	"factory|VESTUARIO",
	"factory|ENLATADO",
	"factory|CAMARA_FRIA",
	"factory|FORJA",
	"factory|TALLER_DE_HIERRO",
	"factory|TELARES",
	"factory|TINTORERIA",
	"factory|SALIDA",
	"welcome|EL_RASO",
	"hospital|HOSPITAL_CENTRAL",
	"hospital_red|URGENCIAS",
	"hospital|SALA_DE_RECUPERACION",
	"hospital|QUIROFANO",
	"hospital|RECEPCION",
	"hospital|LAVESE_LAS_MANOS",
	"hospital|PROHIBIDO_FUMAR",
	"hospital|ZONA_RESTRINGIDA",
	"hospital|PLANTA_0",
	"hospital|PLANTA_1",
	"hospital|ESCALERA_PLANTA_1",
	"hospital|ASCENSOR_1",
	"hospital|ASCENSOR_2",
	"hospital|CONSULTA_EXTERNA",
	"hospital|FARMACIA",
	"hospital_way|SALIDA",
	"hospital_way|URGENCIAS",
	"hospital_way|QUIROFANO",
	"hospital_ceiling|URGENCIAS",
	"hospital_dir|DIRECTORIO",
	"civic|SALON_DE_PLENOS",
	"civic|OFICINA_DE_REGISTRO",
	"civic|DESPACHO_DEL_ALCALDE",
	"civic_way|SALIDA",
	"church|CAPILLA_DEL_SANTISIMO",
	"church|SACRISTIA",
	"church|CATACUMBAS",
	"sewer|MANTENIMIENTO",
	"sewer|LIMPIEZA",
	"sewer|DECANTACION",
	"bunker|ZONA_DE_SEGURIDAD",
	"bunker|ALMACEN",
	"bunker|GENERADORES",
	"bunker|SALA_DE_CONTROL",
	"motel|RECEPCION",
	"motel|NO_MOLESTAR",
	"motel|PLANTA_ALTA",
	"motel_room|HABITACION_1",
	"motel_room|HABITACION_12",
	"workshop|TALLER_DE_FABRICACION",
	"ranch|FRUTAS_Y_VERDURAS",
	"wood_overlay|PLAYA_DEL_CAMPO",
	"painted|CSCL_EUROPA",
	"painted|TRANS_IBERIANA",
	"painted_dark|FARO_DE_EL_RASO",
	"painted|COFRADIA_DE_PESCADORES",
	"painted|EL_RASO",
]


func suite_name() -> String:
	return "signs_art"


func test_slug_and_style_helpers() -> void:
	assert_eq(SignLibrary.slug("HABITACIÓN 12"), "HABITACION_12",
		"L'slug ha de treure accents i mantenir el número")
	assert_eq(SignLibrary.slug("URGENCIAS  >>"), "URGENCIAS",
		"Els símbols finals no han de deixar guions baixos")
	assert_eq(SignLibrary.style_for_raso("HOSPITAL GENERAL"), "hospital_ext",
		"El rètol de l'hospital exterior ha de tenir estil propi")
	assert_eq(SignLibrary.style_for_raso("EL RASO"), "welcome",
		"El rètol de benvinguda ha de ser el de poble")
	assert_eq(SignLibrary.style_for_motel("HABITACIÓN 4"), "motel_room",
		"Els rètols d'habitació han de ser del motel")
	assert_eq(SignLibrary.style_for_hospital("URGENCIAS"), "hospital_red",
		"Urgències de l'hospital ha de ser vermell")
	assert_eq(SignLibrary.style_for_painted("FARO DE EL RASO"), "painted_dark",
		"El far porta pintura fosca")


func test_manifest_has_every_sign_with_its_texture() -> void:
	assert_true(FileAccess.file_exists(ROOT + "manifest.json"),
		"Falta el manifest de rètols")
	assert_gt(SignLibrary.manifest_count(), 75, "El manifest ha de tenir tots els rètols")
	for key in REQUIRED_KEYS:
		assert_true(SignLibrary.manifest_count() > 0, "El manifest no s'ha carregat")
		var parts := String(key).split("|")
		var style := parts[0]
		var slug_text := parts[1]
		var entry = SignLibrary._entries.get(key)
		assert_true(entry is Dictionary, "Falta la textura del rètol %s" % key)
		if not (entry is Dictionary):
			continue
		var path := ROOT + String(entry.get("file", ""))
		assert_true(FileAccess.file_exists(path), "Falta el PNG de %s (%s)" % [key, path])
		var tex = load(path)
		assert_true(tex is Texture2D, "El PNG de %s no s'ha importat com a textura" % key)
		if tex is Texture2D:
			var t := tex as Texture2D
			var img_aspect := float(t.get_width()) / float(maxi(1, t.get_height()))
			var want := float(entry.get("aspect", img_aspect))
			assert_true(absf(img_aspect - want) < 0.08,
				"Proporció incoherent a %s: %.2f vs %.2f" % [key, img_aspect, want])
		assert_true(style.length() > 0 and slug_text.length() > 0, "Clau buida")


func test_make_face_builds_textured_quad() -> void:
	var parent := Node3D.new()
	var face := SignLibrary.make_face(parent, "HOSPITAL GENERAL", Vector2(6.5, 1.0),
		Vector3(0, 0, 0.08), "hospital_ext", {"name": "CaraProva"})
	assert_true(face != null, "S'ha de crear la cara del rètol")
	if face == null:
		parent.free()
		return
	assert_eq(face.name, "CaraProva", "El node ha de prendre el nom demanat")
	assert_true(face.mesh is QuadMesh, "La cara ha de ser un QuadMesh")
	assert_true(face.get_parent() == parent, "La cara s'ha d'afegir al pare")
	assert_eq(String(face.get_meta(&"sign_text")), "HOSPITAL GENERAL", "Metadada del text")
	assert_eq(String(face.get_meta(&"sign_style")), "hospital_ext", "Metadada de l'estil")
	assert_true(face.is_in_group("fib_sign_face"), "La cara ha d'anar al grup de rètols")
	var mat := face.material_override as StandardMaterial3D
	assert_true(mat != null, "El material ha de ser StandardMaterial3D")
	if mat != null:
		assert_true(mat.albedo_texture != null, "El material ha de portar la textura pintada")
		assert_eq(mat.transparency, BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR,
			"Transparència amb retall alfa per les vores escalades")
		assert_eq(mat.shading_mode, BaseMaterial3D.SHADING_MODE_PER_PIXEL,
			"El rètol ha de rebre la llum de l'escena i no brillar a la foscor")
		assert_true(mat.roughness >= 0.8, "La pintura del rètol ha de ser rugosa, no especular")
		assert_true(mat.alpha_scissor_threshold > 0.0, "Cal un llindar de retall alfa")
	var missing := SignLibrary.make_face(parent, "NO EXISTEIX", Vector2(1, 0.3),
		Vector3.ZERO, "inexistent")
	assert_true(missing == null, "Un text sense textura ha de retornar null per fer fallback")
	parent.free()


func test_signs_use_the_library_and_keep_label_fallback() -> void:
	for path in ["res://scripts/raso_world.gd", "res://scripts/hospital_shell.gd",
			"res://scripts/ajuntament_shell.gd", "res://scripts/church_shell.gd",
			"res://scripts/bunker_props.gd",
			"res://scripts/clavegueram_encounters.gd", "res://scripts/motel_props.gd",
			"res://scripts/factory_builder.gd", "res://scripts/hospital_core.gd",
			"res://scripts/crafting_bench.gd", "res://scripts/raso_beach_gate.gd",
			"res://scripts/raso_ranch.gd", "res://scripts/platja_builder.gd"]:
		var f := FileAccess.open(path, FileAccess.READ)
		assert_true(f != null, "No es pot llegir %s" % path)
		if f == null:
			continue
		var src := f.get_as_text()
		f.close()
		assert_contains(src, "SignLibrary.make_face", "%s ha de fer servir SignLibrary" % path)
		if path == "res://scripts/crafting_bench.gd":
			assert_contains(src, "sign.shaded = true",
				"%s ha d'il·luminar la Label3D de reserva del rètol" % path)
		else:
			assert_contains(src, "label.shaded = true",
				"%s ha d'il·luminar la Label3D de reserva del rètol" % path)

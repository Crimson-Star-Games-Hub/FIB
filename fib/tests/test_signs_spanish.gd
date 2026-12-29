@tool
extends McpTestSuite
## Els cartells físics de les zones d'El Raso (poble, hospital, església,
## ajuntament, clavegueram, búnker, motel, platja, cases i fàbriques) han de
## ser en castellà perquè som a Múrcia. La interfície, els prompts i els
## diàlegs no són cartells físics i segueixen en català.

const FORBIDDEN_SIGN_CALLS := [
	"sign_plate(\"ENLLAUNAT\"",
	"sign_plate(\"CAMBRA FREDA\"",
	"sign_plate(\"TALL DE FERRO\"",
	"sign_plate(\"TELERS\"",
	"sign_plate(\"TINTORERIA\"",
	"sign_plate(\"VESTIDOR\"",
	"\"SORTIDA\"",
	"_sign(\"ZONA DE SEGURETAT\"",
	"_sign(\"MAGATZEM\"",
	"_sign(\"GENERADORS\"",
	"\"INHIBIDOR DE DRONS\"",
	"_add_sign(\"RECEPCIÓ\"",
	"_add_sign(\"HABITACIÓ %d\"",
	"sign.text = \"TALLER DE FABRICACIÓ\"",
]


func suite_name() -> String:
	return "signs_spanish"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func test_factory_signs_are_spanish() -> void:
	var sources := {
		"shell": _read_text("res://scripts/factory_shell.gd"),
		"world": _read_text("res://scripts/factory_world.gd"),
		"conserves": _read_text("res://scripts/factory_theme_conserves.gd"),
		"hierros": _read_text("res://scripts/factory_theme_hierros.gd"),
		"textiles": _read_text("res://scripts/factory_theme_textiles.gd"),
	}
	for key in sources:
		var text := String(sources[key])
		for forbidden in FORBIDDEN_SIGN_CALLS:
			assert_false(text.contains(String(forbidden)),
				"Els cartells de la fàbrica (%s) no poden ser en català: %s" % [key, forbidden])
	assert_contains(sources["shell"], "\"MUELLE DE CARGA\"", "Falta el rètol MUELLE DE CARGA")
	assert_contains(sources["shell"], "\"OFICINA\"", "Falta el rètol OFICINA")
	assert_contains(sources["shell"], "\"VESTUARIO\"", "Falta el rètol VESTUARIO")
	assert_contains(sources["world"], "\"SALIDA\"", "Falta el rètol SALIDA")
	assert_contains(sources["conserves"], "\"ENLATADO\"", "Falta el rètol ENLATADO")
	assert_contains(sources["conserves"], "\"CÁMARA FRÍA\"", "Falta el rètol CÁMARA FRÍA")
	assert_contains(sources["hierros"], "\"FORJA\"", "Falta el rètol FORJA")
	assert_contains(sources["hierros"], "\"TALLER DE HIERRO\"", "Falta el rètol TALLER DE HIERRO")
	assert_contains(sources["textiles"], "\"TELARES\"", "Falta el rètol TELARES")
	assert_contains(sources["textiles"], "\"TINTORERÍA\"", "Falta el rètol TINTORERÍA")


func test_other_raso_signs_are_spanish() -> void:
	var bunker_props := _read_text("res://scripts/bunker_props.gd")
	assert_contains(bunker_props, "ZONA DE SEGURIDAD", "Falta el rètol ZONA DE SEGURIDAD")
	assert_contains(bunker_props, "\"ALMACÉN\"", "Falta el rètol ALMACÉN")
	assert_contains(bunker_props, "\"GENERADORES\"", "Falta el rètol GENERADORES")
	assert_contains(bunker_props, "\"SALA DE CONTROL\"", "Falta el rètol SALA DE CONTROL")
	assert_false(_read_text("res://scripts/bunker_world.gd").contains("INHIBIDOR DE DRONES"),
		"El rètol INHIBIDOR DE DRONES s'ha retirat: no ha de quedar cap cartell amb el nom dels drons")
	var motel := _read_text("res://scripts/motel_props.gd")
	assert_contains(motel, "\"RECEPCIÓN\"", "Falta el rètol RECEPCIÓN")
	assert_contains(motel, "\"HABITACIÓN %d\"", "Falta el rètol HABITACIÓN n")
	assert_contains(motel, "\"NO MOLESTAR\"", "Falta el rètol NO MOLESTAR")
	var crafting := _read_text("res://scripts/crafting_bench.gd")
	assert_contains(crafting, "TALLER DE FABRICACIÓN", "Falta el rètol TALLER DE FABRICACIÓN")
	var raso := _read_text("res://scripts/raso_world.gd")
	for expected in ["PLAZA MAYOR", "APARCAMIENTO", "MOTEL", "EL RASO"]:
		assert_contains(raso, "\"%s\"" % expected, "Falta el rètol %s a El Raso" % expected)
	assert_contains(_read_text("res://scripts/hospital_facade.gd"), "\"URGENCIAS\"", "Falta el rètol URGENCIAS a El Raso")
	# Les lletres de la façana de l'hospital són geometria del model.
	assert_contains(_read_text("res://assets/models/raso_brutalist_source/pilot_hospital.py"),
		"\"HOSPITAL GENERAL\"", "Falta el rètol HOSPITAL GENERAL a El Raso")
	var church := _read_text("res://scripts/church_shell.gd")
	for expected in ["CAPILLA DEL SANTÍSIMO", "SACRISTÍA", "CATACUMBAS"]:
		assert_contains(church, expected, "Falta el rètol %s a l'església" % expected)
	assert_false(church.contains("IGLESIA DE EL RASO"),
		"El rètol IGLESIA DE EL RASO s'ha retirat: el temple és evident")
	for path in ["res://scripts/factory_shell.gd", "res://scripts/factory_world.gd",
			"res://scripts/factory_theme_conserves.gd", "res://scripts/factory_theme_hierros.gd",
			"res://scripts/factory_theme_textiles.gd", "res://scripts/bunker_props.gd",
			"res://scripts/bunker_world.gd", "res://scripts/motel_props.gd",
			"res://scripts/crafting_bench.gd", "res://scripts/raso_world.gd",
			"res://scripts/church_shell.gd", "res://scripts/ajuntament_world.gd",
			"res://scripts/game_world.gd", "res://scripts/hospital_props.gd",
			"res://scripts/platja_shell.gd", "res://scripts/raso_beach_gate.gd"]:
		var text := _read_text(path)
		for forbidden in FORBIDDEN_SIGN_CALLS:
			assert_false(text.contains(String(forbidden)),
				"Cartell en català a %s: %s" % [path, forbidden])

func test_self_evident_disaster_signs_are_forbidden() -> void:
	var agents := _read_text("res://../AGENTS.md")
	if agents.is_empty():
		agents = _read_text("..\\AGENTS.md")
	assert_contains(agents, "No s'hi posen cartells que descriguin l'estat evident",
		"AGENTS.md ha de tenir la norma contra cartells que expliquin l'estat evident")
	var mechanics := _read_text("res://documentation/FIB/Mecàniques del joc.md")
	assert_contains(mechanics, "## Cartells que no calen",
		"Mecàniques del joc ha de recollir la norma de cartells que no calen")
	assert_contains(mechanics, "No s'hi posen cartells que descriguin l'estat evident",
		"La norma ha de prohibir cartells que descriguin l'estat evident")
	for path in ["res://scripts/hospital_core.gd", "res://scripts/hospital_ground_floor.gd"]:
		var text := _read_text(path)
		for forbidden in ["PELIGRO DESPRENDIMIENTO", "ASCENSORES FUERA DE SERVICIO",
				"SIN ACCESO", "CERRADA", "CERRADO"]:
			assert_false(text.contains(forbidden),
				"%s no pot contenir el cartell redundant '%s'" % [path, forbidden])
	var core := _read_text("res://scripts/hospital_core.gd")
	assert_contains(core, "DirectorioPlantas",
		"El directori de plantes s'ha de mantenir: \u00e9s senyalitzaci? de l'edifici")
	assert_contains(core, "solid_box(slab_size, slab_pos",
		"El despreniment s'ha d'entendre per la llossa caiguda, no per un cartell")

@tool
extends McpTestSuite
## Proves que cap escena del joc depèn ja dels packs PSX/retro: totes les zones
## fan servir els kits hero fets a Blender (mansió, hospital, El Raso,
## clavegueram, búnker i Ajuntament).

const ZONES := [&"mansion", &"hospital", &"raso", &"clavegueram", &"bunker", &"ajuntament"]
const SCENES := [
	"res://scenes/main.tscn",
	"res://scenes/game.tscn",
	"res://scenes/raso.tscn",
	"res://scenes/clavegueram.tscn",
	"res://scenes/bunker.tscn",
	"res://scenes/ajuntament.tscn",
	"res://scenes/catacumbes.tscn",
	"res://scenes/fabrica_conserves.tscn",
	"res://scenes/fabrica_hierros.tscn",
	"res://scenes/fabrica_textiles.tscn",
]


func suite_name() -> String:
	return "packs"


func test_every_zone_table_is_empty() -> void:
	for zone in ZONES:
		assert_eq(PackPropTables.for_zone(zone).size(), 0,
			"La zona '%s' no ha de dependre de packs PSX/retro" % String(zone))


func test_no_scene_uses_pack_prop_dresser() -> void:
	for path in SCENES:
		var text := FileAccess.get_file_as_string(path)
		assert_false(text.contains("pack_prop_dresser.gd"),
			"%s no ha de portar PackPropDresser" % path)


func test_pack_dresser_inherits_prop_dresser() -> void:
	var dresser := PackPropDresser.new()
	assert_true(dresser is PropDresser, "PackPropDresser ha de reutilitzar PropDresser")
	dresser.free()

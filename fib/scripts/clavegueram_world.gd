extends Node3D
## Clavegueram de El Raso amb estètica **Brutalista/Racionalista**: enginyeria
## civil de formigó vist (bigues, pilastres, sòcols pintats, juntes, canonades
## vistes) i equipament hero fet a Blender (`BrutalistAssets`).
##
## Conserva la topologia de joc: galeria principal nord-sud (X −5..+5,
## Z −30..+32), galeria de bombes a l'est (X +5..+26, Z −4..+4) amb el túnel
## de ventilació cap al búnker, i galeria oest ensorrada (X −26..−5,
## Z −22..−14). L'escala de gat i la tapa del sostre tornen a El Raso.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const DOOR_SCRIPT := preload("res://scripts/door.gd")
const LADDER_HATCH_DOOR_SCRIPT := preload("res://scripts/ladder_hatch_door.gd")
const ClavegueramShellScript := preload("res://scripts/clavegueram_shell.gd")
const ClavegueramPropsScript := preload("res://scripts/clavegueram_props.gd")
const ClavegueramChambersScript := preload("res://scripts/clavegueram_chambers.gd")
const ClavegueramEncountersScript := preload("res://scripts/clavegueram_encounters.gd")

## Boca de sortida: mateixa posició que l'escala i la tapa de `clavegueram_props`.
const LADDER_EXIT_POS := Vector3(3.40, 2.30, 27.5)

var _shell: ClavegueramShell
var _props: ClavegueramProps
var _chambers: ClavegueramChambers
var _encounters: ClavegueramEncounters
var _flicker_lights: Array = []
var _flicker_base: Array = []


func _ready() -> void:
	_shell = ClavegueramShellScript.new(self, _flicker_lights, _flicker_base)
	_props = ClavegueramPropsScript.new(self, _shell, _flicker_lights, _flicker_base)
	_chambers = ClavegueramChambersScript.new(self, _shell)
	_encounters = ClavegueramEncountersScript.new(self, _shell, _props)
	_shell.build_main_gallery()
	_shell.build_branches()
	_chambers.build()
	var east := get_node_or_null("Galeries/GaleriaBombes") as Node3D
	if east != null:
		_shell.build_pump_platform(east)
	_props.build_main_dressing()
	if east != null:
		_props.build_pump_room(east)
		_props.build_vent_tunnel(east)
	var west := get_node_or_null("Galeries/GaleriaOest") as Node3D
	if west != null:
		_props.build_west_dead_end(west)
	_props.build_lights()
	_encounters.build()
	_build_ladder_exit()
	if east != null:
		_build_vent_door(east)
	preload("res://scripts/static_batcher.gd").bake_deferred(self)


func _process(_delta: float) -> void:
	# Els fluorescents del clavegueram no són gaire fiables.
	var t := float(Time.get_ticks_msec()) / 1000.0
	for i in range(_flicker_lights.size()):
		var light := _flicker_lights[i] as OmniLight3D
		if light == null:
			continue
		var base: float = _flicker_base[i]
		var n := sin(t * (4.0 + float(i % 3)) + float(i) * 2.1)
		var factor := clampf(0.7 + n * 0.3, 0.18, 1.0)
		light.light_energy = base * factor


## Sortida a El Raso per l'escala de gat i la tapa del sostre de la boca
## d'entrada. Substitueix l'antiga porta blindada del fons de la galeria.
func _build_ladder_exit() -> void:
	var exit_ladder = LADDER_HATCH_DOOR_SCRIPT.new()
	exit_ladder.name = "EscalaSortidaElRaso"
	exit_ladder.position = LADDER_EXIT_POS
	exit_ladder.scene_path = SceneTransitionsScript.scene_path("raso")
	exit_ladder.transition_title = "EL RASO"
	exit_ladder.arrival_id = &"raso_from_clavegueram"
	exit_ladder.prompt_text = "Pujar a El Raso [E]"
	add_child(exit_ladder)


## Porta metàl·lica del túnel de ventilació que connecta amb el búnker.
func _build_vent_door(east: Node3D) -> void:
	var vent_door = DOOR_SCRIPT.new()
	vent_door.name = "PortaBunker"
	vent_door.width = 1.8
	vent_door.height = 2.4
	vent_door.position = Vector3(0.0, 1.2, 20.7)
	vent_door.panel_material = _shell.metal_mat
	vent_door.metal_door = true
	vent_door.handle_material = _shell.rust_mat
	vent_door.scene_path = SceneTransitionsScript.scene_path("bunker")
	vent_door.transition_title = "BÚNKER SECRET"
	vent_door.arrival_id = &"bunker_from_clavegueram"
	vent_door.prompt_text = "Entrar al túnel de ventilació [E]"
	east.add_child(vent_door)

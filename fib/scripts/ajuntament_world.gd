extends Node3D
## Interior de l'**Ajuntament de El Raso**, l'edifici cvic de quatre plantes
## que hi ha a la dreta de l'església, ara amb estètica **Brutalista/Racionalista**
## (formigó vist, graella funcional, finestres fondes amb persianes, terratzo,
## serveis exposats i senyalització d'acer).
##
## L'arquitectura viu a `scripts/ajuntament_shell.gd` (`AjuntamentShell`) i el
## mobiliari a `scripts/ajuntament_props.gd` (`AjuntamentProps`), que carrega el
## kit d'assets fet a Blender (`assets/models/ajuntament_brutalist/`). Aquest
## script només els orquestra, construeix la porta de sortida, els rètols i
## l'animació de llums inestables.
##
## Convenció de coordenades: X cap a l'est, Z cap al sud, Y amunt.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const SHELL_SCRIPT := preload("res://scripts/ajuntament_shell.gd")
const PROPS_SCRIPT := preload("res://scripts/ajuntament_props.gd")
const DOOR_SCRIPT := preload("res://scripts/door.gd")

const EXIT_DOOR_X := 0.0
const EXIT_DOOR_Z := 8.9
const EXIT_DOOR_HEIGHT := 2.6

var _shell: AjuntamentShell
var _props: AjuntamentProps
var _flicker_lights: Array = []
var _flicker_base: Array = []


func _ready() -> void:
	_shell = SHELL_SCRIPT.new(self, _flicker_lights, _flicker_base)
	_props = PROPS_SCRIPT.new(self, _shell)
	_shell.build_floor()
	_shell.build_tiles()
	_shell.build_outer_walls()
	_shell.build_upper_slabs()
	_shell.build_stairs()
	_shell.build_railings()
	_shell.build_windows()
	_shell.build_interior_walls()
	_shell.build_wall_details()
	_shell.build_skylight()
	_shell.build_lights()
	_props.build_floor_contents()
	_build_exit_door()
	_build_signs()
	preload("res://scripts/static_batcher.gd").bake_deferred(self)


func _process(_delta: float) -> void:
	# Un parell de fluorescents de l'ajuntament fan contacte intermitent.
	var t := float(Time.get_ticks_msec()) / 1000.0
	for i in range(_flicker_lights.size()):
		var light := _flicker_lights[i] as OmniLight3D
		if light == null:
			continue
		var base: float = _flicker_base[i]
		var n := sin(t * (3.0 + float(i % 2)) + float(i) * 1.7)
		var factor := clampf(0.78 + n * 0.22, 0.35, 1.0)
		light.light_energy = base * factor


# ============================================================================
#  Porta de sortida cap a El Raso
# ============================================================================

func _build_exit_door() -> void:
	# Senyalització d'emergència sobre la porta de la façana sud.
	_shell.mesh_box(Vector3(1.5, 0.16, 0.16), Vector3(EXIT_DOOR_X, EXIT_DOOR_HEIGHT + 0.22, EXIT_DOOR_Z - 0.06),
		_shell._red_mat)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(EXIT_DOOR_X, EXIT_DOOR_HEIGHT + 0.35, 8.2)
	lamp.light_color = Color(1.0, 0.30, 0.18)
	lamp.light_energy = 1.8
	lamp.omni_range = 7.0
	add_child(lamp)
	_flicker_lights.append(lamp)
	_flicker_base.append(1.8)
	var exit_door = DOOR_SCRIPT.new()
	exit_door.name = "PortaSortidaElRaso"
	exit_door.width = 3.0
	exit_door.height = EXIT_DOOR_HEIGHT
	# L'obertura de la façana fa 3,0 × 2,6 m; la porta doble s'hi encaixa
	# sencera i centrada dins el gruix del mur (z 9,0..9,4).
	exit_door.position = Vector3(0.0, EXIT_DOOR_HEIGHT * 0.5, 9.2)
	exit_door.scene_path = SceneTransitionsScript.scene_path("raso")
	exit_door.transition_title = "EL RASO"
	exit_door.arrival_id = &"raso_from_ajuntament"
	exit_door.prompt_text = "Sortir a El Raso [E]"
	add_child(exit_door)


# ============================================================================
#  Rètols institucionals d'acer
# ============================================================================

func _build_signs() -> void:
	_shell.add_wall_label("SALON DE PLENOS", Vector3(0.0, 3.15, -3.86), 0.0, 26)
	_shell.add_wall_label("OFICINA DE REGISTRO", Vector3(2.86, 3.15, 0.0), -PI * 0.5, 24)
	_shell.add_wall_label("PLANTA BAJA", Vector3(-7.9, 2.4, 3.86), PI, 20)
	_shell.add_wall_label("PLANTA PRIMERA", Vector3(-7.9, AjuntamentShell.FLOOR_H + 2.4, 3.86), PI, 20)
	_shell.add_wall_label("PLANTA SEGUNDA", Vector3(-7.9, AjuntamentShell.FLOOR_H * 2.0 + 2.4, 3.86), PI, 20)
	_shell.add_wall_label("DESPACHO DEL ALCALDE", Vector3(6.0, AjuntamentShell.FLOOR_H * 3.0 + 3.15, -3.86), 0.0, 28)
	_shell.add_wall_label("PLANTA TERCERA", Vector3(-7.9, AjuntamentShell.FLOOR_H * 3.0 + 2.4, 3.86), PI, 20)
	_shell.add_arrow_sign(Vector3(0.0, 3.18, 8.96), PI, "SALIDA")

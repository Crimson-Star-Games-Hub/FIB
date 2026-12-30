extends Node3D
## Món base del joc principal: l'**Hospital Central** en ruïnes, ara amb
## estètica **Brutalista/Racionalista** (formigó vist, geometria funcional,
## finestres de cinta, serveis exposats i pintura hospitalària escrostonada).
## Les zones populars del joc comparteixen aquest llenguatge auster; l'Art
## Deco queda reservat a les zones on vivien les elits.
##
## Convenció de coordenades: X cap a l'est, Z cap al sud, Y amunt. El terra
## superior queda a Y=0 i l'edifici fa 64 × 56 unitats (X -32..+32,
## Z -28..+28). L'edifici és tancat: parets exteriors contínues, parets
## interiors fins al sostre i llosa contínua amb nervis i serveis. Només és
## accessible la planta baixa; el nucli vertical (`hospital_core.gd`) té una
## escala tallada per un desprendiment i dos ascensors espatllats que suggereixen
## les plantes superiors de l'exterior sense construir-les. La ruïna es
## mostra amb formigó despellofat, pintura caiguda, esquerdes, runa i llums
## d'emergència vermelles que parpellegen, sense forats ni objectes flotants.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const FLOOR_SIZE := Vector2(64.0, 56.0)
const WALL_HEIGHT := 7.0
const DOOR_HEIGHT := 2.8
const HALF_X := 32.0
const HALF_Z := 28.0

## Porta de sortida cap a El Raso (escena exterior del poble).
const EXIT_GAP := Vector2(-7.2, -4.8)
const EXIT_DOOR_X := -6.0
const ITEM_PICKUP_SCRIPT := preload("res://scripts/item_pickup.gd")
const DOOR_SCRIPT := preload("res://scripts/door.gd")
const HospitalShellScript := preload("res://scripts/hospital_shell.gd")
const HospitalPropsScript := preload("res://scripts/hospital_props.gd")
const HospitalCoreScript := preload("res://scripts/hospital_core.gd")
const HospitalGroundFloorScript := preload("res://scripts/hospital_ground_floor.gd")
const HospitalDoorsScript := preload("res://scripts/hospital_doors.gd")

var _shell: HospitalShell
var _props: HospitalProps
var _flicker_lights: Array = []
var _flicker_base: Array = []


func _ready() -> void:
	_shell = HospitalShellScript.new(self, _flicker_lights, _flicker_base)
	_props = HospitalPropsScript.new(self, _shell)
	_build_floor()
	_build_tiles()
	_build_outer_walls()
	_build_ceiling()
	_build_interior_walls()
	_build_door_frames()
	_build_windows()
	_build_wall_details()
	_build_recovery_ward()
	_build_reception()
	_build_operating_room()
	_build_corridor_details()
	_build_storage_rooms()
	_build_ground_floor_services()
	_build_vertical_core()
	_build_interior_doors()
	_build_rubble()
	_build_signage()
	_build_lights()
	_build_exit_door()
	# Barra de ferro recolzada a la paret, abans de sortir cap a El Raso.
	_place_item_pickup(&"barra_ferro", 1, Vector3(-7.55, 0.0, 26.2))
	preload("res://scripts/static_batcher.gd").bake_deferred(self)


func _process(_delta: float) -> void:
	# Llums d'emergència i fluorescents inestables: l'hospital no té corrent estable.
	var t := float(Time.get_ticks_msec()) / 1000.0
	for i in range(_flicker_lights.size()):
		var light := _flicker_lights[i] as OmniLight3D
		if light == null:
			continue
		var base: float = _flicker_base[i]
		var n := sin(t * (6.0 + float(i % 4)) + float(i) * 1.7)
		n += sin(t * 17.0 + float(i) * 0.9) * 0.5
		var factor := clampf(0.5 + n * 0.35, 0.12, 1.0)
		light.light_energy = base * factor


# ============================================================================
#  Arquitectura (delegada a HospitalShell)
# ============================================================================

## Sòl de formigó i graella de rajoles de PVC hospitalari.
func _build_floor() -> void:
	_shell.build_floor()


func _build_tiles() -> void:
	_shell.build_tiles()


## Murs exteriors de formigó vist amb l'obertura de la porta de sortida.
func _build_outer_walls() -> void:
	_shell.build_outer_walls()


## Llosa de formigó amb nervis, conductes i canonades exposats.
func _build_ceiling() -> void:
	_shell.build_ceiling(HospitalCoreScript.STAIR_OPENING)


func _build_interior_walls() -> void:
	_shell.build_interior_walls()


func _build_door_frames() -> void:
	_shell.build_door_frames()


func _build_windows() -> void:
	_shell.build_windows()


func _build_wall_details() -> void:
	_shell.build_wall_details()


func _build_lights() -> void:
	_shell.build_lights()


# ============================================================================
#  Equipament (delegat a HospitalProps) i elements propis del món
# ============================================================================

func _build_recovery_ward() -> void:
	_props.build_recovery_ward()


func _build_reception() -> void:
	_props.build_reception()


func _build_operating_room() -> void:
	_props.build_operating_room()


func _build_corridor_details() -> void:
	_props.build_corridor_details()


## Magatzems (delegats a HospitalProps).
func _build_storage_rooms() -> void:
	_props.build_storage_rooms()


## Programa de planta baixa (consulta externa, triatge i farmaciola) i nucli
## vertical amb l'escala tallada i els ascensors espatllats.
func _build_ground_floor_services() -> void:
	HospitalGroundFloorScript.build(self, _shell)


func _build_vertical_core() -> void:
	HospitalCoreScript.build(self, _shell, _flicker_lights, _flicker_base)


## Portes interiors que s'obren i es tanquen amb [E] (delegades a HospitalDoors).
func _build_interior_doors() -> void:
	HospitalDoorsScript.build(self, _shell)


func _build_rubble() -> void:
	_props.build_rubble()


func _build_signage() -> void:
	# Rètols encastats a les parets, en placa d'acer fosca i pintura clara.
	_shell.add_wall_label("HOSPITAL CENTRAL", Vector3(16.0, 4.2, 27.71), PI, 60)
	_shell.add_wall_label("URGENCIAS", Vector3(16.0, 3.0, 27.71), PI, 36, Color(0.92, 0.22, 0.14))
	_shell.add_wall_label("SALA DE RECUPERACIÓN", Vector3(-14.0, 3.5, -5.71), 0.0, 50)
	_shell.add_wall_label("QUIRÓFANO", Vector3(24.0, 3.6, -5.71), 0.0, 54)
	_shell.add_wall_label("RECEPCIÓN", Vector3(10.1, 3.6, 14.21), 0.0, 42)
	_shell.add_wall_label("LÁVESE LAS MANOS", Vector3(-7.71, 2.3, -9.0), PI * 0.5, 30)
	_shell.add_wall_label("PROHIBIDO FUMAR", Vector3(7.71, 2.2, -16.0), -PI * 0.5, 28)
	_shell.add_wall_label("ZONA RESTRINGIDA", Vector3(31.71, 3.4, -12.0), -PI * 0.5, 30, Color(0.92, 0.22, 0.14))
	_shell.add_wall_label("PLANTA 0", Vector3(-7.71, 2.6, 26.0), PI * 0.5, 34)
	_shell.add_arrow_sign(Vector3(EXIT_DOOR_X, 3.55, 27.71), PI, "SALIDA")
	# Creu sanitària vermella sobre placa de formigó a la façana interior sud.
	var cross := Node3D.new()
	cross.position = Vector3(30.0, 4.2, 27.70)
	add_child(cross)
	_shell.mesh_box(Vector3(2.2, 2.2, 0.07), Vector3(0, 0, 0.03), _shell._concrete_light_mat, Vector3.ZERO, cross)
	_shell.mesh_box(Vector3(0.7, 1.8, 0.09), Vector3.ZERO, _shell._red_paint_mat, Vector3.ZERO, cross)
	_shell.mesh_box(Vector3(1.8, 0.7, 0.08), Vector3.ZERO, _shell._red_paint_mat, Vector3.ZERO, cross)



## Porta del passadís central que dona al carrer (El Raso). En obrir-se, la
## pantalla de càrrega porta el jugador a l'escena exterior del poble.
func _build_exit_door() -> void:
	_shell.mesh_box(Vector3(1.5, 0.16, 0.18), Vector3(EXIT_DOOR_X, DOOR_HEIGHT + 0.28, 27.68), _shell._emergency_mat)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(EXIT_DOOR_X, DOOR_HEIGHT + 0.35, 27.0)
	lamp.light_color = Color(1.0, 0.30, 0.18)
	lamp.light_energy = 2.2
	lamp.omni_range = 8.0
	add_child(lamp)
	_flicker_lights.append(lamp)
	_flicker_base.append(2.2)
	var door = DOOR_SCRIPT.new()
	door.name = "PortaSortidaElRaso"
	door.width = 2.2
	door.height = DOOR_HEIGHT
	door.position = Vector3(EXIT_DOOR_X, DOOR_HEIGHT * 0.5, 28.0)
	door.scene_path = SceneTransitionsScript.scene_path("raso")
	door.transition_title = "EL RASO"
	door.prompt_text = "Sortir a El Raso [E]"
	add_child(door)

## Col·loca un objecte recollible del món a la posició indicada.
func _place_item_pickup(id: StringName, count: int, pos: Vector3) -> void:
	var pickup := ITEM_PICKUP_SCRIPT.new()
	pickup.item_id = id
	pickup.count = count
	pickup.position = pos
	add_child(pickup)

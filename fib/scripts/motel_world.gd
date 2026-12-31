extends Node3D
## **Interior del Motel de El Raso**: dues plantes. La planta baixa té la
## recepció, el passadís central i sis habitacions (1..6); la planta alta té un
## replà sobre la recepció (amb l'escala interior i la porta única del balcó),
## el passadís alt i sis habitacions més (7..12). S'hi entra per la porta de la
## façana oest del motel exterior (`scenes/raso.tscn`) o, per l'accés ràpid de
## l'escala exterior, per la porta del balcó de la planta alta.
##
## Aquest script només orquestra l'escena. L'estructura és a
## `scripts/motel_shell.gd` (models de planta, col·lisions i paviments) i a
## `scripts/motel_upper_floor.gd` (escala, baranes i finestres de ponent); els
## acabats a `scripts/motel_finishes.gd`; el mobiliari, les portes, els rètols i
## els llums a `scripts/motel_props.gd` i `scripts/motel_room_props.gd`; les
## primitives a `scripts/motel_builder.gd` i les mides a
## `scripts/motel_layout.gd`, compartides amb el mapa.
##
## Estil: motel de carretera dels anys seixanta envellit un segle i mig — teca,
## papers pintats, moqueta d'hotel, terratzo i opalina.
##
## L'**habitació 3** (ala sud, al fons) és la de la missió: en Jonatan hi reté la
## María. Totes les habitacions són tancades (`MotelLocks`): la 3 només s'obre amb
## la clau que dona l'Elías amb l'encàrrec.
##
## Convenció: X cap a l'est, Z cap al sud, Y amunt. L'entrada és a l'oest
## (X = −18, Z = 0) i el passadís va cap a l'est.

const MotelBuilderScript := preload("res://scripts/motel_builder.gd")
const MotelShellScript := preload("res://scripts/motel_shell.gd")
const MotelPropsScript := preload("res://scripts/motel_props.gd")
const MotelRoomPropsScript := preload("res://scripts/motel_room_props.gd")
const MotelUpperFloorScript := preload("res://scripts/motel_upper_floor.gd")

const FLOOR_H := MotelLayout.FLOOR_H
const ROOMS: Array = MotelLayout.ROOMS
const UPPER_ROOMS: Array = MotelLayout.UPPER_ROOMS
const UPPER_FLOOR_Y := MotelLayout.UPPER_FLOOR_Y
const UPPER_FLOOR_H := MotelLayout.UPPER_FLOOR_H
## Gruix del forjat entre plantes.
const SLAB_T := MotelLayout.UPPER_FLOOR_Y - MotelLayout.FLOOR_H
## Porta del carrer: centre Z, amplada i alçada.
const ENTRANCE := Vector3(0.0, 1.8, 2.6)
const PORTAL_H := 3.2

var _builder: MotelBuilder
var _shell: MotelShell
var _props: MotelProps
var _room_props: MotelRoomProps
var _upper


func _ready() -> void:
	_builder = MotelBuilderScript.new(self, ROOMS + UPPER_ROOMS)
	_shell = MotelShellScript.new(_builder)
	_props = MotelPropsScript.new(_builder)
	_room_props = MotelRoomPropsScript.new(_builder)
	_upper = MotelUpperFloorScript.new(_builder)
	_build_shell()
	_upper.build(self, _shell)
	var furniture := Node3D.new()
	furniture.name = "Mobiliari"
	add_child(furniture)
	_props.build_reception(furniture)
	_props.build_corridor(furniture)
	_props.build_upper_landing(furniture)
	_props.build_corridor(furniture, UPPER_FLOOR_Y)
	for room in ROOMS:
		_room_props.build_room(room, furniture)
	for room in UPPER_ROOMS:
		_room_props.build_room(room, furniture, UPPER_FLOOR_Y, true)
	for room in ROOMS + UPPER_ROOMS:
		var num := int(room["num"])
		MotelLocks.stock_room(num, furniture.get_node("Habitacio%d" % num))
	_room_props.build_jonatan_room_extra(furniture)
	_props.build_doors(furniture)
	_props.build_signs(furniture)
	_props.build_lights(furniture)
	_props.build_lights(furniture, UPPER_FLOOR_Y, UPPER_ROOMS)
	preload("res://scripts/static_batcher.gd").bake_deferred(self)


func _process(_delta: float) -> void:
	if _builder != null:
		_builder.process_flicker()


# ============================================================================
#  Estructura de la planta baixa
# ============================================================================

func _build_shell() -> void:
	var root := Node3D.new()
	root.name = "Estructura"
	add_child(root)
	_shell.build_model("motel_inside_a", 0.0, root)
	_shell.build_floors(ROOMS, 0.0, false, root)
	_shell.build_storey(0.0, FLOOR_H, ENTRANCE, PORTAL_H, root)
	_builder.solid(Vector3(33.4, 0.4, 28.4), Vector3(-1.5, -0.2, 0.0), root)
	# Forjat entre plantes amb el buit de l'escala al racó nord-oest.
	var slab_y := FLOOR_H + SLAB_T * 0.5
	var hole_z1 := MotelLayout.STAIR_HOLE_Z1
	var hole_x1 := MotelLayout.STAIR_HOLE_X1
	_builder.solid(Vector3(33.4, SLAB_T, 14.2 - hole_z1),
		Vector3(-1.5, slab_y, (hole_z1 + 14.2) * 0.5), root)
	_builder.solid(Vector3(15.2 - hole_x1, SLAB_T, hole_z1 + 14.2),
		Vector3((hole_x1 + 15.2) * 0.5, slab_y, (-14.2 + hole_z1) * 0.5), root)

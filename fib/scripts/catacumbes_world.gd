extends Node3D
## **Catacumbes de l'església de El Raso**, excavades darrere de l'altar major.
##
## S'hi baixa per la porta que hi ha al darrere de l'altar (paret nord de
## `scenes/esglesia.tscn`). És un laberint petit d'una sola planta:
##   - Escala d'entrada (Z 20..28), amb la porta de tornada a l'església.
##   - Galeria central (X −3..3, Z −8..20), amb nínxols als dos murs.
##   - Cripta dels capellans (X −13..−3, Z 2..12), amb sarcòfags.
##   - Osari (X 3..13, Z 2..12), amb piles d'ossos.
##   - Cambra dels màrtirs (X −8..8, Z −20..−8), amb un altar-reliquiari.
##
## Estil: **Brutalista/Racionalista** — formigó vist amb juntes d'encofrat,
## forats de tirant, sostres de cassetons, conductes exposats, nínxols
## modulars, ossos, bronze i espelmes. L'arquitectura viu a `catacumbes_shell.gd`
## i el mobiliari a `catacumbes_props.gd`; aquest fitxer només orquestra, obre
## la porta de tornada i fa parpellejar les llums.

const DOOR_SCRIPT := preload("res://scripts/door.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const CatacumbesShellScript := preload("res://scripts/catacumbes_shell.gd")
const CatacumbesPropsScript := preload("res://scripts/catacumbes_props.gd")
const CatacumbesWearScript := preload("res://scripts/catacumbes_wear.gd")
const LIGHT_PROJECTOR := preload("res://scripts/light_projector_library.gd")

const ENTRY_Z1 := 28.0

var _shell: CatacumbesShell
var _props: CatacumbesProps


func _ready() -> void:
	_shell = CatacumbesShellScript.new(self)
	_shell.build_all()
	_props = CatacumbesPropsScript.new(self, _shell)
	_props.build_all()
	var wear = CatacumbesWearScript.new(self, _shell)
	wear.build(self)
	_build_door()
	preload("res://scripts/static_batcher.gd").bake_deferred(self)


func _process(_delta: float) -> void:
	if _shell != null:
		_shell.process_flicker()


# ============================================================================
#  Porta de tornada a l'església
# ============================================================================

func _build_door() -> void:
	var root := Node3D.new()
	root.name = "PortaEsglesia"
	add_child(root)
	var door = DOOR_SCRIPT.new()
	door.name = "PortaSortidaEsglesia"
	door.width = 2.2
	door.height = CatacumbesShell.ENTRY_DOOR_H
	door.position = Vector3(0.0,
		CatacumbesShell.ENTRY_TOP_H + CatacumbesShell.ENTRY_DOOR_H * 0.5,
		ENTRY_Z1 - 0.2)
	door.panel_material = _shell.mat("oak")
	door.handle_material = _shell.mat("iron")
	door.scene_path = SceneTransitionsScript.scene_path("esglesia")
	door.transition_title = "ESGLÉSIA"
	door.arrival_id = &"esglesia_from_catacumbes"
	door.prompt_text = "Pujar a l'església [E]"
	root.add_child(door)
	# Feix de llum freda que baixa de l'església.
	var shaft := SpotLight3D.new()
	shaft.position = Vector3(0.0, 3.1, 27.2)
	shaft.rotation.x = -PI * 0.5
	shaft.light_color = Color(0.64, 0.72, 0.88)
	shaft.light_energy = 1.8
	shaft.spot_range = 9.0
	shaft.spot_angle = 30.0
	shaft.light_volumetric_fog_energy = 1.2
	LIGHT_PROJECTOR.apply(shaft, &"slit")
	root.add_child(shaft)

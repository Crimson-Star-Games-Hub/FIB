extends Node3D
## **Interior reutilitzable de les cases dels veïns de El Raso.**
##
## L'escena és la mateixa per a les sis cases propietat d'un veí
## (`house_registry.gd`): canvia el to de la pintura, el paviment i els
## mobles, però no la planta. Ara té estètica **Brutalista/Racionalista**
## (formigó vist, sòcol pintat d'un sol to, terrazzo de formigó, bigues i
## serveis exposats al sostre i finestres de marc profund d'acer).
##
## Aquest script només orquestra: la closca i les llums viuen a
## `scripts/casa_raso_shell.gd` (amb els materials de `casa_raso_builder.gd`),
## el mobiliari a `scripts/casa_raso_props.gd` i el director de l'escena
## (NPCs, intrusió i diàleg) a `scripts/casa_raso_scene.gd`.
##
## Convenció: X cap a l'est, Z cap al sud, Y amunt. L'entrada és al sud
## (Z = +6.2) i el jugador apareix mirant cap al fons de la casa.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const CasaRasoBuilderScript := preload("res://scripts/casa_raso_builder.gd")
const CasaRasoShellScript := preload("res://scripts/casa_raso_shell.gd")
const DOOR_SCRIPT := preload("res://scripts/door.gd")
static var RASO_SCENE: String = SceneTransitionsScript.scene_path("raso")

var _house_id: StringName = &""
var _builder: CasaRasoBuilder
var _shell: CasaRasoShell
var _flicker_lights: Array = []
var _flicker_base: Array = []


func _ready() -> void:
	_house_id = _active_house_id()
	var palette := HouseRegistry.palette_for(_house_id)
	# Cada casa té un seed propi perquè els materials i el desgast no siguin idèntics.
	palette = palette.duplicate()
	palette["seed"] = 600 + HouseRegistry.house_ids().find(String(_house_id)) * 20
	_builder = CasaRasoBuilderScript.new(self, palette)
	_shell = CasaRasoShellScript.new(self, _house_id, _builder, _flicker_lights, _flicker_base)
	_shell.build_floor()
	_shell.build_walls()
	_shell.build_ceiling()
	_shell.build_windows()
	_shell.build_wall_details()
	_shell.build_damage()
	_shell.build_lights()
	_build_exit_door()
	preload("res://scripts/static_batcher.gd").bake_deferred(self)


func _process(_delta: float) -> void:
	# El fluorescent de la cuina té corrent inestable.
	var t := float(Time.get_ticks_msec()) / 1000.0
	for i in range(_flicker_lights.size()):
		var light := _flicker_lights[i] as OmniLight3D
		if light == null:
			continue
		var base: float = _flicker_base[i]
		var n := sin(t * (4.0 + float(i % 3)) + float(i) * 1.7)
		n += sin(t * 13.0 + float(i) * 0.6) * 0.4
		light.light_energy = base * clampf(0.62 + n * 0.38, 0.16, 1.0)


## Casa activa. Normalment la fixa `HouseDoor`; si algú carrega l'escena
## directament, es fa servir la primera del registre.
func _active_house_id() -> StringName:
	var gs := get_node_or_null("/root/GameState")
	if gs != null:
		var id: StringName = gs.get("current_house")
		if HouseRegistry.has_house(id):
			return id
	return HouseRegistry.default_id()


func _build_exit_door() -> void:
	var door := DOOR_SCRIPT.new()
	door.name = "PortaSortida"
	door.width = CasaRasoLayout.DOOR_W
	door.height = CasaRasoLayout.DOOR_H
	door.position = Vector3(0.0, CasaRasoLayout.DOOR_H * 0.5,
		CasaRasoLayout.Z1 - CasaRasoLayout.WALL_T * 0.5 - 0.07)
	door.scene_path = RASO_SCENE
	door.transition_title = "EL RASO"
	door.arrival_id = StringName("raso_from_casa_" + String(_house_id))
	door.prompt_text = "Sortir al carrer [E]"
	door.panel_material = _builder.mat("door")
	door.handle_material = _builder.mat("metal")
	door.metal_door = true
	add_child(door)

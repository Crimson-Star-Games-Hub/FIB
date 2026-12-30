extends Node3D
## Búnker secret de l'Inhibidor amb estètica **Brutalista/Racionalista**:
## formigó vist nervat, portals amb llinda, sòcols olive i equipament hero fet
## a Blender (`BrutalistAssets`). Conserva la planta de joc:
##   - Túnel de ventilació (Z 8,2..16,2) amb la porta de tornada al clavegueram.
##   - Vestíbul de seguretat (X −8..8, Z −6..8).
##   - Passadís de control (X −4..4, Z −12..−6).
##   - Sala de control (X −14..14, Z −28..−12) amb l'Inhibidor.
##   - Magatzem (X −18..−8) i sala de generadors (X 8..18).
##
## Nodes de sala: TunelVentilacio, Vestibul, PassadisControl, SalaControl,
## Magatzem, SalaGeneradors. Convenció: X est, Z sud, Y amunt.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const DOOR_SCRIPT := preload("res://scripts/door.gd")
const BUNKER_DOOR_SCRIPT := preload("res://scripts/bunker_security_door.gd")
const SABOTAGE_SCRIPT := preload("res://scripts/inhibitor_sabotage.gd")
const TERMINAL_SCRIPT := preload("res://scripts/inhibitor_terminal.gd")
const AmbienceSoundLibraryScript := preload("res://scripts/ambience_sound_library.gd")
const LoopedAudio3DScript := preload("res://scripts/looped_audio_3d.gd")
const BunkerShellScript := preload("res://scripts/bunker_shell.gd")
const BunkerPropsScript := preload("res://scripts/bunker_props.gd")

const FLOOR_H := 3.4
const WALL_T := 0.4
const INHIBITOR_POS := Vector3(0.0, 0.0, -25.4)
## Portes blindades del búnker amb finestres i botó a cada cara. `width` és
## l'amplada lliure entre brancals i `height` l'alçada de les fulles; totes
## s'obren cap a la sala que apunta el seu -Z local.
const DOOR_GLASS_COLOR := Color(0.18, 0.28, 0.26, 0.46)
const DOOR_GLASS_SEED := 812
const BUNKER_DOORS := [
	{"name": "PortaMagatzem", "pos": Vector3(-8.2, 0.0, 0.0),
		"yaw": PI * 0.5, "width": 3.46, "height": 2.66},
	{"name": "PortaGeneradors", "pos": Vector3(8.2, 0.0, 0.0),
		"yaw": -PI * 0.5, "width": 3.46, "height": 2.66},
	{"name": "PortaPassadis", "pos": Vector3(0.0, 0.0, -6.2),
		"yaw": 0.0, "width": 7.44, "height": 2.71},
	{"name": "PortaControl", "pos": Vector3(0.0, 0.0, -12.2),
		"yaw": 0.0, "width": 7.44, "height": 2.71},
]

## Brunzit continu de l'Inhibidor. Neix al centre de la sala de control i
## s'atenua amb la distància; així sona a tot el búnker sense tapar els passos.
const BUZZ_VOLUME_DB := -12.0
const BUZZ_FADE_IN := 2.0
const BUZZ_UNIT_SIZE := 14.0
const BUZZ_MAX_DISTANCE := 70.0
const BUZZ_POSITION := Vector3(0.0, 2.0, -21.0)

var _shell: BunkerShell
var _props: BunkerProps
var _flicker_lights: Array = []
var _flicker_base: Array = []
var _alarm_lights: Array = []
var _alarm_base: Array = []
var _inhibitor_active := false
var _inhibitor_band: StandardMaterial3D
var _inhibitor_panel: StandardMaterial3D
var _buzz_audio = null


func _ready() -> void:
	_shell = BunkerShellScript.new(self, _flicker_lights, _flicker_base)
	_props = BunkerPropsScript.new(self, _shell, _flicker_lights, _flicker_base,
		_alarm_lights, _alarm_base)
	_shell.build_tunnel()
	_shell.build_lobby()
	_shell.build_corridor()
	_shell.build_control_room()
	_shell.build_storage_room()
	_shell.build_generator_room()
	_props.build_tunnel_dressing()
	_props.build_lobby_dressing()
	_props.build_corridor_dressing()
	_props.build_control_room_dressing()
	_props.build_storage_room_dressing()
	_props.build_generator_room_dressing()
	_props.build_loot()
	_props.build_signs()
	_build_terminal()
	_build_tunnel_door()
	_build_bunker_doors()
	_build_buzz_audio()
	# Si el jugador ja ha activat l'Inhibidor en una visita anterior, la màquina
	# ha de tornar a aparèixer en verd.
	var dm := get_node_or_null("/root/DialogueManager")
	if SABOTAGE_SCRIPT.is_destroyed():
		_on_inhibitor_destroyed()
	elif dm != null and bool(dm.get_flag("tt_inhib_dialeg", false)):
		_on_inhibitor_activated()
	preload("res://scripts/static_batcher.gd").bake_deferred(self)


func _process(_delta: float) -> void:
	var t := float(Time.get_ticks_msec()) / 1000.0
	for i in range(_flicker_lights.size()):
		var light := _flicker_lights[i] as OmniLight3D
		if light == null:
			continue
		var base: float = _flicker_base[i]
		var n := sin(t * (3.0 + float(i % 4)) + float(i) * 1.7)
		light.light_energy = base * clampf(0.72 + n * 0.28, 0.2, 1.0)
	if not _inhibitor_active:
		for i in range(_alarm_lights.size()):
			var alarm := _alarm_lights[i] as OmniLight3D
			if alarm == null:
				continue
			var base_a: float = _alarm_base[i]
			var na := sin(t * 3.8 + float(i) * 1.3)
			alarm.light_energy = base_a * clampf(0.55 + na * 0.45, 0.15, 1.0)


## Ordinador de control interactiu (asset hero dins `inhibitor_terminal.gd`).
func _build_terminal() -> void:
	var terminal = TERMINAL_SCRIPT.new()
	terminal.name = "OrdinadorInhibidor"
	terminal.position = Vector3(0.0, 0.0, -19.2)
	add_child(terminal)
	terminal.activated.connect(_on_inhibitor_activated)
	if not SABOTAGE_SCRIPT.is_destroyed():
		var sabotage = SABOTAGE_SCRIPT.new()
		sabotage.name = "SabotatgeInhibidor"
		sabotage.position = INHIBITOR_POS + Vector3(0.0, 0.0, 1.6)
		add_child(sabotage)
		sabotage.destroyed.connect(_on_inhibitor_destroyed)


## Porta de tornada al clavegueram, dins del túnel de ventilació.
func _build_tunnel_door() -> void:
	var door = DOOR_SCRIPT.new()
	door.name = "PortaSortidaClavegueram"
	door.width = 1.8
	door.height = 2.6
	door.position = Vector3(0.0, 1.3, 15.9)
	door.panel_material = _shell.metal_mat
	door.metal_door = true
	door.handle_material = _shell.rust_mat
	door.scene_path = SceneTransitionsScript.scene_path("clavegueram")
	door.transition_title = "CLAVEGUERAM"
	door.arrival_id = &"clavegueram_from_bunker"
	door.prompt_text = "Tornar al clavegueram [E]"
	add_child(door)


## Portes de seguretat amb finestres entre les sales del búnker. Cada una té
## un botó a cada cara del brancal; en obrir-se aïllen o comuniquen les sales
## per poder plantejar cada combat sense arrossegar-hi tots els gossos.
func _build_bunker_doors() -> void:
	var glass := MaterialFactory.make_glass(DOOR_GLASS_COLOR, DOOR_GLASS_SEED)
	for spec in BUNKER_DOORS:
		var entry: Dictionary = spec as Dictionary
		var door = BUNKER_DOOR_SCRIPT.new()
		door.name = String(entry.get("name", "PortaSeguretat"))
		door.width = float(entry.get("width", 3.46))
		door.height = float(entry.get("height", 2.66))
		var pos: Vector3 = entry.get("pos", Vector3.ZERO) as Vector3
		pos.y = door.height * 0.5
		door.position = pos
		door.rotation.y = float(entry.get("yaw", 0.0))
		door.open_angle = PI * 0.5
		door.panel_material = _shell.metal_mat
		door.frame_material = _shell.steel_dark_mat
		door.hazard_material = _shell.hazard_yellow_mat
		door.glass_material = glass
		add_child(door)


## Crea el reproductor del brunzit de l'Inhibidor. No arrenca fins que la
## màquina s'activa; llavors sona en bucle i queda com a fons del búnker.
func _build_buzz_audio() -> void:
	_buzz_audio = LoopedAudio3DScript.new()
	_buzz_audio.name = "InhibidorBuzzing"
	_buzz_audio.position = BUZZ_POSITION
	_buzz_audio.stream = AmbienceSoundLibraryScript.bunker_buzz_stream()
	_buzz_audio.target_volume_db = BUZZ_VOLUME_DB
	_buzz_audio.fade_in_time = BUZZ_FADE_IN
	_buzz_audio.unit_size = BUZZ_UNIT_SIZE
	_buzz_audio.max_distance = BUZZ_MAX_DISTANCE
	_buzz_audio.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	_buzz_audio.panning_strength = 1.0
	add_child(_buzz_audio)


## Arrenca el brunzit amb una entrada suau, sense repetir-lo si ja sonava.
func _start_buzz() -> void:
	if _buzz_audio != null:
		_buzz_audio.play_loop()


## Màquina rebentada: s'apaguen els llums propis, l'alarma i el brunzit.
func _on_inhibitor_destroyed() -> void:
	_inhibitor_active = true
	if _props.inhibitor_machine != null:
		BrutalistAssets.burn_out(_props.inhibitor_machine)
	for light in _props.inhibitor_lights + _alarm_lights:
		if light is Light3D:
			(light as Light3D).light_energy = 0.0
	if _buzz_audio != null:
		_buzz_audio.stop_loop()


func _on_inhibitor_activated() -> void:
	if _inhibitor_active:
		return
	_inhibitor_active = true
	var machine := _props.inhibitor_machine
	if machine != null:
		_inhibitor_band = BrutalistAssets.isolate_named_material(machine, "MAT_InhibitorBand")
		_inhibitor_panel = BrutalistAssets.isolate_named_material(machine, "MAT_InhibitorPanel")
	if _inhibitor_band != null:
		_inhibitor_band.emission = Color(0.28, 1.0, 0.42)
		_inhibitor_band.emission_energy_multiplier = 2.8 * HdrEmissives.scale
	if _inhibitor_panel != null:
		_inhibitor_panel.emission = Color(0.28, 1.0, 0.42)
		_inhibitor_panel.emission_energy_multiplier = 2.2 * HdrEmissives.scale
	for light in _props.inhibitor_lights:
		var l := light as OmniLight3D
		if l != null:
			l.light_color = Color(0.32, 1.0, 0.48)
			l.light_energy = 1.2
	for light in _alarm_lights:
		var a := light as OmniLight3D
		if a != null:
			a.light_energy = 0.0
	_start_buzz()

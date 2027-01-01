class_name SceneDoor
extends LookTarget
## Porta d'un edifici que porta a una altra escena i que ja ve tancada dins del model (o de l'obra): es mira,
## es prem [E], sona i es canvia de lloc. Per a una porta amb fulla pròpia, `Door`; per a un camí o una
## boca sense porta, `scene_exit_trigger.gd`.

const Sounds := preload("res://scripts/ambience_sound_library.gd")
## Temps perquè se senti el pany abans de la pantalla de càrrega.
const OPEN_TIME := 0.35
const SOUND_DB := -3.0
const PROMPT := "[E] Entrar"
const PROMPT_OUT := "[E] Sortir"
const REACH_MARGIN := 2.0

var scene_path := ""
var transition_title := ""
var arrival_id: StringName = &""
## Amplada i fondària del pas.
var size := Vector3(2.0, 3.0, 1.0)
var metal := false

var _busy := false


func _ready() -> void:
	if prompt == "":
		prompt = PROMPT
	look_half = Vector3(size.x * 0.5, 0.8, size.z * 0.5)
	prompt_height = 0.4
	reach = maxf(size.x, size.z) * 0.5 + REACH_MARGIN
	super()


func interact() -> void:
	if _busy or scene_path.is_empty() or GameState.modal_open or GameState.is_dead():
		return
	_busy = true
	GameState.modal_open = true
	var stream := Sounds.door_open_stream(metal)
	if stream != null:
		var voice := AudioStreamPlayer3D.new()
		voice.bus = &"SFX"
		voice.volume_db = SOUND_DB
		voice.stream = stream
		add_child(voice)
		voice.play()
	await get_tree().create_timer(OPEN_TIME).timeout
	if not is_inside_tree():
		return
	if arrival_id != &"":
		GameState.set_pending_arrival(arrival_id)
	LoadingScreen.change_scene_to(scene_path, transition_title)

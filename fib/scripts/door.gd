class_name Door
extends Node3D
## Porta interactiva. Es col·loca en un marc de porta i es pot obrir/tancar
## amb la tecla E quan el jugador és a prop. Quan és tancada, el seu cos
## (AnimatableBody3D) bloqueja el pas; quan s'obre, gira 90° sobre la seva
## frontissa lateral i deixa el pas lliure. Les portes dobles (`HE_DoorGrand`)
## tenen dues fulles independents amb els eixos als dos extrems del marc: cada
## fulla gira cap al seu costat i s'obren pel mig. Les portes que canvien
## d'escena (`scene_path`) són l'excepció: només s'entreobren una escletxa al
## mig, perquè darrere del marc no hi ha món construït.

const MaterialFactoryScript := preload("res://scripts/material_factory.gd")
const HeroExtraAssetsScript := preload("res://scripts/hero_extra_assets.gd")
const AmbienceSoundLibraryScript := preload("res://scripts/ambience_sound_library.gd")
const DoubleLeavesScript := preload("res://scripts/door_double_leaves.gd")
const InteractionAimScript := preload("res://scripts/interaction_aim.gd")

## Llindar de mirada per obrir/tancar la porta (producte escalar amb la càmera).
const LOOK_MIN_DOT := 0.8
## Separació entre el rètol d'interacció i la cara de la fulla: al mig de la porta
## la mateixa fulla el taparia.
const PROMPT_GAP := 0.25

## Models HERO de Blender per a cada tipus de porta. Les mides són l'AABB real
## del GLB (amplada × alçada × gruix) i es fan servir per escalar-lo a les
## dimensions de la porta sense deformar-lo més del compte.
const DOOR_MODELS := {
	&"wood": {"asset": "door_wood", "width": 1.20, "height": 2.28, "thickness": 0.22},
	&"grand": {"asset": "door_grand", "width": 2.20, "height": 2.78, "thickness": 0.33, "double": true},
	&"metal": {"asset": "door_metal", "width": 2.02, "height": 2.38, "thickness": 0.25},
	&"heavy": {"asset": "door_heavy", "width": 3.23, "height": 2.98, "thickness": 0.37},
	&"manhole": {"asset": "manhole_hatch", "width": 1.00, "height": 1.00, "thickness": 0.20},
	# Portes gastades dels exteriors d'El Raso (kit `RasoAssets`). El gruix és el
	# de la fulla, no el de l'AABB: la ferramenta en surt i no s'ha d'aixafar.
	&"raso_panelled": {"asset": "door_panelled", "width": 1.50, "height": 2.40, "thickness": 0.12, "kit": &"raso"},
	&"raso_tall": {"asset": "door_tall", "width": 2.40, "height": 2.80, "thickness": 0.12, "kit": &"raso", "double": true},
	&"raso_church": {"asset": "door_church", "width": 2.70, "height": 3.30, "thickness": 0.12, "kit": &"raso", "double": true},
	&"raso_clinic": {"asset": "door_clinic", "width": 3.00, "height": 3.20, "thickness": 0.12, "kit": &"raso", "double": true},
	&"raso_steel": {"asset": "door_steel", "width": 2.00, "height": 2.80, "thickness": 0.12, "kit": &"raso"},
}
## Materials del GLB que `Door` substitueix per instància pels seus
## `panel_material` i `handle_material` (la resta els resol HeroExtraAssets).
const MODEL_PANEL_MAT := "MAT_DoorPanel"
const MODEL_HARDWARE_MAT := "MAT_DoorHardware"
## El mateix a les portes d'El Raso, que només canvien si porten `panel_material`.
const MODEL_PAINT_MAT := "MAT_DoorPaint"

## Portes que canvien d'escena: no s'obren de bat a bat, perquè darrere del
## marc no hi ha res (cada escena només construeix el seu costat) i es veuria
## el buit. Només s'entreobren una escletxa i tot seguit entra la pantalla de
## càrrega.
const TRANSITION_CRACK_GAP := 0.06   # metres d'escletxa al costat lliure
const TRANSITION_CRACK_TIME := 0.28  # durada de l'entreobertura
const TRANSITION_HOLD_TIME := 0.15   # pausa abans de la pantalla de càrrega
## Durada del gir normal d'obrir o tancar una porta.
const SWING_TIME := 0.35

# --- So d'obrir --------------------------------------------------------------
## El so neix a la porta i s'atenua amb la distància, com la resta del món 3D.
const DOOR_SOUND_VOLUME_DB := -3.0
const DOOR_SOUND_UNIT_SIZE := 7.0
const DOOR_SOUND_MAX_DISTANCE := 45.0
## Petit jitter de to perquè dues portes de fusta no sonin idèntiques.
const DOOR_SOUND_PITCH_JITTER := 0.04

@export var width: float = 2.0
@export var height: float = 4.5
@export var thickness: float = 0.12
@export var open_angle: float = -PI / 2.0
@export var lock_flag: StringName = &""
## Si no és buit, en obrir la porta es carrega aquesta escena amb la pantalla
## de càrrega (per exemple, la sortida de l'hospital cap a El Raso).
@export var scene_path: String = ""
## Títol que mostra la pantalla de càrrega per a aquesta transició.
@export var transition_title: String = ""
## Identificador d'arribada de `scripts/scene_transitions.gd`. Si no és buit,
## s'hi desa a `GameState.pending_arrival` abans de canviar d'escena; així no
## cal un booleà nou a `GameState` per cada porta.
@export var arrival_id: StringName = &""
## Si no és buit, la porta no s'obre: en interactuar mostra aquest missatge.
## Serveix per a les portes d'edificis l'interior dels quals encara no existeix.
@export var placeholder_message: String = ""
## Control d'armes a l'entrada: si aquest flag de `DialogueManager` és actiu i
## el jugador porta una arma equipada, la porta no s'obre i es llança el diàleg
## del guàrdia (`gate_dialogue_id`). Serveix perquè el sergent de l'Ajuntament
## obligui a desarmar-se després d'haver agredit l'Alcalde o els seus homes.
@export var armed_gate_flag: StringName = &""
## Si aquest flag és actiu, el control d'armes s'ignora (per exemple, quan el
## guàrdia ja s'ha tornat hostil i el jugador pot entrar igualment).
@export var armed_gate_bypass_flag: StringName = &""
## Diàleg que es mostra quan el control d'armes bloqueja l'entrada.
@export var gate_dialogue_id: StringName = &""
## Nom amb què es presenta el guàrdia del control d'armes.
@export var gate_speaker: String = "Guàrdia"
## Missatge de reserva si no hi ha diàleg de control d'armes.
@export var gate_message: String = "No pots entrar amb armes."
## Facció de la casa: no deixa entrar qui té per enemic o busca (buit = tothom).
@export var faction: StringName = &""
## Text del prompt quan el jugador és a prop (si és buit, s'usa el genèric).
@export var prompt_text: String = ""
## Material opcional del panell. Si és buit, s'usa la fusta per defecte. Serveix
## per a portes metàl·liques (clavegueram, naus industrials, etc.).
@export var panel_material: Material = null
## Cert per a les portes metàl·liques: tria el so d'obrir metàl·lic. Les portes
## de fusta alternen dos sons de frontissa diferents. S'ha de marcar des del
## constructor que assigna `panel_material = _mat("metal")`.
@export var metal_door: bool = false
## Material opcional del tirador. Si és buit, s'usa el daurat per defecte.
@export var handle_material: Material = null
## Força un estil concret dels models HERO (`wood`, `grand`, `metal`,
## `heavy`, `manhole`). Buit = es tria sol segons `metal_door`, amplada i alçada.
@export var door_style: StringName = &""

## Pany amb clau o que s'ha de forçar (null = no en té).
var lock: DoorLock = null
## Costat (signe de la Z local) que és dins la sala: des d'allà el pestell gira
## amb la mà i ningú no s'hi queda tancat. 0 = fa falta obrir-lo des de tots dos.
var lock_inside := 0.0

var _open := false
var _locked := false
var _player_nearby := false
var _player: Node3D = null
var _prompt: Label3D
## Costat on és el jugador (signe de la Z local); el rètol el segueix.
var _prompt_side := 0.0
var _hinge: Node3D
var _hinge_right: Node3D
var _is_double := false
var _col_shape: CollisionShape3D
## Eix de les frontisses al pla de la cara de la fulla cap on s'obre la porta:
## així, en girar 90°, el gruix de la fulla queda cap endins de l'obertura i
## no travessa el brancal ni la paret del costat de la frontissa.
var _hinge_face_z := 0.0
## Col·lisions de les fulles obertes (desactivades mentre giren per no
## empenyir el jugador; s'activen quan el gir ha acabat).
var _open_col_shapes: Array[CollisionShape3D] = []
var _swing_tween: Tween = null
var _transitioning := false
var _audio: AudioStreamPlayer3D


func _ready() -> void:
	add_to_group("interaction_targets")
	_locked = lock_flag != &""
	_build_visual()
	_build_audio()
	_build_prompt()
	_build_detection_area()
	_refresh_prompt()
	set_process(false)
	# El prompt del control d'armes ha de canviar quan el jugador es desarma o
	# torna a equipar una arma mentre és a prop de la porta.
	var gs := get_node_or_null("/root/GameState")
	if gs != null and gs.has_signal("equipment_changed"):
		gs.equipment_changed.connect(_on_equipment_changed)


func _on_equipment_changed(_slot: StringName, _id: StringName) -> void:
	_refresh_prompt()


## Tria el model HERO de Blender segons l'estil forçat o, si no n'hi ha, el
## material, l'amplada i l'alçada de la porta.
func _resolve_door_style() -> StringName:
	if door_style != &"":
		return door_style
	if metal_door:
		return &"heavy" if width >= 3.0 else &"metal"
	return &"grand" if width >= 1.7 else &"wood"


func _style_is_double(style: StringName) -> bool:
	return bool((DOOR_MODELS.get(style, {}) as Dictionary).get("double", false))


func _default_panel_material(style: StringName) -> Material:
	if style == &"metal" or style == &"heavy" or style == &"manhole":
		return MaterialFactoryScript.make_metal(Color(0.18, 0.19, 0.20), 0.55, 101)
	return MaterialFactoryScript.make_wood(Color(0.22, 0.15, 0.10), 101)


func _default_handle_material(style: StringName) -> Material:
	if style == &"metal" or style == &"heavy" or style == &"manhole":
		return MaterialFactoryScript.make_metal(Color(0.10, 0.10, 0.09), 0.45, 102)
	return MaterialFactoryScript.make_gold(Color(0.83, 0.65, 0.25), 0.25, 102)


## Substitueix els dos materials genèrics del GLB (panell i ferramenta) pels
## materials propis d'aquesta porta; la resta (vidre, acer, rovell...) queden
## resolts per `HeroExtraAssets` des de les biblioteques PBR.
func _apply_model_materials(node: Node, panel_mat: Material, handle_mat: Material) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for i in range(mi.mesh.get_surface_count()):
				var src := mi.mesh.surface_get_material(i)
				var mat_name := String(src.resource_name) if src != null else ""
				if mat_name == MODEL_PANEL_MAT:
					mi.set_surface_override_material(i, panel_mat)
				elif mat_name == MODEL_PAINT_MAT and panel_material != null:
					mi.set_surface_override_material(i, panel_material)
				elif mat_name == MODEL_HARDWARE_MAT:
					mi.set_surface_override_material(i, handle_mat)
	for child in node.get_children():
		_apply_model_materials(child, panel_mat, handle_mat)


func _build_visual() -> void:
	var style := _resolve_door_style()
	var spec: Dictionary = DOOR_MODELS.get(style, DOOR_MODELS[&"wood"])
	# Cara de la fulla que mira cap al costat d'obertura (local +Z si
	# `open_angle` és negatiu, -Z si és positiu): hi situem l'eix de la
	# frontissa perquè la fulla oberta no s'encasti al marc.
	if is_zero_approx(open_angle):
		_hinge_face_z = 0.0
	else:
		_hinge_face_z = -signf(open_angle) * thickness * 0.5
	var panel_mat: Material = panel_material
	if panel_mat == null:
		panel_mat = _default_panel_material(style)
	var handle_mat: Material = handle_material
	if handle_mat == null:
		handle_mat = _default_handle_material(style)
	# El model `grand` és de doble fulla: es munta amb dues frontisses, una a
	# cada extrem del marc, i cada fulla gira cap al seu costat.
	_is_double = _style_is_double(style)
	if _is_double:
		_build_double_leaves(spec, panel_mat, handle_mat)
	else:
		_build_single_leaf(spec, panel_mat, handle_mat)
	_build_open_collision()

	# Cos de col·lisió separat (no es mou: s'activa/desactiva segons l'estat).
	# Així evitem problemes de sincronització de la física amb la rotació.
	var body := StaticBody3D.new()
	add_child(body)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(width, height, thickness)
	col.shape = shape
	col.position = Vector3(0.0, 0.0, 0.0)
	body.add_child(col)
	_col_shape = col


## Porta d'una sola fulla: frontissa lateral esquerra i el model HERO sencer.
func _build_single_leaf(spec: Dictionary, panel_mat: Material, handle_mat: Material) -> void:
	# Frontissa lateral (costat esquerre del marc, vist des de la cara oberta).
	# El panell visual és fill directe de la frontissa, de manera que la
	# rotació animada s'aplica de veritat al model (si fos fill d'un cos
	# físic, la física podia no seguir el pare i quedar "tancat").
	_hinge = Node3D.new()
	_hinge.name = "Hinge"
	_hinge.position = Vector3(-width * 0.5, -height * 0.5, _hinge_face_z)
	add_child(_hinge)
	# Model HERO de Blender (fusta, gran, metàl·lica, pesant o tapa de
	# clavegueram) escalat a les dimensions de la porta perquè encaixi als
	# marcs existents; la col·lisió continua sent la caixa width × height ×
	# thickness de sempre.
	var visual := Node3D.new()
	visual.name = "PanelVisual"
	visual.position = Vector3(width * 0.5, height * 0.5, -_hinge_face_z)
	_hinge.add_child(visual)
	var model: Node3D = DoubleLeavesScript.make_model(spec)
	if model != null:
		model.name = "Model"
		visual.add_child(model)
		model.scale = _model_scale(spec)
		_apply_model_materials(model, panel_mat, handle_mat)
	else:
		push_warning("Door: falta el model HERO '%s'" % String(spec["asset"]))


## Porta doble: dues frontisses als extrems del marc, cadascuna amb la seva
## meitat del model. La fulla esquerra gira amb `open_angle` i la dreta amb
## el signe oposat, de manera que totes dues s'obren cap al mateix costat i
## deixen el pas pel mig.
func _build_double_leaves(spec: Dictionary, panel_mat: Material,
		handle_mat: Material) -> void:
	var leaves := DoubleLeavesScript.leaf_meshes(spec)
	if leaves.is_empty():
		# Sense geometria partida no podem girar les fulles per separat: caiem
		# a una fulla única perquè la porta continuï sent funcional.
		_is_double = false
		_build_single_leaf(spec, panel_mat, handle_mat)
		return
	_hinge = Node3D.new()
	_hinge.name = "Hinge"
	_hinge.position = Vector3(-width * 0.5, -height * 0.5, _hinge_face_z)
	add_child(_hinge)
	_hinge_right = Node3D.new()
	_hinge_right.name = "HingeRight"
	_hinge_right.position = Vector3(width * 0.5, -height * 0.5, _hinge_face_z)
	add_child(_hinge_right)
	_add_leaf(_hinge, leaves.get("left"), width * 0.5, spec, panel_mat, handle_mat)
	_add_leaf(_hinge_right, leaves.get("right"), -width * 0.5, spec, panel_mat, handle_mat)


func _add_leaf(hinge: Node3D, mesh: Mesh, offset_x: float, spec: Dictionary,
		panel_mat: Material, handle_mat: Material) -> void:
	var visual := Node3D.new()
	visual.name = "PanelVisual"
	visual.position = Vector3(offset_x, height * 0.5, -_hinge_face_z)
	hinge.add_child(visual)
	var model := Node3D.new()
	model.name = "Model"
	visual.add_child(model)
	model.scale = _model_scale(spec)
	var mi := MeshInstance3D.new()
	mi.name = "Leaf"
	mi.mesh = mesh
	model.add_child(mi)
	if spec.get("kit", &"") == &"raso":
		RasoAssets.apply_materials(model)
	_apply_model_materials(model, panel_mat, handle_mat)


func _model_scale(spec: Dictionary) -> Vector3:
	return Vector3(
		width / maxf(0.01, float(spec["width"])),
		height / maxf(0.01, float(spec["height"])),
		thickness / maxf(0.01, float(spec["thickness"])))


## Crea una caixa de col·lisió per a cada fulla oberta, filla de la seva
## frontissa perquè acompanyi el gir. Neix desactivada: durant el moviment no
## ha d'empènyer el jugador; `_on_swing_finished()` l'activa si queda oberta.
func _build_open_collision() -> void:
	if _hinge == null:
		return
	var leaf_len := width * 0.5 if _is_double else width
	_add_open_leaf_collision(_hinge, leaf_len, leaf_len * 0.5)
	if _is_double and _hinge_right != null:
		_add_open_leaf_collision(_hinge_right, leaf_len, -leaf_len * 0.5)


func _add_open_leaf_collision(hinge: Node3D, leaf_len: float, center_x: float) -> void:
	var body := StaticBody3D.new()
	body.name = "CosFulla"
	hinge.add_child(body)
	var col := CollisionShape3D.new()
	col.name = "ColisioFulla"
	var shape := BoxShape3D.new()
	shape.size = Vector3(leaf_len, height, thickness)
	col.shape = shape
	col.position = Vector3(center_x, height * 0.5, -_hinge_face_z)
	col.disabled = true
	body.add_child(col)
	_open_col_shapes.append(col)


func _set_open_collision(enabled: bool) -> void:
	for col in _open_col_shapes:
		if is_instance_valid(col):
			col.disabled = not enabled


## Es crida en acabar el gir: deixa la col·lisió de la posició final activa
## (les fulles obertes si s'ha obert, o el cos tancat si s'ha tancat).
func _on_swing_finished() -> void:
	if _open:
		_set_open_collision(true)
	elif _col_shape != null:
		_col_shape.disabled = false


## Reproductor 3D del so d'obrir la porta. És fill de la porta, així el so
## s'atenua amb la distància i queda situat al lloc correcte de l'escena.
func _build_audio() -> void:
	_audio = AudioStreamPlayer3D.new()
	_audio.name = "DoorAudio"
	_audio.bus = &"SFX"
	_audio.volume_db = DOOR_SOUND_VOLUME_DB
	_audio.unit_size = DOOR_SOUND_UNIT_SIZE
	_audio.max_distance = DOOR_SOUND_MAX_DISTANCE
	_audio.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	_audio.panning_strength = 1.0
	add_child(_audio)


## Toca el so d'obrir: metàl·lic per a les portes marcades com a metàl·liques,
## o un dels dos sons de fusta (triat a l'atzar) per a la resta.
func _play_open_sound() -> void:
	if _audio == null:
		return
	var stream := AmbienceSoundLibraryScript.door_open_stream(metal_door)
	if stream == null:
		return
	_audio.stream = stream
	_audio.pitch_scale = 1.0 + randf_range(
		-DOOR_SOUND_PITCH_JITTER, DOOR_SOUND_PITCH_JITTER
	)
	_audio.play()


func _play_close_sound() -> void:
	if _audio == null:
		return
	var stream := AmbienceSoundLibraryScript.door_close_stream(metal_door)
	if stream == null:
		return
	_audio.stream = stream
	_audio.pitch_scale = 1.0 + randf_range(
		-DOOR_SOUND_PITCH_JITTER, DOOR_SOUND_PITCH_JITTER
	)
	_audio.play()


func _build_prompt() -> void:
	_prompt = Label3D.new()
	_prompt.text = "Obrir [E]"
	_prompt.font_size = 22
	_prompt.modulate = Color(0.83, 0.65, 0.25)
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.position = Vector3(0.0, 0.6, 0.0)
	_prompt.visible = false
	add_child(_prompt)


## Actualitza el text del prompt segons l'estat (bloquejada, placeholder,
## text propi o oberta/tancada).
func _refresh_prompt() -> void:
	if _prompt == null:
		return
	if _entry_blocked():
		_prompt.text = _entry_blocked_prompt()
	elif _armed_gate_blocks():
		_prompt.text = "Deixa les armes [E]"
	elif _locked:
		_prompt.text = "Bloquejada [E]"
	elif _lock_closed():
		_prompt.text = "%s\n%s" % [
			"Obrir [E]" if prompt_text.is_empty() else prompt_text, lock.status()]
	elif not prompt_text.is_empty():
		_prompt.text = prompt_text
	elif not placeholder_message.is_empty():
		_prompt.text = "Examinar [E]"
	elif _open:
		_prompt.text = "Tancar [E]"
	else:
		_prompt.text = "Obrir [E]"


## Ganxo perquè una porta especial (per exemple `HouseDoor`) decideixi que no
## es pot usar ara mateix. Per defecte, només la bloqueja la facció de la casa.
func _entry_blocked() -> bool:
	return Faction.rejects_player(faction)


## Text del prompt mentre `_entry_blocked()` és cert.
func _entry_blocked_prompt() -> String:
	return "Bloquejada [E]"


## Missatge que es mostra en intentar usar una porta bloquejada (buit = res).
func _entry_blocked_message() -> String:
	return "No et volen a dins."


func _build_detection_area() -> void:
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 1
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 2.5
	shape.shape = sphere
	area.add_child(shape)
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)
	add_child(area)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_nearby = true
		_player = body
		if _prompt != null:
			_follow_player_side()
			_refresh_prompt()
			_prompt.visible = true
		set_process(true)


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_nearby = false
		_player = null
		if _prompt != null:
			_prompt.visible = false
		set_process(false)


## Només corre mentre el jugador és a prop.
func _process(_delta: float) -> void:
	if _follow_player_side():
		_refresh_prompt()


## Posa el rètol al costat de la porta on és el jugador. Cert si n'ha canviat:
## des de dins, un pany ja no diu el mateix.
func _follow_player_side() -> bool:
	if _player == null or _prompt == null:
		return false
	var side := 1.0 if to_local(_player.global_position).z > 0.0 else -1.0
	if side == _prompt_side:
		return false
	_prompt_side = side
	_prompt.position.z = side * (thickness * 0.5 + PROMPT_GAP)
	return true


func _player_camera() -> Camera3D:
	return InteractionAimScript.player_camera(_player)


## Producte escalar màxim entre la mirada i la porta (1 = al centre de la
## pantalla). La porta és alta: es mostregen diversos punts de les fulles perquè
## es pugui obrir mirant a la part baixa, mitjana o alta.
func _look_dot(cam: Camera3D) -> float:
	if cam == null:
		return -1.0
	var best := -1.0
	# La graella es calcula sobre les fulles reals, de manera que segueix la
	# porta tant quan és tancada com quan està oberta (cada fulla gira amb la
	# seva frontissa). Així es pot obrir/tancar mirant a qualsevol part de la
	# porta, inclosa la part baixa, sigui de una o de dues fulles.
	var pivots: Array = []
	if _hinge != null and is_instance_valid(_hinge):
		pivots.append([_hinge, 1.0])
	if _is_double and _hinge_right != null and is_instance_valid(_hinge_right):
		pivots.append([_hinge_right, -1.0])
	if pivots.is_empty():
		pivots.append([self, 0.0])
	var leaf_span := width * 0.5 if _is_double else width
	for item in pivots:
		var pivot: Node3D = item[0]
		var dir: float = float(item[1])
		for i in range(9):
			var v := lerpf(0.05, 0.95, float(i) / 8.0)
			for j in range(5):
				var u := lerpf(0.05, 0.95, float(j) / 4.0)
				var local_point: Vector3
				if dir != 0.0:
					local_point = Vector3(dir * u * leaf_span, v * height, -_hinge_face_z)
				else:
					local_point = Vector3(lerpf(-0.45, 0.45, u) * width, lerpf(-0.45, 0.45, v) * height, 0.0)
				var world_point := pivot.to_global(local_point)
				best = maxf(best, InteractionAimScript.dot_to(cam, world_point))
	return best


func _is_player_looking() -> bool:
	return _look_dot(_player_camera()) >= LOOK_MIN_DOT


## Puntuació per al gestor central: -1 si no es pot interactuar ara mateix;
## si no, el producte escalar màxim (com més alt, més centrat a la pantalla).
func interaction_score(cam: Camera3D) -> float:
	if not _player_nearby or _transitioning:
		return -1.0
	var dot := _look_dot(cam)
	return dot if dot >= LOOK_MIN_DOT else -1.0


## Executa la interacció (obre o tanca la porta) des del gestor central.
func interact() -> void:
	_toggle()


func _toggle() -> void:
	if _transitioning or GameState.is_dead():
		return
	# Bloqueig propi de la porta (per exemple, una casa barrada pel seu
	# propietari). Les subclasses el sobreescriuen; per defecte no bloqueja mai.
	if _entry_blocked():
		var blocked := _entry_blocked_message()
		if not blocked.is_empty():
			_show_message(blocked)
		return
	# Portes d'edificis encara sense interior: no s'obren, només informen.
	if not placeholder_message.is_empty():
		_show_message(placeholder_message)
		return
	# Control d'armes: el guàrdia no deixa entrar algú armat després d'una
	# agressió a l'Alcalde o als seus homes.
	if _armed_gate_blocks():
		_challenge_gate()
		return
	if _locked:
		# Comprova si el flag de desbloqueig ja s'ha activat.
		var dm := _dialogue_manager()
		if dm != null and bool(dm.get_flag(String(lock_flag), false)):
			_locked = false
		else:
			_refresh_prompt()
			return
	if _lock_closed() and not _open_lock():
		return
	_open = not _open
	if _open:
		_play_open_sound()
	else:
		_play_close_sound()
	if _open and not scene_path.is_empty():
		_begin_transition()
		return
	if _swing_tween != null and _swing_tween.is_valid():
		_swing_tween.kill()
	# Durant el gir no hi ha d'haver col·lisió activa: podria desplaçar el
	# jugador si és dins del recorregut. En acabar s'activa la de l'estat final.
	if _col_shape != null:
		_col_shape.disabled = true
	_set_open_collision(false)
	var target := open_angle if _open else 0.0
	_swing_tween = create_tween()
	_swing_tween.tween_property(_hinge, "rotation:y", target, SWING_TIME)
	if _is_double and _hinge_right != null:
		_swing_tween.parallel().tween_property(_hinge_right, "rotation:y", _right_leaf_angle(target), SWING_TIME)
	_swing_tween.tween_callback(_on_swing_finished)
	_refresh_prompt()


## Cert si el pany barra el pas al jugador des d'on és ara.
func _lock_closed() -> bool:
	if lock == null or not lock.is_closed():
		return false
	return _player == null or lock_inside == 0.0 \
		or to_local(_player.global_position).z * lock_inside <= 0.0


## Obre el pany amb la clau, si el jugador la porta. Si no, comença a forçar-lo
## o diu què hi falta. Retorna cert si la porta ja es pot obrir.
func _open_lock() -> bool:
	if lock.has_key():
		lock.unlock()
		return true
	var obstacle := lock.obstacle()
	if not obstacle.is_empty():
		_show_message(obstacle)
		return false
	var hud := get_tree().get_first_node_in_group("hud") if is_inside_tree() else null
	if hud != null and hud.has_method("open_lock_pick"):
		hud.open_lock_pick(lock, _on_lock_picked)
	return false


func _on_lock_picked() -> void:
	lock.unlock()
	GameState.gain_xp(XpRewards.for_door(lock.minimum))
	_toggle()


## Cert quan el control d'armes ha de bloquejar l'entrada: el flag d'agressió
## és actiu, el jugador porta una arma equipada i no hi ha cap bypass.
func _armed_gate_blocks() -> bool:
	if armed_gate_flag == &"":
		return false
	var dm := _dialogue_manager()
	if dm == null:
		return false
	if not bool(dm.get_flag(String(armed_gate_flag), false)):
		return false
	if armed_gate_bypass_flag != &"" and bool(dm.get_flag(String(armed_gate_bypass_flag), false)):
		return false
	var gs := get_node_or_null("/root/GameState")
	if gs == null:
		return false
	return gs.equipped_weapon() != null


## Llança el diàleg del guàrdia que exigeix deixar les armes (o mostra un
## missatge si la porta no té cap diàleg assignat).
func _challenge_gate() -> void:
	var dm := _dialogue_manager()
	if dm != null and not gate_dialogue_id.is_empty():
		var speaker := gate_speaker if not gate_speaker.is_empty() else "Guàrdia"
		if dm.start_dialogue(gate_dialogue_id, speaker):
			return
	_show_message(gate_message)


## Entreobre la porta una escletxa petita i, tot seguit, deixa pas a la
## pantalla de càrrega. Així no s'arriba a veure mai el buit que hi ha a
## l'altre costat del marc.
func _begin_transition() -> void:
	_transitioning = true
	if _col_shape != null:
		_col_shape.disabled = true
	_set_open_collision(false)
	if _prompt != null:
		_prompt.visible = false
	# Congelem el jugador de seguida: la porta no s'acaba d'obrir i no ha de
	# poder travessar-la abans que la cortina prengui el control.
	GameState.modal_open = true
	var crack := _transition_crack_angle()
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(_hinge, "rotation:y", crack, TRANSITION_CRACK_TIME)
	if _is_double and _hinge_right != null:
		# Les dues fulles s'entreobren cap al mateix costat, deixant
		# l'escletxa al mig del marc.
		tw.parallel().tween_property(_hinge_right, "rotation:y", _right_leaf_angle(crack), TRANSITION_CRACK_TIME)
	await tw.finished
	if not is_inside_tree():
		return
	await get_tree().create_timer(TRANSITION_HOLD_TIME).timeout
	if not is_inside_tree():
		return
	_apply_arrival()
	LoadingScreen.change_scene_to(scene_path, transition_title)


## Angle de la fulla dreta per a un angle donat a l'esquerra: en una porta
## doble gira en sentit oposat per obrir cap al mateix costat; en una de
## simple no existeix (0).
func _right_leaf_angle(left_angle: float) -> float:
	return -left_angle if _is_double else 0.0


## Angle d'entreobertura perquè la porta deixi una escletxa de
## `TRANSITION_CRACK_GAP` metres, respectant el sentit d'obertura. En una
## porta d'una fulla l'escletxa queda al costat lliure; en una de doble, cada
## fulla gira la meitat de l'obertura i l'escletxa queda al mig.
func _transition_crack_angle() -> float:
	var w := maxf(width, 0.01)
	var ratio := clampf(TRANSITION_CRACK_GAP / w, 0.0, 0.5)
	var angle: float
	if _style_is_double(_resolve_door_style()):
		# Separació central = w * (1 - cos(angle)).
		angle = acos(1.0 - ratio)
	else:
		angle = asin(ratio)
	return -angle if open_angle < 0.0 else angle


## Desa l'arribada a `GameState` abans de canviar d'escena.
func _apply_arrival() -> void:
	var gs := get_node_or_null("/root/GameState")
	if gs != null and arrival_id != &"":
		gs.set_pending_arrival(arrival_id)


## Mostra un missatge per subtítol (portes amb interior pendent).
func _show_message(text: String) -> void:
	if not is_inside_tree():
		return
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_subtitle"):
		hud.show_subtitle("", text, 3.5)
	else:
		print(text)

func _dialogue_manager() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("DialogueManager")
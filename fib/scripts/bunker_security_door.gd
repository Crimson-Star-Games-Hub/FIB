class_name BunkerSecurityDoor
extends Node3D
## Porta de seguretat blindada del búnker: dues fulles batents amb finestres
## de vidre fosc i marc d'acer, que s'obren o es tanquen prement un botó
## encastat al brancal (un a cada cara). Quan és tancada, el cos de col·lisió
## ocupa tot el pas; en obrir-se, les fulles giren cap a la sala i el pas
## queda lliure. No depèn de cap model GLB: es construeix amb els materials
## PBR del búnker (`BunkerShell`).
##
## Convenis: `width` és l'amplada lliure de les fulles (entre els brancals);
## `height` és l'alçada de les fulles; l'origen del node és al terra i al
## centre del gruix del mur. Amb `open_angle = +PI/2` les fulles s'obren cap
## a −Z local (la sala on apunti el node).

const MaterialFactoryScript := preload("res://scripts/material_factory.gd")
const AmbienceSoundLibraryScript := preload("res://scripts/ambience_sound_library.gd")
const InteractionAimScript := preload("res://scripts/interaction_aim.gd")

const FRAME_POST_W := 0.24
const FRAME_TOP_H := 0.16
const FRAME_DEPTH := 0.36
const LEAF_DEPTH := 0.12
const LEAF_GAP := 0.01
const LEAF_BOTTOM := 0.02
const WINDOW_BOTTOM := 1.04
const WINDOW_TOP := 1.96
const STILE_W := 0.18
const MULLION_W := 0.065
const GLASS_THICKNESS := 0.028
const PANE_TARGET_WIDTH := 1.15

const BUTTON_W := 0.18
const BUTTON_H := 0.30
const BUTTON_DEPTH := 0.06
const BUTTON_Y := 1.35
const BUTTON_OFFSET := 0.004
const BUTTON_AREA_RADIUS := 2.2
const BUTTON_LOOK_DOT := 0.86
const BUTTON_MAX_LOOK_DIST := 3.2
const PROMPT_LOCAL_Y := 0.34

const OPEN_TIME := 0.72
const DOOR_SOUND_VOLUME_DB := -3.0
const DOOR_SOUND_UNIT_SIZE := 8.0
const DOOR_SOUND_MAX_DISTANCE := 45.0
const DOOR_SOUND_PITCH_MIN := 0.84
const DOOR_SOUND_PITCH_MAX := 0.92

const INDICATOR_CLOSED := Color(1.0, 0.16, 0.08)
const INDICATOR_OPEN := Color(0.28, 1.0, 0.46)

@export var width: float = 3.46
@export var height: float = 2.66
@export var post_w: float = FRAME_POST_W
@export var open_angle: float = PI * 0.5
@export var panel_material: Material = null
@export var frame_material: Material = null
@export var hazard_material: Material = null
@export var glass_material: Material = null
@export var indicator_material: StandardMaterial3D = null

var _open := false
var _busy := false
var _structure: Node3D
var _hinge_left: Node3D
var _hinge_right: Node3D
var _col_shape: CollisionShape3D
## Col·lisions de les dues fulles obertes: desactivades mentre giren i actives
## un cop la porta és oberta, perquè el pas queda lliure però les fulles són
## sòlides.
var _open_col_shapes: Array[CollisionShape3D] = []
var _audio: AudioStreamPlayer3D
var _buttons: Array[Dictionary] = []
var _player: Node3D
var _indicator_mat: StandardMaterial3D


func _ready() -> void:
	add_to_group("interaction_targets")
	_ensure_materials()
	# L'origen del node és al centre de la porta (com `Door`); la geometria es
	# construeix des del terra amb un fill desplaçat mig height cap avall.
	_structure = Node3D.new()
	_structure.name = "Estructura"
	_structure.position = Vector3(0.0, -height * 0.5, 0.0)
	add_child(_structure)
	_build_frame()
	_build_leaves()
	_build_collision()
	_build_audio()
	_build_buttons()
	_refresh_indicators()
	_refresh_prompts()


func _ensure_materials() -> void:
	if frame_material == null:
		frame_material = MaterialFactoryScript.make_metal(Color(0.09, 0.10, 0.11), 0.52, 812)
	if panel_material == null:
		panel_material = MaterialFactoryScript.make_metal(Color(0.25, 0.28, 0.28), 0.45, 813)
	if hazard_material == null:
		hazard_material = MaterialFactoryScript.make_material(
			Color(0.72, 0.55, 0.16), 0.62, 0.0, 0.5, 2.0, 814)
	if glass_material == null:
		glass_material = MaterialFactoryScript.make_glass(Color(0.18, 0.28, 0.26, 0.46), 815)
	if _indicator_mat == null:
		if indicator_material != null:
			_indicator_mat = indicator_material
		else:
			var base := BrutalistMaterialLibrary.get_material("MAT_TerminalLamp") as StandardMaterial3D
			if base != null:
				_indicator_mat = base.duplicate() as StandardMaterial3D
			else:
				_indicator_mat = StandardMaterial3D.new()
		_indicator_mat.emission_enabled = true
		_indicator_mat.roughness = 0.28


# --- Construcció visual -------------------------------------------------------

func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material,
		cast_shadow := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.box(size)
	mi.position = pos
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow \
		else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _build_frame() -> void:
	var root := Node3D.new()
	root.name = "Marc"
	_structure.add_child(root)
	var post_x := width * 0.5 + LEAF_GAP + post_w * 0.5
	for sx in [-1.0, 1.0]:
		_add_box(root, Vector3(post_w, height + FRAME_TOP_H, FRAME_DEPTH),
			Vector3(float(sx) * post_x, (height + FRAME_TOP_H) * 0.5, 0.0),
			frame_material)
	var bar_w := width + 2.0 * LEAF_GAP
	_add_box(root, Vector3(bar_w, FRAME_TOP_H, FRAME_DEPTH),
		Vector3(0.0, height + FRAME_TOP_H * 0.5, 0.0), frame_material)


func _build_leaves() -> void:
	var leaf_w := width * 0.5 - 0.005
	var hinge_z := -LEAF_DEPTH * 0.5
	_hinge_left = Node3D.new()
	_hinge_left.name = "HingeLeft"
	_hinge_left.position = Vector3(-width * 0.5, 0.0, hinge_z)
	_structure.add_child(_hinge_left)
	_hinge_right = Node3D.new()
	_hinge_right.name = "HingeRight"
	_hinge_right.position = Vector3(width * 0.5, 0.0, hinge_z)
	_structure.add_child(_hinge_right)
	_build_leaf(_hinge_left, 1.0, leaf_w)
	_build_leaf(_hinge_right, -1.0, leaf_w)


func _build_leaf(hinge: Node3D, side: float, leaf_w: float) -> void:
	var z := LEAF_DEPTH * 0.5
	var cx := side * leaf_w * 0.5
	# Panell inferior amb franja de perill (tres peces contigües, sense
	# superposar-se: la franja queda enrasada a la mateixa fondària).
	var stripe_top := WINDOW_BOTTOM - 0.42
	var stripe_bot := stripe_top - 0.10
	var h_low := stripe_bot - LEAF_BOTTOM
	_add_box(hinge, Vector3(leaf_w, h_low, LEAF_DEPTH),
		Vector3(cx, LEAF_BOTTOM + h_low * 0.5, z), panel_material)
	_add_box(hinge, Vector3(leaf_w, 0.10, LEAF_DEPTH),
		Vector3(cx, stripe_bot + 0.05, z), hazard_material)
	var h_mid := WINDOW_BOTTOM - stripe_top
	_add_box(hinge, Vector3(leaf_w, h_mid, LEAF_DEPTH),
		Vector3(cx, stripe_top + h_mid * 0.5, z), panel_material)
	# Panell superior.
	var h_top := height - WINDOW_TOP
	_add_box(hinge, Vector3(leaf_w, h_top, LEAF_DEPTH),
		Vector3(cx, WINDOW_TOP + h_top * 0.5, z), panel_material)
	# Brancals laterals de la finestra.
	var win_h := WINDOW_TOP - WINDOW_BOTTOM
	var win_cy := (WINDOW_TOP + WINDOW_BOTTOM) * 0.5
	_add_box(hinge, Vector3(STILE_W, win_h, LEAF_DEPTH),
		Vector3(side * STILE_W * 0.5, win_cy, z), frame_material)
	_add_box(hinge, Vector3(STILE_W, win_h, LEAF_DEPTH),
		Vector3(side * (leaf_w - STILE_W * 0.5), win_cy, z), frame_material)
	# Finestres de vidre fosc: una o més panes separades per muntants.
	var win_x0 := STILE_W
	var win_x1 := leaf_w - STILE_W
	var win_w := maxf(0.12, win_x1 - win_x0)
	var pane_count := maxi(1, int(round(win_w / PANE_TARGET_WIDTH)))
	var pane_w := (win_w - float(pane_count - 1) * MULLION_W) / float(pane_count)
	var glass_z := z
	for i in range(pane_count):
		var x0 := win_x0 + float(i) * (pane_w + MULLION_W)
		_add_box(hinge, Vector3(pane_w, win_h, GLASS_THICKNESS),
			Vector3(side * (x0 + pane_w * 0.5), win_cy, glass_z),
			glass_material, false)
	for i in range(1, pane_count):
		var mx := win_x0 + float(i) * (pane_w + MULLION_W) - MULLION_W * 0.5
		_add_box(hinge, Vector3(MULLION_W, win_h, LEAF_DEPTH),
			Vector3(side * mx, win_cy, z), frame_material)
	# Col·lisió de la fulla per quan la porta és oberta (filla de la frontissa
	# perquè acompanyi el gir; es manté desactivada fins que acaba d'obrir-se).
	var body := StaticBody3D.new()
	body.name = "CosFulla"
	hinge.add_child(body)
	var col := CollisionShape3D.new()
	col.name = "ColisioFulla"
	var shape := BoxShape3D.new()
	shape.size = Vector3(leaf_w, height, LEAF_DEPTH)
	col.shape = shape
	col.position = Vector3(cx, height * 0.5, z)
	col.disabled = true
	body.add_child(col)
	_open_col_shapes.append(col)


func _set_open_collision(enabled: bool) -> void:
	for col in _open_col_shapes:
		if is_instance_valid(col):
			col.disabled = not enabled


func _on_swing_finished() -> void:
	if _open:
		_set_open_collision(true)
	elif _col_shape != null:
		_col_shape.disabled = false


func _build_collision() -> void:
	var body := StaticBody3D.new()
	body.name = "CosPorta"
	_structure.add_child(body)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(width, height, 0.26)
	col.shape = shape
	col.position = Vector3(0.0, height * 0.5, 0.0)
	body.add_child(col)
	_col_shape = col
	# Brancals i llinda: també són sòlids perquè no s'hi pugui travessar el cos.
	var post_x := width * 0.5 + LEAF_GAP + post_w * 0.5
	for sx in [-1.0, 1.0]:
		PropCollision.add_box(_structure, Vector3(post_w, height + FRAME_TOP_H, FRAME_DEPTH),
			Vector3(float(sx) * post_x, (height + FRAME_TOP_H) * 0.5, 0.0))
	PropCollision.add_box(_structure, Vector3(width + 2.0 * LEAF_GAP, FRAME_TOP_H, FRAME_DEPTH),
		Vector3(0.0, height + FRAME_TOP_H * 0.5, 0.0))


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


func _build_buttons() -> void:
	var bx := width * 0.5 + LEAF_GAP + post_w * 0.5
	var bz := FRAME_DEPTH * 0.5 + BUTTON_OFFSET + BUTTON_DEPTH * 0.5
	for side in [1.0, -1.0]:
		var root := Node3D.new()
		root.name = "Boto%s" % ("Davant" if side > 0.0 else "Darrere")
		root.position = Vector3(bx, BUTTON_Y, float(side) * bz)
		root.rotation.y = 0.0 if side > 0.0 else PI
		_structure.add_child(root)
		_add_box(root, Vector3(BUTTON_W, BUTTON_H, BUTTON_DEPTH),
			Vector3.ZERO, frame_material)
		var face_z := BUTTON_DEPTH * 0.5 + 0.001 + 0.006
		_add_box(root, Vector3(BUTTON_W * 0.80, BUTTON_H * 0.78, 0.012),
			Vector3(0.0, 0.0, face_z), panel_material)
		var cap_z := face_z + 0.006 + 0.001 + 0.011
		_add_box(root, Vector3(0.085, 0.085, 0.022),
			Vector3(0.0, 0.02, cap_z), _indicator_mat, false)
		var prompt := Label3D.new()
		prompt.name = "Prompt"
		prompt.text = "Obrir porta [E]"
		prompt.font_size = 22
		prompt.modulate = Color(0.83, 0.65, 0.25)
		prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		prompt.outline_size = 4
		prompt.outline_modulate = Color(0.02, 0.02, 0.02)
		prompt.position = Vector3(0.0, PROMPT_LOCAL_Y, 0.02)
		prompt.visible = false
		root.add_child(prompt)
		var area := Area3D.new()
		area.name = "AreaBoto"
		area.collision_layer = 0
		area.collision_mask = 1
		var shape := CollisionShape3D.new()
		var sphere := SphereShape3D.new()
		sphere.radius = BUTTON_AREA_RADIUS
		shape.shape = sphere
		area.add_child(shape)
		root.add_child(area)
		var index := _buttons.size()
		_buttons.append({
			"root": root, "prompt": prompt, "area": area,
			"near": false,
		})
		area.body_entered.connect(_on_button_area_entered.bind(index))
		area.body_exited.connect(_on_button_area_exited.bind(index))


func _refresh_indicators() -> void:
	if _indicator_mat == null:
		return
	var color := INDICATOR_OPEN if _open else INDICATOR_CLOSED
	_indicator_mat.emission = color
	_indicator_mat.emission_energy_multiplier = 2.2 * HdrEmissives.scale
	_indicator_mat.albedo_color = color.darkened(0.62)


func _refresh_prompts() -> void:
	var text := "Tancar porta [E]" if _open else "Obrir porta [E]"
	for entry in _buttons:
		var prompt := entry.get("prompt") as Label3D
		if prompt != null:
			prompt.text = text
			prompt.visible = bool(entry.get("near", false))


func _on_button_area_entered(body: Node3D, index: int) -> void:
	if not body.is_in_group("player"):
		return
	if index >= 0 and index < _buttons.size():
		_buttons[index]["near"] = true
		_player = body
		_refresh_prompts()


func _on_button_area_exited(body: Node3D, index: int) -> void:
	if not body.is_in_group("player"):
		return
	if index >= 0 and index < _buttons.size():
		_buttons[index]["near"] = false
		if _player == body:
			_player = null
		_refresh_prompts()


func _player_camera() -> Camera3D:
	return InteractionAimScript.player_camera(_player)


## Millor botó mirat (índex) i el seu producte escalar; `index` és -1 si cap
## botó proper queda dins del con de mirada.
func _button_look(cam: Camera3D) -> Dictionary:
	if cam == null:
		return {"index": -1, "dot": -1.0}
	var forward := -cam.global_transform.basis.z
	var origin := cam.global_position
	var best := -1
	var best_dot := BUTTON_LOOK_DOT
	for i in range(_buttons.size()):
		if not bool(_buttons[i].get("near", false)):
			continue
		var root := _buttons[i].get("root") as Node3D
		if root == null or not is_instance_valid(root):
			continue
		var to_button := root.global_position - origin
		var d := to_button.length()
		if d < 0.05 or d > BUTTON_MAX_LOOK_DIST:
			continue
		var dot := forward.dot(to_button / d)
		if dot > best_dot:
			best_dot = dot
			best = i
	return {"index": best, "dot": best_dot if best >= 0 else -1.0}


func _best_looked_button() -> int:
	var info := _button_look(_player_camera())
	return int(info.get("index", -1))


## Puntuació per al gestor central: -1 si cap botó proper no es mira prou.
func interaction_score(cam: Camera3D) -> float:
	if _busy:
		return -1.0
	var info := _button_look(cam)
	return float(info.get("dot", -1.0))


## Executa la interacció (obre o tanca la porta) des del gestor central.
func interact() -> void:
	if _best_looked_button() >= 0:
		_toggle()


# --- Obertura i tancament -----------------------------------------------------

## Cert mentre la porta és oberta (o s'està acabant d'obrir).
func is_open() -> bool:
	return _open


func button_count() -> int:
	return _buttons.size()


func _player_in_doorway() -> bool:
	if _player == null or not is_instance_valid(_player) or _structure == null:
		return false
	var local := _structure.to_local(_player.global_position)
	return absf(local.x) <= width * 0.5 + 0.05 \
		and absf(local.z) <= 0.45 \
		and local.y < height + 0.5


func _toggle() -> void:
	if _busy:
		return
	if _open:
		if _player_in_doorway():
			_show_message("Allunya't de la porta per tancar-la.")
			return
		_open = false
		_play_door_sound(false)
		_refresh_indicators()
		_refresh_prompts()
		_busy = true
		# Durant el gir no hi ha d'haver cap col·lisió de fulla activa.
		_set_open_collision(false)
		var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.set_parallel(true)
		tw.tween_property(_hinge_left, "rotation:y", 0.0, OPEN_TIME)
		tw.tween_property(_hinge_right, "rotation:y", 0.0, OPEN_TIME)
		await tw.finished
		if not is_inside_tree():
			return
		_on_swing_finished()
		_busy = false
	else:
		_open = true
		_play_door_sound(true)
		if _col_shape != null:
			_col_shape.disabled = true
		_set_open_collision(false)
		_refresh_indicators()
		_refresh_prompts()
		_busy = true
		var target_left: float = open_angle
		var target_right: float = -open_angle
		var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.set_parallel(true)
		tw.tween_property(_hinge_left, "rotation:y", target_left, OPEN_TIME)
		tw.tween_property(_hinge_right, "rotation:y", target_right, OPEN_TIME)
		await tw.finished
		if is_inside_tree():
			_on_swing_finished()
			_busy = false


func _play_door_sound(opening: bool) -> void:
	if _audio == null:
		return
	var stream := AmbienceSoundLibraryScript.door_open_stream(true) if opening \
		else AmbienceSoundLibraryScript.door_close_stream(true)
	if stream == null:
		return
	_audio.stream = stream
	_audio.pitch_scale = randf_range(DOOR_SOUND_PITCH_MIN, DOOR_SOUND_PITCH_MAX)
	_audio.play()


func _show_message(text: String) -> void:
	if not is_inside_tree():
		return
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_subtitle"):
		hud.show_subtitle("", text, 3.0)

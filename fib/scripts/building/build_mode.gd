class_name BuildMode
extends Node
## Mode de construcció d'una zona. No atura el joc: el jugador camina i mira, i
## les mans serveixen per posar, moure, desar i desmuntar peces.
##
## S'hi entra amb `build_mode` a dins de la zona o des del carro d'eines
## (`BuildStation`), i s'hi surt igual, amb `pause` o en sortir de la zona. Les
## accions d'atacar, recarregar i llançar canvien de sentit mentre dura; per
## això el mode llegeix l'entrada abans que el jugador i el HUD.

enum Step { OFF, BROWSE, PLACE }

const MODAL := &"construccio"
const LAYER := 11
const GOOD := Color(0.35, 0.95, 0.55, 0.35)
const BAD := Color(1.0, 0.22, 0.16, 0.45)
const FRAME_COLOR := Color(0.95, 0.72, 0.25)
const FRAME_THICKNESS := 0.02
const MESSAGE_SECONDS := 3.0
## Accions que el mode es queda encara que no hi facin res.
const SWALLOWED: Array[StringName] = [
	&"attack", &"aim", &"block", &"reload", &"throw", &"interact",
	&"hotbar_1", &"hotbar_2", &"hotbar_3", &"hotbar_4", &"hotbar_5",
	&"hotbar_6", &"hotbar_7", &"hotbar_8", &"hotbar_9",
]

var zone: BuildZone
var step := Step.OFF
var snap := false
## Peça que s'està col·locant i, si ja existia, el seu `uid`.
var placing_id: StringName = &""
var moving_uid := 0
var target: BuildPiece

var _yaw := 0.0
## Fins que no es gira a mà, la peça nova mira cap al jugador.
var _turned := false
var _proposal := {}
var _reason := ""
var _ghost: Node3D
## Peces que es mouen juntes: `uid` -> transformació original.
var _group: Dictionary = {}
var _tints: Dictionary = {}
var _confirm_uid := 0
var _message := ""
var _message_left := 0.0
var _announced := false
var _overlay: BuildOverlay
var _screen: BuildScreen
var _frame: MeshInstance3D


func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.layer = LAYER
	add_child(layer)
	_overlay = BuildOverlay.new()
	_overlay.visible = false
	layer.add_child(_overlay)
	_screen = BuildScreen.new()
	_screen.visible = false
	_screen.piece_chosen.connect(_on_piece_chosen)
	_screen.closed.connect(_release_modal)
	layer.add_child(_screen)
	for ok in [true, false]:
		_tints[ok] = BuildPiece.tint_material(GOOD if ok else BAD)


func _exit_tree() -> void:
	if step != Step.OFF:
		GameState.build_mode = false
		GameState.pop_modal(MODAL)


func is_active() -> bool:
	return step != Step.OFF


# --- Entrar i sortir -----------------------------------------------------------

func can_enter() -> bool:
	var player := _player()
	return step == Step.OFF and player != null and not GameState.modal_open \
		and not GameState.is_dead() and not GameState.first_mission \
		and zone.contains(player.global_position)


func enter() -> bool:
	if not can_enter():
		return false
	step = Step.BROWSE
	GameState.build_mode = true
	_set_message("")
	_overlay.visible = true
	_show_viewmodel(false)
	_set_editing(true)
	_show_frame(true)
	return true


func leave() -> void:
	if step == Step.OFF:
		return
	cancel_placing()
	_set_target(null)
	step = Step.OFF
	GameState.build_mode = false
	_overlay.visible = false
	if _screen.visible:
		_screen.visible = false
		_release_modal()
	_show_viewmodel(true)
	_set_editing(false)
	_show_frame(false)
	SaveGame.request_autosave(0.5)


func _set_editing(on: bool) -> void:
	for piece in zone.pieces():
		(piece as BuildPiece).set_editing(on)


# --- Entrada -------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if step == Step.OFF and event.is_action_pressed("build_mode") and enter():
		get_viewport().set_input_as_handled()


## Abans que el jugador i el HUD: les mateixes tecles hi volen dir altres coses.
func _input(event: InputEvent) -> void:
	if step == Step.OFF or GameState.modal_open or get_tree().paused:
		return
	if handle_action(event):
		get_viewport().set_input_as_handled()


## Fa l'acció de l'esdeveniment. Retorna cert si el mode se'l queda.
func handle_action(event: InputEvent) -> bool:
	if event.is_action_pressed("build_mode"):
		leave()
	elif event.is_action_pressed("build_catalog"):
		open_catalog()
	elif event.is_action_pressed("build_rotate_left"):
		rotate_piece(-1)
	elif event.is_action_pressed("build_rotate_right"):
		rotate_piece(1)
	elif event.is_action_pressed("build_snap"):
		snap = not snap
	elif event.is_action_pressed("pause"):
		if step == Step.PLACE:
			cancel_placing()
		else:
			leave()
	elif step == Step.PLACE and (event.is_action_pressed("attack") or event.is_action_pressed("interact")):
		confirm()
	elif step == Step.PLACE and (event.is_action_pressed("block") or event.is_action_pressed("aim")):
		cancel_placing()
	elif step == Step.BROWSE and (event.is_action_pressed("attack") or event.is_action_pressed("interact")):
		grab(target)
	elif step == Step.BROWSE and event.is_action_pressed("reload"):
		scrap_target()
	elif step == Step.BROWSE and event.is_action_pressed("throw"):
		store_target()
	else:
		for action in SWALLOWED:
			if event.is_action(action):
				return true
		return false
	return true


func open_catalog() -> void:
	cancel_placing()
	GameState.push_modal(MODAL)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_overlay.visible = false
	_screen.open_for(zone)


func _release_modal() -> void:
	GameState.pop_modal(MODAL)
	_overlay.visible = step != Step.OFF
	if not GameState.modal_open:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_piece_chosen(id: StringName) -> void:
	_release_modal()
	begin(id)


# --- Fotograma a fotograma -------------------------------------------------------

func _process(delta: float) -> void:
	var player := _player()
	if player == null:
		return
	if step == Step.OFF:
		_announce(player)
		return
	if GameState.is_dead() or not zone.contains(player.global_position):
		leave()
		return
	if GameState.modal_open:
		return
	_message_left = maxf(0.0, _message_left - delta)
	if _message_left <= 0.0:
		_message = ""
		_confirm_uid = 0
	var cam := InteractionAim.player_camera(player)
	if cam != null:
		update_aim(cam.global_position, -cam.global_transform.basis.z, player.global_position)


## En entrar a la zona, el HUD diu un cop que s'hi pot construir.
func _announce(player: Node3D) -> void:
	var inside := zone.contains(player.global_position)
	if inside and not _announced and not GameState.modal_open:
		var hud := get_tree().get_first_node_in_group("hud")
		if hud != null and hud.has_method("show_feedback"):
			hud.show_feedback("AQUÍ POTS CONSTRUIR %s" % ControlBindings.glyph_bracketed(&"build_mode"))
	_announced = inside


## Recalcula què es mira o on va la peça. Punts i direccions del món.
func update_aim(eye: Vector3, look: Vector3, player: Vector3) -> void:
	var origin := zone.to_local(eye)
	var direction := (zone.global_transform.basis.inverse() * look).normalized()
	if step == Step.BROWSE:
		_set_target(BuildPlacer.pick(zone, origin, direction))
		_overlay.show_browse(zone, target, _message)
		return
	if not _turned:
		_yaw = _facing_yaw()
	var ignore := _group.keys()
	_proposal = BuildPlacer.propose(zone, placing_id, origin, direction, _yaw, snap, ignore)
	_reason = BuildPlacer.problem(zone, placing_id, _proposal["xform"], _proposal["support"],
		zone.to_local(player), ignore)
	if moving_uid == 0 and _reason.is_empty():
		_reason = zone.build_blocker(placing_id)
	_move_preview(zone.to_local(player))
	_overlay.show_placing(zone, placing_id, moving_uid != 0, _reason, snap)


func _move_preview(player: Vector3) -> void:
	if moving_uid == 0:
		_ghost.transform = _proposal["xform"]
		_tint(_ghost, _reason.is_empty())
		return
	var delta: Transform3D = (_proposal["xform"] as Transform3D) * (_group[moving_uid] as Transform3D).affine_inverse()
	for uid in _group:
		var piece := zone.piece(uid)
		piece.transform = delta * (_group[uid] as Transform3D)
		if uid != moving_uid and _reason.is_empty():
			_reason = BuildPlacer.problem(zone, piece.id, piece.transform, 0, player, _group.keys())
	for uid in _group:
		_tint(zone.piece(uid), _reason.is_empty())


# --- Accions ---------------------------------------------------------------------

## Comença a col·locar una peça nova.
func begin(id: StringName) -> void:
	cancel_placing()
	_set_target(null)
	placing_id = id
	_turned = false
	_yaw = _facing_yaw()
	_ghost = Node3D.new()
	_ghost.name = "Fantasma"
	BuildCatalog.spawn(id, _ghost)
	for loot in _ghost.find_children("*", "LootContainer", true, false):
		loot.free()
	zone.add_child(_ghost)
	step = Step.PLACE


## Agafa una peça que ja hi és, amb tot el que té a sobre.
func grab(piece: BuildPiece) -> void:
	if piece == null:
		return
	_set_target(null)
	placing_id = piece.id
	moving_uid = piece.uid
	_turned = true
	_yaw = piece.rotation.y
	_group = {piece.uid: piece.transform}
	for uid in GameState.building.dependents(zone.id, piece.uid):
		_group[uid] = zone.piece(uid).transform
	for uid in _group:
		zone.piece(uid).set_collision_enabled(false)
	step = Step.PLACE


func rotate_piece(direction: int) -> void:
	if step == Step.PLACE:
		_turned = true
		_yaw = wrapf(_yaw + direction * BuildPlacer.YAW_STEP, -PI, PI)


func confirm() -> void:
	if step != Step.PLACE or _proposal.is_empty():
		return
	if not _reason.is_empty():
		_sound(&"error")
		return
	_sound(&"click")
	if moving_uid != 0:
		var uid := moving_uid
		var place := _proposal
		_end_placing()
		zone.move(uid, place["xform"], place["support"])
		return
	var piece := zone.build(placing_id, _proposal["xform"], _proposal["support"])
	if piece == null:
		return
	piece.set_editing(true)
	var blocker := zone.build_blocker(placing_id)
	if not blocker.is_empty():
		cancel_placing()
		_set_message(blocker)


## Deixa la peça: la nova desapareix i la que es movia torna on era.
func cancel_placing() -> void:
	if step == Step.PLACE:
		_end_placing()


func _end_placing() -> void:
	for uid in _group:
		var piece := zone.piece(uid)
		piece.transform = _group[uid]
		piece.set_collision_enabled(true)
		_tint(piece, true, true)
	_group.clear()
	if _ghost != null:
		_ghost.queue_free()
		_ghost = null
	moving_uid = 0
	placing_id = &""
	_proposal = {}
	step = Step.BROWSE


func store_target() -> void:
	if target == null or _blocked(target.uid):
		return
	var piece_name := String(BuildCatalog.entry(target.id)["name"])
	var uid := target.uid
	_set_target(null)
	zone.store(uid)
	_sound(&"click")
	_set_message("Al magatzem: %s" % piece_name)


## Desmuntar no es pot desfer: s'ha de prémer dues vegades.
func scrap_target() -> void:
	if target == null or _blocked(target.uid):
		return
	if _confirm_uid != target.uid:
		_set_message("Torna a prémer %s per desmuntar" % ControlBindings.glyph_bracketed(&"reload"))
		_confirm_uid = target.uid
		return
	var uid := target.uid
	_set_target(null)
	var refund := zone.scrap(uid)
	_sound(&"click")
	_set_message("Recuperat: %s" % BuildCosts.describe(refund))


func _blocked(uid: int) -> bool:
	var blocker := zone.removal_blocker(uid)
	if blocker.is_empty():
		return false
	_sound(&"error")
	_set_message(blocker)
	return true


# --- Auxiliars -------------------------------------------------------------------

func _set_target(piece: BuildPiece) -> void:
	if piece == target:
		return
	if target != null and is_instance_valid(target):
		target.set_highlighted(false)
	target = piece
	if _confirm_uid != 0:
		_set_message("")
	if target != null:
		target.set_highlighted(true)


func _set_message(text: String) -> void:
	_message = text
	_message_left = MESSAGE_SECONDS if not text.is_empty() else 0.0
	_confirm_uid = 0


func _tint(root: Node, ok: bool, clear := false) -> void:
	for mesh in root.find_children("*", "MeshInstance3D", true, false):
		(mesh as MeshInstance3D).material_overlay = null if clear else _tints[ok]


## La peça nova mira cap al jugador, a angles rectes amb la sala.
func _facing_yaw() -> float:
	var player := _player()
	if player == null:
		return 0.0
	return snappedf(player.global_rotation.y - zone.global_rotation.y, PI * 0.5)


func _player() -> Node3D:
	return get_tree().get_first_node_in_group("player") as Node3D


func _show_viewmodel(on: bool) -> void:
	var player := _player()
	if player != null and player.has_method("set_viewmodel_visible"):
		player.set_viewmodel_visible(on)


func _sound(kind: StringName) -> void:
	var director := get_node_or_null("/root/AudioDirector")
	if director != null and director.has_method("play_ui"):
		director.call("play_ui", kind, 0.0)


## Vora daurada a terra i al sostre mentre es construeix.
func _show_frame(on: bool) -> void:
	if _frame == null and on:
		_frame = _build_frame()
		zone.add_child(_frame)
	if _frame != null:
		_frame.visible = on


func _build_frame() -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var t := FRAME_THICKNESS
	for y in [t * 0.5 + 0.006, zone.size.y - t]:
		for side in [-1.0, 1.0]:
			for along_x in [true, false]:
				var bar := BoxMesh.new()
				bar.size = Vector3(zone.size.x - t * 4.0, t, t) if along_x else Vector3(t, t, zone.size.z - t * 6.0)
				var pos := Vector3(0.0, y, side * (zone.size.z * 0.5 - t)) if along_x \
					else Vector3(side * (zone.size.x * 0.5 - t), y, 0.0)
				st.append_from(bar, 0, Transform3D(Basis(), pos))
	var frame := MeshInstance3D.new()
	frame.name = "VoraZona"
	frame.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = FRAME_COLOR
	frame.material_override = mat
	frame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return frame

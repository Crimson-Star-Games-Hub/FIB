class_name LockPickScreen
extends Control
## Pantalla del minijoc de forçar panys. El món no s'atura: si algú et pega,
## es deixa córrer. Les regles són a `LockPickPuzzle` i el dibuix a `LockPickView`.

## `opened` diu si el pany ha cedit.
signal finished(opened: bool)

const SFX := "res://assets/Production/500-game-sound-effects/11_doors_locks/"
const SOUNDS := {
	LockPickPuzzle.Result.SET: SFX + "lock_48kHz_16bit_0.28s_02_s56.wav",
	LockPickPuzzle.Result.SLIPPED: SFX + "latch_48kHz_16bit_0.26s_01_s14.wav",
	LockPickPuzzle.Result.OVERSET: SFX + "lock_48kHz_16bit_0.37s_01_s56.wav",
	LockPickPuzzle.Result.BROKEN: SFX + "keyhole_lockbox_remove_48kHz_16bit_0.75s_01_s32.wav",
	LockPickPuzzle.Result.OPENED: SFX + "unlock_48kHz_16bit_0.74s_01_s50.wav",
}
const START_SOUND := SFX + "keyhole_lockbox_insert_48kHz_16bit_0.86s_01_s32.wav"
const VOLUME_DB := -6.0
## Una ganzúa que es trenca se sent a la vora.
const BREAK_NOISE := 7.0
## Temps per veure com acaba abans de tancar.
const END_TIME := 0.8

const HINT_START := "Palpa els pitons: només n'hi ha un que frega."
const TEXT := {
	LockPickPuzzle.Result.SET: "Clic. Aquest ja aguanta: busca el següent.",
	LockPickPuzzle.Result.SLIPPED: "Ha tornat a baixar.",
	LockPickPuzzle.Result.OVERSET: "Massa amunt! El darrer pitó que havies fixat ha caigut.",
	LockPickPuzzle.Result.OPENED: "El bombí gira. És obert.",
}

var puzzle: LockPickPuzzle = null

var _view: LockPickView
var _level: Label
var _status: Label
var _count: Label
var _picks: Label
var _keys: Label
var _wear: ProgressBar
var _audio: AudioStreamPlayer
## Fals fins que el jugador deixa anar el botó amb què ha arribat aquí.
var _armed := false
var _ending := false
var _success := false
var _end_left := 0.0


func _init() -> void:
	name = "ForcarPany"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()


func _ready() -> void:
	GameState.damaged.connect(_on_damaged)


func open_for(lock: DoorLock) -> void:
	puzzle = LockPickPuzzle.new(lock.minimum, GameState.get_attribute(Attribute.MECANICA))
	_view.puzzle = puzzle
	_view.opening = 0.0
	_armed = false
	_ending = false
	_success = false
	_level.text = "Pany de Mecànica %d · la teva: %d" % [
		lock.minimum, GameState.get_attribute(Attribute.MECANICA)]
	_status.text = HINT_START
	_keys.text = "[%s] [%s] o ratolí: triar pitó   ·   mantén [%s] o clic: aixecar-lo   ·   [%s]: deixar-ho" % [
		_key(&"move_left"), _key(&"move_right"), _key(&"move_forward"), _key(&"pause")]
	visible = true
	_play(START_SOUND)
	_refresh()


func _process(delta: float) -> void:
	if not visible:
		return
	if _ending:
		_finish_when_ready(delta)
		return
	if Input.is_action_just_pressed("pause") or Input.is_action_just_pressed("ui_cancel"):
		_end(false, 0.0)
		return
	if Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("ui_left"):
		puzzle.move_to(puzzle.current - 1)
	if Input.is_action_just_pressed("move_right") or Input.is_action_just_pressed("ui_right"):
		puzzle.move_to(puzzle.current + 1)
	var push := _is_pushing()
	_armed = _armed or not push
	advance(delta, push and _armed)


func _is_pushing() -> bool:
	return Input.is_action_pressed("move_forward") or Input.is_action_pressed("ui_up") \
		or Input.is_action_pressed("attack")


## Un pas del minijoc.
func advance(delta: float, push: bool) -> void:
	var result := puzzle.tick(delta, push)
	if puzzle.lifting:
		if puzzle.current != puzzle.binding():
			_status.text = "Puja solt: no és aquest."
		elif puzzle.is_aligned(puzzle.current):
			_status.text = "Frega... ara! Deixa'l anar."
		else:
			_status.text = "Frega: és aquest. A poc a poc."
	if TEXT.has(result):
		_status.text = TEXT[result]
	if SOUNDS.has(result):
		_play(SOUNDS[result])
	match result:
		LockPickPuzzle.Result.BROKEN:
			_break_pick()
		LockPickPuzzle.Result.OPENED:
			_end(true, END_TIME)
	_refresh()


func _break_pick() -> void:
	GameState.remove_item(DoorLock.PICK_ITEM)
	NoiseEvents.emit_from(get_tree().get_first_node_in_group("player") as CollisionObject3D, BREAK_NOISE)
	if GameState.has_item(DoorLock.PICK_ITEM):
		puzzle.replace_pick()
		_armed = false
		_status.text = "S'ha trencat la ganzúa. En poses una altra i tornes a començar."
	else:
		_status.text = "S'ha trencat l'última ganzúa."
		_end(false, END_TIME)


func _on_damaged(_amount: float, _type: StringName) -> void:
	if visible and not _success:
		_end(false, 0.0)
		_close()


func _end(success: bool, wait: float) -> void:
	_ending = true
	_success = success
	_end_left = wait


## Espera que el jugador deixi anar el botó: si no, dispararia en tancar.
func _finish_when_ready(delta: float) -> void:
	_end_left -= delta
	if _success:
		_view.opening = clampf(1.0 - _end_left / END_TIME, 0.0, 1.0)
		_view.queue_redraw()
	if _end_left <= 0.0 and not _is_pushing():
		_close()


func _close() -> void:
	visible = false
	finished.emit(_success)


func _refresh() -> void:
	_count.text = "Pitons fixats: %d de %d" % [puzzle.fixed_count(), puzzle.cuts.size()]
	var inventory: Inventory = GameState.inventory
	_picks.text = "Ganzúes: %d" % inventory.count_of(DoorLock.PICK_ITEM)
	_wear.value = 100.0 * (1.0 - clampf(puzzle.wear, 0.0, 1.0))
	_view.queue_redraw()


func _key(action: StringName) -> String:
	return ControlBindings.binding_text(action)


func _play(path: String) -> void:
	_audio.stream = AmbienceSoundLibrary.stream_for_path(path)
	if _audio.is_inside_tree():
		_audio.play()


func _build_ui() -> void:
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.0, 0.0, 0.0, 0.55)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", MenuStyle.panel_style())
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	column.add_child(_centered("FORÇAR EL PANY", 28, MenuStyle.GOLD))
	_level = _centered("", 16, MenuStyle.TEXT_MUTED)
	column.add_child(_level)
	_view = LockPickView.new()
	column.add_child(_view)
	_status = _centered("", 20, MenuStyle.BRIGHT)
	column.add_child(_status)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 26)
	column.add_child(row)
	_count = MenuStyle.label("", 16, MenuStyle.TEXT)
	row.add_child(_count)
	_picks = MenuStyle.label("", 16, MenuStyle.TEXT)
	row.add_child(_picks)
	row.add_child(MenuStyle.label("Estat de la ganzúa", 16, MenuStyle.TEXT))
	_wear = MenuStyle.bar(Vector2(150, 12), MenuStyle.GOLD)
	_wear.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_wear)
	column.add_child(MenuStyle.separator())
	_keys = _centered("", 15, MenuStyle.TEXT_MUTED)
	column.add_child(_keys)
	_audio = AudioStreamPlayer.new()
	_audio.bus = &"SFX"
	_audio.volume_db = VOLUME_DB
	add_child(_audio)


func _centered(text: String, font_size: int, color: Color) -> Label:
	var label := MenuStyle.label(text, font_size, color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label

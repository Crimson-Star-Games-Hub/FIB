class_name DialogueScreen
extends Control
## Pantalla de diàleg, a la part de baix, amb la càmera a qui parla
## (`DialogueCamera`).
##
## Mostra el nom de l'NPC, el text del diàleg i les respostes disponibles
## (numerades 1..9). Seleccionable amb el ratolí o amb les tecles
## corresponents. Es commuta automàticament quan el DialogueManager inicia
## o tanca un diàleg.

signal closed

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const INK := Color(0.04, 0.04, 0.05)
const PANEL_BG := Color(0.035, 0.033, 0.032, 0.9)
const PANEL_WIDTH := 980.0
const BOTTOM_MARGIN := 44.0
## Quant puja el panell en obrir-se.
const SLIDE := 26.0
const TEXT_SOFT := Color(0.9, 0.85, 0.75)
## To més fred i apagat per als paràgrafs de narració (no els diu cap NPC).
const NARRATION_TEXT := Color(0.78, 0.77, 0.72)
const NARRATION_LABEL := "NARRACIÓ"
const CHOICE_HOVER := Color(0.22, 0.18, 0.09, 0.95)
## Colors BBCode del requisit d'un speech check segons si es superarà o no.
const CHECK_PASS_BBCODE := "#7de28f"
const CHECK_FAIL_BBCODE := "#ff6b64"
## Els mateixos amb el mode daltonisme: blau i taronja, que no es confonen.
const CHECK_PASS_CB := "#6db8ff"
const CHECK_FAIL_CB := "#ffa53d"
## La marca diu el resultat encara que no es distingeixi cap color.
const CHECK_PASS_MARK := "✓"
const CHECK_FAIL_MARK := "✗"

# Velocitat del revelat del text (caràcters per segon) i pauses dramàtiques
# que s'apliquen després de cada signe de puntuació.
const TYPE_CHARS_PER_SECOND := 45.0
const PAUSE_COMMA := 0.07
const PAUSE_STOP := 0.20
const PAUSE_DASH := 0.12
const PAUSE_NEWLINE := 0.16
## Volum de la veu dels NPCs respecte del bus Master.
const VOICE_VOLUME_DB := -2.0
## Auto-avanç opcional: espera abans d'avançar un paràgraf únic.
const AUTO_ADVANCE_BASE_DELAY := 0.9
const AUTO_ADVANCE_PER_CHAR := 0.012
const AUTO_ADVANCE_MAX_DELAY := 4.5

var _dim: TextureRect
var _shot: DialogueCamera
var _panel: PanelContainer
var _name_label: Label
var _name_separator: HSeparator
var _text_label: Label
var _choices_box: VBoxContainer
var _choice_buttons: Array = []
var _hint_label: Label
var _continue_indicator: Label
## Reproductor 2D de la línia de veu actual (àudios de `VoiceLines`).
var _voice: AudioStreamPlayer

var _current_choices: Array = []
var _dialogue_name := ""
## Mode de decisió externa (converses ambientals): la pantalla mostra només
## les opcions i retorna l'índex triat al director, sense passar pel
## DialogueManager ni mostrar cap text de narrador.
var _external_callback: Callable = Callable()
var _external_check_source: Node = null
var _external_seq := 0
var _choices_built := false
var _open_tween: Tween
var _choices_tween: Tween
var _history: Array[String] = []
var _seen_nodes: Dictionary = {}
var _history_overlay: Control
var _history_text: RichTextLabel
var _history_visible := false

# Estat de l'animació de màquina d'escriure.
var _typing := false
var _type_text := ""
var _type_progress := 0.0
var _shown_chars := 0
var _pause_timer := 0.0
var _auto_advance_timer := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()
	_build_history()
	_shot = DialogueCamera.new()
	add_child(_shot)
	_build_voice_player()
	var dm := _dialogue_manager()
	if dm != null:
		dm.dialogue_started.connect(_on_dialogue_started)
		dm.dialogue_updated.connect(_on_dialogue_updated)
		dm.dialogue_ended.connect(_on_dialogue_ended)


## Revelat progressiu del text: avança els caràcters visibles i fa petites
## pauses després de comes, punts i guions perquè el diàleg soni més natural.
func _process(delta: float) -> void:
	if visible and _auto_advance_timer > 0.0 and not _history_visible:
		_auto_advance_timer -= delta
		if _auto_advance_timer <= 0.0:
			_auto_advance_timer = 0.0
			if not _typing and _choices_built and _can_auto_advance():
				_select_choice(0)
				return
	if not _typing:
		return
	if _pause_timer > 0.0:
		_pause_timer -= delta
		if _pause_timer > 0.0:
			return
		_pause_timer = 0.0
	var total := _type_text.length()
	_type_progress = minf(
		_type_progress + TYPE_CHARS_PER_SECOND * GameSettings.dialogue_speed * delta,
		float(total)
	)
	var shown := int(_type_progress)
	if shown != _shown_chars:
		_shown_chars = shown
		_text_label.visible_characters = shown
		_pause_timer = _pause_after(_type_text.substr(maxi(shown - 1, 0), 1))
	if shown >= total:
		_finish_typewriter()


## Un clic mentre s'escriu completa el text d'immediat (saltar l'animació).
func _input(event: InputEvent) -> void:
	if not visible:
		return
	if _history_visible:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_auto_advance_timer = 0.0
		if _typing:
			_finish_typewriter()
			_stop_voice()
			get_viewport().set_input_as_handled()
			return
		if _has_advance() or _is_continue_choice_available():
			_select_choice(0)
			get_viewport().set_input_as_handled()


func _has_advance() -> bool:
	for c in _current_choices:
		if c is Dictionary and bool(c.get("advance", false)):
			return true
	return false

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_L:
			_auto_advance_timer = 0.0
			_toggle_history()
			get_viewport().set_input_as_handled()
			return
		if _history_visible:
			return
		# El diàleg no es pot tancar amb Esc: cal triar una resposta o
		# avançar els paràgrafs per sortir-ne.
		# Mentre s'escriu, qualsevol tecla completa el text sense triar res.
		_auto_advance_timer = 0.0
		if _typing:
			_finish_typewriter()
			_stop_voice()
			get_viewport().set_input_as_handled()
			return
		# Avanç de paràgraf pendent.
		if (_has_advance() or _is_continue_choice_available()) \
				and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER):
			_select_choice(0)
			get_viewport().set_input_as_handled()
			return
		# Tecles 1..9 seleccionen la resposta corresponent.
		var idx := _key_to_choice(event.keycode)
		if idx >= 0 and idx < _current_choices.size():
			_select_choice(idx)
			get_viewport().set_input_as_handled()


func _key_to_choice(keycode: int) -> int:
	if keycode >= KEY_1 and keycode <= KEY_9:
		return keycode - KEY_1
	return -1


# --- Construcció de la interfície -------------------------------------------

func _build_ui() -> void:
	# Ombra que puja des de baix: el personatge es continua veient sencer.
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	ramp.colors = PackedColorArray([Color(INK, 0.0), Color(INK, 0.28), Color(INK, 0.88)])
	var shade := GradientTexture2D.new()
	shade.gradient = ramp
	shade.fill_to = Vector2(0, 1)
	_dim = TextureRect.new()
	_dim.texture = shade
	_dim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_dim)

	# Panell a la part de baix; creix cap amunt segons el text i les respostes.
	_panel = PanelContainer.new()
	_panel.anchor_left = 0.5
	_panel.anchor_right = 0.5
	_panel.anchor_top = 1.0
	_panel.anchor_bottom = 1.0
	_panel.offset_left = -PANEL_WIDTH * 0.5
	_panel.offset_right = PANEL_WIDTH * 0.5
	_panel.offset_top = -BOTTOM_MARGIN
	_panel.offset_bottom = -BOTTOM_MARGIN
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.add_theme_stylebox_override("panel", MenuStyle.box(
		PANEL_BG, GOLD_DIM, 1, MenuStyle.PANEL_CUT, Vector2(28, 18)))
	add_child(_panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	_panel.add_child(root)

	# Capçalera: nom de l'NPC.
	_name_label = MenuStyle.label("—", 26, GOLD)
	root.add_child(_name_label)
	_name_separator = MenuStyle.separator()
	_name_separator.resized.connect(_on_name_separator_resized)
	root.add_child(_name_separator)

	# Text del diàleg.
	_text_label = MenuStyle.label("", 20, TEXT_SOFT)
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.custom_minimum_size = Vector2(PANEL_WIDTH - 60.0, 0)
	root.add_child(_text_label)

	root.add_child(MenuStyle.separator())

	# Respostes.
	_choices_box = VBoxContainer.new()
	_choices_box.add_theme_constant_override("separation", 6)
	root.add_child(_choices_box)

	root.add_child(MenuStyle.spacer(4))

	# Indicador clar de continuació o final del diàleg.
	_continue_indicator = MenuStyle.label("", 15, GOLD)
	_continue_indicator.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_continue_indicator.visible = false
	root.add_child(_continue_indicator)

	# Pista de controls.
	_hint_label = MenuStyle.label("[1-9] triar", 13, GOLD_DIM)
	root.add_child(_hint_label)


func _build_history() -> void:
	_history_overlay = Control.new()
	_history_overlay.name = "Historial"
	_history_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_history_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_history_overlay.visible = false
	add_child(_history_overlay)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_history_overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_history_overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(760, 440)
	panel.add_theme_stylebox_override("panel", MenuStyle.panel_style())
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(MenuStyle.label("HISTORIAL DE LA CONVERSA", 22, GOLD))
	box.add_child(HSeparator.new())
	_history_text = RichTextLabel.new()
	_history_text.bbcode_enabled = false
	_history_text.scroll_active = true
	_history_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_history_text.custom_minimum_size = Vector2(700, 320)
	_history_text.add_theme_font_size_override("normal_font_size", 16)
	_history_text.add_theme_color_override("default_color", TEXT_SOFT)
	box.add_child(_history_text)
	var close := Button.new()
	close.text = "TANCAR  [L]"
	MenuStyle.style_button(close, 15)
	close.pressed.connect(_toggle_history)
	box.add_child(close)


func _toggle_history() -> void:
	if _history_overlay == null:
		return
	_auto_advance_timer = 0.0
	_history_visible = not _history_overlay.visible
	_history_overlay.visible = _history_visible
	if _history_visible:
		_update_history_text()
		_history_text.scroll_to_line(maxi(0, _history.size() * 2 - 1))


func _update_history_text() -> void:
	if _history_text == null:
		return
	var lines: Array[String] = []
	for line in _history:
		lines.append(line)
	_history_text.text = "\n\n".join(PackedStringArray(lines))


# --- Gestió del diàleg -------------------------------------------------------

func _on_dialogue_started(npc_id: StringName, npc_name: String) -> void:
	_external_callback = Callable()
	_external_check_source = null
	_dialogue_name = npc_name
	_name_label.text = npc_name.to_upper()
	_name_label.add_theme_color_override("font_color", GOLD)
	_text_label.add_theme_color_override("font_color", TEXT_SOFT)
	_history.clear()
	# Cada diàleg comença de zero: totes les línies poden tornar a sonar un cop.
	VoiceLines.begin_session()
	GameState.push_modal(&"dialogue")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_shot.frame_speaker(npc_id, npc_name)
	visible = true
	_play_open_animation()
	# Baixa una mica la música de fons mentre dura el diàleg.
	var radio := _radio()
	if radio != null and radio.has_method("set_dialogue_active"):
		radio.set_dialogue_active(true)
	# El node inicial s'actualitza via dialogue_updated (emet per start_dialogue).


func _on_dialogue_updated(node: Dictionary, available: Array) -> void:
	if not visible:
		return
	_current_choices = available
	_choices_built = false
	_clear_choices()
	# Cada paràgraf pot canviar de veu: l'NPC, un altre personatge o narració.
	var narration := bool(node.get("narration", false))
	var speaker := String(node.get("speaker", ""))
	if narration:
		_name_label.text = NARRATION_LABEL
		_name_label.add_theme_color_override("font_color", GOLD_DIM)
		_text_label.add_theme_color_override("font_color", NARRATION_TEXT)
	else:
		_name_label.text = (speaker if speaker != "" else _dialogue_name).to_upper()
		_name_label.add_theme_color_override("font_color", GOLD)
		_text_label.add_theme_color_override("font_color", TEXT_SOFT)
	# Les respostes es creen de seguida (invisibles) perquè el panell no canviï
	# de mida quan acabi el text; es revelen en acabar el revelat.
	_build_choice_buttons(available)
	var text := String(node.get("text", ""))
	var npc_id := StringName(String(node.get("npc_id", "")))
	var node_id := String(node.get("node_id", ""))
	var paragraph := int(node.get("paragraph_index", 0))
	var key := "%s/%s/%d" % [String(npc_id), node_id, paragraph]
	var seen := _seen_nodes.has(key)
	_seen_nodes[key] = true
	if not text.is_empty():
		_history.append("%s: %s" % [_name_label.text, text])
		if _history_visible:
			_update_history_text()
	var instant := seen and GameSettings.dialogue_skip_seen
	_auto_advance_timer = 0.0
	_continue_indicator.visible = false
	_hint_label.text = "[L] historial   ·   [clic o qualsevol tecla] saltar text"
	_start_typewriter(text, instant)
	if not instant:
		_play_voice_line(node)


func _on_dialogue_ended() -> void:
	_stop_voice()
	VoiceLines.begin_session()
	_typing = false
	_pause_timer = 0.0
	_auto_advance_timer = 0.0
	_external_callback = Callable()
	_external_check_source = null
	_choices_built = false
	_clear_choices()
	_history_visible = false
	if _history_overlay != null:
		_history_overlay.visible = false
	_shot.release()
	visible = false
	GameState.pop_modal(&"dialogue")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	# Restaura el volum de la música.
	var radio := _radio()
	if radio != null and radio.has_method("set_dialogue_active"):
		radio.set_dialogue_active(false)
	closed.emit()


## Mostra una caixa de **decisió externa** (conversa ambiental): només les
## opcions, amb el nom de qui acaba de parlar i el seu text si n'hi ha. En triar
## una opció es tanca la caixa i es crida `callback(index)`.
func show_external_choices(speaker: String, text: String, available: Array,
		callback: Callable, check_source: Node = null) -> void:
	if visible:
		_on_dialogue_ended()
	_external_callback = callback
	_external_check_source = check_source
	_dialogue_name = speaker
	_history.clear()
	GameState.push_modal(&"dialogue")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_shot.frame_speaker(&"", speaker)
	visible = true
	_play_open_animation()
	var radio := _radio()
	if radio != null and radio.has_method("set_dialogue_active"):
		radio.set_dialogue_active(true)
	_external_seq += 1
	_on_dialogue_updated({
		"text": text,
		"speaker": speaker,
		"narration": false,
		"npc_voice": false,
		"npc_id": "",
		"node_id": "externa_%d" % _external_seq,
		"paragraph_index": 0,
	}, available)


## Tanca la caixa de decisió externa sense executar cap callback.
func hide_external_choices() -> void:
	if not visible or not _external_callback.is_valid():
		return
	_on_dialogue_ended()


# --- Veu dels NPCs -----------------------------------------------------------

## Crea el reproductor de veu. És 2D perquè el diàleg és modal: el que importa
## és què diu l'NPC, no d'on ve.
func _build_voice_player() -> void:
	_voice = AudioStreamPlayer.new()
	_voice.name = "VoicePlayer"
	_voice.bus = &"Voice"
	_voice.volume_db = VOICE_VOLUME_DB
	add_child(_voice)


## Reprodueix el doblatge del paràgraf actual, si en té. Sense doblatge no
## passa res: el diàleg continua funcionant només amb text.
##
## Dins d'un mateix diàleg cada línia sona **una sola vegada**: si el diàleg
## torna a passar per un node ja visitat, el text es torna a mostrar però la
## veu no es repeteix. En tancar i tornar a obrir el diàleg, es reseteja.
func _play_voice_line(node: Dictionary) -> void:
	_stop_voice()
	if _voice == null:
		return
	var npc_id := StringName(String(node.get("npc_id", "")))
	var node_id := String(node.get("node_id", ""))
	if npc_id == &"" or node_id == "":
		return
	# La narració i les línies d'un altre personatge no tenen veu de l'NPC.
	if bool(node.get("narration", false)):
		return
	if not bool(node.get("npc_voice", true)):
		return
	var paragraph := int(node.get("paragraph_index", 0))
	var stream := VoiceLines.stream_for(npc_id, node_id, paragraph)
	if stream == null:
		return
	if not VoiceLines.claim(VoiceLines.key_for(npc_id, node_id, paragraph)):
		return
	_voice.stream = stream
	_voice.play()
	VoiceMouth.follow(_voice)


## Atura la veu: en saltar el text, en tancar el diàleg i en passar de paràgraf.
func _stop_voice() -> void:
	if _voice != null and _voice.playing:
		_voice.stop()


# --- Animacions ---------------------------------------------------------------

## Entrada: el fons s'enfosqueix, el panell puja una mica i el filet daurat sota el nom es dibuixa d'esquerra a dreta.
func _play_open_animation() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	_dim.modulate.a = 0.0
	_panel.modulate.a = 0.0
	_panel.offset_bottom = -BOTTOM_MARGIN + SLIDE
	_name_separator.scale.x = 0.0
	_open_tween = create_tween().set_parallel(true)
	_open_tween.tween_property(_dim, "modulate:a", 1.0, 0.16)
	_open_tween.tween_property(_panel, "modulate:a", 1.0, 0.16)
	_open_tween.tween_property(_panel, "offset_bottom", -BOTTOM_MARGIN, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_open_tween.tween_property(_name_separator, "scale:x", 1.0, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Inicia el revelat progressiu del text des de zero. Amb `instant` (text ja
## llegit) mostra tot el text i les respostes de seguida.
func _start_typewriter(text: String, instant := false) -> void:
	_type_text = text
	_text_label.text = text
	_text_label.visible_characters = 0
	_type_progress = 0.0
	_shown_chars = 0
	_pause_timer = 0.0
	_typing = text.length() > 0 and not instant
	if not _typing:
		_finish_typewriter()


## Mostra tot el text i fa aparèixer les respostes (amb un fade esglaonat).
func _finish_typewriter() -> void:
	if not _typing and _choices_built:
		return
	_typing = false
	_pause_timer = 0.0
	_text_label.visible_characters = -1
	if not _choices_built:
		_choices_built = true
		_reveal_choices()
	_arm_auto_advance()


## Activa el temporitzador d'auto-avanç si l'opció està encesa i només hi ha
## una opció de continuar (sense tria real).
func _arm_auto_advance() -> void:
	_auto_advance_timer = 0.0
	if not _can_auto_advance():
		return
	_auto_advance_timer = minf(
		AUTO_ADVANCE_MAX_DELAY,
		AUTO_ADVANCE_BASE_DELAY + float(_type_text.length()) * AUTO_ADVANCE_PER_CHAR
	)


func _can_auto_advance() -> bool:
	if not GameSettings.dialogue_auto_advance or _history_visible:
		return false
	if _current_choices.size() != 1:
		return false
	var choice: Variant = _current_choices[0]
	if not (choice is Dictionary):
		return false
	var c := choice as Dictionary
	if bool(c.get("advance", false)):
		return true
	return String(c.get("label", "")).begins_with("Continuar")


## Cert si l'única opció disponible és una de continuar/avançar o tancar el diàleg.
func _is_continue_choice_available() -> bool:
	if _current_choices.size() != 1:
		return false
	var choice: Variant = _current_choices[0]
	if not (choice is Dictionary):
		return false
	var c := choice as Dictionary
	if bool(c.get("advance", false)):
		return true
	return String(c.get("label", "")).begins_with("Continuar")


## Cert si triar aquesta opció tanca el diàleg (sense següent node ni acció
## que obri un altre flux).
func _choice_ends_dialogue(choice: Dictionary) -> bool:
	var action := String(choice.get("action", ""))
	if action != "":
		return action in ["end", "combat", "epilogue", "leave_house"]
	var next: Variant = choice.get(
		"next_success", choice.get("success_next", choice.get("next", null))
	)
	return next == null or String(next).is_empty()


## Retorna la pausa (en segons) que s'ha de fer després d'un caràcter.
func _pause_after(ch: String) -> float:
	match ch:
		",", ";", ":":
			return PAUSE_COMMA
		".", "!", "?", "…":
			return PAUSE_STOP
		"—", "–":
			return PAUSE_DASH
		"\n":
			return PAUSE_NEWLINE
	return 0.0


func _select_choice(index: int) -> void:
	_auto_advance_timer = 0.0
	if _external_callback.is_valid():
		if index < 0 or index >= _current_choices.size():
			return
		var callback := _external_callback
		_external_callback = Callable()
		_on_dialogue_ended()
		callback.call(index)
		return
	var dm := _dialogue_manager()
	if dm != null:
		dm.select_choice(index)


func _clear_choices() -> void:
	if _choices_tween != null and _choices_tween.is_valid():
		_choices_tween.kill()
	for child in _choices_box.get_children():
		_choices_box.remove_child(child)
		child.queue_free()
	_choice_buttons.clear()


func _build_choice_buttons(available: Array) -> void:
	var dm: Node = _external_check_source if _external_check_source != null else _dialogue_manager()
	for i in range(available.size()):
		var c: Dictionary = available[i]
		var label_text: String = String(c.get("label", "…"))
		var check: Variant = dm.choice_check(c) if dm != null else null
		var btn := choice_button(i + 1, label_text, dm.will_pass_check(check) if check != null else null)
		var idx := i
		btn.pressed.connect(_select_choice.bind(idx))
		# Invisibles fins que el text acabi de revelar-se.
		btn.modulate.a = 0.0
		btn.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_choices_box.add_child(btn)
		_choice_buttons.append(btn)


## Botó d'una resposta. `passes`: si se'n superarà el control, o null si no en té cap.
static func choice_button(number: int, text: String, passes: Variant = null) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 38)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if passes != null:
		_add_check_label(btn, number, text, passes)
	else:
		btn.text = "  %d.  %s" % [number, text]
	btn.add_theme_font_size_override("font_size", 17)
	btn.add_theme_color_override("font_color", TEXT_SOFT)
	btn.add_theme_color_override("font_hover_color", Color(1, 0.95, 0.8))
	btn.add_theme_color_override("font_pressed_color", GOLD)
	var plain := MenuStyle.box(Color(0.10, 0.095, 0.085, 0.72), Color(GOLD_DIM, 0.55), 1, 5, Vector2(12, 6))
	var lit := MenuStyle.box(CHOICE_HOVER, GOLD, 1, 5, Vector2(12, 6))
	for state in ["normal", "pressed"]:
		btn.add_theme_stylebox_override(state, plain)
	for state in ["hover", "focus"]:
		btn.add_theme_stylebox_override(state, lit)
	return btn


## Pinta el requisit d'un speech check en verd (èxit) o vermell (fallada)
## dins del botó, mitjançant un RichTextLabel amb BBCode.
static func _add_check_label(btn: Button, number: int, text: String, passes: bool) -> void:
	btn.text = ""
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	btn.add_child(margin)
	var rtl := RichTextLabel.new()
	rtl.bbcode_enabled = true
	rtl.fit_content = true
	rtl.scroll_active = false
	rtl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rtl.add_theme_font_size_override("normal_font_size", 17)
	rtl.add_theme_color_override("default_color", TEXT_SOFT)
	rtl.add_theme_color_override("font_outline_color", INK)
	rtl.add_theme_constant_override("outline_size", 3)
	rtl.text = format_check_label(number, text, passes, GameSettings.access[&"colorblind"])
	margin.add_child(rtl)


## Retorna el text BBCode d'una opció amb el bloc de requisit `[ ... ]` pintat
## en verd si es superarà o en vermell si fallarà. Sense bloc de requisit, es
## tenyeix tota l'opció (per exemple, un check de Vaines).
static func format_check_label(number: int, text: String, passes: bool,
		colorblind := false) -> String:
	var color := CHECK_PASS_BBCODE if passes else CHECK_FAIL_BBCODE
	if colorblind:
		color = CHECK_PASS_CB if passes else CHECK_FAIL_CB
	var prefix := "  %d.  %s " % [number, CHECK_PASS_MARK if passes else CHECK_FAIL_MARK]
	var open := text.find("[")
	var close := text.find("]", open + 1)
	if open >= 0 and close > open:
		var requirement := text.substr(open, close - open + 1)
		var rest := text.substr(close + 1)
		return "%s[color=%s]%s[/color]%s" % [
			prefix, color, _escape_bbcode(requirement), _escape_bbcode(rest)
		]
	return "%s[color=%s]%s[/color]" % [prefix, color, _escape_bbcode(text)]


## Els claudàtors literals no han de trencar el BBCode del RichTextLabel.
static func _escape_bbcode(text: String) -> String:
	return text.replace("[", "[lb]")


## Fa aparèixer les respostes en cascada, una darrere l'altra.
func _reveal_choices() -> void:
	var continues := _has_advance() or _is_continue_choice_available()
	if _has_advance():
		_hint_label.text = "[L] historial   ·   [clic o Espai] continuar"
		_continue_indicator.text = "▼ CONTINUAR   [Espai / clic]"
		_continue_indicator.add_theme_color_override("font_color", GOLD)
		_continue_indicator.visible = true
	elif _current_choices.size() == 1 and _current_choices[0] is Dictionary \
			and _is_continue_choice_available() \
			and _choice_ends_dialogue(_current_choices[0] as Dictionary):
		_hint_label.text = "[L] historial   ·   [clic o Espai] continuar"
		_continue_indicator.text = "■ FI DEL DIÀLEG   [Espai / clic]"
		_continue_indicator.add_theme_color_override("font_color", Color(0.92, 0.72, 0.40))
		_continue_indicator.visible = true
	else:
		_hint_label.text = "[L] historial   ·   [1-9] triar" if not continues \
			else "[L] historial   ·   [clic o Espai] continuar"
		_continue_indicator.visible = false
	for b in _choice_buttons:
		b.mouse_filter = Control.MOUSE_FILTER_STOP
	if _choice_buttons.is_empty():
		return
	_choices_tween = create_tween().set_parallel(true)
	for i in range(_choice_buttons.size()):
		var b: Button = _choice_buttons[i]
		_choices_tween.tween_property(b, "modulate:a", 1.0, 0.18).set_delay(0.035 * i)


# --- Utilitats ----------------------------------------------------------------

## El filet del nom es dibuixa des de l'esquerra.
func _on_name_separator_resized() -> void:
	_name_separator.pivot_offset = Vector2(0, _name_separator.size.y * 0.5)


func _dialogue_manager() -> Node:
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("DialogueManager")


func _radio() -> Node:
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("Radio")

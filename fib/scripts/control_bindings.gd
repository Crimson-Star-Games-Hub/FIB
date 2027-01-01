extends Node
## Registre únic d'accions de joc, bindings per defecte (teclat/ratolí i
## comandament), remapatge persistent (`user://controls.cfg`) i detecció del
## dispositiu actiu per triar els glyphs de la interfície.
##
## Les accions continuen vivint a l'`InputMap`; aquest autoload aplica els
## valors per defecte i els canvis de l'usuari sobre les mateixes accions.
## Els eixos de moviment (palanca esquerra) i la càmera (palanca dreta) són
## fixos; la resta de botons i tecles es poden remapejar des d'Opcions.

signal bindings_changed
signal device_changed(device: StringName)

const CONFIG_PATH := "user://controls.cfg"
const SECTION := "controls"
## Perfils de controls: cada un té la seva secció al mateix fitxer. El primer
## conserva el nom antic perquè els controls ja desats continuïn valent.
const PROFILES := 3
const META_SECTION := "perfil"

const DEVICE_KEYBOARD := &"keyboard"
const DEVICE_GAMEPAD := &"gamepad"

const GROUP_MOVIMENT := "Moviment"
const GROUP_COMBAT := "Combat"
const GROUP_INTERACCIO := "Interacció"
const GROUP_INTERFICIE := "Interfície"
const GROUP_CONSTRUCCIO := "Construcció"

## Registre central d'accions. Cada entrada té:
##   - `action`: nom a l'InputMap;
##   - `label`: nom visible en català;
##   - `group`: secció de la pantalla de remapatge;
##   - `kb`: binding principal de teclat/ratolí (es pot remapejar);
##   - `kb_extra`: bindings fixos addicionals de teclat;
##   - `pad`: binding principal de comandament (pot ser null);
##   - `pad_extra`: eixos/botons fixos addicionals de comandament.
## Tipus de binding: `key`, `mouse`, `joy_button`, `joy_axis`.
const ACTIONS: Array[Dictionary] = [
	{
		"action": &"move_forward", "label": "Endavant", "group": GROUP_MOVIMENT,
		"kb": {"type": "key", "code": KEY_W},
		"pad": null,
		"pad_extra": [{"type": "joy_axis", "axis": JOY_AXIS_LEFT_Y, "value": -1.0}],
	},
	{
		"action": &"move_back", "label": "Enrere", "group": GROUP_MOVIMENT,
		"kb": {"type": "key", "code": KEY_S},
		"pad": null,
		"pad_extra": [{"type": "joy_axis", "axis": JOY_AXIS_LEFT_Y, "value": 1.0}],
	},
	{
		"action": &"move_left", "label": "Esquerra", "group": GROUP_MOVIMENT,
		"kb": {"type": "key", "code": KEY_A},
		"pad": null,
		"pad_extra": [{"type": "joy_axis", "axis": JOY_AXIS_LEFT_X, "value": -1.0}],
	},
	{
		"action": &"move_right", "label": "Dreta", "group": GROUP_MOVIMENT,
		"kb": {"type": "key", "code": KEY_D},
		"pad": null,
		"pad_extra": [{"type": "joy_axis", "axis": JOY_AXIS_LEFT_X, "value": 1.0}],
	},
	{
		"action": &"jump", "label": "Saltar", "group": GROUP_MOVIMENT,
		"kb": {"type": "key", "code": KEY_SPACE},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_A},
	},
	{
		"action": &"sprint", "label": "Esprintar", "group": GROUP_MOVIMENT,
		"kb": {"type": "key", "code": KEY_SHIFT},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_LEFT_STICK},
	},
	{
		"action": &"crouch", "label": "Ajupir-se", "group": GROUP_MOVIMENT,
		"kb": {"type": "key", "code": KEY_CTRL},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_B},
	},
	{
		"action": &"attack", "label": "Atacar", "group": GROUP_COMBAT,
		"kb": {"type": "mouse", "button": MOUSE_BUTTON_LEFT},
		"pad": {"type": "joy_axis", "axis": JOY_AXIS_TRIGGER_RIGHT, "value": 1.0},
	},
	{
		"action": &"block", "label": "Bloquejar", "group": GROUP_COMBAT,
		"kb": {"type": "mouse", "button": MOUSE_BUTTON_RIGHT},
		"pad": {"type": "joy_axis", "axis": JOY_AXIS_TRIGGER_LEFT, "value": 1.0},
	},
	{
		"action": &"aim", "label": "Apuntar", "group": GROUP_COMBAT,
		"kb": {"type": "mouse", "button": MOUSE_BUTTON_RIGHT},
		"pad": {"type": "joy_axis", "axis": JOY_AXIS_TRIGGER_LEFT, "value": 1.0},
	},
	# Només valen mirant per una mira d'augment variable: la roda i la creu són
	# lliures mentre s'apunta.
	{
		"action": &"scope_zoom_in", "label": "Mira: més augment", "group": GROUP_COMBAT,
		"kb": {"type": "mouse", "button": MOUSE_BUTTON_WHEEL_UP},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_DPAD_RIGHT},
	},
	{
		"action": &"scope_zoom_out", "label": "Mira: menys augment", "group": GROUP_COMBAT,
		"kb": {"type": "mouse", "button": MOUSE_BUTTON_WHEEL_DOWN},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_DPAD_LEFT},
	},
	{
		"action": &"reload", "label": "Recarregar", "group": GROUP_COMBAT,
		"kb": {"type": "key", "code": KEY_R},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_X},
	},
	{
		"action": &"throw", "label": "Llançar Quitapenas", "group": GROUP_COMBAT,
		"kb": {"type": "key", "code": KEY_G},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_RIGHT_STICK},
	},
	{
		"action": &"interact", "label": "Interactuar", "group": GROUP_INTERACCIO,
		"kb": {"type": "key", "code": KEY_E},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_Y},
	},
	{
		"action": &"hotbar_1", "label": "Ranura ràpida 1", "group": GROUP_COMBAT,
		"kb": {"type": "key", "code": KEY_1},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_DPAD_LEFT},
	},
	{
		"action": &"hotbar_2", "label": "Ranura ràpida 2", "group": GROUP_COMBAT,
		"kb": {"type": "key", "code": KEY_2},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_DPAD_RIGHT},
	},
	{
		"action": &"hotbar_3", "label": "Ranura ràpida 3", "group": GROUP_COMBAT,
		"kb": {"type": "key", "code": KEY_3},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_DPAD_UP},
	},
	{
		"action": &"hotbar_4", "label": "Ranura ràpida 4", "group": GROUP_COMBAT,
		"kb": {"type": "key", "code": KEY_4},
		"pad": null,
	},
	{
		"action": &"hotbar_5", "label": "Ranura ràpida 5", "group": GROUP_COMBAT,
		"kb": {"type": "key", "code": KEY_5},
		"pad": null,
	},
	{
		"action": &"hotbar_6", "label": "Ranura ràpida 6", "group": GROUP_COMBAT,
		"kb": {"type": "key", "code": KEY_6},
		"pad": null,
	},
	{
		"action": &"hotbar_7", "label": "Ranura ràpida 7", "group": GROUP_COMBAT,
		"kb": {"type": "key", "code": KEY_7},
		"pad": null,
	},
	{
		"action": &"hotbar_8", "label": "Ranura ràpida 8", "group": GROUP_COMBAT,
		"kb": {"type": "key", "code": KEY_8},
		"pad": null,
	},
	{
		"action": &"hotbar_9", "label": "Ranura ràpida 9", "group": GROUP_COMBAT,
		"kb": {"type": "key", "code": KEY_9},
		"pad": null,
	},
	{
		"action": &"flashlight", "label": "Llanterna", "group": GROUP_INTERACCIO,
		"kb": {"type": "key", "code": KEY_CAPSLOCK},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_DPAD_DOWN},
	},
	{
		"action": &"toggle_inventory", "label": "Inventari", "group": GROUP_INTERFICIE,
		"kb": {"type": "key", "code": KEY_I},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_BACK},
	},
	{
		"action": &"toggle_quests", "label": "Missions", "group": GROUP_INTERFICIE,
		"kb": {"type": "key", "code": KEY_J},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_RIGHT_SHOULDER},
	},
	{
		"action": &"toggle_map", "label": "Mapa", "group": GROUP_INTERFICIE,
		"kb": {"type": "key", "code": KEY_M},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_LEFT_SHOULDER},
	},
	{
		"action": &"toggle_character", "label": "Personatge", "group": GROUP_INTERFICIE,
		"kb": {"type": "key", "code": KEY_C},
		"kb_extra": [{"type": "key", "code": KEY_TAB}],
		"pad": null,
	},
	{
		"action": &"show_hud", "label": "Mostrar el HUD (mantenir)", "group": GROUP_INTERFICIE,
		"kb": {"type": "key", "code": KEY_V},
		"pad": null,
	},
	{
		"action": &"pause", "label": "Pausa", "group": GROUP_INTERFICIE,
		"kb": {"type": "key", "code": KEY_ESCAPE},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_START},
	},
	# Només valen a les zones de construcció. Amb comandament s'hi entra pel
	# carro d'eines, i la creu deixa de canviar d'arma mentre dura.
	{
		"action": &"build_mode", "label": "Construir", "group": GROUP_CONSTRUCCIO,
		"kb": {"type": "key", "code": KEY_B},
		"pad": null,
	},
	{
		"action": &"build_catalog", "label": "Catàleg de peces", "group": GROUP_CONSTRUCCIO,
		"kb": {"type": "key", "code": KEY_Q},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_DPAD_UP},
	},
	{
		"action": &"build_rotate_left", "label": "Girar a l'esquerra", "group": GROUP_CONSTRUCCIO,
		"kb": {"type": "mouse", "button": MOUSE_BUTTON_WHEEL_DOWN},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_DPAD_LEFT},
	},
	{
		"action": &"build_rotate_right", "label": "Girar a la dreta", "group": GROUP_CONSTRUCCIO,
		"kb": {"type": "mouse", "button": MOUSE_BUTTON_WHEEL_UP},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_DPAD_RIGHT},
	},
	{
		"action": &"build_snap", "label": "Quadrícula", "group": GROUP_CONSTRUCCIO,
		"kb": {"type": "key", "code": KEY_X},
		"pad": {"type": "joy_button", "button": JOY_BUTTON_DPAD_DOWN},
	},
]

## Ruta del fitxer de bindings. Els tests la poden canviar a un camí temporal.
var config_path := CONFIG_PATH
var auto_save := true
var current_device: StringName = DEVICE_KEYBOARD
## Overrides de l'usuari: action (String) -> {kind (String) -> spec (Dictionary)}.
var _overrides: Dictionary = {}
## Perfil actiu (0 a PROFILES - 1).
var profile := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process_input(true)
	load_overrides()
	apply_to_input_map()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and (event as InputEventKey).pressed:
		_set_device(DEVICE_KEYBOARD)
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		_set_device(DEVICE_KEYBOARD)
	elif event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
		_set_device(DEVICE_GAMEPAD)
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) >= 0.5:
		_set_device(DEVICE_GAMEPAD)


# --- Consultes del registre ----------------------------------------------------

static func action_info(action: StringName) -> Dictionary:
	for entry in ACTIONS:
		if StringName(entry.get("action", &"")) == action:
			return entry
	return {}


static func action_names() -> Array[StringName]:
	var out: Array[StringName] = []
	for entry in ACTIONS:
		out.append(StringName(entry.get("action", &"")))
	return out


# --- Bindings actuals ----------------------------------------------------------

## Spec vigent per a una acció i un tipus (`kb` o `pad`). Buit si no n'hi ha.
func current_spec(action: StringName, kind: String = "kb") -> Dictionary:
	var info := action_info(action)
	if info.is_empty():
		return {}
	var override: Dictionary = _overrides.get(String(action), {})
	if override.has(kind) and override[kind] is Dictionary:
		return (override[kind] as Dictionary).duplicate(true)
	var fallback: Variant = info.get(kind, null)
	if fallback is Dictionary:
		return (fallback as Dictionary).duplicate(true)
	return {}


func has_override(action: StringName, kind: String = "kb") -> bool:
	return (_overrides.get(String(action), {}) as Dictionary).has(kind)


## Aplica el binding d'una acció a l'InputMap (la resta d'accions del joc es
## reconstrueixen totes perquè els canvis no deixin events vells).
func apply_to_input_map() -> void:
	for entry in ACTIONS:
		var action := StringName(entry.get("action", &""))
		if action.is_empty():
			continue
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		InputMap.action_erase_events(action)
		var kb := current_spec(action, "kb")
		if not kb.is_empty():
			_add_event(action, kb)
		for extra in entry.get("kb_extra", []):
			if extra is Dictionary:
				_add_event(action, extra as Dictionary)
		var pad := current_spec(action, "pad")
		if not pad.is_empty():
			_add_event(action, pad)
		for extra in entry.get("pad_extra", []):
			if extra is Dictionary:
				_add_event(action, extra as Dictionary)


func _add_event(action: StringName, spec: Dictionary) -> void:
	var event := spec_to_event(spec)
	if event != null:
		InputMap.action_add_event(action, event)


static func spec_to_event(spec: Dictionary) -> InputEvent:
	match String(spec.get("type", "")):
		"key":
			var key := InputEventKey.new()
			var code := int(spec.get("code", 0))
			key.physical_keycode = code
			key.keycode = code
			return key
		"mouse":
			var mouse := InputEventMouseButton.new()
			mouse.button_index = int(spec.get("button", 0))
			return mouse
		"joy_button":
			var button := InputEventJoypadButton.new()
			button.button_index = int(spec.get("button", 0))
			return button
		"joy_axis":
			var axis := InputEventJoypadMotion.new()
			axis.axis = int(spec.get("axis", 0))
			axis.axis_value = float(spec.get("value", 1.0))
			return axis
	return null


## Converteix un esdeveniment capturat en un spec del tipus demanat. Retorna
## buit si no és compatible (p. ex. una tecla per a la columna de comandament).
static func spec_from_event(event: InputEvent, kind: String = "kb") -> Dictionary:
	if kind == "kb":
		if event is InputEventKey:
			var key := event as InputEventKey
			if not key.pressed or key.echo:
				return {}
			var code := key.physical_keycode if key.physical_keycode != 0 else key.keycode
			if code == 0:
				return {}
			return {"type": "key", "code": int(code)}
		if event is InputEventMouseButton:
			var mouse := event as InputEventMouseButton
			if not mouse.pressed:
				return {}
			return {"type": "mouse", "button": int(mouse.button_index)}
		return {}
	if kind == "pad":
		if event is InputEventJoypadButton:
			var button := event as InputEventJoypadButton
			if not button.pressed:
				return {}
			return {"type": "joy_button", "button": int(button.button_index)}
		if event is InputEventJoypadMotion:
			var motion := event as InputEventJoypadMotion
			# Només els galets (LT/RT) es capturen com a eix; la resta d'eixos
			# (palanca esquerra/dreta) són fixos per no capturar moviment involuntari.
			if absf(motion.axis_value) < 0.5:
				return {}
			if motion.axis == JOY_AXIS_TRIGGER_LEFT or motion.axis == JOY_AXIS_TRIGGER_RIGHT:
				return {
					"type": "joy_axis",
					"axis": int(motion.axis),
					"value": 1.0 if motion.axis_value > 0.0 else -1.0,
				}
			return {}
	return {}


# --- Canvis i persistència -----------------------------------------------------

## Assigna un binding nou i el desa. Retorna cert si s'ha aplicat.
func set_binding(action: StringName, kind: String, spec: Dictionary) -> bool:
	if action_info(action).is_empty() or (kind != "kb" and kind != "pad"):
		return false
	if spec.is_empty():
		return false
	var key := String(action)
	if not _overrides.has(key) or not (_overrides[key] is Dictionary):
		_overrides[key] = {}
	(_overrides[key] as Dictionary)[kind] = spec.duplicate(true)
	apply_to_input_map()
	if auto_save:
		save_overrides()
	bindings_changed.emit()
	return true


## Restableix només un dels dos tipus de binding (`kb` o `pad`) d'una acció.
func reset_binding(action: StringName, kind: String) -> void:
	var key := String(action)
	if not _overrides.has(key) or not (_overrides[key] is Dictionary):
		return
	(_overrides[key] as Dictionary).erase(kind)
	if (_overrides[key] as Dictionary).is_empty():
		_overrides.erase(key)
	apply_to_input_map()
	if auto_save:
		save_overrides()
	bindings_changed.emit()


func reset_all() -> void:
	_overrides.clear()
	apply_to_input_map()
	if auto_save:
		save_overrides()
	bindings_changed.emit()


## Canvia de perfil; el que hi havia queda desat tal com estava.
func set_profile(index: int) -> void:
	if auto_save:
		save_overrides()
	profile = clampi(index, 0, PROFILES - 1)
	_load_section(config_path)
	if auto_save:
		save_overrides()


func _section() -> String:
	return SECTION if profile == 0 else "%s_%d" % [SECTION, profile + 1]


func save_overrides(path: String = "") -> Error:
	var target := path if not path.is_empty() else config_path
	var cfg := ConfigFile.new()
	# Els altres perfils viuen al mateix fitxer: no s'han de perdre.
	cfg.load(target)
	if cfg.has_section(_section()):
		cfg.erase_section(_section())
	cfg.set_value(META_SECTION, "actiu", profile)
	for action_key in _overrides.keys():
		var entry: Dictionary = _overrides[action_key]
		for kind in entry.keys():
			cfg.set_value(_section(), "%s_%s" % [String(action_key), String(kind)], entry[kind])
	return cfg.save(target)


func load_overrides(path: String = "") -> Error:
	var target := path if not path.is_empty() else config_path
	var cfg := ConfigFile.new()
	if cfg.load(target) == OK:
		profile = clampi(int(cfg.get_value(META_SECTION, "actiu", 0)), 0, PROFILES - 1)
	return _load_section(target)


## Llegeix els controls del perfil actiu.
func _load_section(target: String) -> Error:
	var cfg := ConfigFile.new()
	var err := cfg.load(target)
	if err != OK:
		_overrides.clear()
		apply_to_input_map()
		bindings_changed.emit()
		return err
	_overrides.clear()
	if cfg.has_section(_section()):
		for action_name in cfg.get_section_keys(_section()):
			var key := String(action_name)
			var split := key.rfind("_")
			if split <= 0:
				continue
			var action := key.substr(0, split)
			var kind := key.substr(split + 1)
			if kind != "kb" and kind != "pad":
				continue
			var raw: Variant = cfg.get_value(_section(), action_name, null)
			if not (raw is Dictionary):
				continue
			var spec: Dictionary = {}
			for k in (raw as Dictionary).keys():
				spec[String(k)] = (raw as Dictionary)[k]
			if spec.is_empty() or not action_names().has(StringName(action)):
				continue
			if not _overrides.has(action) or not (_overrides[action] is Dictionary):
				_overrides[action] = {}
			(_overrides[action] as Dictionary)[kind] = spec
	apply_to_input_map()
	bindings_changed.emit()
	return OK


# --- Text i glyphs -------------------------------------------------------------

func binding_text(action: StringName, kind: String = "kb") -> String:
	if StringName(action_info(action).get("action", &"")) in [&"move_forward", &"move_back", &"move_left", &"move_right"] \
			and kind == "pad":
		return "Palanca esquerra"
	return spec_text(current_spec(action, kind))


static func spec_text(spec: Dictionary) -> String:
	if spec.is_empty():
		return "—"
	match String(spec.get("type", "")):
		"key":
			return key_text(int(spec.get("code", 0)))
		"mouse":
			match int(spec.get("button", 0)):
				MOUSE_BUTTON_LEFT:
					return "Botó esq."
				MOUSE_BUTTON_RIGHT:
					return "Botó dret"
				MOUSE_BUTTON_MIDDLE:
					return "Botó mig"
				MOUSE_BUTTON_WHEEL_UP:
					return "Roda ↑"
				MOUSE_BUTTON_WHEEL_DOWN:
					return "Roda ↓"
				_:
					return "Ratolí %d" % int(spec.get("button", 0))
		"joy_button":
			return joy_button_text(int(spec.get("button", 0)))
		"joy_axis":
			return joy_axis_text(int(spec.get("axis", 0)), float(spec.get("value", 1.0)))
	return "—"


static func key_text(code: int) -> String:
	match code:
		KEY_ESCAPE:
			return "Esc"
		KEY_SPACE:
			return "Espai"
		KEY_SHIFT:
			return "Maj"
		KEY_CTRL:
			return "Ctrl"
		KEY_ALT:
			return "Alt"
		KEY_TAB:
			return "Tab"
		KEY_CAPSLOCK:
			return "Bloq Maj"
		KEY_ENTER, KEY_KP_ENTER:
			return "Enter"
		KEY_BACKSPACE:
			return "Retrocés"
		KEY_DELETE:
			return "Supr"
		KEY_UP:
			return "↑"
		KEY_DOWN:
			return "↓"
		KEY_LEFT:
			return "←"
		KEY_RIGHT:
			return "→"
	var text := OS.get_keycode_string(code)
	return text if not text.is_empty() else "Tecla %d" % code


static func joy_button_text(button: int) -> String:
	match button:
		JOY_BUTTON_A:
			return "A"
		JOY_BUTTON_B:
			return "B"
		JOY_BUTTON_X:
			return "X"
		JOY_BUTTON_Y:
			return "Y"
		JOY_BUTTON_BACK:
			return "Back"
		JOY_BUTTON_GUIDE:
			return "Guia"
		JOY_BUTTON_START:
			return "Start"
		JOY_BUTTON_LEFT_STICK:
			return "L3"
		JOY_BUTTON_RIGHT_STICK:
			return "R3"
		JOY_BUTTON_LEFT_SHOULDER:
			return "LB"
		JOY_BUTTON_RIGHT_SHOULDER:
			return "RB"
		JOY_BUTTON_DPAD_UP:
			return "Creu ↑"
		JOY_BUTTON_DPAD_DOWN:
			return "Creu ↓"
		JOY_BUTTON_DPAD_LEFT:
			return "Creu ←"
		JOY_BUTTON_DPAD_RIGHT:
			return "Creu →"
	return "Botó %d" % button


static func joy_axis_text(axis: int, value: float = 1.0) -> String:
	match axis:
		JOY_AXIS_TRIGGER_LEFT:
			return "LT"
		JOY_AXIS_TRIGGER_RIGHT:
			return "RT"
		JOY_AXIS_LEFT_X:
			return "Palanca X-"
		JOY_AXIS_LEFT_Y:
			return "Palanca Y-"
		JOY_AXIS_RIGHT_X:
			return "Palanca dreta X"
		JOY_AXIS_RIGHT_Y:
			return "Palanca dreta Y"
	return "Eix %d" % axis


## Text curt del binding segons el dispositiu actiu o l'indicat.
func glyph(action: StringName, device: StringName = &"") -> String:
	var target := device if not device.is_empty() else current_device
	var kind := "pad" if target == DEVICE_GAMEPAD else "kb"
	var spec := current_spec(action, kind)
	if spec.is_empty():
		# Si el comandament no té binding per a aquesta acció, mostrem el de teclat.
		spec = current_spec(action, "kb")
	return spec_text(spec)


func glyph_bracketed(action: StringName, device: StringName = &"") -> String:
	var text := glyph(action, device)
	return "[%s]" % text if not text.is_empty() and text != "—" else ""


# --- Dispositiu actiu ----------------------------------------------------------

func _set_device(device: StringName) -> void:
	if current_device == device:
		return
	current_device = device
	device_changed.emit(current_device)


func set_device_for_tests(device: StringName) -> void:
	_set_device(device)


func is_gamepad() -> bool:
	return current_device == DEVICE_GAMEPAD

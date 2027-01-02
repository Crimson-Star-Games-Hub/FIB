class_name CharacterAppearancePanel
extends HBoxContainer
## Pas d'aspecte físic de la creació de personatge.
##
## Mostra una previsualització 3D en mode retrat (cap i espatlles) i permet
## triar edat, to de pell, forma de la cara, pentinat, barba (només home),
## colors de cabell i barba i cicatriu. Manté el seu propi estat i l'exposa amb
## `appearance()`; la pantalla de creació l'incrusta i l'envia a `GameState`.

signal appearance_changed(appearance: Dictionary)

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const TEXT := Color(0.9, 0.85, 0.75)
const PREVIEW_TOP := &"camiseta_blanca"
const PREVIEW_BOTTOM := &"texans_blaus"
const ROW_LABEL_WIDTH := 150
const ROW_VALUE_WIDTH := 190

var _gender: StringName = &"home"
var _skin_tone: int = 0
var _hair_style: int = 0
var _hair_tone: int = 1
var _beard_style: int = 0
var _beard_tone: int = 1
var _face_shape: int = 0
var _age: int = 1
var _scar: int = 0
var _face_traits: int = 0
var _build: int = 0
var _pre_old_hair_tone := -1
var _pre_old_beard_tone := -1
var _preview: CharacterPreview
var _value_labels: Dictionary = {}
var _rows: Dictionary = {}
var _row_buttons: Dictionary = {}
var _hint_label: Label
var _built := false


func _ready() -> void:
	add_theme_constant_override("separation", 20)
	_build_ui()
	_apply_defaults(&"home")
	_refresh(false)


func _build_ui() -> void:
	if _built:
		return
	_preview = CharacterPreview.new()
	_preview.name = "PrevisualitzacioAspecte"
	_preview.set_portrait(true)
	_preview.custom_minimum_size = Vector2(300, 420)
	_preview.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_child(_preview)

	var right := VBoxContainer.new()
	right.name = "OpcionsAspecte"
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 4)
	add_child(right)

	right.add_child(_build_cycle_row("EDAT", "edat"))
	right.add_child(_build_cycle_row("TO DE PELL", "pell"))
	right.add_child(_build_cycle_row("FORMA DE LA CARA", "cara"))
	right.add_child(_build_cycle_row("TRETS", "trets"))
	right.add_child(_build_cycle_row("COMPLEXIÓ", "complexio"))
	right.add_child(_build_cycle_row("CABELL", "cabell"))
	right.add_child(_build_cycle_row("BARBA", "barba"))
	right.add_child(_build_cycle_row("COLOR DEL CABELL", "color_cabell"))
	right.add_child(_build_cycle_row("COLOR DE LA BARBA", "color_barba"))
	right.add_child(_build_cycle_row("CICATRIU", "cicatriu"))

	_hint_label = MenuStyle.label("", 12, GOLD_DIM)
	_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint_label.custom_minimum_size = Vector2(420, 34)
	right.add_child(_hint_label)

	var reset_btn := Button.new()
	reset_btn.name = "ReiniciarAspecte"
	reset_btn.text = "REINICIAR ASPECTE"
	reset_btn.tooltip_text = "Torna l'aspecte físic als valors per defecte del gènere triat."
	reset_btn.custom_minimum_size = Vector2(0, 32)
	MenuStyle.style_button(reset_btn, 14)
	reset_btn.pressed.connect(reset_appearance)
	right.add_child(reset_btn)
	_built = true


func _build_cycle_row(title: String, id: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "Fila_" + id
	row.add_theme_constant_override("separation", 6)
	var label := MenuStyle.label(title, 14, TEXT)
	label.custom_minimum_size = Vector2(ROW_LABEL_WIDTH, 0)
	row.add_child(label)

	var prev := _arrow_button("<")
	prev.name = "Anterior_" + id
	prev.tooltip_text = "Opció anterior"
	prev.pressed.connect(_cycle.bind(id, -1))
	row.add_child(prev)

	var value := MenuStyle.label("", 15, GOLD)
	value.name = "Valor_" + id
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value.custom_minimum_size = Vector2(ROW_VALUE_WIDTH, 0)
	row.add_child(value)
	_value_labels[id] = value

	var next := _arrow_button(">")
	next.name = "Seguent_" + id
	next.tooltip_text = "Opció següent"
	next.pressed.connect(_cycle.bind(id, 1))
	row.add_child(next)
	_rows[id] = row
	_row_buttons[id] = [prev, next]
	return row


func _arrow_button(text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	MenuStyle.style_button(btn, 16)
	btn.custom_minimum_size = Vector2(34, 30)
	btn.add_theme_color_override("font_color", GOLD)
	return btn


# --- API ----------------------------------------------------------------------

## Aspecte actual normalitzat (inclou `gender`).
func appearance() -> Dictionary:
	return CharacterStyleLibrary.sanitize_appearance({
		"skin_tone": _skin_tone,
		"hair_style": _hair_style,
		"hair_tone": _hair_tone,
		"beard_style": _beard_style,
		"beard_tone": _beard_tone,
		"face_shape": _face_shape,
		"age": _age,
		"scar": _scar,
		"face_traits": _face_traits,
		"build": _build,
	}, _gender)


func skin_tone() -> int:
	return appearance()["skin_tone"]


func hair_style() -> int:
	return appearance()["hair_style"]


func hair_tone() -> int:
	return appearance()["hair_tone"]


func beard_style() -> int:
	return appearance()["beard_style"]


func beard_tone() -> int:
	return appearance()["beard_tone"]


func face_shape() -> int:
	return appearance()["face_shape"]


func age() -> int:
	return appearance()["age"]


func scar() -> int:
	return appearance()["scar"]


func preview() -> CharacterPreview:
	return _preview


## Reinicia l'aspecte físic als valors per defecte del gènere actual.
func reset_appearance() -> void:
	_apply_defaults(_gender)
	_refresh(true)


## Reinicia les tries als valors per defecte del gènere indicat.
func reset_for_gender(gender: StringName) -> void:
	_gender = CharacterStyleLibrary.normalize_gender(String(gender))
	reset_appearance()


func set_gender(gender: StringName) -> void:
	var g := CharacterStyleLibrary.normalize_gender(String(gender))
	if g == _gender:
		return
	_gender = g
	if _gender == CharacterStyleLibrary.GENDER_FEMALE:
		_beard_style = CharacterStyleLibrary.BEARD_NONE
		_hair_style = CharacterStyleLibrary.sanitize_hair_style(_hair_style, _gender)
	else:
		_hair_style = CharacterStyleLibrary.sanitize_hair_style(_hair_style, _gender)
		if _hair_style == CharacterStyleLibrary.default_hair_style(CharacterStyleLibrary.GENDER_FEMALE):
			_hair_style = CharacterStyleLibrary.default_hair_style(CharacterStyleLibrary.GENDER_MALE)
	_refresh(true)


## Carrega un diccionari d'aspecte ja existent.
func set_appearance(profile: Dictionary, gender: StringName = &"") -> void:
	if not gender.is_empty():
		_gender = CharacterStyleLibrary.normalize_gender(String(gender))
	var clean := CharacterStyleLibrary.sanitize_appearance(profile, _gender)
	_skin_tone = int(clean["skin_tone"])
	_hair_style = int(clean["hair_style"])
	_hair_tone = int(clean["hair_tone"])
	_beard_style = int(clean["beard_style"])
	_beard_tone = int(clean["beard_tone"])
	_face_shape = int(clean["face_shape"])
	_age = int(clean["age"])
	_scar = int(clean["scar"])
	_face_traits = int(clean["face_traits"])
	_build = int(clean["build"])
	_pre_old_hair_tone = -1
	_pre_old_beard_tone = -1
	_refresh(true)


func set_skin_tone(value: int) -> void:
	_skin_tone = CharacterStyleLibrary.sanitize_skin_tone(value)
	_refresh(true)


func set_hair_style(value: int) -> void:
	_hair_style = CharacterStyleLibrary.sanitize_hair_style(value, _gender)
	_refresh(true)


func set_hair_tone(value: int) -> void:
	_hair_tone = CharacterStyleLibrary.sanitize_hair_tone(value)
	_refresh(true)


func set_beard_style(value: int) -> void:
	_beard_style = CharacterStyleLibrary.sanitize_beard(value, _gender)
	_refresh(true)


func set_beard_tone(value: int) -> void:
	_beard_tone = CharacterStyleLibrary.sanitize_hair_tone(value)
	_refresh(true)


func set_face_shape(value: int) -> void:
	_face_shape = CharacterStyleLibrary.sanitize_face_shape(value)
	_refresh(true)


func set_age(value: int) -> void:
	var new_age := CharacterStyleLibrary.sanitize_age(value)
	if new_age == CharacterStyleLibrary.AGE_OLD and _age != CharacterStyleLibrary.AGE_OLD:
		# Guardem els colors que tenia abans de fer-se gran per restaurar-los en tornar.
		_pre_old_hair_tone = _hair_tone
		_pre_old_beard_tone = _beard_tone
		# En fer-se gran, el cabell i la barba tornen blancs (o grisos) si no ho eren.
		if _hair_tone != 0 and _hair_tone != 5:
			_hair_tone = 0
		if _beard_tone != 0 and _beard_tone != 5:
			_beard_tone = 0
	elif new_age != CharacterStyleLibrary.AGE_OLD and _age == CharacterStyleLibrary.AGE_OLD:
		# En deixar de ser gran, recuperem exactament els colors anteriors.
		if _pre_old_hair_tone >= 0:
			_hair_tone = CharacterStyleLibrary.sanitize_hair_tone(_pre_old_hair_tone)
		if _pre_old_beard_tone >= 0:
			_beard_tone = CharacterStyleLibrary.sanitize_hair_tone(_pre_old_beard_tone)
		_pre_old_hair_tone = -1
		_pre_old_beard_tone = -1
	_age = new_age
	_refresh(true)


func set_scar(value: int) -> void:
	_scar = CharacterStyleLibrary.sanitize_scar(value)
	_refresh(true)


func set_face_traits(value: int) -> void:
	_face_traits = posmod(value, CharacterStyleLibrary.FACE_TRAIT_CHOICES)
	_refresh(true)


func set_build(value: int) -> void:
	_build = CharacterBuild.sanitize(value)
	_refresh(true)


# --- Estat intern ---------------------------------------------------------------

func _apply_defaults(gender: StringName) -> void:
	_gender = gender
	var def := CharacterStyleLibrary.default_appearance(gender)
	_skin_tone = int(def["skin_tone"])
	_hair_style = int(def["hair_style"])
	_hair_tone = int(def["hair_tone"])
	_beard_style = int(def["beard_style"])
	_beard_tone = int(def["beard_tone"])
	_face_shape = int(def["face_shape"])
	_age = int(def["age"])
	_scar = int(def["scar"])
	_face_traits = int(def["face_traits"])
	_build = int(def["build"])
	_pre_old_hair_tone = -1
	_pre_old_beard_tone = -1


func _cycle(id: String, delta: int) -> void:
	match id:
		"edat":
			set_age(posmod(_age + delta, CharacterStyleLibrary.AGE_NAMES.size()))
		"pell":
			set_skin_tone(posmod(_skin_tone + delta, CharacterStyleLibrary.SKIN_TONE_NAMES.size()))
		"cara":
			set_face_shape(posmod(_face_shape + delta, CharacterStyleLibrary.FACE_SHAPE_NAMES.size()))
		"trets":
			set_face_traits(_face_traits + delta)
		"complexio":
			set_build(posmod(_build + delta, CharacterBuild.NAMES.size()))
		"cabell":
			var styles := CharacterStyleLibrary.allowed_hair_styles(_gender)
			var pos := styles.find(_hair_style)
			if pos < 0:
				pos = 0
			set_hair_style(styles[posmod(pos + delta, styles.size())])
		"barba":
			if _gender == CharacterStyleLibrary.GENDER_MALE:
				set_beard_style(_beard_style + delta)
		"color_cabell":
			set_hair_tone(posmod(_hair_tone + delta, CharacterStyleLibrary.HAIR_TONE_NAMES.size()))
		"color_barba":
			set_beard_tone(posmod(_beard_tone + delta, CharacterStyleLibrary.HAIR_TONE_NAMES.size()))
		"cicatriu":
			set_scar(posmod(_scar + delta, CharacterStyleLibrary.SCAR_NAMES.size()))


func _refresh(emit: bool = true) -> void:
	if not _built:
		return
	var clean := appearance()
	_gender = StringName(clean["gender"])
	_value_labels["edat"].text = CharacterStyleLibrary.AGE_NAMES[int(clean["age"])]
	_value_labels["pell"].text = CharacterStyleLibrary.SKIN_TONE_NAMES[int(clean["skin_tone"])]
	_value_labels["cara"].text = CharacterStyleLibrary.FACE_SHAPE_NAMES[int(clean["face_shape"])]
	_value_labels["trets"].text = "Neutres" if int(clean["face_traits"]) == 0 else "Variant %d" % int(clean["face_traits"])
	_value_labels["complexio"].text = CharacterBuild.NAMES[int(clean["build"])]
	_value_labels["cabell"].text = CharacterStyleLibrary.HAIR_STYLE_NAMES[int(clean["hair_style"])]
	_value_labels["color_cabell"].text = CharacterStyleLibrary.HAIR_TONE_NAMES[int(clean["hair_tone"])]
	_value_labels["color_barba"].text = CharacterStyleLibrary.HAIR_TONE_NAMES[int(clean["beard_tone"])]
	_value_labels["cicatriu"].text = CharacterStyleLibrary.SCAR_NAMES[int(clean["scar"])]
	var male := _gender == CharacterStyleLibrary.GENDER_MALE
	var has_beard := male and int(clean["beard_style"]) != CharacterStyleLibrary.BEARD_NONE
	_value_labels["barba"].text = CharacterStyleLibrary.BEARD_NAMES[int(clean["beard_style"])] if male else "—"
	_set_row_enabled("barba", male)
	_set_row_enabled("color_barba", has_beard)
	if _hint_label != null:
		if int(clean["age"]) == CharacterStyleLibrary.AGE_OLD:
			_hint_label.text = "Els personatges grans tenen arrugues a la pell i poden dur el cabell i la barba blancs o grisos."
		elif male and not has_beard:
			_hint_label.text = "La barba només es pot triar quan el personatge és home. Fes servir les fletxes per canviar cada opció."
		else:
			_hint_label.text = "Fes servir les fletxes per canviar cada opció. El resultat es veu en directe al retrat."
	if _preview != null:
		_preview.show_profile(clean, PREVIEW_TOP, PREVIEW_BOTTOM)
	if emit:
		appearance_changed.emit(clean)


func _set_row_enabled(id: String, enabled: bool) -> void:
	var buttons: Array = _row_buttons.get(id, [])
	for b in buttons:
		if b is Button:
			(b as Button).disabled = not enabled
	var value: Label = _value_labels.get(id) as Label
	if value != null:
		value.add_theme_color_override("font_color", GOLD if enabled else GOLD_DIM)

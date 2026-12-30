class_name StaminaBar
extends ProgressBar
## Barra prima de resistència sota la de vida. Plena, s'esvaeix: només es veu
## quan importa. Esgotat, es posa vermella fins que et refàs.

const SIZE := Vector2(320, 8)
const NORMAL_COLOR := Color(0.55, 0.72, 0.5)
const EXHAUSTED_COLOR := Color(0.8, 0.28, 0.2)
const FADE_SPEED := 5.0

var _fill := StyleBoxFlat.new()


func _init() -> void:
	custom_minimum_size = SIZE
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	show_percentage = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	max_value = Stamina.MAX
	step = 0.0
	modulate.a = 0.0
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.05, 0.05, 0.05, 0.75)
	add_theme_stylebox_override("background", back)
	add_theme_stylebox_override("fill", _fill)
	refresh()


func _process(delta: float) -> void:
	refresh()
	var full := GameState.stamina.ratio() >= 1.0
	modulate.a = move_toward(modulate.a, 0.0 if full else 1.0, delta * FADE_SPEED)


func refresh() -> void:
	value = GameState.stamina.current
	_fill.bg_color = EXHAUSTED_COLOR if GameState.stamina.exhausted else NORMAL_COLOR

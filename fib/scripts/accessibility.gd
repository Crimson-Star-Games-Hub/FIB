class_name Accessibility
extends RefCounted
## Opcions d'accessibilitat i d'assistència: valors possibles, multiplicadors i
## aplicació a la interfície. El valor triat viu a `GameSettings.access`; aquí
## només hi ha què vol dir cada opció.

const STORY := 0
const NORMAL := 1
const HARD := 2
## Multiplicadors de cada dificultat. Normal és el balanç de sempre.
const DIFFICULTY := [
	{"name": "Història", "taken": 0.5, "dealt": 1.5},
	{"name": "Normal", "taken": 1.0, "dealt": 1.0},
	{"name": "Dura", "taken": 1.5, "dealt": 0.8},
]

## Totes les opcions amb el valor per defecte. Cap no canvia el joc si no es toca.
const DEFAULTS := {
	&"subtitles": true,
	&"subtitle_size": 1,
	&"subtitle_background": true,
	&"high_contrast": false,
	&"colorblind": false,
	&"reduced_motion": false,
	&"mono_audio": false,
	&"sound_cues": false,
	&"hud_always": false,
	&"difficulty": NORMAL,
	&"invincible": false,
	&"aim_assist": false,
}
## Valor màxim de les opcions que són un nombre.
const MAX_VALUE := {&"subtitle_size": 2, &"difficulty": HARD}

const SUBTITLE_SIZES := [14, 18, 24]
## Qui "parla" sense veu: no és un subtítol, és el text mateix.
const TEXT_SPEAKERS := ["", "NOTA", "Ordinador"]
const SPEAKER_SATURATION := 0.32

const CONTRAST_OUTLINE := 6
const CONTRAST_WHITEN := 0.45
const CONTRAST_META := &"contrast_original"

## Con d'ajuda (graus) i abast de l'assistència d'apuntat.
const AIM_CONE := 5.0


## Valor vàlid per a `key`, del mateix tipus que el seu valor per defecte.
static func sanitize(key: StringName, value: Variant) -> Variant:
	if DEFAULTS[key] is bool:
		return bool(value)
	return clampi(int(value), 0, int(MAX_VALUE[key]))


static func speech_visible(speaker: String, enabled: bool) -> bool:
	return enabled or TEXT_SPEAKERS.has(speaker)


## Color propi i sempre igual per a cada persona, prou clar per llegir-se.
static func speaker_color(speaker: String) -> Color:
	if TEXT_SPEAKERS.has(speaker):
		return Color(0.95, 0.9, 0.8)
	return Color.from_hsv(float(speaker.hash() % 360) / 360.0, SPEAKER_SATURATION, 1.0)


## Fons d'un subtítol. Amb contrast alt és opac.
static func subtitle_style(background: bool, contrast: bool) -> StyleBox:
	if not background and not contrast:
		return StyleBoxEmpty.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 1.0 if contrast else 0.6)
	style.set_corner_radius_all(4)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style


## Aclareix i ribeteja les etiquetes de `root`, o les torna com eren.
static func apply_contrast(root: Node, enabled: bool) -> void:
	if root is Label:
		_contrast_label(root as Label, enabled)
	for child in root.get_children():
		apply_contrast(child, enabled)


static func _contrast_label(label: Label, enabled: bool) -> void:
	if enabled and not label.has_meta(CONTRAST_META):
		var color := label.get_theme_color("font_color")
		label.set_meta(CONTRAST_META, [color, label.get_theme_constant("outline_size"),
			label.get_theme_color("font_outline_color")])
		label.add_theme_color_override("font_color", color.lerp(Color.WHITE, CONTRAST_WHITEN))
		label.add_theme_constant_override("outline_size", CONTRAST_OUTLINE)
		label.add_theme_color_override("font_outline_color", Color.BLACK)
	elif not enabled and label.has_meta(CONTRAST_META):
		var original: Array = label.get_meta(CONTRAST_META)
		label.add_theme_color_override("font_color", original[0])
		label.add_theme_constant_override("outline_size", original[1])
		label.add_theme_color_override("font_outline_color", original[2])
		label.remove_meta(CONTRAST_META)


## Cert si `where` és dins del con d'ajuda de qui mira amb `view`.
static func in_aim_cone(view: Transform3D, where: Vector3) -> bool:
	return (-view.basis.z).angle_to(where - view.origin) <= deg_to_rad(AIM_CONE)

class_name SoundCues
extends Label
## Avisos visuals dels sons importants (drons, alertes, trets carregant-se), per a
## qui no els sent: què sona i cap a on, respecte d'on mira el jugador.
## Només surt si l'opció `sound_cues` està activada.

const DURATION := 2.2
const FADE := 0.5
const ARROWS := ["▲", "►", "▼", "◄"]

var _tween: Tween


func _init() -> void:
	name = "AvisosDeSo"
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor_left = 0.5
	anchor_right = 0.5
	offset_left = -240.0
	offset_right = 240.0
	offset_top = 118.0
	add_theme_font_size_override("font_size", 18)
	add_theme_color_override("font_color", Color(1.0, 0.86, 0.5))
	add_theme_color_override("font_outline_color", Color.BLACK)
	add_theme_constant_override("outline_size", 6)
	modulate.a = 0.0


## Avisa d'un so que surt de `where`. `source` només serveix per trobar l'arbre.
static func notify(source: Node, what: String, where: Vector3) -> void:
	if not GameSettings.access[&"sound_cues"] or not source.is_inside_tree():
		return
	var camera := source.get_viewport().get_camera_3d()
	var hud := source.get_tree().get_first_node_in_group("hud")
	if camera == null or hud == null:
		return
	var cues := hud.get_node_or_null("AvisosDeSo") as SoundCues
	if cues != null:
		cues.display(what, arrow(camera.global_transform, where))


## Fletxa cap a `where`: endavant, dreta, enrere o esquerra.
static func arrow(view: Transform3D, where: Vector3) -> String:
	var local := view.basis.inverse() * (where - view.origin)
	return ARROWS[posmod(roundi(atan2(local.x, -local.z) / (PI * 0.5)), 4)]


func display(what: String, direction: String) -> void:
	text = "%s  %s" % [direction, what]
	modulate.a = 1.0
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_interval(DURATION)
	_tween.tween_property(self, "modulate:a", 0.0, FADE)

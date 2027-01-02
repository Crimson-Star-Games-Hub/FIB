class_name PresaStatus
extends CanvasLayer
## Estat de la batalla de la Presa al HUD: una línia per lloc, amb paraules i
## percentatge (mai només amb color), i una altra amb l'onada o el temps.

## A sota de les Vaines i el pes, a dalt a la dreta.
const TOP := 150.0
const RIGHT := 48.0
const WIDTH := 360.0
const TEXT_SIZE := 15
const HEADER_SIZE := 17
const LAYER := 5
const LOW := 50

var _rows := {}
var _extra: Label
var _forces: Label


func _init() -> void:
	layer = LAYER
	name = "EstatPresa"
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", MenuStyle.box(
		Color(0.03, 0.03, 0.035, 0.62), MenuStyle.GOLD_DIM, 1, 6, Vector2(14, 8)))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = -WIDTH - RIGHT
	panel.offset_right = -RIGHT
	panel.offset_top = TOP
	add_child(panel)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)
	_extra = MenuStyle.label("", HEADER_SIZE, MenuStyle.GOLD)
	_extra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_extra)
	for post in PresaForces.POSTS:
		var row := MenuStyle.label("", TEXT_SIZE, MenuStyle.TEXT)
		row.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(row)
		_rows[post] = row
	_forces = MenuStyle.label("", TEXT_SIZE, MenuStyle.TEXT_MUTED)
	_forces.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_forces)


## `held`: llocs on encara hi ha guarnició enemiga.
func show_front(front: PresaFront, side: String, extra: String, held: Array = []) -> void:
	_extra.text = extra
	for post in PresaForces.POSTS:
		(_rows[post] as Label).text = line(front, post, side, held.has(post))


## Gent que queda a cada bàndol, comptant la que encara no ha entrat.
func show_forces(friends: int, foes: int) -> void:
	_forces.text = "Vosaltres %d · Ells %d" % [friends, foes]


static func line(front: PresaFront, post: StringName, side: String, held := false) -> String:
	var title := PresaGround.post_name(post)
	if side == PresaForces.SIDE_HORDA:
		if front.has_fallen(post):
			return "%s · vostre" % title
		return "%s · %s" % [title, "guarnició confederada" if held else "buit: ves a prendre'l"]
	if front.has_fallen(post):
		return "%s · PERDUT" % title
	var percent := front.percent(post)
	if percent >= 100:
		return "%s · aguanta" % title
	return "%s · %s %d %%" % [title, "cedeix" if percent < LOW else "pressionat", percent]


func close() -> void:
	visible = false

class_name ChampionBar
extends CanvasLayer
## Vida d'un cap (`WarChampion`), a dalt al mig: nom, barra amb els talls de cada fase i el percentatge escrit.

## Per sota de l'ajuda de tecles.
const TOP := 128.0
const WIDTH := 560.0
const HEIGHT := 16.0
const NAME_SIZE := 22
const SHARE_SIZE := 14
const LAYER := 5
const FILL := Color(0.62, 0.17, 0.12)

var _title: Label
var _share: Label
var _bar: ProgressBar


func _init() -> void:
	layer = LAYER
	name = "BarraCap"
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.anchor_left = 0.5
	box.anchor_right = 0.5
	box.offset_left = -WIDTH * 0.5
	box.offset_right = WIDTH * 0.5
	box.offset_top = TOP
	add_child(box)
	_title = MenuStyle.label("", NAME_SIZE, MenuStyle.GOLD)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_title)
	_bar = MenuStyle.bar(Vector2(WIDTH, HEIGHT), FILL)
	box.add_child(_bar)
	_share = MenuStyle.label("", SHARE_SIZE, MenuStyle.TEXT)
	_share.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_share)


func _process(_delta: float) -> void:
	visible = not GameState.modal_open


func show_champion(title: String, share: float, phases: Array[float]) -> void:
	_title.text = title
	_bar.value = _bar.max_value * share
	_share.text = "%d %%" % ceili(share * 100.0)
	if _bar.get_child_count() == 0:
		for cut in phases:
			var mark := ColorRect.new()
			mark.color = MenuStyle.GOLD_DIM
			mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
			mark.position = Vector2(WIDTH * cut, 0.0)
			mark.size = Vector2(2.0, HEIGHT)
			_bar.add_child(mark)

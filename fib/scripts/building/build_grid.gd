extends ScrollContainer
## Quadrícula de peces del catàleg de construcció. Té un nombre fix de targetes
## que es reaprofiten en desplaçar-la: costa igual amb sis peces que amb
## tres-centes. Es fa servir amb `preload`.

signal selected_changed(id: StringName)
## Doble clic en una peça.
signal activated(id: StringName)

const Thumbnails := preload("res://scripts/building/build_thumbnails.gd")
const Card := preload("res://scripts/building/build_card.gd")

const COLUMNS := 4
const GAP := 8.0
const STEP := Card.SIZE + Vector2(GAP, GAP)
## Files de targetes que hi ha de debò: les que es veuen i una de marge.
const POOL_ROWS := 5

var selected: StringName = &""
var ids: Array[StringName] = []
var _zone: BuildZone
var _cards: Array[Card] = []
var _content: Control
var _empty: Label
var _thumbnails: Thumbnails


func _init() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	style_bar(self)
	get_v_scroll_bar().value_changed.connect(_bind_cards)
	_content = Control.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_content)
	for i in range(COLUMNS * POOL_ROWS):
		var card := Card.new()
		card.picked.connect(select)
		card.activated.connect(activated.emit)
		_content.add_child(card)
		_cards.append(card)
	_empty = MenuStyle.label("", 17, MenuStyle.TEXT_MUTED)
	_empty.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_empty.offset_top = 150
	_empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(_empty)
	_thumbnails = Thumbnails.new()
	_thumbnails.rendered.connect(_on_thumbnail)
	add_child(_thumbnails, false, Node.INTERNAL_MODE_BACK)
	visibility_changed.connect(_on_visibility_changed)
	resized.connect(_reveal_selected)


## Barra de desplaçament fina i daurada.
static func style_bar(scroll: ScrollContainer) -> void:
	var bar := scroll.get_v_scroll_bar()
	for state in ["scroll", "grabber", "grabber_highlight", "grabber_pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = MenuStyle.GOLD_DIM if state != "grabber_pressed" else MenuStyle.GOLD
		style.bg_color.a = {"scroll": 0.15, "grabber": 0.7}.get(state, 1.0)
		style.set_corner_radius_all(4)
		style.set_content_margin_all(4)
		bar.add_theme_stylebox_override(state, style)


## Ensenya aquestes peces. Conserva la tria si encara hi és; si no, tria la
## primera. `empty_text` és el que es llegeix quan no n'hi ha cap.
func show_pieces(zone: BuildZone, pieces: Array[StringName], empty_text: String) -> void:
	_zone = zone
	ids = pieces
	_empty.visible = ids.is_empty()
	_empty.text = empty_text
	_content.custom_minimum_size.y = maxf(0.0, ceilf(ids.size() / float(COLUMNS)) * STEP.y - GAP)
	if not ids.has(selected):
		selected = ids[0] if not ids.is_empty() else &""
	_reveal_selected()
	# L'alçada nova del contingut arriba a la barra després de recol·locar-se.
	_reveal_selected.call_deferred()


func select(id: StringName) -> void:
	if id != selected and ids.has(id):
		selected = id
		_reveal_selected()
	selected_changed.emit(selected)


func move_selection(direction: Vector2i) -> void:
	if ids.is_empty():
		return
	var index := maxi(0, ids.find(selected))
	var target := index + direction.x
	if direction.y != 0:
		var row := clampi(_row(index) + direction.y, 0, _row(ids.size() - 1))
		# A una última fila incompleta s'hi arriba igualment.
		target = row * COLUMNS + index % COLUMNS
	select(ids[clampi(target, 0, ids.size() - 1)])


static func _row(index: int) -> int:
	@warning_ignore("integer_division")
	return index / COLUMNS


func _reveal_selected() -> void:
	var index := ids.find(selected)
	if index >= 0:
		var top := _row(index) * STEP.y
		if top < scroll_vertical:
			scroll_vertical = int(top)
		elif top + Card.SIZE.y > scroll_vertical + size.y:
			scroll_vertical = ceili(top + Card.SIZE.y - size.y)
	_bind_cards()


## Reparteix les targetes entre les peces que es veuen ara.
func _bind_cards(_scrolled := 0.0) -> void:
	if _zone == null or not is_visible_in_tree():
		return
	var first := floori(scroll_vertical / STEP.y) * COLUMNS
	var wanted: Array[StringName] = []
	for index in range(first, first + _cards.size()):
		var card := _cards[index % _cards.size()]
		card.visible = index < ids.size()
		if not card.visible:
			continue
		var id := ids[index]
		card.position = Vector2(index % COLUMNS, _row(index)) * STEP
		card.show_piece(id, _zone.stored_count(id), id == selected)
		_mark_blocked(card)
		if card.position.y < scroll_vertical + size.y:
			wanted.append(id)
	_thumbnails.request(wanted)


## El preu surt de la mida del model: fins que no s'ha carregat per fer-ne la
## miniatura no es pregunta, i obrir el catàleg no carrega res de cop.
func _mark_blocked(card: Card) -> void:
	card.set_blocked(Thumbnails.cached(card.id) != null
		and not _zone.build_blocker(card.id).is_empty())


func _on_thumbnail(id: StringName) -> void:
	for card in _cards:
		if card.visible and card.id == id:
			card.refresh_picture()
			_mark_blocked(card)


func _on_visibility_changed() -> void:
	if not is_visible_in_tree():
		_thumbnails.request([] as Array[StringName])

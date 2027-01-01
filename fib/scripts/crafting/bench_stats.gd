class_name BenchStats
extends VBoxContainer
## Barres amb les característiques d'una arma i, si n'hi ha una altra per comparar,
## què hi guanya i què hi perd. El canvi es diu amb color i també amb el signe.

const LABEL_WIDTH := 112.0
const VALUE_WIDTH := 168.0
const BAR_HEIGHT := 9.0
## Nom, format, valor que omple la barra i si és millor com més baix.
const ROWS := [
	["damage", "Mal", "%.1f", 90.0, false],
	["crit", "Crític", "%d%%", 50.0, false],
	["crit_multiplier", "Mal crític", "×%.2f", 4.0, false],
	["rate", "Cadència", "%.1f/s", 12.0, false],
	["magazine", "Carregador", "%d", 45.0, false],
	["reload", "Recàrrega", "%.1f s", 5.0, true],
	["spread", "Dispersió", "%.2f°", 3.0, true],
	["range", "Abast", "%d m", 300.0, false],
	["weight", "Pes", "%.1f kg", 8.0, true],
]
const FIREARM_ONLY := ["magazine", "reload", "spread", "range"]


static func values(def: ItemDef) -> Dictionary:
	return {
		"damage": def.base_damage,
		"crit": def.crit_percent(),
		"crit_multiplier": def.crit_multiplier,
		"rate": Combat.fire_rate(def),
		"magazine": def.magazine_size,
		"reload": def.reload_time,
		"spread": rad_to_deg(ShotModel.spread(def, 0.0, true, false)),
		"range": roundi(Combat.attack_range(def)),
		"weight": def.weight,
	}


func clear() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()


## Ensenya `after`; si `before` no és nul, hi marca la diferència.
func show_weapon(after: ItemDef, before: ItemDef = null) -> void:
	clear()
	if after == null or not after.is_weapon():
		return
	var now := values(after)
	var old := values(before) if before != null else now
	for spec in ROWS:
		if FIREARM_ONLY.has(spec[0]) and not after.has_magazine():
			continue
		add_child(_row(spec, float(old[spec[0]]), float(now[spec[0]])))


func _row(spec: Array, old: float, now: float) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var changed := not is_equal_approx(old, now)
	var better := (now < old) == bool(spec[4])
	var tint := MenuStyle.TEXT
	if changed:
		tint = BenchDetail.GOOD if better else BenchDetail.BAD
	var title := MenuStyle.label(spec[1], 15, MenuStyle.TEXT if changed else MenuStyle.TEXT_MUTED)
	title.custom_minimum_size.x = LABEL_WIDTH
	row.add_child(title)
	var bar := StatBar.new()
	bar.old = clampf(old / spec[3], 0.0, 1.0)
	bar.now = clampf(now / spec[3], 0.0, 1.0)
	bar.change = tint
	bar.custom_minimum_size = Vector2(80, BAR_HEIGHT)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(bar)
	var text := _format(spec[2], now)
	if changed:
		text = "%s → %s" % [_format(spec[2], old), text]
	var value := MenuStyle.label(text, 15, tint)
	value.custom_minimum_size.x = VALUE_WIDTH
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value)
	return row


static func _format(pattern: String, value: float) -> String:
	return pattern % (roundi(value) if pattern.contains("%d") else value)


## Una barra: el tros que es queda, i el que es guanya o es perd.
class StatBar extends Control:
	var old := 0.0
	var now := 0.0
	var change := Color.WHITE

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.55))
		draw_rect(Rect2(0, 0, size.x * minf(old, now), size.y), MenuStyle.GOLD)
		if not is_equal_approx(old, now):
			var from := size.x * minf(old, now)
			var part := Rect2(from, 0, size.x * absf(now - old), size.y)
			draw_rect(part, change if now > old else Color(change, 0.45))
			if now < old:
				draw_rect(part, change, false)

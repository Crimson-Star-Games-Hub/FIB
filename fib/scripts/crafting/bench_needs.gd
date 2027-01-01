class_name BenchNeeds
extends VBoxContainer
## Què demana una feina del banc: l'habilitat, amb una barra que marca el nivell
## que cal, i una fitxa per a cada material amb quants en tens i quants en falten.

const METER_HEIGHT := 12.0
const ICON_SIZE := 34.0


func _init() -> void:
	add_theme_constant_override("separation", 6)


func clear() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()


func show_check(check: Dictionary) -> void:
	clear()
	if check.has("skill_required"):
		_add_skill(check)
	if bool(check.get("spare", false)):
		add_child(MenuStyle.label("Ja la tens a l'armari: muntar-la no gasta res.", 15, BenchDetail.GOOD))
		return
	var rows: Array = check.get("material_rows", [])
	if rows.is_empty():
		return
	add_child(MenuStyle.label("MATERIALS", 14, MenuStyle.GOLD))
	var flow := _flow()
	for row in rows:
		var ok := bool(row.get("ok", false))
		var have := int(row.get("have", 0))
		var need := int(row.get("need", 0))
		flow.add_child(_chip(StringName(row.get("id", &"")), String(row.get("name", "?")),
			"%d / %d" % [have, need] if ok else "%d / %d  ·  en falten %d" % [have, need, need - have],
			BenchDetail.GOOD if ok else BenchDetail.BAD))


## Materials que es recuperen en desmuntar una arma.
func show_yields(check: Dictionary) -> void:
	clear()
	_add_skill(check)
	add_child(MenuStyle.label("RECUPERARÀS", 14, MenuStyle.GOLD))
	var flow := _flow()
	var yields: Dictionary = check.get("yields", {})
	for id in yields:
		var def := ItemDB.by_id(StringName(id))
		flow.add_child(_chip(StringName(id), def.display_name if def != null else String(id),
			"×%d" % int(yields[id]), BenchDetail.GOOD))


func _add_skill(check: Dictionary) -> void:
	var skill := StringName(check.get("skill", Attribute.MECANICA))
	var value := int(check.get("skill_value", GameState.get_attribute(skill)))
	var required := int(check.get("skill_required", 0))
	var ok := value >= required
	var row := HBoxContainer.new()
	add_child(row)
	var title := MenuStyle.label(Attribute.display_name(skill).to_upper(), 14, MenuStyle.GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title)
	row.add_child(MenuStyle.label("Cal %d  ·  en tens %d" % [required, value], 15,
		BenchDetail.GOOD if ok else BenchDetail.BAD))
	var meter := SkillMeter.new()
	meter.value = value / 100.0
	meter.required = required / 100.0
	meter.custom_minimum_size = Vector2(0, METER_HEIGHT)
	add_child(meter)


func _flow() -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	add_child(flow)
	return flow


func _chip(id: StringName, title: String, amount: String, color: Color) -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", MenuStyle.box(
		Color(0.10, 0.095, 0.085, 0.9), color.darkened(0.25), 1, 5, Vector2(9, 5)))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 9)
	panel.add_child(row)
	var def := ItemDB.by_id(id)
	if def != null and def.icon != null:
		row.add_child(MenuStyle.icon_rect(def.icon, ICON_SIZE))
	var texts := VBoxContainer.new()
	texts.add_theme_constant_override("separation", -3)
	row.add_child(texts)
	texts.add_child(MenuStyle.label(title, 15, MenuStyle.TEXT))
	texts.add_child(MenuStyle.label(amount, 14, color))
	return panel


## De 0 a 100: el que tens, i una marca al nivell que es demana.
class SkillMeter extends Control:
	var value := 0.0
	var required := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var ok := value >= required
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.55))
		if not ok:
			draw_rect(Rect2(size.x * value, 0, size.x * (required - value), size.y), Color(BenchDetail.BAD, 0.35))
		draw_rect(Rect2(0, 0, size.x * clampf(value, 0.0, 1.0), size.y), MenuStyle.GOLD)
		var x := clampf(size.x * required, 1.0, size.x - 2.0)
		draw_rect(Rect2(x - 1.0, -3.0, 3.0, size.y + 6.0), MenuStyle.BRIGHT)

class_name BenchSkills
extends HBoxContainer
## Les quatre habilitats que fa servir el banc, a la capçalera. La que demana
## l'entrada triada queda ressaltada. «seg.» és el nivell on s'obren més coses.

const SKILLS: Array[StringName] = [
	Attribute.MECANICA, Attribute.ELECTRONICA, Attribute.MEDICINA, Attribute.SUPERVIVENCIA,
]


func _init() -> void:
	add_theme_constant_override("separation", 8)


func refresh(in_use: StringName) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	for skill in SKILLS:
		var on := skill == in_use
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", MenuStyle.box(
			Color(0.23, 0.18, 0.085, 1.0) if on else Color(0.10, 0.095, 0.085, 0.9),
			MenuStyle.GOLD if on else MenuStyle.GOLD_DIM, 1, 5, Vector2(12, 4)))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		panel.add_child(row)
		row.add_child(MenuStyle.label(Attribute.display_name(skill), 15,
			MenuStyle.TEXT if on else MenuStyle.TEXT_MUTED))
		row.add_child(MenuStyle.label(str(GameState.get_attribute(skill)), 18, MenuStyle.BRIGHT if on else MenuStyle.GOLD))
		var next := Crafting.next_skill_tier(GameState.get_attribute(skill))
		row.add_child(MenuStyle.label("seg. %d" % next if next > 0 else "màxim", 13, MenuStyle.TEXT_MUTED))
		panel.tooltip_text = "Proper tram de receptes i millores"
		add_child(panel)

class_name Rest
extends RefCounted
## Dormir: passa el temps, cura i guarda la partida. Ho fan servir la posada
## d'El Arrabal i els llits del Motel, amb l'efecte `rest` i la condició
## `can_rest` dels diàlegs.

## Part de la salut màxima que torna una hora de son: vuit hores en llit de
## motel no arriben a curar-te del tot si estàs molt ferit.
const HEAL_PER_HOUR := 0.08
## Segons de joc que consumeix cada hora (efectes de la Tiza...).
const SECONDS_PER_HOUR := 60.0
const FADE_SECONDS := 1.4


## Cert si ningú no t'ataca ni et busca ara mateix.
static func is_safe(tree: SceneTree) -> bool:
	for node in tree.get_nodes_in_group("npcs"):
		if node is NPC and (node as NPC).is_hostile() and not (node as NPC).is_dead():
			return false
	for node in tree.get_nodes_in_group("enemies"):
		var enemy := node as Enemy
		if enemy != null and not enemy.is_dead() and (enemy.is_alerted() or enemy.is_in_combat()):
			return false
	return true


## Dorm fins a la pròxima vegada que siguin les `hour`.
static func sleep_until(tree: SceneTree, hour: float) -> void:
	var hours: float = DayNight.hours_until(hour)
	if hours <= 0.0 or not is_safe(tree):
		return
	_fade(tree)
	pass_hours(hours)
	var health: Health = GameState.health
	health.set_current_hp(health.current_hp() + health.max_hp() * HEAL_PER_HOUR * hours)
	SaveGame.request_autosave()


## Hores d'aguantar sense dormir ni beure: passa el temps i es perd una part
## de la salut màxima, però mai no mata.
static func endure(tree: SceneTree, hours: float, hp_share: float) -> void:
	_fade(tree)
	pass_hours(hours)
	var health: Health = GameState.health
	health.set_current_hp(maxf(1.0, health.current_hp() - health.max_hp() * hp_share))


## Fa passar unes hores de cop, dormint o de viatge, amb tot el que hi va lligat.
static func pass_hours(hours: float) -> void:
	DayNight.skip_hours(hours)
	GameState.advance_tiza_effects(hours * SECONDS_PER_HOUR)
	GameState.digestion.tick(hours * SECONDS_PER_HOUR, GameState.health)


static func _fade(tree: SceneTree) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 90
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(black)
	tree.root.add_child(layer)
	var tween := layer.create_tween()
	tween.tween_interval(FADE_SECONDS * 0.4)
	tween.tween_property(black, "color:a", 0.0, FADE_SECONDS * 0.6)
	tween.tween_callback(layer.queue_free)

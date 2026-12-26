@tool
extends McpTestSuite
## Proves de la barra de salut flotant dels enemics (`Enemy`).
##
## Regressió del pedaç del billboard: el material de la barra NO pot fer servir
## `BILLBOARD_ENABLED`. Aquell mode de billboard ignora l'escala no uniforme
## del node i alinea la base amb la de la càmera, de manera que el farciment es
## pintava a amplada total i lliscant cap a la dreta: la barra no reflectia el
## mal rebut i l'enemic moria amb mitja barra daurada encara visible. L'única
## orientació cap a la càmera és la manual de `_update_bar_billboard()`, que
## respecta el `scale` i el `position` del node tal qual.

## Amplada de la barra (ha de seguir la constant de `enemy.gd`).
const BAR_WIDTH := 1.0
## Tolerància numèrica per a les comparacions de posició/escala.
const EPS := 0.0001


func suite_name() -> String:
	return "health_bar"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


## Pare node3D a l'arrel del test, amb neteja automàtica.
func _new_parent() -> Node3D:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	var parent := Node3D.new()
	tree.root.add_child(parent)
	track(parent)
	return parent


func _new_enemy(parent: Node) -> Enemy:
	var enemy := Enemy.new()
	parent.add_child(enemy)
	enemy.setup("Sentinella de prova", 100.0, 0.0, Attribute.ROVELL, 0, 0)
	return enemy


# --- Material i orientació ----------------------------------------------------

func test_bar_material_does_not_use_billboard() -> void:
	# El billboard del material és l'origen del bug: pintava el farciment a
	# amplada total (ignorava el scale.x) i amb el desplaçament invertit.
	var parent := _new_parent()
	if parent == null:
		skip("No hi ha SceneTree disponible")
		return
	var enemy := _new_enemy(parent)
	var fill_mat := enemy._bar_fill.material_override as StandardMaterial3D
	var back_mat := enemy._bar_back.material_override as StandardMaterial3D
	assert_true(fill_mat != null and back_mat != null,
		"Les dues capes han de tenir material propi")
	if fill_mat != null:
		assert_eq(fill_mat.billboard_mode, BaseMaterial3D.BILLBOARD_DISABLED,
			"El farciment no pot fer servir el billboard del material")
		assert_eq(fill_mat.shading_mode, BaseMaterial3D.SHADING_MODE_UNSHADED,
			"El farciment és unshaded per llegir-se sempre igual")
		assert_eq(fill_mat.transparency, BaseMaterial3D.TRANSPARENCY_DISABLED,
			"El farciment ha de ser opac: amb alpha el fons el tapava en desplaçar-se")
	if back_mat != null:
		assert_eq(back_mat.billboard_mode, BaseMaterial3D.BILLBOARD_DISABLED,
			"El fons no pot fer servir el billboard del material")
		assert_eq(back_mat.transparency, BaseMaterial3D.TRANSPARENCY_DISABLED,
			"El fons ha de ser opac per no barrejar-se amb el farciment")


func test_bar_faces_the_camera_manually() -> void:
	# Sense billboard de material, l'encarament cap a la càmera el fa
	# `_update_bar_billboard()`; ha d'existir i córrer a `_physics_process`.
	var text := _read_text("res://scripts/enemy.gd")
	assert_contains(text, "_update_bar_billboard()",
		"Cal el billboard manual de l'arrel de la barra")
	assert_contains(text, "func _physics_process(delta: float) -> void:",
		"Cal el _physics_process de l'enemic")
	var physics := text.substr(text.find("func _physics_process"))
	var turn := physics.find("_find_and_attack_player(delta)")
	var billboard := physics.find("_update_bar_billboard()")
	assert_true(turn >= 0 and billboard >= 0 and billboard > turn,
		"El billboard s'ha d'actualitzar DESPRÉS de girar l'enemic (si no, va un frame al darrere)")


# --- Farciment ancorat a la vora esquerra --------------------------------------

func test_fill_tracks_health_ratio_exactly() -> void:
	var parent := _new_parent()
	if parent == null:
		skip("No hi ha SceneTree disponible")
		return
	var enemy := _new_enemy(parent)
	assert_false(enemy._bar_root.visible,
		"A plena salut la barra no es veu")
	# Dues tandes de mal conegudes: 100 -> 55.
	enemy.take_damage(Attribute.ROVELL, 25.0)
	enemy.take_damage(Attribute.ROVELL, 20.0)
	var ratio: float = enemy.health_ratio()
	assert_true(absf(ratio - 0.55) < EPS,
		"El test parteix d'un 55%% de vida (real: %.3f)" % ratio)
	assert_true(absf(enemy._bar_fill.scale.x - ratio) < EPS,
		"L'amplada del farciment és exactament la fracció de vida")
	assert_true(
		absf(enemy._bar_fill.position.x - BAR_WIDTH * (1.0 - ratio) * 0.5) < EPS,
		"El desplaçament del farciment segueix la fracció de vida")
	assert_true(enemy._bar_root.visible,
		"Amb vida perduda la barra es veu")


func test_fill_stays_anchored_on_the_screen_left_edge() -> void:
	# Amb el `look_at` de l'arrel apuntant el -Z cap a la càmera, el +X local
	# és la vora ESQUERRA en pantalla: el farciment s'ha d'ancorar allí i
	# encongir-se des de la dreta, passi el que passi amb la vida.
	var parent := _new_parent()
	if parent == null:
		skip("No hi ha SceneTree disponible")
		return
	var enemy := _new_enemy(parent)
	for damage: float in [10.0, 10.0, 10.0, 25.0, 9.0]:
		enemy.take_damage(Attribute.ROVELL, damage)
		var scale_x: float = enemy._bar_fill.scale.x
		var pos_x: float = enemy._bar_fill.position.x
		# Vora esquerra del farciment = posició + amplada/2 (extrem +X).
		var left_edge := pos_x + scale_x * BAR_WIDTH * 0.5
		assert_true(absf(left_edge - BAR_WIDTH * 0.5) < EPS,
			"La vora esquerra del farciment no es mou (a %.1f PV: %.4f)" % [
				enemy.health.current_hp(), left_edge,
			])


func test_fill_disappears_when_the_enemy_dies() -> void:
	var parent := _new_parent()
	if parent == null:
		skip("No hi ha SceneTree disponible")
		return
	var enemy := _new_enemy(parent)
	enemy.take_damage(Attribute.ROVELL, 999.0)
	assert_true(enemy.is_dead(), "L'enemic ha de morir amb mal letal")
	# `become_corpse` s'executa diferit en morir; el test el crida directament
	# per comprovar que la barra queda amagada al cadàver.
	enemy.become_corpse()
	assert_false(enemy._bar_root.visible,
		"En morir la barra desapareix, encara que quedi un fil de farciment")
	assert_true(enemy._bar_fill.scale.x < 0.01,
		"En morir el farciment no ha d'ocupar amplada visible")


func test_mutant_dog_bar_inherits_the_fix() -> void:
	# El gos mutant reubica la barra però hereta les capes: el seu material
	# tampoc no pot fer servir el billboard del material.
	var parent := _new_parent()
	if parent == null:
		skip("No hi ha SceneTree disponible")
		return
	var dog := MutantDog.new()
	parent.add_child(dog)
	dog.setup("Gos de prova", 40.0, 0.0, Attribute.PLOM, 0, 0)
	var fill_mat := dog._bar_fill.material_override as StandardMaterial3D
	if fill_mat == null:
		assert_true(false, "El gos ha de tenir farciment de barra")
		return
	assert_eq(fill_mat.billboard_mode, BaseMaterial3D.BILLBOARD_DISABLED,
		"La barra del gos hereta el material sense billboard")
	dog.take_damage(Attribute.PLOM, 10.0)
	assert_true(absf(dog._bar_fill.scale.x - 0.75) < EPS,
		"El farciment del gos també segueix la fracció de vida")

func test_mutant_dog_bar_low_health_stays_visible_and_opaque() -> void:
	# Regressió: amb TRANSPARENCY_ALPHA, en desplaçar-se el farciment cap
	# a l'esquerra el seu centre quedava més lluny de la càmera que el del
	# fons i Godot dibuixava el fons al damunt: la barra desapareixia de cop.
	var parent := _new_parent()
	if parent == null:
		skip("No hi ha SceneTree disponible")
		return
	var dog := MutantDog.new()
	parent.add_child(dog)
	dog.setup("Gos de prova", 40.0, 0.0, Attribute.PLOM, 0, 0)
	var fill_mat := dog._bar_fill.material_override as StandardMaterial3D
	var back_mat := dog._bar_back.material_override as StandardMaterial3D
	assert_true(fill_mat != null and back_mat != null, "El gos ha de tenir les dues capes")
	if fill_mat != null:
		assert_eq(fill_mat.transparency, BaseMaterial3D.TRANSPARENCY_DISABLED,
			"El farciment del gos ha de ser opac")
	if back_mat != null:
		assert_eq(back_mat.transparency, BaseMaterial3D.TRANSPARENCY_DISABLED,
			"El fons del gos ha de ser opac")
	dog.take_damage(Attribute.PLOM, 30.0)
	assert_true(absf(dog._bar_fill.scale.x - 0.25) < EPS,
		"El gos ha de marcar un quart de vida")
	assert_true(dog._bar_root.visible, "Amb vida baixa la barra del gos s'ha de veure")
	var left_edge: float = dog._bar_fill.position.x + dog._bar_fill.scale.x * BAR_WIDTH * 0.5
	assert_true(absf(left_edge - BAR_WIDTH * 0.5) < EPS,
		"El farciment amb poca vida continua ancorat a la vora esquerra")
	assert_true(dog._bar_fill.position.z < dog._bar_back.position.z,
		"El farciment ha d'anar per davant del fons")

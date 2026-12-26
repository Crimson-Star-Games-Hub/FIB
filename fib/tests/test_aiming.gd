@tool
extends McpTestSuite
## Tests d'apuntar (ADS): acció del botó dret, zoom de la càmera i postura
## centrada del viewmodel. Les armes de foc fan un zoom marcat i la Quitapenas
## un de lleu; el bloqueig cos a cos no canvia.

const PROJECT := "res://project.godot"
const PLAYER_SCRIPT := "res://scripts/player.gd"
const VIEWMODEL_SCRIPT := "res://scripts/weapon_viewmodel.gd"
const HUD_SCRIPT := "res://scripts/hud.gd"
const LOADING_SCRIPT := "res://scripts/loading_screen.gd"
const PlayerScript := preload("res://scripts/player.gd")
const ViewmodelScript := preload("res://scripts/weapon_viewmodel.gd")


func suite_name() -> String:
	return "aiming"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


## El botó dret ha de tenir una acció pròpia per apuntar.
func test_aim_action_is_bound() -> void:
	assert_true(InputMap.has_action("aim"), "Falta l'acció aim a l'InputMap")
	if not InputMap.has_action("aim"):
		return

	var bound := false
	for event in InputMap.action_get_events("aim"):
		if event is InputEventMouseButton:
			if (event as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
				bound = true
	assert_true(bound, "L'acció aim ha de respondre al botó dret del ratolí")
	assert_contains(_read_text(PROJECT), "aim={", "Cal declarar aim a project.godot")


## El jugador apunta amb les armes a distància: zoom marcat amb les de foc i
## lleu amb la Quitapenas. Les cos a cos bloquegen.
func test_player_aims_with_ranged_weapons() -> void:
	var text := _read_text(PLAYER_SCRIPT)
	assert_contains(text, "AIM_FOV_FACTOR", "El zoom d'apuntar ha de ser una constant")
	assert_contains(text, "THROW_AIM_FOV_FACTOR", "La Quitapenas ha de tenir un zoom més lleu")
	assert_contains(text, "AIM_LERP", "La transició del zoom ha de ser suau")
	assert_contains(text, "Input.is_action_pressed(\"aim\")",
		"L'apuntat s'ha de mantenir amb el botó dret")
	assert_contains(text, "not Combat.is_melee(weapon)",
		"Només les armes a distància han d'apuntar")
	assert_contains(text, "func _aim_fov_factor", "Cal triar el zoom segons l'arma")
	assert_contains(text, "_viewmodel.set_aiming", "El viewmodel ha de rebre l'estat d'apuntar")
	assert_contains(text, "func is_aiming", "Cal poder consultar si el jugador apunta")

	assert_false(Combat.is_melee(ItemDB.quitapenas()), "La Quitapenas és a distància")
	var player = PlayerScript.new()
	assert_true(
		absf(player._aim_fov_factor(ItemDB.pistola_plom()) - PlayerScript.AIM_FOV_FACTOR) < 0.001,
		"La pistola ha de fer el zoom d'apuntar normal"
	)
	assert_true(
		absf(player._aim_fov_factor(ItemDB.quitapenas()) - PlayerScript.THROW_AIM_FOV_FACTOR) < 0.001,
		"La Quitapenas ha de fer un zoom més lleu"
	)
	assert_true(
		PlayerScript.THROW_AIM_FOV_FACTOR > PlayerScript.AIM_FOV_FACTOR,
		"El zoom de la Quitapenas ha de ser més suau que el de les armes de foc"
	)
	player.free()


## Les postures del viewmodel: apuntar centra l'arma i no trepitja el bloqueig.
func test_viewmodel_aim_posture() -> void:
	var text := _read_text(VIEWMODEL_SCRIPT)
	assert_contains(text, "AIM_POS", "La postura d'apuntar ha de ser una constant")
	assert_contains(text, "AIM_ROT", "La rotació d'apuntar ha de ser una constant")
	assert_contains(text, "THROW_AIM_POS", "La Quitapenas ha de tenir una postura d'apuntar pròpia")
	assert_contains(text, "THROW_AIM_ROT", "La Quitapenas s'ha d'inclinar en apuntar")
	assert_contains(text, "THROW_MODEL_SCALE", "El model de la Quitapenas s'ha de reduir")
	assert_contains(text, "func set_aiming", "El viewmodel ha de tenir set_aiming")
	assert_contains(text, "func is_aiming", "El viewmodel ha de poder reportar si apunta")
	assert_contains(text, "_posture_pos", "L'animació d'atac ha de sortir de la postura activa")
	# L'apuntat no ha de tornar a pujar la pistola fins a tapar la pantalla.
	assert_true(ViewmodelScript.AIM_POS.y <= -0.10, "La pistola ha d'apuntar per sota del centre")
	assert_true(ViewmodelScript.AIM_POS.z <= -0.40, "La pistola ha d'estar prou lluny de la càmera")
	assert_true(ViewmodelScript.THROW_MODEL_SCALE < 1.0, "La Quitapenas s'ha de veure més petita")

	var vm = ViewmodelScript.new()
	vm._melee = false
	vm.set_aiming(true)
	assert_true(vm.is_aiming(), "Una arma de foc ha de poder apuntar")
	vm._melee = true
	vm.set_blocking(true)
	assert_true(vm.is_blocking(), "Amb una arma cos a cos s'ha de poder bloquejar")
	vm.set_aiming(true)
	assert_false(vm.is_aiming(), "El bloqueig ha de tenir prioritat sobre l'apuntat")
	vm.set_blocking(false)
	vm.set_aiming(true)
	assert_false(vm.is_aiming(), "Una arma cos a cos no ha d'apuntar")

	# La Quitapenas apunta, però amb una postura diferent de la pistola.
	vm._melee = false
	vm._throwable = true
	vm.set_aiming(true)
	assert_true(vm.is_aiming(), "La Quitapenas ha de poder apuntar")
	assert_true(
		vm._posture_pos().distance_to(ViewmodelScript.AIM_POS) > 0.01,
		"La Quitapenas no ha de fer servir la postura de la pistola"
	)
	assert_true(
		vm._posture_pos().y < ViewmodelScript.AIM_POS.y,
		"La Quitapenas ha de quedar més avall que la pistola"
	)
	vm.free()


## El HUD i la pantalla de càrrega han d'ensenyar la nova mecànica.
func test_aim_hint_and_tip() -> void:
	var hud := _read_text(HUD_SCRIPT)
	assert_contains(hud, "bloquejar/apuntar", "El recordatori de tecles ha de mencionar l'apuntat")
	var tips := _read_text(LOADING_SCRIPT)
	assert_contains(tips, "PUNTERIA", "Cal un consell sobre apuntar amb armes de foc")
	assert_contains(tips, "botó dret", "El consell ha d'explicar com s'apunta")

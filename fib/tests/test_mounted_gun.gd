@tool
extends McpTestSuite
## Servir una arma fixa (metralladora muntada): la teva arma i els braços no
## es veuen, l'atac no dispara la teva arma equipada i en baixar torna tot.

const PLAYER_SCENE := "res://scenes/player.tscn"

var _host: Node3D
var _player: CharacterBody3D


func suite_name() -> String:
	return "mounted_gun"


func setup() -> void:
	GameState.start_new_character("Prova", GameState.GENDER_MALE)
	GameState.clear_modals()
	_host = Node3D.new()
	track(_host)
	(Engine.get_main_loop() as SceneTree).root.add_child(_host)
	_player = load(PLAYER_SCENE).instantiate()
	track(_player)
	_host.add_child(_player)


func teardown() -> void:
	GameState.start_intro_character()
	GameState.clear_modals()


func test_the_mounted_gun_hides_the_weapon_and_blocks_own_attack() -> void:
	var pistol := ItemDB.by_id(&"pistola_plom")
	assert_true(pistol != null and pistol.has_magazine(), "Cal una pistola amb carregador")
	assert_true(GameState.add_item(pistol), "La pistola ha d'entrar a l'inventari")
	assert_true(GameState.equip(pistol), "La pistola s'ha d'equipar")
	assert_true(_player._viewmodel.visible, "Amb l'arma equipada, el viewmodel es veu")
	var gun := WarMachineGun.place(_host, Vector3(2000, 0, 2000), 0.0)
	assert_true(gun.player_mount(), "El jugador s'ha d'asseure a la metralladora")
	assert_true(_player._mounted)
	assert_false(_player._viewmodel.visible, "Servint la metralladora no es veu la seva arma ni els braços")
	var rounds := GameState.rounds_in_magazine(pistol)
	_player._try_attack()
	_player._try_reload()
	_player._try_throw()
	assert_eq(GameState.rounds_in_magazine(pistol), rounds, "L'atac no gasta bales de l'arma equipada")
	assert_false(_player._reloading, "Servint la metralladora no s'inicia cap recàrrega")
	GameState.equip(pistol)
	assert_false(_player._viewmodel.visible, "Canviar d'arma amb la metralladora a les mans no torna a mostrar el viewmodel")
	gun.player_dismount()
	assert_false(_player._mounted)
	assert_true(_player._viewmodel.visible, "En baixar, l'arma equipada torna a la vista")

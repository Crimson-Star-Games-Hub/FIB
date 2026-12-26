@tool
extends McpTestSuite
## Tests de la ràdio (autoload `Radio`) i de la pantalla de tria de cançons.

const SCRIPT_PATH := "res://scripts/radio.gd"
const TMP_PATH := "user://test_radio.cfg"


func suite_name() -> String:
	return "radio"


func _make() -> Node:
	var radio: Node = load(SCRIPT_PATH).new()
	radio.auto_save = false
	track(radio)
	return radio


func _disable_all(radio: Node) -> void:
	radio.set_all_songs_enabled(false, &"senyal_extranya")


func test_station_registry_and_scan() -> void:
	var radio := _make()
	assert_eq(radio.station_ids().size(), 2, "Hi ha dues emissores: Senyal Extranya i Anys Daurats")
	assert_eq(radio.station_name(&"senyal_extranya"), "Senyal Extranya")
	var songs: Array[String] = radio.station_songs(&"senyal_extranya")
	assert_gt(songs.size(), 0, "Senyal Extranya ha de tenir cançons")
	for song in songs:
		assert_true(song.ends_with(".mp3"), "Les cançons han de ser fitxers d'àudio")
		assert_true(radio.is_song_enabled(song), "Per defecte totes les cançons estan activades")
	assert_eq(radio.enabled_songs(&"senyal_extranya").size(), songs.size())


func test_toggle_song() -> void:
	var radio := _make()
	var songs: Array[String] = radio.station_songs(&"senyal_extranya")
	var first := songs[0]
	radio.set_song_enabled(first, false)
	assert_false(radio.is_song_enabled(first))
	assert_eq(radio.enabled_songs().size(), songs.size() - 1)
	radio.set_song_enabled(first, true)
	assert_true(radio.is_song_enabled(first))
	assert_eq(radio.enabled_songs().size(), songs.size())
	# Una ruta que no és de l'emissora no es pot tocar.
	radio.set_song_enabled("res://no_existeix.mp3", false)
	assert_eq(radio.disabled_songs().size(), 0)


func test_pick_respects_enabled_and_exclude() -> void:
	var radio := _make()
	var songs: Array[String] = radio.station_songs(&"senyal_extranya")
	_disable_all(radio)
	assert_eq(radio.pick_random_song(), "", "Sense cançons activades no n'hi ha cap")
	radio.set_song_enabled(songs[0], true)
	assert_eq(radio.pick_random_song(), songs[0])
	assert_eq(radio.pick_random_song(songs[0]), songs[0], "Si només n'hi ha una, es repeteix")
	radio.set_song_enabled(songs[1], true)
	for i in range(20):
		assert_ne(radio.pick_random_song(songs[0]), songs[0], "No ha de repetir la cançó exclosa")


func test_selection_persistence_roundtrip() -> void:
	var radio := _make()
	var songs: Array[String] = radio.station_songs(&"senyal_extranya")
	radio.set_song_enabled(songs[0], false)
	assert_eq(radio.save_selection(TMP_PATH), OK)
	var radio2 := _make()
	assert_eq(radio2.load_selection(TMP_PATH), OK)
	assert_false(radio2.is_song_enabled(songs[0]))
	assert_true(radio2.is_song_enabled(songs[1]))
	var abs_path := ProjectSettings.globalize_path(TMP_PATH)
	DirAccess.remove_absolute(abs_path)


func test_load_missing_file_keeps_all_enabled() -> void:
	var radio := _make()
	_disable_all(radio)
	var err: Error = radio.load_selection("user://no_existeix_radio.cfg")
	assert_ne(err, OK)
	for song in radio.station_songs():
		assert_true(radio.is_song_enabled(song), "Sense arxiu, tot queda activat")


func test_set_all_songs_enabled() -> void:
	var radio := _make()
	var total: int = radio.station_songs().size()
	radio.set_all_songs_enabled(false)
	assert_eq(radio.enabled_songs().size(), 0)
	assert_eq(radio.disabled_songs().size(), total)
	radio.set_all_songs_enabled(true)
	assert_eq(radio.enabled_songs().size(), total)
	assert_eq(radio.disabled_songs().size(), 0)


func test_song_title() -> void:
	var script = load(SCRIPT_PATH)
	assert_eq(script.song_title("res://assets/Music/Senyal Extranya/01 Caminito.mp3"), "01 Caminito")


func test_volume_uses_music_bus_without_double_attenuation() -> void:
	var radio := _make()
	# El reproductor només aplica el ducking de diàleg/ambient; el volum base
	# viu al bus Music perquè no es multipliqui dues vegades.
	assert_eq(radio._target_db(), 0.0)
	var music_bus := AudioServer.get_bus_index("Music")
	assert_true(music_bus >= 0, "Hi ha d'haver un bus Music")
	var previous := GameSettings.music_volume
	var previous_auto := GameSettings.auto_save
	GameSettings.auto_save = false
	GameSettings.set_music_volume(0.5)
	assert_true(
		absf(AudioServer.get_bus_volume_db(music_bus) - linear_to_db(0.5)) < 0.05,
		"El volum de la música ha d'aplicar-se al bus Music"
	)
	GameSettings.set_music_volume(previous)
	GameSettings.auto_save = previous_auto


func test_station_screen_lists_and_toggles() -> void:
	var radio := _make()
	var screen := RadioStationScreen.new()
	screen.radio = radio
	Engine.get_main_loop().root.add_child(screen)
	track(screen)
	screen.open(&"senyal_extranya")
	assert_true(screen.visible, "La pantalla s'ha d'obrir")
	assert_eq(screen._title.text, "SENYAL EXTRANYA")
	var songs: Array[String] = radio.station_songs(&"senyal_extranya")
	assert_eq(screen._list.get_child_count(), songs.size(), "Hi ha d'haver una fila per cançó")
	assert_eq(
		screen._count.text,
		"%d de %d cançons activades" % [songs.size(), songs.size()]
	)
	var first := screen._list.get_child(0) as CheckButton
	assert_true(first.button_pressed)
	first.button_pressed = false
	assert_false(radio.is_song_enabled(songs[0]), "Desmarcar la casella desactiva la cançó")
	assert_eq(
		screen._count.text,
		"%d de %d cançons activades" % [songs.size() - 1, songs.size()]
	)
	screen._on_all_pressed()
	assert_true(radio.is_song_enabled(songs[0]))
	screen._on_none_pressed()
	assert_eq(radio.enabled_songs().size(), 0)
	screen.close()
	assert_false(screen.visible)


func test_dialogue_ducking_lowers_volume() -> void:
	var radio := _make()
	var previous := GameSettings.music_volume
	GameSettings.music_volume = 0.5
	assert_false(radio.is_dialogue_active())
	var normal_db: float = radio._target_db()
	radio.set_dialogue_active(true)
	assert_true(radio.is_dialogue_active())
	assert_true(radio.in_dialogue)
	assert_true(radio._target_db() < normal_db, "En diàleg la música ha de sonar més fluixa")
	radio.set_dialogue_active(false)
	assert_false(radio.is_dialogue_active())
	assert_eq(radio._target_db(), normal_db, "En tancar el diàleg es restaura el volum")
	GameSettings.music_volume = previous


func test_ambient_ducking_lowers_music_softly() -> void:
	var radio := _make()
	var script = load(SCRIPT_PATH)
	var constants: Dictionary = script.get_script_constant_map()
	var scale := float(constants.get("AMBIENT_VOLUME_SCALE", 0.0))
	assert_true(scale > 0.0 and scale < 1.0,
		"El volum ambiental ha de ser una reducció suau, no un silenci")
	var previous := GameSettings.music_volume
	GameSettings.music_volume = 0.5
	var normal_db: float = radio._target_db()
	radio.set_ambient_active(true)
	assert_true(radio.is_ambient_active())
	assert_true(radio.is_ambient_ducked())
	assert_true(radio._target_db() < normal_db, "Amb un so ambiental la música ha de baixar")
	var ambient_db: float = radio._target_db()
	radio.set_dialogue_active(true)
	assert_true(radio._target_db() < ambient_db,
		"Un diàleg encara ha de baixar més la música que un esdeveniment ambiental")
	radio.set_dialogue_active(false)
	radio.set_ambient_active(false)
	assert_false(radio.is_ambient_active())
	assert_eq(radio._target_db(), normal_db, "En acabar l'ambient es restaura el volum")
	GameSettings.music_volume = previous

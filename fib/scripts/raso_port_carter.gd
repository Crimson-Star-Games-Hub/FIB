extends Node3D
## El traginer que baixa del port amb l'encàrrec de la ventera: és la via principal per saber que l'Alcalde ha mort
## a la [[Venta del Contador]]. Espera a la Plaça Major d'El Raso fins que el jugador rep la notícia (d'ell o de
## qualsevol altre) i crida qui passa a prop. El crea `raso_npc_spawner.gd`. Vegeu [[Missions principals]].

const ID := &"raso_traginer_port"
const SPOT := Vector3(8.0, 0.1, -17.0)
## De cara a l'Ajuntament, d'on surt la majoria de la gent.
const YAW := 0.0
## Des d'aquí crida; per parlar-hi cal acostar-se més.
const CALL_RADIUS := 13.0
const CALL_LINE := "Ei! Ets d'El Raso? Porto un encàrrec del port."
const CALL_SECONDS := 5.0
## Si la notícia arriba amb el jugador a la plaça, no hi pot sortir del no-res: hi serà quan torni.
const MIN_APPEAR_DISTANCE := 45.0

var _driver: NPC


static func is_waiting() -> bool:
	return bool(DialogueManager.get_flag(DialogueManager.MAYOR_AMBUSH_FLAG, false)) \
		and not bool(DialogueManager.get_flag(DialogueManager.MAYOR_NEWS_FLAG, false)) \
		and not bool(DialogueManager.get_flag("alcalde_mort", false))


static func sheet() -> Dictionary:
	return {
		"id": "TraginerPort", "display_name": "Traginer", "dialogue_id": &"traginer_port", "faction": &"",
		"style_profile": CharacterStyleLibrary.habitant_profile(6107),
		"position": SPOT, "yaw": YAW, "sleeps_at_night": false, "detection_radius": 4.2,
		"persistent_id": ID, "death_flag": &"raso_traginer_port_mort",
	}


func _ready() -> void:
	DialogueManager.resolve_mayor_ambush()
	if is_waiting():
		_appear()
	else:
		DialogueManager.flag_changed.connect(_on_flag)


func _on_flag(flag: String, _value: Variant) -> void:
	if flag != DialogueManager.MAYOR_AMBUSH_FLAG or _driver != null or not is_waiting():
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null or player.global_position.distance_to(SPOT) > MIN_APPEAR_DISTANCE:
		_appear()


func _appear() -> void:
	_driver = get_parent().call("spawn_npc", sheet())
	if _driver == null or _driver.is_dead():
		return
	var area := Area3D.new()
	area.name = "CridaDelTraginer"
	area.collision_layer = 0
	area.collision_mask = 1
	area.position = SPOT
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	(shape.shape as SphereShape3D).radius = CALL_RADIUS
	area.add_child(shape)
	area.body_entered.connect(_on_passer_by)
	add_child(area)


func _on_passer_by(body: Node3D) -> void:
	if not body.is_in_group("player") or not is_waiting() or not is_instance_valid(_driver) \
			or _driver.is_dead() or _driver.is_hostile():
		return
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_subtitle"):
		hud.show_subtitle(_driver.display_name, CALL_LINE, CALL_SECONDS)

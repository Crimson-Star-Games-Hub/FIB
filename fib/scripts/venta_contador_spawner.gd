extends "res://scripts/npc_roster_spawner.gd"
## La gent de la **Venta del Contador**: la ventera i, si l'Alcalde ja hi ha fet l'última nit, el seu cos i el que
## queda del setge (`venta_contador_siege.gd`). Vegeu [[Missions principals]].

const Siege := preload("res://scripts/venta_contador_siege.gd")
const QUIET_POS := Vector3(22.2, 0.05, -8.3)
## Després del setge, escombra teules a l'era.
const SWEEP_POS := Vector3(13.4, 0.05, -12.6)
## Des d'aquí ja es veu qui seu a la porta: comença `rastre_alcalde` si ningú no n'havia parlat abans.
const SIGHT_RADIUS := 15.0


func _ready() -> void:
	var fell := has_fallen()
	super()
	if not fell:
		return
	var siege := Siege.new()
	siege.name = "Setge"
	add_child(siege)
	if not DialogueManager.get_flag(DialogueManager.MAYOR_NEWS_FLAG, false):
		_watch_the_door()


## L'Alcalde ha mort aquí. Resol abans l'emboscada: una partida desada pot arribar-hi amb el termini ja vençut.
static func has_fallen() -> bool:
	return DialogueManager.resolve_mayor_ambush() and not bool(DialogueManager.get_flag("alcalde_mort", false))


func _watch_the_door() -> void:
	var area := Area3D.new()
	area.name = "VeureElCos"
	area.collision_layer = 0
	area.collision_mask = 1
	area.position = DialogueManager.MAYOR_CORPSE_POS
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	(shape.shape as SphereShape3D).radius = SIGHT_RADIUS
	area.add_child(shape)
	area.body_entered.connect(func(body: Node3D) -> void:
		if body.is_in_group("player"):
			DialogueManager.set_flag(DialogueManager.MAYOR_NEWS_FLAG, true)
			area.queue_free())
	add_child(area)


func persistent_prefix() -> String:
	return "venta_contador"


func defaults() -> Dictionary:
	return {"faction": &"", "sleeps_at_night": false, "detection_radius": 4.0}


func roster() -> Array:
	var fell := has_fallen()
	var out: Array = [{
		"id": "Ventera", "display_name": "Ventera", "model_id": &"casco_vecina", "dialogue_id": &"ventera",
		"position": SWEEP_POS if fell else QUIET_POS, "yaw": PI * 0.75 if fell else 0.0,
	}]
	if fell and not bool(DialogueManager.get_flag("alcalde_enterrat", false)):
		out.append({
			"id": "AlcaldeVenta", "display_name": "Alcalde", "model_id": &"alcalde", "dialogue_id": &"alcalde",
			"position": DialogueManager.MAYOR_CORPSE_POS, "yaw": DialogueManager.MAYOR_CORPSE_YAW,
			"persistent_id": DialogueManager.MAYOR_CORPSE_ID, "death_flag": &"alcalde_bosc_mort",
			"spawn_as_corpse": true, "corpse_pose": &"assegut",
			"carried_items": [&"itinerari_alcalde"], "drops_weapon": true,
		})
	return out

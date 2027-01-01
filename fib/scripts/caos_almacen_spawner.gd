extends "res://scripts/npc_roster_spawner.gd"
## Personatges de l'**Almacén de la Estación**: el Preso del Almacén, tancat a la
## gàbia de ferro del sud-est del magatzem, i el guarda de la Horda que el vigila.
## El diàleg del Preso permet alliberar-lo: surt caminant de la gàbia i, a partir
## de la visita següent, viu a les Adoberies del Casco Viejo (`caos_casco_spawner.gd`).
## El guarda és un home, no una sentinella: la Horda no té màquines. I no
## és de la Horda: és un guarda local dels traficants que venen els presos
## de la gàbia —deutors i gent caiguda del Casco— a qui els compri.

const CageScript := preload("res://scripts/caos_almacen_cage.gd")

## Fitxa del Preso, compartida amb el Casco Viejo (allà canvia el lloc).
const PRISONER := {
	"id": "PresoDelAlmacen", "display_name": "Preso del Almacén",
	"model_id": &"estacion_prisionero", "dialogue_id": &"estacion_preso_almacen",
	"faction": &"arrabal", "position": Vector3(9.0, 0.2, 5.6), "yaw": PI * 0.5,
	"sleeps_at_night": false, "detection_radius": 4.8,
	"persistent_id": &"almacen_preso", "death_flag": &"almacen_preso_mort",
}
## Per on surt de la gàbia i on espera, ja lliure, mentre el jugador hi és.
const CAGE_EXIT: Array[Vector3] = [Vector3(8.2, 0.2, 6.45), Vector3(6.2, 0.0, 6.45)]
const FREE_SPOT := Vector3(3.0, 0.0, 5.0)

## El guarda de la gàbia. Es queda encara que el Preso ja sigui lliure.
const GUARD := {
	"id": "GuardaDelAlmacen", "display_name": "Guarda del Almacén",
	"model_id": &"estacion_horda", "dialogue_id": &"estacion_horda",
	"faction": &"arrabal", "position": Vector3(5.2, 0.0, 6.9), "yaw": -PI * 0.5,
	"sleeps_at_night": false, "detection_radius": 5.5,
}


func roster() -> Array:
	if DialogueManager.get_flag(CageScript.FREED_FLAG, false) \
			and not GameState.is_enemy_dead(PRISONER["persistent_id"]):
		return [GUARD]
	return [PRISONER, GUARD]


func _ready() -> void:
	super()
	DialogueManager.flag_changed.connect(_on_flag_changed)


func _on_flag_changed(flag: String, value: Variant) -> void:
	if flag != CageScript.FREED_FLAG or not bool(value) or _npcs.is_empty():
		return
	if not _npcs[0].is_dead():
		_npcs[0].move_post(FREE_SPOT, PI, CAGE_EXIT)

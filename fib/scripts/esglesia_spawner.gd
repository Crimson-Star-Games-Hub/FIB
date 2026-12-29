extends Node3D
## NPCs de l'**interior de l'església de El Raso**.
##
##   - **Rector Andrés**, el capellà catòlic, darrere de l'altar major: és
##     l'únic personatge únic que hi és sempre.
##   - **Pilar** (única del Raso) i els **Habitants del Raso** genèrics,
##     quiets als bancs/passadís mirant cap a l'altar, durant les hores de
##     pregària (`RasoCommunity.PRAYER_PERIODS`). La resta del dia són al
##     carrer i a la nit dormen a casa.
##   - Durant l'**assemblea de Successió** (`RasoCommunity.church_assembly_pending()`:
##     acte públic o proclamació final del Rector Andrés pendents), tota la
##     congregació és a l'església a qualsevol hora, també de nit, i s'hi queda
##     fins que el jugador surt de l'escena.
##
## Els habitants genèrics comparteixen nom («Habitant del Raso») i agafen
## gènere, pentinat, to de pell i roba post-apocalíptica de la seva llavor,
## així que el mateix individu té el mateix aspecte aquí i a `raso.tscn`.
##
## Tots tenen `persistent_id` i persistència de mort: si moren, el cadàver queda a
## l'escena on han caigut i no tornen a aparèixer vius en revisit El Raso.

const CommunityScript := preload("res://scripts/raso_community.gd")
const NpcFactoryScript := preload("res://scripts/npc_factory.gd")

const PRIEST_NAME := "Rector Andrés"
const PRIEST_POSITION := Vector3(0.0, 0.60, -14.4)
const PRIEST_YAW := PI
const PRIEST_PERSISTENT_ID := &"esglesia_capella"
const PRIEST_DEATH_FLAG := &"andres_mort"
const PILAR_PERSISTENT_ID := &"pilar"
const PILAR_DEATH_FLAG := &"pilar_morta"

var capella: NPC
## Cert si l'escena s'ha obert (o ha passat) en mode assemblea: la congregació
## hi és tota independentment de l'hora i no marxa fins que es descarrega
## l'escena.
var assembly_active := false
## Congregants creats en aquesta escena (per poder-los forçar a ser presents
## si l'assemblea s'activa amb l'escena ja oberta).
var _congregation: Array = []


func _ready() -> void:
	assembly_active = CommunityScript.church_assembly_pending()
	_connect_assembly_signal()

	capella = NpcFactoryScript.spawn(self, {
		"id": PRIEST_NAME, "display_name": PRIEST_NAME,
		"model_id": &"capella", "dialogue_id": &"capella", "faction": &"raso",
		"position": PRIEST_POSITION, "yaw": PRIEST_YAW, "sleeps_at_night": false,
		"proximity_line": "La pau sigui amb tu, fill meu. Agafa seient.",
		"proximity_speaker": PRIEST_NAME, "proximity_max_height_diff": 2.2,
		"persistent_id": PRIEST_PERSISTENT_ID, "death_flag": PRIEST_DEATH_FLAG,
	})

	# Visitants únics del poble que també venen a resar (la Pilar).
	for visitor in CommunityScript.unique_church_visitors():
		var visitor_id := StringName(visitor["id"])
		var is_pilar := visitor_id == &"pilar"
		_seat_congregant({
			"id": visitor["name"], "display_name": visitor["name"],
			"model_id": visitor["model_id"], "dialogue_id": visitor["dialogue_id"],
			"persistent_id": PILAR_PERSISTENT_ID if is_pilar \
				else StringName("raso_unique_" + String(visitor_id)),
			"death_flag": PILAR_DEATH_FLAG if is_pilar else &"",
		}, visitor["seat"], float(visitor["yaw"]))

	# Congregació genèrica: a les hores de pregària o sempre que hi hagi
	# assemblea de Successió.
	for habitant in CommunityScript.church_habitants():
		var sheet := CommunityScript.habitant_sheet(habitant)
		sheet["proximity_max_height_diff"] = 2.2
		_seat_congregant(sheet, habitant["seat"], float(habitant["seat_yaw"]))


## Asseu un fidel al seu banc durant les hores de pregària (o sempre, si hi ha
## assemblea).
func _seat_congregant(sheet: Dictionary, seat: Vector3, yaw: float) -> void:
	sheet.merge({
		"faction": &"raso", "position": seat, "yaw": yaw,
		"daily_pose": &"sit", "sits_on_bench": true, "tuck_legs": true,
		"sleeps_at_night": false,
		"presence_hours": [] if assembly_active else CommunityScript.PRAYER_PERIODS,
	})
	var npc := NpcFactoryScript.spawn(self, sheet)
	if npc != null:
		_congregation.append({"npc": npc, "pos": seat, "yaw": yaw})


## Si l'escena ja és oberta quan es guanya el dret a l'assemblea (per exemple,
## en parlar amb la Pilar a l'església mateixa), bloca la congregació a l'acte
## perquè no marxi quan canviï l'hora de pregària.
func _connect_assembly_signal() -> void:
	var dm := get_node_or_null("/root/DialogueManager")
	if dm == null or not dm.has_signal("flag_changed"):
		return
	if not dm.flag_changed.is_connected(_on_world_flag_changed):
		dm.flag_changed.connect(_on_world_flag_changed)


func _on_world_flag_changed(_flag: String, _value: Variant) -> void:
	if assembly_active:
		return
	if not CommunityScript.church_assembly_pending():
		return
	assembly_active = true
	for raw in _congregation:
		var entry: Dictionary = raw as Dictionary
		var npc: NPC = entry.get("npc") as NPC
		if npc == null or not is_instance_valid(npc) or npc.is_dead():
			continue
		npc.presence_hours = []
		npc.sleeps_at_night = false
		var seat: Vector3 = entry.get("pos", npc.position)
		npc.ensure_present_at(seat, float(entry.get("yaw", 0.0)), &"sit")

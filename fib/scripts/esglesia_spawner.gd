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
## Tots tenen `persistent_id` i `NpcPersistence`: si moren, el cadàver queda a
## l'escena on han caigut i no tornen a aparèixer vius en revisit El Raso.

const CommunityScript := preload("res://scripts/raso_community.gd")
const NpcPersistenceScript := preload("res://scripts/npc_persistence.gd")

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
	var gs := get_node_or_null("/root/GameState")
	var scene_path := NpcPersistenceScript.scene_path_for(self)
	assembly_active = CommunityScript.church_assembly_pending()
	_connect_assembly_signal()

	capella = _make_npc(PRIEST_NAME, "capella", "capella",
		PRIEST_POSITION, PRIEST_YAW)
	capella.proximity_line = "La pau sigui amb tu, fill meu. Agafa seient."
	capella.proximity_speaker = PRIEST_NAME
	capella.proximity_max_height_diff = 2.2
	capella.faction = &"raso"
	capella.persistent_id = PRIEST_PERSISTENT_ID
	capella.death_flag = PRIEST_DEATH_FLAG
	if NpcPersistenceScript.apply(capella, gs, scene_path) != "absent":
		add_child(capella)

	# Visitants únics del poble que també venen a resar (la Pilar).
	for raw in CommunityScript.unique_church_visitors():
		var spec: Dictionary = raw as Dictionary
		var npc := _make_npc(String(spec.get("name", "NPC")),
			String(spec.get("model_id", "")),
			String(spec.get("dialogue_id", "")),
			spec.get("seat", Vector3.ZERO), float(spec.get("yaw", 0.0)))
		npc.faction = &"raso"
		npc.daily_pose = &"sit"
		npc.sleeps_at_night = false
		if assembly_active:
			npc.presence_hours = []
		else:
			npc.presence_hours = CommunityScript.PRAYER_PERIODS.duplicate(true)
		var spec_id := StringName(String(spec.get("id", "")))
		if spec_id == &"pilar":
			npc.persistent_id = PILAR_PERSISTENT_ID
			npc.death_flag = PILAR_DEATH_FLAG
		elif spec_id != &"":
			npc.persistent_id = StringName("raso_unique_" + String(spec_id))
		if NpcPersistenceScript.apply(npc, gs, scene_path) != "absent":
			add_child(npc)
			_congregation.append({
				"npc": npc,
				"pos": spec.get("seat", Vector3.ZERO),
				"yaw": float(spec.get("yaw", 0.0)),
			})

	# Congregació genèrica: a les hores de pregària o sempre que hi hagi
	# assemblea de Successió.
	for raw in CommunityScript.church_habitants():
		var cfg: Dictionary = raw as Dictionary
		var habitant_id := StringName(String(cfg.get("id", &"habitant")))
		var npc := NPC.new()
		npc.name = String(habitant_id)
		npc.display_name = CommunityScript.GENERIC_NAME
		npc.model_id = CommunityScript.GENERIC_MODEL
		npc.dialogue_id = CommunityScript.GENERIC_DIALOGUE
		npc.style_profile = CharacterStyleLibrary.habitant_profile(int(cfg.get("seed", 0)))
		npc.faction = &"raso"
		npc.position = cfg.get("seat", Vector3.ZERO)
		npc.rotation.y = float(cfg.get("seat_yaw", 0.0))
		npc.sleeps_at_night = false
		if assembly_active:
			npc.presence_hours = []
		else:
			npc.presence_hours = CommunityScript.PRAYER_PERIODS.duplicate(true)
		npc.patrol_route = [npc.position]
		npc.patrol_speed = 0.0
		npc.patrol_wait = 999.0
		npc.proximity_max_height_diff = 2.2
		npc.daily_pose = &"sit"
		npc.persistent_id = CommunityScript.habitant_persistent_id(habitant_id)
		if NpcPersistenceScript.apply(npc, gs, scene_path) != "absent":
			add_child(npc)
			_congregation.append({
				"npc": npc,
				"pos": cfg.get("seat", Vector3.ZERO),
				"yaw": float(cfg.get("seat_yaw", 0.0)),
			})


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


func _make_npc(npc_name: String, model_id: String, dialogue_id: String,
		pos: Vector3, yaw: float) -> NPC:
	var npc := NPC.new()
	npc.name = npc_name
	npc.display_name = npc_name
	npc.model_id = StringName(model_id)
	npc.dialogue_id = StringName(dialogue_id)
	npc.position = pos
	npc.rotation.y = yaw
	npc.sleeps_at_night = false
	npc.patrol_route = [pos]
	npc.patrol_speed = 0.0
	npc.patrol_wait = 999.0
	return npc

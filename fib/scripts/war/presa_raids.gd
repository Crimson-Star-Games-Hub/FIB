class_name PresaRaids
extends Node3D
## El campament de la Horda fora muralla (`HordaCamp`), vist per qui defensa la Presa: tres coses que fan anar l'assalt i que
## es poden fer malbé creuant el riu mentre els altres aguanten. Cap no és obligatòria. Aquí hi ha les coses i qui
## les guarda; què canvia a la batalla ho aplica `PresaDefence`. Es desa en flags. Vegeu [[Missions principals]].

signal done(id: StringName)

const FLAG := "presa_raid_%s"
const POWDER := &"polvora"
const MEDIC := &"metge"
const WATER := &"aigua"
const GUARD_LEASH := 12.0
const GUARD_ENGAGE := 14.0
## La metxa dona temps de fugir; l'explosió fa mal a tothom, també al jugador.
const FUSE := 5.0
const BLAST_DAMAGE := 160.0
const BLAST_RADIUS := 7.5
const MEDIC_SHEET := {"display_name": "Metge de la Horda", "combat_weapon": &"barra_ferro", "max_hp": 90.0,
	"attack_damage": 7.0, "style_profile": {
		"gender": CharacterStyleLibrary.GENDER_MALE, "age": CharacterStyleLibrary.AGE_OLD, "skin_tone": 2, "hair_style": 1, "hair_tone": 5, "face_shape": 1,
		"scar": CharacterStyleLibrary.SCAR_NONE, "beard_style": CharacterStyleLibrary.BEARD_FULL, "top": &"bata_metge", "bottom": &"pantalons_grisos"}}
## Peça, lloc i gir (graus) de cada cosa; `mira`, el que cal mirar per fer-la malbé; `guardes`, on són els que la vigilen.
const TARGETS := {
	POWDER: {"at": Vector3(8.0, 5.0, -96.6), "gir": 0.0,
		"text": "Calar foc a la pólvora [E]", "mira": Vector3(0.0, 0.5, 0.0), "mitja": Vector3(0.95, 0.5, 0.75),
		"guardes": [Vector3(5.6, 5.1, -94.4), Vector3(10.8, 5.1, -94.6), Vector3(11.4, 5.1, -97.6)],
		"fet": "ELS MORTERS DE LA HORDA CALLEN"},
	MEDIC: {"model": "HOR_Yurta", "at": Vector3(8.0, 5.0, -123.0), "gir": 0.0,
		"metge": Vector3(8.0, 5.1, -117.2), "guardes": [Vector3(11.0, 5.1, -116.4), Vector3(4.6, 5.1, -117.4)],
		"fet": "LA HORDA S'HA QUEDAT SENSE METGE: ELS FERITS JA NO TORNEN"},
	WATER: {"model": "HOR_Abrevadero", "at": Vector3(-51.6, 5.0, -112.4), "gir": 90.0,
		"text": "Buidar l'aigua de la Horda [E]", "mira": Vector3(0.0, 1.0, 0.0), "mitja": Vector3(1.7, 0.7, 0.9),
		"guardes": [Vector3(-48.0, 5.1, -110.0), Vector3(-48.4, 5.1, -115.0), Vector3(-54.6, 5.1, -116.0)],
		"fet": "LA HORDA S'HA QUEDAT SENSE AIGUA: ARRIBEN FLUIXOS"},
}

## Pila de caixes de pólvora: lloc i gir de cada una. Cada filera reposa damunt l'altra, amb 2 mm de separació.
const POWDER_STACK: Array = [
	[Vector3(-0.62, 0.0, -0.3), 4.0], [Vector3(0.0, 0.0, -0.28), -3.0], [Vector3(0.63, 0.0, -0.31), 2.0],
	[Vector3(-0.6, 0.0, 0.25), -5.0], [Vector3(0.03, 0.0, 0.27), 3.0], [Vector3(0.66, 0.0, 0.24), -2.0],
	[Vector3(-0.31, 0.411, -0.26), 6.0], [Vector3(0.33, 0.411, -0.28), -4.0], [Vector3(0.0, 0.411, 0.23), 9.0],
]

## Els que vigilen el campament. No compten per a les onades.
var guards: Array[NPC] = []
var medic: NPC
var _models := {}


static func is_done(id: StringName) -> bool:
	return bool(DialogueManager.get_flag(FLAG % id, false))


func _ready() -> void:
	name = "CampamentHorda"
	for id: StringName in TARGETS:
		var row: Dictionary = TARGETS[id]
		# La pólvora que ja ha petat no hi és; la iurta i l'abeurador, sí.
		if id == POWDER and is_done(id):
			continue
		_models[id] = CityKit.spawn(self, row["model"], row["at"], row["gir"], true) if row.has("model") else _stack(row["at"])
		if is_done(id):
			continue
		if row.has("text"):
			add_child(RaidPoint.new(self, id, row))
		for i in (row["guardes"] as Array).size():
			_guard(&"matador" if i == 0 else &"horda", "%s_%d" % [id, i], i, row["guardes"][i])
	if not is_done(MEDIC):
		medic = _guard(&"horda", "metge", 0, TARGETS[MEDIC]["metge"], MEDIC_SHEET)
		if medic != null:
			medic.died.connect(func(_npc: Node) -> void: complete(MEDIC))


func _stack(at: Vector3) -> Node3D:
	var pile := Node3D.new()
	pile.name = "PolvoraHorda"
	pile.position = at
	add_child(pile)
	for crate: Array in POWDER_STACK:
		BrutalistAssets.spawn_bunker(pile, "ammo_crate", crate[0], crate[1], 1.0, true, "", false)
	return pile


func _guard(kind: StringName, id: String, index: int, at: Vector3, extra := {}) -> NPC:
	var npc := WarFighters.troop(self, kind, "presa_raid_" + id, index, at, 0.0, extra)
	if npc == null:
		return null
	npc.make_hostile(true)
	npc.march([at], GUARD_ENGAGE, GUARD_LEASH)
	guards.append(npc)
	return npc


## El jugador hi ha posat les mans.
func sabotage(id: StringName) -> void:
	if is_done(id):
		return
	if id == POWDER:
		WarShell.drop(self, TARGETS[id]["at"], FUSE, BLAST_DAMAGE, BLAST_RADIUS)
		_tell("LA METXA CREMA. FORA D'AQUÍ!", "damage")
		get_tree().create_timer(FUSE, false).timeout.connect(_powder_gone)
	else:
		AudioDirector.play_impact(&"metal", TARGETS[id]["at"])
		complete(id)


func _powder_gone() -> void:
	var model := _models.get(POWDER) as Node3D
	if is_instance_valid(model):
		model.queue_free()
	complete(POWDER)


func complete(id: StringName) -> void:
	if is_done(id):
		return
	DialogueManager.set_flag(FLAG % id, true)
	_tell(TARGETS[id]["fet"], "quest")
	done.emit(id)


func _tell(text: String, kind: String) -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_feedback"):
		hud.call("show_feedback", text, kind)


## Una cosa del campament que es fa malbé amb [E], un sol cop.
class RaidPoint extends LookTarget:
	var raids: PresaRaids
	var id: StringName

	func _init(p_raids: PresaRaids, p_id: StringName, row: Dictionary) -> void:
		raids = p_raids
		id = p_id
		name = "Sabotatge_%s" % id
		position = row["at"]
		rotation_degrees.y = row["gir"]
		prompt = row["text"]
		look_center = row["mira"]
		look_half = row["mitja"]
		prompt_height = 2.0
		reach = 3.4

	func interact() -> void:
		queue_free()
		raids.sabotage(id)

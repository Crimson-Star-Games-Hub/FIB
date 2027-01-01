extends Node3D
## Fa aparèixer els **gossos mutants** hostils del clavegueram i del búnker.
##
## Els gossos són sempre hostils: no tenen estat neutral. Quan el jugador els
## entra al radi de percepció, el persegueixen i l'ataquen; si s'allunya, es
## queden a la zona. Les posicions són coordenades del món de cada escena.
##
## El clavegueram alterna exploració i combat: dos gossos normals a la zona
## d'exploració (un a la galeria principal i un a la galeria oest) i dos més a
## la zona dels cadàvers, just abans del búnker. El búnker és un tutorial de
## combat en quatre sales independents: el vestíbul té un sol gos (primer
## contacte) i la resta de sales en tenen dos (magatzem, generadors i sala de
## control, amb un rabiós i un normal). Tots tenen percepció curta i línia de
## visió perquè no s'activin alhora en entrar-hi; un cop detecten el jugador,
## el persegueixen fins que el maten o surten de l'escena. Les sales laterals
## són opcionals i es poden passar ajupit.

@export var zone: StringName = &"clavegueram"

const MUTANT_DOG_SCRIPT := preload("res://scripts/mutant_dog.gd")

## Velocitat de persecució: més ràpids que tu caminant (5,0), més lents que tu
## corrent (8,5). Així no n'hi ha prou de recular i fugir té sentit.
const DOG_CHASE_SPEED := 6.2
const RABID_CHASE_SPEED := 7.0

const ZONES := {
	"clavegueram": [
		# Exploració: un gos a la galeria principal i un a la galeria oest.
		{"pos": Vector3(3.2, 0.28, 6.5), "rabid": false,
			"patrol": [Vector3(3.2, 0.28, 6.5), Vector3(3.2, 0.28, 3.0),
				Vector3(3.2, 0.28, 10.5)]},
		{"pos": Vector3(-15.5, 0.0, -17.0), "rabid": false,
			"patrol": [Vector3(-15.5, 0.0, -17.0), Vector3(-12.0, 0.0, -17.2),
				Vector3(-19.0, 0.0, -16.8)]},
		# Zona de combat: els dos gossos que es mengen els cadàvers.
		{"pos": Vector3(17.0, 0.0, -0.8), "rabid": false,
			"patrol": [Vector3(17.0, 0.0, -0.8), Vector3(16.0, 0.0, 0.7)]},
		{"pos": Vector3(18.2, 0.0, 0.9), "rabid": false,
			"patrol": [Vector3(18.2, 0.0, 0.9), Vector3(19.2, 0.0, -0.4)]},
	],
	"bunker": [
		# Vestíbul (primer contacte): un sol gos.
		{"pos": Vector3(-4.2, 0.0, 1.8), "rabid": false, "aggro_range": 9.0,
			"patrol": [Vector3(-4.2, 0.0, 1.8), Vector3(-4.2, 0.0, -2.0),
				Vector3(-1.8, 0.0, 0.0)]},
		# Magatzem (opcional): dos gossos.
		{"pos": Vector3(-14.0, 0.0, 0.0), "rabid": false, "aggro_range": 8.0,
			"patrol": [Vector3(-14.0, 0.0, 0.0), Vector3(-12.0, 0.0, 2.0),
				Vector3(-14.0, 0.0, 3.2)]},
		{"pos": Vector3(-15.0, 0.0, -2.6), "rabid": false, "aggro_range": 8.0,
			"patrol": [Vector3(-15.0, 0.0, -2.6), Vector3(-12.2, 0.0, -3.0),
				Vector3(-15.6, 0.0, 0.6)]},
		# Sala de generadors (opcional): dos gossos.
		{"pos": Vector3(15.5, 0.0, -3.5), "rabid": false, "aggro_range": 8.0,
			"patrol": [Vector3(15.5, 0.0, -3.5), Vector3(14.5, 0.0, -1.0),
				Vector3(15.0, 0.0, 1.5)]},
		{"pos": Vector3(14.6, 0.0, 2.2), "rabid": false, "aggro_range": 8.0,
			"patrol": [Vector3(14.6, 0.0, 2.2), Vector3(13.8, 0.0, 4.0),
				Vector3(14.8, 0.0, 0.6)]},
		# Sala de control (final): dos gossos, un de normal i el rabiós.
		{"pos": Vector3(-8.0, 0.0, -18.0), "rabid": true, "aggro_range": 11.0,
			"patrol": [Vector3(-8.0, 0.0, -18.0), Vector3(-6.0, 0.0, -20.5),
				Vector3(-5.0, 0.0, -16.0)]},
		{"pos": Vector3(8.0, 0.0, -18.0), "rabid": false, "aggro_range": 11.0,
			"patrol": [Vector3(8.0, 0.0, -18.0), Vector3(5.5, 0.0, -20.5),
				Vector3(6.0, 0.0, -16.0)]},
	],
}


func _ready() -> void:
	var entries: Array = ZONES.get(String(zone), [])
	for i in range(entries.size()):
		spawn(self, entries[i], i, StringName("gos_%s_%d" % [String(zone), i]))


## Posa a `parent` el gos d'una fitxa de `ZONES`, viu o mort segons la partida. També el fan servir les
## escenes de carretera (`road_encounter.gd`).
static func spawn(parent: Node3D, entry: Dictionary, index: int, id: StringName) -> Enemy:
	var record: Dictionary = GameState.get_dead_enemy(id)
	var dog := _make_dog(entry, index, id) if record.is_empty() else _make_corpse(id, record, index)
	parent.add_child(dog)
	return dog


static func _make_dog(entry: Dictionary, index: int, id: StringName) -> Enemy:
	var pos: Vector3 = entry.get("pos", Vector3.ZERO) as Vector3
	var rabid := bool(entry.get("rabid", false))
	var dog = MUTANT_DOG_SCRIPT.new()
	dog.name = "GosMutant%d" % index
	dog.persistent_id = id
	dog.enemy_id = &"gos_mutant"
	if rabid:
		dog.setup("Gos rabiós", 68.0, 12.0, Attribute.VIOLENCIA, 35, 0)
		dog.chase_speed = RABID_CHASE_SPEED
		dog.aggro_range = 20.0
		dog.attack_range = 1.8
		dog.attack_cooldown = 0.85
	else:
		dog.setup("Gos mutant", 55.0, 9.0, Attribute.VIOLENCIA, 25, 0)
		dog.chase_speed = DOG_CHASE_SPEED
		dog.aggro_range = 17.0
		dog.attack_range = 1.8
		dog.attack_cooldown = 1.1
	if entry.has("aggro_range"):
		dog.aggro_range = float(entry.get("aggro_range", dog.aggro_range))
	var patrol: Array = entry.get("patrol", []) as Array
	for point in patrol:
		if point is Vector3:
			dog.patrol_points.append(point as Vector3)
	dog.hearing_range = float(entry.get("hearing_range", 12.0 if rabid else 10.0))
	dog.patrol_speed = 1.5 if rabid else 1.3
	dog.patrol_wait_min = 1.2 if rabid else 1.6
	dog.patrol_wait_max = 2.6 if rabid else 3.4
	dog.aggro_needs_sight = true
	dog.position = pos
	return dog


## Reconstrueix el cadàver d'un gos mort en la posició exacta on va caure.
static func _make_corpse(id: StringName, record: Dictionary, index: int) -> Enemy:
	var dog = MUTANT_DOG_SCRIPT.new()
	dog.name = "GosMort%d" % index
	dog.persistent_id = id
	dog.spawn_as_corpse = true
	dog.display_name = "Gos mutant"
	dog.position = record.get("position", Vector3.ZERO) as Vector3
	dog.rotation.y = float(record.get("yaw", 0.0))
	return dog

class_name FuelSiphon
extends LookTarget
## Dipòsit d'un cotxe espatllat: se'n pot xuclar el que hi quedi, un sol cop. Quant en surt és sort, i
## Mecànica hi ajuda. Alguns són buits.

const MAX_LITRES := 5
## A la sort surten de 0 a aquests litres.
const LUCK_LITRES := 3
## Punts de Mecànica que donen un litre més.
const MECHANICS_PER_LITRE := 15
## Tapa del dipòsit, a l'aleta del darrere: lluny del maleter, que té el seu propi [E].
const CAP := Vector3(-0.95, 0.75, 0.55)

var _key: StringName


## Afegeix el dipòsit a un cotxe ja col·locat, si encara no s'ha xuclat.
static func attach(car: Node3D) -> void:
	var key := StringName("%d_%d" % [roundi(car.position.x), roundi(car.position.z)])
	if GameState.vehicles.is_siphoned(key):
		return
	var siphon := FuelSiphon.new()
	siphon._key = key
	car.add_child(siphon)


func _init() -> void:
	name = "Diposit"
	prompt = "Xuclar el dipòsit [E]"
	position = CAP
	prompt_height = 0.35
	reach = 1.7
	min_dot = 0.85


static func litres(luck: int, mechanics: int) -> int:
	return clampi(luck + mechanics / MECHANICS_PER_LITRE, 0, MAX_LITRES)


func interact() -> void:
	GameState.vehicles.mark_siphoned(_key)
	var found := litres(randi_range(0, LUCK_LITRES), GameState.get_attribute(Attribute.MECANICA))
	if found > 0:
		ItemPickup.give_or_drop(GameState, ItemDB.combustible(), found)
		say("+%d L DE COMBUSTIBLE" % found, "item")
	else:
		say("NO HI QUEDA NI UNA GOTA")
	queue_free()

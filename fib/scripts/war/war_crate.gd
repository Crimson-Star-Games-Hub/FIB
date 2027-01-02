class_name WarCrate
extends LookTarget
## Caixes de munició i benes d'un lloc de la batalla: omplen l'arma que es porta i curen una mica. S'acaben.

const MODEL := "KC_MilCaixes"
const USES := 3
const MAGAZINES := 3
const MAX_ROUNDS := 60
const HEAL := 0.4

var left := USES


static func place(parent: Node3D, at: Vector3, yaw := 0.0) -> WarCrate:
	var out := WarCrate.new()
	out.name = "Caixes"
	out.position = at
	out.rotation_degrees.y = yaw
	out.look_center = Vector3(0.0, 0.5, 0.0)
	out.look_half = Vector3(1.1, 0.5, 0.5)
	out.prompt_height = 1.6
	out.reach = 2.6
	parent.add_child(out)
	return out


func _ready() -> void:
	prompt = _text()
	super()
	CityKit.spawn(self, MODEL, Vector3.ZERO, 0.0, true)


func _text() -> String:
	return "Munició i benes (%d) [E]" % left if left > 0 else "Caixes buides"


func interact() -> void:
	if left <= 0:
		say("No en queda res.")
		return
	left -= 1
	var weapon: ItemDef = GameState.equipped_weapon()
	var ammo := Combat.ammo_id(weapon)
	if ammo != &"":
		var rounds := mini(MAX_ROUNDS, weapon.magazine_size * MAGAZINES)
		GameState.inventory.add_item(ItemDB.by_id(ammo), ceili(float(rounds) / Combat.rounds_per_ammo(weapon)))
	GameState.health.heal(GameState.health.max_hp() * HEAL)
	say("T'omples les butxaques i et poses una bena.", "item")
	prompt = _text()
	_prompt.text = prompt

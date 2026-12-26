class_name CorpseLoot
extends LootContainer
## Cadàver saquejable (persona o animal). Reaprofita tota la interacció,
## detecció, persistència i pantalla de botí de `LootContainer`, però no té
## malla pròpia (la del cos ja és al món), mostra «Escorcollar [E]» i permet
## deixar-hi coses igual que en un contenidor.

var corpse_title_text: String = "Cadàver"


func _init() -> void:
	hide_visual = true
	kind = Kind.CAIXA
	persist_state = false
	empty_chance = 0.0


## Configura el cadàver abans d'afegir-lo a l'arbre. `entries` és el botí
## inicial; si `should_persist` és cert es desa/restaura amb `state_id`.
func configure(
	corpse_title: String,
	entries: Array,
	state_id: StringName = &"",
	should_persist: bool = false,
) -> void:
	corpse_title_text = corpse_title
	initial_entries = entries.duplicate(true)
	# El botí del cadàver ja ve generat: si és buit, ha de quedar buit de debò
	# en lloc de tirar un botí nou en obrir-se.
	_rolled = entries.duplicate(true)
	_loot_rolled = true
	persistent_id = state_id
	persist_state = should_persist and state_id != &""


## Durant la introducció (la mansió abans del brot) els cadàvers no es poden
## escorcollar: encara no hi ha personatge ni inventari amb què saquejar-los.
func can_loot() -> bool:
	return not GameState.first_mission


func _interact_verb() -> String:
	return "Escorcollar [E]"


func _prompt_height() -> float:
	return 0.65


func _loot_bounds() -> Vector3:
	# El cos jeu a terra: un volum ample i baix al voltant de la posició.
	return Vector3(0.8, 0.75, 0.8)


func loot_title() -> String:
	return "CADÀVER · %s" % corpse_title_text.to_upper()


## Els cadàvers no tenen tapa ni portes: no cal animació d'obertura.
func _open_visual() -> void:
	pass

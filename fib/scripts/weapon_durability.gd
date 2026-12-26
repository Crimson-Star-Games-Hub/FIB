class_name WeaponDurability
## Regles de durabilitat i reparació de les armes.
##
## La durabilitat actual és per exemplar i viu a la pila de l'inventari
## (`Inventory.durability_of` / `set_durability_at`). Aquest mòdul només fixa
## el balanç: quant es desgasta cada tipus d'arma en encertar un cop i què cal
## per reparar-la.
##
## Regla de reparació: les armes de **Rovell** es reparen només amb matèries
## primeres (ferralla i cargols), mentre que les de **Plom**, **Violència** i
## **Voltatge** consumeixen un **Kit de reparació**. Això fa les armes de
## Rovell molt més barates de mantenir. Reparar no requereix cap habilitat.

# --- Balanç del desgast -------------------------------------------------------

## Desgast per cop encertat, segons el tipus de mal de l'arma.
const WEAR_PER_HIT := {
	Attribute.PLOM: 1.5,
	Attribute.VIOLENCIA: 2.0,
	Attribute.ROVELL: 2.5,
	Attribute.VOLTAGE: 1.0,
}
## Desgast de reserva per a qualsevol arma durable desconeguda.
const FALLBACK_WEAR := 1.5

# --- Reparació ----------------------------------------------------------------

## Objecte que necessiten les armes de Plom, Violència i Voltatge.
const KIT_ID := &"kit_reparacio"
## Unitats de kit per reparació.
const KIT_COUNT := 1
## Matèries primeres de les armes de Rovell (no consumeixen kit).
const ROVELL_MATERIALS := {&"ferralla": 2, &"cargols": 2}


## Cert si l'arma es manté només amb matèries primeres.
static func is_rovell(weapon: ItemDef) -> bool:
	return weapon != null and weapon.damage_type == Attribute.ROVELL


## Cert si la reparació consumeix un Kit de reparació (totes les armes durables
## que no són de Rovell).
static func uses_kit(weapon: ItemDef) -> bool:
	return weapon != null and weapon.is_durable() and not is_rovell(weapon)


## Materials que consumeix reparar aquesta arma (id → quantitat).
static func repair_materials(weapon: ItemDef) -> Dictionary:
	if weapon == null or not weapon.is_durable():
		return {}
	if is_rovell(weapon):
		return ROVELL_MATERIALS.duplicate()
	return {KIT_ID: KIT_COUNT}


## Desgast d'un cop encertat amb aquesta arma.
static func wear_cost(weapon: ItemDef) -> float:
	if weapon == null:
		return 0.0
	return float(WEAR_PER_HIT.get(weapon.damage_type, FALLBACK_WEAR))


## UID de la pila equipada si correspon a aquesta arma (0 si l'arma no està
## equipada o es treballa amb l'API antiga per id).
static func _equipped_uid_for(weapon: ItemDef) -> int:
	if weapon == null:
		return 0
	var equipped := GameState.equipped_weapon()
	if equipped == null or equipped.id != weapon.id:
		return 0
	return GameState.equipped_weapon_uid()


## Aplica el desgast d'un impacte a l'arma equipada (l'exemplar concret si és
## que n'hi ha més d'un del mateix id). Retorna la durabilitat resultant (-1 si
## l'objecte no és una arma durable).
## `talent_mult` permet reduir el desgast amb el talent Manteniment.
static func wear_on_hit(weapon: ItemDef, talent_mult: float = 1.0) -> float:
	if weapon == null or not weapon.is_durable():
		return -1.0
	var amount := wear_cost(weapon) * maxf(0.0, talent_mult)
	var uid := _equipped_uid_for(weapon)
	if uid > 0:
		return GameState.inventory.wear_durability_uid(uid, amount)
	return GameState.inventory.wear_durability(weapon.id, amount)


## Cert si l'arma ja no es pot fer servir i cal reparar-la.
static func is_broken(weapon: ItemDef) -> bool:
	if weapon == null or not weapon.is_durable():
		return false
	var uid := _equipped_uid_for(weapon)
	if uid > 0:
		return GameState.inventory.is_broken_uid(uid)
	return GameState.inventory.is_broken(weapon.id)

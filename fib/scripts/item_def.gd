class_name ItemDef
extends Resource
## Definició (plantilla) d'un objecte. Les instàncies d'un mateix objecte
## comparteixen el mateix ItemDef i es guarden agrupades en pila dins
## l'Inventari. Les armes porten tipus de mal i les consumibles quantitat
## de curació, per connectar-los als sistemes de combat i salut.

enum Category { MISC, WEAPON, CONSUMABLE, AMMO, JUNK, ARMOR }

@export var id: StringName = &""
@export var display_name: String = ""
@export var description: String = ""
## Icona 2D de l'objecte (packs d'icones de `assets/Icons/`). La fa servir la
## pantalla d'inventari i qualsevol llistat d'objectes.
@export var icon: Texture2D = null
@export var category: Category = Category.MISC
## Protecció d'armadura (només roba/armadures): percentatge enter que bloqueja
## del mal de cada tipus (`Attribute.DAMAGE_TYPES` → 0..MAX_PROTECTION_PERCENT).
## L'efecte real, la combinació de peces i l'aïllament elèctric els aplica
## `Armor` i `GameState`; aquí només s'emmagatzema la dada de la peça.
@export var armor_protection: Dictionary = {}
## Cert si la peça porta un element aïllant elèctric (goma, folre aïllant...).
## Només les peces aïllants poden superar `Armor.NON_INSULATING_VOLTAGE_CAP`
## de protecció contra Voltage.
@export var insulating: bool = false
## Pes per unitat. L'inventari té capacitat màxima segons la força.
@export var weight: float = 0.0
## Valor base en Vaines (abans de aplicar-hi el Mercat negre).
@export var base_value: int = 0
## Unitats per pila. `UNLIMITED_STACK` (0) = quantitat il·limitada en una sola
## fila/pila; 1 = objecte únic (no s'agrupa). Les armes no llançables i les
## armadures sempre es guarden com a objecte únic, encara que s'hi demani un
## altre límit.
@export var max_stack: int = 1

## Límit que significa «sense límit» per a les piles d'un objecte apilable.
const UNLIMITED_STACK := 0

# --- Dades d'arma (només Category.WEAPON) -----------------------------------
## Un dels 4 tipus de mal: Attribute.PLOM / VIOLENCIA / ROVELL / VOLTAGE.
@export var damage_type: StringName = &""
@export var base_damage: float = 0.0
## Probabilitat que un impacte sigui crític (0.0 a 1.0). És baixa a totes les
## armes: les ràpides en tenen menys, però poden tenir un multiplicador més alt.
@export_range(0.0, 1.0, 0.01) var crit_chance: float = 0.0
## Multiplicador del mal quan l'impacte surt crític (1.0 = sense canvi).
@export_range(1.0, 10.0, 0.05) var crit_multiplier: float = 1.0
## Cadència de tir en atacs per segon. Cada arma té el seu ritme: les
## escopetes fan més mal però disparen més lent. 0 = sense cadència pròpia
## (el combat fa servir la de per defecte segons el tipus d'arma).
@export_range(0.0, 20.0, 0.1) var fire_rate: float = 0.0
## Bales que caben al carregador. Només les armes de foc en tenen (0 = sense
## carregador: cos a cos, llançables i armes d'energia). Es recarrega amb [R].
@export var magazine_size: int = 0
## Protecció percentual màxima d'una sola peça (40 % = 0,40 de mal bloquejat).
const MAX_PROTECTION_PERCENT := 40
## Cert si l'arma continua disparant mentre es manté el botó d'atac premut.
@export var automatic: bool = false
## Segons que es tarda a canviar el carregador sencer.
@export var reload_time: float = 1.5
## Durabilitat màxima de l'arma (0 = l'objecte no en té). La durabilitat
## actual és per exemplar i viu a la pila de l'inventari (`Inventory`), no a
## aquesta plantilla compartida. Les armes es desgasten en colpejar i es
## reparen al banc de fabricació (`WeaponDurability`, `Crafting`).
@export var max_durability: float = 0.0
## Cert si l'objecte es llança en atacar i es consumeix (per exemple, la
## Quitapenas). L'atac normal de `player.gd` detecta aquest camp en lloc de
## comprovar l'id de l'objecte.
@export var throwable: bool = false

# --- Dades de consumible (només Category.CONSUMABLE) -------------------------
## PV que cura abans d'aplicar-hi el multiplicador de Medicina.
@export var heal_amount: float = 0.0

# --- Dades de menjar ---------------------------------------------------------
## Cert si l'objecte és menjar o beguda aprofitable. Al banc de fabricació es
## pot convertir en racions (`Crafting`), que serveixen per pagar viatges.
## Les racions mateixes no es marquen com a menjar per evitar conversions
## circulars.
@export var food: bool = false

# --- Documents llegibles -----------------------------------------------------
## Cert si l'objecte és una nota o document que es pot llegir amb la interfície
## `NoteReader` (en agafar-lo o des de l'inventari). El títol és `display_name`
## i el contingut és `description`.
@export var readable: bool = false
## Lloc del mapa que es descobreix en llegir-lo (`TravelDiscovery`). Buit si no en parla de cap.
@export var discovers: StringName = &""

# --- Moneda directa (Vaines) -------------------------------------------------
## Cert si l'objecte representa Vaines en mà: no ocupa lloc a l'inventari i,
## en agafar-lo d'un cadàver, d'una caixa o del terra, la quantitat se suma
## directament al saldo de `GameState.inventory.vaines`.
@export var currency: bool = false

# --- Objectes modificats (banc de fabricació) --------------------------------
## Id de l'objecte original. Buit si l'objecte no s'ha modificat. Les variants
## modificades són ItemDef propis (id únic) perquè l'inventari les pugui
## distingir de l'objecte base, però conserven aquesta referència per saber
## quin model 3D i quines estadístiques fare servir.
@export var base_item_id: StringName = &""
## Millores aplicades (ids de `Crafting.WEAPON_MODS`), en ordre alfabètic.
@export var mods: Array[StringName] = []
## Nom propi posat al banc de fabricació. Buit si l'objecte conserva el nom
## original. Serveix perquè les millores posteriors no es mengin el nom.
@export var custom_name: String = ""
## Ranura d'equipament específica si no segueix la de la categoria (p. ex.
## roba: `top` o `bottom` dins de `Category.ARMOR`). Buit = la de categoria.
@export var equip_slot: StringName = &""
## Clau de malla modular (`ClothingLibrary.ITEMS[id].mesh`) si és roba.
@export var outfit_mesh: StringName = &""
## Tint propi de la peça de roba (es barreja amb la paleta de la zona).
@export var outfit_tint: Color = Color.WHITE
## Acabat del material de la peça: `cloth` (teixit mat) o `leather` (cuir amb
## més brillantor i especular). Els GLB ja porten la textura i el normal map.
@export var outfit_finish: StringName = &"cloth"


static func create(
	id: StringName,
	display_name: String,
	category: Category,
	weight: float,
	base_value: int,
	max_stack: int = 1,
	damage_type: StringName = &"",
	base_damage: float = 0.0,
	heal_amount: float = 0.0,
	description: String = "",
	icon: Texture2D = null,
	max_durability: float = 0.0,
	throwable: bool = false,
	crit_chance: float = 0.0,
	crit_multiplier: float = 1.0,
	fire_rate: float = 0.0,
	magazine_size: int = 0,
	reload_time: float = 1.5,
	equip_slot: StringName = &"",
	outfit_mesh: StringName = &"",
	outfit_tint: Color = Color.WHITE,
	outfit_finish: StringName = &"cloth",
	armor_protection: Dictionary = {},
	insulating: bool = false,
) -> ItemDef:
	var d := ItemDef.new()
	d.id = id
	d.display_name = display_name
	d.category = category
	d.weight = weight
	d.base_value = base_value
	# Les armes (llevat de les llançables, com la Quitapenas) i les armadures
	# no s'apilen mai: cada exemplar ocupa la seva pròpia fila.
	var stack_limit := maxi(0, max_stack)
	if category == Category.ARMOR or (category == Category.WEAPON and not throwable):
		stack_limit = 1
	d.max_stack = stack_limit
	d.damage_type = damage_type
	d.base_damage = base_damage
	d.heal_amount = heal_amount
	d.description = description
	d.icon = icon
	d.max_durability = maxf(0.0, max_durability)
	d.throwable = throwable
	d.crit_chance = clampf(crit_chance, 0.0, 1.0)
	d.crit_multiplier = maxf(1.0, crit_multiplier)
	d.fire_rate = maxf(0.0, fire_rate)
	d.magazine_size = maxi(0, magazine_size)
	d.reload_time = maxf(0.0, reload_time)
	d.equip_slot = equip_slot
	d.outfit_mesh = outfit_mesh
	d.outfit_tint = outfit_tint
	d.outfit_finish = outfit_finish
	d.armor_protection = armor_protection.duplicate(true)
	d.insulating = insulating
	return d


## Còpia independent d'aquest objecte amb un id propi. Conserva estadístiques,
## icona, durabilitat, menjar i la identitat de variant (`base_item_id`, `mods`
## i `custom_name`). La fan servir el banc de fabricació i el guardat.
func clone_with_id(new_id: StringName = &"") -> ItemDef:
	var target_id: StringName = new_id
	if target_id == &"":
		target_id = id
	var copy := ItemDef.create(
		target_id, display_name, category, weight, base_value, max_stack,
		damage_type, base_damage, heal_amount, description, icon,
		max_durability, throwable, crit_chance, crit_multiplier,
		fire_rate, magazine_size, reload_time,
		equip_slot, outfit_mesh, outfit_tint, outfit_finish,
		armor_protection, insulating
	)
	copy.base_item_id = base_item_id
	copy.mods.assign(mods)
	copy.custom_name = custom_name
	copy.automatic = automatic
	copy.food = food
	copy.readable = readable
	copy.currency = currency
	return copy


func is_weapon() -> bool:
	return category == Category.WEAPON


## Cert si és una peça de roba modular (té malla i ranura de dalt o baix).
func is_clothing() -> bool:
	return not outfit_mesh.is_empty()


## Percentatge enter (0..MAX_PROTECTION_PERCENT) que aquesta peça bloqueja del
## mal d'un tipus concret. Accepta les claus com a StringName o String.
func protection_percent(damage_type: StringName) -> int:
	if armor_protection.is_empty() or not Attribute.is_damage_type(damage_type):
		return 0
	var raw: Variant = armor_protection.get(damage_type, armor_protection.get(String(damage_type), 0))
	if raw == null:
		return 0
	return clampi(int(raw), 0, MAX_PROTECTION_PERCENT)


## Cert si la peça té alguna protecció superior a zero.
func has_protection() -> bool:
	for dtype in Attribute.DAMAGE_TYPES:
		if protection_percent(dtype) > 0:
			return true
	return false


## Ranura d'equipament efectiva d'aquest objecte (&"" si no és equipable).
func effective_slot() -> StringName:
	if not equip_slot.is_empty():
		return equip_slot
	match category:
		Category.WEAPON:
			return &"weapon"
		Category.ARMOR:
			return &"armor"
		_:
			return &""


## Cert si l'objecte té durabilitat (les armes amb `max_durability` > 0).
func is_durable() -> bool:
	return is_weapon() and max_durability > 0.0


## Probabilitat de crític en percentatge enter, per mostrar-la a la interfície.
func crit_percent() -> int:
	return roundi(crit_chance * 100.0)


## Segons entre atacs segons la cadència pròpia de l'arma. Retorna 0.0 si
## l'arma no en defineix cap (llavors `Combat.attack_cooldown` decideix).
func shot_interval() -> float:
	return 0.0 if fire_rate <= 0.0 else 1.0 / fire_rate


## Text de la cadència per a la interfície: atacs per segon i segons entre
## atacs. Es fa servir a l'inventari i al banc de fabricació.
func cadence_text() -> String:
	if fire_rate <= 0.0:
		return "—"
	var text := "%.1f atacs/s  (cada %.2f s)" % [fire_rate, shot_interval()]
	return text + " · automàtica" if automatic else text


## Cert si l'arma fa servir carregador (les armes de foc).
func has_magazine() -> bool:
	return is_weapon() and magazine_size > 0


## Text del carregador per a la interfície (bales actuals / màxim).
func magazine_text(current: int) -> String:
	if not has_magazine():
		return "—"
	return "%d / %d" % [clampi(current, 0, magazine_size), magazine_size]


func is_consumable() -> bool:
	return category == Category.CONSUMABLE


## Cert si l'objecte és menjar o beguda: es pot menjar o convertir en racions.
func is_food() -> bool:
	return food


## Cert si l'objecte és una nota o document llegible.
func is_readable() -> bool:
	return readable


## Cert si l'objecte és moneda directa (Vaines): en agafar-lo se suma al saldo.
func is_currency() -> bool:
	return currency


func is_stackable() -> bool:
	return max_stack != 1


## Cert si l'objecte es pot apilar sense límit de quantitat en una sola pila.
func is_unlimited_stack() -> bool:
	return max_stack == UNLIMITED_STACK


## Cert si l'objecte és una variant modificada d'un altre objecte.
func is_modified() -> bool:
	return not base_item_id.is_empty()


## Id que cal fer servir per triar el model 3D: el de l'objecte original si
## aquest és una variant modificada; si no, el propi.
func model_id() -> StringName:
	return base_item_id if is_modified() else id


## El pes total de `count` unitats.
func total_weight(count: int) -> float:
	return weight * float(maxi(0, count))

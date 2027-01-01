class_name Combat
## Càlcul de mal del combat en temps real.
##
## El mal d'un atac depèn de l'arma (tipus de mal + mal base) i de
## l'atribut de combat corresponent de l'atacant. La fórmula és la mateixa
## que la pantalla d'inventari mostra a l'estadística "mal amb": cada punt
## d'atribut afegeix un 1% del mal base.

# --- Balanç (tot configurable) ---------------------------------------------

## Mal base d'un cop sense arma (puny), abans de l'atribut Violència.
const UNARMED_BASE_DAMAGE := 5.0
## Tipus de mal d'un cop sense arma.
const UNARMED_DAMAGE_TYPE := Attribute.VIOLENCIA
## Probabilitat i multiplicador de crític dels punys (el cos a cos més bàsic).
const UNARMED_CRIT_CHANCE := 0.05
const UNARMED_CRIT_MULTIPLIER := 1.5

## Multiplicador de mal per punt d'atribut de combat (0.01 = +1% per punt).
const ATTACK_PER_ATTRIBUTE := 0.01

## Abast d'una arma a distància (raycast).
const RANGED_RANGE := 80.0
## Abast d'un cop cos a cos.
const MELEE_RANGE := 2.8

## Temps mínim entre atacs (segons) quan l'arma no defineix cap cadència.
const ATTACK_COOLDOWN := 0.5
const MELEE_COOLDOWN := 0.35
## Cadència dels cops de puny (atacs per segon).
const UNARMED_FIRE_RATE := 2.6

## Atac per sorpresa (ajupit i sense que t'hagin vist): multiplicador base cos a
## cos i a distància, i el que hi suma cada punt d'Astúcia.
const SNEAK_MELEE_MULT := 2.0
const SNEAK_RANGED_MULT := 1.5
const SNEAK_PER_ASTUCIA := 0.01

## Meitat de l'angle (graus) que cobreix la guàrdia: pels costats i l'esquena no
## s'hi atura res.
const BLOCK_HALF_ANGLE := 70.0

## Cop fort (mantenint el botó d'atacar amb una arma cos a cos o els punys):
## segons que cal mantenir-lo, mal i temps fins a l'atac següent.
const HEAVY_HOLD_TIME := 0.55
const HEAVY_DAMAGE_MULT := 2.2
const HEAVY_COOLDOWN_MULT := 1.6


## Munició que gasta cada tipus d'arma amb carregador.
const AMMO_BY_DAMAGE := {
	Attribute.PLOM: &"municio_plom",
	Attribute.ROVELL: &"municio_escopeta",
	Attribute.VOLTAGE: &"bateria",
}
## Trets que dona cada unitat de munició (1 si no hi surt): una bateria en dona
## uns quants.
const ROUNDS_PER_AMMO := {&"bateria": 4}
## Cada punt de Voltage, un 1 % de trets que no gasten càrrega.
const FREE_SHOT_PER_VOLTAGE := 0.01
const FREE_SHOT_MAX := 0.5


## Objecte que cal portar per recarregar aquesta arma (&"" si no en gasta).
## Mana el model original: una millora del banc no canvia el calibre.
static func ammo_id(weapon: ItemDef) -> StringName:
	if weapon == null or not weapon.has_magazine():
		return &""
	var model := ItemDB.by_id(MagazineStore.model_of(weapon))
	var dtype := model.damage_type if model != null else weapon.damage_type
	return AMMO_BY_DAMAGE.get(dtype, &"")


## Trets que dona una unitat de la munició d'aquesta arma.
static func rounds_per_ammo(weapon: ItemDef) -> int:
	return int(ROUNDS_PER_AMMO.get(ammo_id(weapon), 1))


## Probabilitat que un tret d'arc no gasti càrrega: qui en sap l'aprofita més.
static func free_shot_chance(weapon: ItemDef, voltage: int) -> float:
	if ammo_id(weapon) != &"bateria":
		return 0.0
	return minf(FREE_SHOT_MAX, float(voltage) * FREE_SHOT_PER_VOLTAGE)


## Cert si l'arma es juga cos a cos (tipus de mal Violència).
static func is_melee(weapon: ItemDef) -> bool:
	if weapon == null:
		return true  # sense arma: puny, cos a cos
	return weapon.damage_type == UNARMED_DAMAGE_TYPE


## Abast de l'atac amb aquesta arma. Els fusells arriben més enllà de
## `RANGED_RANGE`, i una mira d'augment deixa aprofitar-los de més lluny.
static func attack_range(weapon: ItemDef) -> float:
	if is_melee(weapon):
		return MELEE_RANGE
	return maxf(RANGED_RANGE, maxf(float(ShotModel.profile(weapon)["far"]), WeaponOptics.reach(weapon)))


## Cadència de tir en atacs per segon. Sense arma, la dels punys; si l'arma no
## en defineix cap, la de per defecte segons el tipus (cos a cos o distància).
static func fire_rate(weapon: ItemDef) -> float:
	if weapon == null:
		return UNARMED_FIRE_RATE
	if weapon.fire_rate > 0.0:
		return weapon.fire_rate
	return 1.0 / (MELEE_COOLDOWN if is_melee(weapon) else ATTACK_COOLDOWN)


## Temps entre atacs amb aquesta arma, derivat de la seva cadència de tir.
static func attack_cooldown(weapon: ItemDef) -> float:
	return 1.0 / fire_rate(weapon)


## Probabilitat de crític d'un atac (0.0 a 1.0). Sense arma, la del puny.
static func crit_chance(weapon: ItemDef) -> float:
	if weapon == null:
		return UNARMED_CRIT_CHANCE
	return clampf(weapon.crit_chance, 0.0, 1.0)


## Multiplicador del mal d'un crític. Sense arma, el del puny.
static func crit_multiplier(weapon: ItemDef) -> float:
	if weapon == null:
		return UNARMED_CRIT_MULTIPLIER
	return maxf(1.0, weapon.crit_multiplier)


## Decideix si un impacte és crític. `roll` és un valor aleatori [0, 1) que es
## passa des de fora perquè les proves puguin ser deterministes.
static func is_critical(weapon: ItemDef, roll: float) -> bool:
	return roll >= 0.0 and roll < crit_chance(weapon)


## Potència de mal d'un atac abans de les resistències de la víctima.
## Sense arma fa servir el puny (escalat per Violència); amb arma, el mal
## base escalat per l'atribut de combat del mateix tipus que l'arma.
## `talent_mult` l'aplica el cridador amb els talents ofensius del jugador.
## `critical` aplica el multiplicador de crític de l'arma.
static func attack_power(
	weapon: ItemDef,
	attacker_stats: CharacterStats,
	talent_mult: float = 1.0,
	critical: bool = false,
) -> float:
	var base := UNARMED_BASE_DAMAGE
	var dtype: StringName = UNARMED_DAMAGE_TYPE
	if weapon != null:
		base = weapon.base_damage
		dtype = weapon.damage_type
	var attr_value := 0
	if attacker_stats != null:
		attr_value = attacker_stats.get_attribute(dtype)
	var power := base * (1.0 + float(attr_value) * ATTACK_PER_ATTRIBUTE) * maxf(0.0, talent_mult)
	if critical:
		power *= crit_multiplier(weapon)
	return power


## Multiplicador d'un atac per sorpresa segons l'arma i l'Astúcia.
static func sneak_multiplier(weapon: ItemDef, attacker_stats: CharacterStats) -> float:
	var astucia := attacker_stats.get_attribute(Attribute.ASTUCIA) if attacker_stats != null else 0
	return (SNEAK_MELEE_MULT if is_melee(weapon) else SNEAK_RANGED_MULT) \
		+ float(astucia) * SNEAK_PER_ASTUCIA


## Cert si `source` queda davant de `body`, dins del que cobreix la guàrdia.
static func is_frontal(body: Node3D, source: Vector3) -> bool:
	var to := source - body.global_position
	var forward := -body.global_transform.basis.z
	var angle := Vector2(forward.x, forward.z).angle_to(Vector2(to.x, to.z))
	return absf(angle) <= deg_to_rad(BLOCK_HALF_ANGLE)


## El tipus de mal d'un atac (per passar-lo a la víctima).
static func damage_type(weapon: ItemDef) -> StringName:
	return UNARMED_DAMAGE_TYPE if weapon == null else weapon.damage_type

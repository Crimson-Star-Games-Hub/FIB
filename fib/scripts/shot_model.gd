class_name ShotModel
extends RefCounted
## Com surt un tret: dispersió segons com et mous i si apuntes, perdigons,
## caiguda del mal amb la distància i retrocés. Només valors i càlculs; qui
## llança els raigs és `PlayerAttack`.
##
## Les armes es busquen pel seu model original: una pistola millorada continua
## sent una pistola, amb el que hi afegeixin les millores.

## - `spread`: desviació màxima (graus) dret, quiet i sense apuntar.
## - `aimed`: la mateixa, apuntant.
## - `pellets`: projectils per tret; el mal es reparteix entre tots.
## - `near` / `far`: fins a `near` metres fa tot el mal; de `far` enllà, `min_mult`.
## - `recoil`: graus que puja la vista a cada tret.
const PROFILES := {
	&"pistola_plom": {"spread": 2.0, "aimed": 0.3, "pellets": 1,
		"near": 18.0, "far": 50.0, "min_mult": 0.4, "recoil": 1.1},
	&"pistola_casolana": {"spread": 2.8, "aimed": 0.7, "pellets": 1,
		"near": 12.0, "far": 38.0, "min_mult": 0.3, "recoil": 1.9},
	&"escopeta_rovell": {"spread": 5.0, "aimed": 3.4, "pellets": 8,
		"near": 7.0, "far": 24.0, "min_mult": 0.15, "recoil": 4.0},
	&"arc_voltage": {"spread": 1.2, "aimed": 0.2, "pellets": 1,
		"near": 14.0, "far": 32.0, "min_mult": 0.4, "recoil": 0.5},
}
const DEFAULT_PROFILE := &"pistola_plom"
## Cos a cos no hi ha ni dispersió ni caiguda.
const MELEE_PROFILE := {"spread": 0.0, "aimed": 0.0, "pellets": 1,
	"near": Combat.MELEE_RANGE, "far": Combat.MELEE_RANGE, "min_mult": 1.0, "recoil": 0.0}

## Com canvia la dispersió segons el moviment.
const WALK_MULT := 1.6
const RUN_MULT := 2.6
const CROUCH_MULT := 0.7
const STILL_SPEED := 0.5
const RUN_SPEED := 6.5
## Efecte de les millores del banc sobre la dispersió.
const MOD_SPREAD := {&"mira_pistola": 0.7, &"canon_allargat": 0.8, &"canon_retallat": 1.25}


static func profile(weapon: ItemDef) -> Dictionary:
	if Combat.is_melee(weapon):
		return MELEE_PROFILE
	return PROFILES.get(MagazineStore.model_of(weapon), PROFILES[DEFAULT_PROFILE])


static func pellets(weapon: ItemDef) -> int:
	return int(profile(weapon)["pellets"])


static func recoil(weapon: ItemDef) -> float:
	return deg_to_rad(float(profile(weapon)["recoil"]))


## Desviació màxima (radians) d'un tret fet a aquesta velocitat i postura.
static func spread(weapon: ItemDef, speed: float, aiming: bool, crouched: bool) -> float:
	var angle := float(profile(weapon)["aimed" if aiming else "spread"])
	if speed >= RUN_SPEED:
		angle *= RUN_MULT
	elif speed > STILL_SPEED:
		angle *= WALK_MULT
	if crouched:
		angle *= CROUCH_MULT
	if weapon != null:
		for mod in weapon.mods:
			angle *= float(MOD_SPREAD.get(mod, 1.0))
	return deg_to_rad(angle)


## Fracció del mal que queda a aquesta distància [min_mult..1].
static func falloff(weapon: ItemDef, distance: float) -> float:
	var p := profile(weapon)
	if distance <= float(p["near"]):
		return 1.0
	return remap(minf(distance, float(p["far"])), float(p["near"]), float(p["far"]),
		1.0, float(p["min_mult"]))


## Direcció d'un projectil dins del con de dispersió. `roll_angle` i
## `roll_radius` són aleatoris [0, 1), passats de fora perquè es pugui provar.
static func deviate(basis: Basis, max_angle: float, roll_angle: float, roll_radius: float) -> Vector3:
	var off := tan(max_angle) * sqrt(roll_radius)
	var turn := roll_angle * TAU
	return (-basis.z + basis.x * cos(turn) * off + basis.y * sin(turn) * off).normalized()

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
	# Armes de `WeaponCatalog`. Els fusells arriben més lluny; els automàtics tenen poc
	# retrocés per tret perquè se suma a cada bala.
	&"glock_17": {"spread": 2.0, "aimed": 0.35, "pellets": 1,
		"near": 18.0, "far": 48.0, "min_mult": 0.4, "recoil": 0.9},
	&"colt_1911": {"spread": 2.2, "aimed": 0.35, "pellets": 1,
		"near": 18.0, "far": 48.0, "min_mult": 0.4, "recoil": 1.5},
	&"colt_python": {"spread": 1.9, "aimed": 0.25, "pellets": 1,
		"near": 22.0, "far": 60.0, "min_mult": 0.45, "recoil": 2.6},
	&"uzi": {"spread": 3.4, "aimed": 1.3, "pellets": 1,
		"near": 12.0, "far": 38.0, "min_mult": 0.3, "recoil": 0.55},
	&"mp5": {"spread": 2.6, "aimed": 0.7, "pellets": 1,
		"near": 16.0, "far": 46.0, "min_mult": 0.35, "recoil": 0.45},
	&"ak47": {"spread": 2.6, "aimed": 0.6, "pellets": 1,
		"near": 35.0, "far": 90.0, "min_mult": 0.5, "recoil": 0.9},
	&"m4a1": {"spread": 2.2, "aimed": 0.4, "pellets": 1,
		"near": 38.0, "far": 95.0, "min_mult": 0.5, "recoil": 0.65},
	&"cetme_c": {"spread": 2.7, "aimed": 0.5, "pellets": 1,
		"near": 42.0, "far": 110.0, "min_mult": 0.55, "recoil": 1.3},
	&"mauser_m43": {"spread": 2.6, "aimed": 0.08, "pellets": 1,
		"near": 60.0, "far": 140.0, "min_mult": 0.7, "recoil": 3.0},
	&"dragunov_svd": {"spread": 3.0, "aimed": 0.06, "pellets": 1,
		"near": 60.0, "far": 150.0, "min_mult": 0.7, "recoil": 2.2},
	&"winchester_94": {"spread": 2.3, "aimed": 0.25, "pellets": 1,
		"near": 30.0, "far": 80.0, "min_mult": 0.5, "recoil": 2.2},
	&"remington_870": {"spread": 4.6, "aimed": 3.0, "pellets": 8,
		"near": 8.0, "far": 28.0, "min_mult": 0.15, "recoil": 3.8},
	&"taser_x26": {"spread": 1.6, "aimed": 0.4, "pellets": 1,
		"near": 7.0, "far": 14.0, "min_mult": 0.2, "recoil": 0.3},
}
## Armes sense pólvora: ni fogonada ni fum.
const SMOKELESS: Array[StringName] = [&"arc_voltage", &"taser_x26"]
const SMOKE_MIN := 0.6
const SMOKE_MAX := 2.6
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
const MOD_SPREAD := {
	&"mira_pistola": 0.7, &"canon_allargat": 0.8, &"canon_retallat": 1.25,
	&"mira_punt_vermell": 0.7, &"mira_telescopica": 0.6, &"mira_variable": 0.5,
	&"mira_nocturna": 0.7, &"mira_termica": 0.7,
}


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


## Fum i fogonada d'un tret: 1 en una pistola, més com més retrocés té l'arma.
static func smoke(weapon: ItemDef) -> float:
	if weapon == null or Combat.is_melee(weapon) or weapon.throwable or SMOKELESS.has(weapon.model_id()):
		return 0.0
	return clampf(sqrt(rad_to_deg(recoil(weapon))), SMOKE_MIN, SMOKE_MAX)

class_name WeaponModelLibrary
extends RefCounted
## Compatibilitat del registre de models d'armes (Fase E).
##
## Des de la Fase C tots els models d'armes del joc són els HERO fets a Blender
## (`HeroWeaponLibrary` / `assets/models/hero_extra/`). Aquesta classe es manté
## com a façana perquè `item_pickup.gd`, `weapon_viewmodel.gd` i les proves
## continuïn tenint un únic punt d'entrada, però ja no apunta al PSX Mega Pack:
## delega sempre en `HeroWeaponLibrary`.

static func has_model(id: StringName) -> bool:
	return HeroWeaponLibrary.has_model(id)


static func model_path(id: StringName) -> String:
	return HeroWeaponLibrary.model_path(id)


static func model_ids() -> Array:
	return HeroWeaponLibrary.model_ids()


## Llistat de compatibilitat amb el contracte antic (les 7 armes del joc).
const COMPAT_WEAPON_IDS: Array[StringName] = [
	&"pistola_plom", &"pistola_casolana", &"escopeta_rovell", &"barra_ferro",
	&"bat_violencia", &"arc_voltage", &"quitapenas",
]


## Crea el model HERO de l'arma ja orientat canònicament (foc cap a -Z, cos a
## cos cap a +Y). Retorna null si l'arma no té model.
static func make(id: StringName) -> Node3D:
	return HeroWeaponLibrary.make(id)


## El mateix model, amb ombra, per a armes que són al món.
static func make_world(id: StringName) -> Node3D:
	return HeroWeaponLibrary.make_world(id)

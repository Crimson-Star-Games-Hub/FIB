class_name EbreFront
extends RefCounted
## De qui és la riba nord de Zaragoza a cada moment de la guerra, només amb flags: d'aquí surten on arriba el
## jugador, on deixa el cotxe, si hi ha traginer i si el campament de la Horda és dret, ple o abandonat.
## Ordre: bàndol triat → «La riba nord» (cau el Control Norte) → campament → escaramussa → batalla.
## No pot fer servir `GameState` ni res que en depengui: les fitxes dels llocs la criden.
## Una partida desada d'abans que existís la missió porta l'escaramussa armada, i això ja val com a campament.

const ARMED := "marxa_riba_armada"
const FALLEN := "marxa_riba_caigut"
const DONE := "marxa_riba_feta"
const SAVED := "marxa_riba_salvats"
const MANY_SAVED := "marxa_riba_molts"
const SKIRMISH_ARMED := "escaramussa_armada"
const SKIRMISH_WON := "escaramussa_guanyada"
const BATTLE_ARMED := "batalla_presa_armada"
const BATTLE_DONE := "batalla_presa_resolta"

const ZARAGOZA := &"zaragoza"


static func _on(flags: Dictionary, flag: String) -> bool:
	return bool(flags.get(flag, false))


## El Control Norte ja no és de la Confederació (o no ho va ser durant la guerra).
static func control_fallen(flags: Dictionary) -> bool:
	return _on(flags, FALLEN) or camp_raised(flags)


## El campament s'ha plantat. Es queda dret per sempre, encara que no hi visqui ningú.
static func camp_raised(flags: Dictionary) -> bool:
	return _on(flags, DONE) or _on(flags, SKIRMISH_ARMED)


## La Horda hi viu: ha guanyat la batalla o encara no s'ha fet.
static func camp_lived_in(flags: Dictionary) -> bool:
	return camp_raised(flags) and not _on(flags, "batalla_cde_guanyada")


## Qui va amb la Confederació no pot entrar pel nord mentre la Horda el tingui: arriba per l'Aljafería.
static func detour(flags: Dictionary) -> bool:
	return _on(flags, "marxa_costat_cde") and control_fallen(flags) and not _on(flags, "batalla_cde_guanyada")


static func north_open(flags: Dictionary) -> bool:
	return not detour(flags)


## Per on s'entra a Zaragoza des de fora, si no és per on sempre: `{scene, arrival}`.
static func entry(flags: Dictionary) -> Dictionary:
	if detour(flags):
		return {"scene": "zaragoza_aljaferia", "arrival": &"zaragoza_aljaferia_cami"}
	if not _on(flags, "marxa_costat_horda"):
		return {}
	if camp_lived_in(flags) and control_fallen(flags):
		return {"scene": "zaragoza", "arrival": &"zaragoza_campament"}
	if _on(flags, ARMED) and not control_fallen(flags):
		return {"scene": "zaragoza", "arrival": &"zaragoza_cami_nord"}
	return {}

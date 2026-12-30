class_name WeaponSoundLibrary
extends RefCounted
## Registre únic dels sons de les armes.
##
## Cada arma equipable té un **so d'atac propi** i, si fa servir carregador, un
## **so de recàrrega propi**. Els noms de fitxer no es repeteixen entre armes:
## així cada pistola, escopeta, arc o arma cos a cos sona diferent. Les variants
## de fabricació hereten el so de l'arma base a través de `model_id()`.
##
## Els sons de les armes de foc surten de `assets/Sounds/Guns/`; les armes cos a
## cos fan servir els efectes de cop de `assets/Production/500-game-sound-effects/`,
## perquè la carpeta `Guns` no conté cap so de cop ni de brandament.

const GUNS_DIR := "res://assets/Sounds/Guns/"
## Muntats amb `tools/make_weapon_sounds.py` a partir de les gravacions de dalt.
const REALS_DIR := GUNS_DIR + "Reals/"
const ENERGY_DIR := "res://assets/Production/500-game-sound-effects/18_sci_fi_energy/"
const MELEE_DIR := "res://assets/Production/500-game-sound-effects/04_combat_melee/"

## So que sona en atacar. Les armes llançables (Quitapenas) hi tenen el so de
## llançament; els punys no hi són perquè no són una arma equipable.
const ATTACK_PATHS := {
	&"pistola_plom": GUNS_DIR + "9mm_shot.mp3",
	&"pistola_casolana": GUNS_DIR + "lever_action_shot.mp3",
	&"escopeta_rovell": GUNS_DIR + "shotgun_shot.mp3",
	&"arc_voltage": GUNS_DIR + "electro_sniper.mp3",
	&"quitapenas": GUNS_DIR + "throwing_a_spear.mp3",
	&"bat_violencia": MELEE_DIR + "swing_48kHz_16bit_0.32s_01_s37.wav",
	&"barra_ferro": MELEE_DIR + "swing_48kHz_16bit_0.22s_06_s35.wav",
	&"matxet": MELEE_DIR + "knife_slash_48kHz_16bit_0.51s_02_s14.wav",
	&"katana": MELEE_DIR + "sword_sound_48kHz_16bit_0.54s_01_s47.wav",
	&"taser_x26": ENERGY_DIR + "zap_48kHz_16bit_0.97s_01_s11.wav",
	&"glock_17": REALS_DIR + "glock_17_shot.wav",
	&"colt_1911": REALS_DIR + "colt_1911_shot.wav",
	&"colt_python": REALS_DIR + "colt_python_shot.wav",
	&"uzi": REALS_DIR + "uzi_shot.wav",
	&"mp5": REALS_DIR + "mp5_shot.wav",
	&"ak47": REALS_DIR + "ak47_shot.wav",
	&"m4a1": REALS_DIR + "m4a1_shot.wav",
	&"cetme_c": REALS_DIR + "cetme_c_shot.wav",
	&"mauser_m43": REALS_DIR + "mauser_m43_shot.wav",
	&"dragunov_svd": REALS_DIR + "dragunov_svd_shot.wav",
	&"winchester_94": REALS_DIR + "winchester_94_shot.wav",
	&"remington_870": REALS_DIR + "remington_870_shot.wav",
}

## So que sona en començar una recàrrega. Només les armes amb `magazine_size`
## > 0 en tenen; la resta no apareixen al registre.
const RELOAD_PATHS := {
	&"pistola_plom": GUNS_DIR + "reload_rifle.mp3",
	&"pistola_casolana": GUNS_DIR + "gun_cocking.mp3",
	&"escopeta_rovell": GUNS_DIR + "shotgun_rack.mp3",
	&"glock_17": REALS_DIR + "glock_17_reload.wav",
	&"colt_1911": REALS_DIR + "colt_1911_reload.wav",
	&"colt_python": REALS_DIR + "colt_python_reload.wav",
	&"uzi": REALS_DIR + "uzi_reload.wav",
	&"mp5": REALS_DIR + "mp5_reload.wav",
	&"ak47": REALS_DIR + "ak47_reload.wav",
	&"m4a1": REALS_DIR + "m4a1_reload.wav",
	&"cetme_c": REALS_DIR + "cetme_c_reload.wav",
	&"mauser_m43": REALS_DIR + "mauser_m43_reload.wav",
	&"dragunov_svd": REALS_DIR + "dragunov_svd_reload.wav",
	&"winchester_94": REALS_DIR + "winchester_94_reload.wav",
	&"remington_870": REALS_DIR + "remington_870_reload.wav",
}

## Caché de fluxos carregats per no llegir el disc a cada tret.
static var _streams: Dictionary = {}


## Id que decideix el perfil de so: les variants modificades hereten el de
## l'objecte original, igual que fan els models 3D.
static func weapon_id(weapon: ItemDef) -> StringName:
	if weapon == null:
		return &""
	return weapon.model_id()


## Cert si l'arma té un so d'atac registrat.
static func has_attack(weapon: ItemDef) -> bool:
	return ATTACK_PATHS.has(weapon_id(weapon))


## Ruta del so d'atac de l'arma (buida si no en té).
static func attack_path(weapon: ItemDef) -> String:
	return String(ATTACK_PATHS.get(weapon_id(weapon), ""))


## Ruta del so de recàrrega de l'arma (buida si no en té).
static func reload_path(weapon: ItemDef) -> String:
	return String(RELOAD_PATHS.get(weapon_id(weapon), ""))


## Flux del so d'atac, o `null` si l'arma no en té o el fitxer no es pot
## carregar.
static func attack_stream(weapon: ItemDef) -> AudioStream:
	return stream_for_path(attack_path(weapon))


## Flux del so de recàrrega, o `null` si l'arma no en té.
static func reload_stream(weapon: ItemDef) -> AudioStream:
	return stream_for_path(reload_path(weapon))


## Llistat d'identificadors d'arma que tenen so d'atac.
static func attack_ids() -> Array:
	return ATTACK_PATHS.keys()


## Llistat d'identificadors d'arma que tenen so de recàrrega.
static func reload_ids() -> Array:
	return RELOAD_PATHS.keys()


## Carrega (i recorda) un flux d'àudio. Retorna `null` si la ruta és buida o
## el recurs no existeix.
static func stream_for_path(path: String) -> AudioStream:
	if path.is_empty():
		return null
	if _streams.has(path):
		return _streams[path] as AudioStream
	var stream := load(path) as AudioStream
	_streams[path] = stream
	return stream


## Buida la caché de fluxos. Els tests la fan servir en acabar per no deixar
## recursos retinguts fins al tancament del procés.
static func clear_cache() -> void:
	_streams.clear()

class_name Health
extends Resource
## Salut del personatge.
##
## Els PV màxims depenen de Supervivència. Els atributs de combat NO donen
## defensa innata: el mal només baixa per les resistències explícites que es
## fixen amb `set_resistances()` (el blindatge o la pell d'un enemic; per al
## jugador, la defensa ve de l'armadura i dels talents, abans d'arribar aquí).
## La curació es multiplica per la Medicina.

signal hp_changed(current: float, maximum: float)
signal damaged(amount: float, damage_type: StringName)
signal healed(amount: float)
signal died

# --- Balanç (tot configurable) ---------------------------------------------

## PV base abans de comptar Supervivència.
const BASE_MAX_HP := 100.0
## Supervivència: PV màxims extra = Supervivència * AQUEST.
const SURVIVAL_HP_PER_POINT := 1.0
## Corba de les resistències explícites: reducció = def / (def + AQUEST).
## Mai arriba a 100%.
const RESIST_SCALE := 50.0
## Medicina: curació extra = base * (1 + Medicina * AQUEST).
const MEDICINE_HEAL_PER_POINT := 0.01

# --- Estat ------------------------------------------------------------------

var _stats: CharacterStats
var _current_hp: float = 0.0
## PV màxims fixos. Si >= 0, substitueix el càlcul normal (per a enemics).
var _max_hp_override: float = -1.0
## PV màxims extra que aporten talents com Pell dura. El fixa `GameState`.
var bonus_max_hp: float = 0.0
## Resistències explícites per tipus de mal (defensa de la corba
## `def / (def + RESIST_SCALE)`). Buit per al jugador i per als NPCs: només
## les criatures i màquines amb blindatge/pell pròpia en fixen.
var _resistances: Dictionary = {}


func _init(stats: CharacterStats = null) -> void:
	if stats != null:
		setup(stats)


## Connecta la salut a les estadístiques i la posa a plena.
func setup(stats: CharacterStats) -> void:
	_stats = stats
	_current_hp = max_hp()
	hp_changed.emit(_current_hp, max_hp())


## Fixa uns PV màxims exactes (independent de Supervivència) i cura a plens.
## Pensat per a enemics. Passa un valor negatiu per tornar a la fórmula.
func set_max_hp(value: float) -> void:
	_max_hp_override = value
	_current_hp = max_hp()
	hp_changed.emit(_current_hp, max_hp())


## Fixa els PV màxims extra dels talents. Si el màxim puja, la salut actual
## puja el mateix tant (el talent es nota a l'instant); si baixa, es retalla.
func set_bonus_max_hp(value: float) -> void:
	var before_max := max_hp()
	bonus_max_hp = maxf(0.0, value)
	var after_max := max_hp()
	if after_max > before_max:
		_current_hp = minf(after_max, _current_hp + (after_max - before_max))
	else:
		_current_hp = minf(_current_hp, after_max)
	hp_changed.emit(_current_hp, max_hp())


# --- Consultes ---------------------------------------------------------------

func get_stats() -> CharacterStats:
	return _stats


func current_hp() -> float:
	return _current_hp


func is_dead() -> bool:
	return _current_hp <= 0.0


## PV màxims: base + aportació d'Supervivència + bonus de talents (o l'override
## si n'hi ha, que s'usa per als enemics).
func max_hp() -> float:
	if _max_hp_override >= 0.0:
		return _max_hp_override
	if _stats == null:
		return BASE_MAX_HP + bonus_max_hp
	return BASE_MAX_HP + float(_stats.get_attribute(Attribute.SUPERVIVENCIA)) * SURVIVAL_HP_PER_POINT + bonus_max_hp


## Fixa les resistències explícites per tipus de mal (p. ex. el blindatge
## d'un sentinella). Substitueix les anteriors; els valors negatius es retallen
## a 0. Els atributs de combat del personatge no hi tenen res a veure.
func set_resistances(resistances: Dictionary) -> void:
	_resistances.clear()
	for dtype in resistances:
		if Attribute.is_damage_type(dtype):
			_resistances[dtype] = maxf(0.0, float(resistances[dtype]))


## Fracció de mal reduïda [0..1) per les resistències explícites contra un
## tipus de mal concret. Sense resistències explícites és sempre 0: pujar un
## atribut de combat no protegeix de res.
func resistance(damage_type: StringName) -> float:
	var defense := float(_resistances.get(Attribute.sanitize(damage_type), 0.0))
	if defense <= 0.0:
		return 0.0
	return defense / (defense + RESIST_SCALE)


## Mal final aplicat després de la resistència, per a un tipus i mal base.
func compute_damage(damage_type: StringName, base_amount: float) -> float:
	return maxf(0.0, base_amount) * (1.0 - resistance(damage_type))


# --- Accions -----------------------------------------------------------------

## Aplica mal d'un tipus concret. Retorna el mal realment aplicat.
##
## `min_hp` permet que un cop letal deixi el personatge amb aquests PV en lloc
## de matar-lo (l'usa el talent Últim alè). Si el mal és inferior, no canvia res.
func take_damage(damage_type: StringName, base_amount: float, min_hp: float = 0.0) -> float:
	if is_dead():
		return 0.0
	damage_type = Attribute.sanitize(damage_type)
	var applied := compute_damage(damage_type, base_amount)
	var new_hp := maxf(min_hp, _current_hp - applied)
	var real_damage := maxf(0.0, _current_hp - new_hp)
	_current_hp = new_hp
	damaged.emit(real_damage, damage_type)
	hp_changed.emit(_current_hp, max_hp())
	if _current_hp <= 0.0:
		died.emit()
	return real_damage


## Cura una quantitat base, amplificada per la Medicina. Retorna la curació real.
func heal(base_amount: float) -> float:
	if is_dead() or base_amount <= 0.0:
		return 0.0
	var multiplier := 1.0
	if _stats != null:
		multiplier += float(_stats.get_attribute(Attribute.MEDICINA)) * MEDICINE_HEAL_PER_POINT
	var before := _current_hp
	_current_hp = minf(max_hp(), _current_hp + base_amount * multiplier)
	var restored := _current_hp - before
	if restored > 0.0:
		healed.emit(restored)
		hp_changed.emit(_current_hp, max_hp())
	return restored


## Torna a posar la salut a (o aprop de) els màxims actuals.
func revive(ratio: float = 1.0) -> void:
	_current_hp = max_hp() * clampf(ratio, 0.0, 1.0)
	hp_changed.emit(_current_hp, max_hp())


## Restaura uns PV concrets (guardat). Es retalla a l'interval 0..màxim.
func set_current_hp(value: float) -> void:
	_current_hp = clampf(value, 0.0, max_hp())
	hp_changed.emit(_current_hp, max_hp())

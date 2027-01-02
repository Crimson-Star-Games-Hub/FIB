class_name WarChampion
extends Node
## Un cap que es planta al final d'una batalla: la Capitana Gascón o el cacic Brama. Porta un NPC normal i
## hi afegeix el que el fa diferent: molta vida, tres fases, gent que crida cada cop que el fereixen i
## càrregues que llença on és el jugador (`WarShell`, amb el cercle que avisa). L'últim cop no el mata:
## queda a 1 i surt `beaten`; què se'n fa ho decideix la batalla.

signal beaten(npc: NPC)
## Ha canviat de fase i vol reforços.
signal called(phase: int)

## Part del mal que rep de qui no és el jugador: el duel és teu.
const CROWD_DAMAGE := 0.12
const PHASES: Array[float] = [0.66, 0.33]
const SHEETS := {
	&"gascon": {
		"title": "CAPITANA GASCÓN", "hp": 1500.0, "charge_every": 8.5, "charge_delay": 1.9, "charge_damage": 44.0,
		"charge": "Fora d'aquí, que peta!",
		"lines": ["Aquesta presa l'engreixava jo abans que cap de vosaltres tingués set. No passareu!",
			"Encara gira! Mentre giri, no passa ningú! A mi, la guàrdia!",
			"Doncs amb mi a sota! Obriu-ho tot!"],
		"last": "Ja n'hi ha prou. Que treguin els meus de sota.",
	},
	&"brama": {
		"title": "CACIC BRAMA", "hp": 1250.0, "charge_every": 8.5, "charge_delay": 1.9, "charge_damage": 44.0,
		"charge": "Foc! Traieu-me'ls de sobre!",
		"lines": ["Vuit dies de camí i un got al dia! Aquesta aigua és nostra!",
			"No recula ningú! Darrere no hi ha res per beure!",
			"Si jo no bec, aquí no beu ningú!"],
		"last": "L'aigua... era per a tots.",
	},
}
## Cada fase ataca més de pressa i pega més fort.
const FASTER := 0.78
const HARDER := 1.18
const CHARGE_RANGE := 32.0
const LINE_TIME := 4.5
## Quan s'ha replegat: des d'on torna a lluitar i quant es pot allunyar del lloc nou.
const RETREAT_ENGAGE := 15.0
const RETREAT_LEASH := 9.0

var npc: NPC
var sheet: Dictionary
## Camí que fa en cada fase, si la batalla n'hi posa: el replegament amb escenari.
var stages: Array[Array] = []
var phase := 0
var _charge_left := 6.0
var _bar: ChampionBar
var _done := false


static func lead(parent: Node, who: NPC, id: StringName) -> WarChampion:
	var out := WarChampion.new()
	out.name = "Cap"
	out.npc = who
	out.sheet = SHEETS[id]
	parent.add_child(out)
	return out


func _ready() -> void:
	npc.champion = true
	npc.troop = false
	npc.health.set_max_hp(sheet["hp"])
	npc.health.set_current_hp(sheet["hp"])
	npc.health.hp_changed.connect(_on_hp_changed)
	_bar = ChampionBar.new()
	add_child(_bar)
	_bar.show_champion(sheet["title"], 1.0, PHASES)
	_shout(sheet["lines"][0])


func _physics_process(delta: float) -> void:
	if _done or GameState.modal_open or not is_instance_valid(npc):
		return
	_charge_left -= delta
	if _charge_left > 0.0:
		return
	var player := npc._player_node()
	if player == null or npc.global_position.distance_to(player.global_position) > CHARGE_RANGE:
		_charge_left = 1.0
		return
	_charge_left = float(sheet["charge_every"]) * pow(FASTER, phase)
	_throw_charges(player.global_position)


## Una càrrega per fase: la primera, als peus del jugador; les altres li tallen la sortida.
func _throw_charges(at: Vector3) -> void:
	if phase > 0 or randf() < 0.5:
		_say(sheet["charge"])
	for i in phase + 1:
		var away := Vector3.ZERO if i == 0 else Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(3.0, 5.5)
		WarShell.drop(npc.get_parent(), at + away, float(sheet["charge_delay"]) + 0.35 * i, sheet["charge_damage"], 3.4)


func _on_hp_changed(current: float, maximum: float) -> void:
	if _done:
		return
	var share := current / maximum
	_bar.show_champion(sheet["title"], share, PHASES)
	if current <= 1.0:
		_done = true
		_bar.queue_free()
		npc.champion = false
		beaten.emit.call_deferred(npc)
		return
	while phase < PHASES.size() and share <= PHASES[phase]:
		phase += 1
		npc.attack_cooldown *= FASTER
		npc.attack_damage *= HARDER
		_shout(sheet["lines"][phase])
		if not stages.is_empty():
			npc.fall_back(stages[mini(phase, stages.size() - 1)], RETREAT_ENGAGE, RETREAT_LEASH)
		called.emit(phase)


func _shout(text: String) -> void:
	_say(text)
	SoundCues.notify(npc, "%s crida" % npc.display_name, npc.global_position)


func _say(text: String) -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_subtitle"):
		hud.call("show_subtitle", npc.display_name, text, LINE_TIME)
	if npc.animator() != null:
		npc.animator().play_talk_burst(LINE_TIME * 0.6)

extends RefCounted
## Crits de combat: frases curtes en subtítol que diuen què fa l'enemic (t'ha
## vist, recarrega, t'ha perdut...). A més d'ambient, són informació: sentir que
## algú recarrega vol dir que tens dos segons.
##
## No trepitgen cap diàleg ni cap subtítol que ja es llegeixi, i es reparteixen
## en el temps perquè un grup no cridi tot alhora.

const SPOTTED := &"vist"
const LOST := &"perdut"
const GIVE_UP := &"rendit"
const RELOAD := &"recarrega"
const HURT := &"ferit"
const HELP := &"ajuda"
const GUNPOINT := &"encanonat"

## Mil·lisegons entre dos crits qualssevol, i entre dos del mateix tipus.
const GAP_MS := 3500
const SAME_KIND_GAP_MS := 11000
const DURATION := 2.4
## Més lluny d'això no se sent.
const RANGE := 26.0

const LINES := {
	SPOTTED: ["És allà!", "Ja et tinc!", "No et moguis d'aquí!"],
	LOST: ["On s'ha ficat?", "L'he perdut de vista.", "Mireu pels racons!"],
	GIVE_UP: ["Res. Ha marxat.", "Ja tornarà. Sempre tornen."],
	RELOAD: ["Recarrego!", "Cobriu-me!", "Un moment, estic buit!"],
	HURT: ["Em dessagno...", "No en sortirà viu ningú, d'aquí!"],
	HELP: ["A mi! És aquí!", "Aquí, de pressa!"],
	GUNPOINT: ["No dispari! No dispari!", "Tranquil·litat... No porto res.", "Per favor, abaixi l'arma."],
}
## Els Vàndalos parlen d'una altra manera.
const VANDAL_LINES := {
	SPOTTED: ["Carn fresca!", "Mira qui ha vingut a morir!"],
	LOST: ["Surt, rata!", "Et sento respirar..."],
	GIVE_UP: ["Bah. S'ha acabat la festa."],
	RELOAD: ["Aguanta, que en tinc més!", "Recarrego, collons!"],
	HURT: ["Això m'ho pagaràs!"],
	HELP: ["Tots cap aquí!", "Va, que és nostre!"],
}

static var _last_ms := -100000
static var _last_by_kind: Dictionary = {}
static var last_line := ""


## Fa cridar `npc`. Cert si s'ha dit.
static func say(npc: NPC, kind: StringName) -> bool:
	if npc._dead or npc.is_robot or not npc.is_inside_tree():
		return false
	var now := Time.get_ticks_msec()
	if now - _last_ms < GAP_MS or now - int(_last_by_kind.get(kind, -100000)) < SAME_KIND_GAP_MS:
		return false
	var hud := npc.get_tree().get_first_node_in_group("hud")
	var player := npc._player_node()
	if hud == null or player == null or npc._modal_open() \
			or not hud.has_method("is_subtitle_visible") or hud.is_subtitle_visible() \
			or player.global_position.distance_to(npc.global_position) > RANGE:
		return false
	last_line = line_for(npc, kind)
	hud.show_subtitle(npc.display_name, last_line, DURATION)
	_last_ms = now
	_last_by_kind[kind] = now
	if npc._animator != null and not npc._animator.is_talking():
		npc._animator.play_talk_burst(DURATION * 0.6)
	return true


static func line_for(npc: NPC, kind: StringName) -> String:
	var options: Array = LINES[kind]
	if String(npc.model_id).begins_with("vandalo") and VANDAL_LINES.has(kind):
		options = VANDAL_LINES[kind]
	return options.pick_random()


static func reset() -> void:
	_last_ms = -100000
	_last_by_kind.clear()
	last_line = ""

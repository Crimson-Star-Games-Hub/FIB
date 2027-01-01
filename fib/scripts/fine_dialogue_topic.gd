class_name FineDialogueTopic
extends RefCounted
## Opció comuna dels qui cobren les multes de cada facció. `DialogueManager` la
## fusiona al node inicial, com fa amb `DroneDialogueTopic`. Només s'hi pot
## parlar desarmat si et busquen: els guàrdies ataquen qui va armat.

## Id de diàleg de qui pot cobrar -> facció per a qui cobra.
const COLLECTORS := {
	"sargento": &"raso",
	"caos_control": &"raso",
	"guarda_ajuntament": &"raso",
	"asamblea_guardia": &"confederacio_ebre",
	"vandal_guarda": &"vandalo",
	"arrabal_mercader": &"arrabal",
}
const PAID_NODE := "__multa_pagada"
## Text pendent de revisió humana (vegeu `TO DO.md`).
const PAID_TEXT := "Queda pagat. Que no es repeteixi."


static func merge(dlg: Dictionary, start_node: String, npc_id: String, npc_name: String) -> void:
	var faction: StringName = COLLECTORS.get(npc_id, &"")
	var fine: int = GameState.crimes.fine(faction)
	var start: Dictionary = (dlg.get("nodes", {}) as Dictionary).get(start_node, {})
	if faction == &"" or fine <= 0 or start.is_empty():
		return
	var choices: Array = start.get_or_add("choices", [])
	choices.push_front({
		"label": "Vull pagar la multa [%d Vaines]" % fine,
		"condition": {"vaines": fine},
		"effects": [{"spend_vaines": fine}, {"forgive_crimes": String(faction)}],
		"next": PAID_NODE,
	})
	dlg["nodes"][PAID_NODE] = {
		"speaker": npc_name, "text": PAID_TEXT,
		"choices": [{"label": "Adéu.", "next": null}],
	}

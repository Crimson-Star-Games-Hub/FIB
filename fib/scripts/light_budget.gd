class_name LightBudget
extends RefCounted
## Pressupost de llums per preset gràfic.
##
## - **Distància:** les llums puntuals i focals s'apaguen gradualment lluny de
##   la càmera. El marge és ampli perquè una sala es vegi il·luminada sencera.
## - **Ombres:** cada preset només permet unes quantes llums amb ombra; es
##   conserven les més intenses i abastadores. La llanterna del jugador (i
##   qualsevol llum sota el grup `player`) en queda fora: sempre fa ombra.
##
## Reaplicar un altre preset restaura les ombres declarades per cada escena.

const FADE_LENGTH := 10.0
## Es desa quina era la decisió original de l'escena abans de retallar-la.
const SHADOW_META := &"light_budget_shadow"
const FADE_META := &"light_budget_fade"


static func apply(root: Node, fade_distance: float, max_shadows: int) -> void:
	var with_shadow: Array[Light3D] = []
	_collect(root, fade_distance, with_shadow)
	with_shadow.sort_custom(func(a: Light3D, b: Light3D) -> bool: return weight(a) > weight(b))
	for i in with_shadow.size():
		with_shadow[i].shadow_enabled = i < max_shadows


## Importància visual d'una llum: abast per energia.
static func weight(light: Light3D) -> float:
	return light_range(light) * light.light_energy


static func light_range(light: Light3D) -> float:
	if light is OmniLight3D:
		return (light as OmniLight3D).omni_range
	return (light as SpotLight3D).spot_range


static func _collect(node: Node, fade_distance: float, with_shadow: Array[Light3D]) -> void:
	if node.is_in_group(&"player"):
		return
	if node is OmniLight3D or node is SpotLight3D:
		var light := node as Light3D
		# Es respecten les llums que ja declaren el seu propi esvaïment.
		if light.has_meta(FADE_META) or not light.distance_fade_enabled:
			light.set_meta(FADE_META, true)
			light.distance_fade_enabled = true
			light.distance_fade_begin = fade_distance + light_range(light)
			light.distance_fade_shadow = light.distance_fade_begin
			light.distance_fade_length = FADE_LENGTH
		if not light.has_meta(SHADOW_META):
			light.set_meta(SHADOW_META, light.shadow_enabled)
		if light.get_meta(SHADOW_META):
			with_shadow.append(light)
	for child in node.get_children():
		_collect(child, fade_distance, with_shadow)

class_name LightBudget
extends RefCounted
## Pressupost de llums per preset gràfic.
##
## - **Distància:** les llums puntuals i focals s'apaguen gradualment lluny de
##   la càmera. El marge és ampli perquè una sala es vegi il·luminada sencera.
## - **Ombres:** cada preset només permet unes quantes llums amb ombra; es
##   conserven les més intenses i abastadores. La llanterna del jugador (i
##   qualsevol llum sota el grup `player`) en queda fora: sempre fa ombra.
## - **Il·luminació global:** el `VoxelGI` només admet uns 32 llums. Si n'hi ha
##   més, quins hi entren depèn de l'ordre de càrrega i la mateixa sala surt més
##   clara o més fosca cada cop; aquí es trien sempre els de més pes.
##
## Reaplicar un altre preset restaura les ombres declarades per cada escena.

const FADE_LENGTH := 10.0
## Es desa quina era la decisió original de l'escena abans de retallar-la.
const SHADOW_META := &"light_budget_shadow"
const FADE_META := &"light_budget_fade"
## Per sota del límit del motor, amb marge per a la llanterna i els fogonassos.
const MAX_GI_LIGHTS := 28


static func apply(root: Node, fade_distance: float, max_shadows: int) -> void:
	var with_shadow: Array[Light3D] = []
	var all: Array[Light3D] = []
	_collect(root, fade_distance, with_shadow, all)
	all.sort_custom(func(a: Light3D, b: Light3D) -> bool: return weight(a) > weight(b))
	for i in all.size():
		all[i].light_bake_mode = Light3D.BAKE_DYNAMIC if i < MAX_GI_LIGHTS else Light3D.BAKE_DISABLED
	with_shadow.sort_custom(func(a: Light3D, b: Light3D) -> bool: return weight(a) > weight(b))
	for i in with_shadow.size():
		with_shadow[i].shadow_enabled = i < max_shadows


## El `VoxelGI` agafa els primers llums que li arriben, i els exclosos també
## ocupen lloc a la cua. Es treuen tots i es tornen a posar començant pels
## triats; la resta torna un fotograma després.
static func requeue_gi(root: Node) -> void:
	var chosen: Array[Light3D] = []
	var rest: Array[Light3D] = []
	for node in root.find_children("*", "Light3D", true, false):
		var light := node as Light3D
		if not light.visible or light is DirectionalLight3D:
			continue
		if light.light_bake_mode == Light3D.BAKE_DISABLED:
			rest.append(light)
		else:
			chosen.append(light)
	if rest.is_empty():
		return
	for light in chosen + rest:
		light.visible = false
	for light in chosen:
		light.visible = true
	await root.get_tree().process_frame
	for light in rest:
		if is_instance_valid(light):
			light.visible = true


## Importància visual d'una llum: abast per energia.
static func weight(light: Light3D) -> float:
	return light_range(light) * light.light_energy


static func light_range(light: Light3D) -> float:
	if light is OmniLight3D:
		return (light as OmniLight3D).omni_range
	return (light as SpotLight3D).spot_range


static func _collect(node: Node, fade_distance: float, with_shadow: Array[Light3D],
		all: Array[Light3D]) -> void:
	if node.is_in_group(&"player"):
		return
	if node is OmniLight3D or node is SpotLight3D:
		var light := node as Light3D
		all.append(light)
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
		_collect(child, fade_distance, with_shadow, all)

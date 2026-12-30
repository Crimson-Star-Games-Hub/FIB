class_name NoiseEvents
extends RefCounted
## Sorolls forts del jugador que fan venir els gossos i la Guàrdia.
##
## Cada arma se sent fins a un radi. Les parets i les portes tancades l'apaguen:
## un tret dins d'una sala no desperta tot el búnker. Qui el sent decideix què
## en fa (`hear_noise()` d'`Enemy` i d'`NPC`).

## Radi (metres) de cada arma, pel seu model. Les armes no llistades fan servir
## el valor del seu tipus.
const WEAPON_RADIUS := {
	&"pistola_plom": 28.0,
	&"pistola_casolana": 32.0,
	&"escopeta_rovell": 40.0,
	&"arc_voltage": 16.0,
	&"glock_17": 28.0,
	&"colt_1911": 32.0,
	&"colt_python": 38.0,
	&"uzi": 30.0,
	&"mp5": 28.0,
	&"ak47": 42.0,
	&"m4a1": 40.0,
	&"cetme_c": 46.0,
	&"mauser_m43": 48.0,
	&"dragunov_svd": 46.0,
	&"winchester_94": 42.0,
	&"remington_870": 42.0,
	&"taser_x26": 10.0,
}
const RANGED_RADIUS := 28.0
## Part del radi que queda amb cada millora.
const MOD_RADIUS := {&"silenciador": 0.4}
## Un cop de bat o de puny gairebé no se sent.
const MELEE_RADIUS := 4.0
## Fracció del radi que travessa una paret o una porta tancada.
const WALL_FACTOR := 0.45
## Alçada a què es compara la paret entre el soroll i qui el sent.
const EAR_HEIGHT := 1.0


## Radi del soroll d'atacar amb una arma (les llançables no en fan).
static func radius_for(weapon: ItemDef) -> float:
	if Combat.is_melee(weapon):
		return MELEE_RADIUS
	if weapon.throwable:
		return 0.0
	var radius := float(WEAPON_RADIUS.get(MagazineStore.model_of(weapon), RANGED_RADIUS))
	for mod in weapon.mods:
		radius *= float(MOD_RADIUS.get(mod, 1.0))
	return radius


## Fa sentir un soroll a tothom que hi sigui a l'abast. `source` és el cos que
## el fa (no compta com a paret).
static func emit_from(source: CollisionObject3D, radius: float) -> void:
	if radius <= 0.0 or source == null or not source.is_inside_tree():
		return
	var where := source.global_position
	for group in [&"enemies", &"npcs"]:
		for node in source.get_tree().get_nodes_in_group(group):
			var body := node as CollisionObject3D
			if body == null or not body.has_method("hear_noise"):
				continue
			var distance := body.global_position.distance_to(where)
			if distance > radius:
				continue
			if distance > radius * WALL_FACTOR and _is_muffled(source, body):
				continue
			body.call("hear_noise", where)


static func _is_muffled(source: CollisionObject3D, body: CollisionObject3D) -> bool:
	var up := Vector3.UP * EAR_HEIGHT
	var query := PhysicsRayQueryParameters3D.create(
		source.global_position + up, body.global_position + up, 1,
		[source.get_rid(), body.get_rid()])
	return source.get_world_3d().direct_space_state.intersect_ray(query) \
		.get("collider") is StaticBody3D

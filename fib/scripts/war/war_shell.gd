class_name WarShell
extends Node3D
## Un projectil que cau: el cercle a terra diu on, el xiulet diu quan. Esclata al cap de `delay` segons i
## fa mal a tothom qui hi ha, sigui del bàndol que sigui; una paret o uns sacs pel mig en protegeixen.

const WHISTLE := "res://assets/Sounds/Ambiance/guerra/guerra_xiulet.wav"
const WHISTLE_TIME := 2.2
const BLAST := "res://assets/Production/500-game-sound-effects/06_explosions_destruction/explosion_low_48kHz_16bit_2s_01_s15.wav"
const RADIUS := 4.2
const DAMAGE := 46.0
## Fins on es nota la sacsejada.
const SHAKE_RANGE := 30.0
const SHAKE := 0.55
const DEBRIS := 7
const LIGHT := 9.0

var delay := 2.4
var radius := RADIUS
var damage := DAMAGE
var _left := 0.0
var _whistled := false
var _ring: MeshInstance3D
var _mat: StandardMaterial3D


static func drop(parent: Node3D, at: Vector3, p_delay := 2.4, p_damage := DAMAGE, p_radius := RADIUS) -> WarShell:
	var out := WarShell.new()
	out.name = "Projectil"
	out.delay = p_delay
	out.damage = p_damage
	out.radius = p_radius
	out.position = at
	parent.add_child(out)
	return out


func _ready() -> void:
	_left = delay
	var torus := TorusMesh.new()
	torus.outer_radius = 1.0
	torus.inner_radius = 0.94
	torus.ring_segments = 6
	_mat = StandardMaterial3D.new()
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat.albedo_color = Color(1.0, 0.42, 0.16, 0.0)
	torus.material = _mat
	_ring = MeshInstance3D.new()
	_ring.mesh = torus
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring.position.y = 0.06
	add_child(_ring)
	var ground := get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 2.5, global_position + Vector3.DOWN * 4.0, 1))
	if not ground.is_empty() and not ground["collider"] is CharacterBody3D:
		global_position = ground["position"]


func _physics_process(delta: float) -> void:
	if GameState.modal_open:
		return
	_left -= delta
	if not _whistled and _left <= WHISTLE_TIME:
		_whistled = true
		AudioDirector.play_3d(WHISTLE, global_position + Vector3.UP * 6.0, -4.0, randf_range(0.95, 1.08), 14.0)
		SoundCues.notify(self, "Cau un projectil", global_position)
	# El cercle es tanca: quan és petit, esclata.
	var k := clampf(_left / maxf(0.01, delay), 0.0, 1.0)
	_ring.scale = Vector3(1.0, 1.0, 1.0) * radius * (0.35 + 0.65 * k)
	_mat.albedo_color.a = 0.25 + 0.6 * (1.0 - k)
	if _left <= 0.0:
		_explode()


func _explode() -> void:
	set_physics_process(false)
	_ring.visible = false
	AudioDirector.play_3d(BLAST, global_position, 4.0, randf_range(0.85, 1.1), 26.0)
	var fx := ImpactEffects.of(self)
	if fx != null:
		for i in DEBRIS:
			var way := Vector3(randf_range(-1, 1), randf_range(0.6, 1.6), randf_range(-1, 1)).normalized()
			fx.burst(&"stone", global_position + way * 0.4, way, Vector3.DOWN, 2.2)
	var flash := OmniLight3D.new()
	flash.light_color = Color(1.0, 0.66, 0.34)
	flash.light_energy = 0.0 if GameSettings.access[&"reduced_motion"] else LIGHT
	flash.omni_range = radius * 3.5
	flash.position.y = 1.0
	add_child(flash)
	var tween := create_tween()
	tween.tween_property(flash, "light_energy", 0.0, 0.35)
	tween.tween_callback(queue_free)
	for who in _victims():
		var gap := global_position.distance_to(who.global_position)
		if gap > radius or not _reaches(who):
			continue
		var amount := damage * lerpf(1.0, 0.35, gap / radius)
		if who is NPC:
			(who as NPC).take_damage_from(Attribute.VIOLENCIA, amount, &"projectil")
		else:
			GameState.take_damage(Attribute.VIOLENCIA, amount, global_position)
	_shake()


func _victims() -> Array:
	return get_tree().get_nodes_in_group("player") + get_tree().get_nodes_in_group("npcs").filter(
		func(npc: NPC) -> bool: return not npc.is_dead() and (npc.is_hostile() or npc.is_companion))


func _reaches(who: Node3D) -> bool:
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(
		global_position + Vector3.UP * 0.5, who.global_position + Vector3.UP * 0.7, 1))
	return hit.is_empty() or hit["collider"] is CharacterBody3D


func _shake() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null or not player.has_method("add_trauma"):
		return
	var gap := global_position.distance_to(player.global_position)
	if gap < SHAKE_RANGE:
		player.call("add_trauma", SHAKE * (1.0 - gap / SHAKE_RANGE))

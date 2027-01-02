class_name WarSniper
extends WarEmplacement
## Franctirador en una torre de guaita. Abans de tirar, la mira llueix i el joc avisa: si en aquell
## segon i mig el blanc es posa a cobert, el tret no surt; si corre, sol fallar. Amb una arma que hi
## arribi se'l pot matar des de baix.

const TOWER := "CDE_TorreGuaita"
const PLATFORM := Vector3(0.0, 6.22, 1.72)
const BARREL := Vector3(0.0, 1.5, 0.5)
const REACH := 75.0
const AIM_TIME := 1.7
const REST_TIME := 3.6
## Probabilitat de tocar qui està quiet i qui es mou de pressa.
const HIT_STILL := 0.9
const HIT_MOVING := 0.35
const MOVING := 3.0
const DAMAGE_PLAYER := 34.0
const DAMAGE_NPC := 70.0
## Prefereix el jugador abans que un altre que sigui fins a tant més a prop.
const PLAYER_PULL := 0.6
const GLINT := 0.34
const SHOT_SOUND := "res://assets/Sounds/Guns/Reals/dragunov_svd_shot.wav"

## Lloc del tirador, i si la torre ja hi és (`bare`) i aquí només cal posar-hi algú.
var platform := PLATFORM
var bare := false
var _clock := 1.0
var _aiming := false
var _glint: MeshInstance3D


static func place(parent: Node3D, at: Vector3, yaw: float, p_bare := false, deck := PLATFORM) -> WarSniper:
	var out := WarSniper.new()
	out.bare = p_bare
	out.platform = deck
	out.name = "Torre"
	out.position = at
	out.rotation.y = yaw
	parent.add_child(out)
	return out


func _ready() -> void:
	if not bare:
		CityKit.spawn(self, TOWER, Vector3.ZERO, 0.0, true)
	var quad := QuadMesh.new()
	quad.size = Vector2(GLINT, GLINT)
	var shine := StandardMaterial3D.new()
	shine.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shine.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shine.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	shine.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	shine.no_depth_test = false
	var ramp := GradientTexture2D.new()
	ramp.fill = GradientTexture2D.FILL_RADIAL
	ramp.fill_from = Vector2(0.5, 0.5)
	ramp.fill_to = Vector2(0.5, 0.0)
	ramp.gradient = Gradient.new()
	ramp.gradient.set_color(0, Color(1.0, 0.96, 0.84))
	ramp.gradient.set_color(1, Color(0.0, 0.0, 0.0))
	shine.albedo_texture = ramp
	quad.material = shine
	_glint = MeshInstance3D.new()
	_glint.name = "Reflex"
	_glint.mesh = quad
	_glint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glint.visible = false
	add_child(_glint)
	_glint.top_level = true


func seat() -> Vector3:
	return to_global(platform)


## Un tirador en una plataforma que ja hi ha al decorat.
static func perch(parent: Node3D, at: Vector3, yaw: float, deck: Vector3) -> WarSniper:
	return place(parent, at, yaw, true, deck)


## Peu de la torre, per on baixa quan la deixa.
func foot() -> Vector3:
	return to_global(Vector3(0.0, 0.1, -3.6))


func _rest() -> void:
	super()
	_aiming = false
	if _glint != null:
		_glint.visible = false


func _serve(delta: float) -> void:
	var yaw := gunner.global_rotation.y
	if is_instance_valid(target):
		var to := target.global_position - seat()
		yaw = lerp_angle(yaw, atan2(-to.x, -to.z), minf(1.0, delta * 6.0))
		gunner._animator.aim_at_point(target.global_position + CHEST)
	_stay(yaw)
	gunner._animator.set_aiming(true)
	_clock -= delta
	var from := _barrel()
	if _aiming:
		if not is_instance_valid(target) or not _sees(target, from):
			_rest()
			_clock = REST_TIME * 0.4
			return
		_glint.global_position = from
		_glint.scale = Vector3.ONE * (0.6 + 1.4 * (1.0 - _clock / AIM_TIME))
		if _clock <= 0.0:
			_shoot(from)
		return
	if _clock > 0.0:
		return
	_clock = 0.4
	target = _pick(from)
	if target != null:
		_aiming = true
		_clock = AIM_TIME
		_glint.visible = true
		if target.is_in_group("player"):
			SoundCues.notify(self, "Un franctirador t'apunta", global_position)


func _barrel() -> Vector3:
	return seat() + Vector3(0.0, BARREL.y, 0.0) - gunner.global_basis.z * BARREL.z


func _pick(from: Vector3) -> Node3D:
	var best: Node3D = null
	var best_gap := REACH
	for who in _rivals():
		var gap := from.distance_to(who.global_position) * (PLAYER_PULL if who.is_in_group("player") else 1.0)
		if gap < best_gap and _sees(who, from):
			best = who
			best_gap = gap
	return best


func _shoot(from: Vector3) -> void:
	var speed := 0.0
	if target is CharacterBody3D:
		speed = (target as CharacterBody3D).velocity.length()
	var way := from.direction_to(target.global_position + CHEST)
	if randf() > (HIT_MOVING if speed > MOVING else HIT_STILL):
		way = (way + Vector3(randf_range(-1, 1), randf_range(-0.4, 0.4), randf_range(-1, 1)) * 0.05).normalized()
	AudioDirector.play_3d(SHOT_SOUND, from, 2.0, randf_range(0.94, 1.03), 30.0)
	_fire(from, way, REACH * 1.3, DAMAGE_PLAYER if target.is_in_group("player") else DAMAGE_NPC, 1.3)
	_rest()
	_clock = REST_TIME

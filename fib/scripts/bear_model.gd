class_name BearModel
extends MutantDogModel
## Model animat de l'ós bru mutat (`assets/models/creatures/bear_mutant.glb`).
##
## Encadena les animacions com el gos, amb dues de pròpies: `Eat` (bucle, amb el
## cap a terra) i `Roar` (s'alça dret i rugeix). El pèl és de debò: unes quantes
## còpies de la malla que només conserven els brins (`creature_fur.gdshader`), i
## que s'apaguen de lluny.

const BEAR_PATH := "res://assets/models/creatures/bear_mutant.glb"
const FUR_SHADER := preload("res://shaders/creature_fur.gdshader")
const STRANDS := preload("res://assets/models/creatures/bear_strands.png")
const ANIM_EAT := &"Eat"
const ANIM_ROAR := &"Roar"
const FUR_LAYERS := 12
## Pèl fosc i brut; pell nua sense el rosa de porquet.
const FUR_TINT := Vector3(0.58, 0.50, 0.44)
const SKIN_TINT := Vector3(0.42, 0.28, 0.25)
## A partir d'aquí ja no es distingeix cap pèl.
const FUR_DISTANCE := 26.0
const FUR_CHECK_TIME := 0.4

var _eating := false
var _pelt: ShaderMaterial
var _first_layer: ShaderMaterial
var _fur_check := 0.0


func _init() -> void:
	model_path = BEAR_PATH
	model_scale = 1.0
	model_yaw = 0.0
	loops = [ANIM_IDLE, ANIM_WALK, ANIM_RUN, ANIM_EAT]
	walk_speed_ref = 1.15
	run_speed_min = 3.0
	run_speed_ref = 5.6


func _make_look() -> DogLook:
	return null


func _prepare_materials(mi: MeshInstance3D) -> void:
	if mi.mesh == null:
		return
	var by_name := {}
	for i in mi.mesh.get_surface_count():
		var mat := mi.get_active_material(i) as BaseMaterial3D
		if mat != null:
			by_name[mat.resource_name] = [i, mat]
	if not by_name.has("MAT_BearFur") or not by_name.has("MAT_BearSkin"):
		push_warning("BearModel: falten els materials de l'ós")
		return
	var fur: BaseMaterial3D = by_name["MAT_BearFur"][1]
	var skin: BaseMaterial3D = by_name["MAT_BearSkin"][1]
	_pelt = _layer(fur, skin, 0.0)
	var last := _pelt
	for i in FUR_LAYERS:
		var next := _layer(fur, skin, float(i + 1) / FUR_LAYERS)
		last.next_pass = next
		last = next
	_first_layer = _pelt.next_pass as ShaderMaterial
	mi.set_surface_override_material(by_name["MAT_BearFur"][0], _pelt)
	# Tot pell: cap punt no ha de passar pel color del pèl.
	var tongue := _layer(skin, skin, 0.0, 0.8)
	tongue.set_shader_parameter("fur_tint", SKIN_TINT)
	mi.set_surface_override_material(by_name["MAT_BearSkin"][0], tongue)
	if by_name.has("MAT_BearBone"):
		var bone: BaseMaterial3D = by_name["MAT_BearBone"][1]
		var claws := _layer(bone, bone, 0.0)
		claws.set_shader_parameter("fur_scale", 4.0)
		mi.set_surface_override_material(by_name["MAT_BearBone"][0], claws)


func _layer(fur: BaseMaterial3D, skin: BaseMaterial3D, shell: float, wet := 0.0) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = FUR_SHADER
	mat.set_shader_parameter("fur_albedo", fur.albedo_texture)
	mat.set_shader_parameter("fur_normal", fur.normal_texture)
	mat.set_shader_parameter("skin_albedo", skin.albedo_texture)
	mat.set_shader_parameter("skin_normal", skin.normal_texture)
	mat.set_shader_parameter("strands", STRANDS)
	mat.set_shader_parameter("shell", shell)
	mat.set_shader_parameter("wetness", wet)
	if fur != skin:
		mat.set_shader_parameter("fur_tint", FUR_TINT)
	if fur.resource_name != "MAT_BearBone":
		mat.set_shader_parameter("skin_tint", SKIN_TINT)
	return mat


func _process(delta: float) -> void:
	_fur_check -= delta
	if _fur_check > 0.0 or _pelt == null:
		return
	_fur_check = FUR_CHECK_TIME
	var camera := get_viewport().get_camera_3d()
	var near := camera == null \
		or camera.global_position.distance_to(global_position) < FUR_DISTANCE
	_pelt.next_pass = _first_layer if near else null


func has_all_animations() -> bool:
	return super() and _animation_player.has_animation(String(ANIM_EAT)) \
		and _animation_player.has_animation(String(ANIM_ROAR))


func is_eating() -> bool:
	return _eating


func set_eating(on: bool) -> void:
	if _eating == on or _dead:
		return
	_eating = on
	if on:
		_play_loop(ANIM_EAT, 1.0)


func update_locomotion(speed: float, yaw_rate := 0.0) -> void:
	if not _eating:
		super(speed, yaw_rate)


func play_roar() -> void:
	_eating = false
	if not _dead:
		_play_one_shot(ANIM_ROAR)


func play_attack() -> void:
	_eating = false
	super()


func play_hit() -> void:
	_eating = false
	super()

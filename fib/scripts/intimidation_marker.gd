class_name IntimidationMarker
extends Node3D
## Indicador mundial molt discret que l'atacant està intimidat.
##
## És un petit galó daurat translúcid sobre el cap, amb una pulsació lenta i
## un biaix mínim. No mostra text ni ocupa espai al HUD: només el veu qui mira
## l'enemic de prop, i desapareix en acabar el combat.

const COLOR := Color(0.86, 0.72, 0.36)
const ALPHA_MIN := 0.18
const ALPHA_MAX := 0.38
const PULSE_SPEED := 1.5
const BOB_AMPLITUDE := 0.022
const CHEVRON_WIDTH := 0.1
const CHEVRON_THICKNESS := 0.014
const CHEVRON_ANGLE := 0.6
const CHEVRON_OFFSET := 0.032

var _material: StandardMaterial3D
var _time := 0.0
var _base_y := 0.0
var _active := false


func _ready() -> void:
	_base_y = position.y
	_build_material()
	_build_chevron(-1.0)
	_build_chevron(1.0)
	visible = false
	set_process(false)


## Mostra o amaga el galó amb una entrada molt curta i suau.
func set_active(active: bool) -> void:
	if active == _active:
		return
	_active = active
	visible = active
	set_process(active)
	_time = 0.0
	if not active:
		return
	scale = Vector3.ONE * 0.82
	if is_inside_tree():
		var tw := create_tween()
		tw.tween_property(self, "scale", Vector3.ONE, 0.2) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## Mirall del galó cap a la càmera i pulsació lenta.
func _process(delta: float) -> void:
	_time += delta
	if _material != null:
		var pulse := 0.5 + 0.5 * sin(_time * PULSE_SPEED)
		_material.albedo_color.a = lerpf(ALPHA_MIN, ALPHA_MAX, pulse)
	position.y = _base_y + sin(_time * 1.2) * BOB_AMPLITUDE
	var cam := get_viewport().get_camera_3d()
	if cam != null and is_instance_valid(cam):
		look_at(cam.global_position, Vector3.UP)


func _build_material() -> void:
	_material = StandardMaterial3D.new()
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_material.albedo_color = Color(COLOR, ALPHA_MAX)
	_material.emission_enabled = true
	_material.emission = COLOR
	_material.emission_energy_multiplier = 0.45


func _build_chevron(side: float) -> void:
	var mi := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(CHEVRON_WIDTH, CHEVRON_THICKNESS)
	mi.mesh = quad
	mi.material_override = _material
	mi.position = Vector3(side * CHEVRON_OFFSET, 0.0, 0.0)
	mi.rotation.z = side * CHEVRON_ANGLE
	add_child(mi)

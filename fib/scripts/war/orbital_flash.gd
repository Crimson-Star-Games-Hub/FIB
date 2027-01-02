class_name OrbitalFlash
extends OmniLight3D
## Els canons del Tecnat: una llum que baixa de molt amunt i una columna que crema
## el que toca. `burn` és el tret llunyà, a l'altra banda de l'horitzó; `strike` és
## el tret cridat a mig combat a la batalla de la Presa (`PresaBattle.call_orbital`),
## amb la columna i el cercle de sorra fosa que queda a terra.

const WHERE := Vector3(10.0, 60.0, -190.0)
const POWER := 14.0
const BEAM_HEIGHT := 70.0
const SCORCH_RADIUS := 7.0


static func burn(parent: Node3D) -> void:
	_flare(parent, WHERE, POWER, 3.0)


## El tret que cau damunt `at`: flaix, columna i terra cremada persistent.
static func strike(parent: Node3D, at: Vector3) -> void:
	_flare(parent, at + Vector3.UP * BEAM_HEIGHT, POWER * 1.6, 0.0)
	_beam(parent, at)
	_scorch(parent, at)


static func _flare(parent: Node3D, at: Vector3, power: float, delay: float) -> void:
	var light := OrbitalFlash.new()
	light.position = at
	light.omni_range = 260.0
	light.light_color = Color(1.0, 0.82, 0.62)
	light.light_energy = 0.0
	parent.add_child(light)
	var tween := light.create_tween()
	tween.tween_interval(delay)
	tween.tween_property(light, "light_energy", power, 0.12)
	tween.tween_property(light, "light_energy", 0.0, 2.6)
	tween.tween_callback(light.queue_free)


static func _beam(parent: Node3D, at: Vector3) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.55
	mesh.bottom_radius = 1.15
	mesh.height = BEAM_HEIGHT
	mesh.radial_segments = 10
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = Color(1.0, 0.86, 0.66, 0.85)
	mesh.material = mat
	var beam := MeshInstance3D.new()
	beam.name = "ColumnaOrbital"
	beam.mesh = mesh
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam.position = at + Vector3.UP * BEAM_HEIGHT * 0.5
	beam.scale = Vector3(0.2, 1.0, 0.2)
	parent.add_child(beam)
	var tween := beam.create_tween()
	tween.tween_property(beam, "scale", Vector3.ONE, 0.1)
	tween.tween_property(mat, "albedo_color:a", 0.0, 0.55)
	tween.tween_callback(beam.queue_free)


static func _scorch(parent: Node3D, at: Vector3) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = SCORCH_RADIUS
	mesh.bottom_radius = SCORCH_RADIUS * 1.08
	mesh.height = 0.03
	mesh.radial_segments = 20
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.05, 0.045, 0.04, 0.72)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 1.0
	mesh.material = mat
	var disc := MeshInstance3D.new()
	disc.name = "TerraCremadaOrbital"
	disc.mesh = mesh
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	disc.position = at + Vector3(0.0, 0.04, 0.0)
	parent.add_child(disc)

class_name OrbitalFlash
extends OmniLight3D
## Els canons del Tecnat: una llum que baixa de molt amunt, una columna que crema el que toca i la taca que queda a
## terra. És el tret que es crida a mig combat a la batalla de la Presa (`PresaCommands.call_orbital`).

const POWER := 22.0
const BEAM_HEIGHT := 70.0
const SCORCH_RADIUS := 7.0
## Fins on es projecta la taca, amunt i avall: no ha d'arribar a la llera del riu.
const SCORCH_DEPTH := 2.0
const SCORCH_TINT := Color(0.22, 0.19, 0.17)


## El tret que cau damunt `at`: flaix, columna i terra cremada persistent.
static func strike(parent: Node3D, at: Vector3) -> void:
	_flare(parent, at + Vector3.UP * BEAM_HEIGHT)
	_beam(parent, at)
	_scorch(parent, at)


static func _flare(parent: Node3D, at: Vector3) -> void:
	var light := OrbitalFlash.new()
	light.position = at
	light.omni_range = 260.0
	light.light_color = Color(1.0, 0.82, 0.62)
	light.light_energy = 0.0
	parent.add_child(light)
	var tween := light.create_tween()
	tween.tween_property(light, "light_energy", POWER, 0.12)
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


## Taca de sutge projectada: agafa el relleu i la textura del que hi ha a sota, i on s'acaba el tauler del pont no en
## queda cap tros penjant a l'aire.
static func _scorch(parent: Node3D, at: Vector3) -> void:
	var stain := Decal.new()
	stain.name = "TerraCremadaOrbital"
	stain.texture_albedo = DecalLibrary.texture("oil_stain")
	stain.modulate = SCORCH_TINT
	stain.size = Vector3(SCORCH_RADIUS * 2.0, SCORCH_DEPTH, SCORCH_RADIUS * 2.0)
	stain.cull_mask = 0xFFFFF & ~WeaponViewmodel.VIEWMODEL_LAYER_BIT
	stain.normal_fade = 0.35
	stain.position = at
	parent.add_child(stain)

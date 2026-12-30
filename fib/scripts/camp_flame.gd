extends Node3D
## Flama animada del **Camp dels Vàndalos** i de la platja: un sol pla dret que
## sempre mira la càmera, amb el foc dibuixat per `shaders/camp_flame.gdshader`
## (llengües de soroll que pugen, es trenquen per la punta i es refreden).
## El node té script perquè `StaticBatcher` no el fusioni.
##
## `camp_fire.add_flame()` instancia aquest script sota les fogueres, torxes i
## brasers; la llum càlida i les brases/fum viuen a `camp_fire.gd`.

const FLAME_SHADER := preload("res://shaders/camp_flame.gdshader")
## El pla fa més que la flama perquè les espurnes de la punta no quedin tallades.
const QUAD_WIDTH := 3.4
const QUAD_HEIGHT := 1.45

static var _materials: Dictionary = {}

@export var flame_height := 1.0
@export var flame_width := 0.36
@export var intensity := 1.5
@export var seed_offset := 0.0


func _ready() -> void:
	if has_node("Foc"):
		return
	var quad := QuadMesh.new()
	quad.size = Vector2(flame_width * QUAD_WIDTH, flame_height * QUAD_HEIGHT)
	quad.center_offset = Vector3(0.0, quad.size.y * 0.5 - flame_height * 0.06, 0.0)
	var mi := MeshInstance3D.new()
	mi.name = "Foc"
	mi.mesh = quad
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-quad.size.x, -0.2, -quad.size.x) * 0.6,
		Vector3(quad.size.x * 1.2, quad.size.y + 0.3, quad.size.x * 1.2))
	mi.material_override = _material(intensity)
	mi.set_instance_shader_parameter("seed", fposmod(seed_offset * 3.71 + 0.17, 17.0))
	add_child(mi)


## Un material per intensitat: les flames només canvien la llavor d'instància.
static func _material(power: float) -> ShaderMaterial:
	if not _materials.has(power):
		var mat := ShaderMaterial.new()
		mat.shader = FLAME_SHADER
		mat.set_shader_parameter("intensity", power)
		_materials[power] = mat
	return _materials[power]

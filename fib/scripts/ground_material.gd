class_name GroundMaterial
extends RefCounted
## Materials de terreny amb `ground_blend.gdshader`: dues capes PBR barrejades
## segons el vermell del color de vèrtex (1 = capa A, 0 = capa B).
##
## Cada capa és un diccionari:
##   - `folder`: set de `assets/materials/ambientcg/`
##   - `tint`: color que multiplica la textura; `gain` l'aclareix si cal
##   - `scale`: repeticions per metre · `roughness`: rugositat mitjana final
##   - `normal`: força del relleu

const SHADER := preload("res://shaders/ground_blend.gdshader")
const CALIBRATION := preload("res://scripts/texture_calibration.gd")


static func make(layer_a: Dictionary, layer_b: Dictionary, options: Dictionary = {}) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	_set_layer(mat, "a", layer_a)
	_set_layer(mat, "b", layer_b)
	for key in options:
		mat.set_shader_parameter(key, options[key])
	return mat


static func _set_layer(mat: ShaderMaterial, suffix: String, layer: Dictionary) -> void:
	var folder := String(layer.get("folder", "ground080"))
	mat.set_shader_parameter("albedo_" + suffix, PbrShaderMaterial.load_tex(folder, "color"))
	mat.set_shader_parameter("normal_" + suffix, PbrShaderMaterial.load_tex(folder, "normal"))
	mat.set_shader_parameter("orm_" + suffix, PbrShaderMaterial.load_tex(folder, "orm"))
	var tint := (layer.get("tint", Color.WHITE) as Color).srgb_to_linear()
	mat.set_shader_parameter("tint_" + suffix,
		Vector3(tint.r, tint.g, tint.b) * float(layer.get("gain", 1.0)))
	mat.set_shader_parameter("scale_" + suffix, float(layer.get("scale", 0.4)))
	mat.set_shader_parameter("rough_gain_" + suffix,
		CALIBRATION.roughness_gain(folder, float(layer.get("roughness", 0.93))))
	mat.set_shader_parameter("normal_gain_" + suffix,
		float(layer.get("normal", 1.0)) * CALIBRATION.normal_gain(folder))
